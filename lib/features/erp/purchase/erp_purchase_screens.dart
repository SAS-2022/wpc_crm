import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/save_file.dart';
import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../../odoo/odoo_order_page.dart' show sharePdf;
import '../accounting/erp_accounting.dart' show AgingBucket, agingBucketLabel;
import '../accounting/erp_statements.dart' show StatementKind;
import '../accounting/erp_statements_screens.dart' show PartnerStatementBody;
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../kit/erp_record_page.dart';
import '../kit/erp_spec.dart';
import '../kit/erp_table.dart';
import '../products/erp_products_screen.dart' show ErpSyncButton;
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner;
import '../sales/erp_sales.dart';
import '../erp_access_providers.dart' show erpAccessProvider;
import 'erp_bill_screens.dart' show testBillActions;
import 'erp_bills.dart' show billFilesFolder, creditNotesOf, testBillsProvider;
import 'erp_landed.dart' show testLandedCostsProvider;
import 'erp_po.dart';
import 'erp_purchase.dart';
import 'erp_purchase_repository.dart';
import 'erp_receive.dart' show photosOf;
import 'erp_receive_screens.dart' show ReceivePhotos;
import 'erp_vendor_pay.dart' show billPayable;
import 'erp_vendor_pay_screens.dart' show showPayBillDialog;

// Purchasing workspace pages (ERP plan step 7, web, developer only for now):
// /erp/purchase (overview), /erp/purchase/orders(/:id),
// /erp/purchase/receipts(/:id), /erp/purchase/bills(/:id),
// /erp/purchase/landed(/:id), /erp/purchase/vendors(/:vendorKey).

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

Widget? _emptyState<T>(BuildContext context, AsyncValue<List<T>> v) {
  final l10n = AppLocalizations.of(context);
  if (v.isLoading && !v.hasValue) return const Center(child: CircularProgressIndicator());
  if (v.hasError && !v.hasValue) return Center(child: Text(l10n.odooFailed('${v.error}')));
  if ((v.value ?? const []).isEmpty) {
    return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.erpPurchaseFirstSync, textAlign: TextAlign.center)));
  }
  return null;
}

String _sar(BuildContext context, double v) => erpMoney(context, v, 'SAR');

// --- Overview ---------------------------------------------------------------------

class ErpPurchaseOverviewScreen extends ConsumerStatefulWidget {
  const ErpPurchaseOverviewScreen({super.key});

  @override
  ConsumerState<ErpPurchaseOverviewScreen> createState() => _OverviewState();
}

class _OverviewState extends ConsumerState<ErpPurchaseOverviewScreen> {
  int? _company;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ordersV = ref.watch(erpPurchaseOrdersProvider);
    final orders = ordersV.value ?? const <ErpPurchaseOrder>[];
    final receipts = ref.watch(erpReceiptsProvider).value ?? const <ErpDelivery>[];
    final bills = ref.watch(erpVendorBillsProvider).value ?? const <ErpVendorBill>[];
    final landed = ref.watch(erpLandedCostsProvider).value ?? const <ErpLandedCost>[];
    final meta = ref.watch(erpPurchaseMetaProvider).value;
    final today = _today();
    final companies = <int, String>{
      for (final o in orders)
        if (o.companyId != null && o.company.isNotEmpty) o.companyId!: o.company,
    };
    final ov = purchaseOverview(orders, receipts, bills, landed, today, companyId: _company);
    String money(double v) => _sar(context, v);
    String day(DateTime? d) => erpDay(context, d);

    final body = _emptyState(context, ordersV) ??
        LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 900;
          final cardWidth = wide ? (box.maxWidth - 64 - 16) / 2 : box.maxWidth - 16;
          Widget sized(Widget w) => SizedBox(width: cardWidth, child: w);
          return ListView(padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 8, vertical: 12), children: [
            if (companies.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Wrap(spacing: 6, runSpacing: 6, children: [
                  ChoiceChip(label: Text(l10n.erpAllCompanies), selected: _company == null, onSelected: (_) => setState(() => _company = null)),
                  for (final e in companies.entries)
                    ChoiceChip(label: Text(e.value), selected: _company == e.key, onSelected: (_) => setState(() => _company = e.key)),
                ]),
              ),
            Wrap(spacing: 12, runSpacing: 12, children: [
              _Kpi(l10n.erpPurchasedThisMonth, money(ov.purchasedThisMonth), '${l10n.erpNOrders(ov.ordersThisMonth)} · ${l10n.erpExclVat}',
                  onTap: () => context.go('/erp/purchase/orders')),
              _Kpi(l10n.erpToReceiveTitle, money(ov.toReceiveValue), l10n.erpNOrders(ov.toReceive.length),
                  tone: ov.toReceive.isEmpty ? null : ErpTone.waiting, onTap: () => context.go('/erp/purchase/orders?f=toReceive')),
              _Kpi(l10n.erpLateReceipts, '${ov.lateReceipts.length}', l10n.erpReadyReceiptsSub(ov.readyReceipts.length),
                  tone: ov.lateReceipts.isEmpty ? null : ErpTone.danger, onTap: () => context.go('/erp/purchase/receipts?f=late')),
              _Kpi(l10n.erpToBill, money(ov.toBillValue), l10n.erpNOrders(ov.toBill.length),
                  tone: ov.toBill.isEmpty ? null : ErpTone.waiting, onTap: () => context.go('/erp/purchase/orders?f=toBill')),
              _Kpi(l10n.erpWeOwe, money(ov.owed), l10n.erpWeOweSub, onTap: () => context.go('/erp/purchase/bills?f=unpaid')),
              _Kpi(l10n.odooOverdue, money(ov.overdue), l10n.erpNBills(ov.overdueBills.length),
                  tone: ov.overdue > 0 ? ErpTone.danger : null, onTap: () => context.go('/erp/purchase/bills?f=overdue')),
              _Kpi(l10n.erpLandedThisMonth, money(ov.landedThisMonth), '', onTap: () => context.go('/erp/purchase/landed')),
            ]),
            const SizedBox(height: 20),
            Text(l10n.erpPayablesTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _PayablesBar(buckets: ov.payables),
            const SizedBox(height: 16),
            Wrap(spacing: 16, runSpacing: 16, children: [
              sized(_ListCard(
                title: l10n.erpLateReceipts,
                count: ov.lateReceipts.length,
                viewAll: '/erp/purchase/receipts?f=late',
                rows: [for (final r in ov.lateReceipts.take(6)) _receiptTile(context, r)],
              )),
              sized(_ListCard(
                title: l10n.erpToReceiveTitle,
                count: ov.toReceive.length,
                viewAll: '/erp/purchase/orders?f=toReceive',
                rows: [
                  for (final o in ov.toReceive.take(6))
                    _orderTile(context, o, '${money(o.toReceiveSar)}\n${o.planned == null ? '' : day(o.planned)}', late: o.lateOn(today)),
                ],
              )),
              sized(_ListCard(
                title: l10n.erpOverdueBills,
                count: ov.overdueBills.length,
                viewAll: '/erp/purchase/bills?f=overdue',
                rows: [
                  for (final b in ov.overdueBills.take(6))
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.only(right: 8),
                      title: Text(b.vendor.isEmpty ? b.contact : b.vendor, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text([b.name, l10n.erpDueOn(day(b.due))].join(' · ')),
                      trailing: Text(money(b.residualSar), style: TextStyle(color: erpToneColor(context, ErpTone.danger), fontWeight: FontWeight.w600)),
                      onTap: () => context.push('/erp/purchase/bills/${b.id}'),
                    ),
                ],
              )),
              sized(_ListCard(
                title: l10n.erpRecentLandedCosts,
                count: ov.recentLanded.length,
                viewAll: '/erp/purchase/landed',
                rows: [
                  for (final c in ov.recentLanded.take(6))
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.only(right: 8),
                      title: Text(c.costTypes.isEmpty ? c.name : c.costTypes.join(', '), maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text([c.name, day(c.day), ...c.poNames].where((x) => x.isNotEmpty).join(' · ')),
                      trailing: Text(money(c.amount)),
                      onTap: () => context.push('/erp/purchase/landed/${c.id}'),
                    ),
                ],
              )),
              if (ov.rfqs.isNotEmpty)
                sized(_ListCard(
                  title: l10n.erpOpenRfqs,
                  count: ov.rfqs.length,
                  viewAll: '/erp/purchase/orders?f=rfq',
                  rows: [for (final o in ov.rfqs.take(6)) _orderTile(context, o, money(o.totalSar))],
                )),
            ]),
          ]);
        });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.workspacePurchasing),
        actions: [ErpSyncButton(syncedAt: meta?.orders, what: 'purchase_orders')],
      ),
      body: body,
    );
  }
}

Widget _orderTile(BuildContext context, ErpPurchaseOrder o, String trailing, {bool late = false}) => ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(right: 8),
      title: Text(o.vendor.isEmpty ? o.contact : o.vendor, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text([o.name, o.buyer].where((x) => x.isNotEmpty).join(' · ')),
      trailing: Text(trailing,
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: late ? erpToneColor(context, ErpTone.danger) : null)),
      onTap: () => context.push('/erp/purchase/orders/${o.id}'),
    );

Widget _receiptTile(BuildContext context, ErpDelivery r) => ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(right: 8),
      title: Text(r.customer.isEmpty ? r.contact : r.customer, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text([r.name, r.purchaseName.isEmpty ? r.origin : r.purchaseName, r.warehouse].where((x) => x.isNotEmpty).join(' · ')),
      trailing: Text(erpDay(context, r.scheduled), style: Theme.of(context).textTheme.bodySmall),
      onTap: () => context.push('/erp/purchase/receipts/${r.id}'),
    );

class _Kpi extends StatelessWidget {
  const _Kpi(this.label, this.value, this.sub, {this.tone, this.onTap});
  final String label, value, sub;
  final ErpTone? tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Phones (2026-12-21, user: overviews crowded): two a row, smaller
    // (the overview's ListView pads 8 a side, the Wrap spaces them 12).
    final screen = MediaQuery.sizeOf(context).width;
    final small = screen < 600;
    return SizedBox(
      width: small ? (screen - 16 - 12) / 2 - 0.5 : 220,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(small ? 10 : 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  maxLines: small ? 1 : null,
                  overflow: small ? TextOverflow.ellipsis : null,
                  style: (small ? theme.textTheme.labelMedium : theme.textTheme.labelLarge)?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(value,
                    style: (small ? theme.textTheme.titleMedium : theme.textTheme.headlineSmall)
                        ?.copyWith(fontWeight: FontWeight.w700, color: erpToneColor(context, tone))),
              ),
              if (sub.isNotEmpty)
                Text(sub, maxLines: small ? 1 : null, overflow: small ? TextOverflow.ellipsis : null, style: theme.textTheme.bodySmall),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.title, required this.count, required this.viewAll, required this.rows});
  final String title, viewAll;
  final int count;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('$title  ($count)', style: theme.textTheme.titleMedium)),
            if (count > 0) TextButton(onPressed: () => context.go(viewAll), child: Text(l10n.erpViewAll(count))),
          ]),
          if (rows.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l10n.erpNothingHere, style: theme.textTheme.bodySmall))
          else
            ...rows,
        ]),
      ),
    );
  }
}

/// What we owe vendors by how late it is.
class _PayablesBar extends StatelessWidget {
  const _PayablesBar({required this.buckets});
  final Map<AgingBucket, double> buckets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final positive = {for (final e in buckets.entries) e.key: e.value > 0 ? e.value : 0.0};
    final sum = positive.values.fold(0.0, (s, v) => s + v);
    Color colorOf(AgingBucket b) => switch (b) {
          AgingBucket.current => Colors.green.shade600,
          AgingBucket.d30 => Colors.amber.shade600,
          AgingBucket.d60 => Colors.orange.shade700,
          AgingBucket.d90 => Colors.deepOrange.shade600,
          AgingBucket.older => Colors.red.shade700,
        };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (sum > 0)
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 14,
            child: Row(children: [
              for (final b in AgingBucket.values)
                if (positive[b]! > 0) Expanded(flex: (positive[b]! / sum * 1000).round().clamp(1, 1000), child: Container(color: colorOf(b))),
            ]),
          ),
        ),
      const SizedBox(height: 8),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final b in AgingBucket.values)
          InkWell(
            onTap: () => context.go(b == AgingBucket.current ? '/erp/purchase/bills?f=unpaid' : '/erp/purchase/bills?f=overdue'),
            child: Container(
              width: 160,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: colorOf(b), width: 4)),
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(agingBucketLabel(l10n, b), style: theme.textTheme.labelMedium),
                Text(_sar(context, buckets[b] ?? 0), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
      ]),
    ]);
  }
}

// --- Lists ---------------------------------------------------------------------------

enum ErpPurchaseListKind { orders, receipts, bills, landed, vendors }

class ErpPurchaseListScreen extends ConsumerWidget {
  const ErpPurchaseListScreen({super.key, required this.kind, this.filter, this.query = ''});
  final ErpPurchaseListKind kind;
  final String? filter;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = _today();
    final meta = ref.watch(erpPurchaseMetaProvider).value;
    String day(DateTime? d) => erpDay(context, d);
    String money(double v, String c) => erpMoney(context, v, c);
    final initial = ErpView(query: query, filters: {?filter});
    final key = ValueKey('$kind$filter$query');

    final (String title, Widget body, DateTime? synced, String what) = switch (kind) {
      ErpPurchaseListKind.orders => (
          l10n.erpPurchaseOrders,
          _emptyState(context, ref.watch(erpPurchaseOrdersProvider)) ??
              ErpListView<ErpPurchaseOrder>(
                key: key,
                spec: purchaseOrderSpec(l10n, today: today, money: money, day: day),
                items: [for (final o in ref.watch(erpPurchaseOrdersProvider).value!) if (!o.gone) o],
                initialView: initial,
                onOpen: (o) => context.push('/erp/purchase/orders/${o.id}'),
              ),
          meta?.orders,
          'purchase_orders',
        ),
      ErpPurchaseListKind.receipts => (
          l10n.erpReceipts,
          _emptyState(context, ref.watch(erpReceiptsProvider)) ??
              ErpListView<ErpDelivery>(
                key: key,
                spec: receiptSpec(l10n, today: today, qty: (v) => erpQty(context, v), day: day),
                items: [for (final r in ref.watch(erpReceiptsProvider).value!) if (!r.gone) r],
                initialView: initial,
                onOpen: (r) => context.push('/erp/purchase/receipts/${r.id}'),
              ),
          meta?.receipts,
          'receipts',
        ),
      ErpPurchaseListKind.bills => (
          l10n.erpVendorBills,
          _emptyState(context, ref.watch(erpVendorBillsProvider)) ??
              ErpListView<ErpVendorBill>(
                key: key,
                spec: vendorBillSpec(l10n, today: today, money: money, day: day),
                items: [for (final b in ref.watch(erpVendorBillsProvider).value!) if (!b.gone) b],
                initialView: initial,
                onOpen: (b) => context.push('/erp/purchase/bills/${b.id}'),
              ),
          meta?.bills,
          'vendor_bills',
        ),
      ErpPurchaseListKind.landed => (
          l10n.erpLandedCosts,
          _emptyState(context, ref.watch(erpLandedCostsProvider)) ??
              ErpListView<ErpLandedCost>(
                key: key,
                spec: landedCostSpec(l10n, money: money, day: day),
                items: [for (final c in ref.watch(erpLandedCostsProvider).value!) if (!c.gone) c],
                initialView: initial,
                onOpen: (c) => context.push('/erp/purchase/landed/${c.id}'),
              ),
          meta?.landed,
          'landed_costs',
        ),
      ErpPurchaseListKind.vendors => (
          l10n.erpVendors,
          _emptyState(context, ref.watch(erpPurchaseOrdersProvider)) ?? _Vendors(key: key, initial: initial),
          meta?.orders,
          'purchase_orders',
        ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: [ErpSyncButton(syncedAt: synced, what: what)]),
      body: body,
    );
  }
}

class _Vendors extends ConsumerStatefulWidget {
  const _Vendors({super.key, required this.initial});
  final ErpView initial;

  @override
  ConsumerState<_Vendors> createState() => _VendorsState();
}

class _VendorsState extends ConsumerState<_Vendors> {
  // Purchased in this period (default 12 months); open amounts are today's.
  ErpPeriodKind _period = ErpPeriodKind.months12;
  DateTime? _from, _to;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = _today();
    final (from, to) = erpPeriodRange(ErpView(period: _period, from: _from, to: _to), today);
    final rows = vendorRows(
      ref.watch(erpPurchaseOrdersProvider).value ?? const [],
      ref.watch(erpVendorBillsProvider).value ?? const [],
      today,
      from: from,
      to: to,
    );
    return ErpListView<VendorRow>(
      spec: vendorSpec(l10n, money: (v) => _sar(context, v), day: (d) => erpDay(context, d)),
      items: rows,
      initialView: ErpView(query: widget.initial.query, filters: widget.initial.filters, period: _period, from: _from, to: _to),
      onPeriodChanged: (v) => setState(() {
        _period = v.period;
        _from = v.from;
        _to = v.to;
      }),
      onOpen: (v) => context.push('/erp/purchase/vendors/${v.key}'),
      summary: (_, _) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
        child: Text(l10n.erpVendorsHint, style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }
}

// --- Vendor page --------------------------------------------------------------------------

class ErpVendorScreen extends ConsumerWidget {
  const ErpVendorScreen({super.key, required this.vendorKey});
  final String vendorKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = _today();
    final orders = [
      for (final o in ref.watch(erpPurchaseOrdersProvider).value ?? const <ErpPurchaseOrder>[])
        if (!o.gone && (o.vendorId?.toString() ?? 'none') == vendorKey) o,
    ];
    final bills = [
      for (final b in ref.watch(erpVendorBillsProvider).value ?? const <ErpVendorBill>[])
        if (!b.gone && (b.vendorId?.toString() ?? 'none') == vendorKey) b,
    ];
    final row = vendorRows(orders, bills, today, from: DateTime(today.year - 1, today.month, today.day + 1)).firstOrNull;
    if (orders.isEmpty && bills.isEmpty) {
      return Scaffold(appBar: AppBar(), body: Center(child: ref.watch(erpPurchaseOrdersProvider).isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    final name = row?.vendor ?? (orders.isNotEmpty ? orders.first.vendor : bills.first.vendor);
    final vendorId = int.tryParse(vendorKey);
    String money(double v, String c) => erpMoney(context, v, c);
    String day(DateTime? d) => erpDay(context, d);
    return ErpRecordPage(
      number: name,
      party: [...?row?.buyers].join(' · '),
      amount: _sar(context, row?.purchasedSar ?? 0),
      statuses: [
        if ((row?.overdueSar ?? 0) > 0.005) ErpStatus('${l10n.odooOverdue} ${_sar(context, row!.overdueSar)}', ErpTone.danger),
        for (final c in row?.currencies ?? const <String>{}) if (c != 'SAR') ErpStatus(c, ErpTone.info),
      ],
      tiles: [
        ErpTile(l10n.erpPurchased12Months, _sar(context, row?.purchasedSar ?? 0)),
        ErpTile(l10n.erpColToReceiveSar, _sar(context, row?.toReceiveSar ?? 0)),
        ErpTile(l10n.erpColOwedSar, _sar(context, row?.owedSar ?? 0), tone: (row?.overdueSar ?? 0) > 0.005 ? ErpTone.danger : null),
        ErpTile(l10n.erpColLastOrder, day(row?.lastOrder)),
      ],
      actions: [
        if (vendorId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/accounting/statements/v/$vendorId'),
            icon: const Icon(Icons.open_in_new),
            label: Text(l10n.erpStatement),
          ),
      ],
      tabs: [
        ErpRecordTab(
          '${l10n.erpPurchaseOrders} (${orders.length})',
          ErpListView<ErpPurchaseOrder>(
            spec: purchaseOrderSpec(l10n, today: today, money: money, day: day),
            items: orders,
            onOpen: (o) => context.push('/erp/purchase/orders/${o.id}'),
          ),
        ),
        ErpRecordTab(
          '${l10n.erpVendorBills} (${bills.length})',
          ErpListView<ErpVendorBill>(
            spec: vendorBillSpec(l10n, today: today, money: money, day: day),
            items: bills,
            onOpen: (b) => context.push('/erp/purchase/bills/${b.id}'),
          ),
        ),
        if (vendorId != null) ErpRecordTab(l10n.erpStatement, PartnerStatementBody(kind: StatementKind.vendor, partnerId: vendorId)),
      ],
    );
  }
}

// --- Files attached in Odoo ----------------------------------------------------------------

class ErpFilesList extends StatefulWidget {
  const ErpFilesList({super.key, required this.files, this.groups = const {}});
  final List<ErpFile> files;

  /// Files grouped under a heading (e.g. "P00551", "BILL/…"): heading → files.
  final Map<String, List<ErpFile>> groups;

  @override
  State<ErpFilesList> createState() => _ErpFilesListState();
}

class _ErpFilesListState extends State<ErpFilesList> {
  final _busy = <int>{};

  Future<void> _open(ErpFile f) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy.add(f.id));
    try {
      final file = await fetchOdooAttachment(f.id);
      if (file == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.erpFileTooBig)));
        return;
      }
      if (f.isPdf) {
        await sharePdf(file.$3, file.$1);
      } else {
        saveBytes(file.$3, file.$1, file.$2);
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy.remove(f.id));
    }
  }

  String _size(int bytes) => bytes >= 1024 * 1024 ? '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB' : '${(bytes / 1024).ceil()} KB';

  Widget _tile(ErpFile f) => ListTile(
        dense: true,
        leading: Icon(f.isPdf ? Icons.picture_as_pdf_outlined : (f.isImage ? Icons.image_outlined : Icons.insert_drive_file_outlined)),
        title: Text(f.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text([_size(f.size), if (f.at != null) erpDay(context, f.at)].join(' · ')),
        trailing: _busy.contains(f.id)
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.download_outlined),
        onTap: _busy.contains(f.id) ? null : () => _open(f),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final groups = {if (widget.files.isNotEmpty) '': widget.files, ...widget.groups};
    if (groups.values.every((g) => g.isEmpty)) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.erpNoFiles, textAlign: TextAlign.center)));
    }
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      Text(l10n.erpFilesHint, style: theme.textTheme.bodySmall),
      for (final MapEntry(key: heading, value: files) in groups.entries)
        if (files.isNotEmpty) ...[
          if (heading.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(heading, style: theme.textTheme.titleSmall)),
          for (final f in files) _tile(f),
        ],
    ]);
  }
}

// --- Purchase order page -----------------------------------------------------------------

class ErpPurchaseOrderScreen extends ConsumerWidget {
  const ErpPurchaseOrderScreen({super.key, required this.orderId});
  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(erpPurchaseOrderProvider(orderId));
    final o = v.value;
    if (o == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    final today = _today();
    String money(double x, String c) => erpMoney(context, x, c);
    String day(DateTime? d) => erpDay(context, d);
    final receipts = [
      for (final r in ref.watch(erpReceiptsProvider).value ?? const <ErpDelivery>[])
        if (!r.gone && (r.purchaseId == o.id || o.receiptIds.contains(r.id))) r,
    ];
    final bills = [
      for (final b in ref.watch(erpVendorBillsProvider).value ?? const <ErpVendorBill>[])
        if (!b.gone && (o.billIds.contains(b.id) || b.poNames.contains(o.name))) b,
    ];
    final landed = landedCostsOfOrder(ref.watch(erpLandedCostsProvider).value ?? const [], o.id);
    final landedTotal = landed.where((c) => c.isDone).fold(0.0, (s, c) => s + c.amount);
    final billFiles = {for (final b in bills) if (b.files.isNotEmpty) b.name: b.files};
    return ErpRecordPage(
      number: o.name,
      party: [o.vendor, if (o.contact != o.vendor) o.contact, if (o.vendorRef.isNotEmpty) o.vendorRef].where((x) => x.isNotEmpty).join(' · '),
      amount: money(o.total, o.currency),
      stages: [
        ErpStage('draft', l10n.erpPoRfq),
        ErpStage('sent', l10n.erpPoRfqSent),
        ErpStage('purchase', l10n.erpPoOrder),
      ],
      stage: switch (o.state) { 'to approve' => 'sent', 'done' => 'purchase', final s => s },
      statuses: [
        ...purchaseStatuses(l10n, o, today).where((s) => s.label != purchaseStateLabel(l10n, o.state) || o.isCancelled),
        if (o.gone) ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger),
      ],
      tiles: [
        if (o.foreign) ErpTile(l10n.erpColTotalSar, _sar(context, o.totalSar)),
        ErpTile(l10n.erpColToReceiveSar, _sar(context, o.toReceiveSar), tone: o.lateOn(today) ? ErpTone.danger : null),
        ErpTile(l10n.erpColToBillSar, _sar(context, o.toBillSar)),
        if (landed.isNotEmpty) ErpTile(l10n.erpLandedCosts, _sar(context, landedTotal)),
        ErpTile(o.arrived != null ? l10n.erpFieldArrived : l10n.erpColExpected, day(o.arrived ?? o.planned), tone: o.lateOn(today) ? ErpTone.danger : null),
        ErpTile(l10n.erpColBuyer, o.buyer),
      ],
      actions: [
        _PurchasePdfButton(order: o),
        if (o.vendorId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/purchase/vendors/${o.vendorId}'),
            icon: const Icon(Icons.storefront_outlined),
            label: Text(l10n.erpOpenVendor),
          ),
      ],
      tabs: [
        ErpRecordTab(
          l10n.erpTabLines,
          ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            ErpTable<ErpPurchaseLine>(
              columns: purchaseLineColumns(l10n, o, money),
              rows: o.lines,
              totalsOf: o.lines,
              totalLabel: l10n.erpTotal,
            ),
          ]),
        ),
        ErpRecordTab('${l10n.erpReceipts} (${receipts.length})', ErpReceiptList(receipts: receipts)),
        ErpRecordTab(
          '${l10n.erpVendorBills} (${bills.length})',
          ErpListView<ErpVendorBill>(
            spec: vendorBillSpec(l10n, today: today, money: money, day: day),
            items: bills,
            onOpen: (b) => context.push('/erp/purchase/bills/${b.id}'),
          ),
        ),
        ErpRecordTab('${l10n.erpLandedCosts} (${landed.length})', _LandedList(costs: landed)),
        ErpRecordTab(
          '${l10n.erpTabFiles} (${o.files.length + billFiles.values.fold(0, (s, f) => s + f.length)})',
          ErpFilesList(files: o.files, groups: billFiles),
        ),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpColVendor, o.vendor),
            ErpField(l10n.erpColContact, o.contact),
            ErpField(l10n.erpFieldVendorRef, o.vendorRef),
            ErpField(l10n.erpFieldSource, o.origin),
            ErpField(l10n.erpFieldOrderDeadline, day(o.ordered)),
            ErpField(l10n.erpFieldConfirmed, day(o.approved)),
            ErpField(l10n.erpColExpected, day(o.planned)),
            if (o.arrived != null) ErpField(l10n.erpFieldArrived, day(o.arrived)),
            ErpField(l10n.erpColDeliverTo, o.deliverTo),
            ErpField(l10n.erpFieldIncoterm, o.incoterm),
            ErpField(l10n.erpColCurrency, o.currency),
            ErpField(l10n.odooUntaxed, money(o.untaxed, o.currency)),
            ErpField(l10n.odooTax, money(o.tax, o.currency)),
            ErpField(l10n.odooTotal, money(o.total, o.currency)),
            if (o.foreign) ErpField(l10n.erpColTotalSar, _sar(context, o.totalSar)),
            ErpField(l10n.odooCompany, o.company),
          ]),
        ),
      ],
    );
  }
}

/// Receipts of a purchase order; [test] = of a test RFQ / PO (test copy pages).
class ErpReceiptList extends StatelessWidget {
  const ErpReceiptList({super.key, required this.receipts, this.test = false});
  final List<ErpDelivery> receipts;
  final bool test;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (receipts.isEmpty) return Center(child: Text(l10n.erpNothingHere));
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      for (final r in receipts)
        ListTile(
          title: Text(r.name),
          subtitle: Text([erpDay(context, r.day), r.warehouse, erpQty(context, r.qty)].where((x) => x.isNotEmpty).join(' · ')),
          leading: r.isReturn ? Icon(Icons.assignment_return_outlined, color: Colors.orange.shade800) : null,
          trailing: Wrap(spacing: 4, children: [
            if (r.isReturn) ErpPill(ErpStatus(l10n.returnPill, ErpTone.waiting)),
            for (final s in deliveryStatuses(l10n, r, _today())) ErpPill(s),
          ]),
          onTap: () => context.push(test ? '/erp/purchase/test/receipts/${r.id}' : '/erp/purchase/receipts/${r.id}'),
        ),
    ]);
  }
}

class _LandedList extends StatelessWidget {
  const _LandedList({required this.costs, this.base});
  final List<ErpLandedCost> costs;

  /// Where a row opens (test copy: /erp/purchase/test/landed).
  final String? base;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (costs.isEmpty) return Center(child: Text(l10n.erpNothingHere));
    final total = costs.where((c) => c.isDone).fold(0.0, (s, c) => s + c.amount);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      for (final c in costs)
        ListTile(
          title: Text(c.costTypes.isEmpty ? c.name : c.costTypes.join(', ')),
          subtitle: Text([c.name, erpDay(context, c.day), c.billName].where((x) => x.isNotEmpty).join(' · ')),
          trailing: Text(_sar(context, c.amount)),
          onTap: () => context.push('${base ?? '/erp/purchase/landed'}/${c.id}'),
        ),
      const Divider(),
      ListTile(title: Text(l10n.erpTotal, style: const TextStyle(fontWeight: FontWeight.w700)), trailing: Text(_sar(context, total), style: const TextStyle(fontWeight: FontWeight.w700))),
    ]);
  }
}

class _PurchasePdfButton extends StatefulWidget {
  const _PurchasePdfButton({required this.order});
  final ErpPurchaseOrder order;

  @override
  State<_PurchasePdfButton> createState() => _PurchasePdfButtonState();
}

class _PurchasePdfButtonState extends State<_PurchasePdfButton> {
  bool _busy = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final pdf = await fetchOdooPurchasePdf(widget.order.id);
      if (pdf == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.odooNoPdfYet)));
        return;
      }
      await sharePdf(pdf.$2, pdf.$1);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final icon = _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.picture_as_pdf_outlined);
    if (!widget.order.hasPdf) {
      return Tooltip(message: l10n.odooNoPdfYet, child: OutlinedButton.icon(onPressed: null, icon: icon, label: Text(l10n.odooSharePdf)));
    }
    return OutlinedButton.icon(onPressed: _busy ? null : _share, icon: icon, label: Text(l10n.odooSharePdf));
  }
}

// --- Receipt page ----------------------------------------------------------------------------

/// `/erp/purchase/receipts/:id`; [test] = a receipt of a test RFQ / PO, on
/// the Odoo test copy (`/erp/purchase/test/receipts/:id`).
class ErpReceiptScreen extends ConsumerWidget {
  const ErpReceiptScreen({super.key, required this.receiptId, this.test = false});
  final int receiptId;
  final bool test;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(test ? erpTestReceiptProvider(receiptId) : erpReceiptProvider(receiptId));
    final d = v.value;
    if (d == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    final today = _today();
    String day(DateTime? x) => erpDay(context, x);
    final landed = [
      if (!test)
        for (final c in ref.watch(erpLandedCostsProvider).value ?? const <ErpLandedCost>[])
          if (!c.gone && c.receiptIds.contains(d.id)) c,
    ];
    final page = ErpRecordPage(
      logPath: test ? 'erp_test_receipts/${d.id}' : null,
      number: d.name,
      party: [d.customer, if (d.contact != d.customer) d.contact].where((x) => x.isNotEmpty).join(' · '),
      amount: erpQty(context, d.qty),
      stages: [
        ErpStage('draft', l10n.erpDeliveryDraft),
        ErpStage('confirmed', l10n.erpDeliveryWaiting),
        ErpStage('assigned', l10n.erpDeliveryReady),
        ErpStage('done', l10n.erpReceived),
      ],
      stage: d.state == 'waiting' ? 'confirmed' : d.state,
      statuses: [
        if (d.isCancelled) ErpStatus(l10n.odooStateCancelled, ErpTone.danger),
        if (d.lateOn(today)) ErpStatus(l10n.erpLate, ErpTone.danger),
        if (d.gone) ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger),
      ],
      tiles: [
        ErpTile(d.isDone ? l10n.erpFieldDoneAt : l10n.erpFieldScheduled, day(d.isDone ? d.doneAt : d.scheduled),
            tone: d.lateOn(today) ? ErpTone.danger : null),
        ErpTile(l10n.erpWarehouse, d.warehouse),
        ErpTile(l10n.odooColQty, erpQty(context, d.qty)),
        if (landed.isNotEmpty) ErpTile(l10n.erpLandedCosts, _sar(context, landed.where((c) => c.isDone).fold(0.0, (s, c) => s + c.amount))),
      ],
      actions: [
        if (d.purchaseId != null)
          OutlinedButton.icon(
            onPressed: () => context.push(test ? '/erp/purchase/test/${d.purchaseId}' : '/erp/purchase/orders/${d.purchaseId}'),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text(l10n.erpOpenOrder(d.purchaseName)),
          ),
      ],
      tabs: [
        ErpRecordTab(
          l10n.erpTabLines,
          ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            ErpTable<ErpDeliveryMove>(columns: deliveryMoveColumns(l10n, d), rows: d.moves, totalsOf: d.moves, totalLabel: l10n.erpTotal),
          ]),
        ),
        if (landed.isNotEmpty) ErpRecordTab('${l10n.erpLandedCosts} (${landed.length})', _LandedList(costs: landed)),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpFieldSource, d.origin),
            ErpField(l10n.erpFieldOperation, d.type),
            ErpField(l10n.erpFieldLocation, d.location),
            ErpField(l10n.erpFieldScheduled, day(d.scheduled)),
            if (d.doneAt != null) ErpField(l10n.erpFieldDoneAt, day(d.doneAt)),
            ErpField(l10n.erpColVendor, d.customer),
            ErpField(l10n.erpColContact, d.contact),
            ErpField(l10n.odooCompany, d.company),
            ErpField(l10n.erpFieldResponsible, d.responsible),
            ErpField(l10n.erpFieldBackorderOf, d.backorderOf),
          ]),
        ),
      ],
    );
    if (!test) return page;
    return Column(children: [const TestDatabaseBanner(), Expanded(child: page)]);
  }
}

// --- Vendor bill page ---------------------------------------------------------------------------

/// `/erp/purchase/bills/:id`; [test] = a bill of a test RFQ / PO, on the Odoo
/// test copy (`/erp/purchase/test/bills/:id`).
class ErpVendorBillScreen extends ConsumerWidget {
  const ErpVendorBillScreen({super.key, required this.billId, this.test = false});
  final int billId;
  final bool test;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(test ? erpTestVendorBillProvider(billId) : erpVendorBillProvider(billId));
    final b = v.value;
    if (b == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    final today = _today();
    String money(double x, String c) => erpMoney(context, x, c);
    String day(DateTime? d) => erpDay(context, d);
    final orders = [
      for (final o in ref.watch(test ? erpTestPurchaseOrdersProvider : erpPurchaseOrdersProvider).value ?? const <ErpPurchaseOrder>[])
        if (!o.gone && (o.billIds.contains(b.id) || (!test && b.poNames.contains(o.name)))) o,
    ];
    final landed = [
      for (final c in ref.watch(test ? testLandedCostsProvider : erpLandedCostsProvider).value ?? const <ErpLandedCost>[])
        if (!c.gone && c.billId == b.id) c,
    ];
    final foreign = b.currency != 'SAR';
    // Test copy: credit notes of this bill (2026-12-18).
    final notes = test && !b.refund ? creditNotesOf(b.id, ref.watch(testBillsProvider).value ?? const []) : const <ErpVendorBill>[];
    final access = ref.watch(erpAccessProvider);
    final canBill = access.canBill;
    final page = ErpRecordPage(
      logPath: test ? 'erp_test_vendor_bills/${b.id}' : null,
      number: b.shownName(l10n.erpDraft),
      party: [b.vendor, if (b.contact != b.vendor) b.contact, if (b.ref.isNotEmpty) b.ref].where((x) => x.isNotEmpty).join(' · '),
      amount: money(b.refund ? -b.total : b.total, b.currency),
      stages: [ErpStage('draft', l10n.erpDraft), ErpStage('posted', l10n.erpPosted)],
      stage: b.isCancelled ? null : b.state,
      statuses: [...billStatuses(l10n, b, today), if (b.gone) ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger)],
      tiles: [
        if (foreign) ErpTile(l10n.erpColTotalSar, _sar(context, b.totalSar)),
        ErpTile(l10n.erpColAmountDueSar, _sar(context, b.isOpen ? b.residualSar : 0), tone: b.overdueOn(today) ? ErpTone.danger : null),
        ErpTile(l10n.erpColBillDate, day(b.day)),
        ErpTile(l10n.erpColDue, day(b.due), tone: b.overdueOn(today) ? ErpTone.danger : null),
      ],
      actions: [
        // Edit / confirm / reset / cancel bills on the test copy (2026-12-18).
        if (test) ...testBillActions(context, ref, b),
        // Pay and landed costs on the test copy (2026-12-19), like Odoo's
        // "Register Payment" and "Create Landed Costs".
        if (test && access.canPayVendors && billPayable(b))
          FilledButton.icon(
            onPressed: () => showPayBillDialog(context, ref, b),
            icon: const Icon(Icons.payments_outlined),
            label: Text(l10n.payPay),
          ),
        if (test && access.canLand && b.waitsForLanded)
          FilledButton.tonalIcon(
            onPressed: () => context.push('/erp/purchase/test/landed/new?bill=${b.id}'),
            icon: const Icon(Icons.price_change_outlined),
            label: Text(l10n.landedCreate),
          ),
        if (test && b.reversedId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/purchase/test/bills/${b.reversedId}'),
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(l10n.billOpenReversed(b.reversedName)),
          ),
        for (final o in orders)
          OutlinedButton.icon(
            onPressed: () => context.push(test ? '/erp/purchase/test/${o.id}' : '/erp/purchase/orders/${o.id}'),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text(l10n.erpOpenOrder(o.name)),
          ),
        if (b.vendorId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/purchase/vendors/${b.vendorId}'),
            icon: const Icon(Icons.storefront_outlined),
            label: Text(l10n.erpOpenVendor),
          ),
      ],
      tabs: [
        ErpRecordTab(
          l10n.erpTabLines,
          ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            ErpTable<OdooLine>(
              columns: [
                ErpColumn(id: 'item', label: l10n.odooColItem, value: (l) => l.name,
                    secondary: (l) => [l.ref, l.decorCode].where((x) => x.isNotEmpty).join(' · ')),
                ErpColumn(id: 'qty', label: l10n.odooColQty, value: (l) => l.qty, kind: ErpKind.qty, width: 110, secondary: (l) => l.uom),
                ErpColumn(id: 'price', label: l10n.odooColPrice, value: (l) => l.priceUnit, kind: ErpKind.money, width: 120),
                ErpColumn(id: 'subtotal', label: l10n.odooColTotalValue, value: (l) => l.subtotal, kind: ErpKind.money, width: 140, total: true, bold: true),
              ],
              rows: b.lines,
              totalsOf: b.lines,
              totalLabel: l10n.erpTotal,
            ),
          ]),
        ),
        if (!test) ErpRecordTab('${l10n.erpTabFiles} (${b.files.length})', ErpFilesList(files: b.files)),
        // Test copy: the vendor's invoice / papers added from WPC (attached in Odoo).
        if (test)
          ErpRecordTab(
            '${l10n.erpTabFiles} (${b.photoData.length})',
            ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
              ReceivePhotos(
                saved: photosOf(b.photoData),
                pending: const [],
                canAdd: canBill && !b.gone,
                sendNow: true,
                title: l10n.billFilesTitle(b.photoData.length),
                hint: l10n.billFilesHint,
                hintLater: l10n.billFilesHintLater,
                folder: billFilesFolder,
                sendKind: 'bill.files',
                sendPayload: {'billId': b.id},
                onChanged: () {},
              ),
            ]),
          ),
        if (notes.isNotEmpty)
          ErpRecordTab(
            '${l10n.billCreditNotes} (${notes.length})',
            ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
              for (final n in notes)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment_return_outlined),
                    title: Text(n.shownName(l10n.erpDraft)),
                    subtitle: Text([day(n.day), if (n.ref.isNotEmpty) n.ref, n.isDraft ? l10n.erpDraft : l10n.erpPosted].join(' · ')),
                    trailing: Text(money(-n.total, n.currency), style: Theme.of(context).textTheme.titleSmall),
                    onTap: () => context.push('/erp/purchase/test/bills/${n.id}'),
                  ),
                ),
            ]),
          ),
        if (landed.isNotEmpty)
          ErpRecordTab('${l10n.erpLandedCosts} (${landed.length})', _LandedList(costs: landed, base: test ? '/erp/purchase/test/landed' : null)),
        if (b.payments.isNotEmpty)
          ErpRecordTab(
            '${l10n.payTabPayments} (${b.payments.length})',
            ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
              for (final p in b.payments)
                Card(
                  child: ListTile(
                    leading: Icon(p.credit ? Icons.assignment_return_outlined : Icons.payments_outlined),
                    title: Text(p.name),
                    subtitle: Text([day(p.day), p.journal].where((x) => x.isNotEmpty).join(' · ')),
                    trailing: Text(money(p.amount, b.currency), style: Theme.of(context).textTheme.titleSmall),
                    onTap: test && p.paymentId != null && !p.credit ? () => context.push('/erp/purchase/test/payments/${p.paymentId}') : null,
                  ),
                ),
            ]),
          ),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpColVendor, b.vendor),
            ErpField(l10n.erpColContact, b.contact),
            ErpField(l10n.erpFieldBillRef, b.ref),
            ErpField(l10n.erpFieldSource, b.origin),
            ErpField(l10n.erpFieldPaymentTerms, b.paymentTerm),
            ErpField(l10n.erpFieldJournal, b.journal),
            ErpField(l10n.erpColCurrency, b.currency),
            ErpField(l10n.odooTotal, money(b.total, b.currency)),
            if (foreign) ErpField(l10n.erpColTotalSar, _sar(context, b.totalSar)),
            ErpField(l10n.erpColBuyer, b.buyer),
            ErpField(l10n.odooCompany, b.company),
          ]),
        ),
      ],
    );
    if (!test) return page;
    return Column(children: [const TestDatabaseBanner(), Expanded(child: page)]);
  }
}

// --- Landed cost page -----------------------------------------------------------------------------

class ErpLandedCostScreen extends ConsumerWidget {
  const ErpLandedCostScreen({super.key, required this.costId});
  final int costId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(erpLandedCostsProvider);
    final c = (all.value ?? const <ErpLandedCost>[]).where((x) => x.id == costId).firstOrNull;
    if (c == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: all.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    String day(DateTime? d) => erpDay(context, d);
    final orders = [
      for (final o in ref.watch(erpPurchaseOrdersProvider).value ?? const <ErpPurchaseOrder>[])
        if (!o.gone && c.poIds.contains(o.id)) o,
    ];
    final bill = (ref.watch(erpVendorBillsProvider).value ?? const <ErpVendorBill>[]).where((b) => b.id == c.billId).firstOrNull;
    // The shipment's other costs (same purchase orders): customs, freight, clearance …
    final shipment = [
      for (final x in all.value ?? const <ErpLandedCost>[])
        if (!x.gone && x.id != c.id && x.poIds.any(c.poIds.contains)) x,
    ];
    final files = <String, List<ErpFile>>{
      for (final o in orders) if (o.files.isNotEmpty) o.name: o.files,
      if (bill != null && bill.files.isNotEmpty) bill.name: bill.files,
    };
    return ErpRecordPage(
      number: c.name,
      party: c.costTypes.join(', '),
      amount: _sar(context, c.amount),
      statuses: [
        if (!c.isDone) ErpStatus(c.isCancelled ? l10n.odooStateCancelled : l10n.erpDraft, c.isCancelled ? ErpTone.danger : ErpTone.neutral),
        if (c.poIds.isEmpty) ErpStatus(l10n.erpNoPurchaseOrder, ErpTone.waiting),
      ],
      tiles: [
        ErpTile(l10n.odooColDate, day(c.day)),
        ErpTile(l10n.erpPurchaseOrders, c.poNames.isEmpty ? '—' : c.poNames.join(', ')),
        ErpTile(l10n.erpReceipts, c.receiptNames.isEmpty ? '—' : c.receiptNames.join(', ')),
        if (shipment.isNotEmpty)
          ErpTile(l10n.erpShipmentTotal, _sar(context, [c, ...shipment].where((x) => x.isDone).fold(0.0, (s, x) => s + x.amount))),
      ],
      actions: [
        for (final o in orders)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/purchase/orders/${o.id}'),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text(l10n.erpOpenOrder(o.name)),
          ),
        for (final (i, id) in c.receiptIds.indexed)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/purchase/receipts/$id'),
            icon: const Icon(Icons.move_to_inbox_outlined),
            label: Text(c.receiptNames[i]),
          ),
        if (c.billId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/purchase/bills/${c.billId}'),
            icon: const Icon(Icons.description_outlined),
            label: Text(l10n.erpOpenBill),
          ),
      ],
      tabs: [
        ErpRecordTab(
          l10n.erpTabCosts,
          ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            for (final l in c.lines)
              ListTile(title: Text(l.name), subtitle: Text(l.split.isEmpty ? '' : l10n.erpSplitBy(l.split)), trailing: Text(_sar(context, l.amount))),
          ]),
        ),
        if (shipment.isNotEmpty) ErpRecordTab('${l10n.erpSameShipment} (${shipment.length})', _LandedList(costs: shipment)),
        ErpRecordTab('${l10n.erpTabFiles} (${files.values.fold(0, (s, f) => s + f.length)})', ErpFilesList(files: const [], groups: files)),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpColBill, c.billName),
            ErpField(l10n.erpFieldDescription, c.description),
            ErpField(l10n.odooCompany, c.company),
          ]),
        ),
      ],
    );
  }
}
