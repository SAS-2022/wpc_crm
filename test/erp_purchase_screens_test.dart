import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase_repository.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase_screens.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

// Renders the Purchasing pages with mirror data (no Firebase).
void main() {
  final now = DateTime.now();
  String d(int daysAgo) => now.subtract(Duration(days: daysAgo)).toIso8601String().substring(0, 10);
  final orders = [
    for (var i = 1; i <= 12; i++)
      ErpPurchaseOrder({
        'id': i, 'name': 'P0055$i', 'state': i == 12 ? 'draft' : 'purchase', 'day': d(i * 3), 'ordered': '${d(i * 3)} 08:00:00',
        'planned': '${d(i)} 08:00:00', 'receiptStatus': i.isEven ? 'pending' : 'full', 'invoiceStatus': i % 3 == 0 ? 'to invoice' : 'invoiced',
        'vendor': i.isEven ? 'Starwood Orman Urunleri' : 'Gizir Panel', 'vendorId': i.isEven ? 7 : 8, 'buyer': 'Wissam',
        'untaxed': 1000.0 * i, 'tax': 150.0 * i, 'total': 1150.0 * i, 'currency': i == 3 ? 'EUR' : 'SAR',
        'untaxedSar': 1000.0 * i, 'totalSar': 1150.0 * i, 'toReceiveSar': i.isEven ? 500.0 : 0, 'toBillSar': i % 3 == 0 ? 300.0 : 0,
        'companyId': 1, 'company': 'Wood Panels Co', 'billIds': [i], 'receiptIds': [i], 'hasPdf': i == 1,
        'files': [if (i == 1) {'id': 5, 'name': 'proforma invoice.pdf', 'type': 'application/pdf', 'size': 120000, 'at': d(3)}],
        'lines': [
          {'product': '[SW-291-18] Starwood 291 MFC 280*210*18', 'qty': 40, 'received': 20, 'billed': 20, 'priceUnit': 95.5, 'subtotal': 3820, 'uom': 'Sheet'},
        ],
      }),
  ];
  final receipts = [
    for (var i = 1; i <= 4; i++)
      erpReceiptOf({
        'id': i, 'name': 'WHR/IN/0000$i', 'state': i == 1 ? 'assigned' : 'done', 'scheduled': '${d(i)} 08:00:00', 'day': d(i),
        'vendor': 'Starwood', 'vendorId': 7, 'purchaseId': i, 'purchaseName': 'P0055$i', 'warehouse': 'WH Riyadh', 'qty': 40, 'companyId': 1,
        'moves': [{'product': 'Starwood 291', 'qty': 40, 'done': 40, 'uom': 'Sheet'}],
      }),
  ];
  final bills = [
    for (var i = 1; i <= 6; i++)
      ErpVendorBill({
        'id': i, 'name': 'BILL/2026/12/000$i', 'state': 'posted', 'paymentState': i.isEven ? 'paid' : 'not_paid', 'day': d(i * 10),
        'due': d(i * 5), 'vendor': 'Starwood', 'vendorId': 7, 'origin': 'P0055$i', 'total': 1150.0 * i, 'residual': i.isEven ? 0 : 1150.0 * i,
        'totalSar': 1150.0 * i, 'residualSar': i.isEven ? 0 : 1150.0 * i, 'currency': 'SAR', 'companyId': 1, 'refund': i == 5,
        'lines': [{'name': 'Starwood 291', 'qty': 40, 'priceUnit': 95.5, 'subtotal': 3820}],
      }),
  ];
  final landed = [
    for (var i = 1; i <= 3; i++)
      ErpLandedCost({
        'id': i, 'name': 'LC/2026/000$i', 'state': 'done', 'day': d(i), 'amount': 2500.0 * i, 'costTypes': ['Customs', 'Freight'],
        'lines': [{'product': 'Customs', 'amount': 2500.0 * i, 'split': 'by_current_cost_price'}], 'billId': 1, 'billName': 'BILL/2026/12/0001',
        'poIds': [1], 'poNames': ['P00551'], 'receiptIds': [1], 'receiptNames': ['WHR/IN/00001'], 'companyId': 1,
      }),
  ];

  Future<void> pump(WidgetTester tester, Widget page, double w, String lang) async {
    tester.view.physicalSize = Size(w, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        erpPurchaseOrdersProvider.overrideWith((ref) => Stream.value(orders)),
        erpPurchaseOrderProvider.overrideWith((ref, id) => Stream.value(orders.where((o) => o.id == id).firstOrNull)),
        erpReceiptsProvider.overrideWith((ref) => Stream.value(receipts)),
        erpReceiptProvider.overrideWith((ref, id) => Stream.value(receipts.where((r) => r.id == id).firstOrNull)),
        erpVendorBillsProvider.overrideWith((ref) => Stream.value(bills)),
        erpVendorBillProvider.overrideWith((ref, id) => Stream.value(bills.where((b) => b.id == id).firstOrNull)),
        erpLandedCostsProvider.overrideWith((ref) => Stream.value(landed)),
        erpPurchaseMetaProvider.overrideWith((ref) => Stream.value((orders: now, receipts: now, bills: now, landed: now))),
      ],
      child: MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final (w, lang) in [(390.0, 'en'), (1400.0, 'en'), (1400.0, 'ar')]) {
    testWidgets('overview at $w $lang', (tester) async {
      await pump(tester, const ErpPurchaseOverviewScreen(), w, lang);
      expect(find.text(lang == 'en' ? 'Purchasing' : 'المشتريات'), findsWidgets);
    });
    for (final kind in ErpPurchaseListKind.values) {
      testWidgets('list $kind at $w $lang', (tester) async {
        await pump(tester, ErpPurchaseListScreen(kind: kind), w, lang);
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('record pages at $w $lang', (tester) async {
      await pump(tester, const ErpPurchaseOrderScreen(orderId: 1), w, lang);
      expect(find.text('P00551'), findsWidgets);
      for (final tab in lang == 'en' ? ['Receipts (1)', 'Files (1)', 'Details'] : <String>[]) {
        await tester.tap(find.textContaining(tab.split(' (').first).last);
        await tester.pumpAndSettle();
      }
      await pump(tester, const ErpReceiptScreen(receiptId: 1), w, lang);
      expect(find.text('WHR/IN/00001'), findsWidgets);
      await pump(tester, const ErpVendorBillScreen(billId: 1), w, lang);
      expect(find.text('BILL/2026/12/0001'), findsWidgets);
      await pump(tester, const ErpLandedCostScreen(costId: 1), w, lang);
      expect(find.text('LC/2026/0001'), findsWidgets);
      await pump(tester, const ErpVendorScreen(vendorKey: '7'), w, lang);
      expect(find.text('Starwood Orman Urunleri'), findsWidgets);
    });
  }
}
