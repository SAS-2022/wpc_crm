import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/kit/erp_list_view.dart';
import 'package:wpc_crm/features/erp/kit/erp_spec.dart';
import 'package:wpc_crm/features/erp/sales/erp_sales.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';
import 'package:wpc_crm/l10n/app_localizations_en.dart';

final l10n = AppLocalizationsEn();
final today = DateTime(2026, 12, 14);

OdooOrder order(int id, {String state = 'sale', String date = '2026-12-05 08:00:00', double untaxed = 100, int lines = 2,
        String invoice = 'no', String delivery = 'full', String validity = '', double toDeliver = 0, int company = 1}) =>
    OdooOrder({
      'id': id, 'name': 'S$id', 'state': state, 'date': date, 'validity': validity, 'untaxed': untaxed, 'total': untaxed * 1.15,
      'lineCount': lines, 'invoiceStatus': invoice, 'deliveryStatus': delivery, 'toDeliver': toDeliver,
      'companyId': company, 'company': company == 1 ? 'Wood Panels Co' : 'WPC Service Center',
      'customer': 'ACME', 'contact': 'ACME, Ali', 'salesperson': 'Sami',
    });

ErpDelivery delivery(int id, {String state = 'assigned', String scheduled = '2026-12-10 06:00:00', bool pos = false}) =>
    ErpDelivery({'id': id, 'name': 'OUT/$id', 'state': state, 'scheduled': scheduled, 'pos': pos, 'companyId': 1, 'qty': 3});

void main() {
  test('salesOverview: this month, open / expiring quotations, waiting delivery, to invoice, late and ready deliveries', () {
    final orders = [
      order(1, untaxed: 500),
      order(2, date: '2026-11-20 08:00:00', delivery: 'partial', toDeliver: 40, invoice: 'to invoice'),
      order(3, state: 'sent', untaxed: 900, validity: '2026-12-18'),
      order(4, state: 'draft', untaxed: 0, lines: 0), // empty quotation
      order(5, state: 'draft', untaxed: 50, validity: '2026-12-01'), // expired, still open
      order(6, state: 'draft', untaxed: 70, date: '2025-10-01 08:00:00'), // older than a year
      order(7, company: 4, untaxed: 300),
    ];
    final deliveries = [
      delivery(1), // ready, planned 10 Dec → late
      delivery(2, scheduled: '2026-12-20 06:00:00'), // ready
      delivery(3, state: 'done'),
      delivery(4, state: 'confirmed', pos: true, scheduled: '2026-12-01 06:00:00'), // shop sale: left out
    ];
    final ov = salesOverview(orders, deliveries, today);
    expect(ov.orderedCount, 2);
    expect(ov.orderedValue, 800);
    expect(ov.quotedCount, 4); // 1, 3, 5, 7 (4 empty, 2 last month, 6 last year)
    expect([for (final o in ov.openQuotations) o.id], [3, 5]);
    expect([for (final o in ov.expiring) o.id], [3]);
    expect([for (final o in ov.waitingDelivery) o.id], [2]);
    expect(ov.toDeliverValue, 40);
    expect([for (final o in ov.toInvoice) o.id], [2]);
    expect([for (final d in ov.lateDeliveries) d.id], [1]);
    expect([for (final d in ov.readyDeliveries) d.id], [1, 2]);

    final sc = salesOverview(orders, deliveries, today, companyId: 4);
    expect(sc.orderedCount, 1);
    expect(sc.orderedValue, 300);
  });

  test('quotation list: expired / expiring filters, empty quotations hidden until ticked', () {
    final spec = salesOrderSpec(l10n, SalesList.quotations, today: today, money: (v, c) => '$v', day: (d) => '$d');
    final rows = [
      order(3, state: 'sent', validity: '2026-12-18'),
      order(4, state: 'draft', untaxed: 0, lines: 0),
      order(5, state: 'draft', validity: '2026-12-01'),
    ];
    var r = applyErpView(spec, rows, const ErpView(), today);
    expect({for (final o in r.rows) o.id}, {3, 5});
    r = applyErpView(spec, rows, const ErpView(filters: {'expired'}), today);
    expect([for (final o in r.rows) o.id], [5]);
    r = applyErpView(spec, rows, const ErpView(filters: {'expiring'}), today);
    expect([for (final o in r.rows) o.id], [3]);
    r = applyErpView(spec, rows, const ErpView(filters: {'empty'}), today);
    expect([for (final o in r.rows) o.id], [4]);
    // Search finds the customer.
    r = applyErpView(spec, rows, const ErpView(query: 'acme'), today);
    expect(r.rows.length, 2);
  });

  test('status sorts in workflow order (rank), not by Odoo code', () {
    expect(orderStatusRank(order(1, state: 'draft')) < orderStatusRank(order(2, state: 'sent')), isTrue);
    expect(orderStatusRank(order(3, delivery: 'partial')) < orderStatusRank(order(4, invoice: 'to invoice')), isTrue);
    expect(orderStatusRank(order(5)) < orderStatusRank(order(6, state: 'cancel')), isTrue);
    expect(deliveryStatusRank(delivery(1, state: 'confirmed')) < deliveryStatusRank(delivery(2)), isTrue);
  });

  test('order list: waiting delivery and to invoice; cancelled hidden until ticked', () {
    final spec = salesOrderSpec(l10n, SalesList.orders, today: today, money: (v, c) => '$v', day: (d) => '$d');
    final rows = [order(1), order(2, delivery: 'partial', invoice: 'to invoice'), order(8, state: 'cancel')];
    expect(applyErpView(spec, rows, const ErpView(), today).rows.length, 2);
    expect([for (final o in applyErpView(spec, rows, const ErpView(filters: {'toDeliver'}), today).rows) o.id], [2]);
    expect([for (final o in applyErpView(spec, rows, const ErpView(filters: {'toInvoice'}), today).rows) o.id], [2]);
    expect([for (final o in applyErpView(spec, rows, const ErpView(filters: {'cancelled'}), today).rows) o.id], [8]);
  });

  test('delivery list: late, ready, shop sales hidden until ticked; moves come with withMoves', () {
    final spec = deliverySpec(l10n, today: today, qty: (v) => '$v', day: (d) => '$d');
    final rows = [delivery(1), delivery(2, scheduled: '2026-12-20 06:00:00'), delivery(3, state: 'done'), delivery(4, pos: true)];
    expect(applyErpView(spec, rows, const ErpView(), today).rows.length, 3);
    expect([for (final d in applyErpView(spec, rows, const ErpView(filters: {'late'}), today).rows) d.id], [1]);
    expect(applyErpView(spec, rows, const ErpView(filters: {'ready'}), today).rows.length, 2);
    expect([for (final d in applyErpView(spec, rows, const ErpView(filters: {'shop'}), today).rows) d.id], [4]);
    final d = delivery(1).withMoves([
      {'product': 'Panel', 'demand': 4, 'done': 2, 'uom': 'Units'},
    ]);
    expect(d.name, 'OUT/1');
    expect(d.moves.single.demand, 4);
    expect(deliveryStatuses(l10n, d, today).map((s) => s.label), contains(l10n.erpLate));
  });

  test('OdooOrder.withLines keeps the header (dates included) and adds the lines', () {
    final o = order(3, state: 'sent', validity: '2026-12-18');
    final full = o.withLines([
      {'product': 'Panel', 'qty': 2, 'subtotal': 200},
    ]);
    expect(full.name, 'S3');
    expect(full.customer, 'ACME');
    expect(full.validity, o.validity);
    expect(full.date, o.date);
    expect(full.lines.single.name, 'Panel');
    expect(full.lineCount, 1);
  });

  testWidgets('sales order list renders with customer column and facets', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ErpListView<OdooOrder>(
          spec: salesOrderSpec(l10n, SalesList.orders, today: today, money: (v, c) => v.toStringAsFixed(2), day: (d) => '$d'),
          items: [order(1), order(2, company: 4)],
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text(l10n.erpColCustomer), findsOneWidget);
    expect(find.text('ACME'), findsNWidgets(2));
    expect(find.text(l10n.odooCompany), findsWidgets); // facet button
  });
}
