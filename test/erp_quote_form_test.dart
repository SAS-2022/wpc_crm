import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/core/providers.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/clients/clients_repository.dart';
import 'package:wpc_crm/features/erp/erp_access_providers.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/products/erp_products_repository.dart';
import 'package:wpc_crm/features/erp/sales/erp_quote_screens.dart';
import 'package:wpc_crm/features/erp/sales/erp_quotes.dart';
import 'package:wpc_crm/features/users/users_repository.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

// Renders the quotation form (no Firebase): table layout, product price
// filled in, Tab adds a line, sections / notes, terms from the template.
void main() {
  const me = AppUser(id: 'me', name: 'Me', email: '', phone: '', role: UserRole.salesExec, kamId: null, active: true);
  final client = Client(
    id: 'c1', vat: '', nameKey: 'jumana', name: 'Jumana Kitchens', aliases: const [], phone: '', mobile: '', address: '',
    city: 'Riyadh', tags: '', odooSalesperson: '', googlePin: '', lat: null, lng: null, assignedTo: 'me', category: 'B', lastVisitAt: null,
  );
  final products = [
    ErpProduct.fromMap('829', {'name': 'SW 066 Kar Beyaz MFC 280*210*18', 'displayName': '[066] SW 066 Kar Beyaz MFC 280*210*18',
      'price': 260.0, 'uom': 'Sheet', 'saleOk': true, 'active': true, 'company': null}),
    ErpProduct.fromMap('923', {'name': 'PVC Edge band 22*0.45', 'displayName': 'PVC Edge band 22*0.45',
      'price': 1.4, 'uom': 'm', 'saleOk': true, 'active': true, 'company': null}),
  ];
  final meta = ErpProductsMeta({
    'quoteTemplates': {
      'templates': [
        {'id': 5, 'name': 'Standard Panels Terms', 'companyId': 1, 'terms': 'Payment Terms\nAll products must be paid in full.'},
        {'id': 6, 'name': 'Standard Terms - Arabic', 'companyId': 1, 'terms': 'الشروط والأحكام'},
      ],
      'defaults': {'1': 5},
    },
  });

  Future<void> pump(WidgetTester tester, double w, String lang) async {
    tester.view.physicalSize = Size(w, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentUserProvider.overrideWith((ref) => Stream.value(me)),
        erpAccessProvider.overrideWithValue(ErpAccess.fromMap({'sales': 'own', 'quotes': true})),
        allClientsProvider.overrideWith((ref) => Stream.value([client])),
        usersProvider.overrideWith((ref) => Stream.value(const [me])),
        erpProductsProvider.overrideWith((ref) => Stream.value(products)),
        erpProductsMetaProvider.overrideWith((ref) => Stream.value(meta)),
        odooLinkProvider.overrideWith((ref, id) async => [(id: 9413, name: 'Jumana Kitchens')]),
      ],
      child: MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const QuoteFormScreen(clientId: 'c1'),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder productBoxes() => find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Product');

  for (final (w, lang) in [(1400.0, 'en'), (390.0, 'en'), (1400.0, 'ar')]) {
    testWidgets('form renders at $w $lang', (tester) async {
      final errors = <String>[];
      final old = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.toString());
      await pump(tester, w, lang);
      FlutterError.onError = old;
      expect(errors, isEmpty, reason: errors.join('\n---\n'));
      expect(find.text('Jumana Kitchens'), findsWidgets);
      expect(find.textContaining('All products must be paid in full'), findsOneWidget); // template terms
    });
  }

  testWidgets('picking a product fills its price; Tab on the last box adds a line; sections and notes', (tester) async {
    await pump(tester, 1400, 'en');
    await tester.enterText(productBoxes().first, 'kar beyaz');
    await tester.pumpAndSettle();
    await tester.tap(find.text('[066] SW 066 Kar Beyaz MFC 280*210*18').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '260'), findsOneWidget);
    expect(find.text('260.00'), findsOneWidget); // subtotal of 1 × 260

    // Tab from the discount box of the last line → a new product line.
    final discount = find.byWidgetPredicate((w) => w is TextField && w.decoration?.suffixText == '%');
    await tester.tap(discount.first);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(productBoxes(), findsNWidgets(2));

    await tester.tap(find.text('Add a section'));
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Section title, e.g. Kitchen'), findsOneWidget);
    await tester.tap(find.text('Add a note'));
    await tester.tap(find.text('Add description').first);
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Description (shown under the product)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Valid until and Customer reference are the same size', (tester) async {
    await pump(tester, 1400, 'en');
    Size sizeOf(String label) => tester.getSize(find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == label));
    expect(sizeOf('Valid until'), sizeOf('Customer reference'));
  });

  testWidgets('a section can be dragged above the product', (tester) async {
    await pump(tester, 1400, 'en');
    await tester.tap(find.text('Add a section'));
    await tester.pumpAndSettle();
    final section = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Section title, e.g. Kitchen');
    await tester.enterText(section, 'Kitchen');
    expect(tester.getTopLeft(section).dy, greaterThan(tester.getTopLeft(productBoxes().first).dy));
    // Drag the section's handle (the last one) up above the product line.
    final handles = find.byIcon(Icons.drag_indicator);
    expect(handles, findsNWidgets(2));
    final g = await tester.startGesture(tester.getCenter(handles.last));
    await tester.pump(const Duration(milliseconds: 50));
    for (var k = 0; k < 15; k++) {
      await g.moveBy(const Offset(0, -10));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await g.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(section).dy, lessThan(tester.getTopLeft(productBoxes().first).dy));
    expect(tester.takeException(), isNull);
  });
}
