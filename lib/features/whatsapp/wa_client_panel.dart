import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/erp_access.dart';
import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../erp/accounting/erp_accounting.dart';
import '../erp/accounting/invoice_pdfs.dart' show clientInvoicesProvider;
import '../erp/erp_access_providers.dart';
import '../erp/kit/erp_format.dart';
import '../erp/kit/erp_spec.dart';
import '../odoo/odoo_client_data.dart';
import '../odoo/odoo_specs.dart';
import '../users/users_repository.dart';
import '../visits/call_chip.dart' show callColor;
import '../visits/visit.dart';
import '../visits/visits_repository.dart';
import 'wa_chat.dart';
import 'wa_doc_drag.dart';

/// The client next to a WhatsApp chat (2026-12-21, user: "when we open the
/// chat of a client's number show on the right the quotations, sales orders,
/// invoices and visits, in 4 rows under each other"). Each list follows the
/// person's ERP access; tap a row = its page.

/// A client's mirrored quotations and orders (within the person's Sales level).
final clientSaleOrdersProvider = StreamProvider.family<List<OdooOrder>, String>((ref, clientId) {
  final q = erpQuery(ref, 'erp_sale_orders', (q) => q.where('clientId', isEqualTo: clientId));
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => [
        for (final d in s.docs) OdooOrder({...d.data(), 'id': int.tryParse(d.id) ?? 0}),
      ]);
});

/// What the panel lists: newest first; empty quotations, cancelled orders,
/// draft and cancelled invoices left out.
({List<OdooOrder> quotations, List<OdooOrder> orders, List<ErpInvoice> invoices, List<Visit> visits}) waClientRecords({
  required List<OdooOrder> orders,
  required List<ErpInvoice> invoices,
  required List<Visit> visits,
}) {
  int byDate(DateTime? a, DateTime? b) => (b ?? DateTime(1900)).compareTo(a ?? DateTime(1900));
  final live = [for (final o in orders) if (!o.gone && !o.isCancelled) o]..sort((a, b) => byDate(a.date, b.date));
  return (
    quotations: [for (final o in live) if (o.isQuotation && !o.isEmpty) o],
    orders: [for (final o in live) if (!o.isQuotation) o],
    invoices: [for (final v in invoices) if (!v.gone && !v.isCancelled && !v.isDraft) v]..sort((a, b) => byDate(a.day, b.day)),
    visits: [...visits]..sort((a, b) => byDate(a.checkedInAt, b.checkedInAt)),
  );
}

class WaClientPanel extends ConsumerStatefulWidget {
  const WaClientPanel({super.key, required this.clients, this.chat, this.onClose});

  /// The chat beside the panel: documents are sent to it.
  final WaChat? chat;

  /// The clients with this number (usually one).
  final List<Client> clients;
  final VoidCallback? onClose;

  @override
  ConsumerState<WaClientPanel> createState() => _WaClientPanelState();
}

class _WaClientPanelState extends ConsumerState<WaClientPanel> {
  int _pick = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final client = widget.clients[_pick.clamp(0, widget.clients.length - 1)];
    final access = ref.watch(erpAccessProvider);
    final seesSales = erpLevelFor(access, 'erp_sale_orders') != ErpLevel.none;
    final seesInvoices = erpLevelFor(access, 'erp_invoices') != ErpLevel.none;
    final r = waClientRecords(
      orders: seesSales ? ref.watch(clientSaleOrdersProvider(client.id)).value ?? const [] : const [],
      invoices: seesInvoices ? ref.watch(clientInvoicesProvider(client.id)).value ?? const [] : const [],
      visits: ref.watch(clientVisitsProvider(client.id)).value ?? const [],
    );
    final users = ref.watch(usersProvider).value ?? const [];
    String nameOf(String uid) => users.where((u) => u.id == uid).firstOrNull?.name ?? '';
    final today = DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final partners = waStatementPartners(r.invoices);
    final hasDocs = r.quotations.any((o) => o.hasPdf) || r.invoices.any((v) => v.hasPdf && !v.refund) || partners.isNotEmpty;

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 4, 6),
            child: Row(children: [
              Expanded(
                child: widget.clients.length > 1
                    ? DropdownButton<int>(
                        value: _pick,
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        items: [
                          for (var i = 0; i < widget.clients.length; i++)
                            DropdownMenuItem(value: i, child: Text(widget.clients[i].name, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (v) => setState(() => _pick = v ?? 0),
                      )
                    : Text(client.name, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                tooltip: l10n.waOpenClient,
                icon: const Icon(Icons.open_in_new, size: 20),
                onPressed: () => context.push('/clients/${client.id}'),
              ),
              if (widget.onClose != null)
                IconButton(tooltip: l10n.close, icon: const Icon(Icons.close, size: 20), onPressed: widget.onClose),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
              children: [
                if (widget.chat != null && widget.onClose != null && hasDocs)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Row(children: [
                      Icon(Icons.drag_indicator, size: 16, color: theme.colorScheme.outline),
                      const SizedBox(width: 4),
                      Expanded(child: Text(l10n.waPanelDragHint, style: theme.textTheme.bodySmall)),
                    ]),
                  ),
                if (seesSales) ...[
                  _Section(
                    key: ValueKey('q${client.id}'),
                    icon: Icons.request_quote_outlined,
                    title: l10n.waPanelQuotations,
                    rows: [
                      for (final o in r.quotations)
                        _Row(
                          chat: widget.chat,
                          sendable: true,
                          doc: o.hasPdf ? waQuotationDoc(o, client) : null,
                          title: o.name,
                          subtitle: erpDay(context, o.date),
                          amount: erpMoney(context, o.total, o.currency),
                          status: orderStatuses(l10n, o).firstOrNull,
                          onTap: () => context.push('/erp/sales/orders/${o.id}'),
                        ),
                    ],
                  ),
                  _Section(
                    key: ValueKey('o${client.id}'),
                    icon: Icons.shopping_cart_outlined,
                    title: l10n.waPanelOrders,
                    rows: [
                      for (final o in r.orders)
                        _Row(
                          title: o.name,
                          subtitle: erpDay(context, o.date),
                          amount: erpMoney(context, o.total, o.currency),
                          status: orderStatuses(l10n, o).firstOrNull,
                          onTap: () => context.push('/erp/sales/orders/${o.id}'),
                        ),
                    ],
                  ),
                ],
                if (seesInvoices)
                  _Section(
                    key: ValueKey('i${client.id}'),
                    icon: Icons.receipt_long_outlined,
                    title: l10n.waPanelInvoices,
                    rows: [
                      for (final v in r.invoices)
                        _Row(
                          chat: widget.chat,
                          // Credit notes have no template.
                          sendable: !v.refund,
                          doc: v.hasPdf && !v.refund ? waInvoiceDoc(v, client) : null,
                          title: v.name,
                          subtitle: erpDay(context, v.day),
                          amount: erpMoney(context, v.refund ? -v.total : v.total, v.currency),
                          status: invoiceStatuses(l10n, v, today).lastOrNull,
                          onTap: () => context.push('/erp/accounting/invoices/${v.id}'),
                        ),
                    ],
                  ),
                if (seesInvoices && partners.isNotEmpty)
                  _Section(
                    key: ValueKey('s${client.id}'),
                    icon: Icons.account_balance_wallet_outlined,
                    title: l10n.waPanelStatement,
                    rows: [
                      for (final p in partners)
                        _Row(
                          chat: widget.chat,
                          sendable: true,
                          doc: waStatementDoc(p.id, p.name, client, l10n.waPanelStatementRow),
                          title: partners.length > 1 ? p.name : l10n.waPanelStatementRow,
                          subtitle: l10n.waPanelStatementHint,
                          onTap: () => context.push('/erp/accounting/statements/c/${p.id}'),
                        ),
                    ],
                  ),
                _Section(
                  key: ValueKey('v${client.id}'),
                  icon: Icons.place_outlined,
                  title: l10n.waPanelVisits,
                  rows: [
                    for (final v in r.visits)
                      _Row(
                        leading: Icon(v.isCall ? Icons.call : Icons.place, size: 18, color: v.isCall ? callColor : Colors.green.shade700),
                        title: v.checkedInAt == null ? '' : DateFormat('dd/MM/yyyy · HH:mm', locale).format(v.checkedInAt!),
                        subtitle: [
                          nameOf(v.salesExecId),
                          if (v.notes.trim().isNotEmpty) v.notes.trim().split('\n').first,
                        ].where((s) => s.isNotEmpty).join(' · '),
                        onTap: () => context.push('/visits/${v.id}'),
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

/// One category: title with count, the newest 5, "Show all".
class _Section extends StatefulWidget {
  const _Section({super.key, required this.icon, required this.title, required this.rows});

  final IconData icon;
  final String title;
  final List<_Row> rows;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  static const _first = 5;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rows = _all ? widget.rows : widget.rows.take(_first).toList();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 4),
              child: Row(children: [
                Icon(widget.icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(widget.title, style: theme.textTheme.titleSmall)),
                Text('${widget.rows.length}', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline)),
              ]),
            ),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
                child: Text(l10n.waPanelNone, style: theme.textTheme.bodySmall),
              ),
            ...rows,
            if (widget.rows.length > _first)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _all = !_all),
                  child: Text(_all ? l10n.waPanelShowLess : l10n.waPanelShowAll(widget.rows.length)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.subtitle, required this.onTap, this.amount, this.status, this.leading, this.chat, this.doc, this.sendable = false});

  /// The PDF this row stands for: draggable onto the chat, or sent with the
  /// button. [sendable] without a [doc] = Odoo has no PDF yet.
  final WaChat? chat;
  final WaDoc? doc;
  final bool sendable;

  final String title;
  final String subtitle;
  final String? amount;
  final ErpStatus? status;
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 8)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (amount != null || status != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (amount != null) Text(amount!, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                  if (status != null) ...[const SizedBox(height: 2), ErpPill(status!)],
                ],
              ),
            if (chat != null && sendable) WaDocSendIcon(doc: doc, chat: chat!),
          ],
        ),
      ),
    );
    return doc == null || chat == null ? row : WaDocDraggable(doc: doc!, child: row);
  }
}
