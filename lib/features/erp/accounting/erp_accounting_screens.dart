import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../../odoo/odoo_order_page.dart' show sharePdf;
import '../../whatsapp/wa_send_doc.dart';
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../kit/erp_record_page.dart';
import '../kit/erp_spec.dart';
import '../kit/erp_table.dart';
import '../people/odoo_users.dart';
import '../products/erp_products_screen.dart' show ErpSyncButton;
import '../sales/erp_sales_repository.dart';
import 'erp_accounting.dart';
import 'erp_accounting_repository.dart';
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner, TestDocPdfButton;
import '../sales/erp_quotes.dart' show erpTestInvoiceProvider;

// Accounting workspace pages (ERP plan step 6, web, developer only for now):
// /erp/accounting (overview), /erp/accounting/invoices(/:id),
// /erp/accounting/payments(/:id), /erp/accounting/aging(/:customerKey)
// (?sp=<salesperson>, ?f=<filter>), /erp/accounting/collections,
// /erp/accounting/to-invoice (orders open on /erp/sales/orders/:id).

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

Widget? _emptyState<T>(BuildContext context, AsyncValue<List<T>> v) {
  final l10n = AppLocalizations.of(context);
  if (v.isLoading && !v.hasValue) return const Center(child: CircularProgressIndicator());
  if (v.hasError && !v.hasValue) return Center(child: Text(l10n.odooFailed('${v.error}')));
  if ((v.value ?? const []).isEmpty) {
    return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.erpAccountingFirstSync, textAlign: TextAlign.center)));
  }
  return null;
}

/// Aging rows with the CRM salesperson (shared by overview, aging, collections).
List<CustomerAging> _aging(WidgetRef ref, {int? companyId}) => customerAging(
      ref.watch(erpReceivablesProvider).value ?? const [],
      _today(),
      companyId: companyId,
      ownerOf: ref.watch(clientOwnerNameProvider),
    );

// --- Overview ---------------------------------------------------------------------

class ErpAccountingOverviewScreen extends ConsumerStatefulWidget {
  const ErpAccountingOverviewScreen({super.key});

  @override
  ConsumerState<ErpAccountingOverviewScreen> createState() => _OverviewState();
}

class _OverviewState extends ConsumerState<ErpAccountingOverviewScreen> {
  int? _company;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final itemsV = ref.watch(erpReceivablesProvider);
    final invoices = ref.watch(erpInvoicesProvider).value ?? const <ErpInvoice>[];
    final payments = ref.watch(erpPaymentsProvider).value ?? const <ErpPayment>[];
    final meta = ref.watch(erpAccountingMetaProvider).value;
    final items = itemsV.value ?? const <ErpReceivable>[];
    final companies = <int, String>{
      for (final i in items)
        if (i.companyId != null && i.company.isNotEmpty) i.companyId!: i.company,
    };
    final today = _today();
    final aging = _aging(ref, companyId: _company);
    final orders = ref.watch(erpSaleOrdersProvider).value ?? const <OdooOrder>[];
    final ov = accountingOverview(invoices, payments, aging, items, today, companyId: _company, orders: orders);
    String money(double v) => erpMoney(context, v);

    final body = _emptyState(context, itemsV) ??
        LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 900;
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
              _Kpi(l10n.erpReceivableTotal, money(ov.receivable), l10n.erpNCustomers(aging.length),
                  onTap: () => context.go('/erp/accounting/aging')),
              _Kpi(l10n.odooOverdue, money(ov.overdue), l10n.erpNCustomers(ov.topOverdue.length),
                  tone: ov.overdue > 0 ? ErpTone.danger : null, onTap: () => context.go('/erp/accounting/aging?f=overdue')),
              _Kpi(l10n.erpDueNext30, money(ov.dueNext30), '', onTap: () => context.go('/erp/accounting/invoices?f=unpaid')),
              _Kpi(l10n.erpInvoicedThisMonth, money(ov.invoicedThisMonth),
                  '${l10n.erpNInvoices(ov.invoiceCountThisMonth)} · ${l10n.erpExclVat}'
                  '${ov.creditNotesThisMonth > 0 ? '\n${l10n.erpCreditNotesSub(money(ov.creditNotesThisMonth))}' : ''}',
                  onTap: () => context.go('/erp/accounting/invoices')),
              _Kpi(l10n.erpCollectedThisMonth, money(ov.collectedThisMonth), l10n.erpNPayments(ov.paymentCountThisMonth),
                  onTap: () => context.go('/erp/accounting/payments')),
              _Kpi(l10n.erpToInvoiceTitle, money(ov.toInvoiceValue), '${l10n.erpNOrders(ov.toInvoice.length)} · ${l10n.erpExclVat}',
                  tone: ov.toInvoice.isEmpty ? null : ErpTone.waiting, onTap: () => context.go('/erp/accounting/to-invoice')),
              _Kpi(l10n.erpUnmatchedPayments, money(ov.unmatchedPayments), l10n.erpUnmatchedPaymentsSub,
                  onTap: () => context.go('/erp/accounting/payments?f=unmatched')),
            ]),
            const SizedBox(height: 20),
            Text(l10n.erpAgingTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _AgingBar(buckets: ov.buckets),
            if (ov.drafts > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l10n.erpDraftInvoicesNote(ov.drafts), style: theme.textTheme.bodySmall),
              ),
            const SizedBox(height: 16),
            Wrap(spacing: 16, runSpacing: 16, children: [
              SizedBox(
                width: wide ? (box.maxWidth - 64 - 16) * 0.6 : box.maxWidth - 16,
                child: _Card(
                  title: l10n.erpTopOverdue,
                  viewAll: ov.topOverdue.length > 8 ? ('/erp/accounting/aging?f=overdue', ov.topOverdue.length) : null,
                  children: [
                    for (final c in ov.topOverdue.take(8))
                      ListTile(
                        dense: true,
                        title: Text(c.customer.isEmpty ? l10n.erpNoCustomer : c.customer, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text([
                          c.salesperson,
                          if (c.oldestDue != null) l10n.erpOldestDue(erpDay(context, c.oldestDue)),
                        ].where((x) => x.isNotEmpty).join(' · ')),
                        trailing: Text(money(c.overdue), style: TextStyle(color: erpToneColor(context, ErpTone.danger), fontWeight: FontWeight.w600)),
                        onTap: () => context.push('/erp/accounting/aging/${c.key}'),
                      ),
                  ],
                ),
              ),
              SizedBox(
                width: wide ? (box.maxWidth - 64 - 16) * 0.4 : box.maxWidth - 16,
                child: _Card(
                  title: l10n.erpCollections,
                  viewAll: ('/erp/accounting/collections', collections(aging).length),
                  children: [
                    for (final r in collections(aging).take(8))
                      ListTile(
                        dense: true,
                        title: Text(r.salesperson.isEmpty ? '—' : r.salesperson),
                        subtitle: Text(l10n.erpNCustomers(r.customers.length)),
                        trailing: Text(money(r.overdue)),
                        onTap: () => context.go(Uri(path: '/erp/accounting/aging', queryParameters: {'sp': r.salesperson.isEmpty ? '—' : r.salesperson, 'f': 'overdue'}).toString()),
                      ),
                  ],
                ),
              ),
            ]),
          ]);
        });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.workspaceAccounting),
        actions: [ErpSyncButton(syncedAt: meta?.receivables, what: 'receivables')],
      ),
      body: body,
    );
  }
}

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

/// The five aging buckets as tiles with a proportional bar.
class _AgingBar extends StatelessWidget {
  const _AgingBar({required this.buckets});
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
            onTap: () => context.go(b == AgingBucket.older ? '/erp/accounting/aging?f=older' : '/erp/accounting/aging'),
            child: Container(
              width: 160,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: colorOf(b), width: 4)),
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(agingBucketLabel(l10n, b), style: theme.textTheme.labelMedium),
                Text(erpMoney(context, buckets[b] ?? 0), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
      ]),
    ]);
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children, this.viewAll});
  final String title;
  final List<Widget> children;

  /// (path, count).
  final (String, int)? viewAll;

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
            Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            if (viewAll case (final path, final n))
              TextButton(onPressed: () => context.go(path), child: Text(l10n.erpViewAll(n))),
          ]),
          if (children.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l10n.erpNothingHere, style: theme.textTheme.bodySmall))
          else
            ...children,
        ]),
      ),
    );
  }
}

// --- Lists -----------------------------------------------------------------------

enum ErpAccountingListKind { invoices, payments, aging, collections, toInvoice }

class ErpAccountingListScreen extends ConsumerWidget {
  const ErpAccountingListScreen({super.key, required this.kind, this.filter, this.query = '', this.salesperson});
  final ErpAccountingListKind kind;
  final String? filter;
  final String query;

  /// Aging: start filtered on this salesperson (`?sp=`).
  final String? salesperson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = _today();
    final meta = ref.watch(erpAccountingMetaProvider).value;
    String day(DateTime? d) => erpDay(context, d);
    final initial = ErpView(
      query: query,
      filters: {?filter},
      facets: {if (salesperson != null) 'salesperson': {salesperson!}},
    );
    final key = ValueKey('$kind$filter$query$salesperson');

    final (String title, Widget body, DateTime? synced, String what) = switch (kind) {
      ErpAccountingListKind.invoices => (
          l10n.erpInvoices,
          _emptyState(context, ref.watch(erpInvoicesProvider)) ??
              ErpListView<ErpInvoice>(
                key: key,
                spec: invoiceSpec(l10n, today: today, money: (v, c) => erpMoney(context, v, c), day: day, mine: ref.watch(myOdooUserIdProvider)),
                items: [for (final v in ref.watch(erpInvoicesProvider).value!) if (!v.gone) v],
                initialView: initial,
                onOpen: (v) => context.push('/erp/accounting/invoices/${v.id}'),
              ),
          meta?.invoices,
          'invoices',
        ),
      ErpAccountingListKind.payments => (
          l10n.erpPayments,
          _emptyState(context, ref.watch(erpPaymentsProvider)) ??
              ErpListView<ErpPayment>(
                key: key,
                spec: paymentSpec(l10n, money: (v, c) => erpMoney(context, v, c), day: day),
                items: [for (final p in ref.watch(erpPaymentsProvider).value!) if (!p.gone) p],
                initialView: initial,
                onOpen: (p) => context.push('/erp/accounting/payments/${p.id}'),
              ),
          meta?.payments,
          'payments',
        ),
      ErpAccountingListKind.aging => (
          l10n.erpAging,
          _emptyState(context, ref.watch(erpReceivablesProvider)) ??
              ErpListView<CustomerAging>(
                key: key,
                spec: agingSpec(l10n, money: (v) => erpMoney(context, v), day: day),
                items: _aging(ref),
                initialView: initial,
                onOpen: (c) => context.push('/erp/accounting/aging/${c.key}'),
              ),
          meta?.receivables,
          'receivables',
        ),
      ErpAccountingListKind.collections => (
          l10n.erpCollections,
          _emptyState(context, ref.watch(erpReceivablesProvider)) ?? const _Collections(),
          meta?.receivables,
          'receivables',
        ),
      ErpAccountingListKind.toInvoice => (
          l10n.erpToInvoiceTitle,
          _emptyState(context, ref.watch(erpSaleOrdersProvider)) ??
              ErpListView<OdooOrder>(
                key: key,
                spec: toInvoiceSpec(l10n, today: today, money: (v, c) => erpMoney(context, v, c), day: day, mine: ref.watch(myOdooUserIdProvider)),
                items: ordersToInvoice(ref.watch(erpSaleOrdersProvider).value!),
                initialView: initial,
                onOpen: (o) => context.push('/erp/sales/orders/${o.id}'),
                summary: (_, _) => Padding(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                  child: Text(l10n.erpToInvoiceHint, style: Theme.of(context).textTheme.bodySmall),
                ),
              ),
          ref.watch(erpSalesMetaProvider).value?.orders,
          'sale_orders',
        ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: [ErpSyncButton(syncedAt: synced, what: what)]),
      body: body,
    );
  }
}

class _Collections extends ConsumerStatefulWidget {
  const _Collections();

  @override
  ConsumerState<_Collections> createState() => _CollectionsState();
}

class _CollectionsState extends ConsumerState<_Collections> {
  // Collected in this period (default this month); overdue is always today's.
  ErpView _period = const ErpView(period: ErpPeriodKind.thisMonth);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = _today();
    final (from, to) = erpPeriodRange(_period, today);
    final ownerOf = ref.watch(clientOwnerNameProvider);
    final rows = collections(
      _aging(ref),
      payments: ref.watch(erpPaymentsProvider).value ?? const [],
      invoices: ref.watch(erpInvoicesProvider).value ?? const [],
      ownerOf: ownerOf,
      from: from,
      to: to,
    );
    String money(double v) => erpMoney(context, v);
    void open(CollectionRow r) => context.go(Uri(
          path: '/erp/accounting/aging',
          queryParameters: {'sp': r.salesperson.isEmpty ? '—' : r.salesperson, 'f': 'overdue'},
        ).toString());
    return ErpListView<CollectionRow>(
      spec: ErpListSpec<CollectionRow>(
        id: 'erp_collections',
        search: (r) => [r.salesperson, for (final c in r.customers) c.customer].join(' '),
        defaultSort: const ErpSort('overdue'),
        title: (r) => r.salesperson.isEmpty ? '—' : r.salesperson,
        amount: (r) => money(r.overdue),
        cardLines: (r) => [
          l10n.erpNCustomers(r.customers.length),
          '${l10n.erpColCollected}: ${money(r.collected)}',
        ],
        columns: [
          ErpColumn(id: 'salesperson', label: l10n.erpColSalesperson, value: (r) => r.salesperson.isEmpty ? '—' : r.salesperson, bold: true,
              secondary: (r) => [for (final c in r.customers.take(3)) c.customer].join(' · ')),
          ErpColumn(id: 'collected', label: l10n.erpColCollected, value: (r) => r.collected, kind: ErpKind.money, width: 140, total: true,
              tone: (r) => r.collected > 0 ? ErpTone.done : null),
          ErpColumn(id: 'payments', label: l10n.erpColPayments, value: (r) => r.paymentCount, kind: ErpKind.qty, width: 100, total: true),
          ErpColumn(id: 'customers', label: l10n.erpColCustomers, value: (r) => r.customers.length, kind: ErpKind.qty, width: 110, total: true),
          ErpColumn(id: 'older', label: l10n.erpColOver90, value: (r) => r.older, kind: ErpKind.money, width: 140, total: true,
              tone: (r) => r.older > 0 ? ErpTone.danger : null),
          ErpColumn(id: 'overdue', label: l10n.odooOverdue, value: (r) => r.overdue, kind: ErpKind.money, width: 140, total: true, bold: true),
          ErpColumn(id: 'total', label: l10n.erpColTotalDue, value: (r) => r.total, kind: ErpKind.money, width: 140, total: true),
        ],
      ),
      items: rows,
      initialView: _period,
      onPeriodChanged: (v) => setState(() => _period = ErpView(period: v.period, from: v.from, to: v.to)),
      onOpen: open,
      summary: (_, _) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
        child: Text(l10n.erpCollectionsPeriodHint, style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }
}

// --- Customer (aging detail) --------------------------------------------------------

class ErpCustomerAgingScreen extends ConsumerWidget {
  const ErpCustomerAgingScreen({super.key, required this.customerKey});
  final String customerKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = _today();
    final v = ref.watch(erpReceivablesProvider);
    final row = [for (final c in _aging(ref)) if (c.key == customerKey) c].firstOrNull;
    if (row == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNothingHere)),
      );
    }
    String money(double x) => erpMoney(context, x);
    return ErpRecordPage(
      number: row.customer.isEmpty ? l10n.erpNoCustomer : row.customer,
      party: [row.salesperson, ...row.companies].where((x) => x.isNotEmpty).join(' · '),
      amount: money(row.total),
      statuses: [
        if (row.overdue > 0) ErpStatus('${l10n.odooOverdue} ${money(row.overdue)}', ErpTone.danger),
        if (row.clientId == null) ErpStatus(l10n.erpNotLinkedClient, ErpTone.neutral),
      ],
      tiles: [
        for (final b in AgingBucket.values)
          ErpTile(agingBucketLabel(l10n, b), money(row.bucket(b)), tone: b == AgingBucket.older && row.bucket(b) > 0 ? ErpTone.danger : null),
      ],
      actions: [
        if (row.customerId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/accounting/statements/c/${row.customerId}'),
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(l10n.erpStatement),
          ),
        if (row.clientId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/clients/${row.clientId}'),
            icon: const Icon(Icons.store_outlined),
            label: Text(l10n.erpOpenClient),
          ),
      ],
      tabs: [
        ErpRecordTab(
          '${l10n.erpOpenItems} (${row.items.length})',
          ErpListView<ErpReceivable>(
            spec: receivableItemSpec(l10n, today: today, money: money, day: (d) => erpDay(context, d)),
            items: row.items,
            tableWidth: 640,
            sidePadding: 8,
            onOpen: (i) {
              if (i.isInvoice && i.moveId != null) context.push('/erp/accounting/invoices/${i.moveId}');
            },
          ),
        ),
      ],
    );
  }
}

// --- Record pages -------------------------------------------------------------------

/// [test] = an invoice of a quotation written from WPC, on the Odoo test copy
/// (`/erp/sales/test/invoices/:id`): its PDF from there, no payments tab.
class ErpInvoiceScreen extends ConsumerWidget {
  const ErpInvoiceScreen({super.key, required this.invoiceId, this.test = false});
  final int invoiceId;
  final bool test;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(test ? erpTestInvoiceProvider(invoiceId) : erpInvoiceProvider(invoiceId));
    final inv = v.value;
    if (inv == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    final today = _today();
    String day(DateTime? d) => erpDay(context, d);
    String money(double x) => erpMoney(context, x, inv.currency);
    final payments = test ? const <ErpPayment>[] : ref.watch(erpInvoicePaymentsProvider(invoiceId)).value ?? const <ErpPayment>[];
    final orderId = test ? inv.testOrderId : ref.watch(erpOrderIdByNameProvider(inv.origin)).value;
    final page = ErpRecordPage(
      number: inv.name.isEmpty ? l10n.erpDeliveryDraft : inv.name,
      party: [inv.customer, if (inv.contact != inv.customer) inv.contact].where((x) => x.isNotEmpty).join(' · '),
      amount: money(inv.total),
      stages: [ErpStage('draft', l10n.erpDeliveryDraft), ErpStage('posted', l10n.erpPosted)],
      stage: inv.state,
      statuses: [...invoiceStatuses(l10n, inv, today), if (inv.gone) ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger)],
      tiles: [
        ErpTile(l10n.odooUntaxed, money(inv.untaxed)),
        ErpTile(l10n.odooVat, money(inv.tax)),
        ErpTile(l10n.odooTotal, money(inv.total)),
        if (inv.isOpen) ErpTile(l10n.erpColAmountDue, money(inv.residual), tone: inv.overdueOn(today) ? ErpTone.danger : ErpTone.waiting),
      ],
      actions: [
        if (test)
          TestDocPdfButton(delivery: false, id: inv.id, enabled: inv.state == 'posted')
        else
          _InvoicePdfButton(invoice: inv),
        // WhatsApp (2026-12-21): confirmed invoices with the invoice template.
        if (!test && inv.isPosted && !inv.refund && inv.hasPdf)
          WaSendDocButton(
            request: () => WaSendDocRequest(
              key: 'invoice',
              clientId: inv.clientId,
              customer: inv.customer,
              values: [inv.name, waDay(inv.day), waMoney(inv.total, inv.currency)],
              fileName: '${inv.name.replaceAll('/', '_')}.pdf',
              loadPdf: () async => (await fetchOdooInvoicePdf(inv.id))?.$2,
            ),
          ),
        if (orderId != null)
          OutlinedButton.icon(
            onPressed: () => context.push(test ? '/erp/sales/test/$orderId' : '/erp/sales/orders/$orderId'),
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(l10n.erpOpenOrder(inv.origin)),
          ),
        if (inv.clientId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/clients/${inv.clientId}'),
            icon: const Icon(Icons.store_outlined),
            label: Text(l10n.erpOpenClient),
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
                ErpColumn(id: 'discount', label: l10n.odooColDiscount, value: (l) => l.discount, kind: ErpKind.percent, width: 90),
                ErpColumn(id: 'subtotal', label: l10n.odooColTotalValue, value: (l) => l.subtotal, kind: ErpKind.money, width: 140, total: true, bold: true),
              ],
              rows: inv.lines,
              totalsOf: inv.lines,
              totalLabel: l10n.erpTotal,
            ),
          ]),
        ),
        if (payments.isNotEmpty)
          ErpRecordTab(
            '${l10n.erpPayments} (${payments.length})',
            ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
              for (final p in payments)
                ListTile(
                  title: Text(p.name),
                  subtitle: Text([day(p.day), p.journal, p.memo].where((x) => x.isNotEmpty).join(' · ')),
                  trailing: Text(erpMoney(context, p.signed, p.currency)),
                  onTap: () => context.push('/erp/accounting/payments/${p.id}'),
                ),
            ]),
          ),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.odooColDate, day(inv.day)),
            ErpField(l10n.erpFieldDue, day(inv.due), tone: inv.overdueOn(today) ? ErpTone.danger : null),
            ErpField(l10n.erpFieldPaymentTerm, inv.paymentTerm),
            ErpField(l10n.erpColCustomer, inv.customer),
            ErpField(l10n.erpColContact, inv.contact),
            ErpField(l10n.erpColSalesperson, inv.salesperson),
            ErpField(l10n.erpColSource, inv.origin),
            ErpField(l10n.erpFieldCustomerRef, inv.ref),
            ErpField(l10n.odooCompany, inv.company),
            ErpField(l10n.erpColJournal, inv.journal),
            ErpField(l10n.erpFieldReversedOf, inv.reversedOf),
          ]),
        ),
      ],
    );
    if (!test) return page;
    return Column(children: [const TestDatabaseBanner(), Expanded(child: page)]);
  }
}

class _InvoicePdfButton extends StatefulWidget {
  const _InvoicePdfButton({required this.invoice});
  final ErpInvoice invoice;

  @override
  State<_InvoicePdfButton> createState() => _InvoicePdfButtonState();
}

class _InvoicePdfButtonState extends State<_InvoicePdfButton> {
  bool _busy = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final pdf = await fetchOdooInvoicePdf(widget.invoice.id);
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
    final icon = _busy
        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
        : const Icon(Icons.picture_as_pdf_outlined);
    if (!widget.invoice.hasPdf) {
      return Tooltip(message: l10n.odooNoPdfYet, child: OutlinedButton.icon(onPressed: null, icon: icon, label: Text(l10n.odooSharePdf)));
    }
    return OutlinedButton.icon(onPressed: _busy ? null : _share, icon: icon, label: Text(l10n.odooSharePdf));
  }
}

class ErpPaymentScreen extends ConsumerWidget {
  const ErpPaymentScreen({super.key, required this.paymentId});
  final int paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(erpPaymentProvider(paymentId));
    final p = v.value;
    if (p == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    final statuses = paymentSpec(l10n, money: (x, c) => '', day: (d) => '').statuses!(p);
    return ErpRecordPage(
      number: p.name,
      party: [p.customer, if (p.contact != p.customer) p.contact].where((x) => x.isNotEmpty).join(' · '),
      amount: erpMoney(context, p.signed, p.currency),
      statuses: [...statuses, if (p.gone) ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger)],
      tiles: [
        ErpTile(l10n.odooColDate, erpDay(context, p.day)),
        ErpTile(l10n.erpColJournal, p.journal),
        ErpTile(l10n.erpColAmount, erpMoney(context, p.signed, p.currency)),
      ],
      actions: [
        if (p.clientId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/clients/${p.clientId}'),
            icon: const Icon(Icons.store_outlined),
            label: Text(l10n.erpOpenClient),
          ),
      ],
      tabs: [
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.odooColDate, erpDay(context, p.day)),
            ErpField(l10n.erpColCustomer, p.customer),
            ErpField(l10n.erpColContact, p.contact),
            ErpField(l10n.erpColJournal, p.journal),
            ErpField(l10n.erpFieldMethod, p.method),
            ErpField(l10n.erpColMemo, p.memo),
            ErpField(l10n.odooCompany, p.company),
          ]),
        ),
        if (p.invoices.isNotEmpty)
          ErpRecordTab(
            '${l10n.erpPaidInvoices} (${p.invoices.length})',
            ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
              for (final i in p.invoices)
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(i.name.isEmpty ? '#${i.id}' : i.name),
                  onTap: () => context.push('/erp/accounting/invoices/${i.id}'),
                ),
            ]),
          ),
      ],
    );
  }
}
