import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/city_areas.dart';
import 'package:wpc_crm/features/odoo/sales_analytics.dart';
import 'package:wpc_crm/features/visits/visit.dart';

Visit visit(String client, String day, {String by = 'eddy', bool call = false}) => Visit(
      id: '$client$day$by$call',
      clientId: client,
      clientName: client,
      salesExecId: by,
      checkedInAt: DateTime.parse('${day}T10:00:00'),
      notes: '',
      distanceMeters: null,
      accuracy: null,
      mocked: false,
      type: call ? VisitType.call : VisitType.visit,
    );

var _id = 0;
Map<String, Object?> order(String? client, String day, String state, double u, {int co = 1, int? partner}) =>
    {'id': ++_id, 'c': client, 'p': partner, 's': state, 'd': day, 'u': u, 'co': co, 'sp': ''};

void main() {
  final now = DateTime(2026, 12, 13);
  final from = DateTime(2026, 1, 1);
  final clients = [
    AClient(id: 'A', name: 'Alpha', owner: 'eddy', region: SaudiRegion.central, lastVisitAt: DateTime(2026, 12, 1)),
    AClient(id: 'B', name: 'Beta', owner: 'sami', region: SaudiRegion.eastern, lastVisitAt: DateTime(2026, 3, 1)),
    const AClient(id: 'C', name: 'Gamma', owner: 'sami', region: SaudiRegion.eastern),
    const AClient(id: 'D', name: 'Delta', region: SaudiRegion.western),
  ];
  final data = SalesData({
    'months': ['2025-12', '2026-01', '2026-11', '2026-12'],
    'orders': [
      // Alpha: regular buyer, every ~30 days until July → late by December.
      order('A', '2026-04-01', 'sale', 1000),
      order('A', '2026-05-01', 'sale', 1000),
      order('A', '2026-06-01', 'sale', 1000),
      order('A', '2026-07-01', 'sale', 1000, co: 4),
      // Beta: buys, not visited since March.
      order('B', '2026-11-10', 'sale', 5000),
      order('B', '2026-11-05', 'draft', 700),
      // Not linked to a client.
      order(null, '2026-06-01', 'sale', 300, partner: 99),
      // Before the period.
      order('A', '2025-06-01', 'sale', 50),
    ],
    'lines': [
      {'m': '2026-11', 'pr': 1, 'c': 'B', 'co': 1, 'a': 5000, 'q': 10},
      {'m': '2026-01', 'pr': 2, 'c': 'A', 'co': 1, 'a': 1000, 'q': 4},
      {'m': '2025-12', 'pr': 2, 'c': 'A', 'co': 1, 'a': 400, 'q': 2},
    ],
    'products': [
      {'id': 1, 'n': 'SW 189 Pusula', 'dc': '189', 'cl': 'Beige', 'uom': 'Pnl'},
      {'id': 2, 'n': 'PVC 139', 'dc': '139', 'cl': 'Beige', 'uom': 'm'},
    ],
    'partners': [
      {'id': 99, 'n': 'Old customer'},
    ],
  });
  final visits = [
    visit('A', '2026-03-25'), // order 1 Apr (7 days) → productive
    visit('A', '2026-09-01'), // nothing after → not productive
    visit('C', '2026-02-01', by: 'sami'),
    visit('C', '2026-05-01', by: 'sami'),
    visit('C', '2026-08-01', by: 'sami'), // 3 visits, never buys
    visit('B', '2026-11-01', by: 'sami', call: true),
  ];

  DashboardAnalytics run({int? company, Set<String> people = const {}, SaudiRegion? region}) => dashboardAnalytics(
        data: data, clients: clients, visits: visits, from: from, to: now, now: now,
        company: company, people: people, region: region);

  test('totals, funnel and productive visits', () {
    final d = run();
    final t = d.total;
    expect(t.sales, 4000 + 5000 + 300);
    expect(t.orders, 6);
    expect(t.quotes, 7);
    expect(t.visits, 5);
    expect(t.calls, 1);
    expect(t.productiveVisits, 1);
    expect(t.months.length, 12);
    expect(t.months[10].sales, 5000); // November
    expect(d.unlinkedSales, 300);
    expect(d.buyingClients, 2);
    expect(d.visitedClients, 2);
    expect(d.scopeClients, 4);
  });

  test('per salesperson and region, by the client\'s current salesperson', () {
    final d = run();
    final sami = d.people.firstWhere((p) => p.uid == 'sami');
    expect(sami.sales, 5000);
    expect(sami.clients, {'B', 'C'});
    expect(sami.buying, {'B'});
    expect(sami.visits, 3);
    expect(sami.calls, 1);
    final eddy = d.people.firstWhere((p) => p.uid == 'eddy');
    expect(eddy.productive, 1);
    expect(eddy.late, 1);
    expect(d.people.firstWhere((p) => p.uid == '').clients, {'D'});
    expect(d.regions.first.region, SaudiRegion.eastern);
    expect(d.regions.first.sales, 5000);
  });

  test('filters: salesperson, region, company', () {
    final sami = run(people: {'sami'});
    expect(sami.total.sales, 5000); // the unlinked order is left out with a filter
    expect(sami.scopeClients, 2);
    expect(run(region: SaudiRegion.central).total.sales, 4000);
    expect(run(company: 4).total.sales, 1000);
    expect(run(people: {''}).scopeClients, 1);
  });

  test('action lists', () {
    final d = run();
    expect([for (final f in d.late) f.client.id], ['A']);
    expect(d.late.first.gapDays, 30.5);
    expect(d.late.first.daysSinceOrder, 165);
    expect([for (final f in d.visitedNotBuying) f.client.id], ['C']);
    expect(d.visitedNotBuying.first.visits, 3);
    expect([for (final f in d.buyingNotVisited) f.client.id], ['B']);
    expect(d.buyingNotVisited.first.sales, 5000);
    expect(d.openQuotes.single.name, 'Beta');
    expect(d.openQuotes.single.ageDays, 38);
  });

  test('top products with the previous period only where sums exist', () {
    final d = run();
    expect([for (final r in d.total.products) r.label], ['SW 189 Pusula', 'PVC 139']);
    // 12-month period: the previous one starts Jan 2025, before the sums (Dec 2025) → no trend.
    expect(d.total.products.last.change, isNull);
    expect(d.productsFrom, isNull);
    final short = dashboardAnalytics(
        data: data, clients: clients, visits: visits, from: DateTime(2026, 1, 1), to: DateTime(2026, 1, 31), now: now);
    expect(short.total.products.single.amount, 1000);
    expect(short.total.products.single.change, 1.5); // 1000 vs 400
    expect(short.total.decors.single.label, '139 · Beige');
  });

  test('the gzip answer decodes to the same map; a plain map passes through', () {
    final plain = {'at': 5, 'orders': [{'id': 1, 'c': 'مؤسسة', 'u': 2.5}]};
    final gz = base64Encode(GZipEncoder().encode(utf8.encode(jsonEncode(plain)))!);
    expect(decodeSalesAnswer({'gz': gz}), plain);
    expect(decodeSalesAnswer(plain), plain);
    expect(SalesData(decodeSalesAnswer({'gz': gz})).orders.single.clientId, 'مؤسسة');
  });
}
