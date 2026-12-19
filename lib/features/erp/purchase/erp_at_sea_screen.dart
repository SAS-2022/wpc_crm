import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../kit/erp_format.dart';
import '../products/erp_products_repository.dart' show erpProductsProvider;
import 'erp_at_sea.dart';
import 'erp_purchase_repository.dart' show erpReceiptsProvider;

/// `/erp/purchase/at-sea`: shipments on the way to Saudi Warehouse and the
/// products on them (see erp_at_sea.dart).
class ErpAtSeaScreen extends ConsumerStatefulWidget {
  const ErpAtSeaScreen({super.key});

  @override
  ConsumerState<ErpAtSeaScreen> createState() => _ErpAtSeaScreenState();
}

class _ErpAtSeaScreenState extends ConsumerState<ErpAtSeaScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rv = ref.watch(erpReceiptsProvider);
    final pv = ref.watch(erpProductsProvider);
    final now = DateTime.now();
    final ships = [
      for (final r in atSeaShipments(rv.value ?? const []))
        if (_q.isEmpty || searchHas('${r.name} ${r.purchaseName} ${r.origin} ${r.customer} ${r.products}', _q)) r,
    ];
    final products = [
      for (final p in atSeaProducts(pv.value ?? const []))
        if (_q.isEmpty || searchHas('${p.product.name} ${p.product.ref} ${p.product.decorCode} ${p.product.color} ${p.product.brandName}', _q)) p,
    ];
    final late = ships.where((r) => etaPassedDays(r, now) > 0).length;
    Widget loading(AsyncValue<Object?> v, Widget child) => v.isLoading && !v.hasValue ? const Center(child: CircularProgressIndicator()) : child;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.atSeaTitle),
          bottom: TabBar(tabs: [
            Tab(text: l10n.atSeaShipments(ships.length)),
            Tab(text: l10n.atSeaProducts(products.length)),
          ]),
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.atSeaHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              TextField(
                onChanged: (v) => setState(() => _q = v.trim()),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.atSeaSearch,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (late > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(l10n.atSeaLateCount(late), style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange.shade800)),
                ),
            ]),
          ),
          Expanded(
            child: TabBarView(children: [
              loading(
                rv,
                ships.isEmpty
                    ? Center(child: Text(l10n.atSeaNone))
                    : ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 24), children: [
                        for (final r in ships)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.sailing_outlined),
                              title: Text([r.name, if (r.purchaseName.isNotEmpty) r.purchaseName].join(' · ')),
                              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text([r.customer, l10n.atSeaQty(erpQty(context, r.qty))].where((s) => s.isNotEmpty).join(' · ')),
                                if (r.products.isNotEmpty) Text(r.products, maxLines: 2, overflow: TextOverflow.ellipsis),
                              ]),
                              trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Text(l10n.atSeaEta(erpDay(context, r.scheduled)), style: theme.textTheme.labelMedium),
                                if (etaPassedDays(r, now) > 0)
                                  Text(l10n.atSeaEtaPassed(etaPassedDays(r, now)),
                                      style: theme.textTheme.labelSmall?.copyWith(color: Colors.orange.shade800)),
                              ]),
                              onTap: () => context.push('/erp/purchase/receipts/${r.id}'),
                            ),
                          ),
                      ]),
              ),
              loading(
                pv,
                products.isEmpty
                    ? Center(child: Text(l10n.atSeaNone))
                    : ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 24), children: [
                        for (final p in products)
                          Card(
                            child: ListTile(
                              title: Text(p.product.name),
                              subtitle: Text([
                                p.product.brandName,
                                [p.product.decorCode, p.product.color].where((s) => s.isNotEmpty).join(' · '),
                              ].where((s) => s.isNotEmpty).join(' · ')),
                              trailing: Text('${erpQty(context, p.qty)} ${p.product.uom}', style: theme.textTheme.titleSmall),
                              onTap: () => context.push('/erp/products/${p.product.id}'),
                            ),
                          ),
                      ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
