import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_user.dart';
import '../../../l10n/app_localizations.dart';
import '../../users/users_repository.dart';
import '../kit/erp_format.dart';
import '../kit/erp_spec.dart';
import '../products/erp_products_screen.dart' show ErpSyncButton;
import 'odoo_users.dart';

/// /erp/odoo-users: which app person is which Odoo user (developer only for
/// now). Suggestions from odooName / names; one Odoo user per person.
class OdooUsersScreen extends ConsumerStatefulWidget {
  const OdooUsersScreen({super.key});

  @override
  ConsumerState<OdooUsersScreen> createState() => _OdooUsersScreenState();
}

class _OdooUsersScreenState extends ConsumerState<OdooUsersScreen> {
  bool _showArchived = false;
  bool _busy = false;

  Future<void> _link(String uid, int? odooId, List<AppUser> people) async {
    setState(() => _busy = true);
    try {
      await ref.read(usersRepositoryProvider).setOdooUser(uid, odooId, users: people);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _linkAll(Map<int, (String, OdooLinkReason)> s, List<AppUser> people) async {
    setState(() => _busy = true);
    try {
      for (final MapEntry(key: odooId, value: (uid, _)) in s.entries) {
        await ref.read(usersRepositoryProvider).setOdooUser(uid, odooId, users: people);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final odooV = ref.watch(odooUsersProvider);
    final allPeople = ref.watch(usersProvider).value ?? const <AppUser>[];
    final people = [for (final u in allPeople) if (u.active) u]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final odoo = odooV.value ?? const <OdooUser>[];
    final suggested = suggestOdooLinks(odoo, allPeople);
    final byOdoo = {for (final p in people) if (p.odooUserId != null) p.odooUserId!: p};
    final shown = [for (final o in odoo) if (o.active || _showArchived || byOdoo.containsKey(o.id)) o];
    final archived = odoo.where((o) => !o.active).length;
    final salesWithout = [for (final p in people) if (p.role.isTracked && p.odooUserId == null) p];

    String reasonText(OdooLinkReason r) => switch (r) {
          OdooLinkReason.odooName => l10n.odooUsersByOdooName,
          OdooLinkReason.sameName => l10n.odooUsersBySameName,
          OdooLinkReason.nameWords => l10n.odooUsersByNameWords,
        };

    Widget personCell(OdooUser o) {
      final linked = byOdoo[o.id];
      return SizedBox(
        width: 240,
        child: DropdownButton<String>(
          isExpanded: true,
          value: linked?.id ?? '',
          onChanged: _busy
              ? null
              : (uid) {
                  if (uid == null || uid == (linked?.id ?? '')) return;
                  if (uid.isEmpty) {
                    _link(linked!.id, null, allPeople);
                  } else {
                    _link(uid, o.id, allPeople);
                  }
                },
          items: [
            DropdownMenuItem(value: '', child: Text(l10n.odooUsersNotLinked, style: TextStyle(color: theme.colorScheme.onSurfaceVariant))),
            for (final p in people)
              DropdownMenuItem(
                value: p.id,
                child: Text(
                  p.odooUserId != null && p.odooUserId != o.id ? '${p.name} (${l10n.odooUsersLinkedElsewhere})' : p.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      );
    }

    Widget suggestionCell(OdooUser o) {
      final s = suggested[o.id];
      if (byOdoo.containsKey(o.id)) return ErpPill(ErpStatus(l10n.odooUsersLinked, ErpTone.done));
      if (s == null) return const SizedBox.shrink();
      final p = people.where((u) => u.id == s.$1).firstOrNull;
      if (p == null) return const SizedBox.shrink();
      return Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
        Text('${p.name} · ${reasonText(s.$2)}', style: theme.textTheme.bodySmall),
        TextButton(onPressed: _busy ? null : () => _link(p.id, o.id, allPeople), child: Text(l10n.odooUsersLink)),
      ]);
    }

    final body = odooV.isLoading && !odooV.hasValue
        ? const Center(child: CircularProgressIndicator())
        : odoo.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.odooUsersFirstSync, textAlign: TextAlign.center)))
            : ListView(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), children: [
                Text(l10n.odooUsersHint, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  if (suggested.isNotEmpty)
                    FilledButton.icon(
                      onPressed: _busy ? null : () => _linkAll(suggested, allPeople),
                      icon: const Icon(Icons.link),
                      label: Text(l10n.odooUsersLinkAll(suggested.length)),
                    ),
                  if (archived > 0)
                    FilterChip(
                      label: Text(l10n.odooUsersShowArchived(archived)),
                      selected: _showArchived,
                      onSelected: (v) => setState(() => _showArchived = v),
                    ),
                ]),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    columns: [
                      DataColumn(label: Text(l10n.odooUsersOdooUser)),
                      DataColumn(label: Text(l10n.erpOrders), numeric: true),
                      DataColumn(label: Text(l10n.erpInvoices), numeric: true),
                      DataColumn(label: Text(l10n.odooUsersAppPerson)),
                      DataColumn(label: Text(l10n.odooUsersSuggestion)),
                    ],
                    rows: [
                      for (final o in shown)
                        DataRow(cells: [
                          DataCell(Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(o.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            if (!o.active || o.team.isNotEmpty)
                              Text([if (!o.active) l10n.odooUsersArchived, if (o.team.isNotEmpty) o.team].join(' · '), style: theme.textTheme.bodySmall),
                          ])),
                          DataCell(Text(erpQty(context, o.orders.toDouble()))),
                          DataCell(Text(erpQty(context, o.invoices.toDouble()))),
                          DataCell(personCell(o)),
                          DataCell(suggestionCell(o)),
                        ]),
                    ],
                  ),
                ),
                if (salesWithout.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(l10n.odooUsersSalesWithout(salesWithout.length), style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: [for (final p in salesWithout) Chip(label: Text(p.name))]),
                ],
              ]);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.odooUsersTitle),
        actions: const [ErpSyncButton(syncedAt: null, what: 'odoo_users')],
      ),
      body: body,
    );
  }
}
