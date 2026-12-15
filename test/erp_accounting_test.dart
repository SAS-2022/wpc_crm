import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/accounting/erp_accounting.dart';
import 'package:wpc_crm/features/erp/kit/erp_list_view.dart';
import 'package:wpc_crm/features/erp/kit/erp_spec.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';
import 'package:wpc_crm/l10n/app_localizations_en.dart';

final l10n = AppLocalizationsEn();
final today = DateTime(2026, 12, 14);

ErpReceivable item(int id, double residual, String due,
        {int customer = 10, String name = 'ACME', String? clientId, String sp = 'Sami', int company = 1, String type = 'out_invoice'}) =>
    ErpReceivable({
      'id': id, 'moveId': id, 'entry': 'INV/$id', 'type': type, 'day': due, 'due': due, 'residual': residual, 'amount': residual,
      'customer': name, 'customerId': customer, 'clientId': clientId, 'salesperson': sp, 'companyId': company,
      'company': company == 1 ? 'Wood Panels Co' : 'WPC Service Center',
    });

ErpInvoice invoice(int id, {String day = '2026-12-03', String due = '2026-12-20', double untaxed = 100, double residual = 0,
        bool refund = false, String state = 'posted', String pay = 'paid', int company = 1}) =>
    ErpInvoice({
      'id': id, 'name': 'INV/$id', 'refund': refund, 'state': state, 'paymentState': pay, 'day': day, 'due': due,
      'untaxed': untaxed, 'total': untaxed * 1.15, 'residual': residual, 'companyId': company, 'customer': 'ACME',
    });

ErpPayment payment(int id, double amount,
        {String day = '2026-12-05', bool inbound = true, String state = 'paid', bool matched = true, String? clientId, int? customer, List<int> invoices = const []}) =>
    ErpPayment({
      'id': id, 'name': 'P$id', 'day': day, 'amount': amount, 'inbound': inbound, 'state': state, 'matched': matched, 'companyId': 1,
      'clientId': clientId, 'customerId': customer, 'invoices': [for (final i in invoices) {'id': i, 'name': 'INV/$i'}],
    });

OdooOrder order(int id, {String state = 'sale', String invoiceStatus = 'to invoice', double untaxed = 100, double toInvoice = 0,
        String delivery = 'full', String date = '2026-11-01 08:00:00'}) =>
    OdooOrder({
      'id': id, 'name': 'S$id', 'state': state, 'invoiceStatus': invoiceStatus, 'untaxed': untaxed, 'total': untaxed * 1.15,
      'toInvoice': toInvoice, 'deliveryStatus': delivery, 'date': date, 'companyId': 1, 'lineCount': 1,
    });

void main() {
  test('aging buckets by days past due', () {
    expect(agingBucketOf(0), AgingBucket.current);
    expect(agingBucketOf(1), AgingBucket.d30);
    expect(agingBucketOf(30), AgingBucket.d30);
    expect(agingBucketOf(31), AgingBucket.d60);
    expect(agingBucketOf(90), AgingBucket.d90);
    expect(agingBucketOf(91), AgingBucket.older);
    expect(item(1, 10, '2026-12-14').daysLate(today), 0);
    expect(item(1, 10, '2026-12-13').daysLate(today), 1);
  });

  test('customerAging: one row per customer, credits lower "not due", CRM owner wins, zero balances left out', () {
    final items = [
      item(1, 100, '2026-12-20'), // not due
      item(2, 200, '2026-11-30'), // 14 days
      item(3, 300, '2026-08-01'), // >90
      item(4, -50, '2026-12-01', type: 'entry'), // unmatched payment
      item(5, 80, '2026-12-01', customer: 20, name: 'Solo', clientId: 'c2', sp: 'Odoo Sp'),
      item(6, 40, '2026-12-01', customer: 30, name: 'Zero'),
      item(7, -40, '2026-12-01', customer: 30, name: 'Zero', type: 'entry'),
    ];
    final rows = customerAging(items, today, ownerOf: (id) => id == 'c2' ? 'Eddy' : null);
    expect(rows.map((r) => r.customer), ['ACME', 'Solo']);
    final acme = rows.first;
    expect(acme.bucket(AgingBucket.current), 50);
    expect(acme.bucket(AgingBucket.d30), 200);
    expect(acme.bucket(AgingBucket.older), 300);
    expect(acme.total, 550);
    expect(acme.overdue, 500);
    expect(acme.salesperson, 'Sami');
    expect(acme.oldestDue, DateTime(2026, 8, 1));
    expect(rows[1].salesperson, 'Eddy');
    expect(customerAging(items, today, companyId: 4), isEmpty);
  });

  test('collections: overdue customers per salesperson, biggest first', () {
    final rows = collections(customerAging([
      item(1, 100, '2026-12-01'),
      item(2, 500, '2026-11-01', customer: 20, name: 'B', sp: 'Ali'),
      item(3, 70, '2026-12-30', customer: 30, name: 'C', sp: 'Ali'), // not overdue
    ], today));
    expect(rows.map((r) => r.salesperson), ['Ali', 'Sami']);
    expect(rows.first.customers.length, 1);
    expect(rows.first.overdue, 500);
  });

  test('accountingOverview: receivable, due next 30 days, this month invoiced / credit notes / collected, drafts', () {
    final items = [item(1, 100, '2026-12-20'), item(2, 200, '2026-11-01'), item(3, -30, '2026-12-01', type: 'entry')];
    final aging = customerAging(items, today);
    final ov = accountingOverview(
      [invoice(1), invoice(2, refund: true, untaxed: 20), invoice(3, day: '2026-11-03'), invoice(4, state: 'draft')],
      [payment(1, 500), payment(2, 50, inbound: false), payment(3, 900, day: '2026-11-30'), payment(4, 10, state: 'draft')],
      aging,
      items,
      today,
    );
    expect(ov.receivable, 270);
    expect(ov.overdue, 200);
    expect(ov.dueNext30, 100);
    expect(ov.invoicedThisMonth, 100);
    expect(ov.invoiceCountThisMonth, 1);
    expect(ov.creditNotesThisMonth, 20);
    expect(ov.collectedThisMonth, 450);
    expect(ov.paymentCountThisMonth, 1);
    expect(ov.unmatchedPayments, 30);
    expect(ov.drafts, 1);
  });

  test('invoice list: unpaid / overdue / credit notes; drafts and cancelled only when ticked', () {
    final spec = invoiceSpec(l10n, today: today, money: (v, c) => '$v', day: (d) => '$d');
    final rows = [
      invoice(1),
      invoice(2, pay: 'not_paid', residual: 115, due: '2026-12-01'),
      invoice(3, pay: 'partial', residual: 50, due: '2026-12-30'),
      invoice(4, refund: true),
      invoice(5, state: 'draft', pay: 'not_paid'),
      invoice(6, state: 'cancel', pay: 'not_paid'),
    ];
    ids(Set<String> f) => {for (final v in applyErpView(spec, rows, ErpView(filters: f), today).rows) v.id};
    expect(ids({}), {1, 2, 3, 4});
    expect(ids({'unpaid'}), {2, 3});
    expect(ids({'overdue'}), {2});
    expect(ids({'refunds'}), {4});
    expect(ids({'drafts'}), {5});
    expect(ids({'cancelled'}), {6});
    expect(invoiceStatuses(l10n, rows[1], today).map((s) => s.label), [l10n.erpNotPaid, l10n.odooOverdue]);
    expect(invoiceStatusRank(rows[1]) < invoiceStatusRank(rows[0]), isTrue);
    // Credit notes count negative in the totals.
    expect(spec.column('total')!.value(rows[3]), lessThan(0));
  });

  test('payment list: not matched, refunds; drafts only when ticked', () {
    final spec = paymentSpec(l10n, money: (v, c) => '$v', day: (d) => '$d');
    final rows = [payment(1, 10), payment(2, 20, matched: false), payment(3, 5, inbound: false), payment(4, 1, state: 'draft', matched: false)];
    ids(Set<String> f) => {for (final p in applyErpView(spec, rows, ErpView(filters: f), today).rows) p.id};
    expect(ids({}), {1, 2, 3});
    expect(ids({'unmatched'}), {2});
    expect(ids({'refunds'}), {3});
    expect(ids({'drafts'}), {4});
  });

  test('collections: payments of the period counted for the CRM owner, else the invoice salesperson, else the customer row', () {
    final aging = customerAging([item(1, 100, '2026-12-01'), item(2, 500, '2026-11-01', customer: 20, name: 'B', sp: 'Ali')], today);
    final invoices = [ErpInvoice({'id': 7, 'name': 'INV/7', 'salesperson': 'Mona', 'state': 'posted'})];
    final rows = collections(
      aging,
      payments: [
        payment(1, 300, clientId: 'c9'), // CRM owner Eddy
        payment(2, 200, invoices: [7]), // invoice salesperson Mona
        payment(3, 50, customer: 20), // customer row → Ali
        payment(4, 20, customer: 20, inbound: false), // refund → Ali −20
        payment(5, 999, day: '2026-11-20', customer: 10), // before the period
        payment(6, 999, state: 'draft', customer: 10), // not money in
      ],
      invoices: invoices,
      ownerOf: (id) => id == 'c9' ? 'Eddy' : null,
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 14),
    );
    final by = {for (final r in rows) r.salesperson: r};
    expect(by.keys.toSet(), {'Ali', 'Sami', 'Eddy', 'Mona'});
    expect(by['Ali']!.collected, 30);
    expect(by['Ali']!.paymentCount, 1);
    expect(by['Eddy']!.collected, 300);
    expect(by['Eddy']!.customers, isEmpty);
    expect(by['Mona']!.collected, 200);
    expect(by['Sami']!.collected, 0);
    expect(rows.first.salesperson, 'Ali'); // biggest overdue first
    // A custom end day includes the whole day.
    final last = collections(aging, payments: [payment(1, 10, day: '2026-12-14', customer: 10)], from: DateTime(2026, 12, 14), to: DateTime(2026, 12, 14));
    expect(last.firstWhere((r) => r.salesperson == 'Sami').collected, 10);
  });

  test('to invoice: confirmed orders waiting for an invoice, Odoo amount else untaxed, biggest first; overview sums them', () {
    final orders = [
      order(1, toInvoice: 40),
      order(2, untaxed: 300), // old doc without the amount → untaxed
      order(3, invoiceStatus: 'invoiced'),
      order(4, state: 'draft'),
      OdooOrder({'id': 5, 'state': 'sale', 'invoiceStatus': 'to invoice', 'untaxed': 10, 'gone': true}),
    ];
    final list = ordersToInvoice(orders);
    expect(list.map((o) => o.id), [2, 1]);
    expect(list.last.toInvoiceAmount, 40);
    final ov = accountingOverview(const [], const [], const [], const [], today, orders: orders);
    expect(ov.toInvoiceValue, 340);

    final spec = toInvoiceSpec(l10n, today: today, money: (v, c) => '$v', day: (d) => '$d');
    final rows = [order(1, toInvoice: 40), order(2, delivery: 'partial', date: '2026-12-10 08:00:00')];
    ids(Set<String> f) => {for (final o in applyErpView(spec, rows, ErpView(filters: f), today).rows) o.id};
    expect(ids({'delivered'}), {1});
    expect(ids({'partly'}), {2});
    expect(ids({'old'}), {1});
  });

  test('"Mine" filter only when linked: invoices / orders of my Odoo user', () {
    final rows = [
      ErpInvoice({'id': 1, 'state': 'posted', 'salespersonId': 24}),
      ErpInvoice({'id': 2, 'state': 'posted', 'salespersonId': 7}),
    ];
    final none = invoiceSpec(l10n, today: today, money: (v, c) => '$v', day: (d) => '$d');
    expect(none.filters.any((f) => f.id == 'mine'), isFalse);
    final spec = invoiceSpec(l10n, today: today, money: (v, c) => '$v', day: (d) => '$d', mine: 24);
    final res = applyErpView(spec, rows, const ErpView(filters: {'mine'}), today);
    expect(res.rows.map((v) => v.id), [1]);
    expect(res.counts['mine'], 1);
    final orders = [order(1, toInvoice: 5), OdooOrder({'id': 2, 'state': 'sale', 'invoiceStatus': 'to invoice', 'salespersonId': 24, 'untaxed': 1})];
    final ti = toInvoiceSpec(l10n, today: today, money: (v, c) => '$v', day: (d) => '$d', mine: 24);
    expect(applyErpView(ti, orders, const ErpView(filters: {'mine'}), today).rows.map((o) => o.id), [2]);
  });

  test('chip counts leave out rows hidden by include chips (refunds 10 but only 4 shown)', () {
    final spec = paymentSpec(l10n, money: (v, c) => '$v', day: (d) => '$d');
    final rows = [
      for (var i = 0; i < 4; i++) payment(i, 1, inbound: false),
      for (var i = 4; i < 10; i++) payment(i, 1, inbound: false, state: 'draft'),
    ];
    final res = applyErpView(spec, rows, const ErpView(), today);
    expect(res.counts['refunds'], 4);
    expect(res.counts['drafts'], 6);
    final withDrafts = applyErpView(spec, rows, const ErpView(filters: {'drafts'}), today);
    expect(withDrafts.counts['refunds'], 6);
  });

  testWidgets('aging list renders bucket columns and a salesperson filter', (tester) async {
    tester.view.physicalSize = const Size(1500, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rows = customerAging([item(1, 100, '2026-12-01'), item(2, 50, '2026-12-01', customer: 20, name: 'B', sp: 'Ali')], today);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ErpListView<CustomerAging>(
          spec: agingSpec(l10n, money: (v) => v.toStringAsFixed(2), day: (d) => '$d'),
          items: rows,
          initialView: const ErpView(facets: {'salesperson': {'Ali'}}),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('90+'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('ACME'), findsNothing);
  });
}
