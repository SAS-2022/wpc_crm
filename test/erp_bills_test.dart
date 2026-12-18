import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/features/erp/erp_access_providers.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/products/erp_products_repository.dart';
import 'package:wpc_crm/features/erp/purchase/erp_bill_screens.dart';
import 'package:wpc_crm/features/erp/purchase/erp_bills.dart';
import 'package:wpc_crm/features/erp/purchase/erp_po.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart' show OdooLine;
import 'package:wpc_crm/l10n/app_localizations.dart';

// Vendors and vendor bills on the Odoo TEST copy (2026-12-18): the form
// checks (same rules as functions/odooVendors.js / odooBills.js), where a bill
// from a PO starts, the actions per state, the access switch, and the bill
// form rendered (no Firebase).
void main() {
  group('vendorProblems', () {
    test('name, Saudi VAT, email', () {
      expect(vendorProblems(const VendorDraft(name: 'Al Noor', vat: '300123456789003')), isEmpty);
      expect(vendorProblems(const VendorDraft(name: 'A')), [VendorProblem.noName]);
      expect(vendorProblems(const VendorDraft(name: 'Al Noor', vat: '1234')), [VendorProblem.badVat]);
      // Foreign VAT numbers aren't checked.
      expect(vendorProblems(const VendorDraft(name: 'Cleaf', vat: '01234567890', country: 'IT')), isEmpty);
      expect(vendorProblems(const VendorDraft(name: 'Al Noor', email: 'nope')), [VendorProblem.badEmail]);
    });

    test('toMap trims', () {
      final m = const VendorDraft(name: ' Al Noor ', city: ' Riyadh ', currency: 'EUR').toMap();
      expect(m['name'], 'Al Noor');
      expect(m['city'], 'Riyadh');
      expect(m['currency'], 'EUR');
      expect(m['country'], 'SA');
    });
  });

  group('vendor checks (= functions/odooVendors.js)', () {
    test('VAT and CR lengths', () {
      expect(vendorProblems(const VendorDraft(name: 'Al Noor', vat: '3001234567890033')), [VendorProblem.badVat]);
      expect(vendorProblems(const VendorDraft(name: 'Al Noor', cr: '1010123456')), isEmpty);
      expect(vendorProblems(const VendorDraft(name: 'Al Noor', cr: '101012345')), [VendorProblem.badCr]);
      expect(vendorProblems(const VendorDraft(name: 'Cleaf', vat: 'it 0123 4567 890', cr: 'MI-123456', country: 'IT')), isEmpty);
      expect(vendorProblems(VendorDraft(name: 'Cleaf', vat: 'X' * 21, country: 'IT')), [VendorProblem.badVat]);
      expect(vendorVatMax('SA'), 15);
      expect(vendorCrMax('SA'), 10);
    });

    test('phones', () {
      expect(vendorPhone('050 123 4567', 'SA'), '+966501234567');
      expect(vendorPhone('٠٥٠١٢٣٤٥٦٧', 'SA'), '+966501234567');
      expect(vendorPhone('+966 50 123 4567', 'SA'), '+966501234567');
      expect(vendorPhone('011 234 5678', 'SA'), '+966112345678');
      expect(vendorPhone('920012345', 'SA'), '920012345');
      expect(vendorPhone('+971 4 123 4567', 'SA'), '+97141234567');
      expect(vendorPhoneProblem('04 123 4567', 'AE'), VendorProblem.phoneNeedsCode);
      expect(vendorPhoneProblem('04 123 4567', 'AE', mobileOnly: true), VendorProblem.mobileNeedsCode);
      expect(vendorPhoneProblem('0501234', 'SA'), VendorProblem.badPhone);
      expect(vendorPhoneProblem('011 234 5678', 'SA', mobileOnly: true), VendorProblem.badMobile);
      expect(vendorProblems(const VendorDraft(name: 'Al Noor', phone: '123', mobile: '0112345678')),
          [VendorProblem.badPhone, VendorProblem.badMobile]);
    });

    test('email', () {
      expect(vendorEmailValid(' Sales@Vendor.com.sa '), isTrue);
      for (final bad in ['a@b', 'a b@c.com', 'a@@c.com', 'a@c..com', '.a@c.com', 'a@c.c', 'a@-c.com']) {
        expect(vendorEmailValid(bad), isFalse, reason: bad);
      }
    });

    test('bank', () {
      for (final i in ['SA82550000000R1213300188', 'SA1480000349608013206438', 'SA0380000000608010167519', 'DE89370400440532013000']) {
        expect(ibanValid(i), isTrue, reason: i);
      }
      expect(ibanValid('SA0380000000608010167518'), isFalse);
      expect(saudiBankOf('sa03 8000 0000 6080 1016 7519'), ('Al Rajhi Bank', 'RJHISARI'));
      expect(vendorBankProblems(const VendorBank(), 'SA'), isEmpty);
      expect(vendorBankProblems(const VendorBank(bankName: 'X'), 'SA'), [VendorProblem.noAccount]);
      expect(vendorBankProblems(const VendorBank(account: '123456789'), 'SA'), [VendorProblem.badIban]);
      expect(vendorBankProblems(const VendorBank(account: '6222 0212 3456 7890', bic: 'ICBKCNBJ'), 'CN'), isEmpty);
      expect(vendorBankProblems(const VendorBank(account: '6222021234567890', bic: 'ICB'), 'CN'), [VendorProblem.badBic]);
      expect(const VendorDraft(name: 'V', bank: VendorBank(account: 'SA03')).toMap()['bank'], isA<Map>());
      expect(const VendorDraft(name: 'V').toMap().containsKey('bank'), isFalse);
    });
  });

  group('billProblems', () {
    final day = DateTime(2026, 12, 18);
    const line = BillLineDraft(productId: 9, qty: 2, price: 10);
    test('a free bill needs a vendor and a company', () {
      expect(billProblems(fromOrder: false, vendorId: 70, companyId: 1, billDate: day, lines: [line]), isEmpty);
      expect(billProblems(fromOrder: false, vendorId: null, companyId: 2, billDate: day, lines: [line]),
          [BillProblem.noVendor, BillProblem.noCompany]);
      expect(billProblems(fromOrder: true, vendorId: null, companyId: null, billDate: day, lines: [line]), isEmpty);
    });
    test('dates and lines', () {
      expect(billProblems(fromOrder: true, vendorId: null, companyId: null, billDate: null, lines: [line]), [BillProblem.noDate]);
      expect(billProblems(fromOrder: true, vendorId: null, companyId: null, billDate: day, dueDate: DateTime(2026, 12, 1), lines: [line]),
          [BillProblem.dueBeforeBill]);
      expect(billProblems(fromOrder: true, vendorId: null, companyId: null, billDate: day, lines: []), [BillProblem.noLines]);
      expect(
        billProblems(fromOrder: true, vendorId: null, companyId: null, billDate: day, lines: [
          const BillLineDraft(qty: 0, price: 1, description: 'x'),
          const BillLineDraft(qty: 1, price: null, description: 'x'),
          const BillLineDraft(qty: 1, price: 1),
        ]),
        [BillProblem.badQty, BillProblem.badPrice, BillProblem.noProduct],
      );
    });
    test('toMap sends only what the line has', () {
      expect(const BillLineDraft(poLineId: 5, qty: 2, price: 10).toMap(), {'poLineId': 5, 'qty': 2.0, 'price': 10.0});
      expect(const BillLineDraft(description: ' Freight ', qty: 1, price: 50).toMap(), {'description': 'Freight', 'qty': 1.0, 'price': 50.0});
    });
  });

  final order = ErpPurchaseOrder({
    'id': 644, 'name': 'P00633', 'state': 'purchase', 'vendor': 'Wood Panels Co', 'vendorId': 1, 'company': 'Wood Panels Co', 'companyId': 1,
    'currency': 'SAR', 'test': true, 'writeDate': '2026-12-17 07:50:57',
    'lines': [
      {'id': 501, 'productId': 9, 'product': 'PVC 002 EG Siyah Bute 1.0*22', 'qty': 2, 'received': 2, 'billed': 0, 'toBill': 2, 'priceUnit': 3.5, 'uom': 'm'},
      {'id': 502, 'productId': 10, 'product': 'SW 062 Vizon MFC 280*210*18', 'qty': 2, 'received': 1, 'billed': 1, 'toBill': 0, 'priceUnit': 120, 'uom': 'Sheet'},
      {'id': 503, 'kind': 'section', 'description': 'Panels'},
    ],
  });

  test('billStartLines: product lines at what Odoo still expects to bill', () {
    final s = billStartLines(order);
    expect(s.map((x) => (x.line.lineId, x.qty)), [(501, 2.0), (502, 0.0)]);
    expect(billsTooMuch(order.lines[0], 2), isFalse);
    expect(billsTooMuch(order.lines[0], 3), isTrue);
    expect(billsTooMuch(order.lines[1], 1), isTrue);
  });

  test('billActions follow the bill state', () {
    expect(billActions('draft', 'not_paid'), (edit: true, post: true, cancel: true, toDraft: false, creditNote: false));
    expect(billActions('posted', 'not_paid'), (edit: false, post: false, cancel: false, toDraft: true, creditNote: true));
    expect(billActions('posted', 'not_paid', refund: true).creditNote, isFalse);
    expect(billActions('posted', 'partial').toDraft, isFalse);
    expect(billActions('cancel', '').toDraft, isTrue);
  });

  test('credit notes: start lines from a PO, what is left of a bill, notes of a bill', () {
    final returned = ErpPurchaseOrder({
      'id': 645, 'name': 'P00634', 'state': 'purchase', 'vendorId': 1, 'companyId': 1,
      'lines': [
        {'id': 601, 'productId': 9, 'product': 'PVC', 'qty': 2, 'received': 1, 'billed': 2, 'toBill': -1, 'priceUnit': 3.5, 'uom': 'm'},
        {'id': 602, 'productId': 10, 'product': 'SW 062', 'qty': 2, 'received': 2, 'billed': 2, 'toBill': 0, 'priceUnit': 120, 'uom': 'Sheet'},
      ],
    });
    expect(refundStartLines(returned).map((x) => (x.line.lineId, x.qty)), [(601, 1.0), (602, 0.0)]);
    expect(orderNeedsCreditNote(returned), isTrue);
    expect(orderNeedsCreditNote(order), isFalse);

    final billLines = [
      OdooLine({'id': 9001, 'description': 'P00633: SW 062', 'qty': 3}),
      OdooLine({'id': 9002, 'description': 'Freight', 'qty': 1}),
    ];
    expect(creditLeft(billLines, const []), {9001: 3.0, 9002: 1.0});
    expect(creditLeft(billLines, [OdooLine({'description': 'P00633: SW 062', 'qty': 2})]), {9001: 1.0, 9002: 1.0});

    final all = [
      ErpVendorBill({'id': 1, 'refund': true, 'reversedId': 82740, 'state': 'posted'}),
      ErpVendorBill({'id': 2, 'refund': true, 'reversedId': 82740, 'state': 'cancel'}),
      ErpVendorBill({'id': 3, 'refund': true, 'reversedId': 1, 'state': 'draft'}),
      ErpVendorBill({'id': 4, 'reversedId': 82740, 'state': 'posted'}),
    ];
    expect(creditNotesOf(82740, all).map((b) => b.id), [1]);
    expect(const BillLineDraft(fromLineId: 9001, qty: 1, price: 2).toMap(), {'fromLineId': 9001, 'qty': 1.0, 'price': 2.0});
  });

  test('vendor payment terms: per company, sent only when the list was read', () {
    final v = TestVendor({'id': 5, 'name': 'X', 'paymentTerms': {'1': {'id': 21, 'name': '30 Days'}, '4': null}});
    expect(v.paymentTerms['1'], (id: 21, name: '30 Days'));
    expect(v.draft.paymentTerms, {'1': 21, '4': null});
    expect(const VendorDraft(name: 'X').toMap().containsKey('paymentTerms'), isFalse);
    expect(const VendorDraft(name: 'X', paymentTerms: {'1': 21, '4': null}).toMap()['paymentTerms'], {'1': 21, '4': null});
    const terms = [PaymentTerm(11, 'Bank Transfer', 1), PaymentTerm(32, 'Bank Transfer', 4), PaymentTerm(99, 'Immediate', null)];
    expect(termsOfCompany(terms, 4).map((t) => t.id), [32, 99]);
  });

  test('draft bills have no Odoo number yet: shown as Draft', () {
    expect(ErpVendorBill({'name': ''}).shownName('Draft'), 'Draft');
    expect(ErpVendorBill({'name': '/'}).shownName('Draft'), 'Draft');
    expect(ErpVendorBill({'name': 'BILL/2026/12/0009'}).shownName('Draft'), 'BILL/2026/12/0009');
  });

  test('poVendors lists vendors added from WPC', () {
    final list = poVendors(const [], const [], added: [const PoVendor(10990, 'Al Noor')]);
    expect(list.map((v) => v.name), ['Al Noor']);
  });

  test('the Vendor bills switch needs Purchasing "all"; accounting gets it by default', () {
    expect(ErpAccess.fromMap({'purchasing': 'all', 'bills': true}).canBill, isTrue);
    expect(ErpAccess.fromMap({'purchasing': 'all'}).canBill, isFalse);
    expect(ErpAccess.fromMap({'bills': true}).canBill, isFalse);
    expect(ErpAccess.fromMap({'purchasing': 'all', 'bills': true}).toMap()['bills'], true);
    expect(ErpAccess.roleDefault(UserRole.accounting).canBill, isTrue);
    expect(ErpAccess.roleDefault(UserRole.gm).canBill, isTrue);
    expect(ErpAccess.roleDefault(UserRole.procurement).canBill, isFalse);
    expect(ErpAccess.full.canBill, isTrue);
  });

  for (final (w, lang) in [(360.0, 'en'), (360.0, 'ar'), (1400.0, 'en')]) {
    testWidgets('bill form from a PO at $w $lang', (tester) async {
      tester.view.physicalSize = Size(w, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          erpAccessProvider.overrideWithValue(ErpAccess.fromMap({'purchasing': 'all', 'bills': true, 'purchases': true})),
          erpTestPurchaseOrderProvider.overrideWith((ref, id) => Stream.value(order)),
          poVendorsProvider.overrideWithValue(const []),
          erpProductsProvider.overrideWith((ref) => Stream.value(const <ErpProduct>[])),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BillFormScreen(orderId: 644),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l10n.billForOrder('P00633')), findsOneWidget);
      expect(find.text(l10n.billSaveConfirm), findsOneWidget);
      // The received, unbilled line starts at 2; the billed one at 0.
      expect(find.widgetWithText(TextField, '2'), findsOneWidget);
      expect(find.widgetWithText(TextField, '0'), findsOneWidget);
    });
  }

  for (final (w, lang) in [(360.0, 'en'), (360.0, 'ar'), (1400.0, 'en')]) {
    testWidgets('vendor form at $w $lang: limits, live checks, bank found from the IBAN', (tester) async {
      tester.view.physicalSize = Size(w, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          erpAccessProvider.overrideWithValue(ErpAccess.fromMap({'purchasing': 'all', 'purchases': true})),
          testVendorsProvider.overrideWith((ref) => Stream.value(const <TestVendor>[])),
          testPaymentTermsProvider.overrideWith((ref) async => const [PaymentTerm(21, '30 Days', 1), PaymentTerm(32, 'Bank Transfer', 4)]),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const VendorFormScreen(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      Finder box(String label) => find.widgetWithText(TextField, label);
      // Saudi VAT: digits only, 15 at most.
      await tester.enterText(box(l10n.vendorVat), '3001234567890034567x');
      await tester.pump();
      expect(tester.widget<TextField>(box(l10n.vendorVat)).controller!.text, '300123456789003');
      // A wrong email shows once the box is left.
      await tester.enterText(box(l10n.vendorEmail), 'sales@vendor');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.enterText(box(l10n.vendorIban), 'sa03 8000 0000 6080 1016 7519');
      await tester.pump();
      expect(find.text(l10n.vendorBadEmail), findsOneWidget);
      expect(find.text(l10n.vendorBankFound('Al Rajhi Bank', 'RJHISARI')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (w, lang) in [(360.0, 'ar'), (1400.0, 'en')]) {
    testWidgets('credit note form from a PO at $w $lang', (tester) async {
      tester.view.physicalSize = Size(w, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final returned = ErpPurchaseOrder({
        'id': 645, 'name': 'P00634', 'state': 'purchase', 'vendor': 'Wood Panels Co', 'vendorId': 1, 'companyId': 1, 'currency': 'SAR', 'test': true,
        'lines': [
          {'id': 601, 'productId': 9, 'product': 'PVC 002', 'qty': 2, 'received': 1, 'billed': 2, 'toBill': -1, 'priceUnit': 3.5, 'uom': 'm'},
        ],
      });
      await tester.pumpWidget(ProviderScope(
        overrides: [
          erpAccessProvider.overrideWithValue(ErpAccess.fromMap({'purchasing': 'all', 'bills': true})),
          erpTestPurchaseOrderProvider.overrideWith((ref, id) => Stream.value(returned)),
          poVendorsProvider.overrideWithValue(const []),
          erpProductsProvider.overrideWith((ref) => Stream.value(const <ErpProduct>[])),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BillFormScreen(orderId: 645, refund: true),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l10n.billCreditForOrder('P00634')), findsOneWidget);
      expect(find.text(l10n.billCreditRef), findsOneWidget);
      expect(find.text(l10n.billFilesTitle(0)), findsOneWidget);
      // Billed 2, received 1: one to credit.
      expect(find.widgetWithText(TextField, '1'), findsOneWidget);
    });
  }

  testWidgets('bill form without the switch says so', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [erpAccessProvider.overrideWithValue(ErpAccess.fromMap({'purchasing': 'all'}))],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const BillFormScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.billNotAllowed), findsOneWidget);
  });
}
