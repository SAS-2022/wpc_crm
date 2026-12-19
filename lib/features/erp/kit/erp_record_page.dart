import 'package:flutter/material.dart';

import 'erp_format.dart';
import 'erp_spec.dart';
import '../../history/change_log_pane.dart';

/// A stage in a record's status bar (like Odoo's: Quotation → Sent → Order).
class ErpStage {
  const ErpStage(this.id, this.label);
  final String id, label;
}

class ErpRecordTab {
  const ErpRecordTab(this.label, this.child);
  final String label;
  final Widget child;
}

/// One label / value line on a Details tab.
class ErpField {
  const ErpField(this.label, this.value, {this.tone});
  final String label, value;
  final ErpTone? tone;
}

/// One ERP record: number + party + amount, stage bar, status pills, summary
/// tiles, actions, then tabs (Lines · Details · …).
class ErpRecordPage extends StatelessWidget {
  const ErpRecordPage({
    super.key,
    required this.number,
    this.party = '',
    this.amount = '',
    this.stages = const [],
    this.stage,
    this.statuses = const [],
    this.tiles = const [],
    this.actions = const [],
    required this.tabs,
    this.logPath,
  });

  final String number, party, amount;
  final List<ErpStage> stages;

  /// Current stage id; a value not in [stages] (e.g. cancelled) greys the bar.
  final String? stage;
  final List<ErpStatus> statuses;
  final List<ErpTile> tiles;
  final List<Widget> actions;
  final List<ErpRecordTab> tabs;

  /// The record's change log (`<collection>/<id>`, 2026-12-19): a history
  /// button in the app bar and a closable right pane; null = none.
  final String? logPath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(number, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              if (party.isNotEmpty) Text(party, style: theme.textTheme.bodyMedium),
            ]),
          ),
          if (amount.isNotEmpty) Text(amount, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        ]),
        if (stages.isNotEmpty) ...[const SizedBox(height: 10), ErpStageBar(stages: stages, current: stage)],
        if (statuses.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 4, runSpacing: 4, children: [for (final s in statuses) ErpPill(s)]),
        ],
        if (tiles.isNotEmpty) ...[const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 8, children: tiles)],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
        ],
      ]),
    );
    final log = logPath;
    return WithChangeLog(
      path: log,
      child: DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(number, overflow: TextOverflow.ellipsis),
          actions: [if (log != null) ChangeLogButton(path: log)],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(child: header),
            if (tabs.length > 1)
              SliverToBoxAdapter(
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [for (final t in tabs) Tab(text: t.label)],
                ),
              ),
          ],
          body: tabs.length > 1 ? TabBarView(children: [for (final t in tabs) t.child]) : tabs.first.child,
        ),
      ),
      ),
    );
  }
}

/// Odoo-like stage bar: past and current stages filled, later ones outlined;
/// a current stage outside the list (cancelled) leaves all outlined.
class ErpStageBar extends StatelessWidget {
  const ErpStageBar({super.key, required this.stages, this.current});
  final List<ErpStage> stages;
  final String? current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final at = stages.indexWhere((s) => s.id == current);
    return Wrap(spacing: 4, runSpacing: 4, children: [
      for (final (i, s) in stages.indexed)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: i == at ? scheme.primary : (i < at ? scheme.primaryContainer : null),
            border: Border.all(color: i <= at ? scheme.primary : scheme.outlineVariant),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            s.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: i == at ? FontWeight.w700 : null,
              color: i == at ? scheme.onPrimary : (i < at ? scheme.onPrimaryContainer : scheme.onSurfaceVariant),
            ),
          ),
        ),
    ]);
  }
}

/// A Details tab: label / value lines.
class ErpFieldList extends StatelessWidget {
  const ErpFieldList(this.fields, {super.key});
  final List<ErpField> fields;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final f in fields)
        if (f.value.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 170, child: Text(f.label, style: theme.textTheme.bodySmall)),
              Expanded(child: Text(f.value, style: TextStyle(color: erpToneColor(context, f.tone)))),
            ]),
          ),
    ]);
  }
}
