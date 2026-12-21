import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/save_file.dart';
import '../../l10n/app_localizations.dart';
import '../erp/accounting/invoice_pdfs.dart';
import '../erp/kit/erp_format.dart';
import '../erp/kit/erp_record_page.dart';
import '../erp/kit/erp_spec.dart';
import '../erp/kit/erp_table.dart';
import '../whatsapp/wa_send_doc.dart';
import 'odoo_client_data.dart';
import 'odoo_specs.dart';

/// One quotation / sales order on the ERP record page (kit step 3):
/// stage bar, statuses, Share PDF, tabs Lines · Details.
class OdooOrderPage extends StatelessWidget {
  const OdooOrderPage({
    super.key,
    required this.order,
    required this.clientId,
    this.clientName = '',
    this.extraActions = const [],
    this.extraTabs = const [],
    this.showPdf = true,
    this.fetchPdf,
    this.logPath,
  });
  final OdooOrder order;

  /// '' = opened from the Sales workspace (any order; the PDF function then
  /// doesn't check the client).
  final String clientId, clientName;

  /// Sales workspace: "Open client", Deliveries tab.
  final List<Widget> extraActions;
  final List<ErpRecordTab> extraTabs;

  /// False for orders on the Odoo test copy: the PDF function reads the live
  /// database, where the same id is another order.
  final bool showPdf;

  /// Where the PDF comes from instead of `odooOrderPdf` (test orders).
  final Future<(String, Uint8List)?> Function()? fetchPdf;

  /// Change log of a test order (2026-12-19); see [ErpRecordPage.logPath].
  final String? logPath;

  static Future<void> open(BuildContext context, OdooOrder order, String clientId, String clientName) =>
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => Consumer(
          builder: (context, ref, _) => OdooOrderPage(
            order: order,
            clientId: clientId,
            clientName: clientName,
            extraTabs: [
              // The order's invoices (2026-12-19).
              if (order.isConfirmed && ref.watch(seesInvoicesProvider))
                ErpRecordTab(AppLocalizations.of(context).invPdfTabPlain, OrderInvoicesTab(orderName: order.name, clientId: clientId)),
            ],
          ),
        ),
      ));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final o = order;
    String day(DateTime? d) => erpDay(context, d);
    final statuses = orderStatuses(l10n, o, day: day).skip(1).toList(); // the stage bar shows the state
    return ErpRecordPage(
      logPath: logPath,
      number: o.name,
      party: [clientName, if (o.contact.isNotEmpty) o.contact].where((x) => x.isNotEmpty).join(' · '),
      amount: erpMoney(context, o.total, o.currency),
      stages: [
        ErpStage('draft', l10n.odooStateQuotation),
        ErpStage('sent', l10n.odooStateSent),
        ErpStage('sale', l10n.odooStateOrder),
      ],
      stage: o.state,
      statuses: [
        if (o.isCancelled) ErpStatus(l10n.odooStateCancelled, ErpTone.danger),
        ...statuses,
      ],
      tiles: [
        ErpTile(l10n.odooUntaxed, erpMoney(context, o.untaxed, o.currency)),
        ErpTile(l10n.odooVat, erpMoney(context, o.tax, o.currency)),
        ErpTile(l10n.odooTotal, erpMoney(context, o.total, o.currency)),
      ],
      actions: [
        if (showPdf) OdooOrderPdfButton(order: o, clientId: clientId, fetch: fetchPdf),
        // WhatsApp (2026-12-21): quotations with the quotation template.
        if (showPdf && o.isQuotation)
          WaSendDocButton(
            request: () => WaSendDocRequest(
              key: 'quotation',
              clientId: clientId.isNotEmpty ? clientId : o.clientId,
              customer: o.customer.isNotEmpty ? o.customer : clientName,
              values: [o.name, waDay(o.validity)],
              fileName: '${o.name}.pdf',
              loadPdf: () async => (await (fetchPdf?.call() ?? fetchOdooOrderPdf(clientId, o.id)))?.$2,
            ),
          ),
        ...extraActions,
      ],
      tabs: [
        ErpRecordTab(l10n.erpTabLines, _Lines(order: o)),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpFieldOrderDate, day(o.date)),
            if (o.isQuotation) ErpField(l10n.erpColValidUntil, day(o.validity)),
            if (o.commitment != null) ErpField(l10n.erpFieldCommitment, day(o.commitment)),
            if (o.customer.isNotEmpty) ErpField(l10n.erpColCustomer, o.customer),
            ErpField(l10n.erpColSalesperson, o.salesperson),
            ErpField(l10n.odooCompany, o.company),
            ErpField(l10n.erpColContact, o.contact),
            ErpField(l10n.erpFieldCustomerRef, o.customerRef),
            ErpField(l10n.erpFieldInvoiceStatus, odooInvoiceLabel(l10n, o.invoiceStatus),
                tone: o.invoiceStatus == 'to invoice' ? ErpTone.waiting : null),
            if (o.isConfirmed)
              ErpField(l10n.erpFieldDeliveryStatus, odooDeliveryLabel(l10n, o.deliveryStatus),
                  tone: o.deliveryStatus == 'full' ? null : ErpTone.waiting),
          ]),
        ),
        ...extraTabs,
      ],
    );
  }
}

/// Web / wide: the kit table with a totals row; phones: one block per line.
class _Lines extends StatelessWidget {
  const _Lines({required this.order});
  final OdooOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final o = order;
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth >= 640) {
        return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
          ErpTable<OdooLine>(columns: orderLineColumns(l10n, o), rows: o.lines, totalsOf: o.lines, totalLabel: l10n.erpTotal),
        ]);
      }
      return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
        for (final l in o.lines) ...[
          if (!l.isProduct)
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: Text(l.name,
                  style: l.kind == 'section'
                      ? theme.textTheme.titleSmall
                      : theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
            )
          else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.name),
                  Text(
                    [
                      '${erpQty(context, l.qty)} ${l.uom} × ${erpMoney(context, l.priceUnit, '')}'.trim(),
                      if (l.discount > 0) l10n.odooDiscount(erpQty(context, l.discount)),
                      if (o.isConfirmed && l.delivered < l.qty) l10n.odooDeliveredQty(erpQty(context, l.delivered)),
                    ].join(' · '),
                    style: theme.textTheme.bodySmall,
                  ),
                ]),
              ),
              Text(erpMoney(context, l.subtotal, '')),
            ]),
          ),
          const Divider(height: 1),
        ],
      ]);
    });
  }
}

/// Shares Odoo's own PDF of the order (fetched only when tapped).
class OdooOrderPdfButton extends StatefulWidget {
  const OdooOrderPdfButton({super.key, required this.order, required this.clientId, this.fetch});
  final OdooOrder order;
  final String clientId;

  /// Another source (test orders: `odooTestOrderPdf`, which makes the PDF
  /// link when there is none); the button is then always on.
  final Future<(String, Uint8List)?> Function()? fetch;

  @override
  State<OdooOrderPdfButton> createState() => _OdooOrderPdfButtonState();
}

class _OdooOrderPdfButtonState extends State<OdooOrderPdfButton> {
  bool _busy = false;

  /// Tapped while WPC was still making the PDF after a save: opens it as soon
  /// as the order says it's ready (2026-12-16, user).
  bool _waiting = false;
  Timer? _giveUp;

  @override
  void didUpdateWidget(OdooOrderPdfButton old) {
    super.didUpdateWidget(old);
    if (_waiting && !widget.order.pdfPreparing) {
      _waiting = false;
      _giveUp?.cancel();
      // After this frame: the parent's new order (and fetch) are in place.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _share();
      });
    }
  }

  @override
  void dispose() {
    _giveUp?.cancel();
    super.dispose();
  }

  void _waitForPdf(AppLocalizations l10n, ScaffoldMessengerState messenger) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.quotePdfPreparing)));
    if (!mounted) return;
    setState(() => _waiting = true);
    // A stuck flag stops counting after pdfBusyMs; then ask the server.
    _giveUp?.cancel();
    _giveUp = Timer(const Duration(milliseconds: OdooOrder.pdfBusyMs), () {
      if (mounted && _waiting) {
        setState(() => _waiting = false);
        _share();
      }
    });
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final pdf = await (widget.fetch?.call() ?? fetchOdooOrderPdf(widget.clientId, widget.order.id));
      if (pdf == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.odooNoPdfYet)));
        return;
      }
      await sharePdf(pdf.$2, pdf.$1);
    } on PdfPreparing {
      _waitForPdf(l10n, messenger);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (widget.fetch == null && !widget.order.hasPdf) {
      return Tooltip(
        message: l10n.odooNoPdfYet,
        child: OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.picture_as_pdf_outlined), label: Text(l10n.odooSharePdf)),
      );
    }
    return OutlinedButton.icon(
      onPressed: _busy || _waiting ? null : _share,
      icon: _busy || _waiting
          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.picture_as_pdf_outlined),
      label: Text(_waiting ? l10n.quotePdfPreparingShort : l10n.odooSharePdf),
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
