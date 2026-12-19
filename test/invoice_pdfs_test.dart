import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/accounting/erp_accounting.dart';
import 'package:wpc_crm/features/erp/accounting/invoice_pdfs.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

ErpInvoice inv(int id, {String origin = '', String state = 'posted', String day = '2026-12-01', bool pdf = true, double residual = 0}) =>
    ErpInvoice({'id': id, 'name': 'INV/2026/$id', 'state': state, 'origin': origin, 'day': day, 'hasPdf': pdf, 'total': 115, 'residual': residual,
      'paymentState': residual > 0 ? 'not_paid' : 'paid'});

void main() {
  test('order names in an origin', () {
    expect(invoiceOrderNames('S01234, S01240'), {'S01234', 'S01240'});
    expect(invoiceOrderNames(''), isEmpty);
  });

  test('invoices of an order: confirmed only, newest first, several orders on one invoice', () {
    final out = invoicesOfOrder([
      inv(1, origin: 'S1', day: '2026-11-01'),
      inv(2, origin: 'S1, S2', day: '2026-12-01'),
      inv(3, origin: 'S2'),
      inv(4, origin: 'S1', state: 'draft'),
      inv(5, origin: 'S1', state: 'cancel'),
      inv(6, origin: 'S11'),
    ], 'S1');
    expect(out.map((v) => v.id), [2, 1]);
  });

  test('unique names, zip and file-safe names', () {
    expect(uniqueFileNames(['A.pdf', 'a.pdf', 'B.pdf', 'A.pdf']), ['A.pdf', 'a (2).pdf', 'B.pdf', 'A (3).pdf']);
    final zip = zipFiles([('A.pdf', Uint8List.fromList([1, 2])), ('A.pdf', Uint8List.fromList([3]))]);
    final a = ZipDecoder().decodeBytes(zip);
    expect(a.files.map((f) => f.name), ['A.pdf', 'A (2).pdf']);
    expect(a.files.last.content, [3]);
    expect(safeFileName('Invoices_Al Noor / Trading: Co.'), 'Invoices_Al_Noor_Trading_Co.');
    expect(safeFileName('  '), 'invoices');
  });

  testWidgets('list: select all, count on the button, unpaid filter, missing PDF note', (t) async {
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: InvoicePdfList(
          zipName: 'x',
          invoices: [inv(1, origin: 'S1'), inv(2, origin: 'S2', pdf: false, residual: 50), inv(3, origin: 'S3')],
        ),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('Download PDFs (0)'), findsOneWidget);
    expect(find.text('2 of 3 have a PDF in Odoo (made when the invoice is printed or sent from Odoo)'), findsOneWidget);
    expect(find.text('No PDF in Odoo yet'), findsOneWidget);
    await t.tap(find.text('Select all (3)'));
    await t.pump();
    expect(find.text('Download PDFs (3)'), findsOneWidget);
    await t.tap(find.text('Unpaid only'));
    await t.pump();
    expect(find.text('Select all (1)'), findsOneWidget);
    expect(find.text('Download PDFs (1)'), findsOneWidget);
  });
}
