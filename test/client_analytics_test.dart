import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/odoo/client_analytics.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/features/visits/visit.dart';

Visit visit(String day, {String by = 'eddy', bool call = false}) => Visit(
      id: '$day$by$call',
      clientId: 'c',
      clientName: 'C',
      salesExecId: by,
      checkedInAt: DateTime.parse('${day}T10:00:00'),
      notes: '',
      distanceMeters: null,
      accuracy: null,
      mocked: false,
      type: call ? VisitType.call : VisitType.visit,
    );

int _id = 0;
OdooOrder order(String day, String state, double untaxed,
        {String company = 'Wood Panels Co', List<Map<String, Object?>> lines = const []}) =>
    OdooOrder({
      'id': ++_id,
      'name': 'S$_id',
      'state': state,
      'date': '$day 07:00:00',
      'company': company,
      'untaxed': untaxed,
      'total': untaxed * 1.15,
      'lines': lines.isEmpty
          ? [
              {'productId': 1, 'product': 'SW 189 Pusula MFC', 'decorCode': '189', 'color': 'Beige', 'qty': 1, 'subtotal': untaxed, 'uom': 'Pnl'},
            ]
          : lines,
    });

void main() {
  final now = DateTime(2026, 12, 13);
  final (from, to) = last12Months(now);

  test('last 12 months starts on the 1st, 11 months back', () {
    expect(from, DateTime(2026, 1, 1));
    expect(to, DateTime(2026, 12, 13));
  });

  final orders = [
    order('2026-02-10', 'sale', 1000),
    order('2026-03-05', 'cancel', 500),
    order('2026-03-20', 'sale', 2000),
    order('2026-05-01', 'sale', 1500, company: 'WPC Service Center'),
    order('2026-11-30', 'draft', 800),
    OdooOrder({'id': 99, 'name': 'S99', 'state': 'draft', 'date': '2026-12-12 07:00:00', 'total': 0}), // empty
    order('2025-06-01', 'sale', 3000), // previous period
  ];
  final visits = [
    visit('2026-02-01'), // order 10 Feb (9 days) → productive
    visit('2026-02-25'), // cancelled quote 5 Mar (8 days) → productive
    visit('2026-04-01', by: 'sami'), // next is 1 May (30 days) → not productive
    visit('2026-11-25'), // draft 30 Nov → productive
    visit('2026-03-01', call: true),
    visit('2025-12-01'), // before the period
  ];

  test('months, funnel and sales per visit', () {
    final a = clientAnalytics(orders: orders, visits: visits, from: from, to: to, now: now);
    expect(a.months.length, 12);
    expect(a.months[1].sales, 1000); // February
    expect(a.months[2].quotes, 2); // March: cancelled + confirmed
    expect(a.months[2].orders, 1);
    expect(a.months[2].calls, 1);
    expect(a.visits, 4);
    expect(a.calls, 1);
    expect(a.quotes, 5); // the empty draft doesn't count
    expect(a.orders, 3);
    expect(a.cancelled, 1);
    expect(a.openQuotes, 1);
    expect(a.sales, 4500);
    expect(a.quoteToOrder, 3 / 5);
    expect(a.salesPerVisit, 4500 / 4);
  });

  test('productive visits: a quotation or order within 14 days', () {
    final a = clientAnalytics(orders: orders, visits: visits, from: from, to: to, now: now);
    expect(a.productiveVisits, 3);
    expect(a.productiveRate, 0.75);
    expect(a.visitors.map((v) => (v.uid, v.visits, v.productive)), [('eddy', 3, 3), ('sami', 1, 0)]);
    // Days to the next confirmed order: 9 (1 Feb), 23 (25 Feb → 20 Mar), 30 (1 Apr → 1 May); 25 Nov has none.
    expect(a.daysVisitToOrder, 23);
  });

  test('company filter', () {
    final a = clientAnalytics(orders: orders, visits: visits, from: from, to: to, now: now, company: 'Wood Panels Co');
    expect(a.orders, 2);
    expect(a.sales, 3000);
  });

  test('ordering rhythm and late to order', () {
    final a = clientAnalytics(orders: orders, visits: visits, from: from, to: to, now: now);
    // Order days: 2025-06-01, 2026-02-10, 03-20, 05-01 → gaps 254, 38, 42 → median 42.
    expect(a.orderGapDays, 42);
    expect(a.lastOrder, DateTime.utc(2026, 5, 1, 7).toLocal());
    expect(a.daysSinceLastOrder, 226);
    expect(a.lateToOrder, isTrue);
    expect(a.visitsPerOrder, 4 / 3);
  });

  test('top products / decors / colours with the previous period', () {
    final a = clientAnalytics(orders: orders, visits: visits, from: from, to: to, now: now);
    expect(a.decors.single.label, '189 · Beige');
    expect(a.decors.single.amount, 4500);
    expect(a.decors.single.previous, 3000);
    expect(a.decors.single.change, closeTo(0.5, 1e-9));
    expect(a.colors.single.label, 'Beige');
    expect(a.products.single.orders.length, 3);
  });
}
