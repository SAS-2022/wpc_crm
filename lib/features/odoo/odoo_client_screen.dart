import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/save_file.dart';

import '../../core/time_ago.dart';
import '../../l10n/app_localizations.dart';
import '../clients/clients_repository.dart';
import '../products/product.dart';
import '../products/product_widgets.dart' show productTypeLabel;
import '../reports/report_pdf.dart' show loadReportFonts, loadReportLogo;
import 'odoo_client_data.dart';
import 'statement_pdf.dart';

/// A client's Odoo data in tabs (2026-12-13, developer only for now):
/// Quotations, Sales orders, Statement, Sales history. `/clients/:id/odoo`.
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
    return DefaultTabController(
      length: 4,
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
              _QuotationsTab(orders: d.quotations, clientId: widget.clientId),
              _OrdersTab(orders: d.salesOrders, clientId: widget.clientId),
              _StatementTab(data: d, clientName: client?.name ?? ''),
              _SalesHistoryTab(orders: d.orders),
            ]),
          ),
        ]),
      ),
    );
  }
}

// --- helpers ---------------------------------------------------------------

String money(BuildContext context, double v, [String currency = 'SAR']) =>
    '${NumberFormat('#,##0.00', Localizations.localeOf(context).toString()).format(v)} $currency';

String qtyText(BuildContext context, double v) =>
    NumberFormat('#,##0.##', Localizations.localeOf(context).toString()).format(v);

String dayText(BuildContext context, DateTime? d) =>
    d == null ? '' : DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(d);

String _stateLabel(AppLocalizations l10n, String s) => switch (s) {
      'draft' => l10n.odooStateQuotation,
      'sent' => l10n.odooStateSent,
      'sale' => l10n.odooStateOrder,
      'cancel' => l10n.odooStateCancelled,
      _ => s,
    };

String _invoiceLabel(AppLocalizations l10n, String s) => switch (s) {
      'invoiced' => l10n.odooInvoiced,
      'to invoice' => l10n.odooToInvoice,
      'upselling' => l10n.odooUpselling,
      _ => '',
    };

String _deliveryLabel(AppLocalizations l10n, String s) => switch (s) {
      'full' => l10n.odooDelivered,
      'partial' || 'started' => l10n.odooPartlyDelivered,
      'pending' => l10n.odooNotDelivered,
      _ => '',
    };

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.outline;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(border: Border.all(color: c), borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: TextStyle(fontSize: 11, color: c)),
    );
  }
}

// --- summary ---------------------------------------------------------------

class _Summary extends StatelessWidget {
  const _Summary({required this.data});
  final OdooClientData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget tile(String label, String value, {Color? color}) => Container(
          constraints: const BoxConstraints(minWidth: 130),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: theme.textTheme.bodySmall),
            Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: color)),
          ]),
        );
    final overdue = data.sum('overdue');
    final lastOrder = odooDate(data.text('lastOrderDate'));
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          tile(l10n.odooDue, money(context, data.sum('due'))),
          tile(l10n.odooOverdue, money(context, overdue), color: overdue > 0 ? Colors.red.shade700 : null),
          if (data.sum('creditLimit') > 0) tile(l10n.odooCreditLimit, money(context, data.sum('creditLimit'))),
          tile(l10n.odooSalesUntaxed, money(context, data.sum('salesUntaxed'))),
          if (lastOrder != null) tile(l10n.odooLastOrder, dayText(context, lastOrder)),
          if (data.text('paymentTerm').isNotEmpty) tile(l10n.odooPaymentTerms, data.text('paymentTerm')),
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

// --- orders / quotations -----------------------------------------------------

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.clientId});
  final OdooOrder order;
  final String clientId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final o = order;
    final invoice = _invoiceLabel(l10n, o.invoiceStatus);
    final delivery = o.isConfirmed ? _deliveryLabel(l10n, o.deliveryStatus) : '';
    return ExpansionTile(
      title: Row(children: [
        Expanded(child: Text(o.name, style: const TextStyle(fontWeight: FontWeight.w600))),
        Text(money(context, o.total, o.currency), style: const TextStyle(fontWeight: FontWeight.w600)),
      ]),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          [dayText(context, o.date), o.salesperson, o.company, if (o.contact.isNotEmpty) o.contact]
              .where((x) => x.isNotEmpty)
              .join(' · '),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 3),
        Wrap(spacing: 4, runSpacing: 4, children: [
          _Pill(_stateLabel(l10n, o.state),
              color: o.isCancelled ? Colors.grey : (o.isConfirmed ? Colors.green.shade700 : Colors.blue.shade700)),
          if (invoice.isNotEmpty) _Pill(invoice, color: o.invoiceStatus == 'to invoice' ? Colors.orange.shade800 : null),
          if (delivery.isNotEmpty) _Pill(delivery, color: o.deliveryStatus == 'full' ? null : Colors.orange.shade800),
          if (o.isQuotation && o.isEmpty) _Pill(l10n.odooEmptyQuotation, color: Colors.grey),
          if (o.isQuotation && o.validity != null) _Pill(l10n.odooValidUntil(dayText(context, o.validity))),
        ]),
      ]),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          _OrderPdfButton(order: o, clientId: clientId),
          if (o.customerRef.isNotEmpty) Text(l10n.odooCustomerRef(o.customerRef), style: theme.textTheme.bodySmall),
        ]),
        const SizedBox(height: 4),
        // Web / wide screens: the lines as a table (user 2026-12-13); phones keep the stacked rows.
        LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 640 ? _LinesTable(order: o) : _LinesStacked(order: o),
        ),
        const Divider(),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            '${l10n.odooUntaxed} ${money(context, o.untaxed, '')}   ${l10n.odooVat} ${money(context, o.tax, '')}   ${l10n.odooTotal} ${money(context, o.total, o.currency)}',
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

/// Phones: one block per line.
class _LinesStacked extends StatelessWidget {
  const _LinesStacked({required this.order});
  final OdooOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final o = order;
    return Column(children: [
      for (final l in o.lines)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.name),
                Text(
                  [
                    '${qtyText(context, l.qty)} ${l.uom} × ${money(context, l.priceUnit, '')}'.trim(),
                    if (l.discount > 0) l10n.odooDiscount(qtyText(context, l.discount)),
                    if (o.isConfirmed && l.delivered < l.qty) l10n.odooDeliveredQty(qtyText(context, l.delivered)),
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
              ]),
            ),
            Text(money(context, l.subtotal, '')),
          ]),
        ),
    ]);
  }
}

/// Web: Item description · Quantity · Price · Discount · Total value.
class _LinesTable extends StatelessWidget {
  const _LinesTable({required this.order});
  final OdooOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final o = order;
    Widget cell(Widget child, double width) =>
        SizedBox(width: width, child: Align(alignment: AlignmentDirectional.centerEnd, child: child));
    Widget row(List<Widget> c, {Color? color, bool line = true}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: color,
            border: line ? Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.4))) : null,
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: c[0]),
            cell(c[1], 120),
            cell(c[2], 120),
            cell(c[3], 90),
            cell(c[4], 140),
          ]),
        );
    final head = theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(children: [
      row([
        Text(l10n.odooColItem, style: head),
        Text(l10n.odooColQty, style: head),
        Text(l10n.odooColPrice, style: head),
        Text(l10n.odooColDiscount, style: head),
        Text(l10n.odooColTotalValue, style: head),
      ], color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)),
      for (final l in o.lines)
        row([
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.name),
            if (l.description.isNotEmpty && l.description != l.name && !l.description.endsWith(l.name))
              Text(l.description, style: theme.textTheme.bodySmall),
            if (o.isConfirmed && l.delivered < l.qty)
              Text(l10n.odooDeliveredQty(qtyText(context, l.delivered)),
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange.shade800)),
          ]),
          Text('${qtyText(context, l.qty)} ${l.uom}'.trim()),
          Text(money(context, l.priceUnit, '')),
          Text(l.discount > 0 ? '${qtyText(context, l.discount)}%' : '–'),
          Text(money(context, l.subtotal, ''), style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
    ]);
  }
}

/// Shares Odoo's own PDF of the order (fetched only when tapped).
class _OrderPdfButton extends StatefulWidget {
  const _OrderPdfButton({required this.order, required this.clientId});
  final OdooOrder order;
  final String clientId;

  @override
  State<_OrderPdfButton> createState() => _OrderPdfButtonState();
}

class _OrderPdfButtonState extends State<_OrderPdfButton> {
  bool _busy = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final pdf = await fetchOdooOrderPdf(widget.clientId, widget.order.id);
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
    if (!widget.order.hasPdf) {
      return Tooltip(
        message: l10n.odooNoPdfYet,
        child: OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.picture_as_pdf_outlined), label: Text(l10n.odooSharePdf)),
      );
    }
    return OutlinedButton.icon(
      onPressed: _busy ? null : _share,
      icon: _busy
          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.picture_as_pdf_outlined),
      label: Text(l10n.odooSharePdf),
    );
  }
}

/// Web: downloads the file; phones: the share sheet.
Future<void> sharePdf(Uint8List bytes, String name) async {
  if (kIsWeb) {
    saveBytes(bytes, name, 'application/pdf');
  } else {
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'application/pdf', name: name)],
      fileNameOverrides: [name],
    ));
  }
}

class _QuotationsTab extends StatefulWidget {
  const _QuotationsTab({required this.orders, required this.clientId});
  final List<OdooOrder> orders;
  final String clientId;

  @override
  State<_QuotationsTab> createState() => _QuotationsTabState();
}

class _QuotationsTabState extends State<_QuotationsTab> {
  bool _showEmpty = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final empty = widget.orders.where((o) => o.isEmpty).length;
    final shown = [for (final o in widget.orders) if (_showEmpty || !o.isEmpty) o];
    return ListView(children: [
      if (empty > 0)
        SwitchListTile(
          dense: true,
          title: Text(l10n.odooShowEmptyQuotations(empty)),
          value: _showEmpty,
          onChanged: (v) => setState(() => _showEmpty = v),
        ),
      if (shown.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.odooNoQuotations))),
      for (final o in shown) _OrderTile(order: o, clientId: widget.clientId),
    ]);
  }
}

class _OrdersTab extends StatefulWidget {
  const _OrdersTab({required this.orders, required this.clientId});
  final List<OdooOrder> orders;
  final String clientId;

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  bool _showCancelled = false;
  bool _toInvoice = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cancelled = widget.orders.where((o) => o.isCancelled).length;
    final toInvoice = widget.orders.where((o) => o.isConfirmed && o.invoiceStatus == 'to invoice').length;
    final q = _query.toLowerCase();
    final shown = [
      for (final o in widget.orders)
        if ((_showCancelled || !o.isCancelled) &&
            (!_toInvoice || o.invoiceStatus == 'to invoice') &&
            (q.isEmpty ||
                o.name.toLowerCase().contains(q) ||
                o.customerRef.toLowerCase().contains(q) ||
                o.lines.any((l) => l.name.toLowerCase().contains(q) || l.ref.toLowerCase().contains(q))))
          o,
    ];
    return ListView(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l10n.odooSearchOrders,
            isDense: true,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Wrap(spacing: 6, children: [
          if (toInvoice > 0)
            FilterChip(label: Text(l10n.odooToInvoiceCount(toInvoice)), selected: _toInvoice, onSelected: (v) => setState(() => _toInvoice = v)),
          if (cancelled > 0)
            FilterChip(
              label: Text(l10n.odooShowCancelled(cancelled)),
              selected: _showCancelled,
              onSelected: (v) => setState(() => _showCancelled = v),
            ),
        ]),
      ),
      if (shown.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.odooNoOrders))),
      for (final o in shown) _OrderTile(order: o, clientId: widget.clientId),
    ]);
  }
}

// --- statement ----------------------------------------------------------------

enum _Period { all, thisYear, months12, custom }

class _StatementTab extends StatefulWidget {
  const _StatementTab({required this.data, required this.clientName});
  final OdooClientData data;
  final String clientName;

  @override
  State<_StatementTab> createState() => _StatementTabState();
}

class _StatementTabState extends State<_StatementTab> {
  _Period _period = _Period.all;
  DateTimeRange? _range;
  bool _openOnly = false;
  bool _making = false;

  /// Statement PDF (user 2026-12-13): oldest entry first, newest last.
  Future<void> _pdf(List<OdooLedgerRow> rows, double opening, DateTime? from, DateTime? to) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _making = true);
    try {
      final today = DateTime.now();
      final name = widget.clientName.isNotEmpty ? widget.clientName : widget.data.odooNames.join(' · ');
      final bytes = await buildStatementPdf(StatementPdfInput(
        l10n: l10n,
        locale: locale,
        clientName: name,
        odooNames: widget.data.odooNames,
        rows: rows,
        opening: opening,
        from: from,
        to: to,
        openOnly: _openOnly,
        due: widget.data.sum('due'),
        overdue: widget.data.sum('overdue'),
        today: today,
        fonts: await loadReportFonts(),
        logo: await loadReportLogo(),
      ));
      await sharePdf(bytes, statementPdfFileName(name, today));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _making = false);
    }
  }

  DateTime? get _from => switch (_period) {
        _Period.all => null,
        _Period.thisYear => DateTime(DateTime.now().year),
        _Period.months12 => DateTime(DateTime.now().year - 1, DateTime.now().month, DateTime.now().day + 1),
        _Period.custom => _range?.start,
      };
  DateTime? get _to => _period == _Period.custom ? _range?.end : null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = DateTime.now();
    final from = _from;
    final to = _to;
    bool inPeriod(OdooLedgerRow r) =>
        (from == null || (r.date != null && !r.date!.isBefore(from))) &&
        (to == null || (r.date != null && r.date!.isBefore(DateTime(to.year, to.month, to.day + 1))));
    final all = widget.data.ledger;
    final before = [for (final r in all) if (from != null && r.date != null && r.date!.isBefore(from)) r];
    final opening = before.isEmpty ? 0.0 : before.last.balance;
    final rows = [for (final r in all) if (inPeriod(r) && (!_openOnly || r.isOpen)) r];
    final debit = rows.fold(0.0, (s, r) => s + r.debit);
    final credit = rows.fold(0.0, (s, r) => s + r.credit);
    final shownNewestFirst = rows.reversed.toList();

    Widget cell(String t, {double w = 110, TextAlign a = TextAlign.end, TextStyle? s}) =>
        SizedBox(width: w, child: Text(t, textAlign: a, style: s, overflow: TextOverflow.ellipsis));

    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 760;
      Widget row(OdooLedgerRow r) {
        final overdue = r.overdueOn(today);
        final dueStyle = TextStyle(color: overdue ? Colors.red.shade700 : null, fontSize: 12);
        final label = [r.label, if (r.ref.isNotEmpty && r.ref != r.label) r.ref].where((x) => x.isNotEmpty).join(' · ');
        if (wide) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(children: [
              cell(dayText(context, r.date), w: 100, a: TextAlign.start),
              cell(r.entry, w: 150, a: TextAlign.start, s: const TextStyle(fontWeight: FontWeight.w600)),
              Expanded(child: Text(label, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall)),
              cell(r.isOpen ? dayText(context, r.due) : '', w: 100, s: dueStyle),
              cell(r.debit > 0 ? money(context, r.debit, '') : ''),
              cell(r.credit > 0 ? money(context, r.credit, '') : ''),
              cell(_openOnly ? money(context, r.residual, '') : money(context, r.balance, ''),
                  s: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
          );
        }
        return ListTile(
          dense: true,
          title: Row(children: [
            Expanded(child: Text(r.entry, style: const TextStyle(fontWeight: FontWeight.w600))),
            Text(r.debit > 0 ? money(context, r.debit, '') : '− ${money(context, r.credit, '')}',
                style: TextStyle(color: r.credit > 0 ? Colors.green.shade700 : null)),
          ]),
          subtitle: Text(
            [
              dayText(context, r.date),
              if (label.isNotEmpty) label,
              if (r.isOpen && r.due != null) l10n.odooDueOn(dayText(context, r.due)),
              _openOnly ? l10n.odooOpenAmount(money(context, r.residual, '')) : l10n.odooBalanceAfter(money(context, r.balance, '')),
            ].join(' · '),
            style: overdue ? dueStyle : null,
          ),
        );
      }

      // Room on the sides on wide screens (user 2026-12-13).
      return ListView(padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 4, vertical: 4), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            FilledButton.tonalIcon(
              onPressed: _making || rows.isEmpty ? null : () => _pdf(rows, opening, from, to),
              icon: _making
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.odooStatementPdf),
            ),
            const SizedBox(width: 6),
            for (final (p, label) in [
              (_Period.all, l10n.all),
              (_Period.thisYear, l10n.odooThisYear),
              (_Period.months12, l10n.odooLast12Months),
            ])
              ChoiceChip(label: Text(label), selected: _period == p, onSelected: (_) => setState(() => _period = p)),
            ChoiceChip(
              label: Text(_period == _Period.custom && _range != null
                  ? '${dayText(context, _range!.start)} – ${dayText(context, _range!.end)}'
                  : l10n.odooCustomDates),
              selected: _period == _Period.custom,
              onSelected: (_) async {
                final r = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2015),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  initialDateRange: _range,
                );
                if (r != null) {
                  setState(() {
                    _period = _Period.custom;
                    _range = r;
                  });
                }
              },
            ),
            FilterChip(label: Text(l10n.odooOpenItemsOnly), selected: _openOnly, onSelected: (v) => setState(() => _openOnly = v)),
          ]),
        ),
        if (wide)
          DefaultTextStyle(
            style: theme.textTheme.labelMedium!,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(children: [
                cell(l10n.odooColDate, w: 100, a: TextAlign.start),
                cell(l10n.odooColEntry, w: 150, a: TextAlign.start),
                Expanded(child: Text(l10n.odooColLabel)),
                cell(l10n.odooColDue, w: 100),
                cell(l10n.odooColDebit),
                cell(l10n.odooColCredit),
                cell(_openOnly ? l10n.odooColOpen : l10n.odooColBalance),
              ]),
            ),
          ),
        Container(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(spacing: 16, runSpacing: 4, children: [
            if (from != null && !_openOnly) Text(l10n.odooOpeningBalance(money(context, opening))),
            Text(l10n.odooDebitTotal(money(context, debit))),
            Text(l10n.odooCreditTotal(money(context, credit))),
            Text(
              _openOnly
                  ? l10n.odooOpenTotal(money(context, rows.fold(0.0, (s, r) => s + r.residual)))
                  : l10n.odooClosingBalance(money(context, rows.isEmpty ? opening : rows.last.balance)),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ]),
        ),
        if (rows.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.odooNoEntries))),
        for (final r in shownNewestFirst) ...[row(r), const Divider(height: 1)],
      ]);
    });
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

