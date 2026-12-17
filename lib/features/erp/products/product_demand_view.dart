import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/erp_access.dart';
import '../../../l10n/app_localizations.dart';
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../kit/erp_spec.dart';
import '../kit/erp_table.dart';
import 'product_demand.dart';

/// "Reserved" + "Active quotations" tables under a product's stock table
/// (stock pop-up on the quotation form, product page Stock tab), each with a
/// total row. Customers only (no internal transfers). [warehouseId] = the
/// client's warehouse, shown in blue.
class ProductDemandSection extends ConsumerWidget {
  const ProductDemandSection({super.key, required this.productId, this.warehouseId, this.onOpen});
  final int productId;
  final int? warehouseId;

  /// Called before opening an order (e.g. to close the pop-up).
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final v = ref.watch(productDemandProvider(productId));
    final canOpen = ref.watch(erpAccessProvider).can(ErpArea.sales);
    final d = v.value;
    if (d == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: v.hasError
            ? Text(l10n.odooFailed('${v.error}'), style: small?.copyWith(color: theme.colorScheme.error))
            : Row(children: [
                const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 8),
                Text(l10n.demandReading, style: small),
              ]),
      );
    }
    void open(int id) {
      onOpen?.call();
      context.push('/erp/sales/orders/$id');
    }

    Widget title(String text) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 6),
          child: Text(text, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        );

    final reserved = d.forClients;
    final quotes = d.quotations;
    final uom = reserved.isNotEmpty ? reserved.first.uom : (quotes.isNotEmpty ? quotes.first.uom : '');
    final qtyLabel = uom.isEmpty ? l10n.odooColQty : l10n.demandColQty(uom);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      title(l10n.erpReserved),
      if (reserved.isEmpty)
        Text(l10n.demandNothingReserved, style: small)
      else
        ErpTable<ReservedFor>(
          columns: [
            ErpColumn(
              id: 'customer',
              label: l10n.erpColCustomer,
              value: (r) => r.hidden ? l10n.demandHiddenCustomer : r.customer,
              sortable: false,
            ),
            ErpColumn(id: 'order', label: l10n.demandColOrder, value: (r) => r.saleName, secondary: (r) => r.ref, width: 130, sortable: false),
            ErpColumn(
              id: 'wh',
              label: l10n.erpWarehouse,
              value: (r) => r.warehouse,
              width: 130,
              sortable: false,
              tone: (r) => warehouseId != null && r.warehouseId == warehouseId ? ErpTone.info : null,
            ),
            ErpColumn(id: 'day', label: l10n.odooColDate, value: (r) => r.day, kind: ErpKind.date, width: 100, sortable: false),
            ErpColumn(
              id: 'qty',
              label: qtyLabel,
              value: (r) => r.qty,
              kind: ErpKind.qty,
              width: 110,
              total: true,
              bold: true,
              sortable: false,
              secondary: (r) => !r.partial
                  ? ''
                  : r.demand > r.qty
                      ? l10n.demandPartialOf(erpQty(context, r.demand))
                      : l10n.demandPartial,
            ),
          ],
          rows: reserved,
          totalsOf: reserved,
          totalLabel: l10n.demandTotalReserved,
          onTap: canOpen ? (r) { if (!r.hidden && r.saleId != null) open(r.saleId!); } : null,
        ),
      title(l10n.demandActiveQuotes(quotes.length)),
      if (quotes.isEmpty)
        Text(l10n.demandNoQuotes, style: small)
      else
        ErpTable<QuotedIn>(
          columns: [
            ErpColumn(
              id: 'customer',
              label: l10n.erpColCustomer,
              value: (o) => o.hidden ? l10n.demandHiddenCustomer : o.customer,
              sortable: false,
            ),
            ErpColumn(id: 'name', label: l10n.demandColQuotation, value: (o) => o.name, width: 100, sortable: false),
            ErpColumn(id: 'sp', label: l10n.erpColSalesperson, value: (o) => o.salesperson, width: 140, sortable: false),
            ErpColumn(id: 'validity', label: l10n.demandColValidUntil, value: (o) => o.validity, kind: ErpKind.date, width: 100, sortable: false),
            ErpColumn(id: 'qty', label: qtyLabel, value: (o) => o.qty, kind: ErpKind.qty, width: 110, total: true, bold: true, sortable: false),
          ],
          rows: quotes,
          totalsOf: quotes,
          totalLabel: l10n.demandTotalQuoted,
          onTap: canOpen ? (o) { if (!o.hidden) open(o.orderId); } : null,
        ),
      if (d.at != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l10n.demandReadAt(DateFormat.Hm().format(d.at!)), style: small),
        ),
    ]);
  }
}
