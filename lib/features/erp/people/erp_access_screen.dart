import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_user.dart';
import '../../../core/erp_access.dart';
import '../../../core/providers.dart';
import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../users/users_repository.dart';
import '../erp_access_providers.dart';
import '../products/erp_product.dart' show ErpWarehouse;
import '../products/erp_products_repository.dart' show erpProductsMetaProvider;
import 'odoo_users.dart';

/// /erp/access "ERP access" (step 8, 2026-12-15; Settings → Access and the
/// Sales workspace, SM / GM): one row per active person with a level per
/// area (Products, Sales, Deliveries & receipts, Accounting, Purchasing) and
/// the costs switch, saved at once. Odoo user link shown (own = their WPC
/// clients + orders where they're the Odoo salesperson).
class ErpAccessScreen extends ConsumerStatefulWidget {
  const ErpAccessScreen({super.key});

  @override
  ConsumerState<ErpAccessScreen> createState() => _ErpAccessScreenState();
}

enum _Show { all, withAccess, without }

class _ErpAccessScreenState extends ConsumerState<ErpAccessScreen> {
  String _query = '';
  _Show _show = _Show.all;
  bool _busy = false;
  // The pinned header follows the rows' sideways scroll.
  final _bodyScroll = ScrollController();
  final _headScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _bodyScroll.addListener(() {
      if (_headScroll.hasClients && _headScroll.offset != _bodyScroll.offset) _headScroll.jumpTo(_bodyScroll.offset);
    });
  }

  @override
  void dispose() {
    _bodyScroll.dispose();
    _headScroll.dispose();
    super.dispose();
  }

  Future<void> _save(String uid, ErpAccess a) async {
    setState(() => _busy = true);
    try {
      await ref.read(usersRepositoryProvider).setErpAccess(uid, a);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _fillDefaults(List<AppUser> people) async {
    final l10n = AppLocalizations.of(context);
    final without = [for (final p in people) if (!p.erpAccess.any && ErpAccess.defaultsFor(p).any) p];
    final differing = [for (final p in people) if (p.erpAccess != ErpAccess.defaultsFor(p)) p];
    final choice = await showDialog<List<AppUser>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.erpAccessFillDefaults),
        content: SizedBox(width: 460, child: Text(l10n.erpAccessFillDefaultsBody)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          OutlinedButton(
            onPressed: differing.isEmpty ? null : () => Navigator.pop(ctx, differing),
            child: Text(l10n.erpAccessFillEveryone(differing.length)),
          ),
          FilledButton(
            onPressed: without.isEmpty ? null : () => Navigator.pop(ctx, without),
            child: Text(l10n.erpAccessFillWithout(without.length)),
          ),
        ],
      ),
    );
    if (choice == null || choice.isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref.read(usersRepositoryProvider).setErpAccessMany({for (final p in choice) p.id: ErpAccess.defaultsFor(p)});
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Which warehouses' receipts [p] receives / returns (empty = all).
  Future<void> _pickWarehouses(AppUser p, List<ErpWarehouse> all) async {
    final l10n = AppLocalizations.of(context);
    final picked = {...p.erpAccess.warehouses};
    final out = await showDialog<Set<int>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(l10n.erpAccessWarehousesOf(p.name)),
          content: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l10n.erpAccessWarehousesHint, style: Theme.of(ctx).textTheme.bodySmall),
              CheckboxListTile(
                value: picked.isEmpty,
                title: Text(l10n.erpAccessAllWarehouses),
                onChanged: (v) => set(() => picked.clear()),
              ),
              const Divider(height: 1),
              for (final w in all)
                CheckboxListTile(
                  value: picked.contains(w.id),
                  title: Text(w.name),
                  subtitle: w.code.isEmpty ? null : Text(w.code),
                  onChanged: (v) => set(() => v == true ? picked.add(w.id) : picked.remove(w.id)),
                ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, picked), child: Text(l10n.save)),
          ],
        ),
      ),
    );
    if (out == null) return;
    await _save(p.id, p.erpAccess.withWarehouses(out));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final warehouses = ref.watch(erpProductsMetaProvider).value?.warehouses ?? const <ErpWarehouse>[];
    final me = ref.watch(currentUserProvider).value;
    final odoo = {for (final o in ref.watch(odooUsersProvider).value ?? const <OdooUser>[]) o.id: o};
    final people = [
      for (final u in ref.watch(usersProvider).value ?? const <AppUser>[])
        if (u.active && u.role != UserRole.unknown) u,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final withAccess = people.where((p) => erpAccessOf(p).any).length;
    final shown = [
      for (final p in people)
        if ((_query.isEmpty || searchHas('${p.name} ${p.email} ${p.roles.map((r) => r.label(l10n)).join(' ')}', _query)) &&
            switch (_show) {
              _Show.all => true,
              _Show.withAccess => erpAccessOf(p).any,
              _Show.without => !erpAccessOf(p).any,
            })
          p,
    ];

    String levelText(ErpLevel l) => switch (l) {
          ErpLevel.none => l10n.erpLevelNone,
          ErpLevel.own => l10n.erpLevelOwn,
          ErpLevel.team => l10n.erpLevelTeam,
          ErpLevel.all => l10n.erpLevelAll,
        };
    String areaText(ErpArea a) => switch (a) {
          ErpArea.products => l10n.workspaceProducts,
          ErpArea.sales => l10n.workspaceSales,
          ErpArea.stock => l10n.erpAreaStock,
          ErpArea.accounting => l10n.workspaceAccounting,
          ErpArea.purchasing => l10n.workspacePurchasing,
        };
    Color levelColor(ErpLevel l) => switch (l) {
          ErpLevel.none => theme.colorScheme.onSurfaceVariant,
          ErpLevel.own => Colors.orange.shade800,
          ErpLevel.team => Colors.blue.shade700,
          ErpLevel.all => Colors.green.shade700,
        };

    Widget levelCell(AppUser p, ErpArea area) {
      final dev = isDeveloper(p);
      final a = dev ? ErpAccess.full : p.erpAccess;
      final value = a.of(area);
      return DropdownButton<ErpLevel>(
        value: value,
        underline: const SizedBox.shrink(),
        isDense: true,
        isExpanded: true,
        onChanged: dev || _busy ? null : (l) => l == null || l == value ? null : _save(p.id, a.withLevel(area, l)),
        items: [
          for (final l in ErpLevel.values)
            if (area.levels.contains(l))
              DropdownMenuItem(
                value: l,
                child: Text(levelText(l), style: TextStyle(color: levelColor(l), fontWeight: l == ErpLevel.none ? null : FontWeight.w600)),
              ),
        ],
      );
    }

    Widget personCell(AppUser p) {
      final o = p.odooUserId == null ? null : odoo[p.odooUserId];
      final dev = isDeveloper(p);
      return Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(
          [
            p.roles.map((r) => r.label(l10n)).join(' + '),
            if (dev) l10n.erpAccessDeveloper,
          ].join(' · '),
          style: theme.textTheme.bodySmall,
        ),
        Text(
          o != null ? l10n.erpAccessOdooUser(o.name) : (p.odooUserId != null ? l10n.erpAccessOdooUser('#${p.odooUserId}') : l10n.erpAccessNoOdooUser),
          style: theme.textTheme.bodySmall?.copyWith(color: o == null && p.odooUserId == null ? theme.colorScheme.onSurfaceVariant : null),
        ),
      ]);
    }

    Widget switchCell(AppUser p, bool on, bool Function() enabled, ErpAccess Function(bool v) change) => Switch(
          value: isDeveloper(p) || on,
          onChanged: isDeveloper(p) || _busy || !enabled() ? null : (v) => _save(p.id, change(v)),
        );
    Widget hinted(String label, String hint) => Tooltip(message: hint, child: Text(label));

    // Columns: header, width, cell. A table of rows (not a DataTable) so the
    // header row stays at the top while scrolling (2026-12-19, user).
    final columns = <_Col>[
      _Col(Text(l10n.erpAccessPerson), 270, (p) => personCell(p)),
      for (final a in ErpArea.values) _Col(Text(areaText(a)), a == ErpArea.stock ? 180 : 140, (p) => levelCell(p, a)),
      _Col(hinted(l10n.erpAccessCosts, l10n.erpAccessCostsHint), 84,
          (p) => switchCell(p, p.erpAccess.costs, () => true, (v) => p.erpAccess.withCosts(v))),
      // Needs a Sales level (what they may quote for).
      _Col(hinted(l10n.erpAccessQuotes, l10n.erpAccessQuotesHint), 100,
          (p) => switchCell(p, p.erpAccess.quotes, () => p.erpAccess.can(ErpArea.sales), (v) => p.erpAccess.withQuotes(v))),
      // Needs Purchasing "all".
      _Col(hinted(l10n.erpAccessPurchases, l10n.erpAccessPurchasesHint), 130,
          (p) => switchCell(p, p.erpAccess.purchases, () => p.erpAccess.of(ErpArea.purchasing) == ErpLevel.all,
              (v) => p.erpAccess.withPurchases(v))),
      // Needs Stock ("Deliveries & receipts") "all".
      _Col(hinted(l10n.erpAccessReceives, l10n.erpAccessReceivesHint), 120,
          (p) => switchCell(p, p.erpAccess.receives, () => p.erpAccess.of(ErpArea.stock) == ErpLevel.all,
              (v) => p.erpAccess.withReceives(v))),
      _Col(hinted(l10n.erpAccessBills, l10n.erpAccessBillsHint), 110,
          (p) => switchCell(p, p.erpAccess.bills, () => p.erpAccess.of(ErpArea.purchasing) == ErpLevel.all,
              (v) => p.erpAccess.withBills(v))),
      _Col(hinted(l10n.erpAccessLanded, l10n.erpAccessLandedHint), 120,
          (p) => switchCell(p, p.erpAccess.landed, () => p.erpAccess.of(ErpArea.purchasing) == ErpLevel.all,
              (v) => p.erpAccess.withLanded(v))),
      _Col(hinted(l10n.erpAccessPayVendors, l10n.erpAccessPayVendorsHint), 110,
          (p) => switchCell(p, p.erpAccess.payVendors, () => p.erpAccess.of(ErpArea.purchasing) == ErpLevel.all,
              (v) => p.erpAccess.withPayVendors(v))),
      _Col(hinted(l10n.erpAccessWarehouses, l10n.erpAccessWarehousesHint), 160, (p) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              // Only matters with Stock "all" (receiving / returns).
              onPressed: isDeveloper(p) || _busy || p.erpAccess.of(ErpArea.stock) != ErpLevel.all || warehouses.isEmpty
                  ? null
                  : () => _pickWarehouses(p, warehouses),
              child: Text(
                isDeveloper(p) || p.erpAccess.warehouses.isEmpty
                    ? l10n.erpAccessAllWarehouses
                    : [
                        for (final id in p.erpAccess.warehouses)
                          warehouses.where((w) => w.id == id).map((w) => w.code.isEmpty ? w.name : w.code).firstOrNull ?? '#$id',
                      ].join(', '),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )),
      _Col(const SizedBox.shrink(), 52, (p) => isDeveloper(p) || p.erpAccess == ErpAccess.defaultsFor(p)
          ? const SizedBox.shrink()
          : IconButton(
              tooltip: l10n.erpAccessUseDefault,
              icon: const Icon(Icons.restart_alt, size: 20),
              onPressed: _busy ? null : () => _save(p.id, ErpAccess.defaultsFor(p)),
            )),
    ];
    final tableWidth = columns.fold<double>(32, (w, c) => w + c.width);
    final divider = BorderSide(color: theme.dividerColor);
    Widget headerRow() => Container(
          height: 52,
          width: tableWidth,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: theme.colorScheme.surface, border: Border(bottom: divider)),
          child: Row(children: [
            for (final c in columns)
              SizedBox(
                width: c.width,
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
                  maxLines: 2,
                  child: Align(alignment: AlignmentDirectional.centerStart, child: c.header),
                ),
              ),
          ]),
        );
    final rows = Column(children: [
      for (final p in shown)
        Container(
          width: tableWidth,
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(border: Border(bottom: divider)),
          child: Row(children: [
            for (final c in columns) SizedBox(width: c.width, child: Align(alignment: AlignmentDirectional.centerStart, child: c.cell(p))),
          ]),
        ),
    ]);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.erpAccessTitle),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/erp/odoo-users'),
            icon: const Icon(Icons.manage_accounts_outlined),
            label: Text(l10n.odooUsersTitle),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: !canSetErpAccess(me)
          ? const SizedBox.shrink()
          : CustomScrollView(slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverList.list(children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l10n.erpAccessHint, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    _Legend(color: levelColor(ErpLevel.own), label: levelText(ErpLevel.own), text: l10n.erpLevelOwnHint),
                    _Legend(color: levelColor(ErpLevel.team), label: levelText(ErpLevel.team), text: l10n.erpLevelTeamHint),
                    _Legend(color: levelColor(ErpLevel.all), label: levelText(ErpLevel.all), text: l10n.erpLevelAllHint),
                    const SizedBox(height: 4),
                    Text(l10n.erpAccessAreasHint, style: theme.textTheme.bodySmall),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                SizedBox(
                  width: 260,
                  child: TextField(
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search),
                      hintText: l10n.erpAccessSearch,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => _query = v.trim()),
                  ),
                ),
                for (final (s, label) in [
                  (_Show.all, l10n.erpAccessShowAll(people.length)),
                  (_Show.withAccess, l10n.erpAccessShowWith(withAccess)),
                  (_Show.without, l10n.erpAccessShowWithout(people.length - withAccess)),
                ])
                  ChoiceChip(label: Text(label), selected: _show == s, onSelected: (_) => setState(() => _show = s)),
                FilledButton.tonalIcon(
                  onPressed: _busy ? null : () => _fillDefaults(people),
                  icon: const Icon(Icons.auto_fix_high),
                  label: Text(l10n.erpAccessFillDefaults),
                ),
              ]),
              const SizedBox(height: 8),
                ]),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _HeaderDelegate(
                  height: 52,
                  child: SingleChildScrollView(
                    controller: _headScroll,
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: headerRow(),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Scrollbar(
                  controller: _bodyScroll,
                  child: SingleChildScrollView(controller: _bodyScroll, scrollDirection: Axis.horizontal, child: rows),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, required this.text});

  final Color color;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text.rich(TextSpan(children: [
          TextSpan(text: '$label: ', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          TextSpan(text: text),
        ])),
      );
}

class _Col {
  const _Col(this.header, this.width, this.cell);
  final Widget header;
  final double width;
  final Widget Function(AppUser p) cell;
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate({required this.height, required this.child});
  final double height;
  final Widget child;

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Material(elevation: overlapsContent || shrinkOffset > 0 ? 2 : 0, child: child);

  @override
  bool shouldRebuild(_HeaderDelegate old) => true;
}
