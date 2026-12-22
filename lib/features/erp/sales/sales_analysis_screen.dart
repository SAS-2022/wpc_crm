import 'dart:math' as math;

import 'package:excel/excel.dart' hide Border, BorderStyle;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/save_file.dart';
import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../../odoo/odoo_specs.dart';
import '../kit/erp_export.dart' show erpExportName;
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../kit/erp_spec.dart';
import '../products/erp_products_repository.dart';
import '../products/erp_products_screen.dart' show ErpSyncButton;
import 'erp_sales_repository.dart';
import 'sales_report.dart';

// /erp/sales/analysis — Odoo's Sales → Reporting → Sales Analysis (2026-12-15,
// user): pivot (row groups chained one after the other — click a header to
// pick the next group, like Odoo —, one column group, Odoo's measures, expand /
// collapse, sort by a measure, swap axes, Excel), list of the lines, graph
// (bar / line / pie of one measure), favorites (saved views, per browser).
// Logic in sales_report.dart.

enum _View { pivot, list, graph }

enum _Chart { bar, line, pie }

enum _Period { all, thisMonth, thisQuarter, thisYear, lastYear, months12, custom }

// Categorical slots in fixed order (dataviz reference palette, validated), grey = others.
const _series = [
  Color(0xFF257DE0),
  Color(0xFFF47230),
  Color(0xFF00B894),
  Color(0xFFF2A600),
  Color(0xFFEE7FAC),
  Color(0xFF008A17),
  Color(0xFF6A4CE2),
  Color(0xFFEC4647),
];
const _othersColor = Color(0xFF9E9E9E);

class SalesAnalysisScreen extends ConsumerStatefulWidget {
  const SalesAnalysisScreen({super.key});

  @override
  ConsumerState<SalesAnalysisScreen> createState() => _SalesAnalysisScreenState();
}

class _SalesAnalysisScreenState extends ConsumerState<SalesAnalysisScreen> {
  _View _view = _View.pivot;
  _Chart _chart = _Chart.bar;
  bool _stacked = true;
  List<SalesMeasure> _measures = [SalesMeasure.qtyOrdered, SalesMeasure.untaxed];
  SalesMeasure _graphMeasure = SalesMeasure.untaxed;
  List<SalesGroupBy> _rows = const [SalesGroupBy(SalesDim.orderDate, DateStep.month), SalesGroupBy(SalesDim.uom)];
  /// Column groups, nested in order (2026-12-22, user: swapping twice must
  /// give back what was there, so rows and columns are both lists).
  List<SalesGroupBy> _cols = const [];
  SalesSort _sort = const SalesSort(SalesMeasure.untaxed);
  _Period _period = _Period.thisYear;
  DateTimeRange? _custom;
  SalesReportFilter _filter = const SalesReportFilter();

  /// Rows opened / closed by hand (path → open); the rest follow [_openByDefault].
  final _open = <String, bool>{};
  bool _openByDefault = true;
  final _search = TextEditingController();
  List<_Favorite> _favorites = const [];

  /// Phones keep the toolbar in a bottom sheet (2026-12-21, user: the report
  /// showed only a small part of the list); the sheet rebuilds on this.
  final _changed = ValueNotifier<int>(0);
  Map<int, String> _companies = const {};

  /// Every line (before any filter) and the filter of the last build: what
  /// the value pickers and the rules dialog list values from.
  List<SalesFact> _allFacts = const [];
  SalesReportFilter _lastFilter = const SalesReportFilter();

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _changed.value++;
  }

  static const _favKey = 'salesAnalysisFavorites';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = <_Favorite>[];
    try {
      for (final m in jsonDecode(prefs.getString(_favKey) ?? '[]') as List) {
        if (m is Map) list.add(_Favorite(m.map((k, v) => MapEntry('$k', v))));
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() => _favorites = list);
    final def = list.where((f) => f.byDefault).firstOrNull;
    if (def != null) _apply(def);
  }

  Future<void> _saveFavorites(List<_Favorite> list) async {
    setState(() => _favorites = list);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_favKey, jsonEncode([for (final f in list) f.data]));
  }

  Map<String, Object?> _current(String name, bool byDefault) => {
    'name': name,
    'default': byDefault,
    'view': _view.name,
    'measures': [for (final m in _measures) m.name],
    'graphMeasure': _graphMeasure.name,
    'chart': _chart.name,
    'rows': [for (final g in _rows) g.id],
    'cols': [for (final g in _cols) g.id],
    'rules': [for (final r in _filter.rules) r.toMap()],
    'period': _period.name,
    'from': _custom?.start.toIso8601String(),
    'to': _custom?.end.toIso8601String(),
    'states': [for (final x in _filter.states) x.name],
    'company': _filter.companyId,
    'query': _filter.query,
  };

  void _apply(_Favorite f) {
    final d = f.data;
    T? byName<T extends Enum>(List<T> values, Object? n) => values.where((v) => v.name == n).firstOrNull;
    final from = DateTime.tryParse('${d['from']}'), to = DateTime.tryParse('${d['to']}');
    setState(() {
      _view = byName(_View.values, d['view']) ?? _view;
      final ms = [for (final n in (d['measures'] as List? ?? const [])) ?byName(SalesMeasure.values, n)];
      if (ms.isNotEmpty) _measures = ms;
      _graphMeasure = byName(SalesMeasure.values, d['graphMeasure']) ?? _graphMeasure;
      _chart = byName(_Chart.values, d['chart']) ?? _chart;
      _rows = [for (final id in (d['rows'] as List? ?? const [])) ?SalesGroupBy.parse('$id')];
      _cols = d['cols'] is List
          ? [for (final id in d['cols'] as List) ?SalesGroupBy.parse('$id')]
          : [if (d['col'] != null) ?SalesGroupBy.parse('${d['col']}')]; // saved before 2026-12-22
      _period = byName(_Period.values, d['period']) ?? _period;
      _custom = from != null && to != null ? DateTimeRange(start: from, end: to) : null;
      _filter = SalesReportFilter(
        states: {for (final n in (d['states'] as List? ?? const [])) ?byName(SalesStateFilter.values, n)},
        companyId: (d['company'] as num?)?.toInt(),
        query: '${d['query'] ?? ''}',
        rules: [for (final r in (d['rules'] as List? ?? const [])) ?SalesRule.fromMap(r)],
      );
      _search.text = _filter.query;
      _open.clear();
      _openByDefault = true;
    });
  }

  Future<void> _saveCurrent() async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    var byDefault = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(l10n.srSaveFavorite),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.srFavoriteName),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: byDefault,
                title: Text(l10n.srUseByDefault),
                onChanged: (v) => setLocal(() => byDefault = v ?? false),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.srCancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.srSave)),
          ],
        ),
      ),
    );
    final n = name.text.trim();
    // The dialog's field still listens while it animates out.
    Future.delayed(const Duration(seconds: 1), name.dispose);
    if (ok != true || n.isEmpty) return;
    await _saveFavorites([
      for (final f in _favorites)
        if (f.name != n) byDefault ? _Favorite({...f.data, 'default': false}) : f,
      _Favorite(_current(n, byDefault)),
    ]);
  }

  @override
  void dispose() {
    _search.dispose();
    _changed.dispose();
    super.dispose();
  }

  (DateTime?, DateTime?) _range() {
    final n = DateTime.now();
    return switch (_period) {
      _Period.all => (null, null),
      _Period.thisMonth => (DateTime(n.year, n.month), null),
      _Period.thisQuarter => (DateTime(n.year, (n.month - 1) ~/ 3 * 3 + 1), null),
      _Period.thisYear => (DateTime(n.year), null),
      _Period.lastYear => (DateTime(n.year - 1), DateTime(n.year - 1, 12, 31)),
      _Period.months12 => (DateTime(n.year - 1, n.month, n.day + 1), null),
      _Period.custom => (_custom?.start, _custom?.end),
    };
  }

  // --- labels ---------------------------------------------------------------

  String _measureLabel(AppLocalizations l10n, SalesMeasure m) => switch (m) {
    SalesMeasure.discountPct => l10n.srDiscountPct,
    SalesMeasure.discountAmount => l10n.srDiscountAmount,
    SalesMeasure.weight => l10n.srWeight,
    SalesMeasure.qtyToDeliver => l10n.srQtyToDeliver,
    SalesMeasure.unitPrice => l10n.srUnitPrice,
    SalesMeasure.amountInvoiced => l10n.srAmountInvoiced,
    SalesMeasure.volume => l10n.srVolume,
    SalesMeasure.count => l10n.srCount,
    SalesMeasure.untaxed => l10n.srUntaxed,
    SalesMeasure.total => l10n.srTotalInclVat,
    SalesMeasure.qtyOrdered => l10n.srQtyOrdered,
    SalesMeasure.qtyDelivered => l10n.srQtyDelivered,
    SalesMeasure.qtyInvoiced => l10n.srQtyInvoiced,
    SalesMeasure.qtyToInvoice => l10n.srQtyToInvoice,
    SalesMeasure.amountToInvoice => l10n.srAmountToInvoice,
    SalesMeasure.lines => l10n.srLineCount,
    SalesMeasure.orders => l10n.srOrderCount,
  };

  String _dimLabel(AppLocalizations l10n, SalesDim d) => switch (d) {
    SalesDim.orderDate => l10n.srOrderDate,
    SalesDim.salesperson => l10n.erpColSalesperson,
    SalesDim.team => l10n.srTeam,
    SalesDim.customer => l10n.erpColCustomer,
    SalesDim.country => l10n.srCountry,
    SalesDim.state => l10n.srState,
    SalesDim.order => l10n.srOrder,
    SalesDim.uom => l10n.srUom,
    SalesDim.product => l10n.erpColProduct,
    SalesDim.category => l10n.srCategory,
    SalesDim.brand => l10n.srBrand,
    SalesDim.decor => l10n.srDecor,
    SalesDim.color => l10n.srColor,
    SalesDim.company => l10n.srCompany,
    SalesDim.status => l10n.srStatus,
  };

  String _stepLabel(AppLocalizations l10n, DateStep s) => switch (s) {
    DateStep.year => l10n.srYear,
    DateStep.quarter => l10n.srQuarter,
    DateStep.month => l10n.srMonth,
    DateStep.week => l10n.srWeek,
    DateStep.day => l10n.srDay,
  };

  String _groupLabel(AppLocalizations l10n, SalesGroupBy g) => g.isDate ? '${_dimLabel(l10n, g.dim)}: ${_stepLabel(l10n, g.step)}' : _dimLabel(l10n, g.dim);

  String _keyLabel(BuildContext context, SalesGroupBy g, String key) {
    final l10n = AppLocalizations.of(context);
    if (key.isEmpty) return l10n.srNone;
    final locale = Localizations.localeOf(context).toString();
    if (g.isDate) {
      final p = key.split('-');
      switch (g.step) {
        case DateStep.year:
          return key;
        case DateStep.quarter:
          return '${p[1]} ${p[0]}';
        case DateStep.month:
          return DateFormat.yMMMM(locale).format(DateTime(int.parse(p[0]), int.parse(p[1])));
        case DateStep.week:
          return '${p[1]} ${p[0]}';
        case DateStep.day:
          final d = DateTime.tryParse(key);
          return d == null ? key : DateFormat('dd MMM yyyy', locale).format(d);
      }
    }
    if (g.dim == SalesDim.status) return odooStateLabel(l10n, key);
    return key;
  }

  /// A column key's label: the column groups' labels joined.
  String _colLabel(BuildContext context, String key) {
    final parts = colParts(key);
    return [for (final (i, g) in _cols.indexed) if (i < parts.length) _keyLabel(context, g, parts[i])].join(' · ');
  }

  String _value(BuildContext context, SalesMeasure m, double v) => m.isCount
      ? NumberFormat.decimalPattern(Localizations.localeOf(context).toString()).format(v.round())
      : m.isMoney
      ? erpMoney(context, v, '')
      : m.isPercent
      ? '${erpQty(context, v)}%'
      : erpQty(context, v);

  // --- group pickers ------------------------------------------------------------

  List<PopupMenuEntry<SalesGroupBy>> _groupItems(AppLocalizations l10n, Set<String> taken) => [
    for (final d in SalesDim.values)
      for (final g in d == SalesDim.orderDate ? [for (final s in DateStep.values) SalesGroupBy(d, s)] : [SalesGroupBy(d)])
        if (!taken.contains(g.id)) PopupMenuItem(value: g, child: Text(_groupLabel(l10n, g))),
  ];

  void _setRows(List<SalesGroupBy> rows) => setState(() {
    _rows = rows;
    _open.clear();
    _openByDefault = true;
  });

  /// Odoo's header menu: the groups not used yet, shown under the tapped cell.
  Future<SalesGroupBy?> _pickGroup(BuildContext cell) {
    final l10n = AppLocalizations.of(context);
    final box = cell.findRenderObject() as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final at = box.localToGlobal(Offset(0, box.size.height), ancestor: overlay);
    return showMenu<SalesGroupBy>(
      context: context,
      position: RelativeRect.fromLTRB(at.dx, at.dy, overlay.size.width - at.dx - box.size.width, 0),
      items: _groupItems(l10n, {for (final g in [..._rows, ..._cols]) g.id}),
    );
  }

  /// Clicked a row header at the last level: add the chosen group as the next
  /// level, opened under this row only (Odoo).
  Future<void> _expandBy(BuildContext cell, SalesPivot p, String path, int depth) async {
    final g = await _pickGroup(cell);
    if (g == null || !mounted) return;
    setState(() {
      for (final (n, np) in _paths(p.root, '')) {
        if (n.depth == depth) _open[np] = np == path;
      }
      _open[path] = true;
      _rows = [..._rows, g];
    });
  }

  Iterable<(PivotNode, String)> _paths(PivotNode n, String path) sync* {
    yield (n, path);
    for (final c in n.children) {
      yield* _paths(c, '$path/${c.key}');
    }
  }

  /// Consecutive column keys sharing their groups up to [level]: (key at that level, how many).
  List<(String, int)> _colSpans(List<String> keys, int level) {
    final out = <(String, int)>[];
    String? prefix;
    for (final k in keys) {
      final parts = colParts(k);
      final pre = parts.take(level + 1).join(colSep);
      if (pre == prefix) {
        out[out.length - 1] = (out.last.$1, out.last.$2 + 1);
      } else {
        out.add((level < parts.length ? parts[level] : '', 1));
        prefix = pre;
      }
    }
    return out;
  }

  // --- rules and value pickers ------------------------------------------------------

  List<SalesGroupBy> get _allGroups => [
    for (final d in SalesDim.values)
      if (d == SalesDim.orderDate) ...[for (final st in DateStep.values) SalesGroupBy(d, st)] else SalesGroupBy(d),
  ];

  /// The "keep only" rule a row group's value picker made.
  SalesRule? _pickRule(SalesGroupBy g) => _filter.rules.where((r) => r.group == g && !r.exclude).firstOrNull;

  String _pickedLabel(AppLocalizations l10n, SalesGroupBy g) {
    final r = _pickRule(g);
    return r == null ? _groupLabel(l10n, g) : '${_groupLabel(l10n, g)} (${r.values.length})';
  }

  /// Values of [g] among the lines the other rules keep.
  List<(String, int)> _valuesOf(SalesGroupBy g, {SalesRule? without}) {
    final others = [for (final r in _filter.rules) if (!identical(r, without)) r];
    return salesGroupValues(_lastFilter.copyWith(rules: others).apply(_allFacts), g);
  }

  void _setRules(List<SalesRule> rules) => setState(() => _filter = _filter.copyWith(rules: rules));

  /// Row group chip tapped: show all of its values or only some.
  Future<void> _pickValues(BuildContext context, SalesGroupBy g) async {
    final l10n = AppLocalizations.of(context);
    final old = _pickRule(g);
    final values = _valuesOf(g, without: old);
    final picked = await showDialog<Set<String>>(
      context: context,
      builder: (_) => _ValuesDialog(
        title: _groupLabel(l10n, g),
        values: values,
        initial: old == null ? {for (final v in values) v.$1} : old.values.intersection({for (final v in values) v.$1}),
        labelOf: (k) => _keyLabel(context, g, k),
        quickOnly: true,
      ),
    );
    if (picked == null || !mounted) return;
    final all = picked.length >= values.length || picked.isEmpty;
    final rest = [for (final r in _filter.rules) if (!identical(r, old)) r];
    _setRules([...rest, if (!all) SalesRule(g, picked)]);
  }

  String _ruleText(BuildContext context, SalesRule r) {
    final l10n = AppLocalizations.of(context);
    final labels = [for (final v in r.values.take(3)) _keyLabel(context, r.group, v)];
    final values = [labels.join(', '), if (r.values.length > 3) l10n.srMoreValues(r.values.length - 3)].join(' ');
    final field = _groupLabel(l10n, r.group);
    return r.exclude ? l10n.srRuleWithout(field, values) : l10n.srRuleOnly(field, values);
  }

  Future<SalesRule?> _editRule(BuildContext context, SalesRule? rule) => showDialog<SalesRule>(
    context: context,
    builder: (_) => _RuleDialog(
      rule: rule,
      groups: _allGroups,
      groupLabel: (g) => _groupLabel(AppLocalizations.of(context), g),
      valuesOf: (g) => _valuesOf(g, without: rule),
      labelOf: (g, k) => _keyLabel(context, g, k),
    ),
  );

  /// Odoo's custom filters: rules that keep only or leave out values of any field.
  void _openRules(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialog) => ValueListenableBuilder<int>(
        valueListenable: _changed,
        builder: (dialog, _, _) {
          final rules = _filter.rules;
          return AlertDialog(
            title: Text(l10n.srRules),
            content: SizedBox(
              width: 560,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (rules.isEmpty)
                    Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.srNoRules))
                  else
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final (i, r) in rules.indexed)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Switch(
                                value: r.enabled,
                                onChanged: (on) => _setRules([...rules]..[i] = r.copyWith(enabled: on)),
                              ),
                              title: Text(_ruleText(dialog, r), maxLines: 2, overflow: TextOverflow.ellipsis),
                              subtitle: r.enabled ? null : Text(l10n.srRuleOff),
                              onTap: () async {
                                final x = await _editRule(dialog, r);
                                if (x != null && mounted) _setRules([..._filter.rules]..[i] = x);
                              },
                              trailing: IconButton(
                                tooltip: l10n.srDeleteRule,
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _setRules([...rules]..removeAt(i)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(l10n.srRulesNote, style: Theme.of(dialog).textTheme.bodySmall),
                ],
              ),
            ),
            actions: [
              TextButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.srAddRule),
                onPressed: () async {
                  final x = await _editRule(dialog, null);
                  if (x != null && mounted) _setRules([..._filter.rules, x]);
                },
              ),
              FilledButton(onPressed: () => Navigator.pop(dialog), child: Text(MaterialLocalizations.of(dialog).okButtonLabel)),
            ],
          );
        },
      ),
    );
  }

  // --- export ---------------------------------------------------------------------

  void _export(SalesPivot p) {
    final l10n = AppLocalizations.of(context);
    final excel = Excel.createExcel();
    const name = 'Sales Report';
    excel.rename(excel.getDefaultSheet() ?? 'Sheet1', name);
    excel.setDefaultSheet(name);
    final sheet = excel[name];
    sheet.isRTL = Directionality.of(context) == TextDirection.rtl;
    final cols = [...p.colKeys.map<String?>((k) => k), null];
    final head1 = <CellValue?>[TextCellValue(_rows.map((g) => _groupLabel(l10n, g)).join(' › '))];
    final head2 = <CellValue?>[null];
    for (final c in cols) {
      for (final m in _measures) {
        head1.add(TextCellValue(c == null ? l10n.srTotal : _colLabel(context, c)));
        head2.add(TextCellValue(_measureLabel(l10n, m)));
      }
    }
    sheet.appendRow(head1);
    sheet.appendRow(head2);
    for (final n in p.root.walk()) {
      sheet.appendRow([
        TextCellValue('${'    ' * math.max(0, n.depth - 1)}${n.depth == 0 ? l10n.srTotal : _keyLabel(context, _rows[n.depth - 1], n.key)}'),
        for (final c in cols)
          for (final m in _measures) DoubleCellValue(n.cell(c).value(m)),
      ]);
    }
    saveBytes(excel.encode()!, erpExportName('sales_analysis', DateTime.now()), 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
  }

  // --- build ------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ordersV = ref.watch(erpSaleOrdersProvider);
    final rowsV = ref.watch(erpSalesReportRowsProvider);
    final products = ref.watch(erpProductsByIdProvider);
    final meta = ref.watch(erpSalesMetaProvider).value;
    final orders = ordersV.value ?? const <OdooOrder>[];
    final companies = <int, String>{
      for (final o in orders)
        if (o.companyId != null && o.company.isNotEmpty) o.companyId!: o.company,
    };

    final (from, to) = _range();
    final filter = _filter.copyWith(from: from, to: to, clearDates: from == null && to == null);
    Widget body;
    SalesPivot? pivot;
    if ((ordersV.isLoading && !ordersV.hasValue) || (rowsV.isLoading && !rowsV.hasValue)) {
      body = const Center(child: CircularProgressIndicator());
    } else if (rowsV.hasError && !rowsV.hasValue) {
      body = Center(child: Text(l10n.odooFailed('${rowsV.error}')));
    } else if ((rowsV.value ?? const {}).isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.srNoRows, textAlign: TextAlign.center),
        ),
      );
    } else {
      _allFacts = salesFacts(orders, rowsV.value!, products);
      _lastFilter = filter;
      final facts = filter.apply(_allFacts);
      pivot = buildSalesPivot(facts, rows: _rows, cols: _cols, sort: _sort);
      body = facts.isEmpty
          ? Center(child: Text(l10n.srNothing))
          : switch (_view) {
              _View.pivot => _pivotTable(context, pivot),
              _View.list => _lineList(context, facts),
              _View.graph => _graph(context, pivot),
            };
    }

    final root = pivot?.root;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.srTitle),
        actions: [
          if (root != null && MediaQuery.sizeOf(context).width >= 700)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  l10n.srSummary(
                    _value(context, SalesMeasure.lines, root.total.value(SalesMeasure.lines)),
                    _value(context, SalesMeasure.orders, root.total.value(SalesMeasure.orders)),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          IconButton(tooltip: l10n.srReadAgain, icon: const Icon(Icons.refresh), onPressed: () => ref.invalidate(erpSalesReportRowsProvider)),
          ErpSyncButton(syncedAt: meta?.orders, what: 'sale_orders'),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _toolbar(context, _companies = companies, pivot),
          const Divider(height: 1),
          Expanded(child: body),
        ],
      ),
    );
  }

  /// The phone toolbar's sheet: the same buttons as the wide toolbar.
  void _openToolbarSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => ValueListenableBuilder<int>(
        valueListenable: _changed,
        builder: (sheet, _, _) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.8),
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom + 12),
            child: _toolbar(sheet, _companies, null, sheet: true),
          ),
        ),
      ),
    );
  }

  Widget _toolbar(BuildContext context, Map<int, String> companies, SalesPivot? pivot, {bool sheet = false}) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final periods = {
      _Period.all: l10n.erpAllTime,
      _Period.thisMonth: l10n.erpThisMonth,
      _Period.thisQuarter: l10n.srThisQuarter,
      _Period.thisYear: l10n.odooThisYear,
      _Period.lastYear: l10n.srLastYear,
      _Period.months12: l10n.odooLast12Months,
      _Period.custom: _custom == null ? l10n.odooCustomDates : '${erpDay(context, _custom!.start)} – ${erpDay(context, _custom!.end)}',
    };
    Widget state(SalesStateFilter s, String label) => FilterChip(
      visualDensity: VisualDensity.compact,
      label: Text(label),
      selected: _filter.states.contains(s),
      onSelected: (on) => setState(() => _filter = _filter.copyWith(states: on ? {..._filter.states, s} : ({..._filter.states}..remove(s)))),
    );
    final taken = {for (final g in [..._rows, ..._cols]) g.id};
    final isPivot = _view == _View.pivot;
    final phone = MediaQuery.sizeOf(context).width < 700;
    final views = SegmentedButton<_View>(
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: [
        ButtonSegment(value: _View.pivot, icon: const Icon(Icons.table_chart_outlined, size: 18), label: Text(l10n.srPivot)),
        ButtonSegment(value: _View.list, icon: const Icon(Icons.list, size: 18), label: Text(l10n.srList)),
        ButtonSegment(value: _View.graph, icon: const Icon(Icons.bar_chart, size: 18), label: Text(l10n.srGraph)),
      ],
      selected: {_view},
      onSelectionChanged: (s) => setState(() => _view = s.first),
    );
    if (phone && !sheet) {
      // One row + a line saying what is set; everything else in a sheet.
      final summary = [
        '${l10n.erpPeriod}: ${periods[_period]}',
        if (_filter.query.isNotEmpty) '"${_filter.query}"',
        if (_filter.rules.isNotEmpty) l10n.srRulesCount(_filter.rules.length),
        if (_view != _View.list) _rows.map((g) => _groupLabel(l10n, g)).join(' › '),
      ].join(' · ');
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: views),
            const SizedBox(width: 6),
            IconButton.filledTonal(
              tooltip: l10n.filters,
              icon: const Icon(Icons.tune),
              onPressed: () => _openToolbarSheet(context),
            ),
          ]),
          InkWell(
            onTap: () => _openToolbarSheet(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
            ),
          ),
        ]),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (!sheet) views,
          _favoritesButton(context),
          // Measures: several in the pivot, one in the graph (like Odoo).
          if (_view != _View.list)
            MenuAnchor(
              menuChildren: [
                for (final m in SalesMeasure.values)
                  isPivot
                      ? CheckboxMenuButton(
                          value: _measures.contains(m),
                          closeOnActivate: false,
                          onChanged: (on) => setState(() {
                            if (on == true) {
                              _measures = [
                                for (final x in SalesMeasure.values)
                                  if (_measures.contains(x) || x == m) x,
                              ];
                            } else if (_measures.length > 1) {
                              _measures = [..._measures]..remove(m);
                            }
                          }),
                          child: Text(_measureLabel(l10n, m)),
                        )
                      : RadioMenuButton<SalesMeasure>(
                          value: m,
                          groupValue: _graphMeasure,
                          onChanged: (v) => setState(() => _graphMeasure = v!),
                          child: Text(_measureLabel(l10n, m)),
                        ),
              ],
              builder: (context, c, _) => OutlinedButton.icon(
                onPressed: () => c.isOpen ? c.close() : c.open(),
                icon: const Icon(Icons.functions, size: 18),
                label: Text(
                  isPivot
                      ? (_measures.length == 1 ? _measureLabel(l10n, _measures.first) : '${l10n.srMeasures} (${_measures.length})')
                      : _measureLabel(l10n, _graphMeasure),
                ),
              ),
            ),
          // Period
          PopupMenuButton<_Period>(
            tooltip: l10n.erpPeriod,
            onSelected: (p) async {
              if (p == _Period.custom) {
                final now = DateTime.now();
                final r = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2015),
                  lastDate: DateTime(now.year + 1, 12, 31),
                  initialDateRange: _custom,
                );
                if (r != null) {
                  setState(() {
                    _custom = r;
                    _period = _Period.custom;
                  });
                }
              } else {
                setState(() => _period = p);
              }
            },
            itemBuilder: (_) => [for (final e in periods.entries) CheckedPopupMenuItem(value: e.key, checked: _period == e.key, child: Text(e.value))],
            child: _chipLike(context, Icons.date_range, '${l10n.erpPeriod}: ${periods[_period]}'),
          ),
          state(SalesStateFilter.quotations, l10n.erpQuotations),
          state(SalesStateFilter.orders, l10n.srSalesOrders),
          state(SalesStateFilter.cancelled, l10n.srCancelled),
          if (companies.length > 1)
            PopupMenuButton<int?>(
              tooltip: l10n.srCompany,
              onSelected: (id) => setState(() => _filter = _filter.copyWith(companyId: id, clearCompany: id == null)),
              itemBuilder: (_) => [
                CheckedPopupMenuItem(value: null, checked: _filter.companyId == null, child: Text(l10n.erpAllCompanies)),
                for (final e in companies.entries) CheckedPopupMenuItem(value: e.key, checked: _filter.companyId == e.key, child: Text(e.value)),
              ],
              child: _chipLike(context, Icons.business, _filter.companyId == null ? l10n.erpAllCompanies : companies[_filter.companyId] ?? ''),
            ),
          SizedBox(
            width: sheet ? double.infinity : 280,
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search, size: 20),
                hintText: l10n.srSearch,
                border: const OutlineInputBorder(),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() {
                          _search.clear();
                          _filter = _filter.copyWith(query: '');
                        }),
                      ),
              ),
              onChanged: (v) => setState(() => _filter = _filter.copyWith(query: v)),
            ),
          ),
          // Row groups (nested, in order) + add.
          if (_view != _View.list)
            Container(
              width: sheet ? double.infinity : null,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(color: theme.dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${l10n.srRows}:', style: theme.textTheme.labelMedium),
                  for (final (i, g) in _rows.indexed) ...[
                    if (i > 0) const Icon(Icons.chevron_right, size: 16),
                    InputChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(_pickedLabel(l10n, g)),
                      selected: _pickRule(g) != null,
                      showCheckmark: false,
                      // Tap = which values to show: all, or some (2026-12-22, user).
                      onPressed: () => _pickValues(context, g),
                      onDeleted: () => _setRows([..._rows]..removeAt(i)),
                    ),
                  ],
                  PopupMenuButton<SalesGroupBy>(
                    tooltip: l10n.srAddGroup,
                    icon: const Icon(Icons.add, size: 20),
                    onSelected: (g) => _setRows([..._rows, g]),
                    itemBuilder: (_) => _groupItems(l10n, taken),
                  ),
                ],
              ),
            ),
          // Rules (Odoo's custom filters): keep only / leave out values.
          OutlinedButton.icon(
            onPressed: () => _openRules(context),
            icon: Icon(Icons.rule, size: 18, color: _filter.rules.any((r) => r.enabled) ? theme.colorScheme.primary : null),
            label: Text(_filter.rules.isEmpty ? l10n.srRules : l10n.srRulesCount(_filter.rules.length)),
          ),
          // The graph's series. In the pivot the column groups are picked on the
          // Total header, like Odoo (2026-12-22, user: the Columns button looked
          // like a second Measures button).
          if (_view == _View.graph)
            PopupMenuButton<String>(
              tooltip: l10n.srSplitBy,
              onSelected: (id) => setState(() => _cols = [if (id.isNotEmpty) ?SalesGroupBy.parse(id)]),
              itemBuilder: (_) => [
                CheckedPopupMenuItem(value: '', checked: _cols.isEmpty, child: Text(l10n.srNone)),
                for (final e in _groupItems(l10n, {for (final g in _rows) g.id}))
                  if (e is PopupMenuItem<SalesGroupBy> && e.value != null)
                    CheckedPopupMenuItem(value: e.value!.id, checked: _cols.length == 1 && _cols.first == e.value, child: Text(_groupLabel(l10n, e.value!))),
              ],
              child: _chipLike(context, Icons.stacked_bar_chart, '${l10n.srSplitBy}: ${_cols.isEmpty ? l10n.srNone : _cols.map((g) => _groupLabel(l10n, g)).join(' › ')}'),
            ),
          if (_view != _View.list)
            IconButton(
              tooltip: l10n.srSwap,
              icon: const Icon(Icons.swap_horiz),
              // Rows ↔ columns as a whole: swapping again gives back the same view.
              onPressed: _cols.isEmpty && _rows.isEmpty
                  ? null
                  : () => setState(() {
                      final c = _cols;
                      _cols = _rows;
                      _rows = c;
                      _open.clear();
                      _openByDefault = true;
                    }),
            ),
          if (isPivot) ...[
            IconButton(
              tooltip: l10n.srExpandAll,
              icon: const Icon(Icons.unfold_more),
              onPressed: () => setState(() {
                _open.clear();
                _openByDefault = true;
              }),
            ),
            IconButton(
              tooltip: l10n.srCollapseAll,
              icon: const Icon(Icons.unfold_less),
              onPressed: () => setState(() {
                _open.clear();
                _openByDefault = false;
              }),
            ),
            if (kIsWeb && pivot != null) IconButton(tooltip: l10n.srDownload, icon: const Icon(Icons.download), onPressed: () => _export(pivot)),
          ],
          if (_view == _View.graph) ...[
            SegmentedButton<_Chart>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(value: _Chart.bar, icon: const Icon(Icons.bar_chart, size: 18), tooltip: l10n.srBar),
                ButtonSegment(value: _Chart.line, icon: const Icon(Icons.show_chart, size: 18), tooltip: l10n.srLine),
                ButtonSegment(value: _Chart.pie, icon: const Icon(Icons.pie_chart_outline, size: 18), tooltip: l10n.srPie),
              ],
              selected: {_chart},
              onSelectionChanged: (s) => setState(() => _chart = s.first),
            ),
            if (_chart == _Chart.bar && _cols.isNotEmpty)
              FilterChip(
                visualDensity: VisualDensity.compact,
                label: Text(l10n.srStacked),
                selected: _stacked,
                onSelected: (v) => setState(() => _stacked = v),
              ),
          ],
        ],
      ),
    );
  }

  Widget _chipLike(BuildContext context, IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).colorScheme.outline),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 6),
        Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis)),
        const Icon(Icons.arrow_drop_down, size: 18),
      ],
    ),
  );

  // --- pivot --------------------------------------------------------------------------

  static const _headW = 300.0;
  static const _cellW = 132.0;
  static const _rowH = 34.0;

  /// A node's path (keys from the top) — what expand / collapse remembers.
  bool _isOpen(String path) => _open[path] ?? _openByDefault;

  void _toggle(String path) => setState(() => _open[path] = !_isOpen(path));

  Widget _favoritesButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      menuChildren: [
        if (_favorites.isEmpty)
          MenuItemButton(onPressed: null, child: Text(l10n.srNoFavorites))
        else
          for (final f in _favorites)
            MenuItemButton(
              leadingIcon: Icon(f.byDefault ? Icons.star : Icons.star_border, size: 18),
              trailingIcon: IconButton(
                tooltip: l10n.srDeleteFavorite,
                icon: const Icon(Icons.close, size: 16),
                onPressed: () => _saveFavorites([
                  for (final x in _favorites)
                    if (x.name != f.name) x,
                ]),
              ),
              onPressed: () => _apply(f),
              child: Text(f.name),
            ),
        const Divider(height: 1),
        MenuItemButton(leadingIcon: const Icon(Icons.add, size: 18), onPressed: _saveCurrent, child: Text(l10n.srSaveFavorite)),
      ],
      builder: (context, c, _) =>
          OutlinedButton.icon(onPressed: () => c.isOpen ? c.close() : c.open(), icon: const Icon(Icons.star_border, size: 18), label: Text(l10n.srFavorites)),
    );
  }

  Widget _lineList(BuildContext context, List<SalesFact> facts) {
    final l10n = AppLocalizations.of(context);
    final spec = ErpListSpec<SalesFact>(
      id: 'sales_analysis_lines',
      title: (f) => '${f.order.name} · ${f.product?.name ?? ''}',
      amount: (f) => erpMoney(context, f.v[5], ''),
      cardLines: (f) => [
        [erpDay(context, f.order.date), f.order.customer.isNotEmpty ? f.order.customer : f.order.contact].join(' · '),
        '${erpQty(context, f.v[0])} ${f.uom}',
      ],
      search: (f) => [f.order.name, f.order.customer, f.order.salesperson, f.product?.name ?? '', f.product?.decorCode ?? '', f.uom].join(' '),
      defaultSort: const ErpSort('date', descending: true),
      columns: [
        ErpColumn(id: 'date', label: l10n.srOrderDate, kind: ErpKind.date, width: 100, value: (f) => f.order.date),
        ErpColumn(id: 'order', label: l10n.srOrder, width: 110, value: (f) => f.order.name),
        ErpColumn(id: 'customer', label: l10n.erpColCustomer, value: (f) => f.order.customer.isNotEmpty ? f.order.customer : f.order.contact),
        ErpColumn(id: 'salesperson', label: l10n.erpColSalesperson, width: 150, value: (f) => f.order.salesperson),
        ErpColumn(id: 'product', label: l10n.erpColProduct, value: (f) => f.product?.name ?? ''),
        ErpColumn(id: 'uom', label: l10n.srUom, width: 90, value: (f) => f.uom),
        ErpColumn(id: 'qty', label: l10n.srQtyOrdered, kind: ErpKind.qty, width: 100, total: true, value: (f) => f.v[0]),
        ErpColumn(id: 'delivered', label: l10n.srQtyDelivered, kind: ErpKind.qty, width: 100, total: true, value: (f) => f.v[1]),
        ErpColumn(id: 'invoiced', label: l10n.srQtyInvoiced, kind: ErpKind.qty, width: 100, total: true, hidden: true, value: (f) => f.v[2]),
        ErpColumn(id: 'price', label: l10n.srUnitPrice, kind: ErpKind.money, width: 100, value: (f) => f.v[8]),
        ErpColumn(id: 'discount', label: l10n.srDiscountPct, kind: ErpKind.percent, width: 80, hidden: true, value: (f) => f.v[9]),
        ErpColumn(id: 'untaxed', label: l10n.srUntaxed, kind: ErpKind.money, width: 120, total: true, bold: true, value: (f) => f.v[5]),
        ErpColumn(id: 'total', label: l10n.srTotalInclVat, kind: ErpKind.money, width: 120, total: true, hidden: true, value: (f) => f.v[6]),
        ErpColumn(id: 'status', label: l10n.srStatus, width: 110, value: (f) => odooStateLabel(l10n, f.order.state)),
      ],
    );
    return ErpListView<SalesFact>(
      key: ValueKey(Object.hash(facts.length, _filter.query, _period, _filter.companyId, _filter.states.length)),
      spec: spec,
      items: facts,
      tableWidth: 900,
      onOpen: (f) => context.go('/erp/sales/orders/${f.order.id}'),
    );
  }

  Widget _pivotTable(BuildContext context, SalesPivot p) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cols = [...p.colKeys.map<String?>((k) => k), null];
    final headW = MediaQuery.sizeOf(context).width < 600 ? 150.0 : _headW;
    final width = headW + cols.length * _measures.length * _cellW;
    final line = BorderSide(color: theme.dividerColor);
    final headStyle = theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600);

    // Visible rows.
    final visible = <(PivotNode, String)>[];
    void add(PivotNode n, String path) {
      visible.add((n, path));
      if (n.children.isEmpty || !_isOpen(path)) return;
      for (final c in n.children) {
        add(c, '$path/${c.key}');
      }
    }

    add(p.root, '');

    Widget cell(
      String text, {
      double w = _cellW,
      bool bold = false,
      AlignmentGeometry align = AlignmentDirectional.centerEnd,
      Color? bg,
      void Function(BuildContext cell)? onTap,
      Widget? child,
    }) {
      final box = Container(
        width: w,
        height: _rowH,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: align,
        decoration: BoxDecoration(
          color: bg,
          border: Border(bottom: line, right: line),
        ),
        child: child ?? Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: bold ? headStyle : theme.textTheme.bodySmall),
      );
      return onTap == null
          ? box
          : Builder(
              builder: (cellContext) => InkWell(onTap: () => onTap(cellContext), child: box),
            );
    }

    final headBg = theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6);
    String sortMark(SalesMeasure m) => _sort.measure == m ? (_sort.descending ? ' ↓' : ' ↑') : '';
    // One header row per column group (cells span the columns below them),
    // then the measures. The Total header adds / clears the column groups,
    // a header of the last column group adds the next one (Odoo).
    final span = _cellW * _measures.length;
    Future<void> addCol(BuildContext cellContext) async {
      final g = await _pickGroup(cellContext);
      if (g != null && mounted) setState(() => _cols = [..._cols, g]);
    }

    final totalHead = cell(
      l10n.srTotal,
      w: span,
      bg: headBg,
      align: Alignment.center,
      onTap: (cellContext) async {
        if (_cols.isNotEmpty) return setState(() => _cols = const []);
        await addCol(cellContext);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_cols.isEmpty ? Icons.add_box_outlined : Icons.indeterminate_check_box_outlined, size: 16),
          const SizedBox(width: 4),
          Flexible(
            child: Text(l10n.srTotal, style: headStyle, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
    final levelRows = <Widget>[
      for (var level = 0; level < math.max(1, _cols.length); level++)
        Row(
          children: [
            cell(level == 0 ? _rows.map((g) => _groupLabel(l10n, g)).join(' › ') : '', w: headW, bold: true, align: AlignmentDirectional.centerStart, bg: headBg),
            if (_cols.isNotEmpty)
              for (final (key, count) in _colSpans(p.colKeys, level))
                cell(
                  '',
                  w: span * count,
                  bg: headBg,
                  align: Alignment.center,
                  onTap: level == _cols.length - 1 ? addCol : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (level == _cols.length - 1) ...[const Icon(Icons.add_box_outlined, size: 16), const SizedBox(width: 4)],
                      Flexible(
                        child: Text(_keyLabel(context, _cols[level], key), style: headStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ),
            if (level == 0) totalHead else cell('', w: span, bg: headBg),
          ],
        ),
    ];
    final header = Column(
      children: [
        ...levelRows,
        Row(
          children: [
            cell(
              _sort.measure == null ? '${l10n.srSortByGroup} ${_sort.descending ? '↓' : '↑'}' : l10n.srSortByGroup,
              w: headW,
              align: AlignmentDirectional.centerStart,
              bg: headBg,
              onTap: (_) => setState(() => _sort = SalesSort(null, descending: _sort.measure == null && !_sort.descending)),
            ),
            for (final _ in cols)
              for (final m in _measures)
                cell(
                  '${_measureLabel(l10n, m)}${sortMark(m)}',
                  bold: true,
                  bg: headBg,
                  onTap: (_) => setState(() => _sort = SalesSort(m, descending: _sort.measure != m || !_sort.descending)),
                ),
          ],
        ),
      ],
    );

    return Scrollbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header,
              Expanded(
                child: ListView.builder(
                  // Room under the last row (2026-12-22, user: the table ran to the screen's edge).
                  padding: EdgeInsets.only(bottom: 48 + MediaQuery.paddingOf(context).bottom),
                  itemCount: visible.length,
                  itemExtent: _rowH,
                  itemBuilder: (context, i) {
                    final (n, path) = visible[i];
                    final canOpen = n.depth < _rows.length && n.children.isNotEmpty;
                    final open = canOpen && _isOpen(path);
                    final last = n.depth == _rows.length; // no group below yet: click = pick one
                    final label = n.depth == 0 ? l10n.srTotal : _keyLabel(context, _rows[n.depth - 1], n.key);
                    final bold = n.depth == 0 || (canOpen && open);
                    final bg = n.depth == 0 ? headBg.withValues(alpha: 0.35) : null;
                    return Row(
                      children: [
                        cell(
                          label,
                          w: headW,
                          bg: bg,
                          onTap: canOpen
                              ? (_) => _toggle(path)
                              : last
                              ? (cellContext) => _expandBy(cellContext, p, path, n.depth)
                              : null,
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(start: 16.0 * math.max(0, n.depth - 1)),
                            child: Row(
                              children: [
                                Icon(
                                  canOpen && open
                                      ? Icons.indeterminate_check_box_outlined
                                      : canOpen || last
                                      ? Icons.add_box_outlined
                                      : null,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Tooltip(
                                    message: label,
                                    waitDuration: const Duration(milliseconds: 600),
                                    child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: bold ? headStyle : theme.textTheme.bodySmall),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        for (final c in cols)
                          for (final m in _measures)
                            () {
                              final v = n.cell(c).value(m);
                              return cell(v == 0 && c != null ? '' : _value(context, m, v), bold: c == null || n.depth == 0, bg: bg);
                            }(),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- graph ----------------------------------------------------------------------------

  Widget _graph(BuildContext context, SalesPivot p) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final m = _graphMeasure;
    final g = _rows.firstOrNull;
    if (g == null) return Center(child: Text('${l10n.srGroupBy}: ${l10n.srAddGroup}'));
    final axisStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    String short(String s) => s.length > 14 ? '${s.substring(0, 13)}…' : s;
    String xLabel(String key) => _keyLabel(context, g, key);
    String seriesLabel(String? key) => key == null
        ? l10n.srOthers
        : key.isEmpty && _cols.isEmpty
        ? _measureLabel(l10n, m)
        : _colLabel(context, key);
    Color colorOf(int i, String? key) => key == null ? _othersColor : _series[i % _series.length];

    if (_chart == _Chart.pie) {
      final kids = p.root.children.where((n) => n.total.value(m) > 0).toList();
      final top = kids.take(_series.length).toList();
      final rest = kids.skip(_series.length).fold<double>(0, (t, n) => t + n.total.value(m));
      final total = kids.fold<double>(0, (t, n) => t + n.total.value(m));
      final slices = [for (final (i, n) in top.indexed) (xLabel(n.key), n.total.value(m), _series[i]), if (rest > 0) (l10n.srOthers, rest, _othersColor)];
      return LayoutBuilder(
        builder: (context, box) {
          final size = math.min(box.maxHeight - 32, math.min(box.maxWidth * 0.5, 420.0));
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 32,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: size,
                  height: size,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: size * 0.22,
                      sections: [for (final (_, v, c) in slices) PieChartSectionData(value: v, color: c, radius: size * 0.26, showTitle: false)],
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: math.min(520, box.maxWidth - 32)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (label, v, c) in slices)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
                              ),
                              const SizedBox(width: 8),
                              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
                              const SizedBox(width: 12),
                              Text('${_value(context, m, v)} · ${total == 0 ? 0 : (v / total * 100).toStringAsFixed(1)}%', style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    final ch = salesChart(p, m);
    if (ch.x.isEmpty) return Center(child: Text(l10n.srNothing));
    final legend = ch.series.length < 2
        ? const SizedBox.shrink()
        : Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final (i, s) in ch.series.indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(color: colorOf(i, s), borderRadius: BorderRadius.circular(3)),
                    ),
                    const SizedBox(width: 6),
                    Text(seriesLabel(s), style: theme.textTheme.bodySmall),
                  ],
                ),
            ],
          );

    Widget bottomTitle(double v, TitleMeta _) {
      final i = v.round();
      if (i < 0 || i >= ch.x.length || (v - i).abs() > 0.01) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Transform.rotate(
          angle: ch.x.length > 8 ? -0.6 : 0,
          alignment: AlignmentDirectional.topEnd,
          child: Text(short(xLabel(ch.x[i])), style: axisStyle),
        ),
      );
    }

    Widget leftTitle(double v, TitleMeta meta) => v == meta.max ? const SizedBox.shrink() : Text(NumberFormat.compact().format(v), style: axisStyle);

    final titles = FlTitlesData(
      topTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 48, getTitlesWidget: leftTitle)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(showTitles: true, reservedSize: ch.x.length > 8 ? 70 : 30, interval: 1, getTitlesWidget: bottomTitle),
      ),
    );
    final grid = FlGridData(drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: theme.dividerColor.withValues(alpha: 0.5), strokeWidth: 1));

    Widget chart;
    if (_chart == _Chart.line) {
      chart = LineChart(
        LineChartData(
          minY: 0,
          gridData: grid,
          titlesData: titles,
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    '${seriesLabel(ch.series[s.barIndex])}\n${xLabel(ch.x[s.x.round()])}: ${_value(context, m, s.y)}',
                    const TextStyle(color: Colors.white, fontSize: 12),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            for (final (i, s) in ch.series.indexed)
              LineChartBarData(
                spots: [for (final (x, v) in ch.values[i].indexed) FlSpot(x.toDouble(), v)],
                color: colorOf(i, s),
                barWidth: 2,
                dotData: FlDotData(show: ch.x.length <= 24),
              ),
          ],
        ),
      );
    } else {
      final stacked = _stacked || ch.series.length == 1;
      final barW = stacked ? 18.0 : math.max(4.0, 28.0 / ch.series.length);
      chart = BarChart(
        BarChartData(
          gridData: grid,
          titlesData: titles,
          borderData: FlBorderData(show: false),
          groupsSpace: 12,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, _, rod, rodIndex) {
                final x = xLabel(ch.x[group.x]);
                if (!stacked) {
                  return BarTooltipItem(
                    '${seriesLabel(ch.series[rodIndex])}\n$x: ${_value(context, m, rod.toY)}',
                    const TextStyle(color: Colors.white, fontSize: 12),
                  );
                }
                final parts = [
                  for (final (i, s) in ch.series.indexed)
                    if (ch.values[i][group.x] != 0) '${seriesLabel(s)}: ${_value(context, m, ch.values[i][group.x])}',
                ];
                return BarTooltipItem(
                  '$x\n${ch.series.length > 1 ? '${parts.join('\n')}\n' : ''}${l10n.srTotal}: ${_value(context, m, rod.toY)}',
                  const TextStyle(color: Colors.white, fontSize: 12),
                );
              },
            ),
          ),
          barGroups: [
            for (var x = 0; x < ch.x.length; x++)
              if (stacked)
                BarChartGroupData(
                  x: x,
                  barRods: [
                    () {
                      var y = 0.0;
                      final items = <BarChartRodStackItem>[];
                      for (final (i, s) in ch.series.indexed) {
                        final v = ch.values[i][x];
                        if (v <= 0) continue;
                        items.add(
                          BarChartRodStackItem(
                            y,
                            y + v,
                            colorOf(i, s),
                            borderSide: BorderSide(color: theme.colorScheme.surface, width: ch.series.length > 1 ? 1 : 0),
                          ),
                        );
                        y += v;
                      }
                      return BarChartRodData(
                        toY: y,
                        width: barW,
                        color: ch.series.length == 1 ? colorOf(0, ch.series.first) : null,
                        rodStackItems: ch.series.length > 1 ? items : const [],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      );
                    }(),
                  ],
                )
              else
                BarChartGroupData(
                  x: x,
                  barsSpace: 2,
                  barRods: [
                    for (final (i, s) in ch.series.indexed)
                      BarChartRodData(
                        toY: ch.values[i][x],
                        width: barW,
                        color: colorOf(i, s),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                  ],
                ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final perX = _chart == _Chart.bar && !_stacked && ch.series.length > 1 ? 16.0 + ch.series.length * 10 : 44.0;
        final w = math.max(box.maxWidth - 32, ch.x.length * perX);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_measureLabel(l10n, m)} · ${_groupLabel(l10n, g)}${_cols.isEmpty ? '' : ' × ${_cols.map((c) => _groupLabel(l10n, c)).join(' › ')}'}',
                style: theme.textTheme.titleSmall,
              ),
              if (p.root.children.length > ch.x.length) Text(l10n.srTopShown(ch.x.length), style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              legend,
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: w,
                    child: Padding(padding: const EdgeInsets.only(right: 12), child: chart),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A saved view (Odoo's favorites), kept per browser in shared_preferences.
class _Favorite {
  _Favorite(this.data);
  final Map<String, Object?> data;
  String get name => '${data['name'] ?? ''}';
  bool get byDefault => data['default'] == true;
}

/// Ticks values of one field: search, select all / clear, "Only" per value.
class _ValuesList extends StatefulWidget {
  const _ValuesList({super.key, required this.values, required this.picked, required this.labelOf, required this.onChanged, this.onOnly});
  final List<(String, int)> values;
  final Set<String> picked;
  final String Function(String key) labelOf;
  final ValueChanged<Set<String>> onChanged;

  /// "Only" tapped (the picker applies it at once); else it just ticks that one.
  final ValueChanged<String>? onOnly;

  @override
  State<_ValuesList> createState() => _ValuesListState();
}

class _ValuesListState extends State<_ValuesList> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final words = _q.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final shown = [
      for (final v in widget.values)
        if (words.isEmpty || words.every(widget.labelOf(v.$1).toLowerCase().contains)) v,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(isDense: true, prefixIcon: const Icon(Icons.search, size: 20), hintText: l10n.srSearchValues, border: const OutlineInputBorder()),
          onChanged: (v) => setState(() => _q = v),
        ),
        Row(
          children: [
            TextButton(onPressed: () => widget.onChanged({...widget.picked, for (final v in shown) v.$1}), child: Text(l10n.srSelectAll)),
            TextButton(onPressed: () => widget.onChanged({...widget.picked}..removeAll([for (final v in shown) v.$1])), child: Text(l10n.srClearValues)),
            const Spacer(),
            Text(l10n.srPickedOf(widget.picked.length, widget.values.length), style: theme.textTheme.bodySmall),
          ],
        ),
        SizedBox(
          height: math.min(360, 44.0 * shown.length + 4),
          child: ListView.builder(
            itemCount: shown.length,
            itemExtent: 44,
            itemBuilder: (context, i) {
              final (k, n) = shown[i];
              final on = widget.picked.contains(k);
              return Row(
                children: [
                  Checkbox(value: on, onChanged: (v) => widget.onChanged(v == true ? {...widget.picked, k} : ({...widget.picked}..remove(k)))),
                  Expanded(
                    child: InkWell(
                      onTap: () => widget.onChanged(on ? ({...widget.picked}..remove(k)) : {...widget.picked, k}),
                      child: Text(widget.labelOf(k), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  Text('$n', style: theme.textTheme.bodySmall),
                  TextButton(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    onPressed: () => widget.onOnly != null ? widget.onOnly!(k) : widget.onChanged({k}),
                    child: Text(l10n.srOnlyThis),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A row group's value picker: All, or the values ticked (returns the set).
class _ValuesDialog extends StatefulWidget {
  const _ValuesDialog({required this.title, required this.values, required this.initial, required this.labelOf, this.quickOnly = false});
  final String title;
  final List<(String, int)> values;
  final Set<String> initial;
  final String Function(String) labelOf;
  final bool quickOnly;

  @override
  State<_ValuesDialog> createState() => _ValuesDialogState();
}

class _ValuesDialogState extends State<_ValuesDialog> {
  late Set<String> _picked = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final all = _picked.length >= widget.values.length;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: all,
              title: Text(l10n.srAllValues, style: const TextStyle(fontWeight: FontWeight.w600)),
              onChanged: (v) => setState(() => _picked = v == true ? {for (final x in widget.values) x.$1} : {}),
            ),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _ValuesList(
              values: widget.values,
              picked: _picked,
              labelOf: widget.labelOf,
              onChanged: (v) => setState(() => _picked = v),
              onOnly: widget.quickOnly ? (k) => Navigator.pop(context, {k}) : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.srCancel)),
        FilledButton(onPressed: _picked.isEmpty ? null : () => Navigator.pop(context, _picked), child: Text(l10n.srApply)),
      ],
    );
  }
}

/// Add / edit a rule: field, keep only | leave out, values.
class _RuleDialog extends StatefulWidget {
  const _RuleDialog({required this.rule, required this.groups, required this.groupLabel, required this.valuesOf, required this.labelOf});
  final SalesRule? rule;
  final List<SalesGroupBy> groups;
  final String Function(SalesGroupBy) groupLabel;
  final List<(String, int)> Function(SalesGroupBy) valuesOf;
  final String Function(SalesGroupBy, String) labelOf;

  @override
  State<_RuleDialog> createState() => _RuleDialogState();
}

class _RuleDialogState extends State<_RuleDialog> {
  late SalesGroupBy _group = widget.rule?.group ?? const SalesGroupBy(SalesDim.customer);
  late bool _exclude = widget.rule?.exclude ?? true;
  late Set<String> _picked = {...?widget.rule?.values};
  late List<(String, int)> _values = widget.valuesOf(_group);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Values ticked before that aren't among the lines now stay in the rule.
    final known = {for (final v in _values) v.$1};
    final values = [..._values, for (final k in _picked) if (!known.contains(k)) (k, 0)];
    return AlertDialog(
      title: Text(widget.rule == null ? l10n.srAddRule : l10n.srEditRule),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _group.id,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.srRuleField, border: const OutlineInputBorder(), isDense: true),
                items: [for (final g in widget.groups) DropdownMenuItem(value: g.id, child: Text(widget.groupLabel(g)))],
                onChanged: (id) => setState(() {
                  _group = SalesGroupBy.parse(id!)!;
                  _values = widget.valuesOf(_group);
                  _picked = {};
                }),
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: true, icon: const Icon(Icons.block, size: 18), label: Text(l10n.srRuleLeaveOut)),
                  ButtonSegment(value: false, icon: const Icon(Icons.filter_alt_outlined, size: 18), label: Text(l10n.srRuleKeepOnly)),
                ],
                selected: {_exclude},
                onSelectionChanged: (s) => setState(() => _exclude = s.first),
              ),
              const SizedBox(height: 12),
              _ValuesList(
                key: ValueKey(_group.id),
                values: values,
                picked: _picked,
                labelOf: (k) => widget.labelOf(_group, k),
                onChanged: (v) => setState(() => _picked = v),
              ),
              if (_picked.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(l10n.srPickValue, style: Theme.of(context).textTheme.bodySmall),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.srCancel)),
        FilledButton(
          onPressed: _picked.isEmpty ? null : () => Navigator.pop(context, SalesRule(_group, _picked, exclude: _exclude, enabled: widget.rule?.enabled ?? true)),
          child: Text(l10n.srSave),
        ),
      ],
    );
  }
}
