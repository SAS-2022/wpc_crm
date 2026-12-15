import '../../../core/search_text.dart';

/// ERP UI kit (ERP plan step 3, 2026-12-13): every Odoo document list is
/// described by an [ErpListSpec] and shown by `ErpListView`; one record by
/// `ErpRecordPage`. This file is pure Dart (no widgets) so the list logic —
/// search, filters, period, sort, totals, paging — is unit tested
/// (`test/erp_kit_test.dart`).

/// Status colour family, the same on every ERP page: draft grey, waiting
/// amber, done green, cancelled / overdue red, info blue.
enum ErpTone { neutral, info, waiting, done, danger }

class ErpStatus {
  const ErpStatus(this.label, this.tone);
  final String label;
  final ErpTone tone;
}

/// How a column's value is shown (and exported).
enum ErpKind { text, money, qty, date, percent, status }

class ErpColumn<T> {
  const ErpColumn({
    required this.id,
    required this.label,
    required this.value,
    this.kind = ErpKind.text,
    this.width,
    this.total = false,
    this.sortable = true,
    this.hidden = false,
    this.bold = false,
    this.secondary,
    this.tone,
    this.visibleWhen,
  });

  final String id;
  final String label;

  /// String, num or DateTime (null = empty cell). Ignored for [ErpKind.status]
  /// (the spec's `statuses` are shown).
  final Object? Function(T row) value;
  final ErpKind kind;

  /// Fixed width on the web table; null = takes the rest of the row.
  final double? width;

  /// Summed in the totals row (money / qty columns).
  final bool total;
  final bool sortable;

  /// Off until the person turns it on in the column picker.
  final bool hidden;
  final bool bold;

  /// Small grey second line under a text cell.
  final String Function(T row)? secondary;

  /// Colours the cell (e.g. an overdue due date red).
  final ErpTone? Function(T row)? tone;

  /// Shown only in some views (e.g. "Open" only with the open-items filter).
  final bool Function(ErpView view)? visibleWhen;

  bool get numeric => kind == ErpKind.money || kind == ErpKind.qty || kind == ErpKind.percent;
}

/// A filter chip. [only] chips keep the matching rows when ticked;
/// [include] chips hide the matching rows until ticked, and when ticked show
/// only those rows (e.g. "Cancelled", 2026-12-14 user: ticking "Empty
/// quotations" must show the empty ones, like every other chip).
/// "Empty quotations"). Chips with no matching rows are not shown.
enum ErpFilterKind { only, include }

class ErpFilter<T> {
  const ErpFilter({required this.id, required this.label, required this.test, this.kind = ErpFilterKind.only});
  final String id;
  final String Function(int count) label;
  final bool Function(T row) test;
  final ErpFilterKind kind;
}

/// A category row ("Brand: Starwood · Gizir …"): each row value is a chip
/// with a count; ticking values keeps rows having any of them, rows combine
/// with AND. A row may have several values (or none).
class ErpFacet<T> {
  const ErpFacet({required this.id, required this.label, required this.values, this.valueLabel, this.order});
  final String id;
  final String label;
  final List<String> Function(T row) values;
  final String Function(String value)? valueLabel;

  /// Chip order; default = most rows first.
  final int Function(String a, String b)? order;
}

/// The search words: folded (Arabic letter forms, case, digits), split on
/// spaces; a number followed by "mm" / "ملم" / "مم" becomes one word "18mm".
List<String> erpQueryTokens(String query) {
  final words = foldSearch(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  final out = <String>[];
  for (final w in words) {
    final unit = w == 'mm' || w == 'ملم' || w == 'مم';
    if (unit && out.isNotEmpty && RegExp(r'^\d+(\.\d+)?$').hasMatch(out.last)) {
      out.last = '${out.last}mm';
    } else {
      out.add(w.replaceFirst(RegExp(r'(ملم|مم)$'), 'mm'));
    }
  }
  return out;
}

/// A size word ("18mm", "0.6mm") → its number, else null.
double? erpMmToken(String token) {
  final m = RegExp(r'^(\d+(?:\.\d+)?)mm$').firstMatch(token);
  return m == null ? null : double.parse(m.group(1)!);
}

enum ErpPeriodKind { all, thisMonth, thisYear, months12, custom }

class ErpSort {
  const ErpSort(this.columnId, {this.descending = true});
  final String columnId;
  final bool descending;
}

class ErpListSpec<T> {
  const ErpListSpec({
    required this.id,
    required this.columns,
    required this.search,
    required this.title,
    this.model,
    this.collection,
    this.searchHint,
    this.filters = const [],
    this.dateOf,
    this.statuses,
    this.amount,
    this.cardLines,
    this.defaultSort,
    this.emptyText = '',
    this.pageSize = 50,
    this.facets = const [],
    this.tokenMatch,
    this.explain,
  });

  /// Category rows (chips with counts).
  final List<ErpFacet<T>> facets;

  /// Search word → true / false; null = the word must appear in [search].
  final bool? Function(T row, String token)? tokenMatch;

  /// How the search words were understood ("Thickness 18 mm"), shown under
  /// the box; null for words read as plain text.
  final String? Function(String token)? explain;

  /// Saved column choice and export file name.
  final String id;

  /// Odoo model / Firestore mirror collection (used by the sync engine, step 4).
  final String? model, collection;

  final List<ErpColumn<T>> columns;

  /// Text searched (folded: Arabic letter forms, case, digits).
  final String Function(T row) search;
  final String? searchHint;
  final List<ErpFilter<T>> filters;

  /// When set, the list offers period chips on this date.
  final DateTime? Function(T row)? dateOf;

  /// Status pills (card + status column).
  final List<ErpStatus> Function(T row)? statuses;

  /// Phone card: title, amount on the right, grey lines under it.
  final String Function(T row) title;
  final String Function(T row)? amount;
  final List<String> Function(T row)? cardLines;

  /// Null = the given order is kept.
  final ErpSort? defaultSort;
  final String emptyText;
  final int pageSize;

  ErpColumn<T>? column(String id) {
    for (final c in columns) {
      if (c.id == id) return c;
    }
    return null;
  }
}

/// What the person chose on a list.
class ErpView {
  const ErpView({
    this.query = '',
    this.filters = const {},
    this.period = ErpPeriodKind.all,
    this.from,
    this.to,
    this.sort,
    this.hiddenColumns,
    this.facets = const {},
  });

  final String query;

  /// Facet id → ticked values.
  final Map<String, Set<String>> facets;
  final Set<String> filters;
  final ErpPeriodKind period;

  /// Custom period days (both included).
  final DateTime? from, to;
  final ErpSort? sort;

  /// Null = the spec's defaults.
  final Set<String>? hiddenColumns;

  bool has(String filterId) => filters.contains(filterId);

  ErpView copyWith({
    String? query,
    Set<String>? filters,
    ErpPeriodKind? period,
    DateTime? from,
    DateTime? to,
    ErpSort? sort,
    Set<String>? hiddenColumns,
    Map<String, Set<String>>? facets,
  }) =>
      ErpView(
        query: query ?? this.query,
        filters: filters ?? this.filters,
        period: period ?? this.period,
        from: from ?? this.from,
        to: to ?? this.to,
        sort: sort ?? this.sort,
        hiddenColumns: hiddenColumns ?? this.hiddenColumns,
        facets: facets ?? this.facets,
      );
}

/// First and last day (both included, null = open) of a period.
(DateTime?, DateTime?) erpPeriodRange(ErpView v, DateTime today) {
  final d = DateTime(today.year, today.month, today.day);
  return switch (v.period) {
    ErpPeriodKind.all => (null, null),
    ErpPeriodKind.thisMonth => (DateTime(d.year, d.month), null),
    ErpPeriodKind.thisYear => (DateTime(d.year), null),
    ErpPeriodKind.months12 => (DateTime(d.year - 1, d.month, d.day + 1), null),
    ErpPeriodKind.custom => (v.from, v.to),
  };
}

bool _inRange(DateTime? date, DateTime? from, DateTime? to) {
  if (from == null && to == null) return true;
  if (date == null) return false;
  if (from != null && date.isBefore(from)) return false;
  if (to != null && !date.isBefore(DateTime(to.year, to.month, to.day + 1))) return false;
  return true;
}

/// The result of a view over a list.
class ErpResult<T> {
  ErpResult({
    required this.rows,
    required this.inOrder,
    required this.before,
    required this.from,
    required this.to,
    required this.counts,
    this.facetCounts = const {},
  });

  /// Shown rows, sorted.
  final List<T> rows;

  /// Shown rows in the original order (e.g. chronological for a statement).
  final List<T> inOrder;

  /// Rows that passed everything but are dated before the period (opening
  /// balance of a statement), original order.
  final List<T> before;
  final DateTime? from, to;

  /// Filter id → rows it would match, counted after search + period.
  final Map<String, int> counts;

  /// Facet id → value → rows, counted with every other choice applied
  /// (so a chip's number is what ticking it would show).
  final Map<String, Map<String, int>> facetCounts;
}

int _compare(Object? a, Object? b) {
  if (a == null && b == null) return 0;
  if (a == null) return -1;
  if (b == null) return 1;
  if (a is num && b is num) return a.compareTo(b);
  if (a is DateTime && b is DateTime) return a.compareTo(b);
  return foldSearch('$a').compareTo(foldSearch('$b'));
}

ErpResult<T> applyErpView<T>(ErpListSpec<T> spec, List<T> items, ErpView view, DateTime today) {
  final (from, to) = spec.dateOf == null ? (null, null) : erpPeriodRange(view, today);
  final tokens = erpQueryTokens(view.query);
  bool searched(T r) {
    if (tokens.isEmpty) return true;
    String? text;
    for (final t in tokens) {
      final hit = spec.tokenMatch?.call(r, t) ?? (text ??= foldSearch(spec.search(r))).contains(t);
      if (!hit) return false;
    }
    return true;
  }

  final base = <int>[]; // indexes passing search + period
  final before = <T>[];
  for (var i = 0; i < items.length; i++) {
    final r = items[i];
    if (!searched(r)) continue;
    final date = spec.dateOf?.call(r);
    if (_inRange(date, from, to)) {
      base.add(i);
    } else if (from != null && date != null && date.isBefore(from)) {
      before.add(r);
    }
  }

  // Include chips: none ticked = rows matching any of them are hidden;
  // some ticked = only rows matching one of the ticked ones.
  final includes = [for (final f in spec.filters) if (f.kind == ErpFilterKind.include) f];
  final ticked = [for (final f in includes) if (view.has(f.id)) f];
  bool included(T r) => ticked.isEmpty ? !includes.any((f) => f.test(r)) : ticked.any((f) => f.test(r));

  // An "only" chip counts the rows it would show (hidden drafts / cancelled
  // not counted); an include chip counts every row it would bring in.
  final counts = <String, int>{};
  for (final f in spec.filters) {
    counts[f.id] = base.where((i) => f.test(items[i]) && (f.kind == ErpFilterKind.include || included(items[i]))).length;
  }
  bool passes(T r) {
    for (final f in spec.filters) {
      if (f.kind == ErpFilterKind.only && view.has(f.id) && !f.test(r)) return false;
    }
    if (ticked.isEmpty) return !includes.any((f) => f.test(r));
    return ticked.any((f) => f.test(r));
  }

  final chosen = {for (final e in view.facets.entries) if (e.value.isNotEmpty) e.key: e.value};
  bool facetOk(T r, {String? except}) {
    for (final f in spec.facets) {
      final sel = chosen[f.id];
      if (sel == null || f.id == except) continue;
      if (!f.values(r).any(sel.contains)) return false;
    }
    return true;
  }

  final filtered = [for (final i in base) if (passes(items[i])) i];
  final facetCounts = <String, Map<String, int>>{};
  for (final f in spec.facets) {
    final m = <String, int>{};
    for (final i in filtered) {
      final r = items[i];
      if (!facetOk(r, except: f.id)) continue;
      for (final v in f.values(r).toSet()) {
        m[v] = (m[v] ?? 0) + 1;
      }
    }
    facetCounts[f.id] = m;
  }
  final shown = [for (final i in filtered) if (facetOk(items[i])) i];
  final beforeShown = [for (final r in before) if (passes(r) && facetOk(r)) r];
  final inOrder = [for (final i in shown) items[i]];

  final sort = view.sort ?? spec.defaultSort;
  final col = sort == null ? null : spec.column(sort.columnId);
  final sorted = [...shown];
  if (sort != null && col != null) {
    sorted.sort((a, b) {
      var c = _compare(col.value(items[a]), col.value(items[b]));
      if (c == 0) c = a.compareTo(b); // stable: original order breaks ties
      return sort.descending ? -c : c;
    });
  }

  return ErpResult(
    rows: [for (final i in sorted) items[i]],
    inOrder: inOrder,
    before: beforeShown,
    from: from,
    to: to,
    counts: counts,
    facetCounts: facetCounts,
  );
}

/// A facet's values in chip order: the spec's order, else most rows first.
List<String> erpFacetValues<T>(ErpFacet<T> f, Map<String, int> counts, Set<String> chosen) {
  final values = {...counts.keys, ...chosen}.toList();
  values.sort(f.order ?? (a, b) {
    final c = (counts[b] ?? 0).compareTo(counts[a] ?? 0);
    return c != 0 ? c : a.compareTo(b);
  });
  return values;
}

/// Columns shown in a view: not hidden by the person (or by default) and
/// allowed by the view.
List<ErpColumn<T>> visibleErpColumns<T>(ErpListSpec<T> spec, ErpView view) => [
      for (final c in spec.columns)
        if (!(view.hiddenColumns?.contains(c.id) ?? c.hidden) && (c.visibleWhen?.call(view) ?? true)) c,
    ];

/// Sum of a numeric column over rows.
double erpTotal<T>(ErpColumn<T> c, Iterable<T> rows) {
  var s = 0.0;
  for (final r in rows) {
    final v = c.value(r);
    if (v is num) s += v;
  }
  return s;
}
