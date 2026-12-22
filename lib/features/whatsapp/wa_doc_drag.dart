import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../erp/accounting/erp_accounting.dart';
import '../erp/accounting/erp_accounting_repository.dart' show fetchOdooInvoicePdf;
import '../erp/accounting/erp_statements.dart';
import '../odoo/odoo_client_data.dart';
import '../odoo/statement_pdf.dart' show statementPdfFileName;
import '../odoo/statement_view.dart' show buildOdooStatementPdf;
import 'wa_chat.dart';
import 'wa_send_doc.dart';

/// Dragging a client's quotation, invoice or statement onto their WhatsApp
/// chat (2026-12-22, user). Only chats of the client the document belongs to
/// take it; the drop opens the send dialog, nothing goes out by itself.
class WaDoc {
  const WaDoc({required this.clientId, required this.title, required this.prepare});

  final String clientId;

  /// Shown while dragging (S01234, INV/2026/…, Statement of account).
  final String title;

  /// What to send; a statement is read from Odoo first.
  final Future<WaSendDocRequest> Function(BuildContext context) prepare;

  bool fits(List<Client> clients) => clients.any((c) => c.id == clientId);
}

WaDoc waQuotationDoc(OdooOrder o, Client client) => WaDoc(
      clientId: client.id,
      title: o.name,
      prepare: (_) async => WaSendDocRequest(
        key: 'quotation',
        clientId: client.id,
        customer: o.customer.isNotEmpty ? o.customer : client.name,
        values: [o.name, waDay(o.validity)],
        fileName: '${o.name}.pdf',
        loadPdf: () async => (await fetchOdooOrderPdf('', o.id))?.$2,
      ),
    );

WaDoc waInvoiceDoc(ErpInvoice v, Client client) => WaDoc(
      clientId: client.id,
      title: v.name,
      prepare: (_) async => WaSendDocRequest(
        key: 'invoice',
        clientId: client.id,
        customer: v.customer.isNotEmpty ? v.customer : client.name,
        values: [v.name, waDay(v.day), waMoney(v.total, v.currency)],
        fileName: '${v.name.replaceAll('/', '_')}.pdf',
        loadPdf: () async => (await fetchOdooInvoicePdf(v.id))?.$2,
      ),
    );

/// Always read fresh: the message says what they owe now.
WaDoc waStatementDoc(int partnerId, String name, Client client, String title) => WaDoc(
      clientId: client.id,
      title: title,
      prepare: (context) async {
        final s = await fetchErpStatement(StatementKind.customer, partnerId);
        final today = DateTime.now();
        final customer = s.name.isNotEmpty ? s.name : name;
        return WaSendDocRequest(
          key: 'statement',
          clientId: client.id,
          customer: customer,
          values: [waDay(today), waMoney(s.due, 'SAR')],
          fileName: statementPdfFileName(customer, today),
          loadPdf: () async {
            if (!context.mounted) return null;
            final Uint8List pdf = await buildOdooStatementPdf(
              context,
              name: customer,
              rows: s.ledger,
              due: s.due,
              overdue: s.overdue,
              today: today,
            );
            return pdf;
          },
        );
      },
    );

/// The Odoo customers a client's invoices are on (usually one): each has its
/// own statement. [invoices] newest first.
List<({int id, String name})> waStatementPartners(List<ErpInvoice> invoices) {
  final seen = <int>{};
  return [
    for (final v in invoices)
      if (v.customerId != null && seen.add(v.customerId!)) (id: v.customerId!, name: v.customer),
  ];
}

/// Prepares [doc] (a statement takes ~2 s) and opens the send dialog for [chat].
Future<void> sendWaDoc(BuildContext context, WaDoc doc, WaChat chat) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final nav = Navigator.of(context, rootNavigator: true);
  final wait = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
          const SizedBox(width: 16),
          Expanded(child: Text(l10n.waPreparingDoc(doc.title))),
        ]),
      ),
    ),
  );
  nav.push(wait);
  WaSendDocRequest? req;
  Object? error;
  try {
    req = await doc.prepare(context);
  } catch (e) {
    error = e;
  }
  if (wait.isActive) nav.removeRoute(wait);
  if (error != null) messenger.showSnackBar(SnackBar(content: Text(l10n.waActionFailed('$error'))));
  if (req != null && context.mounted) await showWaSendDocDialog(context, req, chat: chat);
}

/// Mouse: drag at once. Touch: hold first, so the list still scrolls.
class WaDocDraggable extends StatelessWidget {
  const WaDocDraggable({super.key, required this.doc, required this.child});

  final WaDoc doc;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final feedback = _DragCard(title: doc.title);
    final faded = Opacity(opacity: 0.4, child: child);
    final mouse = switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux => true,
      _ => false,
    };
    return mouse
        ? Draggable<WaDoc>(
            data: doc,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: feedback,
            childWhenDragging: faded,
            child: MouseRegion(cursor: SystemMouseCursors.grab, child: child),
          )
        : LongPressDraggable<WaDoc>(
            data: doc,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: feedback,
            childWhenDragging: faded,
            child: child,
          );
  }
}

class _DragCard extends StatelessWidget {
  const _DragCard({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.picture_as_pdf, color: Colors.red, size: 20),
            const SizedBox(width: 8),
            Text(title),
          ]),
        ),
      );
}

/// A chat that takes documents of its own [clients]: green while one hovers,
/// red for another client's document (which it refuses).
class WaDocDropZone extends StatelessWidget {
  const WaDocDropZone({super.key, required this.clients, required this.onDrop, required this.child});

  final List<Client> clients;
  final ValueChanged<WaDoc> onDrop;
  final Widget child;

  @override
  Widget build(BuildContext context) => DragTarget<WaDoc>(
        onWillAcceptWithDetails: (d) => d.data.fits(clients),
        onAcceptWithDetails: (d) => onDrop(d.data),
        builder: (context, accepted, rejected) {
          final doc = accepted.firstOrNull;
          final color = doc != null ? const Color(0xFF25D366) : Theme.of(context).colorScheme.error;
          return Stack(children: [
            child,
            if (doc != null || rejected.isNotEmpty)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      border: Border.all(color: color, width: 2),
                    ),
                    child: doc == null
                        ? Icon(Icons.block, color: color)
                        : _DragCard(title: AppLocalizations.of(context).waDropHere(doc.title)),
                  ),
                ),
              ),
          ]);
        },
      );
}

/// On the row: send without dragging (narrow screens), or why it can't be sent.
class WaDocSendIcon extends StatelessWidget {
  const WaDocSendIcon({super.key, required this.doc, required this.chat});

  final WaDoc? doc;
  final WaChat chat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      tooltip: doc == null ? l10n.waPanelNoPdf : l10n.waSendOnWhatsapp,
      color: const Color(0xFF1DA851),
      icon: Icon(doc == null ? Icons.picture_as_pdf_outlined : Icons.send_outlined),
      onPressed: doc == null ? null : () => sendWaDoc(context, doc!, chat),
    );
  }
}
