import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_messenger.dart';
import '../../core/time_ago.dart';
import '../../l10n/app_localizations.dart';

/// CRM client → Odoo customer on the TEST database (2026-12-18): the link and
/// its last sync, `odoo_test_links/{clientId}` (written by functions only).
class OdooTestLink {
  OdooTestLink(Map<String, dynamic> d)
      : partnerId = (d['partnerId'] as num?)?.toInt(),
        partnerName = '${d['partnerName'] ?? ''}',
        via = '${d['via'] ?? ''}',
        state = '${d['state'] ?? ''}',
        error = d['error'] == null ? null : '${d['error']}',
        candidates = _people(d['candidates']),
        taken = _people(d['taken']),
        skipped = [
          for (final s in (d['skipped'] as List? ?? const []))
            if (s is Map) (field: '${s['field'] ?? ''}', reason: '${s['reason'] ?? ''}'),
        ],
        differs = [for (final f in (d['differs'] as List? ?? const [])) '$f'],
        sent = [for (final f in (d['sent'] as List? ?? const [])) '$f'],
        at = d['at'] is num ? DateTime.fromMillisecondsSinceEpoch((d['at'] as num).toInt()) : null;

  final int? partnerId;
  final String partnerName;
  final String via;
  final String state;
  final String? error;
  final List<({int id, String name})> candidates;
  final List<({int id, String name})> taken;
  final List<({String field, String reason})> skipped;
  final List<String> differs;
  final List<String> sent;
  final DateTime? at;

  bool get linked => partnerId != null;
  bool get failed => state == 'error';
  bool get several => !linked && state == 'several';

  static List<({int id, String name})> _people(Object? v) => [
        for (final p in (v as List? ?? const []))
          if (p is Map && p['id'] is num) (id: (p['id'] as num).toInt(), name: '${p['name'] ?? ''}'),
      ];
}

/// Odoo field names shown to people.
String odooFieldLabel(String f) => const {
      'name': 'name',
      'is_company': 'company / individual',
      'vat': 'VAT',
      'company_registry': 'CR',
      'l10n_sa_additional_identification_scheme': 'ID type',
      'l10n_sa_additional_identification_number': 'CR',
      'phone': 'phone',
      'mobile': 'mobile',
      'email': 'email',
      'street': 'address',
      'city': 'city',
      'state_id': 'state',
      'country_id': 'country',
      'partner_latitude': 'location',
      'partner_longitude': 'location',
      'x_studio_google_pin': 'Google pin',
      'x_studio_contact_person': 'contact person',
      'user_id': 'salesperson',
      'customer_rank': 'customer',
    }[f] ??
    f;

String odooFieldList(List<String> fields) => {for (final f in fields) odooFieldLabel(f)}.join(', ');

final odooTestLinkProvider = StreamProvider.family<OdooTestLink?, String>((ref, clientId) => FirebaseFirestore.instance
    .doc('odoo_test_links/$clientId')
    .snapshots()
    .map((s) => s.exists ? OdooTestLink(s.data()!) : null));

Future<Map<String, dynamic>> odooTestClientCall(String action, {String? clientId, int? partnerId, bool? on}) async {
  final res = await FirebaseFunctions.instance.httpsCallable('odooTestClient').call<Map<String, dynamic>>({
    'action': action,
    'clientId': ?clientId,
    'partnerId': ?partnerId,
    'on': ?on,
  });
  return Map<String, dynamic>.from(res.data);
}

/// After a client is added in the app (2026-12-18, user): the function
/// sends it to Odoo in the background; a snackbar says so once Odoo has it.
/// Several possible contacts / a failure are told to the developer only
/// (the client page shows them). Gives up after 3 minutes (switch off,
/// no access).
void watchNewClientInOdoo(String clientId, String name, AppLocalizations l10n, {required bool developer}) {
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? sub;
  final stop = Timer(const Duration(minutes: 3), () => sub?.cancel());
  void done(String? text) {
    sub?.cancel();
    stop.cancel();
    if (text != null) appMessengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));
  }

  sub = FirebaseFirestore.instance.doc('odoo_test_links/$clientId').snapshots().listen((s) {
    if (!s.exists) return;
    final l = OdooTestLink(s.data()!);
    if (l.linked) {
      done(l.via == 'created' ? l10n.odooClientAddedToOdoo(name) : l10n.odooClientLinkedInOdoo(name));
    } else if (l.several || l.failed) {
      done(developer ? l10n.odooClientNeedsCheck(name) : null);
    }
  }, onError: (_) => done(null));
}

/// Client page (developer only): the client's customer on the Odoo test copy.
class OdooTestClientCard extends ConsumerStatefulWidget {
  const OdooTestClientCard({super.key, required this.clientId});
  final String clientId;

  @override
  ConsumerState<OdooTestClientCard> createState() => _OdooTestClientCardState();
}

class _OdooTestClientCardState extends ConsumerState<OdooTestClientCard> {
  bool _busy = false;

  Future<void> _run(String action, {int? partnerId}) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final r = await odooTestClientCall(action, clientId: widget.clientId, partnerId: partnerId);
      final sent = [for (final f in (r['sent'] as List? ?? const [])) '$f'];
      if (mounted && action == 'push' && r['state'] == 'synced') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(sent.isEmpty ? l10n.odooTestClientNothing : l10n.odooTestClientSent(odooFieldList(sent))),
        ));
      }
    } on FirebaseFunctionsException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.odooTestClientError(e.message ?? e.code))));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.odooTestClientError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final link = ref.watch(odooTestLinkProvider(widget.clientId)).value;
    final small = theme.textTheme.bodySmall;
    final via = switch (link?.via) {
      'live' => l10n.odooTestClientViaLive,
      'match' => l10n.odooTestClientViaMatch,
      'created' => l10n.odooTestClientViaCreated,
      'manual' => l10n.odooTestClientViaManual,
      _ => '',
    };
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.science_outlined, color: Colors.orange),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.odooTestClientTitle, style: theme.textTheme.titleSmall)),
            if (_busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          ]),
          const SizedBox(height: 6),
          if (link == null || (!link.linked && !link.several && !link.failed))
            Text(l10n.odooTestClientNone, style: small),
          if (link != null && link.linked) ...[
            Text(l10n.odooTestClientLinked(link.partnerId!, link.partnerName)),
            if (via.isNotEmpty) Text(via, style: small),
          ],
          if (link != null && link.differs.isNotEmpty)
            Text(l10n.odooTestClientDiffers(odooFieldList(link.differs)), style: small?.copyWith(color: Colors.orange.shade800)),
          if (link != null && link.sent.isNotEmpty) Text(l10n.odooTestClientSent(odooFieldList(link.sent)), style: small),
          for (final s in link?.skipped ?? const <({String field, String reason})>[])
            Text(l10n.odooTestClientSkipped(s.reason), style: small?.copyWith(color: Colors.orange.shade800)),
          if (link != null && link.failed && link.error != null)
            Text(l10n.odooTestClientError(link.error!), style: small?.copyWith(color: theme.colorScheme.error)),
          if (link != null && link.several) ...[
            const SizedBox(height: 4),
            Text(l10n.odooTestClientSeveral),
            for (final c in link.candidates)
              Row(children: [
                Expanded(child: Text('#${c.id} ${c.name}')),
                TextButton(onPressed: _busy ? null : () => _run('link', partnerId: c.id), child: Text(l10n.odooTestClientLink)),
              ]),
            for (final t in link.taken) Text(l10n.odooTestClientTaken(t.id, t.name), style: small),
          ],
          if (link?.at != null) Text(l10n.odooTestClientAt(timeAgo(context, link!.at!, DateTime.now())), style: small),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 4, children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run('push'),
              icon: const Icon(Icons.sync, size: 18),
              label: Text(link != null && link.linked ? l10n.odooTestClientPush : l10n.odooTestClientFind),
            ),
            if (link != null)
              TextButton(onPressed: _busy ? null : () => _run('unlink'), child: Text(l10n.odooTestClientUnlink)),
          ]),
        ]),
      ),
    );
  }
}

/// /odoo page: the switch for adding new clients (and edits) by themselves.
class OdooTestSyncSwitchCard extends StatefulWidget {
  const OdooTestSyncSwitchCard({super.key});

  @override
  State<OdooTestSyncSwitchCard> createState() => _OdooTestSyncSwitchCardState();
}

class _OdooTestSyncSwitchCardState extends State<OdooTestSyncSwitchCard> {
  bool? _on;
  bool _busy = false;
  bool _running = false;
  Map<String, dynamic>? _report;

  void _take(Map<String, dynamic> r) {
    _on = r['on'] == true;
    _report = r['report'] is Map ? Map<String, dynamic>.from(r['report'] as Map) : null;
  }

  @override
  void initState() {
    super.initState();
    odooTestClientCall('status').then((r) {
      if (mounted) setState(() => _take(r));
    }).catchError((_) {});
  }

  Future<void> _runNow() async {
    setState(() => _running = true);
    try {
      final r = await odooTestClientCall('runNow');
      if (mounted) setState(() => _take(r));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _set(bool on) async {
    setState(() => _busy = true);
    try {
      final r = await odooTestClientCall('switch', on: on);
      if (mounted) setState(() => _on = r['on'] == true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final r = _report;
    final c = r?['counts'] is Map ? Map<String, dynamic>.from(r!['counts'] as Map) : const <String, dynamic>{};
    int n(String k) => (c[k] as num?)?.toInt() ?? 0;
    final at = r?['at'] is num ? DateTime.fromMillisecondsSinceEpoch((r!['at'] as num).toInt()) : null;
    return Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SwitchListTile(
          secondary: const Icon(Icons.science_outlined, color: Colors.orange),
          title: Text(l10n.odooTestSyncTitle),
          subtitle: Text(l10n.odooTestSyncHelp),
          value: _on ?? false,
          onChanged: _on == null || _busy ? null : _set,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.odooTestNightTitle, style: Theme.of(context).textTheme.titleSmall),
            if (r == null) Text(l10n.odooTestNightNone, style: small),
            if (r != null) ...[
              Text(l10n.odooTestNightSummary(n('onOdoo'), n('clients'))),
              Text(l10n.odooTestNightDetails(n('created'), n('linkedLive') + n('linkedMatch'), n('several'), n('noName'), n('failed')), style: small),
              if (n('waiting') > 0) Text(l10n.odooTestNightWaiting(n('waiting')), style: small?.copyWith(color: Colors.orange.shade800)),
              if (at != null) Text(l10n.odooTestNightLast(timeAgo(context, at, DateTime.now())), style: small),
            ],
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: _running || _on != true ? null : _runNow,
              icon: _running
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.playlist_add_check, size: 18),
              label: Text(l10n.odooTestNightRun),
            ),
          ]),
        ),
      ]),
    );
  }
}
