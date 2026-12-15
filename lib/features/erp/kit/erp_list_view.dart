import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/save_file.dart';
import '../../../l10n/app_localizations.dart';
import 'erp_export.dart';
import 'erp_format.dart';
import 'erp_spec.dart';
import 'erp_table.dart';

/// One ERP document list from an [ErpListSpec]: search, period chips, filter
/// chips with counts, sortable table (web, ≥ [tableWidth]) or cards (phones),
/// totals row, paging, column picker (remembered per browser) and Excel
/// export (web).
class ErpListView<T> extends StatefulWidget {
  const ErpListView({
    super.key,
    required this.spec,
    required this.items,
    this.onOpen,
    this.actions,
    this.summary,
    this.initialView = const ErpView(),
    this.tableWidth = 760,
    this.sidePadding,
    this.onPeriodChanged,
  });

  final ErpListSpec<T> spec;
  final List<T> items;
  final void Function(T row)? onOpen;

  /// Buttons before the chips (e.g. "Statement PDF").
  final List<Widget> Function(ErpResult<T> result, ErpView view)? actions;

  /// A band above the rows (e.g. opening / closing balance).
  final Widget? Function(ErpResult<T> result, ErpView view)? summary;
  final ErpView initialView;
  final double tableWidth;

  /// Room on the sides on wide screens (default 32 from the table width).
  final double? sidePadding;

  /// Rows that depend on a period the parent works out (e.g. collected in the
  /// period): shows the Period button even without `spec.dateOf` and reports
  /// each change.
  final ValueChanged<ErpView>? onPeriodChanged;

  @override
  State<ErpListView<T>> createState() => _ErpListViewState<T>();
}

class _ErpListViewState<T> extends State<ErpListView<T>> {
  late ErpView _view = widget.initialView;
  late int _limit = widget.spec.pageSize;
  late final _search = TextEditingController(text: widget.initialView.query);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _prefsKey => 'erpHiddenColumns.${widget.spec.id}';

  @override
  void initState() {
    super.initState();
    _loadColumns();
  }

  Future<void> _loadColumns() async {
    final saved = (await SharedPreferences.getInstance()).getStringList(_prefsKey);
    if (saved != null && mounted) setState(() => _view = _view.copyWith(hiddenColumns: saved.toSet()));
  }

  void _set(ErpView v) {
    final periodChanged = v.period != _view.period || v.from != _view.from || v.to != _view.to;
    setState(() {
      _view = v;
      _limit = widget.spec.pageSize;
    });
    if (periodChanged) widget.onPeriodChanged?.call(v);
  }

  Future<void> _toggleColumn(String id, bool show) async {
    final hidden = {...(_view.hiddenColumns ?? {for (final c in widget.spec.columns) if (c.hidden) c.id})};
    show ? hidden.remove(id) : hidden.add(id);
    setState(() => _view = _view.copyWith(hiddenColumns: hidden));
    await (await SharedPreferences.getInstance()).setStringList(_prefsKey, hidden.toList());
  }

  void _sortBy(ErpColumn<T> c) {
    final cur = _view.sort ?? widget.spec.defaultSort;
    final desc = cur?.columnId == c.id ? !cur!.descending : c.kind != ErpKind.text;
    _set(_view.copyWith(sort: ErpSort(c.id, descending: desc)));
  }

  Future<void> _pickDates() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _view.from != null && _view.to != null ? DateTimeRange(start: _view.from!, end: _view.to!) : null,
    );
    if (r != null) _set(_view.copyWith(period: ErpPeriodKind.custom, from: r.start, to: r.end));
  }

  void _export(ErpResult<T> res, List<ErpColumn<T>> cols) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final bytes = erpExcel(spec: widget.spec, columns: cols, rows: res.rows, sheetName: widget.spec.id, rtl: rtl);
    saveBytes(bytes, erpExportName(widget.spec.id, DateTime.now()),
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spec = widget.spec;
    final res = applyErpView(spec, widget.items, _view, DateTime.now());
    final cols = visibleErpColumns(spec, _view);
    final page = res.rows.take(_limit).toList();
    final more = res.rows.length - page.length;

    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= widget.tableWidth;
      final side = wide ? (widget.sidePadding ?? 32.0) : 4.0;
      final summary = widget.summary?.call(res, _view);

      final chips = <Widget>[
        ...?widget.actions?.call(res, _view),
        for (final f in spec.filters)
          if ((res.counts[f.id] ?? 0) > 0 || _view.has(f.id))
            FilterChip(
              visualDensity: VisualDensity.compact,
              label: Text(f.label(res.counts[f.id] ?? 0)),
              selected: _view.has(f.id),
              onSelected: (on) => _set(_view.copyWith(filters: on ? {..._view.filters, f.id} : ({..._view.filters}..remove(f.id)))),
            ),
      ];
      final periods = [
        (ErpPeriodKind.all, l10n.erpAllTime),
        (ErpPeriodKind.thisMonth, l10n.erpThisMonth),
        (ErpPeriodKind.thisYear, l10n.odooThisYear),
        (ErpPeriodKind.months12, l10n.odooLast12Months),
      ];
      final customText = _view.period == ErpPeriodKind.custom && _view.from != null
          ? '${erpDay(context, _view.from)} – ${erpDay(context, _view.to)}'
          : l10n.odooCustomDates;
      final sort = _view.sort ?? spec.defaultSort;
      final sortCol = sort == null ? null : spec.column(sort.columnId);
      final sortable = [for (final c in cols) if (c.sortable) c];
      final facetButtons = [
        if (spec.dateOf != null || widget.onPeriodChanged != null)
          _FacetButton(
            label: l10n.erpPeriod,
            chosenText: _view.period == ErpPeriodKind.all
                ? null
                : _view.period == ErpPeriodKind.custom
                    ? customText
                    : periods.firstWhere((p) => p.$1 == _view.period).$2,
            panel: () => [
              for (final (p, label) in periods)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(label),
                  selected: _view.period == p,
                  onSelected: (_) => _set(_view.copyWith(period: p)),
                ),
              ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: Text(customText),
                selected: _view.period == ErpPeriodKind.custom,
                onSelected: (_) => _pickDates(),
              ),
            ],
            onClear: _view.period == ErpPeriodKind.all ? null : () => _set(_view.copyWith(period: ErpPeriodKind.all)),
          ),
        if (sortable.length > 1)
          _FacetButton(
            label: l10n.erpSortBy,
            chosenText: sortCol == null ? null : '${sortCol.label} ${sort!.descending ? '↓' : '↑'}',
            highlight: false,
            panel: () => [
              for (final c in sortable)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(sortCol?.id == c.id ? '${c.label} ${sort!.descending ? '↓' : '↑'}' : c.label),
                  selected: sortCol?.id == c.id,
                  onSelected: (_) => _sortBy(c),
                ),
            ],
          ),
        for (final f in spec.facets) ?_facetButton(context, f, res),
      ];

      return ListView(padding: EdgeInsets.symmetric(horizontal: side, vertical: 4), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: spec.searchHint ?? l10n.search,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (v) => _set(_view.copyWith(query: v.trim())),
              ),
            ),
            if (wide)
              PopupMenuButton<String>(
                tooltip: l10n.erpColumns,
                icon: const Icon(Icons.view_column_outlined),
                itemBuilder: (_) => [
                  for (final c in spec.columns)
                    if (c.visibleWhen?.call(_view) ?? true)
                      CheckedPopupMenuItem(value: c.id, checked: cols.contains(c), child: Text(c.label)),
                ],
                onSelected: (id) => _toggleColumn(id, !cols.any((c) => c.id == id)),
              ),
            if (kIsWeb)
              IconButton(
                tooltip: l10n.erpExportExcel,
                onPressed: res.rows.isEmpty ? null : () => _export(res, cols),
                icon: const Icon(Icons.download_outlined),
              ),
          ]),
        ),
        if (_hints(context, spec) case final hints? when hints.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
            child: Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Icon(Icons.manage_search, size: 16, color: theme.colorScheme.primary),
              for (final h in hints)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(h, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
                ),
            ]),
          ),
        if (facetButtons.isNotEmpty || chips.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              ...facetButtons,
              if (facetButtons.isNotEmpty && chips.isNotEmpty)
                Container(width: 1, height: 24, margin: const EdgeInsets.symmetric(horizontal: 4), color: theme.dividerColor),
              ...chips,
              if (_view.facets.values.any((s) => s.isNotEmpty))
                TextButton.icon(
                  onPressed: () => _set(_view.copyWith(facets: const {})),
                  icon: const Icon(Icons.close, size: 16),
                  label: Text(l10n.clearFilters),
                ),
            ]),
          ),
        ?summary,
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
          child: Text(l10n.erpRowCount(res.rows.length), style: theme.textTheme.bodySmall),
        ),
        if (res.rows.isEmpty)
          Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(spec.emptyText)))
        else if (wide)
          ErpTable<T>(
            columns: cols,
            rows: page,
            statuses: spec.statuses,
            onTap: widget.onOpen,
            sort: _view.sort ?? spec.defaultSort,
            onSort: _sortBy,
            totalsOf: res.rows,
            totalLabel: l10n.erpTotal,
          )
        else
          for (final r in page) ErpCard<T>(spec: spec, row: r, onTap: widget.onOpen == null ? null : () => widget.onOpen!(r)),
        if (more > 0)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: TextButton(
                onPressed: () => setState(() => _limit += spec.pageSize),
                child: Text(l10n.erpShowMore(more)),
              ),
            ),
          ),
      ]);
    });
  }
}

extension<T> on _ErpListViewState<T> {
  /// What each search word was read as ("Decor 291", "Thickness 18 mm").
  List<String>? _hints(BuildContext context, ErpListSpec<T> spec) {
    final explain = spec.explain;
    if (explain == null) return null;
    return [for (final t in erpQueryTokens(_view.query)) ?explain(t)];
  }

  /// One category as a compact button ("Brand", "Brand: Starwood +1") that
  /// opens a panel of value chips with counts; hidden when it has fewer than
  /// two values and nothing ticked.
  Widget? _facetButton(BuildContext context, ErpFacet<T> f, ErpResult<T> res) {
    final counts = res.facetCounts[f.id] ?? const <String, int>{};
    final chosen = _view.facets[f.id] ?? const <String>{};
    final values = erpFacetValues(f, counts, chosen);
    if (values.length < 2 && chosen.isEmpty) return null;
    String name(String v) => f.valueLabel?.call(v) ?? v;
    return _FacetButton(
      label: f.label,
      chosenText: chosen.isEmpty
          ? null
          : chosen.length == 1
              ? name(chosen.first)
              : '${name(chosen.first)} +${chosen.length - 1}',
      panel: () {
        final cur = _view.facets[f.id] ?? const <String>{};
        final now = res.facetCounts[f.id] ?? const <String, int>{};
        return [
          for (final v in erpFacetValues(f, now, cur))
            FilterChip(
              visualDensity: VisualDensity.compact,
              label: Text('${name(v)}  ${now[v] ?? 0}'),
              selected: cur.contains(v),
              onSelected: (on) {
                final next = {...cur};
                on ? next.add(v) : next.remove(v);
                _set(_view.copyWith(facets: {..._view.facets, f.id: next}));
              },
            ),
        ];
      },
      onClear: chosen.isEmpty ? null : () => _set(_view.copyWith(facets: {..._view.facets, f.id: <String>{}})),
    );
  }
}

/// Facet drop-down: an outlined pill (filled when something is ticked) that
/// opens a panel of chips; the panel stays open while ticking.
class _FacetButton extends StatelessWidget {
  const _FacetButton({required this.label, required this.chosenText, required this.panel, this.onClear, this.highlight = true});
  final String label;
  final String? chosenText;

  /// Filled when something is chosen (off for "Sort by", always chosen).
  final bool highlight;
  final List<Widget> Function() panel;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final on = chosenText != null;
    final filled = on && highlight;
    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
                if (onClear != null)
                  TextButton(onPressed: onClear, child: Text(AppLocalizations.of(context).clearFilters)),
              ]),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: panel()),
            ]),
          ),
        ),
      ],
      builder: (context, ctl, _) => InputChip(
        visualDensity: VisualDensity.compact,
        selected: filled,
        showCheckmark: false,
        label: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(on ? '$label: $chosenText' : label, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 2),
          Icon(ctl.isOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down, size: 20),
        ]),
        onPressed: () => ctl.isOpen ? ctl.close() : ctl.open(),
        onDeleted: onClear,
        deleteIcon: const Icon(Icons.close, size: 16),
      ),
    );
  }
}

/// Phone card of a row: title + amount, grey lines, status pills.
class ErpCard<T> extends StatelessWidget {
  const ErpCard({super.key, required this.spec, required this.row, this.onTap});
  final ErpListSpec<T> spec;
  final T row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lines = [for (final l in spec.cardLines?.call(row) ?? const <String>[]) if (l.isNotEmpty) l];
    final pills = spec.statuses?.call(row) ?? const <ErpStatus>[];
    return Column(children: [
      ListTile(
        onTap: onTap,
        title: Row(children: [
          Expanded(child: Text(spec.title(row), style: const TextStyle(fontWeight: FontWeight.w600))),
          if (spec.amount != null) Text(spec.amount!(row), style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final l in lines) Text(l, style: theme.textTheme.bodySmall),
          if (pills.isNotEmpty) ...[
            const SizedBox(height: 3),
            Wrap(spacing: 4, runSpacing: 4, children: [for (final p in pills) ErpPill(p)]),
          ],
        ]),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      ),
      const Divider(height: 1),
    ]);
  }
}
