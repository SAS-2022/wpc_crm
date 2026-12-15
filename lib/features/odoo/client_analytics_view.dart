import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../home/stats_widgets.dart' show seriesBlue, inkSecondary;
import '../users/users_repository.dart';
import '../visits/call_chip.dart' show callColor;
import '../visits/visit.dart';
import '../visits/visits_repository.dart';
import 'client_analytics.dart';
import 'odoo_client_data.dart';
import 'odoo_client_screen.dart' show money, dayText, qtyText;

// Analytics tab of the Odoo client page (2026-12-13, developer only):
// quotations / orders against visits and calls, productive visits, ordering
// rhythm vs visit rhythm, top products / decors / colours, hints.

const _salesColor = Color(0xFF1E8E5A);
const _quotedColor = Color(0xFFA8D5BA);

enum _AnPeriod { months12, thisYear, all, custom }

enum ShareView { products, decors, colors }

class ClientAnalyticsTab extends ConsumerStatefulWidget {
  const ClientAnalyticsTab({super.key, required this.clientId, required this.orders});
  final String clientId;
  final List<OdooOrder> orders;

  @override
  ConsumerState<ClientAnalyticsTab> createState() => _ClientAnalyticsTabState();
}

class _ClientAnalyticsTabState extends ConsumerState<ClientAnalyticsTab> {
  _AnPeriod _period = _AnPeriod.months12;
  DateTimeRange? _range;
  String? _company;
  ShareView _share = ShareView.products;

  (DateTime, DateTime) _dates(List<Visit> visits, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    switch (_period) {
      case _AnPeriod.months12:
        return last12Months(now);
      case _AnPeriod.thisYear:
        return (DateTime(now.year), today);
      case _AnPeriod.custom:
        final r = _range;
        if (r != null) return (r.start, r.end);
        return last12Months(now);
      case _AnPeriod.all:
        var first = today;
        for (final o in widget.orders) {
          if (o.date != null && o.date!.isBefore(first)) first = o.date!;
        }
        for (final v in visits) {
          if (v.checkedInAt != null && v.checkedInAt!.isBefore(first)) first = v.checkedInAt!;
        }
        return (DateTime(first.year, first.month), today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final visitsAsync = ref.watch(clientVisitsProvider(widget.clientId));
    final visits = visitsAsync.value ?? const <Visit>[];
    final users = <String, String>{for (final u in ref.watch(usersProvider).value ?? const []) u.id: u.name};
    final now = DateTime.now();
    final (from, to) = _dates(visits, now);
    final a = clientAnalytics(orders: widget.orders, visits: visits, from: from, to: to, now: now, company: _company);
    final companies = <String>{for (final o in widget.orders) if (o.company.isNotEmpty) o.company}.toList()..sort();
    final wide = MediaQuery.sizeOf(context).width >= 900;

    final controls = Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
      for (final (p, label) in [
        (_AnPeriod.months12, l10n.odooLast12Months),
        (_AnPeriod.thisYear, l10n.odooThisYear),
        (_AnPeriod.all, l10n.all),
      ])
        ChoiceChip(label: Text(label), selected: _period == p, onSelected: (_) => setState(() => _period = p)),
      ChoiceChip(
        label: Text(_period == _AnPeriod.custom && _range != null
            ? '${dayText(context, _range!.start)} – ${dayText(context, _range!.end)}'
            : l10n.odooCustomDates),
        selected: _period == _AnPeriod.custom,
        onSelected: (_) async {
          final r = await showDateRangePicker(
            context: context,
            firstDate: DateTime(2015),
            lastDate: now,
            initialDateRange: _range,
          );
          if (r != null) {
            setState(() {
              _period = _AnPeriod.custom;
              _range = r;
            });
          }
        },
      ),
      if (companies.length > 1)
        DropdownButton<String?>(
          value: _company,
          isDense: true,
          items: [
            DropdownMenuItem(value: null, child: Text('${l10n.odooCompany}: ${l10n.all}')),
            for (final c in companies) DropdownMenuItem(value: c, child: Text(c)),
          ],
          onChanged: (v) => setState(() => _company = v),
        ),
    ]);

    final sections = <Widget>[
      AnalyticsKpis(a: a),
      _Hints(a: a),
      AnalyticsCard(
        title: l10n.anMonthly,
        child: AnalyticsMonthlyCharts(a: a),
      ),
      AnalyticsCard(title: l10n.anFunnel, child: AnalyticsFunnel(a: a)),
      AnalyticsCard(title: l10n.anRhythm, child: _Rhythm(a: a)),
      if (a.visitors.isNotEmpty) AnalyticsCard(title: l10n.anVisitors, child: _Visitors(a: a, names: users)),
      AnalyticsCard(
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
        child: AnalyticsShareList(
          rows: switch (_share) {
            ShareView.products => a.products,
            ShareView.decors => a.decors,
            ShareView.colors => a.colors,
          },
          total: a.sales,
        ),
      ),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(wide ? 32 : 12, 12, wide ? 32 : 12, 32),
      children: [
        controls,
        if (visitsAsync.isLoading && !visitsAsync.hasValue)
          const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
        const SizedBox(height: 4),
        Text(l10n.anPeriodNote('${dayText(context, a.from)} – ${dayText(context, a.to)}', productiveVisitDays),
            style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary)),
        const SizedBox(height: 12),
        for (final s in sections) Padding(padding: const EdgeInsets.only(bottom: 12), child: s),
      ],
    );
  }
}

// --- pieces -----------------------------------------------------------------

String pctText(BuildContext context, double? v) =>
    v == null ? '–' : NumberFormat.percentPattern(Localizations.localeOf(context).toString()).format(v);

String _days(AppLocalizations l10n, double? d) => d == null ? '–' : l10n.anDays(d.round());

class AnalyticsCard extends StatelessWidget {
  const AnalyticsCard({super.key, required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ]),
      ),
    );
  }
}

class AnalyticsKpis extends StatelessWidget {
  const AnalyticsKpis({super.key, required this.a, this.extra = const []});
  final ClientAnalytics a;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget tile(IconData icon, String label, String value, {String? sub, Color? color}) => Container(
          width: 168,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 16, color: color ?? inkSecondary),
              const SizedBox(width: 6),
              Expanded(child: Text(label, style: theme.textTheme.bodySmall, maxLines: 2)),
            ]),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: color)),
            ),
            if (sub != null) Text(sub, style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary)),
          ]),
        );
    return Wrap(spacing: 8, runSpacing: 8, children: [
      tile(Icons.payments_outlined, l10n.odooSalesUntaxed, money(context, a.sales), color: _salesColor),
      tile(Icons.receipt_long_outlined, l10n.anOrders, '${a.orders}', sub: l10n.anQuotesValue(a.quotes, money(context, a.quotedValue))),
      tile(Icons.trending_up, l10n.anQuoteToOrder, pctText(context, a.quoteToOrder)),
      tile(Icons.place_outlined, l10n.anVisitsCalls, '${a.visits} + ${a.calls}', color: seriesBlue),
      tile(Icons.bolt_outlined, l10n.anProductiveVisits, pctText(context, a.productiveRate),
          sub: l10n.anOfVisits(a.productiveVisits, a.visits)),
      tile(Icons.calculate_outlined, l10n.anSalesPerVisit, a.salesPerVisit == null ? '–' : money(context, a.salesPerVisit!)),
      ...extra,
    ]);
  }
}

class _Hints extends StatelessWidget {
  const _Hints({required this.a});
  final ClientAnalytics a;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hints = <(IconData, Color, String)>[
      if (a.lateToOrder)
        (Icons.schedule, Colors.red.shade700, l10n.anHintLate(a.orderGapDays!.round(), a.daysSinceLastOrder!)),
      if (a.visitGapDays != null && a.orderGapDays != null && a.visitGapDays! > a.orderGapDays! * 1.5)
        (Icons.directions_car_outlined, Colors.orange.shade800,
            l10n.anHintVisitLess(a.visitGapDays!.round(), a.orderGapDays!.round())),
      if (a.visits >= 5 && (a.productiveRate ?? 0) < 0.2)
        (Icons.help_outline, Colors.orange.shade800, l10n.anHintLowProductive(a.visits)),
      if (a.visits == 0 && a.orders > 0) (Icons.info_outline, seriesBlue, l10n.anHintNoVisits(a.orders)),
      if (a.openQuotes > 0) (Icons.request_quote_outlined, seriesBlue, l10n.anHintOpenQuotes(a.openQuotes)),
    ];
    if (hints.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (icon, color, text) in hints)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(child: Text(text)),
              ]),
            ),
        ]),
      ),
    );
  }
}

class AnalyticsLegend extends StatelessWidget {
  const AnalyticsLegend(this.items, {super.key});
  final List<(Color, String)> items;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 14, runSpacing: 4, children: [
        for (final (c, label) in items)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ]),
      ]);
}

class AnalyticsMonthlyCharts extends StatelessWidget {
  const AnalyticsMonthlyCharts({super.key, required this.a});
  final ClientAnalytics a;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final months = a.months;
    if (months.isEmpty) return const SizedBox.shrink();
    final compact = NumberFormat.compact(locale: locale);
    final step = math.max(1, (months.length / 12).ceil());
    const left = 44.0;

    FlTitlesData titles(String Function(double) leftLabel) => FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: left,
              getTitlesWidget: (v, meta) => v == meta.max
                  ? const SizedBox.shrink()
                  : Text(leftLabel(v), style: const TextStyle(fontSize: 11, color: inkSecondary)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                if (i < 0 || i >= months.length || i % step != 0) return const SizedBox.shrink();
                final m = months[i].month;
                final label = months.length > 12 || m.month == 1
                    ? DateFormat('MMM yy', locale).format(m)
                    : DateFormat.MMM(locale).format(m);
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(label, style: const TextStyle(fontSize: 10, color: inkSecondary)),
                );
              },
            ),
          ),
        );

    final grid = FlGridData(
      drawVerticalLine: false,
      getDrawingHorizontalLine: (_) => FlLine(color: Theme.of(context).colorScheme.outlineVariant, strokeWidth: 1),
    );
    final bw = math.max(3.0, math.min(12.0, 220 / months.length));
    final tooltipBg = Theme.of(context).colorScheme.inverseSurface;
    final tooltipText = TextStyle(color: Theme.of(context).colorScheme.onInverseSurface, fontSize: 12);
    String monthName(int i) => DateFormat.yMMM(locale).format(months[i].month);

    final maxMoney = months.fold(0.0, (m, x) => math.max(m, math.max(x.sales, x.quoted)));
    final maxCount = months.fold(0, (m, x) => math.max(m, math.max(x.visits, x.calls)));

    final money = BarChart(BarChartData(
      maxY: maxMoney <= 0 ? 1 : maxMoney * 1.1,
      gridData: grid,
      borderData: FlBorderData(show: false),
      titlesData: titles((v) => compact.format(v)),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (_) => tooltipBg,
          fitInsideHorizontally: true,
          getTooltipItem: (g, _, rod, ri) => BarTooltipItem(
            '${monthName(g.x)}\n${ri == 0 ? l10n.anQuoted(months[g.x].quotes) : l10n.anSold(months[g.x].orders)}: '
            '${NumberFormat('#,##0', locale).format(rod.toY)} SAR',
            tooltipText,
          ),
        ),
      ),
      barGroups: [
        for (var i = 0; i < months.length; i++)
          BarChartGroupData(x: i, barsSpace: 2, barRods: [
            BarChartRodData(toY: months[i].quoted, color: _quotedColor, width: bw, borderRadius: BorderRadius.circular(2)),
            BarChartRodData(toY: months[i].sales, color: _salesColor, width: bw, borderRadius: BorderRadius.circular(2)),
          ]),
      ],
    ));

    final counts = BarChart(BarChartData(
      maxY: math.max(4, maxCount * 1.2).toDouble(),
      gridData: grid,
      borderData: FlBorderData(show: false),
      titlesData: titles((v) => v == v.roundToDouble() ? v.toInt().toString() : ''),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (_) => tooltipBg,
          fitInsideHorizontally: true,
          getTooltipItem: (g, _, rod, ri) => BarTooltipItem(
            '${monthName(g.x)}\n${ri == 0 ? l10n.anVisitsN(rod.toY.toInt()) : l10n.anCallsN(rod.toY.toInt())}',
            tooltipText,
          ),
        ),
      ),
      barGroups: [
        for (var i = 0; i < months.length; i++)
          BarChartGroupData(x: i, barsSpace: 2, barRods: [
            BarChartRodData(toY: months[i].visits.toDouble(), color: seriesBlue, width: bw, borderRadius: BorderRadius.circular(2)),
            BarChartRodData(toY: months[i].calls.toDouble(), color: callColor, width: bw, borderRadius: BorderRadius.circular(2)),
          ]),
      ],
    ));

    return LayoutBuilder(builder: (context, c) {
      final width = math.max(c.maxWidth, months.length * 26.0);
      Widget scroll(Widget chart, double h) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true, // newest months in view first
            child: SizedBox(width: width, height: h, child: chart),
          );
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AnalyticsLegend([(_quotedColor, l10n.anLegendQuoted), (_salesColor, l10n.anLegendSold)]),
        const SizedBox(height: 8),
        scroll(money, 200),
        const SizedBox(height: 16),
        AnalyticsLegend([(seriesBlue, l10n.anLegendVisits), (callColor, l10n.anLegendCalls)]),
        const SizedBox(height: 8),
        scroll(counts, 140),
      ]);
    });
  }
}

class AnalyticsFunnel extends StatelessWidget {
  const AnalyticsFunnel({super.key, required this.a});
  final ClientAnalytics a;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rows = [
      (l10n.anLegendVisits, a.visits, seriesBlue),
      (l10n.anProductiveVisits, a.productiveVisits, seriesBlue.withValues(alpha: 0.6)),
      (l10n.anQuotations, a.quotes, _quotedColor),
      (l10n.anOrders, a.orders, _salesColor),
    ];
    final top = rows.fold(1, (m, r) => math.max(m, r.$2));
    return Column(children: [
      for (final (label, n, color) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            SizedBox(width: 150, child: Text(label, style: theme.textTheme.bodyMedium)),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    height: 22,
                    width: math.max(4, c.maxWidth * n / top),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            ),
            SizedBox(width: 48, child: Text('$n', textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
        ),
      const SizedBox(height: 4),
      Text(
        [
          if (a.cancelled > 0) l10n.anCancelled(a.cancelled),
          if (a.openQuotes > 0) l10n.anOpenQuotes(a.openQuotes),
          if (a.visitsPerOrder != null) l10n.anVisitsPerOrder(NumberFormat('0.#').format(a.visitsPerOrder)),
        ].join(' · '),
        style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary),
      ),
    ]);
  }
}

class _Rhythm extends StatelessWidget {
  const _Rhythm({required this.a});
  final ClientAnalytics a;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final order = a.orderGapDays, visit = a.visitGapDays;
    final top = math.max(1.0, math.max(order ?? 0, visit ?? 0));
    Widget bar(String label, double? days, Color color) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            SizedBox(width: 150, child: Text(label)),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    height: 18,
                    width: days == null ? 0 : math.max(4, c.maxWidth * days / top),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            ),
            SizedBox(width: 80, child: Text(_days(l10n, days), textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      bar(l10n.anOrdersEvery, order, _salesColor),
      bar(l10n.anVisitedEvery, visit, seriesBlue),
      const SizedBox(height: 6),
      Wrap(spacing: 16, runSpacing: 4, children: [
        Text(l10n.anVisitToOrder(_days(l10n, a.daysVisitToOrder)), style: theme.textTheme.bodySmall),
        if (a.lastOrder != null)
          Text(l10n.anLastOrderAgo(dayText(context, a.lastOrder), a.daysSinceLastOrder!),
              style: theme.textTheme.bodySmall?.copyWith(
                  color: a.lateToOrder ? Colors.red.shade700 : null, fontWeight: a.lateToOrder ? FontWeight.w700 : null)),
      ]),
      const SizedBox(height: 4),
      Text(l10n.anRhythmNote, style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary)),
    ]);
  }
}

class _Visitors extends StatelessWidget {
  const _Visitors({required this.a, required this.names});
  final ClientAnalytics a;
  final Map<String, String> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(children: [
      for (final v in a.visitors)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text(names[v.uid] ?? l10n.anUnknownPerson, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            Flexible(flex: 2, child: Text(l10n.anVisitorLine(v.visits, v.productive, pctText(context, v.visits == 0 ? null : v.productive / v.visits)), textAlign: TextAlign.end)),
          ]),
        ),
    ]);
  }
}

class AnalyticsShareList extends StatelessWidget {
  const AnalyticsShareList({super.key, required this.rows, required this.total});
  final List<ShareRow> rows;
  final double total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (rows.isEmpty) return Text(l10n.odooNoSales);
    final shown = rows.take(10).toList();
    return Column(children: [
      for (final r in shown)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(r.label.isEmpty ? '–' : r.label, maxLines: 2, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Text(money(context, r.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(width: 64, child: _Change(r.change)),
            ]),
            const SizedBox(height: 3),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: total <= 0 ? 0 : r.amount / total,
                minHeight: 5,
                color: _salesColor,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              [
                pctText(context, total <= 0 ? null : r.amount / total),
                for (final e in r.qtyByUom.entries) '${qtyText(context, e.value)} ${e.key}',
                if (r.orders.isNotEmpty) l10n.odooOrdersCount(r.orders.length),
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary),
            ),
          ]),
        ),
      if (rows.length > shown.length)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(l10n.anMoreRows(rows.length - shown.length), style: theme.textTheme.bodySmall),
        ),
      const SizedBox(height: 4),
      Text(l10n.anChangeNote, style: theme.textTheme.bodySmall?.copyWith(color: inkSecondary)),
    ]);
  }
}

class _Change extends StatelessWidget {
  const _Change(this.change);
  final double? change;

  @override
  Widget build(BuildContext context) {
    final c = change;
    if (c == null) {
      return Text(AppLocalizations.of(context).anNew,
          textAlign: TextAlign.end, style: const TextStyle(fontSize: 12, color: inkSecondary));
    }
    final up = c >= 0;
    final color = up ? _salesColor : Colors.red.shade700;
    return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
      Icon(up ? Icons.arrow_upward : Icons.arrow_downward, size: 13, color: color),
      Flexible(
        child: Text(
          NumberFormat.percentPattern(Localizations.localeOf(context).toString()).format(c.abs()),
          style: TextStyle(fontSize: 12, color: color),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ]);
  }
}
