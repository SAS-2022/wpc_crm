import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/clients/transfer.dart';
import 'package:wpc_crm/features/clients/visit_rules.dart';
import 'package:wpc_crm/features/erp/kit/erp_list_view.dart';
import 'package:wpc_crm/features/erp/kit/erp_spec.dart';
import 'package:wpc_crm/features/home/stats.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/features/reports/report.dart';
import 'package:wpc_crm/features/reports/report_ranking.dart';
import 'package:wpc_crm/features/reports/report_sales_screen.dart';
import 'package:wpc_crm/features/reports/report_sections.dart';
import 'package:wpc_crm/features/reports/routing_pace.dart';
import 'package:wpc_crm/features/reports/sales_credit.dart';
import 'package:wpc_crm/features/reports/score.dart';
import 'package:wpc_crm/features/reports/score_settings_screen.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';
import 'package:wpc_crm/l10n/app_localizations_en.dart';

AppUser user(String id, {UserRole role = UserRole.salesExec, int target = 0, int? odoo}) => AppUser(
    id: id, name: id, email: '', phone: '', role: role, kamId: null, active: true, monthlyTarget: target, odooUserId: odoo);

Client client(String id, {String? owner, List<ClientTransfer> moves = const [], String by = '', DateTime? created, DateTime? last}) =>
    Client(
      id: id, vat: '', nameKey: id, name: id, aliases: const [], phone: '', mobile: '', address: '', city: '', tags: '',
      odooSalesperson: '', googlePin: '', lat: null, lng: null, assignedTo: owner, category: 'B', lastVisitAt: last,
      source: by.isEmpty ? 'import' : 'manual', createdBy: by, createdAt: created, transfers: moves,
    );

OdooOrder order(int id, String? client, double untaxed, {int? seller, String date = '2026-11-10 08:00:00', String state = 'sale'}) =>
    OdooOrder({
      'id': id, 'name': 'S$id', 'state': state, 'date': date, 'clientId': client, 'untaxed': untaxed,
      'salespersonId': seller, 'salesperson': seller == null ? '' : 'Odoo $seller', 'customer': 'cust $id',
    });

void main() {
  final nov = StatsRange.month(DateTime(2026, 11));
  final azat = user('azat', target: 240, odoo: 1), sami = user('sami', target: 240, odoo: 2);
  bool any(DateTime _) => true;
  bool none(DateTime _) => false;

  group('whose sale', () {
    List<SaleCredit> credit(List<OdooOrder> o, List<Client> c) =>
        creditSales(orders: o, clients: c, users: [azat, sami], range: nov);

    test('the WPC salesperson of the client, not the one in Odoo', () {
      final c = credit([order(1, 'c', 100, seller: 2), order(2, 'c', 50, seller: 1), order(3, 'c', 7)], [client('c', owner: 'azat')]);
      expect(c.map((x) => x.ownerId), everyElement('azat'));
      expect(c.map((x) => x.issue), [CreditIssue.otherInOdoo, null, CreditIssue.otherInOdoo]);
      final s = salesOf(c, 'azat');
      expect((s.orders, s.value, s.otherOrders, s.otherValue), (3, 157.0, 2, 107.0));
      expect(salesOf(c, 'sami').orders, 0);
    });

    test('only confirmed orders of the period', () {
      final c = credit([
        order(1, 'c', 1, state: 'draft'), order(2, 'c', 1, state: 'cancel'),
        order(3, 'c', 1, date: '2026-10-20 08:00:00'), order(4, 'c', 1),
      ], [client('c', owner: 'azat')]);
      expect(c.single.order.id, 4);
    });

    test('nobody: no client, or a client without salesperson', () {
      final c = credit([order(1, 'gone', 10), order(2, 'c', 5), order(3, null, 1)], [client('c')]);
      expect(c.map((x) => x.issue), [CreditIssue.noClient, CreditIssue.noOwner, CreditIssue.noClient]);
      expect(salesOf(c, null).value, 16);
    });

    test('a moved client: earlier orders stay with the previous salesperson', () {
      final moved = client('c', owner: 'azat', moves: [
        ClientTransfer(fromId: null, toId: 'sami', byId: 'x', at: DateTime(2026, 11, 3)),
        ClientTransfer(fromId: 'sami', toId: 'azat', byId: 'x', at: DateTime(2026, 11, 15)),
      ]);
      expect(ownerAt(moved, DateTime(2026, 11, 20)), 'azat');
      expect(ownerAt(moved, DateTime(2026, 11, 10)), 'sami');
      expect(ownerAt(moved, DateTime(2026, 11, 1)), 'sami', reason: 'nobody then: the first person it was given to');
    });
  });

  group('settings', () {
    test('round trip; bad values fall back', () {
      const s = ScoreSettings(personSales: {'azat': 90000});
      final r = ScoreSettings.fromMap(s.toMap());
      expect(r.weights, ScoreSettings.defaultWeights);
      expect(r.kam, ScoreSettings.defaultKam);
      expect(r.personSales, {'azat': 90000});
      final bad = ScoreSettings.fromMap({'weights': {'visits': 90}, 'exec': {'time': 0, 'orders': 30}});
      expect(bad.weights, ScoreSettings.defaultWeights, reason: 'not 100 in all');
      expect(bad.exec[ScorePart.time], 60);
      expect(bad.exec[ScorePart.orders], 30);
    });

    test('own targets win', () {
      const s = ScoreSettings(personSales: {'azat': 90000});
      expect(s.monthlyTarget(user('x', target: 100), ScorePart.visits), 100);
      expect(s.monthlyTarget(user('x'), ScorePart.visits), 240);
      expect(s.monthlyTarget(user('k', role: UserRole.kam), ScorePart.visits), 40);
      expect(s.monthlyTarget(azat, ScorePart.salesValue), 90000);
      expect(s.monthlyTarget(sami, ScorePart.salesValue), 200000);
    });
  });

  test('targets follow the working days', () {
    expect(monthsWorked(nov, scheduled: any, isOff: none), 1);
    expect(monthsWorked(nov, scheduled: any, isOff: (d) => d.day <= 15), 0.5);
    expect(monthsWorked(nov, scheduled: any, isOff: any), 0);
    // Two full months; Fridays off don't lower anything.
    bool week(DateTime d) => d.weekday != DateTime.friday;
    expect(monthsWorked(StatsRange(DateTime(2026, 10), DateTime(2026, 11, 30)), scheduled: week, isOff: (d) => !week(d)), 2);
  });

  test('a part is capped, and a whole period off gives none', () {
    expect(const ScoreLine(done: 500, target: 200, max: 25).points, 25);
    expect(const ScoreLine(done: 50, target: 200, max: 20).points, 5);
    expect(const ScoreLine(done: 50, target: 0, max: 20).points, 0);
  });

  test('the whole score', () {
    final clients = [
      client('c', owner: 'azat'),
      client('n1', owner: 'azat', by: 'azat', created: DateTime(2026, 11, 2), last: DateTime(2026, 11, 3)),
      client('n2', owner: 'azat', by: 'azat', created: DateTime(2026, 11, 2)), // bought, never visited
      client('n3', owner: 'azat', by: 'azat', created: DateTime(2026, 11, 2)), // only typed in
      client('n4', owner: 'azat', by: 'sami', created: DateTime(2026, 11, 2), last: DateTime(2026, 11, 3)),
    ];
    final timeline = DayTimeline(
        uid: 'azat', day: '2026-11-02', minutes: const {TimeKind.client: 1800}, drivingKm: 0, clientStays: const [], stops: const []);
    final rows = rankPeople(
      reports: buildReports(people: [azat, sami], clients: clients, visits: const [], tasks: const [], range: nov,
          rules: VisitRules.defaults, now: DateTime(2026, 12)),
      range: nov, visits: const [], visitedBefore: const {}, clients: {for (final c in clients) c.id: c},
      newClientsFrom: clients,
      routing: routingReport(people: [azat, sami], visits: const [], clients: const {}, range: nov, timelines: {'azat_2026-11-02': timeline}),
      credits: creditSales(orders: [order(1, 'c', 100000, seller: 2), order(2, 'n2', 0, seller: 1)], clients: clients, users: [azat, sami], range: nov),
    );
    final a = rows.first;
    expect(a.report.user.id, 'azat');
    double pts(ScorePart p) => a.scoreLines[p]!.points;
    expect(pts(ScorePart.time), closeTo(10, 1e-9)); // 30 of 60 h
    expect(pts(ScorePart.newClients), closeTo(3, 1e-9)); // 2 of 10
    expect(pts(ScorePart.salesValue), closeTo(12.5, 1e-9)); // half
    expect(pts(ScorePart.orders), closeTo(10 * 2 / 60, 1e-9));
    expect(a.scoreMax, 100);
    expect(a.sales!.otherOrders, 1);
  });

  Widget app(Widget child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      );

  testWidgets('settings form: saves only at 100 points', (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ScoreSettings? saved;
    await tester.pumpWidget(app(ScoreSettingsForm(initial: ScoreSettings.defaults, people: [azat], onSave: (s) async => saved = s)));
    Finder field(String k) => find.byKey(ValueKey(k));
    await tester.enterText(field('weight.visits'), '20');
    await tester.pump();
    await tester.tap(find.text('Save'));
    expect(saved, isNull);
    await tester.enterText(field('weight.orders'), '٢٠');
    await tester.enterText(field('person.azat'), '90000');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved!.weights[ScorePart.visits], 20);
    expect(saved!.weights[ScorePart.orders], 20);
    expect(saved!.personSales, {'azat': 90000});
  });

  testWidgets('list: opens on the ones to check of one person', (tester) async {
    tester.view.physicalSize = const Size(1300, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final credits = creditSales(
      orders: [order(1, 'c', 100, seller: 2), order(2, 'c', 50, seller: 1), order(3, 'd', 7, seller: 1)],
      clients: [client('c', owner: 'azat'), client('d', owner: 'sami')], users: [azat, sami], range: nov);
    await tester.pumpWidget(app(ErpListView<SaleCredit>(
      spec: saleCreditSpec(AppLocalizationsEn(), nameOf: (id) => 'App $id', money: (v) => '$v', day: (d) => '$d'),
      items: credits,
      initialView: const ErpView(filters: {'issues'}, facets: {'crm': {'azat'}}),
    )));
    await tester.pumpAndSettle();
    expect(find.text('S1'), findsOneWidget);
    expect(find.text('S2'), findsNothing);
    expect(find.text('S3'), findsNothing);
    expect(find.text('Odoo 2'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
