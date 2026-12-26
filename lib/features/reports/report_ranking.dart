import '../clients/client.dart';
import '../home/stats.dart';
import '../visits/visit.dart';
import 'report.dart';
import 'report_sections.dart';
import 'routing_pace.dart';
import 'sales_credit.dart';
import 'score.dart';

// What Reports adds to each person's row for the end-of-month report (user
// request 2026-10-22): days in the field, client types visited (client
// tags), first visits vs re-visits, new clients, the average day, whether
// the target was reached, and a ranking score (score.dart). Each person's report is also
// downloaded as a PDF (report_pdf.dart).

/// Visits and distinct clients of one client tag.
typedef TagCount = ({int clients, int visits});

/// The average of a person's days in the field that have a GPS timeline.
class AverageDay {
  const AverageDay({
    required this.days,
    required this.split,
    required this.drivingKm,
    this.firstClientMin,
    this.lastClientMin,
  });

  final int days;

  /// Minutes a day per kind of time.
  final TimeSplit split;
  final double drivingKm;

  /// Arrival at the first client / departure from the last, in minutes after midnight.
  final int? firstClientMin;
  final int? lastClientMin;
}

/// One person's row of the team table with the rank.
class RankedPerson {
  const RankedPerson({
    required this.report,
    required this.routing,
    required this.workDays,
    required this.visitsByClient,
    required this.firstClients,
    required this.revisitedClients,
    required this.byTag,
    required this.newClientList,
    required this.scoreLines,
    this.sales,
    required this.rank,
    this.distance,
  });

  /// Visits, calls, target, coverage, plan … for the period.
  final PersonReport report;

  /// Their routing days and timelines; null when not in the routing report.
  final RoutingRow? routing;

  /// Days with at least one visit.
  final int workDays;

  /// Client id → their visits there in the period (calls not counted).
  final Map<String, int> visitsByClient;

  /// Clients nobody had visited before, first visited in the period by this
  /// person; and the clients they visited that had been visited before.
  final List<String> firstClients;
  final List<String> revisitedClients;

  /// Tag id ('' = no tag) → clients visited and visits. A client with two
  /// tags counts under both.
  final Map<String, TagCount> byTag;

  /// Clients added in the app by them or imported for them in the period,
  /// newest first.
  final List<Client> newClientList;
  int get newClients => newClientList.length;

  /// The parts of the score; without the sales parts when the viewer has no
  /// access to sales orders ([scoreMax] is then under 100).
  final Map<ScorePart, ScoreLine> scoreLines;
  double get score => scoreLines.values.fold(0.0, (s, l) => s + l.points);
  int get scoreMax => scoreLines.values.fold(0, (s, l) => s + l.max);

  /// Orders of their clients in the period; null = no access to sales.
  final PersonSales? sales;

  /// 1 = best.
  final int rank;

  double? get targetShare => report.target > 0 ? report.contacts / report.target : null;
  bool get targetAchieved => report.target > 0 && report.contacts >= report.target.round();
  double? get efficiency => routing?.averageRate;
  AverageDay? get averageDay => routing == null ? null : averageDayOf(routing!.timelines);

  /// Km travelled on their working days with a GPS timeline (off days left
  /// out); null without such a day. See [fieldDistance].
  final FieldDistance? distance;
  double? get distanceKm => distance?.km;
  int get gpsDays => distance?.days ?? 0;
}

typedef FieldDistance = ({double km, int days});

/// Km travelled on the days of [timelines] that aren't off days (user
/// request 2026-10-31: weekly days off, holidays and leave don't count):
/// straight lines between the phone's fixes in work hours, so a little under
/// the road distance. Null when no working day has a timeline.
FieldDistance? fieldDistance(List<DayTimeline> timelines, bool Function(String day) isOffDay) {
  final days = [for (final t in timelines) if (!isOffDay(t.day)) t];
  if (days.isEmpty) return null;
  return (km: days.fold(0.0, (s, t) => s + t.drivingKm), days: days.length);
}

/// Ranks [reports] (the whole team, so a person's rank doesn't depend on
/// who is shown). [visits]: the period's visits and calls of everyone (for
/// who visited a client first), hidden clients left out. [visitedBefore]:
/// clients with a visit before the period. [clients]: every client by id,
/// for tags. [newClientsFrom]: the clients new clients are counted from.
List<RankedPerson> rankPeople({
  required List<PersonReport> reports,
  required StatsRange range,
  required List<Visit> visits,
  required Set<String> visitedBefore,
  required Map<String, Client> clients,
  required List<Client> newClientsFrom,
  required RoutingReport routing,
  // ('uid', 'yyyy-MM-dd') → a day off for them: not counted in the distance.
  bool Function(String uid, String day)? isOffDay,
  // A working weekday of theirs (null = every day).
  bool Function(String uid, DateTime day)? isScheduled,
  ScoreSettings settings = ScoreSettings.defaults,
  // Who the period's orders count for; null = no access to sales orders.
  List<SaleCredit>? credits,
}) {
  final inRange = visits.where((v) => !v.isCall && v.checkedInAt != null && range.contains(v.checkedInAt!)).toList()
    ..sort((a, b) => a.checkedInAt!.compareTo(b.checkedInAt!));
  // Who visited each client first in the period.
  final firstVisitor = <String, String>{};
  for (final v in inRange) {
    firstVisitor.putIfAbsent(v.clientId, () => v.salesExecId);
  }
  final routingRows = {for (final r in routing.rows) r.user.id: r};
  String nameOf(String id) => clients[id]?.name.toLowerCase() ?? '';

  final counts = [
    for (final report in reports)
      () {
        final uid = report.user.id;
        final mine = inRange.where((v) => v.salesExecId == uid).toList();
        final byClient = <String, int>{};
        for (final v in mine) {
          byClient[v.clientId] = (byClient[v.clientId] ?? 0) + 1;
        }
        final first = [
          for (final id in byClient.keys)
            if (!visitedBefore.contains(id) && firstVisitor[id] == uid) id,
        ]..sort((a, b) => nameOf(a).compareTo(nameOf(b)));
        final revisited = [
          for (final id in byClient.keys)
            if (!first.contains(id)) id,
        ]..sort((a, b) => nameOf(a).compareTo(nameOf(b)));

        final tagClients = <String, Set<String>>{}, tagVisits = <String, int>{};
        for (final v in mine) {
          final tags = clients[v.clientId]?.tagIds ?? const <String>[];
          for (final t in tags.isEmpty ? const [''] : tags) {
            (tagClients[t] ??= {}).add(v.clientId);
            tagVisits[t] = (tagVisits[t] ?? 0) + 1;
          }
        }
        return _Counts(
          report: report,
          routing: routingRows[uid],
          workDays: {for (final v in mine) DateTime(v.checkedInAt!.year, v.checkedInAt!.month, v.checkedInAt!.day)}.length,
          byClient: byClient,
          first: first,
          revisited: revisited,
          byTag: {for (final t in tagClients.keys) t: (clients: tagClients[t]!.length, visits: tagVisits[t]!)},
          newClients: newClientsReport(clients: newClientsFrom, people: {uid}, range: range).clients,
        );
      }(),
  ];

  final buyers = {for (final c in credits ?? const <SaleCredit>[]) ?c.client?.id};
  Map<ScorePart, ScoreLine> linesOf(_Counts c, PersonSales? sales) {
    final u = c.report.user;
    final months = monthsWorked(
      range,
      scheduled: (d) => isScheduled?.call(u.id, d) ?? true,
      isOff: (d) => isOffDay?.call(u.id, dayKey(d)) ?? false,
    );
    final minutes = (c.routing?.timelines ?? const <DayTimeline>[]).fold(0, (s, t) => s + (t.minutes[TimeKind.client] ?? 0));
    double done(ScorePart p) => switch (p) {
          ScorePart.visits => c.report.contacts.toDouble(),
          ScorePart.time => minutes / 60,
          ScorePart.newClients => scoredNewClients(newClientsFrom, u.id, range, buyers).length.toDouble(),
          ScorePart.salesValue => sales?.value ?? 0,
          ScorePart.orders => (sales?.orders ?? 0).toDouble(),
        };
    return {
      for (final p in ScorePart.values)
        if (sales != null || !salesParts.contains(p))
          p: ScoreLine(done: done(p), target: settings.monthlyTarget(u, p) * months, max: settings.weights[p]!),
    };
  }

  double total(Map<ScorePart, ScoreLine> p) => p.values.fold(0.0, (s, l) => s + l.points);
  final scored = [for (final c in counts)
      () {
        final sales = credits == null ? null : salesOf(credits, c.report.user.id);
        return (c: c, sales: sales, parts: linesOf(c, sales));
      }(),
  ]..sort((a, b) {
      final s = total(b.parts).compareTo(total(a.parts));
      if (s != 0) return s;
      final v = b.c.report.contacts.compareTo(a.c.report.contacts);
      return v != 0 ? v : a.c.report.user.name.compareTo(b.c.report.user.name);
    });
  // Equal scores (to one decimal) share a rank.
  final ranks = <int>[];
  for (final (i, s) in scored.indexed) {
    final tie = i > 0 && (total(s.parts) * 10).round() == (total(scored[i - 1].parts) * 10).round();
    ranks.add(tie ? ranks.last : i + 1);
  }

  return [
    for (final (i, s) in scored.indexed)
      RankedPerson(
        report: s.c.report,
        routing: s.c.routing,
        workDays: s.c.workDays,
        visitsByClient: s.c.byClient,
        firstClients: s.c.first,
        revisitedClients: s.c.revisited,
        byTag: s.c.byTag,
        newClientList: s.c.newClients,
        scoreLines: s.parts,
        sales: s.sales,
        rank: ranks[i],
        distance: s.c.routing == null
            ? null
            : fieldDistance(s.c.routing!.timelines, (day) => isOffDay?.call(s.c.report.user.id, day) ?? false),
      ),
  ];
}

/// 'yyyy-MM-dd'.
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// New clients that score: added in the app by [uid] in the period, with a
/// visit, a call or an order since (a name typed in alone doesn't count).
List<Client> scoredNewClients(List<Client> clients, String uid, StatsRange range, Set<String> buyers) => [
      for (final c in clients)
        if (c.source == 'manual' &&
            (c.createdBy.isEmpty ? c.assignedTo : c.createdBy) == uid &&
            c.createdAt != null &&
            range.contains(c.createdAt!) &&
            (c.lastVisitAt != null || buyers.contains(c.id)))
          c,
    ];

/// A person's counts before scoring.
class _Counts {
  const _Counts({
    required this.report,
    required this.routing,
    required this.workDays,
    required this.byClient,
    required this.first,
    required this.revisited,
    required this.byTag,
    required this.newClients,
  });

  final PersonReport report;
  final RoutingRow? routing;
  final int workDays;
  final Map<String, int> byClient;
  final List<String> first;
  final List<String> revisited;
  final Map<String, TagCount> byTag;
  final List<Client> newClients;
}

/// The average of the days with at least one client stay; null without one.
AverageDay? averageDayOf(List<DayTimeline> timelines) {
  final days = timelines.where((t) => t.clientStays.isNotEmpty).toList();
  if (days.isEmpty) return null;
  final total = addSplits(days.map((t) => t.minutes));
  int? meanMinute(Iterable<DateTime?> times) {
    final m = [for (final t in times) if (t != null) t.hour * 60 + t.minute];
    return m.isEmpty ? null : (m.fold(0, (s, x) => s + x) / m.length).round();
  }

  return AverageDay(
    days: days.length,
    split: {for (final k in TimeKind.values) k: ((total[k] ?? 0) / days.length).round()},
    drivingKm: days.fold(0.0, (s, t) => s + t.drivingKm) / days.length,
    firstClientMin: meanMinute(days.map((t) => t.firstClientAt)),
    lastClientMin: meanMinute(days.map((t) => t.lastClientAt)),
  );
}

/// "08:45" from minutes after midnight.
String clockOf(int minutes) => '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
