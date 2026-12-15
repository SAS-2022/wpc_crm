import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/accounting/erp_accounting.dart';
import 'package:wpc_crm/features/erp/accounting/erp_accounting_repository.dart';
import 'package:wpc_crm/features/erp/accounting/erp_statements.dart';
import 'package:wpc_crm/features/erp/accounting/erp_statements_screens.dart';
import 'package:wpc_crm/features/erp/kit/erp_spec.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase_repository.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';
import 'package:wpc_crm/l10n/app_localizations_en.dart';

final l10n = AppLocalizationsEn();
final today = DateTime(2026, 12, 14);

ErpInvoice inv(int id, int customer, {String state = 'posted', String day = '2026-12-01'}) =>
    ErpInvoice({'id': id, 'name': 'INV/$id', 'state': state, 'day': day, 'customerId': customer, 'customer': 'C$customer', 'companyId': 1});

ErpReceivable item(int id, int customer, double residual, String due) => ErpReceivable({
      'id': id, 'moveId': id, 'entry': 'INV/$id', 'type': 'out_invoice', 'day': due, 'due': due, 'residual': residual,
      'customer': 'C$customer', 'customerId': customer, 'companyId': 1,
    });

ErpVendorBill bill(int id, int vendor, {double residual = 100, String due = '2026-12-20', bool refund = false, String state = 'posted'}) =>
    ErpVendorBill({
      'id': id, 'name': 'BILL/$id', 'state': state, 'paymentState': residual > 0 ? 'not_paid' : 'paid', 'residualSar': residual,
      'due': due, 'day': '2026-11-01', 'refund': refund, 'vendorId': vendor, 'vendor': 'V$vendor', 'companyId': 1,
    });

ErpPurchaseOrder po(int id, int vendor, {String state = 'purchase'}) =>
    ErpPurchaseOrder({'id': id, 'name': 'P$id', 'state': state, 'day': '2026-12-05', 'vendorId': vendor, 'vendor': 'V$vendor', 'companyId': 1});

Map<String, Object?> statementJson(String kind) => {
      'kind': kind,
      'partner': {'id': 7, 'name': 'Starwood', 'vat': '300000000000003', 'paymentTerm': '60 Days'},
      'summary': {'balance': 900, 'due': 1500, 'overdue': 1000},
      'ledger': [
        {'id': 1, 'date': '2026-10-01', 'entry': 'BILL/1', 'moveId': 11, 'type': 'in_invoice', 'debit': 0, 'credit': 1000, 'balance': 1000, 'residual': 1000, 'due': '2026-11-01'},
        {'id': 2, 'date': '2026-10-15', 'entry': 'PAY/1', 'moveId': 12, 'type': 'entry', 'debit': 600, 'credit': 0, 'balance': 400, 'residual': 0},
        {'id': 3, 'date': '2026-12-01', 'entry': 'BILL/2', 'moveId': 13, 'type': 'in_invoice', 'debit': 0, 'credit': 500, 'balance': 900, 'residual': 500, 'due': '2027-01-30'},
      ],
    };

void main() {
  test('customers: posted invoices + open receivables, balances from aging', () {
    final rows = customerStatementPartners(
      [inv(1, 10), inv(2, 10, day: '2026-12-09'), inv(3, 20, state: 'draft'), inv(4, 30)],
      customerAging([item(1, 10, 300, '2026-11-01'), item(2, 40, 50, '2026-12-30')], today),
    );
    expect(rows.map((r) => r.id), [10, 30, 40]);
    final c10 = rows.first;
    expect(c10.documents, 2);
    expect(c10.last, DateTime(2026, 12, 9));
    expect(c10.due, 300);
    expect(c10.overdue, 300);
    expect(rows.last.documents, 0);
    expect(rows.last.due, 50);
  });

  test('suppliers: bills (refunds lower what we owe) + confirmed POs', () {
    final rows = vendorStatementPartners(
      [bill(1, 7, due: '2026-11-01'), bill(2, 7, residual: 30, refund: true), bill(3, 8, state: 'draft')],
      [po(1, 9), po(2, 10, state: 'draft')],
      today,
    );
    expect(rows.map((r) => r.id), [7, 9]);
    expect(rows.first.due, 70);
    expect(rows.first.overdue, 100);
    expect(rows.first.documents, 2);
    expect(rows.last.due, 0);
    final spec = statementPartnerSpec(l10n, StatementKind.vendor, money: (v) => '$v', day: (d) => '$d');
    expect(applyErpView(spec, rows, const ErpView(filters: {'open'}), today).rows.map((r) => r.id), [7]);
    expect(applyErpView(spec, rows, const ErpView(), today).counts['overdue'], 1);
  });

  test('statement from the server shape; kinds round-trip in routes', () {
    final s = ErpStatement(statementJson('vendor'));
    expect(s.kind, StatementKind.vendor);
    expect(s.name, 'Starwood');
    expect(s.due, 1500);
    expect(s.ledger.map((r) => r.balance), [1000, 400, 900]);
    expect(s.ledger.first.moveId, 11);
    expect(s.ledger.first.overdueOn(today), isTrue);
    expect(StatementKind.of(StatementKind.vendor.short), StatementKind.vendor);
    expect(StatementKind.of('c'), StatementKind.customer);
    expect(StatementKind.of(null), StatementKind.customer);
  });

  for (final (w, lang) in [(390.0, 'en'), (1400.0, 'en'), (1400.0, 'ar')]) {
    testWidgets('statements pages render at $w $lang', (tester) async {
      tester.view.physicalSize = Size(w, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> pump(Widget page) async {
        await tester.pumpWidget(ProviderScope(
          overrides: [
            erpInvoicesProvider.overrideWith((ref) => Stream.value([inv(1, 10), inv(2, 30)])),
            erpReceivablesProvider.overrideWith((ref) => Stream.value([item(1, 10, 300, '2026-11-01')])),
            erpVendorBillsProvider.overrideWith((ref) => Stream.value([bill(1, 7)])),
            erpPurchaseOrdersProvider.overrideWith((ref) => Stream.value([po(1, 9)])),
            clientOwnerNameProvider.overrideWith((ref) => (_) => null),
            erpStatementProvider.overrideWith((ref, key) async => ErpStatement(statementJson(key.$1.value))),
          ],
          child: MaterialApp(
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ));
        await tester.pumpAndSettle();
      }

      await pump(const ErpStatementsScreen());
      expect(find.text('C10'), findsWidgets);
      await pump(const ErpStatementsScreen(kind: StatementKind.vendor));
      expect(find.text('V7'), findsWidgets);
      await pump(const ErpPartnerStatementScreen(kind: StatementKind.vendor, partnerId: 7));
      expect(find.text('BILL/2'), findsWidgets);
      if (lang == 'en') expect(find.text('We owe them'), findsOneWidget);
    });
  }
}
