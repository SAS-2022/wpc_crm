import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_user.dart';
import '../../core/erp_access.dart';
import '../erp/erp_access_providers.dart' show canSetErpAccess;
import '../erp/purchase/erp_receive.dart' show seesReceiving;
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../announcements/announcement.dart' show canSendAnnouncements;
import '../attendance/at_site_prompt.dart';
import '../attendance/overtime_widgets.dart' show OvertimePromptGate;
import '../attendance/poke.dart' show PokePromptGate;
import '../settings/page_access.dart';
import '../users/users_repository.dart';
import 'bottom_tabs.dart';
import 'bottom_tabs_screen.dart';
import 'global_search.dart';
import 'menu_order.dart';
import 'workspaces.dart';

/// Below this width: bottom tabs (phones). From it: a side menu (web,
/// tablets) with the dashboard pages as their own entries.
const wideLayoutWidth = 900.0;

/// The bottom tabs' branch indexes (0 Home, 1 Clients, 2 Visits, 3 More)
/// the signed-in person has: back-office roles Home and More only; Clients
/// and Visits left out when turned off for the role (Page access).
List<int> visibleBranches(WidgetRef ref) {
  final me = ref.watch(currentUserProvider).value;
  if (me == null || me.can.isBackOffice) return const [0, 3];
  final access = ref.watch(pageAccessProvider).value ?? PageAccess.defaults;
  return [0, if (access.allowsUser(me, AppPage.clients)) 1, if (access.allowsUser(me, AppPage.visits)) 2, 3];
}

/// Bottom tabs: Home · Clients · Visits · More. Each tab keeps its own
/// navigation stack. On wide screens a side menu replaces the tabs.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell, required this.location});

  final StatefulNavigationShell shell;

  /// Current path, to highlight the side menu entry.
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (MediaQuery.sizeOf(context).width >= wideLayoutWidth) return _wide(context, ref, l10n);
    // The person's own tabs (More → Bottom tabs, 2026-11-08), else Home,
    // Clients, Visits as allowed (back-office roles: Home only; Page access).
    // More is always last.
    final tabs = myBottomTabs(ref, l10n);
    final paths = [for (final t in tabs) t.path];
    return Scaffold(
      // "Start overtime?" / "Overtime started" pop-ups (2026-10-25); "You're
      // at the work site – check in" (2026-10-28).
      body: PokePromptGate(child: AtSitePromptGate(child: OvertimePromptGate(child: shell))),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndexFor(location, paths),
        onDestinationSelected: (i) {
          final path = i < paths.length ? paths[i] : '/more';
          // A tab's own branch keeps its back stack; tapping the current
          // tab again goes back to its first screen.
          final branch = branchRoots[path];
          if (branch != null) {
            shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
          } else {
            context.go(path);
          }
        },
        destinations: [
          for (final t in tabs)
            NavigationDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: t.label),
          NavigationDestination(icon: const Icon(Icons.menu), label: l10n.more),
        ],
      ),
    );
  }

  Widget _wide(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final me = ref.watch(currentUserProvider).value;
    final workspaces = me == null ? const <Workspace>[] : webWorkspaces(ref, me, l10n);
    final current = workspaceFor(location, workspaces);
    final tabs = current == null ? const <MenuPage>[] : orderedPages(current, me?.menuOrder);
    final allPages = [
      for (final w in workspaces) ...orderedPages(w, me?.menuOrder),
    ];
    void search() => showGlobalSearch(context, allPages);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): search,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Row(
            children: [
              _SideMenu(workspaces: workspaces, location: location, onSearch: search),
              const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  children: [
                    if (tabs.length > 1) _WorkspaceTabs(pages: tabs, location: location),
                    Expanded(child: shell),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The web side menu's workspaces with the pages the person may open
/// (conditions + Page access); workspaces left with no page are dropped.
/// Add new web pages to a workspace here.
List<Workspace> webWorkspaces(WidgetRef ref, AppUser me, AppLocalizations l10n) {
  final role = me.can;
  // ERP workspaces by the person's ERP access (Settings → ERP access, 2026-12-15).
  final erp = erpAccessOf(me);
  final access = ref.watch(pageAccessProvider).value ?? PageAccess.defaults;
  final supervisor = role.isSupervisor;
  final backOffice = role.isBackOffice;
  final all = [
    Workspace(
      id: 'home',
      icon: Icons.dashboard_outlined,
      selected: Icons.dashboard,
      label: l10n.home,
      extraPrefixes: const ['/plan', '/notifications'],
      pages: [MenuPage(path: '/', icon: Icons.dashboard_outlined, selected: Icons.dashboard, label: l10n.home)],
    ),
    Workspace(
      id: 'field',
      icon: Icons.storefront_outlined,
      selected: Icons.storefront,
      label: l10n.workspaceFieldSales,
      pages: [
        if (!backOffice) ...[
          MenuPage(path: '/clients', icon: Icons.store_outlined, selected: Icons.store, label: l10n.clients),
          MenuPage(path: '/map', icon: Icons.map_outlined, selected: Icons.map, label: l10n.clientMap),
          MenuPage(path: '/visits', icon: Icons.event_note_outlined, selected: Icons.event_note, label: l10n.visits),
        ],
        if (role.isSales)
          MenuPage(path: '/projects', icon: Icons.apartment_outlined, selected: Icons.apartment, label: l10n.projects),
        // Products: not in the menu (2026-11-17, user) — used only inside Projects.
        if (supervisor) ...[
          MenuPage(path: '/team-plans', icon: Icons.groups_outlined, selected: Icons.groups, label: l10n.teamPlans),
          MenuPage(path: '/reports', icon: Icons.table_chart_outlined, selected: Icons.table_chart, label: l10n.reports),
          MenuPage(
            path: '/transfers',
            icon: Icons.swap_horiz_outlined,
            selected: Icons.swap_horiz,
            label: l10n.transferredClients,
          ),
          MenuPage(path: '/catalogs', icon: Icons.style_outlined, selected: Icons.style, label: l10n.catalogsPage),
          MenuPage(
            path: '/kam-meetings',
            icon: Icons.handshake_outlined,
            selected: Icons.handshake,
            label: l10n.kamMeetings,
          ),
        ],
      ],
    ),
    Workspace(
      id: 'people',
      icon: Icons.groups_2_outlined,
      selected: Icons.groups_2,
      label: l10n.workspacePeople,
      pages: [
        if (me.seesTeamAttendance)
          MenuPage(path: '/attendance', icon: Icons.how_to_reg_outlined, selected: Icons.how_to_reg, label: l10n.attendance),
        // Employee map (2026-11-04): employees only, apart from the client map.
        if (me.seesEmployeesMap)
          MenuPage(
            path: '/attendance/map',
            icon: Icons.person_pin_circle_outlined,
            selected: Icons.person_pin_circle,
            label: l10n.employeesMap,
          ),
        // Department heads too, with their own people (2026-11-14).
        if (me.seesLiveTracking)
          MenuPage(path: '/live', icon: Icons.my_location_outlined, selected: Icons.my_location, label: l10n.liveTracking),
        if (me.seesRouteHistory)
          MenuPage(path: '/history', icon: Icons.route_outlined, selected: Icons.route, label: l10n.routeHistory),
        if (me.seesPhoneStatus)
          MenuPage(path: '/phone-status', icon: Icons.phonelink_setup_outlined, selected: Icons.phonelink_setup, label: l10n.phoneStatus),
        // Absences to decide live in the HR area (2026-10-22).
        if (role.canSeeHr) MenuPage(path: '/hr', icon: Icons.badge_outlined, selected: Icons.badge, label: l10n.hrArea),
        if (role.managesUsers)
          MenuPage(path: '/users', icon: Icons.people_outline, selected: Icons.people, label: l10n.users),
        if (role.managesVehicles)
          MenuPage(
            path: '/vehicles',
            icon: Icons.directions_car_outlined,
            selected: Icons.directions_car,
            label: l10n.vehicles,
          ),
      ],
    ),
    Workspace(
      id: 'company',
      icon: Icons.business_outlined,
      selected: Icons.business,
      label: l10n.moreSectionCompany,
      pages: [
        if (role.seesCompanyDocs)
          MenuPage(path: '/documents', icon: Icons.folder_copy_outlined, selected: Icons.folder_copy, label: l10n.companyDocs),
        if (canSendAnnouncements(me))
          MenuPage(path: '/announcements', icon: Icons.campaign_outlined, selected: Icons.campaign, label: l10n.announcements),
      ],
    ),
    // WhatsApp chats (phase 3, 2026-12-20; developer only while built).
    Workspace(
      id: 'messages',
      icon: Icons.chat_outlined,
      selected: Icons.chat,
      label: l10n.waTitle,
      pages: [
        if (seesOdoo(me))
          MenuPage(path: '/whatsapp', icon: Icons.chat_outlined, selected: Icons.chat, label: l10n.waTitle),
        if (seesOdoo(me))
          MenuPage(
            path: '/whatsapp/numbers',
            icon: Icons.phone_android_outlined,
            selected: Icons.phone_android,
            label: l10n.waNumbersTitle,
          ),
        if (seesOdoo(me))
          MenuPage(
            path: '/whatsapp/templates',
            icon: Icons.description_outlined,
            selected: Icons.description,
            label: l10n.waTemplatesTitle,
          ),
        if (seesOdoo(me))
          MenuPage(path: '/whatsapp/news', icon: Icons.campaign_outlined, selected: Icons.campaign, label: l10n.waNewsTitle),
      ],
    ),
    // Odoo products (ERP plan step 4).
    Workspace(
      id: 'products',
      icon: Icons.inventory_2_outlined,
      selected: Icons.inventory_2,
      label: l10n.workspaceProducts,
      pages: [
        if (erp.can(ErpArea.products)) ...[
          MenuPage(path: '/erp/products', icon: Icons.inventory_2_outlined, selected: Icons.inventory_2, label: l10n.erpViewProducts),
          MenuPage(path: '/erp/decors', icon: Icons.palette_outlined, selected: Icons.palette, label: l10n.erpViewDecors),
        ],
      ],
    ),
    // Odoo sales (ERP plan step 5).
    Workspace(
      id: 'sales',
      icon: Icons.point_of_sale_outlined,
      selected: Icons.point_of_sale,
      label: l10n.workspaceSales,
      pages: [
        if (erp.can(ErpArea.sales)) ...[
          MenuPage(path: '/erp/sales', icon: Icons.space_dashboard_outlined, selected: Icons.space_dashboard, label: l10n.erpSalesOverview),
          MenuPage(path: '/erp/sales/quotations', icon: Icons.request_quote_outlined, selected: Icons.request_quote, label: l10n.erpQuotations),
          MenuPage(path: '/erp/sales/orders', icon: Icons.receipt_long_outlined, selected: Icons.receipt_long, label: l10n.erpOrders),
          // Quotations made from WPC on the Odoo test copy (phase 2).
          MenuPage(path: '/erp/sales/test', icon: Icons.science_outlined, selected: Icons.science, label: l10n.quoteTestTitle),
        ],
        if (erp.deliveries)
          MenuPage(path: '/erp/sales/deliveries', icon: Icons.local_shipping_outlined, selected: Icons.local_shipping, label: l10n.erpDeliveries),
        if (erp.can(ErpArea.sales))
          MenuPage(path: '/erp/sales/analysis', icon: Icons.pivot_table_chart_outlined, selected: Icons.pivot_table_chart, label: l10n.srTitle),
        if (erp.salesAll)
          MenuPage(path: '/odoo/analytics', icon: Icons.insights_outlined, selected: Icons.insights, label: l10n.odooAnalyticsTile),
        if (canSetErpAccess(me)) ...[
          MenuPage(path: '/erp/access', icon: Icons.admin_panel_settings_outlined, selected: Icons.admin_panel_settings, label: l10n.erpAccessTitle),
          MenuPage(path: '/erp/odoo-users', icon: Icons.manage_accounts_outlined, selected: Icons.manage_accounts, label: l10n.odooUsersTitle),
        ],
        if (seesOdoo(me))
          MenuPage(path: '/odoo', icon: Icons.sync_alt, label: l10n.odooPage),
      ],
    ),
    // Odoo accounting (ERP plan step 6).
    Workspace(
      id: 'accounting',
      icon: Icons.account_balance_outlined,
      selected: Icons.account_balance,
      label: l10n.workspaceAccounting,
      pages: [
        if (erp.can(ErpArea.accounting)) ...[
          MenuPage(path: '/erp/accounting', icon: Icons.space_dashboard_outlined, selected: Icons.space_dashboard, label: l10n.erpSalesOverview),
          MenuPage(path: '/erp/accounting/invoices', icon: Icons.description_outlined, selected: Icons.description, label: l10n.erpInvoices),
          MenuPage(path: '/erp/accounting/payments', icon: Icons.payments_outlined, selected: Icons.payments, label: l10n.erpPayments),
          MenuPage(path: '/erp/accounting/aging', icon: Icons.hourglass_bottom_outlined, selected: Icons.hourglass_bottom, label: l10n.erpAging),
          // To invoice reads sales orders: needs Sales too.
          if (erp.can(ErpArea.sales))
            MenuPage(path: '/erp/accounting/to-invoice', icon: Icons.pending_actions_outlined, selected: Icons.pending_actions, label: l10n.erpToInvoiceTitle),
          MenuPage(path: '/erp/accounting/collections', icon: Icons.request_page_outlined, selected: Icons.request_page, label: l10n.erpCollections),
        ],
        if (erp.can(ErpArea.accounting) || erp.can(ErpArea.purchasing))
          MenuPage(path: '/erp/accounting/statements', icon: Icons.receipt_long_outlined, selected: Icons.receipt_long, label: l10n.erpStatements),
      ],
    ),
    // Odoo purchasing (ERP plan step 7); receipts also for Deliveries & receipts.
    Workspace(
      id: 'purchase',
      icon: Icons.local_shipping_outlined,
      selected: Icons.local_shipping,
      label: l10n.workspacePurchasing,
      pages: [
        if (erp.can(ErpArea.purchasing))
          MenuPage(path: '/erp/purchase', icon: Icons.space_dashboard_outlined, selected: Icons.space_dashboard, label: l10n.erpSalesOverview),
        if (erp.can(ErpArea.purchasing))
          MenuPage(path: '/erp/purchase/orders', icon: Icons.shopping_cart_outlined, selected: Icons.shopping_cart, label: l10n.erpPurchaseOrders),
        if (seesReceiving(erp))
          MenuPage(path: '/erp/purchase/receive', icon: Icons.inventory_outlined, selected: Icons.inventory, label: l10n.receiveTitle),
        if (erp.receipts)
          MenuPage(path: '/erp/purchase/receipts', icon: Icons.move_to_inbox_outlined, selected: Icons.move_to_inbox, label: l10n.erpReceipts),
        if (erp.receipts)
          MenuPage(path: '/erp/purchase/at-sea', icon: Icons.sailing_outlined, selected: Icons.sailing, label: l10n.atSeaTitle),
        if (erp.can(ErpArea.purchasing)) ...[
          MenuPage(path: '/erp/purchase/bills', icon: Icons.description_outlined, selected: Icons.description, label: l10n.erpVendorBills),
          MenuPage(path: '/erp/purchase/landed', icon: Icons.sailing_outlined, selected: Icons.sailing, label: l10n.erpLandedCosts),
          MenuPage(path: '/erp/purchase/vendors', icon: Icons.storefront_outlined, selected: Icons.storefront, label: l10n.erpVendors),
        ],
        // Phase 2 (2026-12-17): RFQs on the test database, min / max from sales.
        if (erp.of(ErpArea.purchasing) == ErpLevel.all) ...[
          MenuPage(path: '/erp/purchase/reorder', icon: Icons.stacked_bar_chart_outlined, selected: Icons.stacked_bar_chart, label: l10n.reorderTitle),
          MenuPage(path: '/erp/purchase/test', icon: Icons.science_outlined, selected: Icons.science, label: l10n.poTestTitle),
          // Vendor bills / vendors on the test database (2026-12-18).
          MenuPage(path: '/erp/purchase/test/bills', icon: Icons.receipt_long_outlined, selected: Icons.receipt_long, label: l10n.billTestTitle),
          MenuPage(path: '/erp/purchase/test/vendors', icon: Icons.add_business_outlined, selected: Icons.add_business, label: l10n.vendorTestTitle),
          // Landed costs and vendor payments on the test database (2026-12-19).
          MenuPage(path: '/erp/purchase/test/landed', icon: Icons.price_change_outlined, selected: Icons.price_change, label: l10n.landedTestTitle),
          MenuPage(path: '/erp/purchase/test/payments', icon: Icons.payments_outlined, selected: Icons.payments, label: l10n.payTestTitle),
        ],
      ],
    ),
    Workspace(
      id: 'more',
      icon: Icons.menu,
      selected: Icons.menu_open,
      label: l10n.more,
      pages: [MenuPage(path: '/more', icon: Icons.menu, selected: Icons.menu_open, label: l10n.more)],
    ),
  ];
  return [
    for (final w in all)
      if ([for (final p in w.pages) if (access.allowsLocation(me, p.path)) p] case final pages when pages.isNotEmpty)
        w.withPages(pages),
  ];
}

/// The open workspace's pages as tabs above the page (web).
class _WorkspaceTabs extends StatelessWidget {
  const _WorkspaceTabs({required this.pages, required this.location});

  final List<MenuPage> pages;
  final String location;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = pageFor(location, pages);
    return Material(
      color: scheme.surface,
      child: Container(
        height: 46,
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.dividerColor))),
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            for (final p in pages)
              _tab(context, p, selected: identical(p, current), scheme: scheme),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, MenuPage p, {required bool selected, required ColorScheme scheme}) {
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return InkWell(
      // Tapping the open tab goes back to its first screen.
      onTap: () => context.go(p.path),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: selected ? scheme.primary : Colors.transparent, width: 3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? p.selected : p.icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              p.label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The web side menu: one entry per workspace. Each person can put them in
/// their own order (2026-11-04, user request; workspaces since 2026-12-13):
/// "Edit menu" turns it into a drag list; Done saves `users/{uid}.menuOrder`
/// (workspace keys; an old saved page order carries over), Reset goes back
/// to the default order. A workspace opens on the page last used in it.
class _SideMenu extends ConsumerStatefulWidget {
  const _SideMenu({required this.workspaces, required this.location, required this.onSearch});

  /// Allowed workspaces in the default order.
  final List<Workspace> workspaces;
  final String location;
  final VoidCallback onSearch;

  @override
  ConsumerState<_SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends ConsumerState<_SideMenu> {
  /// The order being edited; null = not editing.
  List<Workspace>? _draft;

  /// Last page opened in each workspace (id → path), this session.
  final _last = <String, String>{};

  List<Workspace> _ordered(List<String>? saved) {
    final byKey = {for (final w in widget.workspaces) w.key: w};
    return [for (final k in orderWorkspaces(widget.workspaces, saved)) byKey[k]!];
  }

  Future<void> _save(List<Workspace> order) async {
    final me = ref.read(currentUserProvider).value;
    if (me == null) return;
    final toSave = menuOrderToSave(
      [for (final w in order) w.key],
      [for (final w in widget.workspaces) w.key],
      me.menuOrder,
    );
    setState(() => _draft = null);
    final messenger = ScaffoldMessenger.of(context);
    final text = AppLocalizations.of(context).menuOrderSaved;
    try {
      await ref.read(usersRepositoryProvider).setMenuOrder(me.id, toSave);
      messenger.showSnackBar(SnackBar(content: Text(text)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  /// Where a workspace opens: the page last used in it, else its first tab.
  String _target(Workspace w, List<String>? saved) {
    final last = _last[w.id];
    if (last != null && workspaceFor(last, widget.workspaces)?.id == w.id) return last;
    return orderedPages(w, saved).first.path;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value;
    final extended = MediaQuery.sizeOf(context).width >= 1200;
    final draft = _draft;
    if (draft != null) return _editor(context, l10n, draft);

    final items = _ordered(me?.menuOrder);
    final current = workspaceFor(widget.location, items);
    if (current != null) _last[current.id] = widget.location;
    final index = current == null ? null : items.indexWhere((w) => w.id == current.id);

    // Scrolls when the entries don't fit the window's height.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              extended: extended,
              labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              selectedIndex: index,
              leading: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Image.asset('assets/images/Regular.png', width: extended ? 140 : 56),
                  ),
                  Tooltip(
                    message: l10n.globalSearchTooltip,
                    child: extended
                        ? SizedBox(
                            width: 200,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(alignment: AlignmentDirectional.centerStart),
                              icon: const Icon(Icons.search),
                              label: Text(l10n.search),
                              onPressed: widget.onSearch,
                            ),
                          )
                        : IconButton.outlined(icon: const Icon(Icons.search), onPressed: widget.onSearch),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              // Pinned to the bottom (an Expanded inside the rail's own
              // column could leave it unseen).
              trailingAtBottom: true,
              trailing: me == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 12, top: 8),
                      child: extended
                          ? OutlinedButton.icon(
                              icon: const Icon(Icons.swap_vert),
                              label: Text(l10n.editMenu),
                              onPressed: () => setState(() => _draft = List.of(items)),
                            )
                          : Tooltip(
                              message: l10n.editMenu,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => setState(() => _draft = List.of(items)),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.swap_vert),
                                      Text(l10n.editMenu, style: Theme.of(context).textTheme.labelSmall),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
              onDestinationSelected: (i) {
                final w = items[i];
                // The open workspace again: its first tab.
                context.go(w.id == current?.id ? orderedPages(w, me?.menuOrder).first.path : _target(w, me?.menuOrder));
              },
              destinations: [
                for (final w in items)
                  NavigationRailDestination(
                    icon: Icon(w.icon),
                    selectedIcon: Icon(w.selected),
                    label: Text(w.label),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _editor(BuildContext context, AppLocalizations l10n, List<Workspace> draft) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(l10n.editMenu, style: theme.textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.editMenuHint, style: theme.textTheme.bodySmall),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ReorderableListView(
              buildDefaultDragHandles: false,
              onReorderItem: (from, to) => setState(() => draft.insert(to, draft.removeAt(from))),
              children: [
                for (final (i, item) in draft.indexed)
                  ReorderableDragStartListener(
                    key: ValueKey(item.key),
                    index: i,
                    child: Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      child: ListTile(
                        dense: true,
                        mouseCursor: SystemMouseCursors.grab,
                        leading: Icon(item.icon),
                        title: Text(item.label, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: const Icon(Icons.drag_indicator),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(icon: const Icon(Icons.check), label: Text(l10n.done), onPressed: () => _save(draft)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => setState(() => _draft = List.of(widget.workspaces)),
                        child: Text(l10n.resetToDefault, textAlign: TextAlign.center),
                      ),
                    ),
                    Expanded(
                      child: TextButton(onPressed: () => setState(() => _draft = null), child: Text(l10n.cancel)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The tabs' navigators side by side, so on phones a sideways swipe moves to
/// the next / previous tab (tapping still works). Swiping only works on a
/// tab's first screen: deeper screens have maps and sliders that need the
/// gesture. Wide screens keep a plain stack (side menu, no swiping).
class BranchPager extends ConsumerStatefulWidget {
  const BranchPager({super.key, required this.shell, required this.children});

  final StatefulNavigationShell shell;
  final List<Widget> children;

  @override
  ConsumerState<BranchPager> createState() => _BranchPagerState();
}

class _BranchPagerState extends ConsumerState<BranchPager> {
  static const _tabRoots = {'/', '/clients', '/visits', '/more'};
  late final _pages = PageController(initialPage: widget.shell.currentIndex);

  /// True while the pager follows a tab tap, so that move isn't taken for a swipe.
  bool _following = false;

  /// True while the pager's current scroll was started by a finger. Other
  /// scrolls (e.g. a menu's `Scrollable.ensureVisible`, which walks up into
  /// the pager) must not change the tab.
  bool _dragged = false;

  @override
  void didUpdateWidget(BranchPager old) {
    super.didUpdateWidget(old);
    // A tab was tapped (or a link opened another tab): show it without
    // sliding past the tabs in between.
    final index = widget.shell.currentIndex;
    if (_pages.hasClients && _pages.page?.round() != index) {
      _following = true;
      _pages.jumpToPage(index);
      _following = false;
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    if (MediaQuery.sizeOf(context).width >= wideLayoutWidth) {
      return IndexedStack(index: shell.currentIndex, children: widget.children);
    }
    // Swiping only when the tabs are the four branches in order (back-office
    // roles have no Clients / Visits tabs, a role may have them turned off,
    // a person may have chosen other tabs).
    final allTabs = canSwipeTabs([for (final t in myBottomTabs(ref, AppLocalizations.of(context))) t.path]);
    final atRoot = allTabs && _tabRoots.contains(shell.shellRouteContext.routerState.uri.path);
    // Switches tab once the swipe has settled, so the gesture isn't cut off
    // halfway by the other tab's screen.
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.depth != 0) return false;
        if (n is ScrollStartNotification) _dragged = n.dragDetails != null;
        if (n is! ScrollEndNotification) return false;
        // widget.shell, not the one captured at build: it has the current tab.
        final current = widget.shell.currentIndex;
        final page = _pages.page;
        final i = page?.round();
        if (_dragged && !_following && i != null && i != current) {
          widget.shell.goBranch(i);
        } else if (!_dragged && !_following && page != null && page != current) {
          // Moved without a swipe: put the current tab back in place.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _pages.hasClients) _pages.jumpToPage(widget.shell.currentIndex);
          });
        }
        _dragged = false;
        return false;
      },
      child: PageView(
        controller: _pages,
        physics: atRoot ? const PageScrollPhysics() : const NeverScrollableScrollPhysics(),
        children: [for (final child in widget.children) _KeepAlive(child: child)],
      ),
    );
  }
}

/// Keeps a tab's navigator (and its screens' state) while it's off screen.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
