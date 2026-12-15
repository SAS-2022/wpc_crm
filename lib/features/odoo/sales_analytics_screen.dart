import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/city_areas.dart';
import '../../core/time_ago.dart';
import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../clients/clients_repository.dart';
import '../home/stats_widgets.dart' show inkSecondary, seriesBlue;
import '../users/users_repository.dart';
import '../visits/visit.dart';
import '../visits/visits_repository.dart';
import 'client_analytics.dart';
import 'client_analytics_view.dart';
import 'odoo_client_screen.dart' show money, dayText;
import 'sales_analytics.dart';

// Dashboard sales analytics page `/odoo/analytics` (2026-12-13, developer
// only). Logic in sales_analytics.dart; the tiles, charts, funnel and top
// lists are the client Analytics tab's (client_analytics_view.dart).

enum _Period { thisMonth, months3, months12, thisYear, custom }

class SalesAnalyticsScreen extends ConsumerStatefulWidget {
  const SalesAnalyticsScreen({super.key, this.loader});

  /// Reads the data (tests pass their own).
  final Future<SalesData> Function({bool refresh})? loader;

  @override
  ConsumerState<SalesAnalyticsScreen> createState() => _SalesAnalyticsScreenState();
}

class _SalesAnalyticsScreenState extends ConsumerState<SalesAnalyticsScreen> {
  SalesData? _data;
  bool _loading = true;
  String? _error;
  _Period _period = _Period.months12;
  DateTimeRange? _range;
  int? _company;
  SaudiRegion? _region;
  Set<String> _people = {};
  ShareView _share = ShareView.products;
  DashboardAnalytics? _memo;
  Object? _memoKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await (widget.loader ?? fetchSalesAnalytics)(refresh: refresh);
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  (DateTime, DateTime) _dates(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (_period) {
      _Period.thisMonth => (DateTime(now.year, now.month), today),
      _Period.months3 => (DateTime(now.year, now.month - 2), today),
      _Period.months12 => last12Months(now),
      _Period.thisYear => (DateTime(now.year), today),
      _Period.custom => _range == null ? last12Months(now) : (_range!.start, _range!.end),
    };
  }

  String _iso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final (from, to) = _dates(now);
    final visitsAsync = ref.watch(visitsBetweenProvider((_iso(from), _iso(to.add(const Duration(days: 1))))));
    final allClients = ref.watch(allClientsProvider).value ?? const <Client>[];
    final names = <String, String>{for (final u in ref.watch(usersProvider).value ?? const []) u.id: u.name};
    final data = _data;
    final wide = MediaQuery.sizeOf(context).width >= 1100;

    final appBar = AppBar(
      title: Text(l10n.anDashboardTitle),
      actions: [
        if (data?.at != null)
          Center(child: Text(l10n.odooReadAt(timeAgo(context, data!.at!, now)), style: theme.textTheme.bodySmall)),
        IconButton(
          tooltip: l10n.anReadOdooAgain,
          onPressed: _loading ? null : () => _load(refresh: true),
          icon: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.sync),
        ),
      ],
    );
    if (data == null) {
      return Scaffold(
        appBar: appBar,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _loading
                ? Column(mainAxisSize: MainAxisSize.min, children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(l10n.anReadingOdoo, textAlign: TextAlign.center),
                  ])
                : Text(l10n.odooFailed(_error ?? ''), textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final visits = visitsAsync.value ?? const <Visit>[];
    // Worked out again only when an input changes, not on every redraw.
    final key = (data, allClients, visits, from, to, _company, _people, _region);
    final d = _memo != null && _memoKey == key
        ? _memo!
        : dashboardAnalytics(
            data: data,
            clients: [
              for (final c in allClients)
                AClient(
                  id: c.id,
                  name: c.name,
                  owner: c.assignedTo,
                  region: c.lat != null && c.lng != null ? SaudiRegion.of(c.lat!, c.lng!) : null,
                  lastVisitAt: c.lastVisitAt,
                ),
            ],
            visits: visits,
            from: from,
            to: to,
            now: now,
            company: _company,
            people: _people,
            region: _region,
          );
    _memo = d;
    _memoKey = key;
    final a = d.total;
    final owners = <String>{for (final c in allClients) c.assignedTo ?? ''}.toList()
      ..sort((x, y) => (names[x] ?? '~').compareTo(names[y] ?? '~'));
    String personName(String uid) => uid.isEmpty ? l10n.anNoSalesperson : (names[uid] ?? l10n.anUnknownPerson);

    final filters = Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
      for (final (p, label) in [
        (_Period.thisMonth, l10n.anThisMonth),
        (_Period.months3, l10n.anLast3Months),
        (_Period.months12, l10n.odooLast12Months),
        (_Period.thisYear, l10n.odooThisYear),
      ])
        ChoiceChip(label: Text(label), selected: _period == p, onSelected: (_) => setState(() => _period = p)),
      ChoiceChip(
        label: Text(_period == _Period.custom && _range != null
            ? '${dayText(context, _range!.start)} – ${dayText(context, _range!.end)}'
            : l10n.odooCustomDates),
        selected: _period == _Period.custom,
        onSelected: (_) async {
          final r = await showDateRangePicker(context: context, firstDate: DateTime(2015), lastDate: now, initialDateRange: _range);
          if (r != null) {
            setState(() {
              _period = _Period.custom;
              _range = r;
            });
          }
        },
      ),
      const SizedBox(width: 8),
      DropdownButton<int?>(
        value: _company,
        isDense: true,
        items: [
          DropdownMenuItem(value: null, child: Text('${l10n.odooCompany}: ${l10n.all}')),
          for (final e in odooCompanyNames.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) => setState(() => _company = v),
      ),
      const SizedBox(width: 8),
      for (final r in SaudiRegion.values)
        FilterChip(
          label: Text(r.label(l10n)),
          selected: _region == r,
          onSelected: (on) => setState(() => _region = on ? r : null),
        ),
      ActionChip(
        avatar: const Icon(Icons.person_outline, size: 18),
        label: Text(_people.isEmpty
            ? '${l10n.salesperson}: ${l10n.all}'
            : _people.length == 1
                ? personName(_people.first)
                : l10n.anPeoplePicked(_people.length)),
        onPressed: () async {
          final picked = await _pickPeople(context, owners, _people, personName);
          if (picked != null) setState(() => _people = picked);
        },
      ),
      if (_people.isNotEmpty || _region != null || _company != null)
        TextButton(
          onPressed: () => setState(() {
            _people = {};
            _region = null;
            _company = null;
          }),
          child: Text(l10n.clearFilters),
        ),
    ]);

    final note = Text(
      [
        '${dayText(context, a.from)} – ${dayText(context, a.to)}',
        l10n.anDashboardNote(productiveVisitDays),
        if (_people.isNotEmpty || _region != null) l10n.anUnlinkedLeftOut,
        if (_people.isEmpty && _region == null && d.unlinkedSales > 0) l10n.anUnlinkedIncluded(money(context, d.unlinkedSales)),
      ].join(' · '),
      style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary),
    );

    Widget extraTile(IconData icon, String label, String value) => Container(
          width: 168,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 16, color: inkSecondary),
              const SizedBox(width: 6),
              Expanded(child: Text(label, style: theme.textTheme.bodySmall, maxLines: 2)),
            ]),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ]),
        );

    final topSold = AnalyticsCard(
      title: l10n.anTopSold,
      trailing: SegmentedButton<ShareView>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: [
          ButtonSegment(value: ShareView.products, label: Text(l10n.anProducts)),
          ButtonSegment(value: ShareView.decors, label: Text(l10n.odooDecor)),
          ButtonSegment(value: ShareView.colors, label: Text(l10n.anColours)),
        ],
        selected: {_share},
        onSelectionChanged: (s) => setState(() => _share = s.first),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (d.productsFrom != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l10n.anProductsFrom(dayText(context, d.productsFrom)),
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange.shade800)),
          ),
        AnalyticsShareList(
          rows: switch (_share) {
            ShareView.products => a.products,
            ShareView.decors => a.decors,
            ShareView.colors => a.colors,
          },
          total: a.products.fold(0.0, (s, r) => s + r.amount),
        ),
      ]),
    );

    void openClient(String id) => context.push('/clients/$id/odoo');
    final lists = [
      _FlagCard(
        title: l10n.anLateTitle(d.late.length),
        help: l10n.anLateHelp,
        color: Colors.red.shade700,
        rows: [
          for (final f in d.late)
            _FlagRow(f.client.name, l10n.anLateLine(f.gapDays!.round(), f.daysSinceOrder!, money(context, f.yearSales)),
                f.client.owner, () => openClient(f.client.id)),
        ],
        personName: personName,
      ),
      _FlagCard(
        title: l10n.anVisitedNotBuyingTitle(d.visitedNotBuying.length),
        help: l10n.anVisitedNotBuyingHelp(visitedNotBuyingMin),
        color: Colors.orange.shade800,
        rows: [
          for (final f in d.visitedNotBuying)
            _FlagRow(f.client.name, l10n.anVisitsN(f.visits), f.client.owner, () => openClient(f.client.id)),
        ],
        personName: personName,
      ),
      _FlagCard(
        title: l10n.anBuyingNotVisitedTitle(d.buyingNotVisited.length),
        help: l10n.anBuyingNotVisitedHelp(notVisitedDays),
        color: seriesBlue,
        rows: [
          for (final f in d.buyingNotVisited)
            _FlagRow(
                f.client.name,
                [
                  money(context, f.sales),
                  f.client.lastVisitAt == null
                      ? l10n.anNeverVisited
                      : l10n.anLastVisit(dayText(context, f.client.lastVisitAt)),
                ].join(' · '),
                f.client.owner,
                () => openClient(f.client.id)),
        ],
        personName: personName,
      ),
      _FlagCard(
        title: l10n.anOpenQuotesTitle(d.openQuotes.length),
        help: l10n.anOpenQuotesHelp,
        color: const Color(0xFF6A8E2E),
        rows: [
          for (final q in d.openQuotes)
            _FlagRow(
              q.name.isEmpty ? '–' : q.name,
              '${money(context, q.order.untaxed)} · ${l10n.anDaysOld(q.ageDays)}',
              q.order.clientId == null ? null : allClients.where((c) => c.id == q.order.clientId).firstOrNull?.assignedTo,
              q.order.clientId == null ? null : () => openClient(q.order.clientId!),
            ),
        ],
        personName: personName,
      ),
    ];

    Widget pair(Widget x, Widget y) => wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: x),
            const SizedBox(width: 12),
            Expanded(child: y),
          ])
        : Column(children: [x, const SizedBox(height: 12), y]);

    final sections = <Widget>[
      filters,
      if (visitsAsync.isLoading) const LinearProgressIndicator(),
      note,
      AnalyticsKpis(a: a, extra: [
        extraTile(Icons.storefront_outlined, l10n.anBuyingClients, '${d.buyingClients} / ${d.scopeClients}'),
        extraTile(Icons.how_to_reg_outlined, l10n.anVisitedClients, '${d.visitedClients} / ${d.scopeClients}'),
      ]),
      AnalyticsCard(title: l10n.anMonthly, child: AnalyticsMonthlyCharts(a: a)),
      AnalyticsCard(
        title: l10n.anBySalesperson,
        child: _PeopleTable(
          people: d.people,
          name: personName,
          onTap: (uid) => setState(() => _people = {uid}),
        ),
      ),
      pair(
        AnalyticsCard(title: l10n.anByRegion, child: _Regions(regions: d.regions)),
        AnalyticsCard(title: l10n.anFunnel, child: AnalyticsFunnel(a: a)),
      ),
      pair(lists[0], lists[1]),
      pair(lists[2], lists[3]),
      topSold,
    ];

    return Scaffold(
      appBar: appBar,
      body: ListView(
        padding: EdgeInsets.fromLTRB(wide ? 32 : 12, 12, wide ? 32 : 12, 40),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l10n.odooFailed(_error!), style: TextStyle(color: theme.colorScheme.error)),
            ),
          for (final s in sections) Padding(padding: const EdgeInsets.only(bottom: 12), child: s),
        ],
      ),
    );
  }
}

Future<Set<String>?> _pickPeople(
  BuildContext context,
  List<String> owners,
  Set<String> current,
  String Function(String) name,
) {
  final picked = {...current};
  final l10n = AppLocalizations.of(context);
  return showDialog<Set<String>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.salesperson),
        content: SizedBox(
          width: 360,
          child: ListView(shrinkWrap: true, children: [
            for (final uid in owners)
              CheckboxListTile(
                dense: true,
                value: picked.contains(uid),
                title: Text(name(uid)),
                onChanged: (v) => setState(() => v == true ? picked.add(uid) : picked.remove(uid)),
              ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, <String>{}), child: Text(l10n.clearFilters)),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, picked), child: Text(MaterialLocalizations.of(context).okButtonLabel)),
        ],
      ),
    ),
  );
}

class _PeopleTable extends StatelessWidget {
  const _PeopleTable({required this.people, required this.name, required this.onTap});
  final List<PersonSales> people;
  final String Function(String) name;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    DataColumn col(String label, {bool numeric = true}) => DataColumn(
          numeric: numeric,
          label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 22,
          headingRowHeight: 44,
          dataRowMinHeight: 40,
          dataRowMaxHeight: 52,
          showCheckboxColumn: false,
          columns: [
            col(l10n.salesperson, numeric: false),
            col(l10n.odooSalesUntaxed),
            col(l10n.anOrders),
            col(l10n.anQuoteToOrder),
            col(l10n.anBuyingClients),
            col(l10n.anVisitsCalls),
            col(l10n.anProductiveVisits),
            col(l10n.anSalesPerVisit),
            col(l10n.anLateShort),
          ],
          rows: [
            for (final p in people)
              DataRow(
                onSelectChanged: (_) => onTap(p.uid),
                cells: [
                  DataCell(Text(name(p.uid), style: p.uid.isEmpty ? const TextStyle(color: inkSecondary) : null)),
                  DataCell(Text(money(context, p.sales))),
                  DataCell(Text('${p.orders}')),
                  DataCell(Text(pctText(context, p.quoteToOrder))),
                  DataCell(Text('${p.buying.length} / ${p.clients.length}')),
                  DataCell(Text('${p.visits} + ${p.calls}')),
                  DataCell(Text(pctText(context, p.productiveRate))),
                  DataCell(Text(p.salesPerVisit == null ? '–' : money(context, p.salesPerVisit!))),
                  DataCell(Text('${p.late}', style: p.late > 0 ? TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w700) : null)),
                ],
              ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      Text(l10n.anPeopleNote, style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary)),
    ]);
  }
}

class _Regions extends StatelessWidget {
  const _Regions({required this.regions});
  final List<RegionSales> regions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final top = regions.fold(0.0, (m, r) => r.sales > m ? r.sales : m);
    return Column(children: [
      for (final r in regions)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(r.region?.label(l10n) ?? l10n.anNoLocation, style: const TextStyle(fontWeight: FontWeight.w600))),
              Text(money(context, r.sales), style: const TextStyle(fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 3),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: top <= 0 ? 0 : r.sales / top,
                minHeight: 6,
                color: const Color(0xFF1E8E5A),
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.anRegionLine(r.orders, r.buying.length, r.clients.length, r.visits, r.calls),
              style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary),
            ),
          ]),
        ),
    ]);
  }
}

class _FlagRow {
  const _FlagRow(this.name, this.detail, this.owner, this.onTap);
  final String name, detail;
  final String? owner;
  final VoidCallback? onTap;
}

class _FlagCard extends StatefulWidget {
  const _FlagCard({required this.title, required this.help, required this.color, required this.rows, required this.personName});
  final String title, help;
  final Color color;
  final List<_FlagRow> rows;
  final String Function(String) personName;

  @override
  State<_FlagCard> createState() => _FlagCardState();
}

class _FlagCardState extends State<_FlagCard> {
  static const _first = 8;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = _all ? widget.rows : widget.rows.take(_first).toList();
    return AnalyticsCard(
      title: widget.title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.help, style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary)),
        const SizedBox(height: 6),
        if (widget.rows.isEmpty) Text(l10n.anNothingHere, style: theme.textTheme.bodyMedium),
        for (final r in shown)
          InkWell(
            onTap: r.onTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(children: [
                Container(width: 4, height: 34, color: widget.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      [r.detail, if (r.owner != null) widget.personName(r.owner!)].join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ]),
                ),
                if (r.onTap != null) const Icon(Icons.chevron_right, size: 18, color: inkSecondary),
              ]),
            ),
          ),
        if (widget.rows.length > _first)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? l10n.anShowFewer : l10n.anShowAll(widget.rows.length)),
            ),
          ),
      ]),
    );
  }
}
