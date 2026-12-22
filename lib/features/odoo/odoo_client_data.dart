import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../../core/search_text.dart';
import '../products/product.dart';

// One client's Odoo data (2026-12-13, developer only for now): quotations,
// sales orders with lines, statement ledger and sales history. Read by the
// `odooClientData` Cloud Function (functions/odooClientData.js) only for the
// client opened, and kept on the server for 6 h or until Odoo says it changed.

Map<String, Object?> _map(Object? v) => v is Map ? v.map((k, v) => MapEntry('$k', v)) : const {};
List<Map<String, Object?>> _list(Object? v) => v is List ? [for (final r in v) _map(r)] : const [];
double _num(Object? v) => v is num ? v.toDouble() : 0;
String _str(Object? v) => v is String ? v : '';

/// Odoo dates: 'yyyy-MM-dd' (local day) or 'yyyy-MM-dd HH:mm:ss' (UTC).
DateTime? odooDate(String s) {
  if (s.isEmpty) return null;
  if (s.length <= 10) return DateTime.tryParse(s);
  return DateTime.tryParse('${s.replaceFirst(' ', 'T')}Z')?.toLocal();
}

class OdooLine {
  OdooLine(Map<String, Object?> m)
      : productId = (m['productId'] as num?)?.toInt(),
        lineId = (m['id'] as num?)?.toInt(),
        product = _str(m['product']),
        ref = _str(m['ref']),
        decorCode = _str(m['decorCode']),
        color = _str(m['color']),
        description = _str(m['description']),
        qty = _num(m['qty']),
        delivered = _num(m['delivered']),
        invoiced = _num(m['invoiced']),
        priceUnit = _num(m['priceUnit']),
        discount = _num(m['discount']),
        subtotal = _num(m['subtotal']),
        total = _num(m['total']),
        uom = _str(m['uom']),
        kind = _str(m['kind']);

  final int? productId;

  /// '' = product line; 'section' / 'note' (quotations written from WPC).
  final String kind;
  bool get isProduct => kind.isEmpty;

  /// Odoo sale.order.line id (mirror lines; editing a quotation from WPC).
  final int? lineId;
  final String product, ref, decorCode, color, description, uom;
  final double qty, delivered, invoiced, priceUnit, discount, subtotal, total;

  String get name => product.isNotEmpty ? product : description;
  ProductType get type => classifyProduct(name);
  String get decor => decorKeyOf(decorCode);
}

class OdooOrder {
  OdooOrder(Map<String, Object?> m)
      : id = (m['id'] as num?)?.toInt() ?? 0,
        writeDate = _str(m['writeDate']),
        partnerId = (m['partnerId'] as num?)?.toInt(),
        name = _str(m['name']),
        state = _str(m['state']),
        date = odooDate(_str(m['date'])),
        validity = odooDate(_str(m['validity'])),
        salesperson = _str(m['salesperson']),
        company = _str(m['company']),
        contact = _str(m['contact']),
        customerRef = _str(m['customerRef']),
        untaxed = _num(m['untaxed']),
        tax = _num(m['tax']),
        total = _num(m['total']),
        currency = _str(m['currency']).isEmpty ? 'SAR' : _str(m['currency']),
        invoiceStatus = _str(m['invoiceStatus']),
        deliveryStatus = _str(m['deliveryStatus']),
        hasPdf = m['hasPdf'] == true,
        terms = _str(m['terms']),
        templateName = _str(m['templateName']),
        pdfSavedAt = _pdfSavedAt(m),
        pdfPath = _pdfSavedAt(m) == null ? null : _str((m['pdf'] as Map)['path']),
        pdfName = m['pdf'] is Map ? _str((m['pdf'] as Map)['name']) : '',
        pdfPreparing = m['pdfBusy'] == true &&
            m['pdfBusyAt'] is num &&
            DateTime.now().millisecondsSinceEpoch - (m['pdfBusyAt'] as num).toInt() < pdfBusyMs,
        pdfBusyAt = (m['pdfBusyAt'] as num?)?.toInt(),
        lines = [for (final l in _list(m['lines'])) OdooLine(l)],
        lineCount = (m['lineCount'] as num?)?.toInt() ?? _list(m['lines']).length,
        // Sales mirror (erp_sale_orders) only:
        customer = _str(m['customer']),
        clientId = m['clientId'] is String ? m['clientId'] as String : null,
        commitment = odooDate(_str(m['commitment'])),
        companyId = (m['companyId'] as num?)?.toInt(),
        salespersonId = (m['salespersonId'] as num?)?.toInt(),
        team = _str(m['team']),
        country = _str(m['country']),
        region = _str(m['region']),
        products = _str(m['products']),
        toDeliver = _num(m['toDeliver']),
        toInvoiceValue = _num(m['toInvoice']),
        gone = m['gone'] == true,
        // Test orders: their deliveries / invoices on the test copy.
        deliveryIds = _ints(m['deliveryIds']),
        invoiceIds = _ints(m['invoiceIds']),
        docsAt = (m['docsAt'] as num?)?.toInt();

  static List<int> _ints(Object? v) => [for (final x in (v is List ? v : const [])) if (x is num) x.toInt()];

  /// Delivery orders / invoices of a test order (`erp_test_deliveries`,
  /// `erp_test_invoices`) and when WPC last read them from Odoo (ms).
  final List<int> deliveryIds, invoiceIds;
  final int? docsAt;

  /// Odoo write_date as Odoo writes it (conflict check when editing from WPC).
  final String writeDate;

  /// The Odoo contact the order is for (mirror).
  final int? partnerId;

  final int id;
  final String name, state, salesperson, company, contact, customerRef, currency, invoiceStatus, deliveryStatus;
  final DateTime? date, validity, commitment;
  final double untaxed, tax, total;
  final bool hasPdf;

  /// Terms (plain text) and quotation template: test orders written from WPC.
  final String terms, templateName;

  /// When WPC saved Odoo's PDF of this order (test orders), null when there's
  /// no saved copy or the order changed since (then Share PDF reads Odoo).
  final DateTime? pdfSavedAt;

  /// Storage path of that saved copy (only while it is current) and its name.
  final String? pdfPath;
  final String pdfName;

  /// WPC is still making the PDF after a save (test orders, `pdfBusy`; a flag
  /// older than [pdfBusyMs] is ignored).
  final bool pdfPreparing;
  final int? pdfBusyAt;

  /// = PDF_BUSY_MS in functions/index.js.
  static const pdfBusyMs = 3 * 60 * 1000;

  final List<OdooLine> lines;

  static DateTime? _pdfSavedAt(Map<String, Object?> m) {
    final pdf = m['pdf'];
    if (pdf is! Map || pdf['writeDate'] != m['writeDate'] || pdf['at'] is! num) return null;
    return DateTime.fromMillisecondsSinceEpoch((pdf['at'] as num).toInt());
  }

  /// Lines on the order (the mirror's header docs carry no lines).
  final int lineCount;

  /// Commercial partner name; CRM client when linked (mirror only).
  final String customer;
  final String? clientId;
  final int? companyId, salespersonId;
  final String team;

  /// Customer's country / state in Odoo (sales mirror, 2026-12-22).
  final String country, region;

  /// Product refs / decors / names for searching (mirror only).
  final String products;

  /// Value not yet delivered, excl. VAT (mirror only).
  final double toDeliver;

  /// Odoo's amount to invoice, excl. VAT (mirror only; 0 on docs synced before it).
  final double toInvoiceValue;

  /// Confirmed and waiting for an invoice (Odoo's "To invoice").
  bool get toInvoice => isConfirmed && invoiceStatus == 'to invoice';

  /// What's left to invoice: Odoo's amount, else the untaxed total.
  double get toInvoiceAmount => toInvoiceValue > 0 ? toInvoiceValue : untaxed;

  /// Deleted in Odoo (mirror only).
  final bool gone;

  bool get isQuotation => state == 'draft' || state == 'sent';
  bool get isConfirmed => state == 'sale';
  bool get isCancelled => state == 'cancel';
  /// A quotation someone opened and left without lines (many in Odoo).
  bool get isEmpty => lineCount == 0 && total == 0;

  /// Confirmed and not fully delivered.
  bool get waitingDelivery => isConfirmed && (deliveryStatus == 'pending' || deliveryStatus == 'partial' || deliveryStatus == 'started');

  /// The same order with its lines (mirror: read on the order page).
  OdooOrder withLines(List<Map<String, Object?>> rows) => OdooOrder({..._raw, 'lines': rows, 'lineCount': rows.length});

  Map<String, Object?> get _raw => {
        'id': id, 'name': name, 'state': state, 'date': _iso(date), 'validity': _iso(validity),
        'commitment': _iso(commitment), 'salesperson': salesperson, 'salespersonId': salespersonId, 'team': team,
        'country': country, 'region': region,
        'company': company, 'companyId': companyId, 'contact': contact, 'customer': customer, 'clientId': clientId,
        'customerRef': customerRef, 'untaxed': untaxed, 'tax': tax, 'total': total, 'currency': currency,
        'invoiceStatus': invoiceStatus, 'deliveryStatus': deliveryStatus, 'hasPdf': hasPdf, 'products': products,
        'toDeliver': toDeliver, 'toInvoice': toInvoiceValue, 'gone': gone, 'writeDate': writeDate,
        'partnerId': partnerId, 'terms': terms, 'templateName': templateName, 'pdf': _pdfRaw,
        'pdfBusy': pdfPreparing, 'pdfBusyAt': pdfBusyAt,
        'deliveryIds': deliveryIds, 'invoiceIds': invoiceIds, 'docsAt': docsAt,
      };
  Map<String, Object?>? get _pdfRaw => pdfSavedAt == null
      ? null
      : {'writeDate': writeDate, 'at': pdfSavedAt!.millisecondsSinceEpoch, 'path': pdfPath, 'name': pdfName};
}

/// Back to Odoo's UTC text, so [odooDate] reads it again.
String _iso(DateTime? d) {
  if (d == null) return '';
  final u = d.toUtc().toIso8601String();
  return '${u.substring(0, 10)} ${u.substring(11, 19)}';
}

class OdooLedgerRow {
  OdooLedgerRow(Map<String, Object?> m)
      : date = odooDate(_str(m['date'])),
        entry = _str(m['entry']),
        type = _str(m['type']),
        ref = _str(m['ref']),
        label = _str(m['label']),
        journal = _str(m['journal']),
        company = _str(m['company']),
        debit = _num(m['debit']),
        credit = _num(m['credit']),
        balance = _num(m['balance']),
        residual = _num(m['residual']),
        due = odooDate(_str(m['due'])),
        matching = _str(m['matching']),
        moveId = m['moveId'] is num ? (m['moveId'] as num).toInt() : null;

  final DateTime? date, due;
  final int? moveId;
  final String entry, type, ref, label, journal, company, matching;
  final double debit, credit, balance, residual;

  bool get isOpen => residual.abs() >= 0.005;
  bool overdueOn(DateTime day) => residual > 0 && due != null && due!.isBefore(DateTime(day.year, day.month, day.day));
}

class OdooClientData {
  OdooClientData(Map<String, Object?> m)
      : linked = m['linked'] == true,
        fromCache = m['fromCache'] == true,
        odooNames = [for (final n in (m['odooNames'] as List? ?? const [])) '$n'],
        syncedAt = m['syncedAt'] is num ? DateTime.fromMillisecondsSinceEpoch((m['syncedAt'] as num).toInt()) : null,
        summary = _map(m['summary']),
        orders = [for (final o in _list(m['orders'])) OdooOrder(o)],
        ledger = [for (final l in _list(m['ledger'])) OdooLedgerRow(l)];

  final bool linked, fromCache;
  final List<String> odooNames;
  final DateTime? syncedAt;
  final Map<String, Object?> summary;
  final List<OdooOrder> orders;
  final List<OdooLedgerRow> ledger;

  double sum(String key) => _num(summary[key]);
  String text(String key) => _str(summary[key]);
  List<OdooOrder> get quotations => [for (final o in orders) if (o.isQuotation) o];
  List<OdooOrder> get salesOrders => [for (final o in orders) if (!o.isQuotation) o];
}

Future<OdooClientData> fetchOdooClientData(String clientId, {bool refresh = false}) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooClientData', options: HttpsCallableOptions(timeout: const Duration(minutes: 2)))
      .call<Object?>({'clientId': clientId, 'refresh': refresh});
  return OdooClientData(_map(res.data));
}

/// Odoo's PDF of an order: (file name, bytes), or null when Odoo has no
/// portal link for it (never shared from Odoo).
Future<(String, Uint8List)?> fetchOdooOrderPdf(String clientId, int orderId) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooOrderPdf', options: HttpsCallableOptions(timeout: const Duration(minutes: 1)))
      .call<Object?>({'clientId': clientId, 'orderId': orderId});
  final d = _map(res.data);
  if (d['missing'] == true || d['base64'] is! String) return null;
  return (_str(d['name']), base64Decode(d['base64'] as String));
}

/// Odoo's PDF of a quotation written from WPC (TEST database): the copy WPC
/// saved, read straight from Storage while it is current (no server call),
/// else from `odooTestOrderPdf`. Throws [PdfPreparing] while a save is still
/// making it.
Future<(String, Uint8List)?> fetchOdooTestOrderPdf(OdooOrder o) async {
  if (o.pdfPreparing) throw const PdfPreparing();
  final path = o.pdfPath;
  if (path != null && path.isNotEmpty) {
    try {
      final bytes = await FirebaseStorage.instance.ref(path).getData(20 * 1024 * 1024);
      if (bytes != null) return (o.pdfName.isEmpty ? '${o.name}.pdf' : o.pdfName, bytes);
    } catch (e) {
      debugPrint('saved pdf: $e'); // falls back to the server
    }
  }
  return _fetchTestPdfFromServer(o.id);
}

/// The PDF is still being made after a save.
class PdfPreparing implements Exception {
  const PdfPreparing();
}

Future<(String, Uint8List)?> _fetchTestPdfFromServer(int orderId) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooTestOrderPdf', options: HttpsCallableOptions(timeout: const Duration(minutes: 1)))
      .call<Object?>({'orderId': orderId});
  final d = _map(res.data);
  if (d['busy'] == true) throw const PdfPreparing();
  if (d['base64'] is! String) return null;
  return (_str(d['name']), base64Decode(d['base64'] as String));
}

// --- Sales history ---------------------------------------------------------

/// One sold line of a confirmed order, with its order's details.
class SaleLine {
  SaleLine(this.order, this.line);
  final OdooOrder order;
  final OdooLine line;
}

List<SaleLine> saleLines(List<OdooOrder> orders) => [
      for (final o in orders)
        if (o.isConfirmed)
          for (final l in o.lines) SaleLine(o, l),
    ];

class OdooSalesFilter {
  const OdooSalesFilter({this.from, this.to, this.query = '', this.types = const {}, this.decor, this.salesperson, this.company});
  final DateTime? from, to; // days, both included
  final String query;
  final Set<ProductType> types;
  final String? decor, salesperson, company;

  bool get isEmpty =>
      from == null && to == null && query.isEmpty && types.isEmpty && decor == null && salesperson == null && company == null;

  bool matches(SaleLine s) {
    final d = s.order.date;
    if (from != null && (d == null || d.isBefore(DateTime(from!.year, from!.month, from!.day)))) return false;
    if (to != null && (d == null || !d.isBefore(DateTime(to!.year, to!.month, to!.day + 1)))) return false;
    if (types.isNotEmpty && !types.contains(s.line.type)) return false;
    if (decor != null && s.line.decor != decor) return false;
    if (salesperson != null && s.order.salesperson != salesperson) return false;
    if (company != null && s.order.company != company) return false;
    if (query.isNotEmpty &&
        !searchHas('${s.line.name} ${s.line.ref} ${s.line.description} ${s.line.color} ${s.order.name}', query)) {
      return false;
    }
    return true;
  }

  OdooSalesFilter copyWith({
    DateTime? Function()? from,
    DateTime? Function()? to,
    String? query,
    Set<ProductType>? types,
    String? Function()? decor,
    String? Function()? salesperson,
    String? Function()? company,
  }) =>
      OdooSalesFilter(
        from: from == null ? this.from : from(),
        to: to == null ? this.to : to(),
        query: query ?? this.query,
        types: types ?? this.types,
        decor: decor == null ? this.decor : decor(),
        salesperson: salesperson == null ? this.salesperson : salesperson(),
        company: company == null ? this.company : company(),
      );
}

/// Totals of a group of sold lines (a product, a month, a decor or all).
class SalesTotal {
  SalesTotal(this.key);
  final String key;
  double amount = 0; // untaxed
  final Map<String, double> qtyByUom = {};
  final Set<int> orders = {};
  DateTime? last;
  String label = '';

  void add(SaleLine s) {
    amount += s.line.subtotal;
    qtyByUom.update(s.line.uom, (q) => q + s.line.qty, ifAbsent: () => s.line.qty);
    orders.add(s.order.id);
    final d = s.order.date;
    if (d != null && (last == null || d.isAfter(last!))) last = d;
  }
}

enum SalesGroup { product, decor, month }

/// Groups the lines, biggest amount first (months: newest first).
List<SalesTotal> groupSales(Iterable<SaleLine> lines, SalesGroup by) {
  final groups = <String, SalesTotal>{};
  for (final s in lines) {
    final key = switch (by) {
      SalesGroup.product => s.line.productId != null ? 'p${s.line.productId}' : 'n${s.line.name}',
      SalesGroup.decor => s.line.decor,
      SalesGroup.month => s.order.date == null
          ? ''
          : '${s.order.date!.year}-${s.order.date!.month.toString().padLeft(2, '0')}',
    };
    final g = groups.putIfAbsent(key, () => SalesTotal(key));
    if (g.label.isEmpty) {
      g.label = switch (by) {
        SalesGroup.product => s.line.name,
        SalesGroup.decor => s.line.decor.isEmpty ? '' : [s.line.decorCode, s.line.color].where((x) => x.isNotEmpty).join(' · '),
        SalesGroup.month => key,
      };
    }
    g.add(s);
  }
  final out = groups.values.toList();
  by == SalesGroup.month
      ? out.sort((a, b) => b.key.compareTo(a.key))
      : out.sort((a, b) => b.amount.compareTo(a.amount));
  return out;
}

/// All lines together.
SalesTotal totalSales(Iterable<SaleLine> lines) {
  final t = SalesTotal('');
  for (final s in lines) {
    t.add(s);
  }
  return t;
}
