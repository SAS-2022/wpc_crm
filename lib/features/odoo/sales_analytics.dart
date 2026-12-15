import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../core/city_areas.dart';
import '../visits/visit.dart';
import 'client_analytics.dart';

// Dashboard sales analytics (2026-12-13, developer only for now): every Odoo
// order and the product × customer sums of the last 24 months (read nightly by
// the `odooAnalytics` functions, functions/odooAnalytics.js) against our
// visits and calls. Sales are counted for the client's CURRENT salesperson
// (`assignedTo`) and region (main location). Pure (tested in
// test/sales_analytics_test.dart); same "productive visit" rule as the
// client page (client_analytics.dart).

/// Odoo company ids we read ("DONT USE - SC", id 2, never).
const odooCompanyNames = {1: 'Wood Panels Co', 4: 'WPC Service Center'};

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime? _parseDay(Object? v) => v is String && v.length >= 10 ? DateTime.tryParse(v.substring(0, 10)) : null;
double _num(Object? v) => v is num ? v.toDouble() : 0;
int? _int(Object? v) => v is num ? v.toInt() : null;
String _str(Object? v) => v is String ? v : '';
List<Map<String, Object?>> _rows(Object? v) =>
    [for (final r in (v is List ? v : const [])) if (r is Map) r.map((k, v) => MapEntry('$k', v))];

class AOrder {
  AOrder(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        clientId = m['c'] as String?,
        partnerId = _int(m['p']),
        state = _str(m['s']),
        day = _parseDay(m['d']) ?? DateTime(2000),
        untaxed = _num(m['u']),
        companyId = _int(m['co']),
        odooSalesperson = _str(m['sp']);
  final int id;
  final String? clientId;
  final int? partnerId;
  final String state, odooSalesperson;
  final DateTime day;
  final double untaxed;
  final int? companyId;
  bool get isQuotation => state == 'draft' || state == 'sent';
  bool get isConfirmed => state == 'sale';
  bool get isCancelled => state == 'cancel';
}

class ALine {
  ALine(Map<String, Object?> m)
      : month = _parseDay('${_str(m['m'])}-01') ?? DateTime(2000),
        productId = _int(m['pr']) ?? 0,
        clientId = m['c'] as String?,
        partnerId = _int(m['p']),
        companyId = _int(m['co']),
        amount = _num(m['a']),
        qty = _num(m['q']);
  final DateTime month;
  final int productId;
  final String? clientId;
  final int? partnerId;
  final int? companyId;
  final double amount, qty;
}

class AProduct {
  AProduct(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = _str(m['n']),
        decorCode = _str(m['dc']).trim(),
        color = _str(m['cl']).trim(),
        uom = _str(m['uom']);
  final int id;
  final String name, decorCode, color, uom;
}

class SalesData {
  SalesData(Map<String, Object?> m)
      : at = _int(m['at']) == null ? null : DateTime.fromMillisecondsSinceEpoch(_int(m['at'])!),
        orders = [for (final r in _rows(m['orders'])) AOrder(r)],
        lines = [for (final r in _rows(m['lines'])) ALine(r)],
        products = {for (final r in _rows(m['products'])) _int(r['id']) ?? 0: AProduct(r)},
        partnerNames = {for (final r in _rows(m['partners'])) _int(r['id']) ?? 0: _str(r['n'])},
        firstLineMonth = [for (final x in (m['months'] is List ? m['months'] as List : const [])) _parseDay('$x-01')]
            .whereType<DateTime>()
            .firstOrNull;
  final DateTime? at;
  final List<AOrder> orders;
  final List<ALine> lines;
  final Map<int, AProduct> products;
  final Map<int, String> partnerNames;
  /// Product sums exist from this month on (24 months back).
  final DateTime? firstLineMonth;
}

Map<String, Object?> _map(Object? v) => v is Map ? v.map((k, v) => MapEntry('$k', v)) : {};

/// The function's answer: a gzip + base64 JSON string (`gz`) since
/// 2026-12-13, else the plain map.
Map<String, Object?> decodeSalesAnswer(Object? data) {
  final m = _map(data);
  final gz = m['gz'];
  if (gz is! String) return m;
  return _map(jsonDecode(utf8.decode(GZipDecoder().decodeBytes(base64Decode(gz)))));
}

/// Kept for the session so reopening the page is instant (the copy changes
/// only nightly or with "Read again"); older than [_keepFor] = asked again.
Future<SalesData>? _cached;
DateTime? _cachedAt;
const _keepFor = Duration(minutes: 30);

/// The saved analytics (read from Odoo when missing or [refresh]).
Future<SalesData> fetchSalesAnalytics({bool refresh = false}) {
  final at = _cachedAt;
  if (!refresh && _cached != null && at != null && DateTime.now().difference(at) < _keepFor) return _cached!;
  final f = FirebaseFunctions.instance
      .httpsCallable('odooAnalytics', options: HttpsCallableOptions(timeout: const Duration(minutes: 5)))
      .call<Object?>({'refresh': refresh, 'gz': true})
      .then((res) => SalesData(decodeSalesAnswer(res.data)));
  _cached = f;
  _cachedAt = DateTime.now();
  f.catchError((Object _) {
    if (identical(_cached, f)) _cached = null; // a failure is not kept
    return SalesData(const {});
  });
  return f;
}

/// What the dashboard needs of a CRM client.
class AClient {
  const AClient({required this.id, required this.name, this.owner, this.region, this.lastVisitAt});
  final String id, name;
  final String? owner;
  final SaudiRegion? region;
  final DateTime? lastVisitAt;
}

class PersonSales {
  PersonSales(this.uid);
  final String uid; // '' = no salesperson
  final Set<String> clients = {}, buying = {};
  double sales = 0;
  int orders = 0, quotes = 0, visits = 0, calls = 0, productive = 0, late = 0;
  double? get quoteToOrder => quotes > 0 ? orders / quotes : null;
  double? get productiveRate => visits > 0 ? productive / visits : null;
  double? get salesPerVisit => visits > 0 ? sales / visits : null;
}

class RegionSales {
  RegionSales(this.region);
  final SaudiRegion? region; // null = no location
  final Set<String> clients = {}, buying = {};
  double sales = 0;
  int orders = 0, visits = 0, calls = 0;
}

/// A client on one of the action lists.
class ClientFlag {
  ClientFlag(this.client);
  final AClient client;
  double sales = 0; // in the period
  double yearSales = 0; // last 12 months
  int orders = 0, visits = 0;
  double? gapDays;
  int? daysSinceOrder;
}

class OpenQuote {
  OpenQuote(this.order, this.name, this.ageDays);
  final AOrder order;
  final String name;
  final int ageDays;
}

class DashboardAnalytics {
  DashboardAnalytics({
    required this.total,
    required this.people,
    required this.regions,
    required this.late,
    required this.visitedNotBuying,
    required this.buyingNotVisited,
    required this.openQuotes,
    required this.scopeClients,
    required this.buyingClients,
    required this.visitedClients,
    required this.unlinkedSales,
    required this.productsFrom,
  });
  /// Totals, months, funnel, visitors, top products / decors / colours.
  final ClientAnalytics total;
  final List<PersonSales> people;
  final List<RegionSales> regions;
  final List<ClientFlag> late, visitedNotBuying, buyingNotVisited;
  final List<OpenQuote> openQuotes;
  final int scopeClients, buyingClients, visitedClients;
  /// Sales of Odoo customers not linked to a client (counted only without filters).
  final double unlinkedSales;
  /// First month the product sums cover when the period starts earlier.
  final DateTime? productsFrom;
}

const visitedNotBuyingMin = 3; // visits in the period
const notVisitedDays = 90;

double? _median(List<int> v) {
  if (v.isEmpty) return null;
  final s = [...v]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m].toDouble() : (s[m - 1] + s[m]) / 2;
}

DashboardAnalytics dashboardAnalytics({
  required SalesData data,
  required List<AClient> clients,
  required List<Visit> visits,
  required DateTime from,
  required DateTime to,
  required DateTime now,
  int? company,
  Set<String> people = const {},
  SaudiRegion? region,
}) {
  final start = _day(from);
  final end = _day(to).add(const Duration(days: 1)); // exclusive
  bool inPeriod(DateTime d) => !d.isBefore(start) && d.isBefore(end);
  final byId = {for (final c in clients) c.id: c};
  final filtered = people.isNotEmpty || region != null;
  bool inScope(String? clientId) {
    if (clientId == null) return !filtered;
    final c = byId[clientId];
    if (c == null) return !filtered;
    if (people.isNotEmpty && !people.contains(c.owner ?? '')) return false;
    if (region != null && c.region != region) return false;
    return true;
  }

  bool companyOk(int? co) => company == null || co == company;

  final orders = [for (final o in data.orders) if (companyOk(o.companyId) && inScope(o.clientId)) o];
  final ourVisits = [for (final v in visits) if (v.checkedInAt != null && inScope(v.clientId)) v];

  // Months of the period.
  final months = <MonthStat>[
    for (var m = DateTime(start.year, start.month); m.isBefore(end); m = DateTime(m.year, m.month + 1)) MonthStat(m),
  ];
  final monthIndex = {for (final (i, m) in months.indexed) m.month.year * 12 + m.month.month: i};
  MonthStat? monthOf(DateTime d) {
    final i = monthIndex[d.year * 12 + d.month];
    return i == null ? null : months[i];
  }

  final person = <String, PersonSales>{};
  PersonSales personOf(String? clientId) => person.putIfAbsent(byId[clientId]?.owner ?? '', () => PersonSales(byId[clientId]?.owner ?? ''));
  final regions = <SaudiRegion?, RegionSales>{};
  RegionSales? regionOf(String? clientId) {
    final c = byId[clientId];
    if (c == null) return null;
    return regions.putIfAbsent(c.region, () => RegionSales(c.region));
  }

  for (final c in clients) {
    if (!inScope(c.id)) continue;
    personOf(c.id).clients.add(c.id);
    regionOf(c.id)!.clients.add(c.id);
  }

  // Orders of the period.
  var quotes = 0, ordersN = 0, cancelled = 0, openQuotes = 0;
  var quoted = 0.0, sales = 0.0, unlinked = 0.0;
  final buying = <String>{};
  final periodOrdersOf = <String, List<AOrder>>{};
  for (final o in orders) {
    if (!inPeriod(o.day)) continue;
    quotes++;
    quoted += o.untaxed;
    final m = monthOf(o.day);
    m?.quotes++;
    if (m != null) m.quoted += o.untaxed;
    if (o.isCancelled) cancelled++;
    if (o.isQuotation) openQuotes++;
    final p = o.clientId != null && byId.containsKey(o.clientId) ? personOf(o.clientId) : null;
    p?.quotes++;
    if (o.clientId != null) periodOrdersOf.putIfAbsent(o.clientId!, () => []).add(o);
    if (!o.isConfirmed) continue;
    ordersN++;
    sales += o.untaxed;
    if (m != null) {
      m.orders++;
      m.sales += o.untaxed;
    }
    if (o.clientId == null) {
      unlinked += o.untaxed;
      continue;
    }
    buying.add(o.clientId!);
    if (p != null) {
      p.orders++;
      p.sales += o.untaxed;
      p.buying.add(o.clientId!);
    }
    final r = regionOf(o.clientId);
    if (r != null) {
      r.orders++;
      r.sales += o.untaxed;
      r.buying.add(o.clientId!);
    }
  }

  // Visits: productive when a quotation or order of that client follows within 14 days.
  final orderDaysOf = <String, List<DateTime>>{};
  final saleDaysOf = <String, List<DateTime>>{};
  for (final o in orders) {
    if (o.clientId == null) continue;
    orderDaysOf.putIfAbsent(o.clientId!, () => []).add(o.day);
    if (o.isConfirmed) saleDaysOf.putIfAbsent(o.clientId!, () => []).add(o.day);
  }
  for (final l in saleDaysOf.values) {
    l.sort();
  }
  var visitsN = 0, callsN = 0, productive = 0;
  final visited = <String>{};
  final visitsOf = <String, int>{};
  final visitors = <String, VisitorStat>{};
  final toOrder = <int>[];
  for (final v in ourVisits) {
    final t = v.checkedInAt!;
    if (!inPeriod(t)) continue;
    final m = monthOf(t);
    final p = byId.containsKey(v.clientId) ? personOf(v.clientId) : null;
    final r = regionOf(v.clientId);
    if (v.isCall) {
      callsN++;
      m?.calls++;
      p?.calls++;
      r?.calls++;
      continue;
    }
    visitsN++;
    m?.visits++;
    p?.visits++;
    r?.visits++;
    visited.add(v.clientId);
    visitsOf.update(v.clientId, (n) => n + 1, ifAbsent: () => 1);
    final day = _day(t);
    final limit = t.add(const Duration(days: productiveVisitDays));
    final isProductive = (orderDaysOf[v.clientId] ?? const []).any((d) => !d.isBefore(day) && !d.isAfter(limit));
    final s = visitors.putIfAbsent(v.salesExecId, () => VisitorStat(v.salesExecId));
    s.visits++;
    if (isProductive) {
      productive++;
      p?.productive++;
      s.productive++;
    }
    final next = (saleDaysOf[v.clientId] ?? const <DateTime>[]).where((d) => !d.isBefore(day)).firstOrNull;
    if (next != null) toOrder.add(next.difference(day).inDays);
  }

  // Late to order: usual gap between orders (3+ orders, all time) well passed.
  final today = _day(now);
  final yearAgo = today.subtract(const Duration(days: 365));
  final late = <ClientFlag>[];
  final flags = <String, ClientFlag>{};
  ClientFlag flagOf(String id) => flags.putIfAbsent(id, () {
        final f = ClientFlag(byId[id]!);
        for (final o in periodOrdersOf[id] ?? const <AOrder>[]) {
          if (!o.isConfirmed) continue;
          f.orders++;
          f.sales += o.untaxed;
        }
        f.visits = visitsOf[id] ?? 0;
        for (final o in orders) {
          if (o.clientId == id && o.isConfirmed && !o.day.isBefore(yearAgo)) f.yearSales += o.untaxed;
        }
        return f;
      });
  for (final e in saleDaysOf.entries) {
    if (!byId.containsKey(e.key)) continue;
    final days = {for (final d in e.value) _day(d)}.toList()..sort();
    if (days.length < 3) continue;
    final gap = _median([for (var i = 1; i < days.length; i++) days[i].difference(days[i - 1]).inDays]);
    final since = today.difference(days.last).inDays;
    if (gap == null || since <= gap * 1.5 || since < 14 || since > 730) continue;
    final f = flagOf(e.key)
      ..gapDays = gap
      ..daysSinceOrder = since;
    late.add(f);
    personOf(e.key).late++;
  }
  late.sort((a, b) => b.yearSales.compareTo(a.yearSales));

  final visitedNotBuying = [
    for (final e in visitsOf.entries)
      if (e.value >= visitedNotBuyingMin &&
          byId.containsKey(e.key) &&
          !(periodOrdersOf[e.key] ?? const <AOrder>[]).any((o) => !o.isCancelled))
        flagOf(e.key),
  ]..sort((a, b) => b.visits.compareTo(a.visits));

  final notVisitedSince = today.subtract(const Duration(days: notVisitedDays));
  final buyingNotVisited = [
    for (final id in buying)
      if (byId[id] != null && (byId[id]!.lastVisitAt == null || byId[id]!.lastVisitAt!.isBefore(notVisitedSince))) flagOf(id),
  ]..sort((a, b) => b.sales.compareTo(a.sales));

  final open = [
    for (final o in orders)
      if (o.isQuotation && today.difference(o.day).inDays <= 365)
        OpenQuote(o, o.clientId != null ? (byId[o.clientId]?.name ?? '') : (data.partnerNames[o.partnerId] ?? ''),
            today.difference(o.day).inDays),
  ]..sort((a, b) => b.order.untaxed.compareTo(a.order.untaxed));

  // Top products / decors / colours from the monthly sums.
  final firstMonth = DateTime(start.year, start.month);
  final monthsLong = months.length;
  final prevFirst = DateTime(firstMonth.year, firstMonth.month - monthsLong);
  Map<String, ShareRow> share(String Function(AProduct) key, String Function(AProduct) label) {
    final out = <String, ShareRow>{};
    for (final l in data.lines) {
      if (!companyOk(l.companyId) || !inScope(l.clientId)) continue;
      final now = !l.month.isBefore(firstMonth) && l.month.isBefore(end);
      final before = !l.month.isBefore(prevFirst) && l.month.isBefore(firstMonth);
      if (!now && !before) continue;
      final p = data.products[l.productId];
      if (p == null) continue;
      final k = key(p);
      if (k.isEmpty) continue;
      final r = out.putIfAbsent(k, () => ShareRow(k, label(p)));
      if (now) {
        r.amount += l.amount;
        r.qtyByUom.update(p.uom, (q) => q + l.qty, ifAbsent: () => l.qty);
      } else {
        r.previous += l.amount;
      }
    }
    return out;
  }

  List<ShareRow> top(Map<String, ShareRow> m) =>
      [for (final r in m.values) if (r.amount > 0) r]..sort((a, b) => b.amount.compareTo(a.amount));
  // Previous-period trends only when the sums reach back that far.
  final first = data.firstLineMonth;
  List<ShareRow> trend(List<ShareRow> rows) {
    if (first != null && prevFirst.isBefore(first)) {
      for (final r in rows) {
        r.previous = 0;
      }
    }
    return rows;
  }

  final total = ClientAnalytics(
    from: start,
    to: _day(to),
    months: months,
    visits: visitsN,
    calls: callsN,
    quotes: quotes,
    quotedValue: quoted,
    orders: ordersN,
    sales: sales,
    cancelled: cancelled,
    openQuotes: openQuotes,
    productiveVisits: productive,
    daysVisitToOrder: _median(toOrder),
    orderGapDays: null,
    visitGapDays: null,
    lastOrder: null,
    daysSinceLastOrder: null,
    visitors: visitors.values.toList()..sort((a, b) => b.visits.compareTo(a.visits)),
    products: trend(top(share((p) => 'p${p.id}', (p) => p.name))),
    decors: trend(top(share((p) => p.decorCode.toUpperCase(), (p) => [p.decorCode, p.color].where((x) => x.isNotEmpty).join(' · ')))),
    colors: trend(top(share((p) => p.color.toLowerCase(), (p) => p.color))),
  );

  return DashboardAnalytics(
    total: total,
    people: person.values.toList()..sort((a, b) => b.sales.compareTo(a.sales)),
    regions: regions.values.toList()..sort((a, b) => b.sales.compareTo(a.sales)),
    late: late,
    visitedNotBuying: visitedNotBuying,
    buyingNotVisited: buyingNotVisited,
    openQuotes: open,
    scopeClients: {for (final c in clients) if (inScope(c.id)) c.id}.length,
    buyingClients: buying.length,
    visitedClients: visited.length,
    unlinkedSales: unlinked,
    productsFrom: first != null && firstMonth.isBefore(first) ? first : null,
  );
}
