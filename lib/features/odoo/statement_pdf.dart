import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../l10n/app_localizations.dart';
import '../reports/report_pdf.dart' show ReportFonts;
import 'odoo_client_data.dart';

// Statement of account PDF (2026-12-13, user): oldest entry first, newest
// last (the screen shows newest first), opening balance when a period is
// chosen, totals and closing balance. Same fonts as the Reports PDF; Arabic
// is shaped only when the Arabic font is the main one and the text is RTL.

const _ink = PdfColor.fromInt(0xFF1F2933);
const _muted = PdfColor.fromInt(0xFF6B7280);
const _accent = PdfColor.fromInt(0xFF00A651);
const _line = PdfColor.fromInt(0xFFE5E7EB);
const _red = PdfColor.fromInt(0xFFC62828);
final _arabic = RegExp(r'[؀-ۿ]');

class StatementPdfInput {
  StatementPdfInput({
    required this.l10n,
    required this.locale,
    required this.clientName,
    required this.odooNames,
    required this.rows,
    required this.opening,
    required this.from,
    required this.to,
    required this.openOnly,
    required this.due,
    required this.overdue,
    required this.today,
    this.fonts,
    this.logo,
  });

  final AppLocalizations l10n;
  final String locale;
  final String clientName;
  final List<String> odooNames;
  /// Already filtered to the period (and open items), oldest first.
  final List<OdooLedgerRow> rows;
  final double opening;
  final DateTime? from, to;
  final bool openOnly;
  final double due, overdue;
  final DateTime today;
  final ReportFonts? fonts;
  final Uint8List? logo;
}

String statementPdfFileName(String clientName, DateTime today) {
  final safe = clientName.replaceAll(RegExp(r'[\\/:*?"<>|]+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  return 'Statement - $safe - ${DateFormat('yyyy-MM-dd').format(today)}.pdf';
}

Future<Uint8List> buildStatementPdf(StatementPdfInput x) async {
  final l10n = x.l10n;
  final rtl = x.locale.startsWith('ar');
  final f = x.fonts;
  final money = NumberFormat('#,##0.00', x.locale);
  final day = DateFormat.yMMMd(x.locale); // title / footer
  final short = DateFormat('dd/MM/yyyy'); // table: never wraps

  pw.TextStyle style({double size = 9, bool bold = false, PdfColor color = _ink, bool arabic = false}) {
    final (latin, ar) = f == null ? (null, null) : (bold ? f.bold : f.base, bold ? f.arabicBold : f.arabic);
    return pw.TextStyle(
      fontSize: size,
      color: color,
      font: arabic ? ar : latin,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      fontFallback: [?(arabic ? latin : ar)],
    );
  }

  pw.Widget text(String s, {double size = 9, bool bold = false, PdfColor color = _ink, pw.TextAlign? align}) {
    final arabic = _arabic.hasMatch(s);
    return pw.Text(
      s,
      style: style(size: size, bold: bold, color: color, arabic: arabic),
      textAlign: align ?? (rtl ? pw.TextAlign.right : pw.TextAlign.left),
      textDirection: rtl || arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    );
  }

  final endAlign = rtl ? pw.TextAlign.left : pw.TextAlign.right;
  pw.Widget num(String s, {bool bold = false, PdfColor color = _ink}) =>
      pw.Text(s, style: style(bold: bold, color: color), textAlign: endAlign, textDirection: pw.TextDirection.ltr);

  // Column widths: date, entry, description, due, debit, credit, balance.
  const widths = [60.0, 84.0, 0.0, 60.0, 70.0, 70.0, 76.0];
  pw.Widget row(List<pw.Widget> cells, {PdfColor? fill, bool top = false}) => pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: pw.BoxDecoration(
          color: fill,
          border: pw.Border(bottom: const pw.BorderSide(color: _line, width: 0.6), top: top ? const pw.BorderSide(color: _ink, width: 0.8) : pw.BorderSide.none),
        ),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          for (var i = 0; i < cells.length; i++)
            widths[i] == 0
                ? pw.Expanded(child: pw.Padding(padding: const pw.EdgeInsets.symmetric(horizontal: 3), child: cells[i]))
                : pw.SizedBox(width: widths[i], child: pw.Padding(padding: const pw.EdgeInsets.symmetric(horizontal: 3), child: cells[i])),
        ]),
      );

  final header = row([
    text(l10n.odooColDate, bold: true, color: _muted),
    text(l10n.odooColEntry, bold: true, color: _muted),
    text(l10n.odooColLabel, bold: true, color: _muted),
    text(l10n.odooColDue, bold: true, color: _muted),
    text(l10n.odooColDebit, bold: true, color: _muted, align: endAlign),
    text(l10n.odooColCredit, bold: true, color: _muted, align: endAlign),
    text(x.openOnly ? l10n.odooColOpen : l10n.odooColBalance, bold: true, color: _muted, align: endAlign),
  ], fill: const PdfColor.fromInt(0xFFF3F4F6));

  final debit = x.rows.fold(0.0, (s, r) => s + r.debit);
  final credit = x.rows.fold(0.0, (s, r) => s + r.credit);
  final closing = x.rows.isEmpty ? x.opening : x.rows.last.balance;
  final openTotal = x.rows.fold(0.0, (s, r) => s + r.residual);
  final period = x.from == null && x.to == null
      ? l10n.odooStatementAllEntries
      : l10n.odooStatementPeriod(x.from == null ? '…' : day.format(x.from!), day.format(x.to ?? x.today));

  final doc = pw.Document(title: l10n.odooStatementTitle, author: 'Wood Panels Co');
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(32, 30, 32, 30),
    textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    theme: f == null ? null : pw.ThemeData.withFont(base: f.base, bold: f.bold, fontFallback: [f.arabic, f.arabicBold]),
    header: (ctx) => ctx.pageNumber == 1
        ? pw.SizedBox()
        : pw.Column(children: [
            // Title and name apart: Arabic and Latin in one string get reordered.
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Row(children: [
                text(l10n.odooStatementTitle, size: 8, color: _muted),
                text('  ·  ', size: 8, color: _muted),
                text(x.clientName, size: 8, color: _muted),
              ]),
            ),
            header,
          ]),
    footer: (ctx) => pw.Row(children: [
      text(l10n.odooPrintedOn(day.format(x.today)), size: 7.5, color: _muted),
      pw.Spacer(),
      pw.Text('${ctx.pageNumber} / ${ctx.pagesCount}', style: style(size: 7.5, color: _muted)),
    ]),
    build: (ctx) => [
      // Title block (first page, above the column header the page header draws).
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            text(l10n.odooStatementTitle, size: 16, bold: true, color: _accent),
            pw.SizedBox(height: 4),
            text(x.clientName, size: 12, bold: true),
            if (x.odooNames.isNotEmpty && x.odooNames.join(' · ') != x.clientName)
              text(x.odooNames.join(' · '), size: 8.5, color: _muted),
            pw.SizedBox(height: 4),
            text(period, size: 9, color: _muted),
          ]),
        ),
        if (x.logo != null) ...[pw.SizedBox(width: 16), pw.Image(pw.MemoryImage(x.logo!), height: 34)],
      ]),
      pw.SizedBox(height: 10),
      pw.Row(children: [
        _box(text, l10n.odooDue, '${money.format(x.due)} SAR'),
        pw.SizedBox(width: 8),
        _box(text, l10n.odooOverdue, '${money.format(x.overdue)} SAR', color: x.overdue > 0 ? _red : _ink),
        pw.SizedBox(width: 8),
        _box(text, x.openOnly ? l10n.odooColOpen : l10n.odooColBalance,
            '${money.format(x.openOnly ? openTotal : closing)} SAR'),
      ]),
      pw.SizedBox(height: 12),
      header,
      if (x.from != null && !x.openOnly)
        row([
          text(short.format(x.from!)),
          text(''),
          text(l10n.odooOpeningBalanceLabel, bold: true),
          text(''),
          num(''),
          num(''),
          num(money.format(x.opening), bold: true),
        ]),
      for (final r in x.rows)
        row([
          text(r.date == null ? '' : short.format(r.date!)),
          text(r.entry, bold: true),
          text([r.label, if (r.ref.isNotEmpty && r.ref != r.label) r.ref].where((s) => s.isNotEmpty).join(' · ')),
          text(r.isOpen && r.due != null ? short.format(r.due!) : '', color: r.overdueOn(x.today) ? _red : _ink),
          num(r.debit > 0 ? money.format(r.debit) : ''),
          num(r.credit > 0 ? money.format(r.credit) : ''),
          num(money.format(x.openOnly ? r.residual : r.balance), bold: true),
        ]),
      row([
        text(''),
        text(''),
        text(x.openOnly ? l10n.odooTotal : l10n.odooClosingBalanceLabel, bold: true),
        text(''),
        num(money.format(debit), bold: true),
        num(money.format(credit), bold: true),
        num(money.format(x.openOnly ? openTotal : closing), bold: true),
      ], top: true),
    ],
  ));
  return doc.save();
}

pw.Widget _box(pw.Widget Function(String, {double size, bool bold, PdfColor color, pw.TextAlign? align}) text, String label, String value,
        {PdfColor color = _ink}) =>
    pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: _line), borderRadius: pw.BorderRadius.circular(4)),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          text(label, size: 8, color: _muted),
          pw.SizedBox(height: 2),
          pw.Text(value, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: color), textDirection: pw.TextDirection.ltr),
        ]),
      ),
    );
