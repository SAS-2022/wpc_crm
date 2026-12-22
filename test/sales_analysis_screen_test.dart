import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/products/erp_products_repository.dart';
import 'package:wpc_crm/features/erp/sales/erp_sales_repository.dart';
import 'package:wpc_crm/features/erp/sales/sales_analysis_screen.dart';
import 'package:wpc_crm/features/erp/sales/sales_report.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

// Renders the Sales analysis page (pivot and graph) with mirror data (no Firebase).
void main() {
  final now = DateTime.now();
  final people = ['Sami Mansour @ Sales', 'Eddy @ Sales', 'Azat @ Sales'];
  final orders = [
    for (var i = 1; i <= 30; i++)
      OdooOrder({
        'id': i,
        'name': 'S000$i',
        'state': i % 7 == 0 ? 'draft' : 'sale',
        'date': now.subtract(Duration(days: i * 4)).toUtc().toIso8601String().substring(0, 19).replaceFirst('T', ' '),
        'salesperson': people[i % 3],
        'customer': 'Customer ${i % 5}',
        'companyId': i.isEven ? 1 : 4,
        'company': i.isEven ? 'Wood Panels Co' : 'WPC Service Center',
      }),
  ];
  final rows = {
    for (final o in orders)
      o.id: SalesReportRows([
        9, 2, 1, 1, 0, 0, 200.0 * o.id, 230.0 * o.id, 0, 100, 0, 0, 25, 0.1, //
        8, 10, 10, 0, 10, 50, 50, 57.5, 0, 5, 0, 0, 1, 0,
      ], stride: 14, uoms: const ['Pnl', 'LM']),
  };
  final products = [
    ErpProduct.fromMap('9', {'name': 'SW Panel 291 MFC 280*210*18', 'decorCode': '291', 'color': 'Oak', 'category': 'All / Panels'}),
    ErpProduct.fromMap('8', {'name': 'PVC Edge 1*22', 'category': 'All / Edge'}),
  ];

  Future<void> pump(WidgetTester tester, double w, String lang) async {
    tester.view.physicalSize = Size(w, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        erpSaleOrdersProvider.overrideWith((ref) => Stream.value(orders)),
        erpSalesReportRowsProvider.overrideWith((ref) async => rows),
        erpProductsProvider.overrideWith((ref) => Stream.value(products)),
        erpSalesMetaProvider.overrideWith((ref) => Stream.value((orders: now, deliveries: now))),
      ],
      child: MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SalesAnalysisScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final (w, lang) in [(390.0, 'en'), (1400.0, 'en'), (1400.0, 'ar')]) {
    testWidgets('pivot, list and graph at $w $lang', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester, w, lang);
      expect(tester.takeException(), isNull);
      final l10n = lookupAppLocalizations(Locale(lang));
      expect(find.text(l10n.srTotal), findsWidgets);
      // Phones: the toolbar sits in a bottom sheet (Icons.tune).
      final narrow = w < 700;
      Future<void> openSheet() async {
        if (!narrow) return;
        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();
      }
      Future<void> closeSheet() async {
        if (!narrow) return;
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
      }
      await openSheet();
      // All time, so every order is in.
      await tester.tap(find.textContaining('${l10n.erpPeriod}:').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.erpAllTime).last);
      await tester.pumpAndSettle();
      expect(find.text('${l10n.erpPeriod}: ${l10n.erpAllTime}'), findsOneWidget);
      // Default rows: Order date: Month › Unit of measure.
      expect(find.text('Pnl'), findsWidgets);
      await tester.tap(find.byIcon(Icons.unfold_less));
      await tester.pumpAndSettle();
      expect(find.text('Pnl'), findsNothing);
      await tester.tap(find.byIcon(Icons.unfold_more));
      await tester.pumpAndSettle();
      await closeSheet();
      // Odoo: click a last-level header, pick the next group — opened under that row only.
      await tester.tap(find.text('Pnl').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.erpColSalesperson).last);
      await tester.pumpAndSettle();
      expect(find.text('Eddy @ Sales').evaluate().length + find.text('Sami Mansour @ Sales').evaluate().length + find.text('Azat @ Sales').evaluate().length,
          inInclusiveRange(1, 3));
      expect(tester.takeException(), isNull);
      // Total column header → column group.
      await tester.tap(find.byIcon(Icons.add_box_outlined).first.hitTestable(), warnIfMissed: false);
      await tester.pumpAndSettle();
      if (w > 1000) {
        await tester.tap(find.text(l10n.srCompany).last);
        await tester.pumpAndSettle();
        expect(find.text('WPC Service Center'), findsWidgets); // a column per company
      } else if (find.text(l10n.srCompany).evaluate().isNotEmpty) {
        await tester.tap(find.text(l10n.srCompany).last);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      // Favorites: save the current view.
      await openSheet();
      await tester.tap(find.text(l10n.srFavorites));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.srSaveFavorite));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'December Sales');
      await tester.tap(find.text(l10n.srSave));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('salesAnalysisFavorites'), contains('December Sales'));
      await closeSheet();
      // List of lines.
      await tester.tap(find.text(l10n.srList));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Graph: bar, line, pie.
      await tester.tap(find.text(l10n.srGraph));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await openSheet();
      for (final icon in [Icons.show_chart, Icons.pie_chart_outline]) {
        await tester.ensureVisible(find.byIcon(icon));
        await tester.tap(find.byIcon(icon));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('swap twice gives back the view; row chip picks values; rules dialog', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pump(tester, 1400, 'en');
    final l10n = lookupAppLocalizations(const Locale('en'));
    // The Columns chip is gone from the toolbar (column groups via the Total header).
    expect(find.textContaining('${l10n.srColumns}:'), findsNothing);
    final rowsHead = '${l10n.srOrderDate}: ${l10n.srMonth} › ${l10n.srUom}';
    expect(find.text(rowsHead), findsWidgets);
    await tester.tap(find.byIcon(Icons.swap_horiz));
    await tester.pumpAndSettle();
    expect(find.text(rowsHead), findsNothing);
    expect(find.text('Pnl'), findsWidgets); // a column per unit now
    await tester.tap(find.byIcon(Icons.swap_horiz));
    await tester.pumpAndSettle();
    expect(find.text(rowsHead), findsWidgets);
    expect(tester.takeException(), isNull);

    // Unit of measure chip → only "LM".
    await tester.tap(find.widgetWithText(InputChip, l10n.srUom));
    await tester.pumpAndSettle();
    expect(find.text(l10n.srAllValues), findsOneWidget);
    await tester.tap(find.text(l10n.srOnlyThis).last); // values sorted by lines; both have 30
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, '${l10n.srUom} (1)'), findsOneWidget);
    expect(find.text(l10n.srRulesCount(1)), findsOneWidget);

    // Rules dialog lists it; add a rule leaving out a customer.
    await tester.tap(find.text(l10n.srRulesCount(1)));
    await tester.pumpAndSettle();
    expect(find.textContaining('${l10n.srUom}: only'), findsOneWidget);
    await tester.tap(find.text(l10n.srAddRule));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customer 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.srSave));
    await tester.pumpAndSettle();
    expect(find.textContaining('${l10n.erpColCustomer}: without Customer 1'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.srRulesCount(2)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

