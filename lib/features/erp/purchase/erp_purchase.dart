import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../accounting/erp_accounting.dart' show AgingBucket, agingBucketOf;
import '../kit/erp_spec.dart';
import '../sales/erp_sales.dart';

// Purchasing workspace (ERP plan step 7, 2026-12-14; web, developer only for
// now): purchase orders, receipts, vendor bills, landed costs and vendors
// from the Odoo mirror (functions/odooSync/purchase.js). Amounts are kept in
// the document's currency and in SAR (`…Sar`): sums always use SAR, because
// some orders are in EUR / USD. Pure (tested in test/erp_purchase_test.dart).

String _str(Object? v) => v is String ? v : '';
double _num(Object? v) => v is num ? v.toDouble() : 0;
int? _int(Object? v) => (v as num?)?.toInt();
DateTime? _day(Object? v) => _str(v).isEmpty ? null : DateTime.tryParse(_str(v));
DateTime _start(DateTime d) => DateTime(d.year, d.month, d.day);
List<int> _ints(Object? v) => [for (final x in (v as List? ?? const [])) if (x is num) x.toInt()];
Map<String, Object?> _map(Object? v) => v is Map ? v.map((k, v) => MapEntry('$k', v)) : const {};

/// A file attached in Odoo (listed by name; the file is fetched when opened).
class ErpFile {
  ErpFile(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        type = _str(m['type']),
        size = _num(m['size']).toInt(),
        at = odooDate(_str(m['at']));

  final int id;
  final String name, type;
  final int size;
  final DateTime? at;

  bool get isPdf => type == 'application/pdf' || name.toLowerCase().endsWith('.pdf');
  bool get isImage => type.startsWith('image/');
}

List<ErpFile> _files(Object? v) => [for (final f in (v as List? ?? const [])) ErpFile(_map(f))];

/// One purchase order line.
class ErpPurchaseLine {
  ErpPurchaseLine(Map<String, Object?> m)
      : lineId = _int(m['id']),
        kind = _str(m['kind']).isEmpty ? null : _str(m['kind']),
        productId = _int(m['productId']),
        product = _str(m['product']),
        ref = _str(m['ref']),
        decorCode = _str(m['decorCode']),
        description = _str(m['description']),
        qty = _num(m['qty']),
        received = _num(m['received']),
        billed = _num(m['billed']),
        toBill = _num(m['toBill']),
        priceUnit = _num(m['priceUnit']),
        discount = _num(m['discount']),
        subtotal = _num(m['subtotal']),
        uom = _str(m['uom']),
        planned = odooDate(_str(m['planned']));

  final int? lineId, productId;

  /// null = product; 'section' | 'note' (RFQs written from WPC).
  final String? kind;
  final String product, ref, decorCode, description, uom;
  final double qty, received, billed, priceUnit, discount, subtotal;

  /// Odoo's quantity to bill (received − billed for goods billed on receipt).
  final double toBill;
  final DateTime? planned;

  String get name => product.isNotEmpty ? product : description;
  bool get isProduct => kind == null;
}

/// Product quantity of a test RFQ / PO (`lineQty` on erp_test_purchase_orders).
class ErpLineQty {
  ErpLineQty(Map<String, Object?> m)
      : productId = _int(m['productId']) ?? 0,
        qty = _num(m['qty']),
        received = _num(m['received']);
  final int productId;
  final double qty, received;
}

/// A purchase order / request for quotation.
class ErpPurchaseOrder {
  ErpPurchaseOrder(Map<String, Object?> m)
      : _raw = m,
        id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        state = _str(m['state']),
        ordered = odooDate(_str(m['ordered'])),
        approved = odooDate(_str(m['approved'])),
        planned = odooDate(_str(m['planned'])),
        arrived = odooDate(_str(m['arrived'])),
        day = _day(m['day']),
        contact = _str(m['contact']),
        vendor = _str(m['vendor']),
        vendorId = _int(m['vendorId']),
        vendorRef = _str(m['vendorRef']),
        buyer = _str(m['buyer']),
        buyerId = _int(m['buyerId']),
        origin = _str(m['origin']),
        untaxed = _num(m['untaxed']),
        tax = _num(m['tax']),
        total = _num(m['total']),
        currency = _str(m['currency']).isEmpty ? 'SAR' : _str(m['currency']),
        untaxedSar = _num(m['untaxedSar']),
        totalSar = _num(m['totalSar']),
        invoiceStatus = _str(m['invoiceStatus']),
        receiptStatus = _str(m['receiptStatus']),
        company = _str(m['company']),
        companyId = _int(m['companyId']),
        deliverTo = _str(m['deliverTo']),
        incoterm = _str(m['incoterm']),
        billIds = _ints(m['billIds']),
        receiptIds = _ints(m['receiptIds']),
        lineCount = _int(m['lineCount']) ?? 0,
        toReceiveSar = _num(m['toReceiveSar']),
        toBillSar = _num(m['toBillSar']),
        hasPdf = m['hasPdf'] == true,
        files = _files(m['files']),
        products = _str(m['products']),
        gone = m['gone'] == true,
        writeDate = _str(m['writeDate']).isEmpty ? null : _str(m['writeDate']),
        terms = _str(m['terms']),
        test = m['test'] == true,
        readReceiptIds = _ints(m['readReceiptIds']),
        readBillIds = _ints(m['readBillIds']),
        docsAt = _int(m['docsAt']),
        createdBy = _str(m['createdBy']),
        lineQty = [for (final l in (m['lineQty'] as List? ?? const [])) ErpLineQty(_map(l))],
        lines = [for (final l in (m['lines'] as List? ?? const [])) ErpPurchaseLine(_map(l))];

  final Map<String, Object?> _raw;
  final int id;
  final String name, state, contact, vendor, vendorRef, buyer, origin, currency, invoiceStatus, receiptStatus;
  final String company, deliverTo, incoterm, products;
  final DateTime? ordered, approved, planned, arrived, day;
  final int? vendorId, buyerId, companyId;
  final double untaxed, tax, total, untaxedSar, totalSar, toReceiveSar, toBillSar;
  final List<int> billIds, receiptIds;

  /// Test RFQs / POs: receipts / bills read from the test copy and when
  /// (ms; `odooTestPurchaseDocs`).
  final List<int> readReceiptIds, readBillIds;
  final int? docsAt;
  final int lineCount;
  final bool hasPdf, gone;
  final List<ErpFile> files;
  final List<ErpPurchaseLine> lines;

  /// Odoo's write_date (conflict check for commands on test RFQs).
  final String? writeDate;

  /// Terms and conditions (notes) — test RFQs only.
  final String terms;

  /// Written from WPC on the Odoo TEST database.
  final bool test;
  final String createdBy;
  final List<ErpLineQty> lineQty;

  /// RFQ (draft / sent / waiting for approval).
  bool get isRfq => state == 'draft' || state == 'sent' || state == 'to approve';
  bool get isConfirmed => state == 'purchase' || state == 'done';
  bool get isCancelled => state == 'cancel';

  /// Confirmed and not everything received.
  bool get toReceive => isConfirmed && (receiptStatus == 'pending' || receiptStatus == 'partial');
  bool get toBill => isConfirmed && invoiceStatus == 'to invoice';

  /// Expected before today and still to receive.
  bool lateOn(DateTime today) => toReceive && planned != null && planned!.isBefore(_start(today));

  bool get foreign => currency != 'SAR';

  ErpPurchaseOrder withLines(List<Object?> rows) => ErpPurchaseOrder({..._raw, 'lines': rows});
}

/// A vendor bill / vendor refund.
class ErpVendorBill {
  ErpVendorBill(Map<String, Object?> m)
      : _raw = m,
        id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        refund = m['refund'] == true,
        state = _str(m['state']),
        paymentState = _str(m['paymentState']),
        day = _day(m['day']),
        due = _day(m['due']),
        contact = _str(m['contact']),
        vendor = _str(m['vendor']),
        vendorId = _int(m['vendorId']),
        buyer = _str(m['buyer']),
        origin = _str(m['origin']),
        ref = _str(m['ref']),
        total = _num(m['total']),
        residual = _num(m['residual']),
        currency = _str(m['currency']).isEmpty ? 'SAR' : _str(m['currency']),
        untaxedSar = _num(m['untaxedSar']),
        totalSar = _num(m['totalSar']),
        residualSar = _num(m['residualSar']),
        company = _str(m['company']),
        companyId = _int(m['companyId']),
        paymentTerm = _str(m['paymentTerm']),
        journal = _str(m['journal']),
        files = _files(m['files']),
        products = _str(m['products']),
        gone = m['gone'] == true,
        writeDate = _str(m['writeDate']).isEmpty ? null : _str(m['writeDate']),
        testOrderId = _int(m['testOrderId']),
        createdBy = _str(m['createdBy']),
        reversedId = _int(m['reversedId']),
        reversedName = _str(m['reversedName']),
        landedAmount = _num(m['landedAmount']),
        landedCostIds = _ints(m['landedCostIds']),
        payments = [for (final p in (m['payments'] as List? ?? const [])) if (p is Map) BillPayment(_map(p))],
        lines = [for (final l in (m['lines'] as List? ?? const [])) if (l is Map) OdooLine(_map(l))];

  /// Landed costs (2026-12-19): the landed-cost lines' amount (untaxed, bill
  /// currency) and the landed costs made from the bill.
  final double landedAmount;
  final List<int> landedCostIds;

  /// Waiting for its landed cost: confirmed bill with landed-cost lines and
  /// no landed cost made from it yet.
  bool get waitsForLanded => !refund && isPosted && landedAmount > 0.005 && landedCostIds.isEmpty;

  /// Test bills: payments / credit notes matched to it (Odoo's payments widget).
  final List<BillPayment> payments;

  /// Test bills: files added from WPC (Storage + Odoo attachment), raw maps.
  List<Object?> get photoData => _raw['photos'] is List ? _raw['photos'] as List : const [];

  /// A credit note: the bill it reverses (Odoo reversed_entry_id).
  final int? reversedId;
  final String reversedName;

  final Map<String, Object?> _raw;

  /// Odoo's write_date (conflict check for commands on test bills).
  final String? writeDate;

  /// Test bills: the test PO it was made from, and who made it in WPC.
  final int? testOrderId;
  final String createdBy;
  final int id;
  final String name, state, paymentState, contact, vendor, buyer, origin, ref, currency, company, paymentTerm, journal, products;
  final bool refund, gone;
  final DateTime? day, due;
  final int? vendorId, companyId;
  final double total, residual, untaxedSar, totalSar, residualSar;
  final List<ErpFile> files;
  final List<OdooLine> lines;

  bool get isPosted => state == 'posted';
  bool get isDraft => state == 'draft';
  bool get isCancelled => state == 'cancel';
  bool get isOpen => isPosted && residualSar >= 0.005 && paymentState != 'reversed';

  /// Odoo numbers a bill when it's confirmed; drafts show [draft] instead.
  String shownName(String draft) => name.isEmpty || name == '/' ? draft : name;
  bool overdueOn(DateTime today) => isOpen && !refund && due != null && due!.isBefore(_start(today));

  /// + bills, − refunds (what we owe).
  double get owedSar => isOpen ? (refund ? -residualSar : residualSar) : 0;
  double get signedUntaxedSar => refund ? -untaxedSar : untaxedSar;

  /// Purchase order numbers in the source ("P00551, P00552").
  List<String> get poNames => [for (final m in RegExp(r'P\d{3,}').allMatches(origin)) m.group(0)!];

  ErpVendorBill withLines(List<Object?> rows) => ErpVendorBill({..._raw, 'lines': rows});
}

/// One cost line of a landed cost (customs, freight, clearance …).
class ErpLandedCostLine {
  ErpLandedCostLine(Map<String, Object?> m)
      : id = _int(m['id']),
        productId = _int(m['productId']),
        product = _str(m['product']),
        description = _str(m['description']),
        amount = _num(m['amount']),
        split = _str(m['split']);

  final int? id, productId;
  final String product, description, split;
  final double amount;

  String get name => product.isNotEmpty ? product : description;
}

/// A payment (or credit note) matched to a bill.
class BillPayment {
  BillPayment(Map<String, Object?> m)
      : paymentId = _int(m['paymentId']),
        name = _str(m['name']),
        day = _day(m['day']),
        amount = _num(m['amount']),
        journal = _str(m['journal']),
        credit = m['credit'] == true;

  final int? paymentId;
  final String name, journal;
  final DateTime? day;
  final double amount;
  final bool credit;
}

/// How much each product got of a landed cost.
class ErpLandedAdjustment {
  ErpLandedAdjustment(Map<String, Object?> m)
      : productId = _int(m['productId']),
        product = _str(m['product']),
        qty = _num(m['qty']),
        added = _num(m['added']);

  final int? productId;
  final String product;
  final double qty, added;
}

/// A landed cost: costs added to the stock value of a shipment.
class ErpLandedCost {
  ErpLandedCost(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        day = _day(m['day']),
        state = _str(m['state']),
        amount = _num(m['amount']),
        costTypes = [for (final t in (m['costTypes'] as List? ?? const [])) if (t is String) t],
        lines = [for (final l in (m['lines'] as List? ?? const [])) ErpLandedCostLine(_map(l))],
        billId = _int(m['billId']),
        billName = _str(m['billName']),
        poIds = _ints(m['poIds']),
        poNames = [for (final t in (m['poNames'] as List? ?? const [])) if (t is String) t],
        receiptIds = _ints(m['receiptIds']),
        receiptNames = [for (final t in (m['receiptNames'] as List? ?? const [])) if (t is String) t],
        description = _str(m['description']),
        company = _str(m['company']),
        companyId = _int(m['companyId']),
        writeDate = _str(m['writeDate']).isEmpty ? null : _str(m['writeDate']),
        createdBy = _str(m['createdBy']),
        computed = m['computed'] == true,
        adjustments = [for (final a in (m['adjustments'] as List? ?? const [])) if (a is Map) ErpLandedAdjustment(_map(a))],
        gone = m['gone'] == true;

  /// Test copy (2026-12-19): Odoo's write_date (conflict check), who made it,
  /// whether Odoo computed the split, and each product's share.
  final String? writeDate;
  final String createdBy;
  final bool computed;
  final List<ErpLandedAdjustment> adjustments;

  bool get isDraft => state == 'draft';
  final int id;
  final String name, state, billName, description, company;
  final DateTime? day;
  final double amount;
  final List<String> costTypes, poNames, receiptNames;
  final List<ErpLandedCostLine> lines;
  final int? billId, companyId;
  final List<int> poIds, receiptIds;
  final bool gone;

  bool get isDone => state == 'done';
  bool get isCancelled => state == 'cancel';
}

/// A receipt (incoming transfer) uses the delivery model, vendor in `customer`.
ErpDelivery erpReceiptOf(Map<String, Object?> m) =>
    ErpDelivery({...m, 'customer': m['vendor'], 'customerId': m['vendorId'], 'pos': false});

// --- Labels ---------------------------------------------------------------------------

String purchaseStateLabel(AppLocalizations l10n, String s) => switch (s) {
      'draft' => l10n.erpPoRfq,
      'sent' => l10n.erpPoRfqSent,
      'to approve' => l10n.erpPoToApprove,
      'purchase' => l10n.erpPoOrder,
      'done' => l10n.erpPoLocked,
      'cancel' => l10n.odooStateCancelled,
      _ => s,
    };

String receiptStatusLabel(AppLocalizations l10n, String s) => switch (s) {
      'pending' => l10n.erpNotReceived,
      'partial' => l10n.erpPartlyReceived,
      'full' => l10n.erpReceived,
      _ => '',
    };

List<ErpStatus> purchaseStatuses(AppLocalizations l10n, ErpPurchaseOrder o, DateTime today) => [
      ErpStatus(
        purchaseStateLabel(l10n, o.state),
        switch (o.state) {
          'purchase' || 'done' => ErpTone.info,
          'cancel' => ErpTone.danger,
          'to approve' => ErpTone.waiting,
          _ => ErpTone.neutral,
        },
      ),
      if (o.isConfirmed && receiptStatusLabel(l10n, o.receiptStatus).isNotEmpty)
        ErpStatus(receiptStatusLabel(l10n, o.receiptStatus), o.receiptStatus == 'full' ? ErpTone.done : ErpTone.waiting),
      if (o.toBill) ErpStatus(l10n.erpToBill, ErpTone.waiting),
      if (o.isConfirmed && o.invoiceStatus == 'invoiced') ErpStatus(l10n.erpBilled, ErpTone.done),
      if (o.lateOn(today)) ErpStatus(l10n.erpLate, ErpTone.danger),
    ];

/// Status sort order: RFQs, to receive, to bill, done, cancelled.
int purchaseStatusRank(ErpPurchaseOrder o) => switch (o.state) {
      'draft' => 0,
      'sent' => 1,
      'to approve' => 2,
      'purchase' || 'done' => o.toReceive ? 3 : (o.toBill ? 4 : 5),
      'cancel' => 7,
      _ => 6,
    };

String billStateLabel(AppLocalizations l10n, ErpVendorBill b) => switch ((b.state, b.paymentState)) {
      ('draft', _) => l10n.erpDraft,
      ('cancel', _) => l10n.odooStateCancelled,
      (_, 'paid') => l10n.erpPaid,
      (_, 'in_payment') => l10n.erpInPayment,
      (_, 'partial') => l10n.erpPartlyPaid,
      (_, 'reversed') => l10n.erpReversed,
      _ => l10n.erpNotPaid,
    };

List<ErpStatus> billStatuses(AppLocalizations l10n, ErpVendorBill b, DateTime today) => [
      ErpStatus(
        billStateLabel(l10n, b),
        switch ((b.state, b.paymentState)) {
          ('draft', _) => ErpTone.neutral,
          ('cancel', _) => ErpTone.danger,
          (_, 'paid' || 'in_payment' || 'reversed') => ErpTone.done,
          _ => ErpTone.waiting,
        },
      ),
      if (b.refund) ErpStatus(l10n.erpVendorRefund, ErpTone.info),
      if (b.overdueOn(today)) ErpStatus(l10n.odooOverdue, ErpTone.danger),
    ];

int billStatusRank(ErpVendorBill b) => switch ((b.state, b.paymentState)) {
      ('draft', _) => 0,
      ('posted', 'not_paid') => 1,
      ('posted', 'partial') => 2,
      ('posted', 'in_payment') => 3,
      ('posted', _) => 4,
      _ => 5,
    };

// --- List specs ---------------------------------------------------------------------------

typedef Money = String Function(double v, String currency);
typedef Day = String Function(DateTime? d);

ErpListSpec<ErpPurchaseOrder> purchaseOrderSpec(AppLocalizations l10n, {required DateTime today, required Money money, required Day day}) =>
    ErpListSpec<ErpPurchaseOrder>(
      id: 'erp_purchase_orders',
      model: 'purchase.order',
      collection: 'erp_purchase_orders',
      searchHint: l10n.erpSearchPurchase,
      search: (o) => [o.name, o.vendorRef, o.vendor, o.contact, o.buyer, o.origin, o.products].join(' '),
      dateOf: (o) => o.day,
      defaultSort: const ErpSort('day'),
      emptyText: l10n.erpNoPurchaseOrders,
      title: (o) => o.name,
      amount: (o) => money(o.total, o.currency),
      cardLines: (o) => [
        o.vendor.isEmpty ? o.contact : o.vendor,
        [day(o.day), o.buyer, if (o.foreign) money(o.totalSar, 'SAR')].where((x) => x.isNotEmpty).join(' · '),
      ],
      statuses: (o) => purchaseStatuses(l10n, o, today),
      facets: [
        ErpFacet<ErpPurchaseOrder>(id: 'vendor', label: l10n.erpColVendor, values: (o) => [if (o.vendor.isNotEmpty) o.vendor]),
        ErpFacet<ErpPurchaseOrder>(id: 'buyer', label: l10n.erpColBuyer, values: (o) => [o.buyer.isEmpty ? '—' : o.buyer]),
        ErpFacet<ErpPurchaseOrder>(id: 'currency', label: l10n.erpColCurrency, values: (o) => [o.currency]),
        ErpFacet<ErpPurchaseOrder>(id: 'company', label: l10n.odooCompany, values: (o) => [if (o.company.isNotEmpty) o.company]),
      ],
      columns: [
        ErpColumn(id: 'number', label: l10n.erpColNumber, value: (o) => o.name, width: 120, bold: true),
        ErpColumn(id: 'day', label: l10n.odooColDate, value: (o) => o.day, kind: ErpKind.date, width: 105),
        ErpColumn(
          id: 'vendor',
          label: l10n.erpColVendor,
          value: (o) => o.vendor.isEmpty ? o.contact : o.vendor,
          secondary: (o) => o.vendorRef,
        ),
        ErpColumn(id: 'buyer', label: l10n.erpColBuyer, value: (o) => o.buyer, width: 170),
        ErpColumn(
          id: 'planned',
          label: l10n.erpColExpected,
          value: (o) => o.toReceive ? o.planned : null,
          kind: ErpKind.date,
          width: 105,
          tone: (o) => o.lateOn(today) ? ErpTone.danger : null,
        ),
        ErpColumn(id: 'deliverTo', label: l10n.erpColDeliverTo, value: (o) => o.deliverTo, hidden: true),
        ErpColumn(id: 'company', label: l10n.odooCompany, value: (o) => o.company, hidden: true),
        ErpColumn(id: 'status', label: l10n.erpColStatus, value: purchaseStatusRank, kind: ErpKind.status, width: 230),
        ErpColumn(id: 'files', label: l10n.erpColFiles, value: (o) => o.files.isEmpty ? null : o.files.length, kind: ErpKind.qty, width: 80, hidden: true),
        ErpColumn(
          id: 'total',
          label: l10n.erpColAmount,
          value: (o) => o.foreign ? o.total : null,
          kind: ErpKind.text,
          width: 130,
          sortable: false,
          secondary: (o) => o.foreign ? o.currency : '',
        ),
        ErpColumn(id: 'toReceive', label: l10n.erpColToReceiveSar, value: (o) => o.toReceiveSar > 0 ? o.toReceiveSar : null, kind: ErpKind.money, width: 140, total: true, hidden: true),
        ErpColumn(id: 'toBill', label: l10n.erpColToBillSar, value: (o) => o.toBillSar > 0 ? o.toBillSar : null, kind: ErpKind.money, width: 140, total: true, hidden: true),
        ErpColumn(id: 'totalSar', label: l10n.erpColTotalSar, value: (o) => o.totalSar, kind: ErpKind.money, width: 140, total: true, bold: true),
      ],
      filters: [
        ErpFilter(id: 'toReceive', label: l10n.erpToReceiveCount, test: (o) => o.toReceive),
        ErpFilter(id: 'late', label: l10n.erpLateCount, test: (o) => o.lateOn(today)),
        ErpFilter(id: 'toBill', label: l10n.erpToBillCount, test: (o) => o.toBill),
        ErpFilter(id: 'foreign', label: l10n.erpForeignCurrencyCount, test: (o) => o.foreign),
        ErpFilter(id: 'files', label: l10n.erpWithFilesCount, test: (o) => o.files.isNotEmpty),
        ErpFilter(id: 'rfq', label: l10n.erpRfqsCount, test: (o) => o.isRfq, kind: ErpFilterKind.include),
        ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (o) => o.isCancelled, kind: ErpFilterKind.include),
      ],
    );

List<ErpColumn<ErpPurchaseLine>> purchaseLineColumns(AppLocalizations l10n, ErpPurchaseOrder o, Money money) => [
      ErpColumn(
        id: 'item',
        label: l10n.odooColItem,
        value: (l) => l.name,
        secondary: (l) => [l.ref, l.decorCode].where((x) => x.isNotEmpty).join(' · '),
      ),
      ErpColumn(id: 'qty', label: l10n.odooColQty, value: (l) => l.qty, kind: ErpKind.qty, width: 100, total: true, secondary: (l) => l.uom),
      ErpColumn(
        id: 'received',
        label: l10n.erpReceived,
        value: (l) => l.received,
        kind: ErpKind.qty,
        width: 100,
        total: true,
        tone: (l) => o.isConfirmed && l.received < l.qty ? ErpTone.waiting : null,
      ),
      ErpColumn(id: 'billed', label: l10n.erpBilled, value: (l) => l.billed, kind: ErpKind.qty, width: 100, total: true),
      ErpColumn(id: 'price', label: l10n.odooColPrice, value: (l) => money(l.priceUnit, o.currency), width: 130, sortable: false),
      ErpColumn(id: 'discount', label: l10n.odooColDiscount, value: (l) => l.discount > 0 ? l.discount : null, kind: ErpKind.percent, width: 90),
      ErpColumn(id: 'subtotal', label: '${l10n.odooColTotalValue} (${o.currency})', value: (l) => l.subtotal, kind: ErpKind.money, width: 140, total: true, bold: true),
    ];

ErpListSpec<ErpDelivery> receiptSpec(AppLocalizations l10n, {required DateTime today, required String Function(double v) qty, required Day day}) =>
    ErpListSpec<ErpDelivery>(
      id: 'erp_receipts',
      model: 'stock.picking',
      collection: 'erp_receipts',
      searchHint: l10n.erpSearchReceipts,
      search: (d) => [d.name, d.origin, d.purchaseName, d.customer, d.contact, d.warehouse, d.products].join(' '),
      dateOf: (d) => d.day,
      defaultSort: const ErpSort('day'),
      emptyText: l10n.erpNoReceipts,
      title: (d) => d.name,
      amount: (d) => qty(d.qty),
      cardLines: (d) => [
        d.customer.isEmpty ? d.contact : d.customer,
        [day(d.day), d.purchaseName.isEmpty ? d.origin : d.purchaseName, d.warehouse].where((x) => x.isNotEmpty).join(' · '),
      ],
      statuses: (d) => deliveryStatuses(l10n, d, today),
      facets: [
        ErpFacet<ErpDelivery>(id: 'warehouse', label: l10n.erpWarehouse, values: (d) => [if (d.warehouse.isNotEmpty) d.warehouse]),
        ErpFacet<ErpDelivery>(id: 'vendor', label: l10n.erpColVendor, values: (d) => [if (d.customer.isNotEmpty) d.customer]),
        ErpFacet<ErpDelivery>(id: 'company', label: l10n.odooCompany, values: (d) => [if (d.company.isNotEmpty) d.company]),
      ],
      columns: [
        ErpColumn(id: 'number', label: l10n.erpColNumber, value: (d) => d.name, width: 150, bold: true,
            secondary: (d) => d.purchaseName.isEmpty ? d.origin : d.purchaseName),
        ErpColumn(id: 'day', label: l10n.erpColReceiptDate, value: (d) => d.day, kind: ErpKind.date, width: 110,
            tone: (d) => d.lateOn(today) ? ErpTone.danger : null),
        ErpColumn(id: 'vendor', label: l10n.erpColVendor, value: (d) => d.customer.isEmpty ? d.contact : d.customer),
        ErpColumn(id: 'warehouse', label: l10n.erpWarehouse, value: (d) => d.warehouse, width: 150),
        ErpColumn(id: 'company', label: l10n.odooCompany, value: (d) => d.company, hidden: true),
        ErpColumn(id: 'status', label: l10n.erpColStatus, value: deliveryStatusRank, kind: ErpKind.status, width: 200),
        ErpColumn(id: 'qty', label: l10n.odooColQty, value: (d) => d.qty, kind: ErpKind.qty, width: 100, total: true),
      ],
      filters: [
        ErpFilter(id: 'open', label: l10n.erpToDoCount, test: (d) => d.isOpen),
        ErpFilter(id: 'ready', label: l10n.erpReadyCount, test: (d) => d.isReady),
        ErpFilter(id: 'late', label: l10n.erpLateCount, test: (d) => d.lateOn(today)),
        ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (d) => d.isCancelled, kind: ErpFilterKind.include),
      ],
    );

ErpListSpec<ErpVendorBill> vendorBillSpec(AppLocalizations l10n, {required DateTime today, required Money money, required Day day}) =>
    ErpListSpec<ErpVendorBill>(
      id: 'erp_vendor_bills',
      model: 'account.move',
      collection: 'erp_vendor_bills',
      searchHint: l10n.erpSearchBills,
      search: (b) => [b.name, b.ref, b.origin, b.vendor, b.contact, b.products].join(' '),
      dateOf: (b) => b.day,
      defaultSort: const ErpSort('day'),
      emptyText: l10n.erpNoBills,
      title: (b) => b.shownName(l10n.erpDraft),
      amount: (b) => money(b.refund ? -b.total : b.total, b.currency),
      cardLines: (b) => [
        b.vendor.isEmpty ? b.contact : b.vendor,
        [day(b.day), b.ref, b.origin].where((x) => x.isNotEmpty).join(' · '),
      ],
      statuses: (b) => billStatuses(l10n, b, today),
      facets: [
        ErpFacet<ErpVendorBill>(id: 'vendor', label: l10n.erpColVendor, values: (b) => [if (b.vendor.isNotEmpty) b.vendor]),
        ErpFacet<ErpVendorBill>(id: 'currency', label: l10n.erpColCurrency, values: (b) => [b.currency]),
        ErpFacet<ErpVendorBill>(id: 'company', label: l10n.odooCompany, values: (b) => [if (b.company.isNotEmpty) b.company]),
      ],
      columns: [
        ErpColumn(id: 'number', label: l10n.erpColNumber, value: (b) => b.shownName(l10n.erpDraft), width: 170, bold: true, secondary: (b) => b.ref),
        ErpColumn(id: 'day', label: l10n.erpColBillDate, value: (b) => b.day, kind: ErpKind.date, width: 105),
        ErpColumn(id: 'due', label: l10n.erpColDue, value: (b) => b.isOpen ? b.due : null, kind: ErpKind.date, width: 105,
            tone: (b) => b.overdueOn(today) ? ErpTone.danger : null),
        ErpColumn(id: 'vendor', label: l10n.erpColVendor, value: (b) => b.vendor.isEmpty ? b.contact : b.vendor),
        ErpColumn(id: 'origin', label: l10n.erpFieldSource, value: (b) => b.origin, width: 130, hidden: true),
        ErpColumn(id: 'company', label: l10n.odooCompany, value: (b) => b.company, hidden: true),
        ErpColumn(id: 'status', label: l10n.erpColStatus, value: billStatusRank, kind: ErpKind.status, width: 200),
        ErpColumn(id: 'totalSar', label: l10n.erpColTotalSar, value: (b) => b.refund ? -b.totalSar : b.totalSar, kind: ErpKind.money, width: 140, total: true, bold: true,
            secondary: (b) => b.currency != 'SAR' ? money(b.total, b.currency) : ''),
        ErpColumn(id: 'owed', label: l10n.erpColAmountDueSar, value: (b) => b.isOpen ? b.owedSar : null, kind: ErpKind.money, width: 140, total: true),
      ],
      filters: [
        ErpFilter(id: 'unpaid', label: l10n.erpUnpaidCount, test: (b) => b.isOpen && !b.refund),
        ErpFilter(id: 'overdue', label: l10n.erpOverdueCount, test: (b) => b.overdueOn(today)),
        ErpFilter(id: 'refunds', label: l10n.erpVendorRefundsCount, test: (b) => b.refund && !b.isDraft && !b.isCancelled),
        ErpFilter(id: 'files', label: l10n.erpWithFilesCount, test: (b) => b.files.isNotEmpty),
        // Confirmed bills with landed-cost lines and no landed cost yet (2026-12-19).
        ErpFilter(id: 'landed', label: l10n.landedWaitingFilter, test: (b) => b.waitsForLanded),
        ErpFilter(id: 'drafts', label: l10n.erpDraftsCount, test: (b) => b.isDraft, kind: ErpFilterKind.include),
        ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (b) => b.isCancelled, kind: ErpFilterKind.include),
      ],
    );

ErpListSpec<ErpLandedCost> landedCostSpec(AppLocalizations l10n, {required Money money, required Day day}) => ErpListSpec<ErpLandedCost>(
      id: 'erp_landed_costs',
      model: 'stock.landed.cost',
      collection: 'erp_landed_costs',
      searchHint: l10n.erpSearchLandedCosts,
      search: (c) => [c.name, ...c.costTypes, ...c.poNames, ...c.receiptNames, c.billName, c.description].join(' '),
      dateOf: (c) => c.day,
      defaultSort: const ErpSort('day'),
      emptyText: l10n.erpNothingHere,
      title: (c) => c.name,
      amount: (c) => money(c.amount, 'SAR'),
      cardLines: (c) => [c.costTypes.join(', '), [day(c.day), c.poNames.join(', ')].where((x) => x.isNotEmpty).join(' · ')],
      statuses: (c) => [
        if (!c.isDone) ErpStatus(c.isCancelled ? l10n.odooStateCancelled : l10n.erpDraft, c.isCancelled ? ErpTone.danger : ErpTone.neutral),
      ],
      facets: [
        ErpFacet<ErpLandedCost>(id: 'type', label: l10n.erpColCostType, values: (c) => c.costTypes),
        ErpFacet<ErpLandedCost>(id: 'company', label: l10n.odooCompany, values: (c) => [if (c.company.isNotEmpty) c.company]),
      ],
      columns: [
        ErpColumn(id: 'number', label: l10n.erpColNumber, value: (c) => c.name, width: 140, bold: true),
        ErpColumn(id: 'day', label: l10n.odooColDate, value: (c) => c.day, kind: ErpKind.date, width: 105),
        ErpColumn(id: 'type', label: l10n.erpColCostType, value: (c) => c.costTypes.join(', ')),
        ErpColumn(id: 'pos', label: l10n.erpPurchaseOrders, value: (c) => c.poNames.join(', '), width: 160),
        ErpColumn(id: 'receipts', label: l10n.erpReceipts, value: (c) => c.receiptNames.join(', '), width: 160, hidden: true),
        ErpColumn(id: 'bill', label: l10n.erpColBill, value: (c) => c.billName, width: 200),
        ErpColumn(id: 'company', label: l10n.odooCompany, value: (c) => c.company, hidden: true),
        ErpColumn(id: 'amount', label: l10n.erpColAmountSar, value: (c) => c.amount, kind: ErpKind.money, width: 140, total: true, bold: true),
      ],
      filters: [
        ErpFilter(id: 'noPo', label: l10n.erpWithoutPoCount, test: (c) => c.poIds.isEmpty),
        ErpFilter(id: 'drafts', label: l10n.erpDraftsCount, test: (c) => !c.isDone && !c.isCancelled, kind: ErpFilterKind.include),
        ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (c) => c.isCancelled, kind: ErpFilterKind.include),
      ],
    );

// --- Vendors ------------------------------------------------------------------------------

/// What we buy from one vendor: orders in the period, open orders, bills owed.
class VendorRow {
  VendorRow({
    required this.vendorId,
    required this.vendor,
    required this.orders,
    required this.purchasedSar,
    required this.toReceiveSar,
    required this.toBillSar,
    required this.owedSar,
    required this.overdueSar,
    required this.lastOrder,
    required this.currencies,
    required this.buyers,
  });

  final int? vendorId;
  final String vendor;

  /// Confirmed orders in the period and their value (excl. VAT, SAR).
  final int orders;
  final double purchasedSar;

  /// Now (whatever the period).
  final double toReceiveSar, toBillSar, owedSar, overdueSar;
  final DateTime? lastOrder;
  final Set<String> currencies, buyers;

  String get key => vendorId?.toString() ?? 'none';
}

List<VendorRow> vendorRows(
  List<ErpPurchaseOrder> orders,
  List<ErpVendorBill> bills,
  DateTime today, {
  DateTime? from,
  DateTime? to,
  int? companyId,
}) {
  final end = to == null ? null : DateTime(to.year, to.month, to.day + 1);
  bool inPeriod(DateTime? d) => d != null && (from == null || !d.isBefore(from)) && (end == null || d.isBefore(end));
  bool inCompany(int? c) => companyId == null || c == companyId;
  final rows = <String, _VendorAcc>{};
  _VendorAcc acc(int? id, String name) => rows.putIfAbsent(id?.toString() ?? 'none', () => _VendorAcc(id, name));
  for (final o in orders) {
    if (o.gone || !o.isConfirmed || !inCompany(o.companyId)) continue;
    final a = acc(o.vendorId, o.vendor.isEmpty ? o.contact : o.vendor);
    if (inPeriod(o.day)) {
      a.orders++;
      a.purchased += o.untaxedSar;
    }
    a.toReceive += o.toReceiveSar;
    a.toBill += o.toBillSar;
    if (o.day != null && (a.last == null || o.day!.isAfter(a.last!))) a.last = o.day;
    a.currencies.add(o.currency);
    if (o.buyer.isNotEmpty) a.buyers.add(o.buyer);
  }
  for (final b in bills) {
    if (b.gone || !b.isOpen || !inCompany(b.companyId)) continue;
    final a = acc(b.vendorId, b.vendor.isEmpty ? b.contact : b.vendor);
    a.owed += b.owedSar;
    if (b.overdueOn(today)) a.overdue += b.residualSar;
  }
  double r2(double v) => (v * 100).roundToDouble() / 100;
  return [
    for (final a in rows.values)
      if (a.orders > 0 || a.toReceive > 0.005 || a.toBill > 0.005 || a.owed.abs() > 0.005)
        VendorRow(
          vendorId: a.id,
          vendor: a.name,
          orders: a.orders,
          purchasedSar: r2(a.purchased),
          toReceiveSar: r2(a.toReceive),
          toBillSar: r2(a.toBill),
          owedSar: r2(a.owed),
          overdueSar: r2(a.overdue),
          lastOrder: a.last,
          currencies: a.currencies,
          buyers: a.buyers,
        ),
  ]..sort((x, y) => y.purchasedSar.compareTo(x.purchasedSar));
}

class _VendorAcc {
  _VendorAcc(this.id, this.name);
  final int? id;
  final String name;
  int orders = 0;
  double purchased = 0, toReceive = 0, toBill = 0, owed = 0, overdue = 0;
  DateTime? last;
  final currencies = <String>{}, buyers = <String>{};
}

ErpListSpec<VendorRow> vendorSpec(AppLocalizations l10n, {required String Function(double v) money, required Day day}) => ErpListSpec<VendorRow>(
      id: 'erp_vendors',
      searchHint: l10n.erpSearchVendors,
      search: (v) => [v.vendor, ...v.buyers].join(' '),
      defaultSort: const ErpSort('purchased'),
      emptyText: l10n.erpNothingHere,
      title: (v) => v.vendor,
      amount: (v) => money(v.purchasedSar),
      cardLines: (v) => [
        [l10n.erpNOrders(v.orders), if (v.owedSar.abs() > 0.005) '${l10n.erpColOwedSar}: ${money(v.owedSar)}'].join(' · '),
      ],
      facets: [
        ErpFacet<VendorRow>(id: 'currency', label: l10n.erpColCurrency, values: (v) => v.currencies.toList()),
        ErpFacet<VendorRow>(id: 'buyer', label: l10n.erpColBuyer, values: (v) => v.buyers.toList()),
      ],
      columns: [
        ErpColumn(id: 'vendor', label: l10n.erpColVendor, value: (v) => v.vendor, bold: true, secondary: (v) => v.currencies.where((c) => c != 'SAR').join(', ')),
        ErpColumn(id: 'orders', label: l10n.erpOrders, value: (v) => v.orders, kind: ErpKind.qty, width: 90, total: true),
        ErpColumn(id: 'purchased', label: l10n.erpColPurchasedSar, value: (v) => v.purchasedSar, kind: ErpKind.money, width: 150, total: true, bold: true),
        ErpColumn(id: 'last', label: l10n.erpColLastOrder, value: (v) => v.lastOrder, kind: ErpKind.date, width: 110),
        ErpColumn(id: 'toReceive', label: l10n.erpColToReceiveSar, value: (v) => v.toReceiveSar > 0.005 ? v.toReceiveSar : null, kind: ErpKind.money, width: 140, total: true),
        ErpColumn(id: 'toBill', label: l10n.erpColToBillSar, value: (v) => v.toBillSar > 0.005 ? v.toBillSar : null, kind: ErpKind.money, width: 140, total: true, hidden: true),
        ErpColumn(id: 'owed', label: l10n.erpColOwedSar, value: (v) => v.owedSar.abs() > 0.005 ? v.owedSar : null, kind: ErpKind.money, width: 140, total: true),
        ErpColumn(id: 'overdue', label: l10n.odooOverdue, value: (v) => v.overdueSar > 0.005 ? v.overdueSar : null, kind: ErpKind.money, width: 130, total: true,
            tone: (v) => v.overdueSar > 0.005 ? ErpTone.danger : null),
      ],
      filters: [
        ErpFilter(id: 'owed', label: l10n.erpWeOweCount, test: (v) => v.owedSar > 0.005),
        ErpFilter(id: 'overdue', label: l10n.erpOverdueCount, test: (v) => v.overdueSar > 0.005),
        ErpFilter(id: 'toReceive', label: l10n.erpToReceiveCount, test: (v) => v.toReceiveSar > 0.005),
      ],
    );

// --- Overview -------------------------------------------------------------------------------

class PurchaseOverview {
  PurchaseOverview({
    required this.purchasedThisMonth,
    required this.ordersThisMonth,
    required this.toReceive,
    required this.toBill,
    required this.owed,
    required this.overdue,
    required this.payables,
    required this.lateReceipts,
    required this.readyReceipts,
    required this.overdueBills,
    required this.landedThisMonth,
    required this.recentLanded,
    required this.rfqs,
  });

  /// Confirmed orders this month (excl. VAT, SAR).
  final double purchasedThisMonth;
  final int ordersThisMonth;

  /// Confirmed orders not fully received / waiting for a bill (biggest first).
  final List<ErpPurchaseOrder> toReceive, toBill;

  /// Open bills minus open vendor refunds; overdue part.
  final double owed, overdue;

  /// What we owe by how late it is (SAR).
  final Map<AgingBucket, double> payables;
  final List<ErpDelivery> lateReceipts, readyReceipts;
  final List<ErpVendorBill> overdueBills;
  final double landedThisMonth;
  final List<ErpLandedCost> recentLanded;
  final List<ErpPurchaseOrder> rfqs;

  double get toReceiveValue => toReceive.fold(0.0, (s, o) => s + o.toReceiveSar);
  double get toBillValue => toBill.fold(0.0, (s, o) => s + o.toBillSar);
}

PurchaseOverview purchaseOverview(
  List<ErpPurchaseOrder> orders,
  List<ErpDelivery> receipts,
  List<ErpVendorBill> bills,
  List<ErpLandedCost> landed,
  DateTime today, {
  int? companyId,
}) {
  bool inCompany(int? c) => companyId == null || c == companyId;
  final monthStart = DateTime(today.year, today.month);
  final start = _start(today);
  final live = [for (final o in orders) if (!o.gone && inCompany(o.companyId)) o];
  final month = [for (final o in live) if (o.isConfirmed && o.day != null && !o.day!.isBefore(monthStart)) o];
  final openBills = [for (final b in bills) if (!b.gone && b.isOpen && inCompany(b.companyId)) b];
  final payables = {for (final b in AgingBucket.values) b: 0.0};
  var owed = 0.0;
  for (final b in openBills) {
    owed += b.owedSar;
    final late = b.refund || b.due == null ? 0 : start.difference(_start(b.due!)).inDays;
    final bucket = b.refund ? AgingBucket.current : agingBucketOf(late);
    payables[bucket] = payables[bucket]! + b.owedSar;
  }
  final liveReceipts = [for (final r in receipts) if (!r.gone && inCompany(r.companyId)) r];
  int bySchedule(ErpDelivery a, ErpDelivery b) => (a.scheduled ?? DateTime(9999)).compareTo(b.scheduled ?? DateTime(9999));
  final liveLanded = [for (final c in landed) if (!c.gone && c.isDone && inCompany(c.companyId)) c]
    ..sort((a, b) => (b.day ?? DateTime(0)).compareTo(a.day ?? DateTime(0)));
  final overdueBills = [for (final b in openBills) if (b.overdueOn(today)) b]..sort((a, b) => b.residualSar.compareTo(a.residualSar));
  return PurchaseOverview(
    purchasedThisMonth: month.fold(0.0, (s, o) => s + o.untaxedSar),
    ordersThisMonth: month.length,
    toReceive: [for (final o in live) if (o.toReceive) o]..sort((a, b) => b.toReceiveSar.compareTo(a.toReceiveSar)),
    toBill: [for (final o in live) if (o.toBill) o]..sort((a, b) => b.toBillSar.compareTo(a.toBillSar)),
    owed: owed,
    overdue: overdueBills.fold(0.0, (s, b) => s + b.residualSar),
    payables: payables,
    lateReceipts: [for (final r in liveReceipts) if (r.lateOn(today)) r]..sort(bySchedule),
    readyReceipts: [for (final r in liveReceipts) if (r.isReady) r]..sort(bySchedule),
    overdueBills: overdueBills,
    landedThisMonth: liveLanded.where((c) => c.day != null && !c.day!.isBefore(monthStart)).fold(0.0, (s, c) => s + c.amount),
    recentLanded: liveLanded.take(8).toList(),
    rfqs: [for (final o in live) if (o.isRfq) o]..sort((a, b) => (b.ordered ?? DateTime(0)).compareTo(a.ordered ?? DateTime(0))),
  );
}

/// Landed costs on a purchase order (by the order id).
List<ErpLandedCost> landedCostsOfOrder(List<ErpLandedCost> all, int orderId) =>
    [for (final c in all) if (!c.gone && c.poIds.contains(orderId)) c]..sort((a, b) => (a.day ?? DateTime(0)).compareTo(b.day ?? DateTime(0)));
