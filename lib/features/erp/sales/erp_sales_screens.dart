import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../accounting/invoice_pdfs.dart';
import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../../odoo/odoo_order_page.dart';
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../kit/erp_record_page.dart';
import '../kit/erp_spec.dart';
import '../kit/erp_table.dart';
import '../products/erp_products_screen.dart' show ErpSyncButton;
import '../people/odoo_users.dart';
import 'erp_quote_screens.dart' show TestDatabaseBanner, TestDocPdfButton;
import 'erp_quotes.dart' show erpTestDeliveryProvider;
import 'erp_sales.dart';
import 'erp_sales_repository.dart';

// Sales workspace pages (ERP plan step 5, web, developer only for now):
// /erp/sales (overview), /erp/sales/quotations, /erp/sales/orders,
// /erp/sales/deliveries (?f=<filter id> ticks a filter), and the record pages
// /erp/sales/orders/:id, /erp/sales/deliveries/:id.

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// While the mirror is still empty (first read running) or loading.
Widget? _emptyState<T>(BuildContext context, AsyncValue<List<T>> v) {
  if (v.isLoading && !v.hasValue) return const Center(child: CircularProgressIndicator());
  if (v.hasError && !v.hasValue) return Center(child: Text(AppLocalizations.of(context).odooFailed('${v.error}')));
  if ((v.value ?? const []).isEmpty) {
    return Center(
      child: Padding(padding: const EdgeInsets.all(24), child: Text(AppLocalizations.of(context).erpFirstSync, textAlign: TextAlign.center)),
    );
  }
  return null;
}

// --- Overview -----------------------------------------------------------------

class ErpSalesOverviewScreen extends ConsumerStatefulWidget {
  const ErpSalesOverviewScreen({super.key});

  @override
  ConsumerState<ErpSalesOverviewScreen> createState() => _ErpSalesOverviewScreenState();
}

class _ErpSalesOverviewScreenState extends ConsumerState<ErpSalesOverviewScreen> {
  int? _company;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ordersV = ref.watch(erpSaleOrdersProvider);
    final deliveries = ref.watch(erpDeliveriesProvider).value ?? const <ErpDelivery>[];
    final meta = ref.watch(erpSalesMetaProvider).value;
    final orders = ordersV.value ?? const <OdooOrder>[];
    final companies = <int, String>{
      for (final o in orders)
        if (o.companyId != null && o.company.isNotEmpty) o.companyId!: o.company,
    };
    final today = _today();
    final ov = salesOverview(orders, deliveries, today, companyId: _company);
    String money(double v) => erpMoney(context, v);
    String day(DateTime? d) => erpDay(context, d);

    final body = _emptyState(context, ordersV) ??
        LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 900;
          // Phones (2026-12-21, user: the overview was crowded): KPIs two a
          // row, companies on one scrolling row, shorter cards.
          final phone = box.maxWidth < 600;
          final cardWidth = wide ? (box.maxWidth - 64 - 16) / 2 : box.maxWidth - 16;
          Widget sized(Widget w) => SizedBox(width: cardWidth, child: w);
          final companyChips = [
            ChoiceChip(label: Text(l10n.erpAllCompanies), selected: _company == null, onSelected: (_) => setState(() => _company = null)),
            for (final e in companies.entries)
              ChoiceChip(label: Text(e.value), selected: _company == e.key, onSelected: (_) => setState(() => _company = e.key)),
          ];
          return ListView(padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 8, vertical: 12), children: [
            if (companies.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: phone
                    ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [for (final c in companyChips) Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: c)]),
                      )
                    : Wrap(spacing: 6, runSpacing: 6, children: companyChips),
              ),
            Wrap(spacing: phone ? 8 : 12, runSpacing: phone ? 8 : 12, children: [
              for (final k in <_Kpi>[
              _Kpi(l10n.erpQuotedThisMonth, money(ov.quotedValue), '${l10n.erpNQuotations(ov.quotedCount)} · ${l10n.erpExclVat}',
                  onTap: () => context.go('/erp/sales/quotations')),
              _Kpi(l10n.erpOrderedThisMonth, money(ov.orderedValue), '${l10n.erpNOrders(ov.orderedCount)} · ${l10n.erpExclVat}',
                  onTap: () => context.go('/erp/sales/orders')),
              _Kpi(l10n.erpOpenQuotations, money(ov.openQuotationValue), l10n.erpNQuotations(ov.openQuotations.length),
                  onTap: () => context.go('/erp/sales/quotations')),
              _Kpi(l10n.erpWaitingDelivery, money(ov.toDeliverValue), l10n.erpNOrders(ov.waitingDelivery.length),
                  tone: ov.waitingDelivery.isEmpty ? null : ErpTone.waiting, onTap: () => context.go('/erp/sales/orders?f=toDeliver')),
              _Kpi(l10n.erpToInvoiceTitle, money(ov.toInvoiceValue), l10n.erpNOrders(ov.toInvoice.length),
                  tone: ov.toInvoice.isEmpty ? null : ErpTone.waiting, onTap: () => context.go('/erp/accounting/to-invoice')),
              _Kpi(l10n.erpLateDeliveries, '${ov.lateDeliveries.length}', '${l10n.erpNDeliveries(ov.readyDeliveries.length)} · ${l10n.erpDeliveryReady}',
                  tone: ov.lateDeliveries.isEmpty ? null : ErpTone.danger, onTap: () => context.go('/erp/sales/deliveries?f=late')),
              ]) phone ? k.compact((box.maxWidth - 16 - 8) / 2) : k,
            ]),
            SizedBox(height: phone ? 12 : 16),
            Wrap(spacing: 16, runSpacing: phone ? 12 : 16, children: [
              sized(_OrderCard(
                title: l10n.erpExpiringQuotations,
                orders: ov.expiring,
                viewAll: '/erp/sales/quotations?f=expiring',
                trailing: (o) => '${money(o.untaxed)}\n${l10n.odooValidUntil(day(o.validity))}',
              )),
              sized(_OrderCard(
                title: l10n.erpOpenQuotations,
                orders: ov.openQuotations,
                viewAll: '/erp/sales/quotations',
                trailing: (o) => '${money(o.untaxed)}\n${day(o.date)}',
              )),
              sized(_OrderCard(
                title: l10n.erpWaitingDelivery,
                orders: ov.waitingDelivery,
                viewAll: '/erp/sales/orders?f=toDeliver',
                trailing: (o) => '${money(o.toDeliver)}\n${day(o.date)}',
              )),
              sized(_OrderCard(
                title: l10n.erpToInvoiceTitle,
                orders: ov.toInvoice,
                viewAll: '/erp/accounting/to-invoice',
                trailing: (o) => '${money(o.toInvoiceAmount)}\n${day(o.date)}',
              )),
              sized(_DeliveryCard(title: l10n.erpLateDeliveries, deliveries: ov.lateDeliveries, viewAll: '/erp/sales/deliveries?f=late')),
              sized(_DeliveryCard(title: l10n.erpReadyDeliveries, deliveries: ov.readyDeliveries, viewAll: '/erp/sales/deliveries?f=ready')),
            ]),
          ]);
        });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.workspaceSales),
        actions: [ErpSyncButton(syncedAt: meta?.orders, what: 'sale_orders')],
      ),
      body: body,
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.label, this.value, this.sub, {this.tone, this.onTap, this.width = 220, this.small = false});
  final String label, value, sub;
  final ErpTone? tone;
  final VoidCallback? onTap;
  final double width;
  final bool small;

  /// Phone size: [w] wide (two a row), the amount shrinks to fit one line.
  _Kpi compact(double w) => _Kpi(label, value, sub, tone: tone, onTap: onTap, width: w, small: true);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = (small ? theme.textTheme.titleMedium : theme.textTheme.headlineSmall)
        ?.copyWith(fontWeight: FontWeight.w700, color: erpToneColor(context, tone));
    return SizedBox(
      width: width,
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
              if (small)
                FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(value, maxLines: 1, style: valueStyle))
              else
                Text(value, style: valueStyle),
              Text(sub, maxLines: small ? 1 : null, overflow: small ? TextOverflow.ellipsis : null, style: theme.textTheme.bodySmall),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Card with up to 6 rows and "View all (n)".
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

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.title, required this.orders, required this.viewAll, required this.trailing});
  final String title, viewAll;
  final List<OdooOrder> orders;
  final String Function(OdooOrder o) trailing;

  @override
  Widget build(BuildContext context) => _ListCard(
        title: title,
        count: orders.length,
        viewAll: viewAll,
        rows: [
          for (final o in orders.take(MediaQuery.sizeOf(context).width < 600 ? 4 : 6))
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.only(right: 8),
              title: Text(o.customer.isEmpty ? o.contact : o.customer, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text([o.name, o.salesperson].where((x) => x.isNotEmpty).join(' · ')),
              trailing: Text(trailing(o), textAlign: TextAlign.end, style: Theme.of(context).textTheme.bodySmall),
              onTap: () => context.push('/erp/sales/orders/${o.id}'),
            ),
        ],
      );
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.title, required this.deliveries, required this.viewAll});
  final String title, viewAll;
  final List<ErpDelivery> deliveries;

  @override
  Widget build(BuildContext context) => _ListCard(
        title: title,
        count: deliveries.length,
        viewAll: viewAll,
        rows: [
          for (final d in deliveries.take(MediaQuery.sizeOf(context).width < 600 ? 4 : 6))
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.only(right: 8),
              title: Text(d.customer.isEmpty ? d.contact : d.customer, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text([d.name, d.origin, d.warehouse].where((x) => x.isNotEmpty).join(' · ')),
              trailing: Text(erpDay(context, d.scheduled), style: Theme.of(context).textTheme.bodySmall),
              onTap: () => context.push('/erp/sales/deliveries/${d.id}'),
            ),
        ],
      );
}

// --- Lists ----------------------------------------------------------------------

enum ErpSalesListKind { quotations, orders, deliveries }

class ErpSalesListScreen extends ConsumerWidget {
  const ErpSalesListScreen({super.key, required this.kind, this.filter, this.query = ''});
  final ErpSalesListKind kind;

  /// Filter chip ticked at the start (`?f=`).
  final String? filter;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = _today();
    final meta = ref.watch(erpSalesMetaProvider).value;
    final initial = ErpView(query: query, filters: {?filter});
    String day(DateTime? d) => erpDay(context, d);

    final Widget body;
    final String title;
    if (kind == ErpSalesListKind.deliveries) {
      title = l10n.erpDeliveries;
      final v = ref.watch(erpDeliveriesProvider);
      body = _emptyState(context, v) ??
          ErpListView<ErpDelivery>(
            key: ValueKey('deliveries$filter$query'),
            spec: deliverySpec(l10n, today: today, qty: (x) => erpQty(context, x), day: day),
            items: [for (final d in v.value!) if (!d.gone) d],
            initialView: initial,
            onOpen: (d) => context.push('/erp/sales/deliveries/${d.id}'),
          );
    } else {
      final quotations = kind == ErpSalesListKind.quotations;
      title = quotations ? l10n.erpQuotations : l10n.erpOrders;
      final v = ref.watch(erpSaleOrdersProvider);
      body = _emptyState(context, v) ??
          ErpListView<OdooOrder>(
            key: ValueKey('$kind$filter$query'),
            spec: salesOrderSpec(
              l10n,
              quotations ? SalesList.quotations : SalesList.orders,
              today: today,
              money: (x, c) => erpMoney(context, x, c),
              day: day,
              mine: ref.watch(myOdooUserIdProvider),
            ),
            items: [
              for (final o in v.value!)
                if (!o.gone && o.isQuotation == quotations) o,
            ],
            initialView: initial,
            onOpen: (o) => context.push('/erp/sales/orders/${o.id}'),
          );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          kind == ErpSalesListKind.deliveries
              ? ErpSyncButton(syncedAt: meta?.deliveries, what: 'deliveries')
              : ErpSyncButton(syncedAt: meta?.orders, what: 'sale_orders'),
        ],
      ),
      body: body,
    );
  }
}

// --- Record pages -----------------------------------------------------------------

/// `/erp/sales/orders/:id`: the order page with Deliveries tab and "Open client".
class ErpSaleOrderScreen extends ConsumerWidget {
  const ErpSaleOrderScreen({super.key, required this.orderId});
  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(erpSaleOrderProvider(orderId));
    final o = v.value;
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)),
      );
    }
    final deliveries = ref.watch(erpOrderDeliveriesProvider(orderId)).value ?? const <ErpDelivery>[];
    final today = _today();
    return OdooOrderPage(
      order: o,
      clientId: '',
      clientName: o.customer,
      extraActions: [
        if (o.clientId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/clients/${o.clientId}'),
            icon: const Icon(Icons.store_outlined),
            label: Text(l10n.erpOpenClient),
          ),
        if (o.gone) ErpPill(ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger)),
      ],
      extraTabs: [
        // The order's invoices, one by one or together (2026-12-19).
        if (o.isConfirmed && ref.watch(seesInvoicesProvider))
          ErpRecordTab(l10n.invPdfTabPlain, OrderInvoicesTab(orderName: o.name, clientId: o.clientId ?? '')),
        if (deliveries.isNotEmpty)
          ErpRecordTab(
            '${l10n.erpTabDeliveries} (${deliveries.length})',
            ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
              for (final d in deliveries)
                ListTile(
                  title: Text(d.name),
                  subtitle: Text([erpDay(context, d.day), d.warehouse, erpQty(context, d.qty)].where((x) => x.isNotEmpty).join(' · ')),
                  trailing: Wrap(spacing: 4, children: [for (final s in deliveryStatuses(l10n, d, today)) ErpPill(s)]),
                  onTap: () => context.push('/erp/sales/deliveries/${d.id}'),
                ),
            ]),
          ),
      ],
    );
  }
}

/// `/erp/sales/deliveries/:id`; [test] = a delivery of a quotation written
/// from WPC, on the Odoo test copy (`/erp/sales/test/deliveries/:id`).
class ErpDeliveryScreen extends ConsumerWidget {
  const ErpDeliveryScreen({super.key, required this.deliveryId, this.test = false});
  final int deliveryId;
  final bool test;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(test ? erpTestDeliveryProvider(deliveryId) : erpDeliveryProvider(deliveryId));
    final d = v.value;
    if (d == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)),
      );
    }
    final today = _today();
    String day(DateTime? x) => erpDay(context, x);
    final statuses = deliveryStatuses(l10n, d, today).skip(1).toList();
    final page = ErpRecordPage(
      number: d.name,
      party: [d.customer, if (d.contact != d.customer) d.contact].where((x) => x.isNotEmpty).join(' · '),
      amount: erpQty(context, d.qty),
      stages: [
        ErpStage('draft', l10n.erpDeliveryDraft),
        ErpStage('confirmed', l10n.erpDeliveryWaiting),
        ErpStage('assigned', l10n.erpDeliveryReady),
        ErpStage('done', l10n.erpDeliveryDone),
      ],
      stage: d.state == 'waiting' ? 'confirmed' : d.state,
      statuses: [
        if (d.isCancelled) ErpStatus(l10n.odooStateCancelled, ErpTone.danger),
        ...statuses,
        if (d.gone) ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger),
      ],
      tiles: [
        ErpTile(d.isDone ? l10n.erpFieldDoneAt : l10n.erpFieldScheduled, day(d.isDone ? d.doneAt : d.scheduled),
            tone: d.lateOn(today) ? ErpTone.danger : null),
        ErpTile(l10n.erpWarehouse, d.warehouse),
        ErpTile(l10n.odooColQty, erpQty(context, d.qty)),
      ],
      actions: [
        if (test) TestDocPdfButton(delivery: true, id: d.id),
        if (d.saleId != null)
          OutlinedButton.icon(
            onPressed: () => context.push(test ? '/erp/sales/test/${d.saleId}' : '/erp/sales/orders/${d.saleId}'),
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(l10n.erpOpenOrder(d.saleName)),
          ),
        if (d.clientId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/clients/${d.clientId}'),
            icon: const Icon(Icons.store_outlined),
            label: Text(l10n.erpOpenClient),
          ),
        if (Uri.tryParse(d.pin) case final uri? when d.pin.startsWith('http'))
          OutlinedButton.icon(
            onPressed: () => launchUrl(uri, mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.place_outlined),
            label: Text(l10n.erpOpenLocation),
          ),
      ],
      tabs: [
        ErpRecordTab(
          l10n.erpTabLines,
          ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            ErpTable<ErpDeliveryMove>(columns: deliveryMoveColumns(l10n, d), rows: d.moves, totalsOf: d.moves, totalLabel: l10n.erpTotal),
          ]),
        ),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpFieldSource, d.origin),
            ErpField(l10n.erpFieldOperation, d.type),
            ErpField(l10n.erpFieldLocation, d.location),
            ErpField(l10n.erpFieldScheduled, day(d.scheduled)),
            if (d.deadline != null) ErpField(l10n.erpFieldDeadline, day(d.deadline)),
            if (d.doneAt != null) ErpField(l10n.erpFieldDoneAt, day(d.doneAt)),
            ErpField(l10n.erpColCustomer, d.customer),
            ErpField(l10n.erpColContact, d.contact),
            ErpField(l10n.odooCompany, d.company),
            ErpField(l10n.erpColCarrier, d.carrier),
            ErpField(l10n.erpFieldTracking, d.tracking),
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
