import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../erp/kit/erp_format.dart';
import '../erp/kit/erp_list_view.dart';
import '../reports/report_pdf.dart' show loadReportFonts, loadReportLogo;
import 'odoo_client_data.dart';
import 'odoo_order_page.dart' show sharePdf;
import 'odoo_specs.dart';
import 'statement_pdf.dart';
import '../whatsapp/wa_send_doc.dart';

/// The Statement PDF in the app's language; [rows] oldest first.
Future<Uint8List> buildOdooStatementPdf(
  BuildContext context, {
  required String name,
  List<String> odooNames = const [],
  required List<OdooLedgerRow> rows,
  double opening = 0,
  DateTime? from,
  DateTime? to,
  bool openOnly = false,
  required double due,
  required double overdue,
  required DateTime today,
}) async {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final fonts = await loadReportFonts();
  final logo = await loadReportLogo();
  return buildStatementPdf(
    StatementPdfInput(
      l10n: l10n,
      locale: locale,
      clientName: name,
      odooNames: odooNames,
      rows: rows,
      opening: opening,
      from: from,
      to: to,
      openOnly: openOnly,
      due: due,
      overdue: overdue,
      today: today,
      fonts: fonts,
      logo: logo,
    ),
  );
}

/// Statement of account on the ERP kit (journal items, period, open items,
/// opening / closing balance, Statement PDF). Used by the client page's
/// Statement tab, Accounting → Statements (customers and suppliers) and the
/// Purchasing vendor page. [ledger] oldest first with a running balance.
class OdooStatementView extends StatefulWidget {
  const OdooStatementView({
    super.key,
    required this.ledger,
    required this.name,
    this.odooNames = const [],
    required this.due,
    required this.overdue,
    this.onOpen,
    this.whatsapp = false,
    this.clientId,
  });

  final List<OdooLedgerRow> ledger;
  final String name;
  final List<String> odooNames;
  final double due, overdue;
  final void Function(OdooLedgerRow row)? onOpen;

  /// Customer statements: "Send on WhatsApp" (2026-12-21) to [clientId]'s numbers.
  final bool whatsapp;
  final String? clientId;

  @override
  State<OdooStatementView> createState() => _OdooStatementViewState();
}

class _OdooStatementViewState extends State<OdooStatementView> {
  bool _making = false;

  Future<Uint8List> _build(
    List<OdooLedgerRow> rows,
    double opening,
    DateTime? from,
    DateTime? to,
    bool openOnly,
    DateTime today,
  ) async {
    return buildOdooStatementPdf(
      context,
      name: widget.name,
      odooNames: widget.odooNames,
      rows: rows,
      opening: opening,
      from: from,
      to: to,
      openOnly: openOnly,
      due: widget.due,
      overdue: widget.overdue,
      today: today,
    );
  }

  /// Statement PDF (user 2026-12-13): oldest entry first, newest last.
  Future<void> _pdf(
    List<OdooLedgerRow> rows,
    double opening,
    DateTime? from,
    DateTime? to,
    bool openOnly,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _making = true);
    try {
      final today = DateTime.now();
      final bytes = await _build(rows, opening, from, to, openOnly, today);
      await sharePdf(bytes, statementPdfFileName(widget.name, today));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _making = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ledger = widget.ledger;
    String money(double v) => erpMoney(context, v, 'SAR');
    return ErpListView<OdooLedgerRow>(
      spec: ledgerSpec(
        l10n,
        today: DateTime.now(),
        money: (v) => erpMoney(context, v, ''),
        day: (d) => erpDay(context, d),
      ),
      items: ledger,
      onOpen: widget.onOpen,
      actions: (res, view) {
        final (opening, _) = ledgerBalances(ledger, res.from, res.to);
        return [
          FilledButton.tonalIcon(
            onPressed: _making || res.inOrder.isEmpty
                ? null
                : () => _pdf(
                    res.inOrder,
                    opening,
                    res.from,
                    res.to,
                    view.has('open'),
                  ),
            icon: _making
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(l10n.odooStatementPdf),
          ),
          const SizedBox(width: 6),
          if (widget.whatsapp && res.inOrder.isNotEmpty) ...[
            WaSendDocButton(
              request: () {
                final today = DateTime.now();
                final rows = res.inOrder;
                final openOnly = view.has('open');
                return WaSendDocRequest(
                  key: 'statement',
                  clientId: widget.clientId,
                  customer: widget.name,
                  values: [waDay(today), waMoney(widget.due, 'SAR')],
                  fileName: statementPdfFileName(widget.name, today),
                  loadPdf: () =>
                      _build(rows, opening, res.from, res.to, openOnly, today),
                );
              },
            ),
            const SizedBox(width: 6),
          ],
        ];
      },
      summary: (res, view) {
        final open = view.has('open');
        final (opening, closing) = ledgerBalances(ledger, res.from, res.to);
        final debit = res.rows.fold(0.0, (s, r) => s + r.debit);
        final credit = res.rows.fold(0.0, (s, r) => s + r.credit);
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.5,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              if (res.from != null && !open)
                Text(l10n.odooOpeningBalance(money(opening))),
              Text(l10n.odooDebitTotal(money(debit))),
              Text(l10n.odooCreditTotal(money(credit))),
              Text(
                open
                    ? l10n.odooOpenTotal(
                        money(res.rows.fold(0.0, (s, r) => s + r.residual)),
                      )
                    : l10n.odooClosingBalance(money(closing)),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        );
      },
    );
  }
}
