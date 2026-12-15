import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../../core/search_text.dart';
import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../clients/client_search.dart';
import '../clients/clients_repository.dart';
import '../erp/kit/erp_spec.dart' show erpQueryTokens;
import '../erp/products/erp_product.dart';
import '../erp/products/erp_products_repository.dart';
import '../erp/purchase/erp_purchase.dart';
import '../erp/purchase/erp_purchase_repository.dart';
import '../erp/accounting/erp_accounting.dart';
import '../erp/accounting/erp_accounting_repository.dart';
import '../erp/sales/erp_sales_repository.dart';
import '../odoo/odoo_client_data.dart';
import '../users/users_repository.dart';
import 'workspaces.dart';

// Global search (2026-12-13, ERP plan step 2; web): one box (side menu
// Search or Ctrl+K) that finds pages, clients and people. Each kind of
// result is a [GlobalSearchSource]; the ERP steps add theirs (products,
// orders, invoices, vendors) to [globalSearchSources].

/// One result row.
class GlobalSearchResult {
  const GlobalSearchResult({required this.icon, required this.title, this.subtitle = '', required this.path});

  final IconData icon;
  final String title;
  final String subtitle;
  final String path;
}

/// A group of results for the typed [query] (already trimmed, not empty).
/// [pages] = the pages the person may open.
typedef GlobalSearchSource = ({
  String Function(AppLocalizations l10n) title,
  List<GlobalSearchResult> Function(WidgetRef ref, AppUser me, String query, List<MenuPage> pages) find,
});

const _perGroup = 8;

/// Pages whose name matches.
List<GlobalSearchResult> searchPages(List<MenuPage> pages, String query) => [
      for (final p in pages)
        if (searchHas(p.label, query)) GlobalSearchResult(icon: p.icon, title: p.label, path: p.path),
    ].take(_perGroup).toList();

/// Clients matching like the Clients list search (name, other names, city,
/// contacts, phones, VAT, CR, salesperson); name matches first.
List<GlobalSearchResult> searchClients(List<Client> clients, Map<String, String> names, String query) {
  final q = ClientQuery(query);
  final hits = <(Client, SearchMatch)>[];
  for (final c in clients) {
    final m = searchClient(c, q, salesperson: names[c.assignedTo] ?? '');
    if (m != null) hits.add((c, m));
  }
  hits.sort((a, b) {
    final an = a.$2.name != null ? 0 : 1, bn = b.$2.name != null ? 0 : 1;
    return an != bn ? an - bn : a.$1.name.toLowerCase().compareTo(b.$1.name.toLowerCase());
  });
  return [
    for (final (c, m) in hits.take(_perGroup))
      GlobalSearchResult(
        icon: Icons.store_outlined,
        title: c.name,
        subtitle: [
          if (m.other != null) m.other!.text,
          if (c.city.isNotEmpty) c.city,
          ?names[c.assignedTo],
        ].join(' · '),
        path: '/clients/${c.id}',
      ),
  ];
}

/// The result groups, in this order. Add new kinds here.
final List<GlobalSearchSource> globalSearchSources = [
  (title: (l10n) => l10n.searchGroupPages, find: (ref, me, query, pages) => searchPages(pages, query)),
  (
    title: (l10n) => l10n.clients,
    find: (ref, me, query, pages) {
      // Only the sales team reads clients (security rules).
      if (!me.can.isSales || !pages.any((p) => p.path == '/clients')) return const [];
      final clients = ref.watch(clientsProvider).value ?? const <Client>[];
      final names = {for (final u in ref.watch(usersProvider).value ?? const <AppUser>[]) u.id: u.name};
      return searchClients(clients, names, query);
    },
  ),
  (
    title: (l10n) => l10n.searchGroupPeople,
    find: (ref, me, query, pages) {
      // The user form: those who manage users and have the Users page.
      if (!me.can.managesUsers || !pages.any((p) => p.path == '/users')) return const [];
      final users = ref.watch(usersProvider).value ?? const <AppUser>[];
      final q = ClientQuery(query);
      return [
        for (final u in users)
          if (u.active && (searchHas(u.name, query) || searchHas(u.email, query) || q.phoneRangesIn(u.phone).isNotEmpty))
            GlobalSearchResult(icon: Icons.person_outline, title: u.name, subtitle: u.position, path: '/users/${u.id}'),
      ].take(_perGroup).toList();
    },
  ),
  (
    title: (l10n) => l10n.workspaceProducts,
    find: (ref, me, query, pages) {
      // The Odoo product mirror (developer only until the access scopes).
      if (!pages.any((p) => p.path == '/erp/products')) return const [];
      return searchErpProducts(ref.watch(erpProductsProvider).value ?? const [], query);
    },
  ),
  (
    title: (l10n) => l10n.workspaceSales,
    find: (ref, me, query, pages) {
      // The Odoo sales mirror (developer only until the access scopes).
      if (!pages.any((p) => p.path == '/erp/sales/orders')) return const [];
      return searchErpOrders(ref.watch(erpSaleOrdersProvider).value ?? const [], query);
    },
  ),
  (
    title: (l10n) => l10n.workspaceAccounting,
    find: (ref, me, query, pages) {
      if (!pages.any((p) => p.path == '/erp/accounting/invoices')) return const [];
      final hits = [
        for (final v in ref.watch(erpInvoicesProvider).value ?? const <ErpInvoice>[])
          if (!v.gone && v.name.isNotEmpty && (searchHas(v.name, query) || searchHas(v.origin, query))) v,
      ]..sort((a, b) => (b.day ?? DateTime(0)).compareTo(a.day ?? DateTime(0)));
      return [
        for (final v in hits.take(_perGroup))
          GlobalSearchResult(
            icon: Icons.description_outlined,
            title: '${v.name} · ${v.customer.isEmpty ? v.contact : v.customer}',
            subtitle: [v.origin, '${v.total.toStringAsFixed(2)} ${v.currency}'].where((x) => x.isNotEmpty).join(' · '),
            path: '/erp/accounting/invoices/${v.id}',
          ),
      ];
    },
  ),
  (
    title: (l10n) => l10n.workspacePurchasing,
    find: (ref, me, query, pages) {
      if (!pages.any((p) => p.path == '/erp/purchase/orders')) return const [];
      final orders = [
        for (final o in ref.watch(erpPurchaseOrdersProvider).value ?? const <ErpPurchaseOrder>[])
          if (!o.gone && (searchHas(o.name, query) || searchHas(o.vendorRef, query) || searchHas(o.vendor, query))) o,
      ]..sort((a, b) => (b.ordered ?? DateTime(0)).compareTo(a.ordered ?? DateTime(0)));
      final bills = [
        for (final b in ref.watch(erpVendorBillsProvider).value ?? const <ErpVendorBill>[])
          if (!b.gone && b.name.isNotEmpty && (searchHas(b.name, query) || searchHas(b.ref, query))) b,
      ]..sort((a, b) => (b.day ?? DateTime(0)).compareTo(a.day ?? DateTime(0)));
      return [
        for (final o in orders.take(_perGroup))
          GlobalSearchResult(
            icon: Icons.shopping_cart_outlined,
            title: '${o.name} · ${o.vendor.isEmpty ? o.contact : o.vendor}',
            subtitle: [o.vendorRef, '${o.total.toStringAsFixed(2)} ${o.currency}'].where((x) => x.isNotEmpty).join(' · '),
            path: '/erp/purchase/orders/${o.id}',
          ),
        for (final b in bills.take(_perGroup))
          GlobalSearchResult(
            icon: Icons.description_outlined,
            title: '${b.name} · ${b.vendor.isEmpty ? b.contact : b.vendor}',
            subtitle: [b.ref, '${b.total.toStringAsFixed(2)} ${b.currency}'].where((x) => x.isNotEmpty).join(' · '),
            path: '/erp/purchase/bills/${b.id}',
          ),
      ].take(_perGroup).toList();
    },
  ),
];

/// Orders / quotations by number, customer reference or customer; number hits
/// first, newest first.
List<GlobalSearchResult> searchErpOrders(List<OdooOrder> orders, String query) {
  final hits = [
    for (final o in orders)
      if (!o.gone && (searchHas(o.name, query) || searchHas(o.customerRef, query) || searchHas(o.customer, query))) o,
  ]..sort((a, b) {
      final ra = searchHas(a.name, query) ? 0 : 1;
      final rb = searchHas(b.name, query) ? 0 : 1;
      if (ra != rb) return ra.compareTo(rb);
      return (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0));
    });
  return [
    for (final o in hits.take(_perGroup))
      GlobalSearchResult(
        icon: o.isQuotation ? Icons.request_quote_outlined : Icons.receipt_long_outlined,
        title: '${o.name} · ${o.customer.isEmpty ? o.contact : o.customer}',
        subtitle: [o.salesperson, '${o.total.toStringAsFixed(2)} ${o.currency}'].where((x) => x.isNotEmpty).join(' · '),
        path: '/erp/sales/orders/${o.id}',
      ),
  ];
}

/// Active products by reference, name, decor or barcode; reference hits first.
List<GlobalSearchResult> searchErpProducts(List<ErpProduct> products, String query) {
  // Word by word like the catalogue ("291 18mm" = decor 291, 18 mm thick).
  final tokens = erpQueryTokens(query);
  bool matches(ErpProduct p) {
    final text = foldSearch([p.ref, p.name, p.decorCode, p.barcode, p.brandName].join(' '));
    return tokens.every((t) => erpProductToken(p, t) ?? text.contains(t));
  }

  final hits = [
    for (final p in products)
      if (p.active && !p.gone && matches(p)) p,
  ]..sort((a, b) {
      final ra = searchHas(a.ref, query) ? 0 : 1;
      final rb = searchHas(b.ref, query) ? 0 : 1;
      return ra != rb ? ra.compareTo(rb) : a.name.compareTo(b.name);
    });
  return [
    for (final p in hits.take(_perGroup))
      GlobalSearchResult(
        icon: Icons.inventory_2_outlined,
        title: p.ref.isEmpty ? p.name : '[${p.ref}] ${p.name}',
        subtitle: [p.categoryShort, if (p.storable) '${p.total.free.toStringAsFixed(p.total.free % 1 == 0 ? 0 : 2)} ${p.uom}'].join(' · '),
        path: '/erp/products/${p.id}',
      ),
  ];
}

/// Opens the search over the current page; [pages] = the pages the person
/// may open (from the side menu).
Future<void> showGlobalSearch(BuildContext context, List<MenuPage> pages) => showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _GlobalSearchDialog(pages: pages),
    );

class _GlobalSearchDialog extends ConsumerStatefulWidget {
  const _GlobalSearchDialog({required this.pages});

  final List<MenuPage> pages;

  @override
  ConsumerState<_GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends ConsumerState<_GlobalSearchDialog> {
  final _text = TextEditingController();
  String _query = '';

  /// Highlighted row (arrow keys), among all results in order.
  int _active = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _open(GlobalSearchResult r) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(r.path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = ref.watch(currentUserProvider).value;
    final groups = <(String, List<GlobalSearchResult>)>[
      if (me != null && _query.isNotEmpty)
        for (final s in globalSearchSources)
          if (s.find(ref, me, _query, widget.pages) case final found when found.isNotEmpty) (s.title(l10n), found),
    ];
    final flat = [for (final (_, rows) in groups) ...rows];
    final active = flat.isEmpty ? -1 : _active.clamp(0, flat.length - 1);

    var index = 0;
    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 560),
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                setState(() => _active = flat.isEmpty ? 0 : (active + 1) % flat.length),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                setState(() => _active = flat.isEmpty ? 0 : (active - 1 + flat.length) % flat.length),
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _text,
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.globalSearchHint,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() {
                    _query = v.trim();
                    _active = 0;
                  }),
                  onSubmitted: (_) {
                    if (active >= 0) _open(flat[active]);
                  },
                ),
              ),
              if (_query.isNotEmpty && flat.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  child: Text(l10n.noMatches, style: theme.textTheme.bodyMedium),
                ),
              if (flat.isNotEmpty)
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 8),
                    children: [
                      for (final (title, rows) in groups) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: Text(title,
                              style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
                        ),
                        for (final r in rows)
                          Builder(builder: (context) {
                            final i = index++;
                            return ListTile(
                              dense: true,
                              selected: i == active,
                              selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                              leading: Icon(r.icon),
                              title: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: r.subtitle.isEmpty
                                  ? null
                                  : Text(r.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                              onTap: () => _open(r),
                            );
                          }),
                      ],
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
