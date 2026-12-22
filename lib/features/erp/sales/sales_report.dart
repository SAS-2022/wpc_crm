import '../../odoo/odoo_client_data.dart';
import '../products/erp_product.dart';

// Sales analysis (2026-12-15, user: "a report like Odoo does" — Odoo's Sales →
// Reporting → Sales Analysis, the pivot / graph over `sale.report`): one fact
// per order line, measures summed into a pivot of nested row groups × one
// column group. Lines come from `erp_sale_report/{orderId}` {r: numbers,
// [reportStride] a line}, order fields from the order headers, product fields
// from `erp_products`. Pure (tested in test/sales_report_test.dart).

/// Numbers per line in `erp_sale_report.r` (functions/odooSync/sales.js
/// REPORT_STRIDE, saved as `s`): product id, qty ordered, delivered, invoiced,
/// qty to invoice, untaxed amount to invoice, subtotal (excl. VAT), total (incl.
/// VAT), untaxed amount invoiced, unit price, discount %, discount amount, gross
/// weight, volume. Rows written before v4 have the first 8 (no `s`, no units).
const reportStride = 14;
const _oldStride = 8;

/// One order's report rows as saved.
class SalesReportRows {
  const SalesReportRows(this.r, {this.stride = _oldStride, this.uoms = const []});
  final List<num> r;
  final int stride;

  /// Unit of measure of each line.
  final List<String> uoms;

  factory SalesReportRows.fromMap(Map<String, dynamic> m) => SalesReportRows(
        [for (final v in (m['r'] as List? ?? const [])) if (v is num) v],
        stride: (m['s'] as num?)?.toInt() ?? _oldStride,
        uoms: [for (final v in (m['u'] as List? ?? const [])) '$v'],
      );
}

enum SalesMeasure {
  lines,
  discountPct,
  discountAmount,
  weight,
  qtyDelivered,
  qtyInvoiced,
  qtyOrdered,
  qtyToDeliver,
  qtyToInvoice,
  total,
  unitPrice,
  amountInvoiced,
  amountToInvoice,
  untaxed,
  volume,
  orders,
  count;

  bool get isMoney => this == untaxed || this == total || this == amountToInvoice || this == amountInvoiced || this == discountAmount || this == unitPrice;
  bool get isCount => this == lines || this == orders || this == count;
  bool get isPercent => this == discountPct;
}

enum SalesDim { orderDate, salesperson, team, customer, country, state, order, product, category, brand, decor, color, uom, company, status }

enum DateStep { year, quarter, month, week, day }

/// One group-by: a field, and for the order date its step (Odoo: "Order Date: Month").
class SalesGroupBy {
  const SalesGroupBy(this.dim, [this.step = DateStep.month]);
  final SalesDim dim;
  final DateStep step;

  bool get isDate => dim == SalesDim.orderDate;

  /// "orderDate:month", "salesperson" (saved in favorites).
  String get id => isDate ? '${dim.name}:${step.name}' : dim.name;

  static SalesGroupBy? parse(String s) {
    final p = s.split(':');
    final dim = SalesDim.values.where((d) => d.name == p.first).firstOrNull;
    if (dim == null) return null;
    final step = p.length > 1 ? DateStep.values.where((d) => d.name == p[1]).firstOrNull : null;
    return SalesGroupBy(dim, step ?? DateStep.month);
  }

  @override
  bool operator ==(Object other) => other is SalesGroupBy && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

/// Indexes into [SalesFact.v].
const _qty = 0, _delivered = 1, _invoiced = 2, _qtyToInv = 3, _amtToInv = 4, _subtotal = 5, _total = 6;
const _amtInvoiced = 7, _price = 8, _disc = 9, _discAmt = 10, _weight = 11, _volume = 12;
const _values = reportStride - 1;

/// One order line with its order and product.
class SalesFact {
  SalesFact(this.order, this.productId, this.product, this.v, [this.uom = '']);
  final OdooOrder order;
  final int productId;
  final ErpProduct? product;

  /// See [reportStride] (without the product id); missing values are 0.
  final List<double> v;
  final String uom;

  /// Odoo's qty to deliver: confirmed orders, ordered − delivered.
  double get qtyToDeliver => order.isConfirmed && v[_qty] > v[_delivered] ? v[_qty] - v[_delivered] : 0;
}

/// Facts of the given orders (orders whose rows haven't synced yet give none).
List<SalesFact> salesFacts(List<OdooOrder> orders, Map<int, SalesReportRows> rows, Map<int, ErpProduct> products) {
  final out = <SalesFact>[];
  for (final o in orders) {
    final rr = rows[o.id];
    if (rr == null || rr.stride < 2) continue;
    final r = rr.r;
    for (var i = 0, n = 0; i + rr.stride <= r.length; i += rr.stride, n++) {
      final pid = r[i].toInt();
      out.add(SalesFact(
        o,
        pid,
        products[pid],
        [for (var k = 1; k <= _values; k++) k < rr.stride ? r[i + k].toDouble() : 0],
        n < rr.uoms.length ? rr.uoms[n] : (products[pid]?.uom ?? ''),
      ));
    }
  }
  return out;
}

/// Which orders: Odoo's "Quotations" (draft / sent), "Sales Orders" (confirmed),
/// cancelled (left out unless ticked).
enum SalesStateFilter { quotations, orders, cancelled }

/// A rule like Odoo's custom filter (2026-12-22, user: leave out the sales of
/// some customers, countries or people): the lines whose [group] value is one
/// of [values] are kept only ([exclude] false) or left out ([exclude] true).
/// Also what a row group's value picker sets ("Salesperson: 2 of 9").
class SalesRule {
  const SalesRule(this.group, this.values, {this.exclude = false, this.enabled = true});
  final SalesGroupBy group;
  final Set<String> values;
  final bool exclude;

  /// Switched off rules stay in the list but filter nothing.
  final bool enabled;

  bool keeps(SalesFact f) {
    if (!enabled) return true;
    final hit = values.contains(salesGroupKey(f, group));
    return exclude ? !hit : hit;
  }

  SalesRule copyWith({SalesGroupBy? group, Set<String>? values, bool? exclude, bool? enabled}) =>
      SalesRule(group ?? this.group, values ?? this.values, exclude: exclude ?? this.exclude, enabled: enabled ?? this.enabled);

  Map<String, Object?> toMap() => {'g': group.id, 'v': values.toList(), 'x': exclude, 'on': enabled};

  static SalesRule? fromMap(Object? m) {
    if (m is! Map) return null;
    final g = SalesGroupBy.parse('${m['g']}');
    if (g == null) return null;
    return SalesRule(g, {for (final v in (m['v'] as List? ?? const [])) '$v'}, exclude: m['x'] == true, enabled: m['on'] != false);
  }
}

/// The values of [group] among [facts] with their line counts, most lines
/// first (dates in time order) — the value picker's list.
List<(String, int)> salesGroupValues(List<SalesFact> facts, SalesGroupBy group) {
  final counts = <String, int>{};
  for (final f in facts) {
    final k = salesGroupKey(f, group);
    counts[k] = (counts[k] ?? 0) + 1;
  }
  final list = counts.entries.map((e) => (e.key, e.value)).toList();
  list.sort((a, b) {
    if (group.isDate) return _byKey(a.$1, b.$1);
    final c = b.$2.compareTo(a.$2);
    return c != 0 ? c : _byKey(a.$1, b.$1);
  });
  return list;
}

class SalesReportFilter {
  const SalesReportFilter({
    this.states = const {SalesStateFilter.orders},
    this.from,
    this.to,
    this.companyId,
    this.query = '',
    this.rules = const [],
  });

  /// Every enabled rule must keep a line.
  final List<SalesRule> rules;

  /// Empty = every state but cancelled.
  final Set<SalesStateFilter> states;
  final DateTime? from, to;
  final int? companyId;
  final String query;

  SalesReportFilter copyWith({
    Set<SalesStateFilter>? states,
    DateTime? from,
    DateTime? to,
    bool clearDates = false,
    int? companyId,
    bool clearCompany = false,
    String? query,
    List<SalesRule>? rules,
  }) =>
      SalesReportFilter(
        states: states ?? this.states,
        from: clearDates ? null : from ?? this.from,
        to: clearDates ? null : to ?? this.to,
        companyId: clearCompany ? null : companyId ?? this.companyId,
        query: query ?? this.query,
        rules: rules ?? this.rules,
      );

  /// The same filter without [rules] (what the value pickers list from).
  SalesReportFilter get withoutRules => copyWith(rules: const []);

  bool _state(OdooOrder o) {
    final s = o.isCancelled
        ? SalesStateFilter.cancelled
        : o.isQuotation
            ? SalesStateFilter.quotations
            : SalesStateFilter.orders;
    return states.isEmpty ? s != SalesStateFilter.cancelled : states.contains(s);
  }

  bool keepsOrder(OdooOrder o) {
    if (o.gone || !_state(o)) return false;
    if (companyId != null && o.companyId != companyId) return false;
    final d = o.date;
    if (from != null && (d == null || d.isBefore(from!))) return false;
    if (to != null && (d == null || !d.isBefore(DateTime(to!.year, to!.month, to!.day + 1)))) return false;
    return true;
  }

  /// Word by word over the order (number, customer, salesperson) and the line's product.
  bool keepsFact(SalesFact f, List<String> words) {
    if (words.isEmpty) return true;
    final o = f.order;
    final p = f.product;
    final text = [o.name, o.customer, o.contact, o.salesperson, o.team, o.country, o.region, f.uom, if (p != null) ...[p.name, p.ref, p.decorCode, p.color, p.brandName, p.category]]
        .join(' ')
        .toLowerCase();
    return words.every(text.contains);
  }

  List<SalesFact> apply(List<SalesFact> facts) {
    final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final on = [for (final r in rules) if (r.enabled) r];
    return [
      for (final f in facts)
        if (keepsOrder(f.order) && keepsFact(f, words) && on.every((r) => r.keeps(f))) f,
    ];
  }
}

/// ISO week "2026-W50" of a day.
String isoWeekKey(DateTime d) {
  final day = DateTime.utc(d.year, d.month, d.day);
  final thursday = day.add(Duration(days: 4 - day.weekday));
  final first = DateTime.utc(thursday.year);
  final week = thursday.difference(first).inDays ~/ 7 + 1;
  return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// The group key of a fact ('' = none). Date keys sort in time order as text.
String salesGroupKey(SalesFact f, SalesGroupBy g) {
  final o = f.order;
  final p = f.product;
  return switch (g.dim) {
    SalesDim.orderDate => switch (o.date) {
        null => '',
        final d => switch (g.step) {
            DateStep.year => '${d.year}',
            DateStep.quarter => '${d.year}-Q${(d.month - 1) ~/ 3 + 1}',
            DateStep.month => '${d.year}-${_two(d.month)}',
            DateStep.week => isoWeekKey(d),
            DateStep.day => '${d.year}-${_two(d.month)}-${_two(d.day)}',
          },
      },
    SalesDim.salesperson => o.salesperson,
    SalesDim.team => o.team,
    SalesDim.customer => o.customer.isNotEmpty ? o.customer : o.contact,
    SalesDim.country => o.country,
    SalesDim.state => o.region,
    SalesDim.order => o.name,
    SalesDim.uom => f.uom,
    SalesDim.product => p?.name ?? (f.productId == 0 ? '' : '#${f.productId}'),
    SalesDim.category => p?.categoryShort ?? '',
    SalesDim.brand => p?.brandName ?? '',
    SalesDim.decor => p?.decorCode ?? '',
    SalesDim.color => p?.color ?? '',
    SalesDim.company => o.company,
    SalesDim.status => o.state,
  };
}

/// Sums of one pivot cell (unit price and discount % are averages, like Odoo).
class SalesCell {
  final List<double> sums = List.filled(_values, 0);
  double toDeliver = 0;
  int lines = 0;
  final Set<int> _orders = {};

  void add(SalesFact f) {
    for (var i = 0; i < sums.length; i++) {
      sums[i] += f.v[i];
    }
    toDeliver += f.qtyToDeliver;
    lines++;
    _orders.add(f.order.id);
  }

  int get orders => _orders.length;

  double value(SalesMeasure m) => switch (m) {
        SalesMeasure.qtyOrdered => sums[_qty],
        SalesMeasure.qtyDelivered => sums[_delivered],
        SalesMeasure.qtyInvoiced => sums[_invoiced],
        SalesMeasure.qtyToInvoice => sums[_qtyToInv],
        SalesMeasure.qtyToDeliver => toDeliver,
        SalesMeasure.amountToInvoice => sums[_amtToInv],
        SalesMeasure.untaxed => sums[_subtotal],
        SalesMeasure.total => sums[_total],
        SalesMeasure.amountInvoiced => sums[_amtInvoiced],
        SalesMeasure.unitPrice => lines == 0 ? 0 : sums[_price] / lines,
        SalesMeasure.discountPct => lines == 0 ? 0 : sums[_disc] / lines,
        SalesMeasure.discountAmount => sums[_discAmt],
        SalesMeasure.weight => sums[_weight],
        SalesMeasure.volume => sums[_volume],
        SalesMeasure.lines || SalesMeasure.count => lines.toDouble(),
        SalesMeasure.orders => orders.toDouble(),
      };
}

/// A row of the pivot: its group key, sums per column key and in total, sub-groups.
class PivotNode {
  PivotNode(this.key, this.depth);
  final String key;

  /// 0 = the Total row.
  final int depth;
  final SalesCell total = SalesCell();
  final Map<String, SalesCell> cols = {};
  final Map<String, PivotNode> _children = {};
  List<PivotNode> children = const [];

  SalesCell cell(String? col) => col == null ? total : cols[col] ?? _empty;
  static final _empty = SalesCell();

  /// Every node under this one (depth first, this one included).
  Iterable<PivotNode> walk() sync* {
    yield this;
    for (final c in children) {
      yield* c.walk();
    }
  }
}

/// Joins the keys of several column groups into one column key.
const colSep = '\u001f';

/// The column groups' keys of a column key.
List<String> colParts(String key) => key.split(colSep);

class SalesPivot {
  SalesPivot(this.root, this.colKeys);
  final PivotNode root;

  /// Column keys in order (empty without a column group); with several column
  /// groups each key is their keys joined by [colSep] (see [colParts]).
  final List<String> colKeys;
}

/// How rows are ordered: by a measure (of the total column), else by the
/// group itself (time order for dates, A–Z otherwise; empty last).
class SalesSort {
  const SalesSort(this.measure, {this.descending = true});
  final SalesMeasure? measure;
  final bool descending;
}

int _byKey(String a, String b) {
  if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
  return a.toLowerCase().compareTo(b.toLowerCase());
}

SalesPivot buildSalesPivot(
  List<SalesFact> facts, {
  required List<SalesGroupBy> rows,
  List<SalesGroupBy> cols = const [],
  SalesSort sort = const SalesSort(SalesMeasure.untaxed),
}) {
  final root = PivotNode('', 0);
  // Totals of every column prefix (level by level), to order the columns.
  final prefixTotals = <String, SalesCell>{};
  for (final f in facts) {
    String? ck;
    if (cols.isNotEmpty) {
      final parts = <String>[];
      for (final g in cols) {
        parts.add(salesGroupKey(f, g));
        prefixTotals.putIfAbsent(parts.join(colSep), SalesCell.new).add(f);
      }
      ck = parts.join(colSep);
    }
    var node = root;
    node.total.add(f);
    if (ck != null) node.cols.putIfAbsent(ck, SalesCell.new).add(f);
    for (final (i, g) in rows.indexed) {
      final k = salesGroupKey(f, g);
      node = node._children.putIfAbsent(k, () => PivotNode(k, i + 1));
      node.total.add(f);
      if (ck != null) node.cols.putIfAbsent(ck, SalesCell.new).add(f);
    }
  }
  void order(PivotNode n) {
    if (n._children.isEmpty) return;
    final g = rows[n.depth];
    final list = n._children.values.toList();
    final m = sort.measure;
    if (m == null) {
      list.sort((a, b) => sort.descending ? _byKey(b.key, a.key) : _byKey(a.key, b.key));
    } else if (g.isDate) {
      list.sort((a, b) => _byKey(a.key, b.key)); // dates stay in time order
    } else {
      list.sort((a, b) {
        final c = a.total.value(m).compareTo(b.total.value(m));
        return (sort.descending ? -c : c) != 0 ? (sort.descending ? -c : c) : _byKey(a.key, b.key);
      });
    }
    n.children = list;
    for (final c in list) {
      order(c);
    }
  }

  order(root);
  final keys = root.cols.keys.toList();
  final m = sort.measure ?? SalesMeasure.untaxed;
  // Level by level: dates in time order, other groups biggest first.
  keys.sort((a, b) {
    final pa = colParts(a), pb = colParts(b);
    for (var i = 0; i < cols.length; i++) {
      if (pa[i] == pb[i]) continue;
      if (cols[i].isDate) return _byKey(pa[i], pb[i]);
      final ta = prefixTotals[pa.take(i + 1).join(colSep)]?.value(m) ?? 0;
      final tb = prefixTotals[pb.take(i + 1).join(colSep)]?.value(m) ?? 0;
      final c = tb.compareTo(ta);
      return c != 0 ? c : _byKey(pa[i], pb[i]);
    }
    return 0;
  });
  return SalesPivot(root, keys);
}

/// Graph series: the first row level (x) × the column groups (series, at most
/// [maxSeries]; the rest summed as "others" = key null). Values of [measure].
class SalesChart {
  SalesChart(this.x, this.series, this.values);
  final List<String> x;
  final List<String?> series;

  /// values[series][x]
  final List<List<double>> values;
}

SalesChart salesChart(SalesPivot p, SalesMeasure measure, {int maxX = 40, int maxSeries = 8}) {
  final xs = p.root.children.take(maxX).toList();
  final keep = p.colKeys.take(maxSeries).toList();
  final rest = p.colKeys.skip(maxSeries).toList();
  final series = <String?>[if (p.colKeys.isEmpty) '' else ...keep, if (rest.isNotEmpty) null];
  final values = [
    for (final s in series)
      [
        for (final x in xs)
          p.colKeys.isEmpty
              ? x.total.value(measure)
              : s == null
                  ? rest.fold<double>(0, (t, k) => t + x.cell(k).value(measure))
                  : x.cell(s).value(measure),
      ],
  ];
  return SalesChart([for (final x in xs) x.key], series, values);
}
