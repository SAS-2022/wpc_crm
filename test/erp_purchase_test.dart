import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/accounting/erp_accounting.dart' show AgingBucket;
import 'package:wpc_crm/features/erp/kit/erp_spec.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
import 'package:wpc_crm/l10n/app_localizations_en.dart';

final l10n = AppLocalizationsEn();
final today = DateTime(2026, 12, 14);
String money(double v, String c) => '$v $c';
String day(DateTime? d) => '$d';

ErpPurchaseOrder po(int id,
        {String state = 'purchase', String day = '2026-12-03', String receipt = 'full', String invoice = 'invoiced',
        double untaxedSar = 100, double toReceive = 0, double toBill = 0, String currency = 'SAR', String? planned,
        int vendorId = 7, String vendor = 'Starwood', int company = 1, List<Map<String, Object?>> files = const []}) =>
    ErpPurchaseOrder({
      'id': id, 'name': 'P$id', 'state': state, 'day': day, 'ordered': '$day 08:00:00', 'receiptStatus': receipt,
      'invoiceStatus': invoice, 'untaxedSar': untaxedSar, 'totalSar': untaxedSar * 1.15, 'total': untaxedSar * 1.15,
      'currency': currency, 'toReceiveSar': toReceive, 'toBillSar': toBill, 'planned': planned, 'vendorId': vendorId,
      'vendor': vendor, 'companyId': company, 'files': files, 'buyer': 'Wissam',
    });

ErpVendorBill bill(int id,
        {String state = 'posted', String pay = 'not_paid', double residual = 100, String due = '2026-12-20', bool refund = false,
        int vendorId = 7, String origin = '', int company = 1}) =>
    ErpVendorBill({
      'id': id, 'name': 'BILL/$id', 'state': state, 'paymentState': pay, 'residualSar': residual, 'residual': residual,
      'total': 200, 'totalSar': 200, 'due': due, 'day': '2026-11-01', 'refund': refund, 'vendorId': vendorId,
      'vendor': 'Starwood', 'origin': origin, 'companyId': company,
    });

void main() {
  test('purchase order states: RFQ, to receive, to bill, late, foreign', () {
    expect(po(1, state: 'draft').isRfq, isTrue);
    expect(po(1, state: 'to approve').isRfq, isTrue);
    expect(po(1).isConfirmed, isTrue);
    final open = po(2, receipt: 'partial', invoice: 'to invoice', planned: '2026-12-10 09:00:00');
    expect(open.toReceive, isTrue);
    expect(open.toBill, isTrue);
    expect(open.lateOn(today), isTrue);
    expect(po(3, receipt: 'pending', planned: '2026-12-14 09:00:00').lateOn(today), isFalse);
    expect(po(4, state: 'draft', receipt: 'pending').toReceive, isFalse);
    expect(po(5, currency: 'EUR').foreign, isTrue);
  });

  test('vendor bills: open, overdue, refunds owe the other way, PO names from the source', () {
    expect(bill(1).isOpen, isTrue);
    expect(bill(1, due: '2026-12-13').overdueOn(today), isTrue);
    expect(bill(1, due: '2026-12-14').overdueOn(today), isFalse);
    expect(bill(2, residual: 0, pay: 'paid').isOpen, isFalse);
    expect(bill(3, state: 'draft').isOpen, isFalse);
    expect(bill(4, refund: true, residual: 30).owedSar, -30);
    expect(bill(4, refund: true, due: '2026-01-01').overdueOn(today), isFalse);
    expect(bill(5, origin: 'P00551, P00560').poNames, ['P00551', 'P00560']);
  });

  test('purchase order list: filters, RFQs and cancelled hidden until ticked, counts match', () {
    final rows = [
      po(1),
      po(2, receipt: 'pending', toReceive: 50, planned: '2026-12-01 09:00:00'),
      po(3, invoice: 'to invoice', toBill: 80, currency: 'EUR'),
      po(4, state: 'draft', receipt: 'pending'),
      po(5, state: 'cancel'),
      po(6, files: [{'id': 1, 'name': 'pi.pdf', 'type': 'application/pdf', 'size': 10}]),
    ];
    final spec = purchaseOrderSpec(l10n, today: today, money: money, day: day);
    Set<int> ids(Set<String> f) => {for (final o in applyErpView(spec, rows, ErpView(filters: f), today).rows) o.id};
    expect(ids({}), {1, 2, 3, 6});
    expect(ids({'toReceive'}), {2});
    expect(ids({'late'}), {2});
    expect(ids({'toBill'}), {3});
    expect(ids({'foreign'}), {3});
    expect(ids({'files'}), {6});
    expect(ids({'rfq'}), {4});
    expect(ids({'cancelled'}), {5});
    final res = applyErpView(spec, rows, const ErpView(), today);
    expect(res.counts['toReceive'], 1);
    expect(res.counts['rfq'], 1);
  });

  test('vendor bill list: unpaid, overdue, refunds; drafts hidden until ticked', () {
    final rows = [
      bill(1),
      bill(2, due: '2026-11-01'),
      bill(3, refund: true),
      bill(4, state: 'draft'),
      bill(5, residual: 0, pay: 'paid'),
    ];
    final spec = vendorBillSpec(l10n, today: today, money: money, day: day);
    Set<int> ids(Set<String> f) => {for (final b in applyErpView(spec, rows, ErpView(filters: f), today).rows) b.id};
    expect(ids({}), {1, 2, 3, 5});
    expect(ids({'unpaid'}), {1, 2});
    expect(ids({'overdue'}), {2});
    expect(ids({'refunds'}), {3});
    expect(ids({'drafts'}), {4});
    expect(applyErpView(spec, rows, const ErpView(), today).counts['refunds'], 1);
  });

  test('vendorRows: purchased in the period, open amounts as of today, refunds lower what we owe', () {
    final rows = vendorRows(
      [
        po(1, untaxedSar: 100),
        po(2, day: '2025-01-01', untaxedSar: 999, toReceive: 40),
        po(3, state: 'draft', untaxedSar: 500),
        po(4, vendorId: 8, vendor: 'Gizir', untaxedSar: 300, currency: 'EUR'),
      ],
      [bill(1, residual: 100, due: '2026-12-01'), bill(2, refund: true, residual: 30), bill(3, vendorId: 9, residual: 10)],
      today,
      from: DateTime(2026, 1, 1),
      to: today,
    );
    expect(rows.map((r) => r.vendor), ['Gizir', 'Starwood', 'Starwood']);
    final sw = rows.firstWhere((r) => r.vendorId == 7);
    expect(sw.orders, 1);
    expect(sw.purchasedSar, 100);
    expect(sw.toReceiveSar, 40);
    expect(sw.owedSar, 70);
    expect(sw.overdueSar, 100);
    expect(sw.lastOrder, DateTime(2026, 12, 3));
    expect(rows.first.currencies, {'EUR'});
    expect(rows.firstWhere((r) => r.vendorId == 9).owedSar, 10);
  });

  test('purchaseOverview: month, payables by bucket, late receipts, company filter', () {
    final ov = purchaseOverview(
      [po(1, untaxedSar: 100), po(2, day: '2026-11-20', untaxedSar: 50), po(3, receipt: 'pending', toReceive: 20, company: 4), po(4, state: 'sent')],
      [
        erpReceiptOf({'id': 1, 'name': 'WH/IN/1', 'state': 'assigned', 'scheduled': '2026-12-10 09:00:00', 'companyId': 1, 'vendor': 'Starwood'}),
        erpReceiptOf({'id': 2, 'name': 'WH/IN/2', 'state': 'done', 'scheduled': '2026-12-01 09:00:00', 'companyId': 1}),
      ],
      [bill(1, due: '2026-12-20'), bill(2, due: '2026-11-30', residual: 40), bill(3, due: '2026-08-01', residual: 5), bill(4, refund: true, residual: 10)],
      [
        ErpLandedCost({'id': 1, 'name': 'LC/1', 'state': 'done', 'day': '2026-12-02', 'amount': 700, 'poIds': [1], 'companyId': 1}),
        ErpLandedCost({'id': 2, 'name': 'LC/2', 'state': 'draft', 'day': '2026-12-03', 'amount': 99, 'companyId': 1}),
      ],
      today,
    );
    expect(ov.purchasedThisMonth, 100 + 0.0 + 100); // P1 + P3 (both this month); P2 last month, P4 an RFQ
    expect(ov.ordersThisMonth, 2);
    expect(ov.toReceive.map((o) => o.id), [3]);
    expect(ov.owed, 100 + 40 + 5 - 10);
    expect(ov.overdue, 45);
    expect(ov.payables[AgingBucket.current], 90);
    expect(ov.payables[AgingBucket.d30], 40);
    expect(ov.payables[AgingBucket.older], 5);
    expect(ov.lateReceipts.map((r) => r.id), [1]);
    expect(ov.readyReceipts.map((r) => r.id), [1]);
    expect(ov.landedThisMonth, 700);
    expect(ov.rfqs.map((o) => o.id), [4]);
    final c4 = purchaseOverview([po(1), po(3, receipt: 'pending', toReceive: 20, company: 4)], const [], const [], const [], today, companyId: 4);
    expect(c4.toReceive.map((o) => o.id), [3]);
    expect(c4.ordersThisMonth, 1);
  });

  test('landed costs of an order, oldest first; receipts read as vendor deliveries', () {
    final all = [
      ErpLandedCost({'id': 1, 'day': '2026-12-05', 'poIds': [1, 2]}),
      ErpLandedCost({'id': 2, 'day': '2026-12-01', 'poIds': [1]}),
      ErpLandedCost({'id': 3, 'day': '2026-12-01', 'poIds': [3]}),
      ErpLandedCost({'id': 4, 'day': '2026-12-01', 'poIds': [1], 'gone': true}),
    ];
    expect(landedCostsOfOrder(all, 1).map((c) => c.id), [2, 1]);
    final r = erpReceiptOf({'id': 9, 'vendor': 'Starwood', 'vendorId': 7, 'purchaseId': 3, 'purchaseName': 'P3'});
    expect(r.customer, 'Starwood');
    expect(r.purchaseId, 3);
    expect(r.purchaseName, 'P3');
  });
}
