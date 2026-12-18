import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/features/erp/erp_access_providers.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/products/erp_products_repository.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
import 'package:wpc_crm/features/erp/purchase/erp_receive.dart';
import 'package:wpc_crm/features/erp/purchase/erp_receive_screens.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

// Renders the receive page (no Firebase): phone and web, EN / AR.
void main() {
  final receipt = erpReceiptOf({
    'id': 14280, 'name': 'WH SC/IN/00279', 'state': 'confirmed', 'scheduled': '2026-12-20 09:00:00',
    'vendor': 'Wood Panels Co', 'purchaseId': 644, 'purchaseName': 'P00633 (WPC test – direct PO)',
    'warehouse': 'Service Center - سرفس سنتر', 'qty': 4, 'moveCount': 2, 'writeDate': '2026-12-17 07:50:57',
    'moves': [
      {'id': 57246, 'product': 'PVC 002 EG Siyah Bute 1.0*22', 'ref': '002', 'demand': 2, 'done': 0, 'uom': 'm'},
      {'id': 57247, 'product': 'SW 062 Vizon Kumas Tekstil SFine MFC 280*210*18', 'ref': '062', 'demand': 2, 'done': 0, 'uom': 'Sheet'},
    ],
  });

  for (final (w, lang, canReceive) in [(360.0, 'en', true), (360.0, 'ar', true), (1400.0, 'en', true), (390.0, 'en', false)]) {
    testWidgets('receive page at $w $lang (receives: $canReceive)', (tester) async {
      tester.view.physicalSize = Size(w, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          erpAccessProvider.overrideWithValue(ErpAccess.fromMap({'stock': 'all', 'receives': canReceive})),
          testReceiptProvider.overrideWith((ref, id) => Stream.value(receipt)),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ReceiveScreen(receiptId: 14280),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l10n.receiveValidate), canReceive ? findsOneWidget : findsNothing);
      expect(find.text(l10n.receiveViewOnly), canReceive ? findsNothing : findsOneWidget);
      // Boxes start at the ordered quantity.
      if (canReceive) expect(find.widgetWithText(TextField, '2'), findsNWidgets(2));
    });
  }

  final received = erpReceiptOf({
    'id': 14280, 'name': 'WH SC/IN/00279', 'state': 'done', 'doneAt': '2026-12-17 09:00:00',
    'vendor': 'Wood Panels Co', 'purchaseId': 644, 'purchaseName': 'P00633', 'warehouse': 'Service Center', 'qty': 3,
    'moves': [
      {'id': 57246, 'product': 'PVC 002 EG Siyah Bute 1.0*22', 'demand': 2, 'done': 2, 'returned': 0.5, 'uom': 'm'},
      {'id': 57247, 'product': 'SW 062 Vizon Kumas Tekstil SFine MFC 280*210*18', 'demand': 1, 'done': 1, 'uom': 'Sheet'},
    ],
  });
  final aReturn = erpReceiptOf({
    'id': 14290, 'name': 'WH SC/OUT/03600', 'state': 'done', 'doneAt': '2026-12-17 10:00:00', 'isReturn': true,
    'returnOf': 'WH SC/IN/00279', 'returnOfId': 14280, 'returnReason': 'damaged', 'returnNote': 'Cracked edge',
    'vendor': 'Wood Panels Co', 'qty': 0.5,
    'moves': [{'id': 60001, 'product': 'PVC 002 EG Siyah Bute 1.0*22', 'demand': 0.5, 'done': 0.5, 'uom': 'm'}],
  });

  for (final (w, lang) in [(360.0, 'en'), (360.0, 'ar'), (1400.0, 'en')]) {
    Future<void> pump(WidgetTester tester, Widget page) async {
      tester.view.physicalSize = Size(w, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          erpAccessProvider.overrideWithValue(ErpAccess.fromMap({'stock': 'all', 'receives': true})),
          testReceiptProvider.overrideWith((ref, id) => Stream.value(id == 14290 ? aReturn : received)),
          testReturnsOfProvider.overrideWith((ref, id) => Stream.value([aReturn])),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    testWidgets('received receipt with a return at $w $lang', (tester) async {
      await pump(tester, const ReceiveScreen(receiptId: 14280));
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l10n.returnToVendor), findsOneWidget);
      expect(find.text(l10n.returnsTitle(1)), findsOneWidget);
      expect(find.text(l10n.receiveValidate), findsNothing);
    });

    testWidgets('return page at $w $lang', (tester) async {
      await pump(tester, const ReturnScreen(receiptId: 14280));
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      // Pressing return with nothing typed lists what's missing.
      await tester.tap(find.text(l10n.returnToVendor));
      await tester.pumpAndSettle();
      expect(find.text('• ${l10n.returnProblemQty}'), findsOneWidget);
      expect(find.text('• ${l10n.returnProblemReason}'), findsOneWidget);
      // At most 1.5 m can go back on the first line.
      await tester.enterText(find.byType(TextField).first, '2');
      await tester.pumpAndSettle();
      expect(find.text(l10n.returnAtMost('1.5')), findsOneWidget);
    });

    testWidgets('a return at $w $lang', (tester) async {
      await pump(tester, const ReceiveScreen(receiptId: 14290));
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l10n.returnOfReceipt('WH SC/IN/00279')), findsOneWidget);
      expect(find.text(l10n.returnToVendor), findsNothing);
    });
  }

  // Own warehouse + photos (2026-12-17).
  final meta = ErpProductsMeta({
    'warehouses': [
      {'id': 1, 'name': 'WH Riyadh', 'code': 'WHR'},
      {'id': 8, 'name': 'Service Center - سرفس سنتر', 'code': 'WH SC'},
    ],
  });
  final withPhotos = erpReceiptOf({
    'id': 14280, 'name': 'WH SC/IN/00279', 'state': 'done', 'doneAt': '2026-12-17 09:00:00',
    'vendor': 'Wood Panels Co', 'warehouse': 'Service Center - سرفس سنتر', 'qty': 2,
    'moves': [{'id': 57246, 'product': 'PVC 002', 'demand': 2, 'done': 2, 'uom': 'm'}],
    'photos': [
      {'path': 'erp_receive_photos/u/1_note.pdf', 'name': 'Delivery note.pdf', 'contentType': 'application/pdf', 'stage': 'received', 'odooId': 9, 'at': 1765958400000},
    ],
  });

  for (final (lang, warehouses) in [('en', [8]), ('ar', [8]), ('en', [1])]) {
    testWidgets('received receipt, photos, warehouses $warehouses $lang', (tester) async {
      tester.view.physicalSize = const Size(360, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          erpAccessProvider.overrideWithValue(ErpAccess.fromMap({'stock': 'all', 'receives': true, 'warehouses': warehouses})),
          erpProductsMetaProvider.overrideWith((ref) => Stream.value(meta)),
          testReceiptProvider.overrideWith((ref, id) => Stream.value(withPhotos)),
          testReturnsOfProvider.overrideWith((ref, id) => Stream.value(const [])),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ReceiveScreen(receiptId: 14280),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      final mine = warehouses.contains(8);
      expect(find.text(l10n.receivePhotosTitle(1)), findsOneWidget);
      expect(find.text('Delivery note.pdf'), findsOneWidget);
      expect(find.text(l10n.receiveAddPhoto), mine ? findsOneWidget : findsNothing);
      expect(find.text(l10n.returnToVendor), mine ? findsOneWidget : findsNothing);
      expect(find.text(l10n.receiveOtherWarehouse('Service Center - سرفس سنتر')), mine ? findsNothing : findsOneWidget);
    });
  }
}
