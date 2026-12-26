import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/features/odoo/statement_pdf.dart';
import 'package:wpc_crm/features/reports/report_pdf.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  test('Arabic inside a Latin description stays in reading order', () {
    final a = mixedRuns('Customer Payment - 18,750.75 - مؤسسة ميلانو الدولية - 09/26');
    expect(a.rtl, false);
    expect(a.runs, ['Customer', 'Payment', '-', '18,750.75', '-', 'مؤسسة ميلانو الدولية', '-', '09/26']);
    final b = mixedRuns('دفعة من Milano Co للفاتورة');
    expect(b.rtl, true);
    expect(b.runs, ['دفعة', 'من', 'Milano Co', 'للفاتورة']);
  });

  for (final lang in ['en', 'ar']) {
    test('statement PDF builds, oldest first ($lang)', () async {
      final data = OdooClientData({
        'linked': true,
        'ledger': [
          for (var i = 0; i < 60; i++)
            {
              'date': '2026-${(1 + i ~/ 6).toString().padLeft(2, '0')}-${(1 + i % 6 * 4).toString().padLeft(2, '0')}',
              'entry': i.isEven ? 'INV/2026/${1000 + i}' : 'PBNK1/2026/${500 + i}',
              'label': i.isEven ? 'فاتورة مبيعات' : 'Customer Payment - مؤسسة الاندلس - 09/26',
              'journal': i.isEven ? 'Customer Invoices' : 'Bank',
              'company': i < 40 ? 'Wood Panels Co' : 'WPC Service Center',
              'debit': i.isEven ? 1150.0 : 0,
              'credit': i.isEven ? 0 : 1000.0,
              'balance': 150.0 * (i ~/ 2 + 1),
              'residual': i > 55 && i.isEven ? 1150.0 : 0,
              'due': '2026-12-01',
            },
        ],
      });
      final l10n = lookupAppLocalizations(Locale(lang));
      final bytes = await buildStatementPdf(StatementPdfInput(
        l10n: l10n,
        locale: lang,
        clientName: 'مؤسسة الاندلس الانشائية للمقاولات',
        odooNames: const ['مؤسسة الاندلس الانشائية للمقاولات'],
        rows: data.ledger.sublist(12),
        opening: data.ledger[11].balance,
        from: DateTime(2026, 3, 1),
        to: DateTime(2026, 12, 13),
        openOnly: false,
        due: 2300,
        overdue: 1150,
        today: DateTime(2026, 12, 13),
        fonts: await loadReportFonts(),
        logo: await loadReportLogo(),
      ));
      expect(String.fromCharCodes(bytes.sublist(0, 5)), '%PDF-');
      final out = Platform.environment['STATEMENT_PDF_OUT'];
      if (out != null) File('$out/statement_$lang.pdf').writeAsBytesSync(bytes);
    });
  }
}
