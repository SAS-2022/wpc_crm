import '../visits/visit.dart';
import 'odoo_client_data.dart';

// Client analytics (2026-12-13, user; developer only for now): Odoo
// quotations / orders of one client against our visits and calls.
// User decisions: a visit is "productive" when a quotation or order of that
// client follows within 14 days; default period = last 12 months; both
// companies, with a company filter. Pure (tested in test/client_analytics_test.dart).

const productiveVisitDays = 14;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Last 12 months ending today: from the 1st of the month 11 months back.
(DateTime, DateTime) last12Months(DateTime now) => (DateTime(now.year, now.month - 11), _day(now));

class MonthStat {
  MonthStat(this.month);
  final DateTime month; // 1st of the month
  double sales = 0; // confirmed orders, excl. VAT
  int orders = 0;
  double quoted = 0; // every quotation issued that month (any outcome), excl. VAT
  int quotes = 0;
  int visits = 0;
  int calls = 0;
}

class ShareRow {
  ShareRow(this.key, this.label);
  final String key, label;
  double amount = 0;
  double previous = 0; // same length of time just before the period
  final Map<String, double> qtyByUom = {};
  final Set<int> orders = {};

  /// Change vs the previous period, null when there was nothing before.
  double? get change => previous > 0 ? (amount - previous) / previous : null;
}

class VisitorStat {
  VisitorStat(this.uid);
  final String uid;
  int visits = 0;
  int productive = 0;
}

class ClientAnalytics {
  ClientAnalytics({
    required this.from,
    required this.to,
    required this.months,
    required this.visits,
    required this.calls,
    required this.quotes,
    required this.quotedValue,
    required this.orders,
    required this.sales,
    required this.cancelled,
    required this.openQuotes,
    required this.productiveVisits,
    required this.daysVisitToOrder,
    required this.orderGapDays,
    required this.visitGapDays,
    required this.lastOrder,
    required this.daysSinceLastOrder,
    required this.visitors,
    required this.products,
    required this.decors,
    required this.colors,
  });

  final DateTime from, to;
  final List<MonthStat> months;
  final int visits, calls, quotes, orders, cancelled, openQuotes, productiveVisits;
  final double quotedValue, sales;
  /// Median days from a visit to the next order (visits followed by one).
  final double? daysVisitToOrder;
  /// Median days between orders / between visits (all time, so the rhythm is steady).
  final double? orderGapDays, visitGapDays;
  final DateTime? lastOrder;
  final int? daysSinceLastOrder;
  final List<VisitorStat> visitors;
  final List<ShareRow> products, decors, colors;

  /// Confirmed among the quotations issued in the period.
  double? get quoteToOrder => quotes > 0 ? orders / quotes : null;
  double? get salesPerVisit => visits > 0 ? sales / visits : null;
  double? get productiveRate => visits > 0 ? productiveVisits / visits : null;
  double? get visitsPerOrder => orders > 0 ? visits / orders : null;

  /// Usually orders regularly (3+ orders) and is now well past that gap.
  bool get lateToOrder =>
      orderGapDays != null && daysSinceLastOrder != null && daysSinceLastOrder! > orderGapDays! * 1.5 && daysSinceLastOrder! >= 14;
}

double? _median(List<int> v) {
  if (v.isEmpty) return null;
  final s = [...v]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m].toDouble() : (s[m - 1] + s[m]) / 2;
}

/// Days between consecutive distinct days.
List<int> _gaps(Iterable<DateTime> days) {
  final d = {for (final x in days) _day(x)}.toList()..sort();
  return [for (var i = 1; i < d.length; i++) d[i].difference(d[i - 1]).inDays];
}

ClientAnalytics clientAnalytics({
  required List<OdooOrder> orders,
  required List<Visit> visits,
  required DateTime from,
  required DateTime to,
  required DateTime now,
  String? company,
}) {
  final start = _day(from);
  final end = _day(to).add(const Duration(days: 1)); // exclusive
  bool inPeriod(DateTime? d) => d != null && !d.isBefore(start) && d.isBefore(end);
  final length = end.difference(start);
  final prevStart = start.subtract(length);
  bool inPrevious(DateTime? d) => d != null && !d.isBefore(prevStart) && d.isBefore(start);

  // Orders of the chosen company; empty quotations (opened, never filled) don't count.
  final real = [
    for (final o in orders)
      if (!o.isEmpty && o.date != null && (company == null || o.company == company)) o,
  ];
  final confirmed = [for (final o in real) if (o.isConfirmed) o];
  final ourVisits = [for (final v in visits) if (!v.isCall && v.checkedInAt != null) v];
  final ourCalls = [for (final v in visits) if (v.isCall && v.checkedInAt != null) v];

  // Months of the period.
  final months = <MonthStat>[];
  for (var m = DateTime(start.year, start.month); m.isBefore(end); m = DateTime(m.year, m.month + 1)) {
    months.add(MonthStat(m));
  }
  MonthStat? monthOf(DateTime d) {
    for (final m in months) {
      if (m.month.year == d.year && m.month.month == d.month) return m;
    }
    return null;
  }

  for (final o in real.where((o) => inPeriod(o.date))) {
    final m = monthOf(o.date!);
    m?.quotes++;
    m?.quoted = (m.quoted) + o.untaxed;
    if (o.isConfirmed && m != null) {
      m.orders++;
      m.sales += o.untaxed;
    }
  }
  for (final v in ourVisits.where((v) => inPeriod(v.checkedInAt))) {
    monthOf(v.checkedInAt!)?.visits++;
  }
  for (final c in ourCalls.where((c) => inPeriod(c.checkedInAt))) {
    monthOf(c.checkedInAt!)?.calls++;
  }

  // Productive visits: a quotation or order (any outcome) within 14 days after.
  final realDays = [for (final o in real) o.date!]..sort();
  final orderDays = [for (final o in confirmed) o.date!]..sort();
  final periodVisits = [for (final v in ourVisits) if (inPeriod(v.checkedInAt)) v];
  final byVisitor = <String, VisitorStat>{};
  var productive = 0;
  final toOrder = <int>[];
  for (final v in periodVisits) {
    final t = v.checkedInAt!;
    final limit = t.add(const Duration(days: productiveVisitDays));
    final isProductive = realDays.any((d) => !d.isBefore(_day(t)) && !d.isAfter(limit));
    if (isProductive) productive++;
    final s = byVisitor.putIfAbsent(v.salesExecId, () => VisitorStat(v.salesExecId));
    s.visits++;
    if (isProductive) s.productive++;
    final next = orderDays.where((d) => !d.isBefore(_day(t))).firstOrNull;
    if (next != null) toOrder.add(_day(next).difference(_day(t)).inDays);
  }

  // Rhythm over all time (a 12-month window hides slow clients' rhythm).
  final orderGaps = _gaps(orderDays);
  final lastOrder = orderDays.isEmpty ? null : orderDays.last;

  // Top products / decors / colours of the period, with the previous period.
  Map<String, ShareRow> share(String Function(OdooLine) key, String Function(OdooLine) label) {
    final out = <String, ShareRow>{};
    for (final o in confirmed) {
      final now = inPeriod(o.date);
      final before = inPrevious(o.date);
      if (!now && !before) continue;
      for (final l in o.lines) {
        final k = key(l);
        if (k.isEmpty) continue;
        final r = out.putIfAbsent(k, () => ShareRow(k, label(l)));
        if (now) {
          r.amount += l.subtotal;
          r.qtyByUom.update(l.uom, (q) => q + l.qty, ifAbsent: () => l.qty);
          r.orders.add(o.id);
        } else {
          r.previous += l.subtotal;
        }
      }
    }
    return out;
  }

  List<ShareRow> top(Map<String, ShareRow> m) =>
      [for (final r in m.values) if (r.amount > 0) r]..sort((a, b) => b.amount.compareTo(a.amount));

  final sales = confirmed.where((o) => inPeriod(o.date)).fold(0.0, (s, o) => s + o.untaxed);
  final periodReal = [for (final o in real) if (inPeriod(o.date)) o];
  return ClientAnalytics(
    from: start,
    to: _day(to),
    months: months,
    visits: periodVisits.length,
    calls: ourCalls.where((c) => inPeriod(c.checkedInAt)).length,
    quotes: periodReal.length,
    quotedValue: periodReal.fold(0.0, (s, o) => s + o.untaxed),
    orders: confirmed.where((o) => inPeriod(o.date)).length,
    sales: sales,
    cancelled: periodReal.where((o) => o.isCancelled).length,
    openQuotes: periodReal.where((o) => o.isQuotation).length,
    productiveVisits: productive,
    daysVisitToOrder: _median(toOrder),
    orderGapDays: orderGaps.length >= 2 ? _median(orderGaps) : null,
    visitGapDays: _median(_gaps(ourVisits.map((v) => v.checkedInAt!))),
    lastOrder: lastOrder,
    daysSinceLastOrder: lastOrder == null ? null : _day(now).difference(_day(lastOrder)).inDays,
    visitors: byVisitor.values.toList()..sort((a, b) => b.visits.compareTo(a.visits)),
    products: top(share((l) => l.productId != null ? 'p${l.productId}' : l.name, (l) => l.name)),
    decors: top(share((l) => l.decor, (l) => [l.decorCode, l.color].where((x) => x.isNotEmpty).join(' · '))),
    colors: top(share((l) => l.color.trim().toLowerCase(), (l) => l.color.trim())),
  );
}
