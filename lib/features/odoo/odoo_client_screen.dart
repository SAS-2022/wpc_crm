import '../erp/accounting/invoice_pdfs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/time_ago.dart';
import '../../l10n/app_localizations.dart';
import '../clients/clients_repository.dart';
import '../erp/kit/erp_format.dart';
import '../erp/kit/erp_list_view.dart';
import '../erp/kit/erp_spec.dart';
import '../products/product.dart';
import '../products/product_widgets.dart' show productTypeLabel;
import 'client_analytics_view.dart';
import 'odoo_client_data.dart';
import 'odoo_order_page.dart';
import 'odoo_specs.dart';
import 'statement_view.dart';

/// A client's Odoo data in tabs (2026-12-13, developer only for now):
/// Quotations, Sales orders, Statement, Sales history, Analytics.
/// `/clients/:id/odoo`. Quotations / orders / statement are ERP kit lists
/// (step 3); an order opens on the kit record page.
class OdooClientScreen extends ConsumerStatefulWidget {
  const OdooClientScreen({super.key, required this.clientId});
  final String clientId;

  @override
  ConsumerState<OdooClientScreen> createState() => _OdooClientScreenState();
}

class _OdooClientScreenState extends ConsumerState<OdooClientScreen> {
  OdooClientData? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await fetchOdooClientData(widget.clientId, refresh: refresh);
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final client = ref.watch(clientsByIdProvider)[widget.clientId];
    final d = _data;
    final title = Text(client?.name ?? l10n.odooPage, overflow: TextOverflow.ellipsis);
    if (d == null || !d.linked) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _loading
                ? Column(mainAxisSize: MainAxisSize.min, children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(l10n.odooReadingClient, textAlign: TextAlign.center),
                  ])
                : Text(_error != null ? l10n.odooFailed(_error!) : l10n.odooNotLinked, textAlign: TextAlign.center),
          ),
        ),
      );
    }
    final clientName = client?.name ?? '';
    final seesInvoices = ref.watch(seesInvoicesProvider);
    final invoices = ref.watch(clientInvoicesProvider(widget.clientId));
    return DefaultTabController(
      length: seesInvoices ? 6 : 5,
      child: Scaffold(
        appBar: AppBar(
          title: title,
          actions: [
            IconButton(
              tooltip: l10n.odooReadAgain,
              onPressed: _loading ? null : () => _load(refresh: true),
              icon: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.sync),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.odooTabQuotations(d.quotations.where((q) => !q.isEmpty).length)),
              Tab(text: l10n.odooTabOrders(d.salesOrders.where((o) => o.isConfirmed).length)),
              Tab(text: l10n.odooTabStatement),
              Tab(text: l10n.odooTabSalesHistory),
              Tab(text: l10n.odooTabAnalytics),
              if (seesInvoices) Tab(text: l10n.invPdfTab(invoices.value?.length ?? 0)),
            ],
          ),
        ),
        body: Column(children: [
          if (_error != null)
            MaterialBanner(content: Text(l10n.odooFailed(_error!)), actions: [
              TextButton(onPressed: () => setState(() => _error = null), child: Text(MaterialLocalizations.of(context).okButtonLabel)),
            ]),
          _Summary(data: d),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(children: [
              _OrderList(orders: d.quotations, quotations: true, clientId: widget.clientId, clientName: clientName),
              _OrderList(orders: d.salesOrders, quotations: false, clientId: widget.clientId, clientName: clientName),
              OdooStatementView(
                ledger: d.ledger,
                name: clientName.isNotEmpty ? clientName : d.odooNames.join(' · '),
                odooNames: d.odooNames,
                due: d.sum('due'),
                overdue: d.sum('overdue'),
                whatsapp: true,
                clientId: widget.clientId,
              ),
              _SalesHistoryTab(orders: d.orders),
              ClientAnalyticsTab(clientId: widget.clientId, orders: d.orders),
              // Invoices one by one or as a bulk download (2026-12-19).
              if (seesInvoices)
                InvoicePdfList(
                  invoices: invoices.value ?? const [],
                  loading: invoices.isLoading,
                  zipName: 'Invoices_${clientName.isNotEmpty ? clientName : widget.clientId}',
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// --- helpers (shared with the analytics views; ERP kit formats) -------------

String money(BuildContext context, double v, [String currency = 'SAR']) => erpMoney(context, v, currency);

String qtyText(BuildContext context, double v) => erpQty(context, v);

String dayText(BuildContext context, DateTime? d) => erpDay(context, d);

enum _Period { all, thisYear, months12, custom }

// --- summary ---------------------------------------------------------------

class _Summary extends StatelessWidget {
  const _Summary({required this.data});
  final OdooClientData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final overdue = data.sum('overdue');
    final lastOrder = odooDate(data.text('lastOrderDate'));
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          ErpTile(l10n.odooDue, money(context, data.sum('due'))),
          ErpTile(l10n.odooOverdue, money(context, overdue), tone: overdue > 0 ? ErpTone.danger : null),
          if (data.sum('creditLimit') > 0) ErpTile(l10n.odooCreditLimit, money(context, data.sum('creditLimit'))),
          ErpTile(l10n.odooSalesUntaxed, money(context, data.sum('salesUntaxed'))),
          if (lastOrder != null) ErpTile(l10n.odooLastOrder, dayText(context, lastOrder)),
          if (data.text('paymentTerm').isNotEmpty) ErpTile(l10n.odooPaymentTerms, data.text('paymentTerm')),
        ]),
        const SizedBox(height: 6),
        Text(
          [
            if (data.syncedAt != null) l10n.odooReadAt(timeAgo(context, data.syncedAt!, DateTime.now())),
            if (data.odooNames.isNotEmpty) l10n.odooContactsLinked(data.odooNames.join(' · ')),
          ].join(' — '),
          style: theme.textTheme.bodySmall,
        ),
      ]),
    );
  }
}

// --- quotations / orders (ERP kit list) -------------------------------------

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders, required this.quotations, required this.clientId, required this.clientName});
  final List<OdooOrder> orders;
  final bool quotations;
  final String clientId, clientName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ErpListView<OdooOrder>(
      spec: orderListSpec(
        l10n,
        quotations: quotations,
        money: (v, c) => erpMoney(context, v, c),
        day: (d) => erpDay(context, d),
      ),
      items: orders,
      onOpen: (o) => OdooOrderPage.open(context, o, clientId, clientName),
    );
  }
}

// --- sales history ------------------------------------------------------------

enum _HistoryView { product, decor, month, lines }

class _SalesHistoryTab extends StatefulWidget {
  const _SalesHistoryTab({required this.orders});
  final List<OdooOrder> orders;

  @override
  State<_SalesHistoryTab> createState() => _SalesHistoryTabState();
}

class _SalesHistoryTabState extends State<_SalesHistoryTab> {
  OdooSalesFilter _f = const OdooSalesFilter();
  _Period _period = _Period.all;
  _HistoryView _view = _HistoryView.product;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setPeriod(_Period p, {DateTimeRange? range}) {
    final now = DateTime.now();
    setState(() {
      _period = p;
      _f = _f.copyWith(
        from: () => switch (p) {
          _Period.all => null,
          _Period.thisYear => DateTime(now.year),
          _Period.months12 => DateTime(now.year - 1, now.month, now.day + 1),
          _Period.custom => range?.start,
        },
        to: () => p == _Period.custom ? range?.end : null,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = saleLines(widget.orders);
    final lines = all.where(_f.matches).toList();
    final total = totalSales(lines);
    final types = {for (final s in all) s.line.type}.toList()..sort((a, b) => a.index - b.index);
    final decors = <String, String>{
      for (final s in all)
        if (s.line.decor.isNotEmpty) s.line.decor: [s.line.decorCode, s.line.color].where((x) => x.isNotEmpty).join(' · '),
    };
    final people = <String>{for (final s in all) if (s.order.salesperson.isNotEmpty) s.order.salesperson}.toList()..sort();
    final companies = <String>{for (final s in all) if (s.order.company.isNotEmpty) s.order.company}.toList()..sort();

    Widget dropdown(String hint, String? value, Map<String, String> options, ValueChanged<String?> onChanged) =>
        DropdownButton<String?>(
          value: value,
          hint: Text(hint),
          isDense: true,
          items: [
            DropdownMenuItem(value: null, child: Text('$hint: ${l10n.all}')),
            for (final e in options.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: onChanged,
        );

    final groups = switch (_view) {
      _HistoryView.product => groupSales(lines, SalesGroup.product),
      _HistoryView.decor => groupSales(lines, SalesGroup.decor),
      _HistoryView.month => groupSales(lines, SalesGroup.month),
      _HistoryView.lines => const <SalesTotal>[],
    };
    final maxAmount = groups.fold(0.0, (m, g) => g.amount > m ? g.amount : m);
    String qtys(SalesTotal g) =>
        g.qtyByUom.entries.map((e) => '${qtyText(context, e.value)} ${e.key}'.trim()).join(' + ');
    String groupLabel(SalesTotal g) => switch (_view) {
          _HistoryView.month when g.key.isNotEmpty =>
            DateFormat.yMMMM(Localizations.localeOf(context).toString()).format(DateTime.parse('${g.key}-01')),
          _HistoryView.decor when g.label.isEmpty => l10n.odooNoDecor,
          _ => g.label,
        };
    final sortedLines = [...lines]..sort((a, b) => (b.order.date ?? DateTime(0)).compareTo(a.order.date ?? DateTime(0)));

    return ListView(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          for (final (p, label) in [
            (_Period.all, l10n.all),
            (_Period.thisYear, l10n.odooThisYear),
            (_Period.months12, l10n.odooLast12Months),
          ])
            ChoiceChip(label: Text(label), selected: _period == p, onSelected: (_) => _setPeriod(p)),
          ChoiceChip(
            label: Text(_period == _Period.custom && _f.from != null && _f.to != null
                ? '${dayText(context, _f.from)} – ${dayText(context, _f.to)}'
                : l10n.odooCustomDates),
            selected: _period == _Period.custom,
            onSelected: (_) async {
              final r = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2015),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (r != null) _setPeriod(_Period.custom, range: r);
            },
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: TextField(
          controller: _search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l10n.odooSearchProducts,
            isDense: true,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _f = _f.copyWith(query: v.trim())),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
        child: Wrap(spacing: 6, runSpacing: 6, children: [
          for (final t in types)
            FilterChip(
              label: Text(productTypeLabel(l10n, t)),
              selected: _f.types.contains(t),
              onSelected: (on) => setState(() {
                final s = <ProductType>{..._f.types};
                on ? s.add(t) : s.remove(t);
                _f = _f.copyWith(types: s);
              }),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: Wrap(spacing: 16, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (decors.isNotEmpty)
            dropdown(l10n.odooDecor, _f.decor, Map.fromEntries(decors.entries.toList()..sort((a, b) => a.value.compareTo(b.value))),
                (v) => setState(() => _f = _f.copyWith(decor: () => v))),
          if (people.length > 1)
            dropdown(l10n.salesperson, _f.salesperson, {for (final p in people) p: p},
                (v) => setState(() => _f = _f.copyWith(salesperson: () => v))),
          if (companies.length > 1)
            dropdown(l10n.odooCompany, _f.company, {for (final c in companies) c: c},
                (v) => setState(() => _f = _f.copyWith(company: () => v))),
          if (!_f.isEmpty)
            TextButton.icon(
              onPressed: () => setState(() {
                _f = const OdooSalesFilter();
                _period = _Period.all;
                _search.clear();
              }),
              icon: const Icon(Icons.clear, size: 18),
              label: Text(l10n.clearFilters),
            ),
        ]),
      ),
      Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Wrap(spacing: 18, runSpacing: 4, children: [
          Text(l10n.odooSalesTotal(money(context, total.amount)), style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(l10n.odooOrdersCount(total.orders.length)),
          Text(l10n.odooProductsCount(groupSales(lines, SalesGroup.product).length)),
          if (total.last != null) Text(l10n.odooLastSold(dayText(context, total.last))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SegmentedButton<_HistoryView>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: _HistoryView.product, label: Text(l10n.odooByProduct)),
            ButtonSegment(value: _HistoryView.decor, label: Text(l10n.odooByDecor)),
            ButtonSegment(value: _HistoryView.month, label: Text(l10n.odooByMonth)),
            ButtonSegment(value: _HistoryView.lines, label: Text(l10n.odooLines)),
          ],
          selected: {_view},
          onSelectionChanged: (s) => setState(() => _view = s.first),
        ),
      ),
      const SizedBox(height: 4),
      if (lines.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.odooNoSales))),
      if (_view != _HistoryView.lines)
        for (final g in groups)
          ListTile(
            dense: true,
            title: Row(children: [
              Expanded(child: Text(groupLabel(g))),
              Text(money(context, g.amount, ''), style: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                [
                  qtys(g),
                  l10n.odooOrdersCount(g.orders.length),
                  if (_view != _HistoryView.month && g.last != null) l10n.odooLastSold(dayText(context, g.last)),
                ].join(' · '),
              ),
              const SizedBox(height: 3),
              LinearProgressIndicator(value: maxAmount > 0 ? g.amount / maxAmount : 0, minHeight: 3),
            ]),
            onTap: _view == _HistoryView.decor && g.key.isNotEmpty
                ? () => setState(() => _f = _f.copyWith(decor: () => g.key))
                : null,
          )
      else
        for (final s in sortedLines)
          ListTile(
            dense: true,
            title: Row(children: [
              Expanded(child: Text(s.line.name)),
              Text(money(context, s.line.subtotal, '')),
            ]),
            subtitle: Text([
              dayText(context, s.order.date),
              s.order.name,
              '${qtyText(context, s.line.qty)} ${s.line.uom} × ${money(context, s.line.priceUnit, '')}'.trim(),
              if (s.order.salesperson.isNotEmpty) s.order.salesperson,
            ].join(' · ')),
          ),
      const SizedBox(height: 24),
    ]);
  }
}

