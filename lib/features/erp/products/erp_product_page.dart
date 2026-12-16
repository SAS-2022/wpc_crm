import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../clients/clients_repository.dart';
import '../../odoo/sales_analytics.dart';
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../kit/erp_record_page.dart';
import '../kit/erp_spec.dart';
import '../kit/erp_table.dart';
import 'erp_product.dart';
import 'erp_products_repository.dart';
import 'product_demand_view.dart';

/// One product (`/erp/products/:id`): stock per warehouse, sales (last 24
/// months from the Sales analytics sums: by month and top customers),
/// details with prices and, when readable, cost.
class ErpProductPage extends ConsumerWidget {
  const ErpProductPage({super.key, required this.productId});
  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final products = ref.watch(erpProductsProvider);
    final p = ref.watch(erpProductsByIdProvider)[productId];
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: products.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNoProducts)),
      );
    }
    final meta = ref.watch(erpProductsMetaProvider).value ?? ErpProductsMeta.empty;
    final cost = ref.watch(erpProductCostProvider(productId)).value;
    String qty(double v) => '${erpQty(context, v)} ${p.uom}'.trim();
    final today = DateTime.now();

    return ErpRecordPage(
      number: p.ref.isEmpty ? p.name : p.ref,
      party: p.ref.isEmpty ? p.categoryShort : p.name,
      amount: erpMoney(context, p.price),
      statuses: [
        if (!p.active || p.gone) ErpStatus(l10n.erpArchived, ErpTone.neutral),
        if (p.service) ErpStatus(l10n.erpService, ErpTone.info),
        if (!p.saleOk) ErpStatus(l10n.erpNotForSale, ErpTone.neutral),
        if (p.outOfStock) ErpStatus(l10n.erpOutOfStock, ErpTone.danger),
      ],
      tiles: [
        if (p.storable) ...[
          ErpTile(l10n.erpOnHand, qty(p.total.onHand)),
          ErpTile(l10n.erpFree, qty(p.total.free), tone: p.outOfStock ? ErpTone.danger : null),
          if (p.total.reserved > 0) ErpTile(l10n.erpReserved, qty(p.total.reserved)),
          if (p.total.incoming > 0) ErpTile(l10n.erpIncoming, qty(p.total.incoming), tone: ErpTone.info),
          if (p.total.outgoing > 0) ErpTile(l10n.erpOutgoing, qty(p.total.outgoing)),
          ErpTile(l10n.erpForecast, qty(p.total.forecast)),
        ],
        if (cost != null && cost.cost > 0) ErpTile(l10n.erpCost, erpMoney(context, cost.cost)),
      ],
      tabs: [
        if (p.storable) ErpRecordTab(l10n.erpTabStock, _Stock(product: p, warehouses: meta.warehouses)),
        // Company-wide sales of the product: Sales level "all" (Analytics).
        if (ref.watch(erpAccessProvider).salesAll) ErpRecordTab(l10n.erpTabSales, _Sales(product: p)),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpColRef, p.ref),
            ErpField(l10n.erpColProduct, p.displayName.isEmpty ? p.name : p.displayName),
            ErpField(l10n.erpColCategory, p.categoryShort),
            ErpField(l10n.odooDecor, [p.decorCode, p.color].where((x) => x.isNotEmpty).join(' · ')),
            ErpField(l10n.erpColBrand, p.brand),
            ErpField(l10n.erpColUom, p.uom),
            ErpField(l10n.erpColBarcode, p.barcode),
            ErpField(l10n.odooColPrice, erpMoney(context, p.price)),
            for (final list in meta.pricelists)
              if (list.priceFor(p, today) case final price?) ErpField(list.name, erpMoney(context, price, list.currency)),
            if (cost != null) ...[
              ErpField(l10n.erpCost, cost.cost > 0 ? erpMoney(context, cost.cost) : ''),
              ErpField(l10n.erpVendorPrice, cost.vendorPrice > 0 ? erpMoney(context, cost.vendorPrice, '') : ''),
              ErpField(l10n.erpVendor, cost.vendor),
            ],
            ErpField(l10n.odooCompany, switch (p.company) { 1 => 'Wood Panels Co', 4 => 'WPC Service Center', _ => l10n.erpAllCompanies }),
          ]),
        ),
      ],
    );
  }
}

class _Stock extends StatelessWidget {
  const _Stock({required this.product, required this.warehouses});
  final ErpProduct product;
  final List<ErpWarehouse> warehouses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [for (final w in warehouses) if (product.stock[w.id] != null) (w, product.stock[w.id]!)];
    if (rows.isEmpty) return Center(child: Text(l10n.erpNoStock));
    final columns = <ErpColumn<(ErpWarehouse, ErpStock)>>[
      ErpColumn(id: 'wh', label: l10n.erpWarehouse, value: (r) => r.$1.name, secondary: (r) => r.$1.code),
      ErpColumn(id: 'onHand', label: l10n.erpOnHand, value: (r) => r.$2.onHand, kind: ErpKind.qty, width: 100, total: true),
      ErpColumn(id: 'reserved', label: l10n.erpReserved, value: (r) => r.$2.reserved, kind: ErpKind.qty, width: 100, total: true),
      ErpColumn(
        id: 'free',
        label: l10n.erpFree,
        value: (r) => r.$2.free,
        kind: ErpKind.qty,
        width: 100,
        total: true,
        bold: true,
        tone: (r) => r.$2.free <= 0 ? ErpTone.danger : null,
      ),
      ErpColumn(id: 'incoming', label: l10n.erpIncoming, value: (r) => r.$2.incoming, kind: ErpKind.qty, width: 100, total: true),
      ErpColumn(id: 'outgoing', label: l10n.erpOutgoing, value: (r) => r.$2.outgoing, kind: ErpKind.qty, width: 100, total: true),
      ErpColumn(id: 'forecast', label: l10n.erpForecast, value: (r) => r.$2.forecast, kind: ErpKind.qty, width: 100, total: true),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 760, maxWidth: 900),
          child: SizedBox(
            width: 900,
            child: ErpTable(columns: columns, rows: rows, totalsOf: rows, totalLabel: l10n.erpTotal),
          ),
        ),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ProductDemandSection(productId: product.id),
      ),
    ]);
  }
}

/// Monthly sales and the biggest buyers, from the Sales analytics copy.
class _Sales extends ConsumerStatefulWidget {
  const _Sales({required this.product});
  final ErpProduct product;

  @override
  ConsumerState<_Sales> createState() => _SalesState();
}

class _SalesState extends ConsumerState<_Sales> {
  late final Future<SalesData> _data = fetchSalesAnalytics();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final clients = ref.watch(clientsByIdProvider);
    return FutureBuilder<SalesData>(
      future: _data,
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text(l10n.odooFailed('${snap.error}')));
        if (!snap.hasData) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 8),
              Text(l10n.erpLoadingSales),
            ]),
          );
        }
        final data = snap.data!;
        final s = productSales(data, widget.product.id);
        if (s.customers.isEmpty) return Center(child: Text(l10n.erpNoSales24));
        final uom = widget.product.uom;
        final maxAmount = s.months.fold(0.0, (m, x) => x.amount > m ? x.amount : m);
        String customerName(ProductCustomer c) =>
            (c.clientId == null ? null : clients[c.clientId]?.name) ??
            data.partnerNames[c.partnerId] ??
            l10n.anUnknownPerson;

        return ListView(padding: const EdgeInsets.all(16), children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            ErpTile(l10n.erpSold24, erpMoney(context, s.amount)),
            ErpTile(l10n.erpQtySold, '${erpQty(context, s.qty)} $uom'),
            ErpTile(l10n.erpBuyers, '${s.customers.length}'),
          ]),
          const SizedBox(height: 16),
          Text(l10n.erpByMonth, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          for (final m in s.months.reversed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                SizedBox(width: 90, child: Text(erpDay(context, m.month).substring(3), style: theme.textTheme.bodySmall)),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: maxAmount <= 0 ? 0 : (m.amount / maxAmount).clamp(0.0, 1.0),
                      child: Container(height: 12, color: theme.colorScheme.primary.withValues(alpha: 0.6)),
                    ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: Text(
                    m.amount == 0 ? '–' : '${erpQty(context, m.qty)} $uom · ${erpMoney(context, m.amount)}',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ]),
            ),
          const SizedBox(height: 16),
          Text(l10n.erpTopCustomers, style: theme.textTheme.titleSmall),
          for (final c in s.customers.take(30))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(customerName(c)),
              subtitle: Text(l10n.erpBuyerLine(c.months.length, c.last == null ? '' : erpDay(context, c.last).substring(3))),
              trailing: Text('${erpQty(context, c.qty)} $uom · ${erpMoney(context, c.amount)}'),
              onTap: c.clientId == null ? null : () => context.push('/clients/${c.clientId}'),
            ),
        ]);
      },
    );
  }
}
