import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/sales/sales_report.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';

OdooOrder order(int id, String state, String date, String sp, String customer, {int company = 1}) => OdooOrder({
      'id': id,
      'name': 'S$id',
      'state': state,
      'date': date,
      'salesperson': sp,
      'customer': customer,
      'companyId': company,
      'company': company == 1 ? 'Wood Panels Co' : 'WPC Service Center',
    });

void main() {
  final products = {
    9: ErpProduct.fromMap('9', {'name': 'SW Panel 291', 'decorCode': '291', 'color': 'Oak', 'category': 'All / Panels'}),
    8: ErpProduct.fromMap('8', {'name': 'PVC Edge 1*22', 'category': 'All / Edge'}),
  };
  final orders = [
    order(1, 'sale', '2026-11-03 07:00:00', 'Sami', 'ACME'),
    order(2, 'sale', '2026-12-01 07:00:00', 'Eddy', 'Beta'),
    order(3, 'draft', '2026-12-02 07:00:00', 'Sami', 'ACME'),
    order(4, 'cancel', '2026-12-02 07:00:00', 'Sami', 'ACME'),
    order(5, 'sale', '2026-12-05 07:00:00', 'Sami', 'Gamma', company: 4),
  ];
  // product, qty, delivered, invoiced, qty to invoice, amount to invoice, subtotal, total
  // Order 1 in the current layout (14 a line + units), the others as saved before v4 (8, no units).
  final rows = <int, SalesReportRows>{
    1: const SalesReportRows([
      9, 2, 2, 2, 0, 0, 200, 230, 200, 110, 10, 22, 25, 0.1, //
      8, 10, 10, 0, 10, 50, 50, 57.5, 0, 5, 0, 0, 1, 0,
    ], stride: 14, uoms: ['Pnl', 'LM']),
    2: const SalesReportRows([9, 1, 0, 0, 0, 0, 100, 115]),
    3: const SalesReportRows([9, 5, 0, 0, 0, 0, 500, 575]),
    4: const SalesReportRows([9, 9, 0, 0, 0, 0, 900, 1035]),
    5: const SalesReportRows([8, 4, 4, 4, 0, 0, 40, 46]),
  };
  final facts = salesFacts(orders, rows, products);

  test('facts: one per line, with order and product', () {
    expect(facts.length, 6);
    expect(facts.first.product?.decorCode, '291');
    expect(facts.first.v, [2, 2, 2, 0, 0, 200, 230, 200, 110, 10, 22, 25, 0.1]);
    expect(facts.first.uom, 'Pnl');
    expect(facts[2].v.length, 13); // old layout padded with 0
    expect(facts[2].uom, ''); // no unit saved, product has none either
  });

  test('measures: unit of measure group, averages, qty to deliver', () {
    final p = buildSalesPivot(const SalesReportFilter().apply(facts), rows: const [SalesGroupBy(SalesDim.uom)]);
    expect(p.root.children.map((n) => n.key).toSet(), {'Pnl', 'LM', ''});
    final pnl = p.root.children.firstWhere((n) => n.key == 'Pnl');
    expect(pnl.total.value(SalesMeasure.qtyOrdered), 2);
    expect(pnl.total.value(SalesMeasure.weight), 25);
    expect(pnl.total.value(SalesMeasure.discountAmount), 22);
    expect(p.root.total.value(SalesMeasure.unitPrice), (110 + 5) / 4); // average over the 4 lines
    expect(p.root.total.value(SalesMeasure.discountPct), 10 / 4);
    expect(p.root.total.value(SalesMeasure.qtyToDeliver), 1); // order 2: 1 ordered, 0 delivered
    expect(p.root.total.value(SalesMeasure.amountInvoiced), 200);
    expect(p.root.total.value(SalesMeasure.count), 4);
  });

  test('no row groups: only the Total row', () {
    final p = buildSalesPivot(facts, rows: const []);
    expect(p.root.children, isEmpty);
    expect(p.root.total.value(SalesMeasure.lines), 6);
  });

  test('filter: Sales orders by default, quotations / cancelled when ticked, company, dates, words', () {
    expect(const SalesReportFilter().apply(facts).map((f) => f.order.id).toSet(), {1, 2, 5});
    expect(const SalesReportFilter(states: {SalesStateFilter.quotations}).apply(facts).map((f) => f.order.id).toSet(), {3});
    expect(const SalesReportFilter(states: {}).apply(facts).map((f) => f.order.id).toSet(), {1, 2, 3, 5});
    expect(const SalesReportFilter(companyId: 4).apply(facts).map((f) => f.order.id).toSet(), {5});
    expect(SalesReportFilter(from: DateTime(2026, 12)).apply(facts).map((f) => f.order.id).toSet(), {2, 5});
    expect(SalesReportFilter(to: DateTime(2026, 11, 30)).apply(facts).map((f) => f.order.id).toSet(), {1});
    expect(const SalesReportFilter(query: 'acme edge').apply(facts).length, 1);
  });

  test('pivot: nested rows, column groups, totals, order count, sort', () {
    final kept = const SalesReportFilter().apply(facts);
    final p = buildSalesPivot(kept,
        rows: const [SalesGroupBy(SalesDim.salesperson), SalesGroupBy(SalesDim.product)],
        col: const SalesGroupBy(SalesDim.orderDate, DateStep.month));
    expect(p.colKeys, ['2026-11', '2026-12']);
    expect(p.root.total.value(SalesMeasure.untaxed), 390);
    expect(p.root.total.value(SalesMeasure.orders), 3);
    expect(p.root.total.value(SalesMeasure.lines), 4);
    expect(p.root.children.map((n) => n.key), ['Sami', 'Eddy']); // by untaxed, biggest first
    final sami = p.root.children.first;
    expect(sami.total.value(SalesMeasure.untaxed), 290);
    expect(sami.cell('2026-12').value(SalesMeasure.untaxed), 40);
    expect(sami.cell('2026-11').value(SalesMeasure.qtyOrdered), 12);
    expect(sami.children.map((n) => n.key), ['SW Panel 291', 'PVC Edge 1*22']);
    expect(sami.children.first.depth, 2);
    expect(p.root.walk().length, 1 + 2 + 3);

    final az = buildSalesPivot(kept, rows: const [SalesGroupBy(SalesDim.customer)], sort: const SalesSort(null, descending: false));
    expect(az.root.children.map((n) => n.key), ['ACME', 'Beta', 'Gamma']);
  });

  test('date steps and ISO weeks', () {
    final f = facts.first; // 2026-11-03
    String k(DateStep s) => salesGroupKey(f, SalesGroupBy(SalesDim.orderDate, s));
    expect(k(DateStep.year), '2026');
    expect(k(DateStep.quarter), '2026-Q4');
    expect(k(DateStep.month), '2026-11');
    expect(k(DateStep.week), '2026-W45');
    expect(isoWeekKey(DateTime(2027, 1, 1)), '2026-W53');
    expect(SalesGroupBy.parse('orderDate:week'), const SalesGroupBy(SalesDim.orderDate, DateStep.week));
    expect(SalesGroupBy.parse('decor')?.dim, SalesDim.decor);
    expect(SalesGroupBy.parse('nope'), isNull);
  });

  test('chart: first row level × column groups, the rest as others', () {
    final p = buildSalesPivot(const SalesReportFilter().apply(facts),
        rows: const [SalesGroupBy(SalesDim.salesperson)], col: const SalesGroupBy(SalesDim.customer));
    final c = salesChart(p, SalesMeasure.untaxed, maxSeries: 1);
    expect(c.x, ['Sami', 'Eddy']);
    expect(c.series, ['ACME', null]);
    expect(c.values, [
      [250, 0],
      [40, 100],
    ]);
  });
}
