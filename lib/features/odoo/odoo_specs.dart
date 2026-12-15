import '../../l10n/app_localizations.dart';
import '../erp/kit/erp_spec.dart';
import 'odoo_client_data.dart';

/// Odoo documents described for the ERP UI kit (step 3, 2026-12-13): the
/// client page's Quotations / Sales orders / Statement tabs and the order
/// page's lines. Pure (tested in `test/erp_kit_test.dart`); amounts are
/// formatted by the kit, the [money] callback only for card amounts.

String odooStateLabel(AppLocalizations l10n, String s) => switch (s) {
      'draft' => l10n.odooStateQuotation,
      'sent' => l10n.odooStateSent,
      'sale' => l10n.odooStateOrder,
      'cancel' => l10n.odooStateCancelled,
      _ => s,
    };

String odooInvoiceLabel(AppLocalizations l10n, String s) => switch (s) {
      'invoiced' => l10n.odooInvoiced,
      'to invoice' => l10n.odooToInvoice,
      'upselling' => l10n.odooUpselling,
      _ => '',
    };

String odooDeliveryLabel(AppLocalizations l10n, String s) => switch (s) {
      'full' => l10n.odooDelivered,
      'partial' || 'started' => l10n.odooPartlyDelivered,
      'pending' => l10n.odooNotDelivered,
      _ => '',
    };

/// Status pills of an order / quotation.
List<ErpStatus> orderStatuses(AppLocalizations l10n, OdooOrder o, {String Function(DateTime d)? day}) {
  final invoice = odooInvoiceLabel(l10n, o.invoiceStatus);
  final delivery = o.isConfirmed ? odooDeliveryLabel(l10n, o.deliveryStatus) : '';
  return [
    ErpStatus(odooStateLabel(l10n, o.state),
        o.isCancelled ? ErpTone.danger : (o.isConfirmed ? ErpTone.done : (o.state == 'sent' ? ErpTone.info : ErpTone.neutral))),
    if (invoice.isNotEmpty) ErpStatus(invoice, o.invoiceStatus == 'to invoice' ? ErpTone.waiting : ErpTone.neutral),
    if (delivery.isNotEmpty) ErpStatus(delivery, o.deliveryStatus == 'full' ? ErpTone.neutral : ErpTone.waiting),
    if (o.isQuotation && o.isEmpty) ErpStatus(l10n.odooEmptyQuotation, ErpTone.neutral),
    if (o.isQuotation && o.validity != null && day != null) ErpStatus(l10n.odooValidUntil(day(o.validity!)), ErpTone.neutral),
  ];
}

String _orderSearch(OdooOrder o) => [
      o.name,
      o.customerRef,
      o.salesperson,
      o.contact,
      for (final l in o.lines) ...[l.name, l.ref, l.decorCode],
    ].join(' ');

/// Quotations (draft / sent) or sales orders (confirmed / cancelled) of a client.
ErpListSpec<OdooOrder> orderListSpec(
  AppLocalizations l10n, {
  required bool quotations,
  required String Function(double v, String currency) money,
  required String Function(DateTime? d) day,
}) =>
    ErpListSpec<OdooOrder>(
      id: quotations ? 'quotations' : 'sales_orders',
      model: 'sale.order',
      collection: 'erp_sale_orders',
      searchHint: l10n.odooSearchOrders,
      search: _orderSearch,
      dateOf: (o) => o.date,
      defaultSort: const ErpSort('date'),
      emptyText: quotations ? l10n.odooNoQuotations : l10n.odooNoOrders,
      title: (o) => o.name,
      amount: (o) => money(o.total, o.currency),
      cardLines: (o) => [
        [day(o.date), o.salesperson, o.company, o.contact].where((x) => x.isNotEmpty).join(' · '),
      ],
      statuses: (o) => orderStatuses(l10n, o, day: (d) => day(d)),
      columns: [
        ErpColumn(
          id: 'number',
          label: l10n.erpColNumber,
          value: (o) => o.name,
          width: 150,
          bold: true,
        ),
        ErpColumn(id: 'date', label: l10n.odooColDate, value: (o) => o.date, kind: ErpKind.date, width: 105),
        if (quotations)
          ErpColumn(id: 'validity', label: l10n.erpColValidUntil, value: (o) => o.validity, kind: ErpKind.date, width: 105),
        ErpColumn(id: 'salesperson', label: l10n.erpColSalesperson, value: (o) => o.salesperson),
        ErpColumn(id: 'contact', label: l10n.erpColContact, value: (o) => o.contact, hidden: true),
        ErpColumn(id: 'company', label: l10n.odooCompany, value: (o) => o.company, hidden: true),
        ErpColumn(id: 'customerRef', label: l10n.erpColCustomerRef, value: (o) => o.customerRef, hidden: true, sortable: false),
        ErpColumn(id: 'status', label: l10n.erpColStatus, value: (o) => o.state == 'cancel' ? 9 : ['draft', 'sent', 'sale'].indexOf(o.state), kind: ErpKind.status, width: 230),
        ErpColumn(id: 'untaxed', label: l10n.odooUntaxed, value: (o) => o.untaxed, kind: ErpKind.money, width: 130, total: true, hidden: true),
        ErpColumn(id: 'total', label: l10n.odooTotal, value: (o) => o.total, kind: ErpKind.money, width: 130, total: true, bold: true),
      ],
      filters: [
        if (!quotations)
          ErpFilter(id: 'toInvoice', label: l10n.odooToInvoiceCount, test: (o) => o.isConfirmed && o.invoiceStatus == 'to invoice'),
        if (!quotations)
          ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (o) => o.isCancelled, kind: ErpFilterKind.include),
        if (quotations)
          ErpFilter(id: 'empty', label: l10n.odooShowEmptyQuotations, test: (o) => o.isEmpty, kind: ErpFilterKind.include),
      ],
    );

/// Lines of one order (web table on the order page).
List<ErpColumn<OdooLine>> orderLineColumns(AppLocalizations l10n, OdooOrder o) => [
      ErpColumn(
        id: 'item',
        label: l10n.odooColItem,
        value: (l) => l.name,
        secondary: (l) => [
          if (l.isProduct && l.description.isNotEmpty && l.description != l.name && !l.description.endsWith(l.name)) l.description,
        ].join(),
      ),
      // Sections / notes (quotations written from WPC) show only their text.
      ErpColumn(id: 'qty', label: l10n.odooColQty, value: (l) => l.isProduct ? l.qty : null, kind: ErpKind.qty, width: 110, secondary: (l) => l.uom),
      if (o.isConfirmed)
        ErpColumn(
          id: 'delivered',
          label: l10n.odooDelivered,
          value: (l) => l.isProduct ? l.delivered : null,
          kind: ErpKind.qty,
          width: 110,
          tone: (l) => l.isProduct && l.delivered < l.qty ? ErpTone.waiting : null,
        ),
      ErpColumn(id: 'price', label: l10n.odooColPrice, value: (l) => l.isProduct ? l.priceUnit : null, kind: ErpKind.money, width: 120),
      ErpColumn(id: 'discount', label: l10n.odooColDiscount, value: (l) => l.isProduct ? l.discount : null, kind: ErpKind.percent, width: 90),
      ErpColumn(id: 'subtotal', label: l10n.odooColTotalValue, value: (l) => l.isProduct ? l.subtotal : null, kind: ErpKind.money, width: 140, total: true, bold: true),
    ];

/// The client's receivable journal items (Statement tab), oldest first in
/// [OdooClientData.ledger]; shown newest first.
ErpListSpec<OdooLedgerRow> ledgerSpec(
  AppLocalizations l10n, {
  required DateTime today,
  required String Function(double v) money,
  required String Function(DateTime? d) day,
}) {
  bool open(ErpView v) => v.has('open');
  String label(OdooLedgerRow r) =>
      [r.label, if (r.ref.isNotEmpty && r.ref != r.label) r.ref].where((x) => x.isNotEmpty).join(' · ');
  return ErpListSpec<OdooLedgerRow>(
    id: 'statement',
    model: 'account.move.line',
    search: (r) => '${r.entry} ${r.label} ${r.ref} ${r.journal}',
    dateOf: (r) => r.date,
    defaultSort: const ErpSort('date'),
    emptyText: l10n.odooNoEntries,
    title: (r) => r.entry,
    amount: (r) => r.debit > 0 ? money(r.debit) : '− ${money(r.credit)}',
    cardLines: (r) => [
      [
        day(r.date),
        label(r),
        if (r.isOpen && r.due != null) l10n.odooDueOn(day(r.due)),
        r.isOpen ? l10n.odooOpenAmount(money(r.residual)) : l10n.odooBalanceAfter(money(r.balance)),
      ].where((x) => x.isNotEmpty).join(' · '),
    ],
    statuses: (r) => [if (r.overdueOn(today)) ErpStatus(l10n.odooOverdue, ErpTone.danger)],
    columns: [
      ErpColumn(id: 'date', label: l10n.odooColDate, value: (r) => r.date, kind: ErpKind.date, width: 105),
      ErpColumn(id: 'entry', label: l10n.odooColEntry, value: (r) => r.entry, width: 160, bold: true),
      ErpColumn(id: 'label', label: l10n.odooColLabel, value: label, sortable: false),
      ErpColumn(
        id: 'due',
        label: l10n.odooColDue,
        value: (r) => r.isOpen ? r.due : null,
        kind: ErpKind.date,
        width: 105,
        tone: (r) => r.overdueOn(today) ? ErpTone.danger : null,
      ),
      ErpColumn(id: 'debit', label: l10n.odooColDebit, value: (r) => r.debit > 0 ? r.debit : null, kind: ErpKind.money, width: 120, total: true),
      ErpColumn(id: 'credit', label: l10n.odooColCredit, value: (r) => r.credit > 0 ? r.credit : null, kind: ErpKind.money, width: 120, total: true),
      ErpColumn(
        id: 'balance',
        label: l10n.odooColBalance,
        value: (r) => r.balance,
        kind: ErpKind.money,
        width: 130,
        bold: true,
        visibleWhen: (v) => !open(v),
      ),
      ErpColumn(
        id: 'residual',
        label: l10n.odooColOpen,
        value: (r) => r.residual,
        kind: ErpKind.money,
        width: 130,
        bold: true,
        total: true,
        visibleWhen: open,
      ),
    ],
    filters: [
      ErpFilter(id: 'open', label: (_) => l10n.odooOpenItemsOnly, test: (r) => r.isOpen),
    ],
  );
}

/// Opening balance (running balance of the last entry before [from]) and
/// closing balance (last entry up to [to]) of a ledger, whatever the search.
(double, double) ledgerBalances(List<OdooLedgerRow> ledger, DateTime? from, DateTime? to) {
  var opening = 0.0;
  double? closing;
  final end = to == null ? null : DateTime(to.year, to.month, to.day + 1);
  for (final r in ledger) {
    final d = r.date;
    if (from != null && d != null && d.isBefore(from)) {
      opening = r.balance;
      continue;
    }
    if (end != null && d != null && !d.isBefore(end)) continue;
    closing = r.balance;
  }
  return (opening, closing ?? opening);
}
