import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/features/products/product.dart';

Map<String, Object?> line(String product, {String decor = '', String color = '', double qty = 1, double subtotal = 100, String uom = 'Pnl', int? id}) =>
    {'productId': id ?? product.hashCode, 'product': product, 'decorCode': decor, 'color': color, 'qty': qty, 'subtotal': subtotal, 'uom': uom};

final data = OdooClientData({
  'linked': true,
  'syncedAt': 0,
  'summary': {'due': 880.5, 'paymentTerm': '30 Days'},
  'orders': [
    {'id': 3, 'name': 'S3', 'state': 'draft', 'date': '2026-12-10 09:00:00', 'total': 0},
    {'id': 2, 'name': 'S2', 'state': 'sale', 'date': '2026-12-01 07:00:00', 'salesperson': 'Eddy', 'company': 'Wood Panels Co', 'lines': [
      line('SW 189 Pusula Golge MFC 280*210*18', decor: '189', color: 'Beige', qty: 7, subtotal: 2135, id: 1),
      line('PVC 189 Beige 1.0*22', decor: '189', color: 'Beige', qty: 100, subtotal: 150, uom: 'm', id: 2),
    ]},
    {'id': 1, 'name': 'S1', 'state': 'sale', 'date': '2026-10-15 07:00:00', 'salesperson': 'Sami', 'company': 'WPC Service Center', 'lines': [
      line('SW 189 Pusula Golge MFC 280*210*18', decor: '189', color: 'Beige', qty: 3, subtotal: 915, id: 1),
      line('Hinge soft close', qty: 10, subtotal: 50, uom: 'Units', id: 3),
    ]},
    {'id': 4, 'name': 'S4', 'state': 'cancel', 'date': '2026-12-05 07:00:00', 'lines': [line('SW 300 X', decor: '300', subtotal: 999, id: 4)]},
  ],
  'ledger': [
    {'date': '2026-11-01', 'entry': 'INV/1', 'debit': 1000, 'residual': 400, 'due': '2026-11-30'},
    {'date': '2026-12-01', 'entry': 'INV/2', 'debit': 480.5, 'residual': 480.5, 'due': '2027-01-01'},
  ],
});

void main() {
  test('quotations and orders split, empty quotations recognised', () {
    expect(data.quotations.map((o) => o.name), ['S3']);
    expect(data.quotations.single.isEmpty, isTrue);
    expect(data.salesOrders.map((o) => o.name), ['S2', 'S1', 'S4']);
    expect(data.sum('due'), 880.5);
    expect(data.text('paymentTerm'), '30 Days');
  });

  test('Odoo date-times are UTC, days are days', () {
    expect(odooDate('2026-12-01 07:00:00'), DateTime.utc(2026, 12, 1, 7).toLocal());
    expect(odooDate('2026-11-30'), DateTime(2026, 11, 30));
    expect(odooDate(''), isNull);
  });

  test('overdue items', () {
    final day = DateTime(2026, 12, 13);
    expect(data.ledger.map((l) => l.overdueOn(day)), [true, false]);
  });

  test('sales history: confirmed orders only, filters', () {
    final all = saleLines(data.orders);
    expect(all.length, 4); // the cancelled order is left out
    int count(OdooSalesFilter f) => all.where(f.matches).length;
    expect(count(const OdooSalesFilter(types: {ProductType.panel})), 2);
    expect(count(const OdooSalesFilter(types: {ProductType.edgeBand})), 1);
    expect(count(const OdooSalesFilter(decor: '189')), 3);
    expect(count(const OdooSalesFilter(salesperson: 'Sami')), 2);
    expect(count(const OdooSalesFilter(company: 'Wood Panels Co')), 2);
    expect(count(const OdooSalesFilter(query: 'hinge')), 1);
    expect(count(OdooSalesFilter(from: DateTime(2026, 11, 1))), 2);
    expect(count(OdooSalesFilter(to: DateTime(2026, 10, 15))), 2); // the end day is included
  });

  test('sales history groups and totals', () {
    final all = saleLines(data.orders);
    final byProduct = groupSales(all, SalesGroup.product);
    expect(byProduct.first.label, 'SW 189 Pusula Golge MFC 280*210*18');
    expect(byProduct.first.amount, 3050);
    expect(byProduct.first.qtyByUom, {'Pnl': 10});
    expect(byProduct.first.orders, {1, 2});
    final byDecor = groupSales(all, SalesGroup.decor);
    expect(byDecor.map((g) => (g.label, g.amount)), [('189 · Beige', 3200.0), ('', 50.0)]);
    expect(groupSales(all, SalesGroup.month).map((g) => g.key), ['2026-12', '2026-10']);
    final t = totalSales(all);
    expect(t.amount, 3250);
    expect(t.orders.length, 2);
  });
}
