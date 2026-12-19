import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/features/erp/purchase/erp_landed.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
import 'package:wpc_crm/features/erp/purchase/erp_vendor_pay.dart';
import 'package:wpc_crm/features/erp/sales/erp_sales.dart';

ErpVendorBill bill(int id, {String state = 'posted', double landed = 0, List<int> lcs = const [], bool refund = false,
        String pay = 'not_paid', double residual = 100, String day = '2026-12-01'}) =>
    ErpVendorBill({
      'id': id,
      'name': 'BILL/$id',
      'state': state,
      'refund': refund,
      'paymentState': pay,
      'residual': residual,
      'day': day,
      'landedAmount': landed,
      'landedCostIds': lcs,
    });

ErpDelivery receipt(int id, {String state = 'done', int company = 1, String po = '', String done = '2026-12-01', bool ret = false}) =>
    ErpDelivery({'id': id, 'name': 'KSA/IN/$id', 'state': state, 'companyId': company, 'purchaseName': po, 'doneAt': done, 'isReturn': ret});

void main() {
  group('landed costs', () {
    test('bills waiting: posted, landed lines, no landed cost, not refunds, newest first', () {
      final list = billsWaitingForLanded([
        bill(1, landed: 500, day: '2026-11-01'),
        bill(2, landed: 500, lcs: [9]),
        bill(3, landed: 0),
        bill(4, landed: 500, state: 'draft'),
        bill(5, landed: 500, refund: true),
        bill(6, landed: 200, day: '2026-12-10'),
      ]);
      expect(list.map((b) => b.id), [6, 1]);
    });

    test('receipt options: done receipts of the company, bill POs first, one id once', () {
      final out = landedReceiptOptions(
        [receipt(1, done: '2026-12-10'), receipt(2, po: 'P00610', done: '2026-11-01'), receipt(3, company: 4), receipt(4, state: 'assigned')],
        [receipt(1, done: '2026-12-10'), receipt(5, ret: true)],
        companyId: 1,
        poNames: ['P00610'],
      );
      expect(out.map((r) => r.id), [2, 1]);
    });

    test('problems and actions', () {
      expect(landedProblems(receiptIds: {}), [LandedProblem.noReceipts]);
      expect(landedProblems(receiptIds: {1}, amounts: [10, null]), [LandedProblem.badAmount]);
      expect(landedProblems(receiptIds: {1}, amounts: [0, 5]), isEmpty);
      final draft = ErpLandedCost({'id': 1, 'state': 'draft', 'receiptIds': [3]});
      expect(landedActions(draft), (edit: true, validate: true, cancel: true));
      final noReceipts = ErpLandedCost({'id': 1, 'state': 'draft'});
      expect(landedActions(noReceipts).validate, isFalse);
      final done = ErpLandedCost({'id': 1, 'state': 'done', 'receiptIds': [3]});
      expect(landedActions(done), (edit: false, validate: false, cancel: false));
    });

    test('landed cost doc parses adjustments and lines', () {
      final c = ErpLandedCost({
        'id': 7,
        'state': 'draft',
        'writeDate': '2026-12-19 08:00:00',
        'computed': true,
        'lines': [
          {'id': 11, 'productId': 1099, 'product': 'Customs', 'amount': 1200.5, 'split': 'by_current_cost_price'},
        ],
        'adjustments': [
          {'productId': 5, 'product': 'SW 062', 'qty': 100, 'added': 600.25},
        ],
      });
      expect(c.lines.single.id, 11);
      expect(c.lines.single.name, 'Customs');
      expect(c.adjustments.single.added, 600.25);
      expect(c.writeDate, '2026-12-19 08:00:00');
      expect(c.computed, isTrue);
    });
  });

  group('vendor payments', () {
    const journals = [
      PayJournal(14, 'BSF', 'bank', 1),
      PayJournal(15, 'Cash Riyadh', 'cash', 1),
      PayJournal(99, 'EUR account', 'bank', 1, currency: 'EUR'),
      PayJournal(65, 'Bank SC', 'bank', 4),
    ];

    test('journals of the company; a journal in another currency only pays that currency', () {
      expect(journalsFor(journals, 1, currency: 'SAR').map((j) => j.id), [14, 15]);
      expect(journalsFor(journals, 1, currency: 'EUR').map((j) => j.id), [14, 15, 99]);
      expect(journalsFor(journals, 4).map((j) => j.id), [65]);
      expect(journalsFor(journals, null), isEmpty);
    });

    test('problems', () {
      expect(payProblems(journalId: null, amount: null), [PayProblem.noJournal, PayProblem.noAmount]);
      expect(payProblems(journalId: 14, amount: 101, due: 100), [PayProblem.overDue]);
      expect(payProblems(journalId: 14, amount: 50, due: 100), isEmpty);
      expect(payProblems(journalId: 14, amount: 50, needsVendor: true), [PayProblem.noVendor]);
    });

    test('pay button: posted bills with something due, not refunds, not paid', () {
      expect(billPayable(bill(1)), isTrue);
      expect(billPayable(bill(1, state: 'draft')), isFalse);
      expect(billPayable(bill(1, pay: 'paid')), isFalse);
      expect(billPayable(bill(1, pay: 'in_payment')), isFalse);
      expect(billPayable(bill(1, refund: true)), isFalse);
      expect(billPayable(bill(1, residual: 0)), isFalse);
      expect(billPayable(bill(1, pay: 'partial', residual: 40)), isTrue);
    });

    test('bill payments parse; payment doc', () {
      final b = ErpVendorBill({
        'id': 1,
        'payments': [
          {'paymentId': 10860, 'name': 'PBNK1/2026/00806', 'day': '2026-12-19', 'amount': 100, 'journal': 'BSF'},
        ],
      });
      expect(b.payments.single.paymentId, 10860);
      expect(b.payments.single.amount, 100);
      final p = ErpVendorPayment({'id': 3, 'amount': 50, 'billIds': []});
      expect(p.onAccount, isTrue);
      expect(p.currency, 'SAR');
    });
  });

  group('access', () {
    test('switches need Purchasing all and survive a round trip', () {
      final gm = ErpAccess.roleDefault(UserRole.gm);
      expect(gm.canLand, isTrue);
      expect(gm.canPayVendors, isTrue);
      final sm = ErpAccess.roleDefault(UserRole.salesManager);
      expect(sm.canLand, isTrue);
      expect(sm.canPayVendors, isFalse);
      expect(ErpAccess.roleDefault(UserRole.accounting).canPayVendors, isTrue);
      expect(ErpAccess.roleDefault(UserRole.procurement).canLand, isTrue);
      expect(ErpAccess.roleDefault(UserRole.salesExec).canLand, isFalse);
      final back = ErpAccess.fromMap(gm.toMap());
      expect(back, gm);
      expect(ErpAccess.fromMap({'landed': true, 'payVendors': true}).canLand, isFalse);
    });
  });
}
