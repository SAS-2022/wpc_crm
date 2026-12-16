import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../../odoo/odoo_specs.dart';
import '../kit/erp_spec.dart';

// Accounting workspace (ERP plan step 6, 2026-12-14; web, developer only for
// now): customer invoices / credit notes, customer payments and open
// receivable items from the Odoo mirror (`erp_invoices`, `erp_payments`,
// `erp_receivables`, functions/odooSync/accounting.js). Pure: models, aging,
// collections, overview, list specs (tested in test/erp_accounting_test.dart).

double _num(Object? v) => v is num ? v.toDouble() : 0;
String _str(Object? v) => v is String ? v : '';
int? _int(Object? v) => (v as num?)?.toInt();
String? _clientId(Object? v) => v is String && v.isNotEmpty ? v : null;
DateTime? _day(Object? v) => _str(v).isEmpty ? null : DateTime.tryParse(_str(v));

DateTime _start(DateTime d) => DateTime(d.year, d.month, d.day);

class ErpInvoice {
  ErpInvoice(Map<String, Object?> m)
      : _raw = m,
        id = _int(m['id']) ?? 0,
        testOrderId = (m['testOrderId'] as num?)?.toInt(),
        name = _str(m['name']),
        refund = m['refund'] == true,
        state = _str(m['state']),
        paymentState = _str(m['paymentState']),
        day = _day(m['day']),
        due = _day(m['due']),
        contact = _str(m['contact']),
        customer = _str(m['customer']),
        customerId = _int(m['customerId']),
        clientId = _clientId(m['clientId']),
        salesperson = _str(m['salesperson']),
        salespersonId = _int(m['salespersonId']),
        untaxed = _num(m['untaxed']),
        tax = _num(m['tax']),
        total = _num(m['total']),
        residual = _num(m['residual']),
        origin = _str(m['origin']),
        ref = _str(m['ref']),
        company = _str(m['company']),
        companyId = _int(m['companyId']),
        currency = _str(m['currency']).isEmpty ? 'SAR' : _str(m['currency']),
        paymentTerm = _str(m['paymentTerm']),
        journal = _str(m['journal']),
        reversedOf = _str(m['reversedOf']),
        hasPdf = m['hasPdf'] == true,
        products = _str(m['products']),
        gone = m['gone'] == true,
        lines = [for (final l in (m['lines'] as List? ?? const [])) if (l is Map) OdooLine(l.map((k, v) => MapEntry('$k', v)))];

  final Map<String, Object?> _raw;

  /// The WPC quotation it belongs to (test copy only: erp_test_*).
  final int? testOrderId;
  final int id;
  final String name, state, paymentState, contact, customer, salesperson, origin, ref, company, currency;
  final String paymentTerm, journal, reversedOf, products;
  final bool refund, hasPdf, gone;
  final DateTime? day, due;
  final int? customerId, companyId, salespersonId;
  final String? clientId;
  final double untaxed, tax, total, residual;
  final List<OdooLine> lines;

  bool get isPosted => state == 'posted';
  bool get isDraft => state == 'draft';
  bool get isCancelled => state == 'cancel';
  bool get isOpen => isPosted && residual.abs() >= 0.005 && paymentState != 'reversed';

  /// Open invoice whose due date has passed.
  bool overdueOn(DateTime today) => isOpen && !refund && due != null && due!.isBefore(_start(today));

  /// + for invoices, − for credit notes (totals over both).
  double get signedUntaxed => refund ? -untaxed : untaxed;
  double get signedResidual => refund ? -residual : residual;

  ErpInvoice withLines(List<Object?> rows) => ErpInvoice({..._raw, 'lines': rows});
}

class ErpPayment {
  ErpPayment(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        day = _day(m['day']),
        amount = _num(m['amount']),
        inbound = m['inbound'] != false,
        state = _str(m['state']),
        journal = _str(m['journal']),
        method = _str(m['method']),
        memo = _str(m['memo']),
        contact = _str(m['contact']),
        customer = _str(m['customer']),
        customerId = _int(m['customerId']),
        clientId = _clientId(m['clientId']),
        company = _str(m['company']),
        companyId = _int(m['companyId']),
        currency = _str(m['currency']).isEmpty ? 'SAR' : _str(m['currency']),
        matched = m['matched'] == true,
        gone = m['gone'] == true,
        invoices = [
          for (final i in (m['invoices'] as List? ?? const []))
            if (i is Map) (id: _int(i['id']) ?? 0, name: _str(i['name'])),
        ];

  final int id;
  final String name, state, journal, method, memo, contact, customer, company, currency;
  final DateTime? day;
  final double amount;
  final bool inbound, matched, gone;
  final int? customerId, companyId;
  final String? clientId;
  final List<({int id, String name})> invoices;

  /// Money that came in (posted / in process).
  bool get counts => state == 'paid' || state == 'in_process';
  double get signed => inbound ? amount : -amount;
}

/// An open posted receivable journal item (invoice, credit note, unmatched
/// payment, opening balance …).
class ErpReceivable {
  ErpReceivable(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        moveId = _int(m['moveId']),
        entry = _str(m['entry']),
        type = _str(m['type']),
        day = _day(m['day']),
        due = _day(m['due']),
        label = _str(m['label']),
        ref = _str(m['ref']),
        origin = _str(m['origin']),
        journal = _str(m['journal']),
        residual = _num(m['residual']),
        amount = _num(m['amount']),
        contact = _str(m['contact']),
        customer = _str(m['customer']),
        customerId = _int(m['customerId']),
        clientId = _clientId(m['clientId']),
        salesperson = _str(m['salesperson']),
        company = _str(m['company']),
        companyId = _int(m['companyId']),
        gone = m['gone'] == true;

  final int id;
  final int? moveId, customerId, companyId;
  final String entry, type, label, ref, origin, journal, contact, customer, salesperson, company;
  final String? clientId;
  final DateTime? day, due;
  final double residual, amount;
  final bool gone;

  bool get isInvoice => type == 'out_invoice' || type == 'out_refund';

  /// Days past due (0 = not due yet).
  int daysLate(DateTime today) {
    final d = due ?? day;
    if (d == null) return 0;
    final n = _start(today).difference(_start(d)).inDays;
    return n > 0 ? n : 0;
  }

  /// Owed and past due (credits never count as overdue).
  bool overdueOn(DateTime today) => residual > 0 && daysLate(today) > 0;
}

/// Aging buckets (days past due).
enum AgingBucket { current, d30, d60, d90, older }

AgingBucket agingBucketOf(int daysLate) => daysLate <= 0
    ? AgingBucket.current
    : daysLate <= 30
        ? AgingBucket.d30
        : daysLate <= 60
            ? AgingBucket.d60
            : daysLate <= 90
                ? AgingBucket.d90
                : AgingBucket.older;

/// One customer's open items summed by age.
class CustomerAging {
  CustomerAging({
    required this.key,
    required this.customer,
    required this.customerId,
    required this.clientId,
    required this.salesperson,
    required this.companies,
    required this.items,
    required this.buckets,
    required this.oldestDue,
  });

  /// `customerId` as text, or 'none' for items without a partner.
  final String key;
  final String customer;
  final int? customerId;
  final String? clientId;

  /// CRM owner of the client when linked, else the Odoo salesperson of the
  /// biggest open invoice ('' = none).
  final String salesperson;
  final Set<String> companies;
  final List<ErpReceivable> items;
  final Map<AgingBucket, double> buckets;
  final DateTime? oldestDue;

  double get total => buckets.values.fold(0.0, (s, v) => s + v);
  double get overdue => total - (buckets[AgingBucket.current] ?? 0);
  double bucket(AgingBucket b) => buckets[b] ?? 0;
}

/// Open items → one row per customer. [ownerOf] = the CRM salesperson name of
/// a client id (null / '' = use Odoo's). Customers whose items net to zero
/// are left out.
List<CustomerAging> customerAging(
  List<ErpReceivable> items,
  DateTime today, {
  int? companyId,
  String? Function(String clientId)? ownerOf,
}) {
  final groups = <String, List<ErpReceivable>>{};
  for (final i in items) {
    if (i.gone || (companyId != null && i.companyId != companyId)) continue;
    groups.putIfAbsent(i.customerId?.toString() ?? 'none', () => []).add(i);
  }
  final out = <CustomerAging>[];
  for (final MapEntry(key: key, value: list) in groups.entries) {
    final buckets = {for (final b in AgingBucket.values) b: 0.0};
    DateTime? oldest;
    String? clientId;
    var name = '';
    ErpReceivable? biggest;
    for (final i in list) {
      // Credits (unmatched payments, credit notes) lower the current bucket.
      final b = i.residual > 0 ? agingBucketOf(i.daysLate(today)) : AgingBucket.current;
      buckets[b] = buckets[b]! + i.residual;
      if (i.residual > 0 && i.daysLate(today) > 0) {
        final d = i.due ?? i.day;
        if (d != null && (oldest == null || d.isBefore(oldest))) oldest = d;
      }
      clientId ??= i.clientId;
      if (name.isEmpty) name = i.customer.isEmpty ? i.contact : i.customer;
      if (i.salesperson.isNotEmpty && (biggest == null || i.residual > biggest.residual)) biggest = i;
    }
    for (final b in AgingBucket.values) {
      buckets[b] = (buckets[b]! * 100).roundToDouble() / 100;
    }
    final owner = clientId == null ? null : ownerOf?.call(clientId)?.trim();
    final row = CustomerAging(
      key: key,
      customer: name,
      customerId: list.first.customerId,
      clientId: clientId,
      salesperson: owner != null && owner.isNotEmpty ? owner : biggest?.salesperson ?? '',
      companies: {for (final i in list) if (i.company.isNotEmpty) i.company},
      items: list..sort((a, b) => (a.due ?? DateTime(0)).compareTo(b.due ?? DateTime(0))),
      buckets: buckets,
      oldestDue: oldest,
    );
    if (row.total.abs() >= 0.01) out.add(row);
  }
  out.sort((a, b) => b.overdue.compareTo(a.overdue));
  return out;
}

/// Collections per salesperson: overdue customers as of today + what came
/// in during the chosen period.
class CollectionRow {
  CollectionRow(this.salesperson, this.customers, {this.collected = 0, this.paymentCount = 0});
  final String salesperson;
  final List<CustomerAging> customers;

  /// Customer payments in the period (refunds subtracted).
  final double collected;
  final int paymentCount;

  double get overdue => customers.fold(0.0, (s, c) => s + c.overdue);
  double get older => customers.fold(0.0, (s, c) => s + c.bucket(AgingBucket.older));
  double get total => customers.fold(0.0, (s, c) => s + c.total);
}

/// Who a payment counts for: the CRM owner of its client, else the Odoo
/// salesperson of the first invoice it paid, else the customer's aging row
/// salesperson ('' = none).
String paymentSalesperson(
  ErpPayment p, {
  String? Function(String clientId)? ownerOf,
  Map<int, String> invoiceSalesperson = const {},
  Map<int, String> customerSalesperson = const {},
}) {
  final owner = p.clientId == null ? null : ownerOf?.call(p.clientId!)?.trim();
  if (owner != null && owner.isNotEmpty) return owner;
  for (final i in p.invoices) {
    final sp = invoiceSalesperson[i.id];
    if (sp != null && sp.isNotEmpty) return sp;
  }
  return customerSalesperson[p.customerId] ?? '';
}

/// [aging] rows with overdue amounts, per salesperson; with [payments],
/// payments dated [from]…[to] (both included, null = open) are added as
/// collected (salespeople who only collected get a row too).
List<CollectionRow> collections(
  List<CustomerAging> aging, {
  List<ErpPayment> payments = const [],
  List<ErpInvoice> invoices = const [],
  String? Function(String clientId)? ownerOf,
  DateTime? from,
  DateTime? to,
  int? companyId,
}) {
  final by = <String, List<CustomerAging>>{};
  for (final c in aging) {
    if (c.overdue <= 0.005) continue;
    by.putIfAbsent(c.salesperson, () => []).add(c);
  }
  final collected = <String, double>{};
  final counts = <String, int>{};
  if (payments.isNotEmpty) {
    final invoiceSp = {for (final v in invoices) if (v.salesperson.isNotEmpty) v.id: v.salesperson};
    final customerSp = {for (final c in aging) if (c.customerId != null && c.salesperson.isNotEmpty) c.customerId!: c.salesperson};
    final end = to == null ? null : DateTime(to.year, to.month, to.day + 1);
    for (final p in payments) {
      if (p.gone || !p.counts || p.day == null) continue;
      if (companyId != null && p.companyId != companyId) continue;
      if (from != null && p.day!.isBefore(from)) continue;
      if (end != null && !p.day!.isBefore(end)) continue;
      final sp = paymentSalesperson(p, ownerOf: ownerOf, invoiceSalesperson: invoiceSp, customerSalesperson: customerSp);
      collected[sp] = (collected[sp] ?? 0) + p.signed;
      if (p.inbound) counts[sp] = (counts[sp] ?? 0) + 1;
    }
  }
  final names = {...by.keys, ...collected.keys};
  return [
    for (final n in names)
      CollectionRow(n, by[n] ?? const [], collected: ((collected[n] ?? 0) * 100).roundToDouble() / 100, paymentCount: counts[n] ?? 0),
  ]..sort((a, b) {
      final c = b.overdue.compareTo(a.overdue);
      return c != 0 ? c : b.collected.compareTo(a.collected);
    });
}

/// Confirmed orders waiting for an invoice (Odoo's "To invoice"), biggest first.
List<OdooOrder> ordersToInvoice(List<OdooOrder> orders, {int? companyId}) => [
      for (final o in orders)
        if (!o.gone && o.toInvoice && (companyId == null || o.companyId == companyId)) o,
    ]..sort((a, b) => b.toInvoiceAmount.compareTo(a.toInvoiceAmount));

/// The Accounting overview numbers (null company = both).
class AccountingOverview {
  AccountingOverview({
    required this.receivable,
    required this.buckets,
    required this.dueNext30,
    required this.invoicedThisMonth,
    required this.invoiceCountThisMonth,
    required this.creditNotesThisMonth,
    required this.collectedThisMonth,
    required this.paymentCountThisMonth,
    required this.unmatchedPayments,
    required this.drafts,
    required this.topOverdue,
    this.toInvoice = const [],
  });

  final double receivable;
  final Map<AgingBucket, double> buckets;
  final double dueNext30;

  /// Posted invoices of this month, excl. VAT (credit notes apart).
  final double invoicedThisMonth;
  final int invoiceCountThisMonth;
  final double creditNotesThisMonth;

  /// Customer payments of this month (refunds to customers subtracted).
  final double collectedThisMonth;
  final int paymentCountThisMonth;

  /// Open credits on customer accounts (payments not matched to an invoice).
  final double unmatchedPayments;

  /// Draft invoices / credit notes (information only).
  final int drafts;
  final List<CustomerAging> topOverdue;

  /// Confirmed orders waiting for an invoice (biggest first).
  final List<OdooOrder> toInvoice;
  double get toInvoiceValue => toInvoice.fold(0.0, (s, o) => s + o.toInvoiceAmount);

  double get overdue => receivable - (buckets[AgingBucket.current] ?? 0);
}

AccountingOverview accountingOverview(
  List<ErpInvoice> invoices,
  List<ErpPayment> payments,
  List<CustomerAging> aging,
  List<ErpReceivable> items,
  DateTime today, {
  int? companyId,
  List<OdooOrder> orders = const [],
}) {
  bool inCompany(int? c) => companyId == null || c == companyId;
  final monthStart = DateTime(today.year, today.month);
  final start = _start(today);
  final buckets = {for (final b in AgingBucket.values) b: 0.0};
  var receivable = 0.0;
  for (final c in aging) {
    for (final b in AgingBucket.values) {
      buckets[b] = buckets[b]! + c.bucket(b);
    }
    receivable += c.total;
  }
  var dueNext30 = 0.0;
  var unmatched = 0.0;
  for (final i in items) {
    if (i.gone || !inCompany(i.companyId)) continue;
    final d = i.due ?? i.day;
    if (i.residual > 0 && d != null && !d.isBefore(start) && d.isBefore(start.add(const Duration(days: 31)))) dueNext30 += i.residual;
    if (i.residual < 0 && i.type == 'entry') unmatched += -i.residual;
  }
  final month = [
    for (final v in invoices)
      if (!v.gone && v.isPosted && inCompany(v.companyId) && v.day != null && !v.day!.isBefore(monthStart)) v,
  ];
  final paid = [
    for (final p in payments)
      if (!p.gone && p.counts && inCompany(p.companyId) && p.day != null && !p.day!.isBefore(monthStart)) p,
  ];
  return AccountingOverview(
    receivable: receivable,
    buckets: buckets,
    dueNext30: dueNext30,
    invoicedThisMonth: month.where((v) => !v.refund).fold(0.0, (s, v) => s + v.untaxed),
    invoiceCountThisMonth: month.where((v) => !v.refund).length,
    creditNotesThisMonth: month.where((v) => v.refund).fold(0.0, (s, v) => s + v.untaxed),
    collectedThisMonth: paid.fold(0.0, (s, p) => s + p.signed),
    paymentCountThisMonth: paid.where((p) => p.inbound).length,
    unmatchedPayments: unmatched,
    drafts: invoices.where((v) => !v.gone && v.isDraft && inCompany(v.companyId)).length,
    topOverdue: [for (final c in aging) if (c.overdue > 0.005) c],
    toInvoice: ordersToInvoice(orders, companyId: companyId),
  );
}

// --- Labels and list specs -------------------------------------------------------

String agingBucketLabel(AppLocalizations l10n, AgingBucket b) => switch (b) {
      AgingBucket.current => l10n.erpAgingCurrent,
      AgingBucket.d30 => '1–30',
      AgingBucket.d60 => '31–60',
      AgingBucket.d90 => '61–90',
      AgingBucket.older => '90+',
    };

int invoiceStatusRank(ErpInvoice v) => switch ((v.state, v.paymentState)) {
      ('draft', _) => 0,
      ('posted', 'not_paid') => 1,
      ('posted', 'partial') => 2,
      ('posted', 'in_payment') => 3,
      ('posted', 'paid') => 4,
      ('posted', 'reversed') => 5,
      ('cancel', _) => 6,
      _ => 7,
    };

List<ErpStatus> invoiceStatuses(AppLocalizations l10n, ErpInvoice v, DateTime today) => [
      if (v.refund) ErpStatus(l10n.erpCreditNote, ErpTone.info),
      switch ((v.state, v.paymentState)) {
        ('draft', _) => ErpStatus(l10n.erpDeliveryDraft, ErpTone.neutral),
        ('cancel', _) => ErpStatus(l10n.odooStateCancelled, ErpTone.danger),
        (_, 'paid') => ErpStatus(l10n.erpPaid, ErpTone.done),
        (_, 'in_payment') => ErpStatus(l10n.erpInPayment, ErpTone.info),
        (_, 'partial') => ErpStatus(l10n.erpPartlyPaid, ErpTone.waiting),
        (_, 'reversed') => ErpStatus(l10n.erpReversed, ErpTone.neutral),
        _ => ErpStatus(l10n.erpNotPaid, ErpTone.waiting),
      },
      if (v.overdueOn(today)) ErpStatus(l10n.odooOverdue, ErpTone.danger),
    ];

ErpFacet<T> _facet<T>(String id, String label, String Function(T r) of) =>
    ErpFacet<T>(id: id, label: label, values: (r) => [if (of(r).isNotEmpty) of(r)]);

/// Customer invoices and credit notes.
ErpListSpec<ErpInvoice> invoiceSpec(
  AppLocalizations l10n, {
  required DateTime today,
  required String Function(double v, String currency) money,
  required String Function(DateTime? d) day,
  int? mine,
}) =>
    ErpListSpec<ErpInvoice>(
      id: 'erp_invoices',
      model: 'account.move',
      collection: 'erp_invoices',
      searchHint: l10n.erpSearchInvoices,
      search: (v) => [v.name, v.origin, v.ref, v.customer, v.contact, v.salesperson, v.products].join(' '),
      dateOf: (v) => v.day,
      defaultSort: const ErpSort('day'),
      emptyText: l10n.erpNoInvoices,
      title: (v) => v.name.isEmpty ? l10n.erpDeliveryDraft : v.name,
      amount: (v) => money(v.refund ? -v.total : v.total, v.currency),
      cardLines: (v) => [
        v.customer.isEmpty ? v.contact : v.customer,
        [day(v.day), v.origin, v.salesperson].where((x) => x.isNotEmpty).join(' · '),
      ],
      statuses: (v) => invoiceStatuses(l10n, v, today),
      facets: [
        _facet<ErpInvoice>('salesperson', l10n.erpColSalesperson, (v) => v.salesperson.isEmpty ? '—' : v.salesperson),
        _facet<ErpInvoice>('company', l10n.odooCompany, (v) => v.company),
      ],
      columns: [
        ErpColumn(id: 'number', label: l10n.erpColNumber, value: (v) => v.name, width: 150, bold: true),
        ErpColumn(id: 'day', label: l10n.odooColDate, value: (v) => v.day, kind: ErpKind.date, width: 105),
        ErpColumn(
          id: 'due',
          label: l10n.odooColDue,
          value: (v) => v.isOpen ? v.due : null,
          kind: ErpKind.date,
          width: 105,
          tone: (v) => v.overdueOn(today) ? ErpTone.danger : null,
        ),
        ErpColumn(
          id: 'customer',
          label: l10n.erpColCustomer,
          value: (v) => v.customer.isEmpty ? v.contact : v.customer,
          secondary: (v) => v.contact != v.customer ? v.contact : '',
        ),
        ErpColumn(id: 'origin', label: l10n.erpColSource, value: (v) => v.origin, width: 110, hidden: true),
        ErpColumn(id: 'salesperson', label: l10n.erpColSalesperson, value: (v) => v.salesperson, width: 160),
        ErpColumn(id: 'company', label: l10n.odooCompany, value: (v) => v.company, hidden: true),
        ErpColumn(id: 'status', label: l10n.erpColStatus, value: invoiceStatusRank, kind: ErpKind.status, width: 210),
        ErpColumn(id: 'untaxed', label: l10n.odooUntaxed, value: (v) => v.signedUntaxed, kind: ErpKind.money, width: 130, total: true, hidden: true),
        ErpColumn(id: 'total', label: l10n.odooTotal, value: (v) => v.refund ? -v.total : v.total, kind: ErpKind.money, width: 130, total: true),
        ErpColumn(id: 'residual', label: l10n.erpColAmountDue, value: (v) => v.isOpen ? v.signedResidual : null, kind: ErpKind.money, width: 130, total: true, bold: true),
      ],
      filters: [
      if (mine != null) ErpFilter(id: 'mine', label: l10n.erpMineCount, test: (v) => v.salespersonId == mine),
        ErpFilter(id: 'unpaid', label: l10n.erpUnpaidCount, test: (v) => v.isOpen && !v.refund),
        ErpFilter(id: 'overdue', label: l10n.erpOverdueCount, test: (v) => v.overdueOn(today)),
        ErpFilter(id: 'refunds', label: l10n.erpCreditNotesCount, test: (v) => v.refund && !v.isDraft && !v.isCancelled),
        ErpFilter(id: 'drafts', label: l10n.erpDraftsCount, test: (v) => v.isDraft, kind: ErpFilterKind.include),
        ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (v) => v.isCancelled, kind: ErpFilterKind.include),
      ],
    );

/// Customer payments.
ErpListSpec<ErpPayment> paymentSpec(
  AppLocalizations l10n, {
  required String Function(double v, String currency) money,
  required String Function(DateTime? d) day,
}) =>
    ErpListSpec<ErpPayment>(
      id: 'erp_payments',
      model: 'account.payment',
      collection: 'erp_payments',
      searchHint: l10n.erpSearchPayments,
      search: (p) => [p.name, p.memo, p.customer, p.contact, p.journal, for (final i in p.invoices) i.name].join(' '),
      dateOf: (p) => p.day,
      defaultSort: const ErpSort('day'),
      emptyText: l10n.erpNoPayments,
      title: (p) => p.name,
      amount: (p) => money(p.signed, p.currency),
      cardLines: (p) => [
        p.customer.isEmpty ? p.contact : p.customer,
        [day(p.day), p.journal, p.memo].where((x) => x.isNotEmpty).join(' · '),
      ],
      statuses: (p) => [
        if (!p.inbound) ErpStatus(l10n.erpRefundToCustomer, ErpTone.info),
        switch (p.state) {
          'paid' => ErpStatus(l10n.erpPaid, ErpTone.done),
          'in_process' => ErpStatus(l10n.erpInPayment, ErpTone.info),
          'draft' => ErpStatus(l10n.erpDeliveryDraft, ErpTone.neutral),
          _ => ErpStatus(l10n.odooStateCancelled, ErpTone.danger),
        },
        if (p.counts && !p.matched) ErpStatus(l10n.erpNotMatched, ErpTone.waiting),
      ],
      facets: [
        _facet<ErpPayment>('journal', l10n.erpColJournal, (p) => p.journal),
        _facet<ErpPayment>('company', l10n.odooCompany, (p) => p.company),
      ],
      columns: [
        ErpColumn(id: 'number', label: l10n.erpColNumber, value: (p) => p.name, width: 170, bold: true),
        ErpColumn(id: 'day', label: l10n.odooColDate, value: (p) => p.day, kind: ErpKind.date, width: 105),
        ErpColumn(
          id: 'customer',
          label: l10n.erpColCustomer,
          value: (p) => p.customer.isEmpty ? p.contact : p.customer,
          secondary: (p) => p.contact != p.customer ? p.contact : '',
        ),
        ErpColumn(id: 'journal', label: l10n.erpColJournal, value: (p) => p.journal, width: 160),
        ErpColumn(id: 'invoices', label: l10n.erpColInvoices, value: (p) => [for (final i in p.invoices) i.name].join(', '), sortable: false, hidden: true),
        ErpColumn(id: 'memo', label: l10n.erpColMemo, value: (p) => p.memo, width: 150, sortable: false, hidden: true),
        ErpColumn(id: 'company', label: l10n.odooCompany, value: (p) => p.company, hidden: true),
        ErpColumn(id: 'status', label: l10n.erpColStatus, value: (p) => p.matched ? 1 : 0, kind: ErpKind.status, width: 190),
        ErpColumn(id: 'amount', label: l10n.erpColAmount, value: (p) => p.signed, kind: ErpKind.money, width: 130, total: true, bold: true),
      ],
      filters: [
        ErpFilter(id: 'unmatched', label: l10n.erpNotMatchedCount, test: (p) => p.counts && !p.matched),
        ErpFilter(id: 'refunds', label: l10n.erpRefundsCount, test: (p) => !p.inbound),
        ErpFilter(id: 'drafts', label: l10n.erpDraftsCount, test: (p) => p.state == 'draft', kind: ErpFilterKind.include),
        ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (p) => p.state == 'canceled' || p.state == 'rejected', kind: ErpFilterKind.include),
      ],
    );

/// Receivables aging, a row per customer.
ErpListSpec<CustomerAging> agingSpec(
  AppLocalizations l10n, {
  required String Function(double v) money,
  required String Function(DateTime? d) day,
}) =>
    ErpListSpec<CustomerAging>(
      id: 'erp_aging',
      searchHint: l10n.erpSearchCustomers,
      search: (c) => [c.customer, c.salesperson, for (final i in c.items) i.entry].join(' '),
      defaultSort: const ErpSort('overdue'),
      emptyText: l10n.erpNothingHere,
      title: (c) => c.customer.isEmpty ? l10n.erpNoCustomer : c.customer,
      amount: (c) => money(c.total),
      cardLines: (c) => [
        [c.salesperson, if (c.overdue > 0) '${l10n.odooOverdue}: ${money(c.overdue)}'].where((x) => x.isNotEmpty).join(' · '),
      ],
      facets: [
        _facet<CustomerAging>('salesperson', l10n.erpColSalesperson, (c) => c.salesperson.isEmpty ? '—' : c.salesperson),
        ErpFacet<CustomerAging>(id: 'company', label: l10n.odooCompany, values: (c) => c.companies.toList()),
      ],
      columns: [
        ErpColumn(
          id: 'customer',
          label: l10n.erpColCustomer,
          value: (c) => c.customer.isEmpty ? l10n.erpNoCustomer : c.customer,
          bold: true,
          secondary: (c) => c.oldestDue == null ? '' : l10n.erpOldestDue(day(c.oldestDue)),
        ),
        ErpColumn(id: 'salesperson', label: l10n.erpColSalesperson, value: (c) => c.salesperson, width: 160),
        for (final b in AgingBucket.values)
          ErpColumn(
            id: b.name,
            label: agingBucketLabel(l10n, b),
            value: (c) => c.bucket(b).abs() < 0.005 ? null : c.bucket(b),
            kind: ErpKind.money,
            width: 115,
            total: true,
            tone: (c) => b == AgingBucket.older && c.bucket(b) > 0 ? ErpTone.danger : null,
          ),
        ErpColumn(id: 'overdue', label: l10n.odooOverdue, value: (c) => c.overdue, kind: ErpKind.money, width: 125, total: true, bold: true,
            tone: (c) => c.overdue > 0 ? ErpTone.danger : null),
        ErpColumn(id: 'total', label: l10n.erpColTotalDue, value: (c) => c.total, kind: ErpKind.money, width: 125, total: true),
      ],
      filters: [
        ErpFilter(id: 'overdue', label: l10n.erpOverdueCount, test: (c) => c.overdue > 0.005),
        ErpFilter(id: 'older', label: l10n.erpOver90Count, test: (c) => c.bucket(AgingBucket.older) > 0.005),
        ErpFilter(id: 'credit', label: l10n.erpInCreditCount, test: (c) => c.total < 0),
      ],
    );

/// One customer's open items (customer aging page).
ErpListSpec<ErpReceivable> receivableItemSpec(
  AppLocalizations l10n, {
  required DateTime today,
  required String Function(double v) money,
  required String Function(DateTime? d) day,
}) =>
    ErpListSpec<ErpReceivable>(
      id: 'erp_open_items',
      search: (i) => [i.entry, i.label, i.ref, i.origin, i.journal].join(' '),
      defaultSort: const ErpSort('due', descending: false),
      emptyText: l10n.erpNothingHere,
      title: (i) => i.entry,
      amount: (i) => money(i.residual),
      cardLines: (i) => [
        [day(i.day), if (i.due != null) l10n.odooDueOn(day(i.due)), i.origin].where((x) => x.isNotEmpty).join(' · '),
      ],
      statuses: (i) => [
        if (i.overdueOn(today)) ErpStatus(l10n.erpDaysLate(i.daysLate(today)), ErpTone.danger),
        if (i.residual < 0) ErpStatus(l10n.erpCredit, ErpTone.info),
      ],
      columns: [
        ErpColumn(id: 'entry', label: l10n.odooColEntry, value: (i) => i.entry, width: 170, bold: true),
        ErpColumn(id: 'day', label: l10n.odooColDate, value: (i) => i.day, kind: ErpKind.date, width: 105),
        ErpColumn(id: 'due', label: l10n.odooColDue, value: (i) => i.due, kind: ErpKind.date, width: 105,
            tone: (i) => i.overdueOn(today) ? ErpTone.danger : null),
        ErpColumn(id: 'label', label: l10n.odooColLabel, value: (i) => [i.label, i.origin].where((x) => x.isNotEmpty).join(' · '), sortable: false),
        ErpColumn(id: 'late', label: l10n.erpColDaysLate, value: (i) => i.residual > 0 && i.daysLate(today) > 0 ? i.daysLate(today) : null, kind: ErpKind.qty, width: 100),
        ErpColumn(id: 'amount', label: l10n.erpColOriginal, value: (i) => i.amount, kind: ErpKind.money, width: 125),
        ErpColumn(id: 'residual', label: l10n.erpColAmountDue, value: (i) => i.residual, kind: ErpKind.money, width: 125, total: true, bold: true),
      ],
      filters: [
        ErpFilter(id: 'overdue', label: l10n.erpOverdueCount, test: (i) => i.overdueOn(today)),
      ],
    );

/// Confirmed orders waiting for an invoice (Odoo's "To invoice").
ErpListSpec<OdooOrder> toInvoiceSpec(
  AppLocalizations l10n, {
  required DateTime today,
  required String Function(double v, String currency) money,
  required String Function(DateTime? d) day,
  int? mine,
}) {
  final start = _start(today);
  int waited(OdooOrder o) => o.date == null ? 0 : start.difference(_start(o.date!)).inDays;
  return ErpListSpec<OdooOrder>(
    id: 'erp_to_invoice',
    model: 'sale.order',
    collection: 'erp_sale_orders',
    searchHint: l10n.erpSearchSales,
    search: (o) => [o.name, o.customerRef, o.customer, o.contact, o.salesperson, o.products].join(' '),
    dateOf: (o) => o.date,
    defaultSort: const ErpSort('toInvoice'),
    emptyText: l10n.erpNothingToInvoice,
    title: (o) => o.name,
    amount: (o) => money(o.toInvoiceAmount, o.currency),
    cardLines: (o) => [
      o.customer.isEmpty ? o.contact : o.customer,
      [day(o.date), o.salesperson, odooDeliveryLabel(l10n, o.deliveryStatus)].where((x) => x.isNotEmpty).join(' · '),
    ],
    statuses: (o) => [
      if (o.deliveryStatus == 'full') ErpStatus(l10n.odooDelivered, ErpTone.done)
      else if (o.deliveryStatus == 'partial' || o.deliveryStatus == 'started') ErpStatus(l10n.odooPartlyDelivered, ErpTone.waiting)
      else if (o.deliveryStatus == 'pending') ErpStatus(l10n.odooNotDelivered, ErpTone.neutral),
    ],
    facets: [
      ErpFacet<OdooOrder>(id: 'salesperson', label: l10n.erpColSalesperson, values: (o) => [o.salesperson.isEmpty ? '—' : o.salesperson]),
      ErpFacet<OdooOrder>(id: 'company', label: l10n.odooCompany, values: (o) => [if (o.company.isNotEmpty) o.company]),
    ],
    columns: [
      ErpColumn(id: 'number', label: l10n.erpColNumber, value: (o) => o.name, width: 120, bold: true),
      ErpColumn(id: 'date', label: l10n.odooColDate, value: (o) => o.date, kind: ErpKind.date, width: 105),
      ErpColumn(id: 'waited', label: l10n.erpColDaysWaiting, value: waited, kind: ErpKind.qty, width: 100,
          tone: (o) => waited(o) > 30 ? ErpTone.danger : (waited(o) > 7 ? ErpTone.waiting : null)),
      ErpColumn(
        id: 'customer',
        label: l10n.erpColCustomer,
        value: (o) => o.customer.isEmpty ? o.contact : o.customer,
        secondary: (o) => o.contact != o.customer ? o.contact : '',
      ),
      ErpColumn(id: 'salesperson', label: l10n.erpColSalesperson, value: (o) => o.salesperson, width: 170),
      ErpColumn(id: 'company', label: l10n.odooCompany, value: (o) => o.company, hidden: true),
      ErpColumn(id: 'customerRef', label: l10n.erpColCustomerRef, value: (o) => o.customerRef, hidden: true, sortable: false),
      ErpColumn(
        id: 'delivery',
        label: l10n.erpFieldDeliveryStatus,
        value: (o) => switch (o.deliveryStatus) { 'full' => 0, 'partial' || 'started' => 1, 'pending' => 2, _ => 3 },
        kind: ErpKind.status,
        width: 150,
      ),
      ErpColumn(id: 'untaxed', label: l10n.odooUntaxed, value: (o) => o.untaxed, kind: ErpKind.money, width: 130, total: true, hidden: true),
      ErpColumn(id: 'toInvoice', label: l10n.erpToInvoiceTitle, value: (o) => o.toInvoiceAmount, kind: ErpKind.money, width: 140, total: true, bold: true),
    ],
    filters: [
      if (mine != null) ErpFilter(id: 'mine', label: l10n.erpMineCount, test: (o) => o.salespersonId == mine),
      ErpFilter(id: 'delivered', label: l10n.erpFullyDeliveredCount, test: (o) => o.deliveryStatus == 'full'),
      ErpFilter(id: 'partly', label: l10n.erpPartlyDeliveredCount, test: (o) => o.deliveryStatus == 'partial' || o.deliveryStatus == 'started'),
      ErpFilter(id: 'old', label: l10n.erpWaitingOver30Count, test: (o) => waited(o) > 30),
    ],
  );
}
