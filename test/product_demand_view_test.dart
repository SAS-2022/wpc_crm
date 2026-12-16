import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/products/product_demand.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/sales/erp_quote_screens.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

// The stock pop-up of the quotation form with the Reserved / Active
// quotations tables (no Firebase).
void main() {
  final demand = ProductDemand({
    'reserved': [
      {'warehouseId': 1, 'warehouse': 'WH Riyadh', 'kind': 'delivery', 'ref': 'WHR/OUT/03607', 'customer': 'مؤسسة فهد بن محمد الشملان للمقاولات', 'saleId': 12813, 'saleName': 'S12808', 'day': '2026-12-16', 'qty': 3, 'uom': 'Pnl'},
      {'warehouseId': 9, 'warehouse': 'Saudi Warehouse', 'kind': 'transfer', 'ref': 'KSA/STOCK/00023', 'qty': 148, 'uom': 'Pnl'},
      {'warehouseId': 10, 'warehouse': 'WH Dammam', 'kind': 'delivery', 'ref': 'WHD/OUT/00140', 'saleId': 5, 'qty': 2, 'uom': 'Pnl', 'partial': true, 'hidden': true},
    ],
    'quotations': [
      {'orderId': 12786, 'name': 'S12781', 'customer': 'Modern cube', 'salesperson': 'Ali El Ghaeb', 'validity': '2026-12-29', 'qty': 8, 'uom': 'Pnl'},
      {'orderId': 12733, 'name': 'S12728', 'customer': 'Lamsa', 'salesperson': 'Sami Mansour', 'qty': 6, 'uom': 'Pnl'},
    ],
    'at': DateTime.now().millisecondsSinceEpoch,
  });

  final product = ErpProduct.fromMap('1372', {
    'name': 'SW 293 Sepet Derin MFC 280*210*18', 'displayName': '[293] SW 293 Sepet Derin MFC 280*210*18',
    'uom': 'Pnl', 'storable': true, 'saleOk': true,
    'stock': {'1': {'onHand': 11, 'free': 7}, '10': {'onHand': 6, 'free': 2}, '9': {'onHand': 148, 'free': 0}},
  });
  final meta = ErpProductsMeta({
    'warehouses': [{'id': 1, 'name': 'WH Riyadh', 'code': 'WHR', 'company': 1}, {'id': 10, 'name': 'WH Dammam', 'code': 'WHD', 'company': 1}, {'id': 9, 'name': 'Saudi Warehouse', 'code': 'KSA', 'company': 1}],
  });

  for (final (w, lang) in [(390.0, 'en'), (1400.0, 'en'), (1400.0, 'ar')]) {
    testWidgets('tables in the pop-up at $w $lang', (tester) async {
      tester.view.physicalSize = Size(w, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [productDemandProvider.overrideWith((ref, id) async => demand)],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showQuoteStockDialog(context, product, meta, 1),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (lang == 'en') {
        expect(find.text('Reserved'), findsNWidgets(2)); // stock column + table title
        expect(find.text('Active quotations (2)'), findsOneWidget);
        expect(find.text('Total reserved'), findsOneWidget);
        expect(find.text('Total quoted'), findsOneWidget);
        expect(find.text('KSA/STOCK/00023'), findsNothing); // internal transfer left out
        expect(find.text("Another salesperson's customer"), findsOneWidget);
        expect(find.text('5'), findsOneWidget); // 3 + 2 reserved for clients
        expect(find.text('14'), findsOneWidget); // 8 + 6 quoted
      }
    });
  }
}
