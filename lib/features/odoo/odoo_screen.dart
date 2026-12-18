import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/search_text.dart';
import '../../core/time_ago.dart';
import '../../l10n/app_localizations.dart';
import 'odoo_match.dart';
import 'odoo_test_client.dart';

/// Odoo page (2026-12-13, developer only, read only): how many Odoo contacts
/// match CRM clients by Name → Tax ID → CR → phone, and the lists.
class OdooScreen extends StatefulWidget {
  const OdooScreen({super.key});

  @override
  State<OdooScreen> createState() => _OdooScreenState();
}

enum _List { matched, several, odooOnly, crmOnly }

class _OdooScreenState extends State<OdooScreen> {
  OdooMatchReport? _report;
  bool _loading = true;
  bool _checking = false;
  String? _error;
  _List _list = _List.matched;
  String _query = '';
  String? _step; // matched list: deciding step, or 'differs'
  static const _maxRows = 300;

  @override
  void initState() {
    super.initState();
    _load(refresh: false);
  }

  Future<void> _load({required bool refresh}) async {
    setState(() {
      refresh ? _checking = true : _loading = true;
      _error = null;
    });
    try {
      final r = await fetchOdooMatchReport(refresh: refresh);
      if (mounted) setState(() => _report = r);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _checking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = _report;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.odooPage),
        actions: [
          IconButton(
            tooltip: l10n.odooAnalyticsTile,
            onPressed: () => context.push('/odoo/analytics'),
            icon: const Icon(Icons.insights),
          ),
          if (r != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: TextButton.icon(
                onPressed: _checking ? null : () => _load(refresh: true),
                icon: _checking
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.sync),
                label: Text(l10n.odooCheckNow),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: r == null ? _empty(l10n) : _body(context, l10n, r),
              ),
            ),
    );
  }

  Widget _empty(AppLocalizations l10n) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (_error != null) _errorCard(l10n),
          Text(l10n.odooNoReport, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(l10n.odooMatchRules, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 16),
          Center(
            child: FilledButton.icon(
              onPressed: _checking ? null : () => _load(refresh: true),
              icon: _checking
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.sync),
              label: Text(_checking ? l10n.odooChecking : l10n.odooCheckNow),
            ),
          ),
        ],
      );

  Widget _errorCard(AppLocalizations l10n) => Card(
        color: Colors.red.shade50,
        child: Padding(padding: const EdgeInsets.all(12), child: Text(l10n.odooFailed(_error!))),
      );

  Widget _body(BuildContext context, AppLocalizations l10n, OdooMatchReport r) {
    final locale = Localizations.localeOf(context).toString();
    final rows = _rowsFor(r);
    final shown = rows.take(_maxRows).toList();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          sliver: SliverList.list(children: [
            if (_error != null) _errorCard(l10n),
            if (_checking) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l10n.odooChecking)),
            Text(
              [
                if (r.at != null) l10n.odooLastChecked(DateFormat.yMMMd(locale).add_jm().format(r.at!)),
                l10n.odooReadOnlyNote,
              ].join(' · '),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(l10n.odooMatchRules, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 12, children: [
              _OdooCard(r: r),
              _CrmCard(r: r),
            ]),
            const SizedBox(height: 12),
            _LinksCard(report: r, onSaved: () => _load(refresh: false)),
            const SizedBox(height: 8),
            const _WebhookCard(),
            const OdooTestSyncSwitchCard(),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (l, label) in [
                (_List.matched, l10n.odooTabMatched(r.odooCount('matched'))),
                (_List.several, l10n.odooTabSeveral(r.odooCount('several'))),
                (_List.odooOnly, l10n.odooTabOdooOnly(r.odooCount('unmatched'))),
                (_List.crmOnly, l10n.odooTabCrmOnly(r.crmCount('unmatched'))),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _list == l,
                  onSelected: (_) => setState(() {
                    _list = l;
                    _step = null;
                  }),
                ),
            ]),
            if (_list == _List.matched) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final (key, label) in [
                  (null, l10n.all),
                  ('name', l10n.odooStepName),
                  ('vat', l10n.odooStepVat),
                  ('cr', l10n.odooStepCr),
                  ('phone', l10n.odooStepPhone),
                  ('differs', l10n.odooFilterDifferences),
                ])
                  FilterChip(
                    label: Text(label),
                    selected: _step == key,
                    onSelected: (_) => setState(() => _step = key),
                  ),
              ]),
            ],
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.odooSearch,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
            if (rows.length > shown.length)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.odooShowingFirst(shown.length, rows.length), style: Theme.of(context).textTheme.bodySmall),
              ),
            const SizedBox(height: 4),
          ]),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 24),
          sliver: SliverList.separated(
            itemCount: shown.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => _row(context, l10n, shown[i]),
          ),
        ),
      ],
    );
  }

  List<Map<String, Object?>> _rowsFor(OdooMatchReport r) {
    final all = switch (_list) {
      _List.matched => r.matched,
      _List.several => r.several,
      _List.odooOnly => r.unmatchedOdoo,
      _List.crmOnly => r.unmatchedCrm,
    };
    bool stepOk(Map<String, Object?> row) {
      if (_step == null) return true;
      if (_step == 'differs') return (row['differs'] as List? ?? const []).isNotEmpty;
      final via = row['via'] as List? ?? const [];
      return via.isNotEmpty && via.last == _step;
    }

    bool queryOk(Map<String, Object?> row) {
      if (_query.isEmpty) return true;
      final text = [row['name'], row['clientName'], row['vat'], row['cr'], row['phone'], row['salesperson']]
          .whereType<String>()
          .join(' ');
      final d = searchDigits(_query);
      return searchHas(text, _query) || (d.length >= 4 && searchDigits(text).contains(d));
    }

    return [for (final row in all) if (stepOk(row) && queryOk(row)) row];
  }

  Widget _row(BuildContext context, AppLocalizations l10n, Map<String, Object?> row) {
    String s(String k) => (row[k] as String?) ?? '';
    final ids = [
      if (s('vat').isNotEmpty) '${l10n.odooStepVat} ${s('vat')}',
      if (s('cr').isNotEmpty) '${l10n.odooStepCr} ${s('cr')}',
      if (s('phone').isNotEmpty) s('phone'),
    ].join(' · ');
    final small = Theme.of(context).textTheme.bodySmall;
    String stepLabel(Object? step) => switch (step) {
          'name' => l10n.odooStepName,
          'vat' => l10n.odooStepVat,
          'cr' => l10n.odooStepCr,
          _ => l10n.odooStepPhone,
        };

    switch (_list) {
      case _List.matched:
        final via = (row['via'] as List? ?? const []).map(stepLabel).join(' → ');
        final differs = (row['differs'] as List? ?? const []).map(stepLabel).toList();
        final shared = (row['sharedWith'] as num?)?.toInt() ?? 0;
        return ListTile(
          dense: true,
          title: Text(s('name')),
          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('→ ${s('clientName')}', style: const TextStyle(fontWeight: FontWeight.w600)),
            Text([l10n.odooMatchedBy(via), if (ids.isNotEmpty) ids].join(' · '), style: small),
            if (differs.isNotEmpty)
              Text(l10n.odooDiffers(differs.join(', ')), style: small?.copyWith(color: Colors.orange.shade800)),
            if (shared > 0) Text(l10n.odooSharedWith(shared), style: small?.copyWith(color: Colors.blueGrey)),
          ]),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/clients/${s('clientId')}'),
        );
      case _List.several:
        final cands = (row['candidates'] as List? ?? const [])
            .whereType<Map>()
            .map((c) => (id: '${c['clientId']}', name: '${c['name']}'))
            .toList();
        final count = (row['candidateCount'] as num?)?.toInt() ?? cands.length;
        return ExpansionTile(
          dense: true,
          title: Text(s('name')),
          subtitle: Text(
            [
              l10n.odooPossible(count),
              if ((row['via'] as List? ?? const []).isNotEmpty)
                l10n.odooMatchedBy((row['via'] as List).map(stepLabel).join(' → ')),
              if (ids.isNotEmpty) ids,
            ].join(' · '),
            style: small,
          ),
          children: [
            for (final c in cands)
              ListTile(
                dense: true,
                contentPadding: const EdgeInsetsDirectional.only(start: 32, end: 16),
                title: Text(c.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/clients/${c.id}'),
              ),
          ],
        );
      case _List.odooOnly:
        return ListTile(
          dense: true,
          title: Text(s('name')),
          subtitle: Text(
            [
              if (ids.isNotEmpty) ids,
              if (s('salesperson').isNotEmpty) s('salesperson'),
              if (s('company').isNotEmpty) s('company'),
              if (row['customer'] != true) l10n.odooNotCustomer,
            ].join(' · '),
            style: small,
          ),
        );
      case _List.crmOnly:
        return ListTile(
          dense: true,
          title: Text(s('name')),
          subtitle: Text(
            [
              if (ids.isNotEmpty) ids,
              s('source') == 'manual' ? l10n.odooSourceManual : l10n.odooSourceImport,
              if (row['hidden'] == true) l10n.odooHidden,
            ].join(' · '),
            style: small,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/clients/${s('clientId')}'),
        );
    }
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.color, this.indent = false});
  final String label;
  final int value;
  final Color? color;
  final bool indent;

  @override
  Widget build(BuildContext context) {
    final style = indent ? Theme.of(context).textTheme.bodySmall : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent ? 16 : 0, top: 2, bottom: 2),
      child: Row(children: [
        Expanded(child: Text(label, style: style)),
        Text(NumberFormat.decimalPattern().format(value),
            style: style?.copyWith(fontWeight: indent ? null : FontWeight.w700, color: color)),
      ]),
    );
  }
}

class _OdooCard extends StatelessWidget {
  const _OdooCard({required this.r});
  final OdooMatchReport r;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: 380,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.odooContacts, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _Stat(l10n.odooCompared(r.odooCount('total')), r.odooCount('included')),
            _Stat(l10n.odooMatched, r.odooCount('matched'), color: Colors.green.shade700),
            _Stat(l10n.odooStepName, r.via('name'), indent: true),
            _Stat(l10n.odooStepVat, r.via('vat'), indent: true),
            _Stat(l10n.odooStepCr, r.via('cr'), indent: true),
            _Stat(l10n.odooStepPhone, r.via('phone'), indent: true),
            _Stat(l10n.odooFilterDifferences, r.odooCount('matchedWithDifferences'), indent: true, color: Colors.orange.shade800),
            _Stat(l10n.odooSeveral, r.odooCount('several'), color: Colors.orange.shade800),
            _Stat(l10n.odooNotMatched, r.odooCount('unmatched'), color: Colors.red.shade700),
            _Stat(l10n.odooCustomers, r.odooCount('unmatchedCustomers'), indent: true),
            const Divider(),
            Text(
              l10n.odooLeftOut(r.skipped('archived'), r.skipped('oldCompany'), r.skipped('childContact')),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ]),
        ),
      ),
    );
  }
}

class _CrmCard extends StatelessWidget {
  const _CrmCard({required this.r});
  final OdooMatchReport r;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: 380,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.odooCrmClients, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _Stat(l10n.odooAllClients, r.crmCount('total')),
            _Stat(l10n.odooMatched, r.crmCount('matched'), color: Colors.green.shade700),
            _Stat(l10n.odooMatchedBySeveral, r.crmCount('matchedBySeveral'), indent: true),
            _Stat(l10n.odooNotMatched, r.crmCount('unmatched'), color: Colors.red.shade700),
          ]),
        ),
      ),
    );
  }
}

/// Save the Odoo ids of the matched clients (step after checking the matches).
class _LinksCard extends StatefulWidget {
  const _LinksCard({required this.report, required this.onSaved});
  final OdooMatchReport report;
  final VoidCallback onSaved;

  @override
  State<_LinksCard> createState() => _LinksCardState();
}

class _LinksCardState extends State<_LinksCard> {
  bool _saving = false;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.odooSaveLinks),
        content: Text(l10n.odooSaveLinksConfirm(widget.report.crmCount('matched'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.odooSaveLinks)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _saving = true);
    try {
      final n = await saveOdooLinks();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.odooLinksSaved(n))));
      widget.onSaved();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = widget.report;
    final savedAt = r.linksSavedAt;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.link),
        title: Text(l10n.odooLinksTitle),
        subtitle: Text(savedAt == null
            ? l10n.odooLinksNotSaved
            : l10n.odooLinksSavedAt(r.linksSaved, timeAgo(context, savedAt, DateTime.now()))),
        trailing: FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(l10n.odooSaveLinks),
        ),
      ),
    );
  }
}

/// The address Odoo's automation rules send changes to.
class _WebhookCard extends StatefulWidget {
  const _WebhookCard();

  @override
  State<_WebhookCard> createState() => _WebhookCardState();
}

class _WebhookCardState extends State<_WebhookCard> {
  ({String url, int count, DateTime? lastAt, String lastModel})? _info;
  bool _busy = false;

  Future<void> _show() async {
    setState(() => _busy = true);
    try {
      final i = await odooWebhookInfo();
      if (mounted) setState(() => _info = i);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final i = _info;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.webhook),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.odooWebhookTitle, style: Theme.of(context).textTheme.titleMedium)),
            if (i == null)
              OutlinedButton(onPressed: _busy ? null : _show, child: Text(l10n.odooWebhookShow)),
          ]),
          const SizedBox(height: 6),
          Text(l10n.odooWebhookHelp, style: Theme.of(context).textTheme.bodySmall),
          if (i != null) ...[
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: SelectableText(i.url, style: const TextStyle(fontFamily: 'monospace', fontSize: 12))),
              IconButton(
                tooltip: l10n.odooCopy,
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: i.url));
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.odooCopied)));
                },
              ),
            ]),
            Text(
              i.lastAt == null ? l10n.odooWebhookNone : l10n.odooWebhookReceived(i.lastModel, i.count, timeAgo(context, i.lastAt!, DateTime.now())),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ]),
      ),
    );
  }
}
