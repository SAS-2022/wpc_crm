import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/kit/erp_list_view.dart';
import 'package:wpc_crm/features/erp/kit/erp_spec.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/features/odoo/odoo_order_page.dart';
import 'package:wpc_crm/features/odoo/odoo_specs.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';
import 'package:wpc_crm/l10n/app_localizations_en.dart';

// ERP UI kit (step 3): list logic + the Odoo specs on it, and renders of the
// list (phone cards / web table, EN + AR) and the order record page.

class _Row {
  _Row(this.name, this.amount, this.date, {this.open = false, this.cancelled = false});
  final String name;
  final double amount;
  final DateTime? date;
  final bool open, cancelled;
}

ErpListSpec<_Row> _spec() => ErpListSpec<_Row>(
      id: 'rows',
      title: (r) => r.name,
      search: (r) => r.name,
      dateOf: (r) => r.date,
      defaultSort: const ErpSort('date'),
      columns: [
        ErpColumn(id: 'name', label: 'Name', value: (r) => r.name),
        ErpColumn(id: 'date', label: 'Date', value: (r) => r.date, kind: ErpKind.date),
        ErpColumn(id: 'amount', label: 'Amount', value: (r) => r.amount, kind: ErpKind.money, total: true),
        ErpColumn(id: 'extra', label: 'Extra', value: (r) => '', hidden: true),
        ErpColumn(id: 'openOnly', label: 'Open', value: (r) => r.amount, visibleWhen: (v) => v.has('open')),
      ],
      filters: [
        ErpFilter(id: 'open', label: (n) => 'Open ($n)', test: (r) => r.open),
        ErpFilter(id: 'cancelled', label: (n) => 'Cancelled ($n)', test: (r) => r.cancelled, kind: ErpFilterKind.include),
      ],
    );

void main() {
  final today = DateTime(2026, 12, 13);
  final rows = [
    _Row('مؤسسة أحمد', 100, DateTime(2025, 1, 5)),
    _Row('Beta', 200, DateTime(2026, 3, 1), open: true),
    _Row('Gamma', 50, DateTime(2026, 12, 2), cancelled: true),
    _Row('Delta', 75, DateTime(2026, 12, 2), open: true),
    _Row('No date', 10, null),
  ];

  group('applyErpView', () {
    test('default: cancelled hidden, newest first, ties keep their order reversed', () {
      final r = applyErpView(_spec(), rows, const ErpView(), today);
      expect([for (final x in r.rows) x.name], ['Delta', 'Beta', 'مؤسسة أحمد', 'No date']);
      expect(r.counts, {'open': 2, 'cancelled': 1});
    });

    test('include filter shows only the hidden rows when ticked; only filter keeps matches', () {
      final withCancelled = applyErpView(_spec(), rows, const ErpView(filters: {'cancelled'}), today);
      expect([for (final x in withCancelled.rows) x.name], ['Gamma']);
      final open = applyErpView(_spec(), rows, const ErpView(filters: {'open'}), today);
      expect([for (final x in open.rows) x.name], ['Delta', 'Beta']);
    });

    test('search folds Arabic letter forms', () {
      final r = applyErpView(_spec(), rows, const ErpView(query: 'مؤسسه احمد'), today);
      expect([for (final x in r.rows) x.name], ['مؤسسة أحمد']);
    });

    test('period: rows before it are kept apart, undated rows drop out', () {
      final r = applyErpView(_spec(), rows, const ErpView(period: ErpPeriodKind.thisYear), today);
      expect([for (final x in r.inOrder) x.name], ['Beta', 'Delta']);
      expect([for (final x in r.before) x.name], ['مؤسسة أحمد']);
      expect(r.from, DateTime(2026));
      final custom = applyErpView(
        _spec(),
        rows,
        ErpView(period: ErpPeriodKind.custom, from: DateTime(2026, 12, 2), to: DateTime(2026, 12, 2)),
        today,
      );
      expect([for (final x in custom.inOrder) x.name], ['Delta']);
    });

    test('sorting by a column, both ways', () {
      final up = applyErpView(_spec(), rows, const ErpView(sort: ErpSort('amount', descending: false)), today);
      expect([for (final x in up.rows) x.amount], [10, 75, 100, 200]);
      final down = applyErpView(_spec(), rows, const ErpView(sort: ErpSort('amount')), today);
      expect([for (final x in down.rows) x.amount], [200, 100, 75, 10]);
    });

    test('12 months starts the day after the same date last year', () {
      final (from, to) = erpPeriodRange(const ErpView(period: ErpPeriodKind.months12), today);
      expect(from, DateTime(2025, 12, 14));
      expect(to, isNull);
    });
  });

  test('visible columns and totals', () {
    final spec = _spec();
    expect([for (final c in visibleErpColumns(spec, const ErpView())) c.id], ['name', 'date', 'amount']);
    expect([for (final c in visibleErpColumns(spec, const ErpView(filters: {'open'}, hiddenColumns: {'date'}))) c.id],
        ['name', 'amount', 'extra', 'openOnly']);
    expect(erpTotal(spec.column('amount')!, rows), 435);
  });

  group('Odoo specs', () {
    final l10n = AppLocalizationsEn();
    OdooOrder order(String name, String state, {double total = 100, String invoice = '', List<Map<String, Object?>>? lines}) =>
        OdooOrder({
          'id': name.hashCode,
          'name': name,
          'state': state,
          'date': '2026-12-01 07:00:00',
          'total': total,
          'untaxed': total / 1.15,
          'invoiceStatus': invoice,
          'lines': lines ?? [
            {'product': 'SW 139 MFC 280*210*18', 'ref': 'SW139', 'qty': 2, 'priceUnit': 50, 'subtotal': 100, 'uom': 'Pnl'},
          ],
        });

    test('order list: cancelled hidden until ticked, to invoice filter, line search', () {
      final spec = orderListSpec(l10n, quotations: false, money: (v, c) => '$v', day: (d) => '$d');
      final orders = [order('S1', 'sale', invoice: 'to invoice'), order('S2', 'sale', invoice: 'invoiced'), order('S3', 'cancel')];
      expect(applyErpView(spec, orders, const ErpView(), today).rows.length, 2);
      expect([for (final o in applyErpView(spec, orders, const ErpView(filters: {'cancelled'}), today).rows) o.name], ['S3']);
      expect([for (final o in applyErpView(spec, orders, const ErpView(filters: {'toInvoice'}), today).rows) o.name], ['S1']);
      expect(applyErpView(spec, orders, const ErpView(query: 'sw139'), today).rows.length, 2);
    });

    test('quotations: empty ones hidden until ticked', () {
      final spec = orderListSpec(l10n, quotations: true, money: (v, c) => '$v', day: (d) => '$d');
      final qs = [order('Q1', 'draft'), order('Q2', 'sent', total: 0, lines: const [])];
      final r = applyErpView(spec, qs, const ErpView(), today);
      expect([for (final o in r.rows) o.name], ['Q1']);
      expect(r.counts['empty'], 1);
    });

    test('statuses: state, invoicing, delivery', () {
      final s = orderStatuses(l10n, OdooOrder({'state': 'sale', 'invoiceStatus': 'to invoice', 'deliveryStatus': 'partial'}));
      expect([for (final x in s) x.label], ['Sales order', 'To invoice', 'Partly delivered']);
      expect([for (final x in s) x.tone], [ErpTone.done, ErpTone.waiting, ErpTone.waiting]);
      expect(orderStatuses(l10n, OdooOrder({'state': 'cancel'})).first.tone, ErpTone.danger);
    });

    test('ledger balances: opening before the period, closing at its end', () {
      OdooLedgerRow row(String date, double balance) => OdooLedgerRow({'date': date, 'balance': balance, 'entry': date});
      final ledger = [row('2026-01-10', 100), row('2026-03-01', 250), row('2026-06-01', 50), row('2026-11-01', 400)];
      expect(ledgerBalances(ledger, null, null), (0.0, 400.0));
      expect(ledgerBalances(ledger, DateTime(2026, 2), DateTime(2026, 7)), (100.0, 50.0));
      expect(ledgerBalances(ledger, DateTime(2026, 12), null), (400.0, 400.0));
    });

    test('ledger: open-items filter swaps balance for the open column', () {
      final spec = ledgerSpec(l10n, today: today, money: (v) => '$v', day: (d) => '$d');
      expect(visibleErpColumns(spec, const ErpView()).map((c) => c.id), contains('balance'));
      final open = visibleErpColumns(spec, const ErpView(filters: {'open'})).map((c) => c.id);
      expect(open, contains('residual'));
      expect(open, isNot(contains('balance')));
    });
  });

  group('renders', () {
    final orders = [
      for (var i = 0; i < 60; i++)
        OdooOrder({
          'id': i,
          'name': 'S0$i',
          'state': i % 7 == 0 ? 'cancel' : 'sale',
          'date': '2026-${(i % 12 + 1).toString().padLeft(2, '0')}-0${i % 9 + 1} 07:00:00',
          'salesperson': 'Sami Mansour',
          'company': 'Wood Panels Co',
          'customerRef': i.isEven ? 'PO-$i' : '',
          'invoiceStatus': i % 3 == 0 ? 'to invoice' : 'invoiced',
          'deliveryStatus': i % 4 == 0 ? 'partial' : 'full',
          'untaxed': 1000.0 + i,
          'tax': 150,
          'total': 1150.0 + i,
          'lines': [
            {'product': 'SW 139 Pusula MFC 280*210*18 long name of a panel', 'qty': 3, 'delivered': 1, 'priceUnit': 350, 'discount': 5, 'subtotal': 1000, 'uom': 'Pnl'},
          ],
        }),
    ];

    Widget app(String lang, Widget child) => MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );

    for (final (w, lang) in [(380.0, 'en'), (380.0, 'ar'), (1300.0, 'en'), (1300.0, 'ar')]) {
      testWidgets('order list at $w px in $lang', (tester) async {
        tester.view.physicalSize = Size(w, 2000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(
          lang,
          Builder(
            builder: (context) => Scaffold(
              body: ErpListView<OdooOrder>(
                spec: orderListSpec(AppLocalizations.of(context), quotations: false, money: (v, c) => '$v $c', day: (d) => '$d'),
                items: orders,
                onOpen: (_) {},
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.textContaining('S0'), findsWidgets);
      });

      testWidgets('order page at $w px in $lang', (tester) async {
        tester.view.physicalSize = Size(w, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(lang, OdooOrderPage(order: orders[4], clientId: 'c', clientName: 'Client with a long name')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('S04'), findsWidgets);
      });
    }
  });
}
