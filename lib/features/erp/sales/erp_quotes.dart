import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_user.dart';
import '../../../core/city_areas.dart';
import '../../../core/search_text.dart';
import '../../../core/erp_access.dart';
import '../../clients/client.dart';
import '../../odoo/odoo_client_data.dart';
import '../accounting/erp_accounting.dart';
import '../erp_access_providers.dart';
import '../products/erp_product.dart';
import 'erp_sales.dart';

// Quotations from WPC (ERP phase 2, Sales first, 2026-12-15): the app queues
// `odoo_commands/{id}`; the function `odooCommandCreated` runs it on the Odoo
// TEST copy (wpc-test-data) and reads the order back into
// `erp_test_sale_orders` / `erp_test_sale_lines`. Logic here is pure (tested
// in test/erp_quotes_test.dart); server checks in functions/odooQuotes.js.

FirebaseFirestore get _db => FirebaseFirestore.instance;

/// One line of the quotation form: a product, or (like Odoo's "Add a
/// section" / "Add a note") a section title or a note.
class QuoteLine {
  const QuoteLine({
    this.productId,
    this.qty = 0,
    this.price,
    this.discount,
    this.lineId,
    this.label = '',
    this.kind,
    this.text = '',
    this.description,
  });

  const QuoteLine.section(this.text, {this.lineId})
      : kind = 'section', productId = null, qty = 0, price = null, discount = null, label = '', description = null;
  const QuoteLine.note(this.text, {this.lineId})
      : kind = 'note', productId = null, qty = 0, price = null, discount = null, label = '', description = null;

  final int? productId;
  final double qty;

  /// null = Odoo's price (the customer's price list).
  final double? price, discount;

  /// Odoo line id when editing an existing quotation.
  final int? lineId;

  /// Product name (form only, not sent).
  final String label;

  /// null = product; 'section' | 'note'.
  final String? kind;

  /// Section / note text.
  final String text;

  /// Full text of a product line (product name + details); null = Odoo's.
  final String? description;

  bool get isProduct => kind == null;

  Map<String, Object?> toMap() => isProduct
      ? {
          'productId': productId,
          'qty': qty,
          if (price != null) 'price': price,
          if (discount != null) 'discount': discount,
          if (description != null && description!.trim().isNotEmpty) 'description': description!.trim(),
          if (lineId != null) 'lineId': lineId,
        }
      : {'kind': kind, 'text': text.trim(), if (lineId != null) 'lineId': lineId};

  /// Value for the form's estimate (Odoo sets the real price).
  double estimate(double listPrice) => isProduct ? qty * (price ?? listPrice) * (1 - (discount ?? 0) / 100) : 0;
}

/// A product line's text in Odoo: the product name, then the details typed
/// under it on their own lines.
String quoteLineText(String product, String details) =>
    details.trim().isEmpty ? product : '$product\n${details.trim()}';

/// The details typed under a product (Odoo's line text without the product
/// name it starts with).
String quoteLineDetails(String lineText, String product) {
  final t = lineText.trim();
  if (product.isNotEmpty && t.startsWith(product)) return t.substring(product.length).trim();
  return t == product ? '' : t;
}

/// Odoo's quotation templates offered for a company (theirs + shared).
List<ErpQuoteTemplate> quoteTemplatesFor(List<ErpQuoteTemplate> all, int companyId) =>
    [for (final t in all) if (t.companyId == null || t.companyId == companyId) t];

/// The form's problems before sending; same rules as odooQuotes.js.
enum QuoteProblem { noCustomer, noCompany, noLines, badQty, badPrice, badDiscount, emptyText }

List<QuoteProblem> quoteProblems({required int? partnerId, required int? companyId, required List<QuoteLine> lines}) {
  final products = [for (final l in lines) if (l.isProduct) l];
  return [
    if (partnerId == null || partnerId <= 0) QuoteProblem.noCustomer,
    if (companyId != 1 && companyId != 4) QuoteProblem.noCompany,
    if (products.isEmpty) QuoteProblem.noLines,
    if (products.any((l) => !(l.qty > 0))) QuoteProblem.badQty,
    if (products.any((l) => l.price != null && l.price! < 0)) QuoteProblem.badPrice,
    if (products.any((l) => l.discount != null && (l.discount! < 0 || l.discount! > 100))) QuoteProblem.badDiscount,
    if (lines.any((l) => !l.isProduct && l.text.trim().isEmpty)) QuoteProblem.emptyText,
  ];
}

/// CRM clients the person may quote for: own = theirs, team = theirs and
/// their sales execs' (users.kamId), all = every client.
List<Client> quotableClients(List<Client> clients, AppUser me, ErpLevel level, List<AppUser> users) {
  if (level == ErpLevel.all) return clients;
  if (level == ErpLevel.none) return const [];
  final team = level == ErpLevel.team ? {for (final u in users) if (u.kamId == me.id) u.id} : const <String>{};
  return [for (final c in clients) if (c.assignedTo == me.id || team.contains(c.assignedTo)) c];
}

/// What may be done with a test order now (Odoo sale.order state).
({bool edit, bool confirm, bool cancel, bool toDraft}) quoteActions(String state) => (
      edit: state == 'draft' || state == 'sent',
      confirm: state == 'draft' || state == 'sent',
      cancel: state == 'draft' || state == 'sent' || state == 'sale',
      toDraft: state == 'cancel',
    );

/// A command doc as the function leaves it.
class OdooCommand {
  OdooCommand(this.id, Map<String, Object?> m)
      : status = '${m['status'] ?? ''}',
        error = '${m['error'] ?? ''}',
        orderId = ((m['result'] as Map?)?['orderId'] as num?)?.toInt(),
        orderName = '${(m['result'] as Map?)?['name'] ?? ''}',
        result = m['result'] is Map ? (m['result'] as Map).map((k, v) => MapEntry('$k', v)) : const {};

  final String id, status, error, orderName;

  /// What the function reported (e.g. min / max: updated, created, unchanged).
  final Map<String, Object?> result;
  final int? orderId;

  bool get finished => status == 'done' || status == 'failed' || status == 'conflict';
}

/// Queues a command (rules: own, queued, test target).
Future<String> sendOdooCommand(String uid, String kind, Map<String, Object?> payload) async {
  final ref = await _db.collection('odoo_commands').add({
    'kind': kind,
    'target': 'test',
    'byId': uid,
    'at': FieldValue.serverTimestamp(),
    'status': 'queued',
    ...payload,
  });
  return ref.id;
}

final odooCommandProvider = StreamProvider.family<OdooCommand?, String>((ref, id) => _db
    .doc('odoo_commands/$id')
    .snapshots()
    .map((s) => s.exists ? OdooCommand(s.id, s.data()!) : null));

/// The Odoo contacts a CRM client is linked to ({id, name}).
final odooLinkProvider = FutureProvider.family<List<({int id, String name})>, String>((ref, clientId) async {
  final s = await _db.doc('odoo_links/$clientId').get();
  final d = s.data() ?? const {};
  final ids = [for (final v in (d['odooIds'] as List? ?? const [])) if (v is num) v.toInt()];
  final names = d['names'] as List? ?? const [];
  final out = [for (var i = 0; i < ids.length; i++) (id: ids[i], name: i < names.length ? '${names[i]}' : '#${ids[i]}')];
  // A customer made / linked on the Odoo test copy (2026-12-18).
  Map<String, dynamic>? t;
  try {
    t = (await _db.doc('odoo_test_links/$clientId').get()).data();
  } catch (_) {} // rules not deployed yet / no access: live links only
  final testId = (t?['partnerId'] as num?)?.toInt();
  if (testId != null && !ids.contains(testId)) out.add((id: testId, name: '${t?['partnerName'] ?? '#$testId'} (test)'));
  return out;
});

Map<String, Object?> _withId(DocumentSnapshot<Map<String, dynamic>> d) => {...?d.data(), 'id': int.tryParse(d.id) ?? 0};

/// Orders made from WPC on the test copy, within the person's Sales level.
final erpTestOrdersProvider = StreamProvider<List<OdooOrder>>((ref) {
  final q = erpQuery(ref, 'erp_test_sale_orders');
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => [for (final d in s.docs) OdooOrder(_withId(d))]
    ..sort((a, b) => b.id.compareTo(a.id)));
});

/// One test order with its lines.
final erpTestOrderProvider = StreamProvider.family<OdooOrder?, int>((ref, id) {
  if (!erpCanRead(ref, 'erp_test_sale_orders')) return Stream.value(null);
  return _db.doc('erp_test_sale_orders/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final lines = await _db.doc('erp_test_sale_lines/$id').get();
    final rows = [for (final l in (lines.data()?['lines'] as List? ?? const [])) if (l is Map) l.map((k, v) => MapEntry('$k', v))];
    return OdooOrder(_withId(s)).withLines(rows);
  });
});

/// Odoo's language codes on our database (res.lang: ar_001, en_US).
enum QuoteLang { arabic, english }

/// The language of an Odoo `lang` code; null = not set / unknown.
QuoteLang? quoteLangOf(String? code) {
  if (code == null || code.isEmpty) return null;
  if (code.startsWith('ar')) return QuoteLang.arabic;
  if (code.startsWith('en')) return QuoteLang.english;
  return null;
}

/// The language Odoo prints a quotation for this contact in (its contact's
/// language, test database; `odooPartnerLang`). Read once a session.
final odooPartnerLangProvider = FutureProvider.family<QuoteLang?, int>((ref, partnerId) async {
  ref.keepAlive();
  final res = await FirebaseFunctions.instance.httpsCallable('odooPartnerLang').call<Object?>({'partnerId': partnerId});
  final d = res.data;
  return quoteLangOf(d is Map ? d['lang'] as String? : null);
});

// --- Stock on the quotation form (2026-12-16, user: warn when the item isn't
// in stock where the client is; an info icon shows every warehouse) -------

/// Odoo warehouse ids (erp_meta/products.warehouses).
const whRiyadh = 1, whJeddah = 7, whServiceCenter = 8, whDammam = 10;

/// Where a client's order is served from: Service Center company → its own
/// warehouse; Wood Panels → Dammam (Eastern), Jeddah (Western), else Riyadh.
/// Region from the client's main location, else its city name.
int quoteWarehouseFor({required int companyId, double? lat, double? lng, String city = ''}) {
  if (companyId == 4) return whServiceCenter;
  final region = lat != null && lng != null ? SaudiRegion.of(lat, lng) : _regionOfCity(city);
  return switch (region) {
    SaudiRegion.eastern => whDammam,
    SaudiRegion.western => whJeddah,
    _ => whRiyadh,
  };
}

SaudiRegion? _regionOfCity(String city) {
  final c = foldSearch(city);
  if (c.isEmpty) return null;
  bool any(List<String> names) => names.any((n) => c.contains(foldSearch(n)));
  if (any(['jeddah', 'jedda', 'jidda', 'جدة', 'makkah', 'mecca', 'مكة', 'madinah', 'medina', 'المدينة', 'taif', 'الطائف',
    'yanbu', 'ينبع', 'rabigh', 'رابغ', 'abha', 'ابها', 'khamis', 'خميس', 'jazan', 'jizan', 'جازان', 'najran', 'نجران', 'tabuk', 'تبوك'])) {
    return SaudiRegion.western;
  }
  if (any(['dammam', 'الدمام', 'khobar', 'الخبر', 'dhahran', 'الظهران', 'jubail', 'الجبيل', 'ahsa', 'الاحساء', 'hofuf', 'الهفوف',
    'qatif', 'القطيف', 'hafar', 'حفر الباطن', 'khafji', 'الخفجي', 'ras tanura', 'راس تنوره'])) {
    return SaudiRegion.eastern;
  }
  return SaudiRegion.central;
}

/// A product line asks for more than is free in the serving warehouse.
class QuoteStockShort {
  const QuoteStockShort({required this.free, required this.asked, required this.elsewhere});

  /// Free to use in the serving warehouse (on hand − reserved; can be < 0).
  final double free;

  /// Asked on the whole quotation (every line of this product).
  final double asked;

  /// Other warehouses of the same company with enough free, most first.
  final List<(int warehouseId, double free)> elsewhere;
}

/// null = enough, or not a stocked product (services, consumables).
QuoteStockShort? quoteStockShort({
  required ErpProduct product,
  required double asked,
  required int warehouseId,
  required List<ErpWarehouse> warehouses,
  required int companyId,
}) {
  if (!product.storable || asked <= 0) return null;
  final free = product.stock[warehouseId]?.free ?? 0;
  if (free + 0.0005 >= asked) return null;
  final others = [
    for (final w in warehouses)
      if (w.id != warehouseId && (w.company == null || w.company == companyId) && (product.stock[w.id]?.free ?? 0) + 0.0005 >= asked)
        (w.id, product.stock[w.id]!.free),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  return QuoteStockShort(free: free, asked: asked, elsewhere: others);
}

// --- Deliveries and invoices of test orders (2026-12-16, user: show the
// invoice and delivery notes on the quotation) ------------------------------

/// The test order's delivery orders (ids on the order doc, oldest first).
final erpTestOrderDeliveriesProvider = FutureProvider.family<List<ErpDelivery>, int>((ref, orderId) async {
  final ids = ref.watch(erpTestOrderProvider(orderId).select((v) => v.value?.deliveryIds.join(',') ?? ''));
  final docsAt = ref.watch(erpTestOrderProvider(orderId).select((v) => v.value?.docsAt));
  if (ids.isEmpty || docsAt == null) return const [];
  final snaps = await Future.wait([for (final id in ids.split(',')) _db.doc('erp_test_deliveries/$id').get()]);
  return [for (final s in snaps) if (s.exists && s.data()?['gone'] != true) ErpDelivery(_withId(s))];
});

/// The test order's invoices / credit notes.
final erpTestOrderInvoicesProvider = FutureProvider.family<List<ErpInvoice>, int>((ref, orderId) async {
  final ids = ref.watch(erpTestOrderProvider(orderId).select((v) => v.value?.invoiceIds.join(',') ?? ''));
  final docsAt = ref.watch(erpTestOrderProvider(orderId).select((v) => v.value?.docsAt));
  if (ids.isEmpty || docsAt == null) return const [];
  final snaps = await Future.wait([for (final id in ids.split(',')) _db.doc('erp_test_invoices/$id').get()]);
  return [for (final s in snaps) if (s.exists && s.data()?['gone'] != true) ErpInvoice(_withId(s))];
});

/// One test delivery with its moves.
final erpTestDeliveryProvider = StreamProvider.family<ErpDelivery?, int>((ref, id) {
  if (!erpCanRead(ref, 'erp_test_deliveries')) return Stream.value(null);
  return _db.doc('erp_test_deliveries/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final moves = await _db.doc('erp_test_delivery_moves/$id').get();
    return ErpDelivery(_withId(s)).withMoves(moves.data()?['moves'] as List? ?? const []);
  });
});

/// One test invoice with its lines.
final erpTestInvoiceProvider = StreamProvider.family<ErpInvoice?, int>((ref, id) {
  if (!erpCanRead(ref, 'erp_test_invoices')) return Stream.value(null);
  return _db.doc('erp_test_invoices/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final lines = await _db.doc('erp_test_invoice_lines/$id').get();
    return ErpInvoice(_withId(s)).withLines(lines.data()?['lines'] as List? ?? const []);
  });
});

/// Reads the order's deliveries / invoices from the test copy again
/// (`odooTestOrderDocs`; the server skips it when read in the last minute
/// unless [refresh]).
Future<void> refreshTestOrderDocs(int orderId, {bool refresh = false}) => FirebaseFunctions.instance
    .httpsCallable('odooTestOrderDocs', options: HttpsCallableOptions(timeout: const Duration(minutes: 2)))
    .call<Object?>({'orderId': orderId, 'refresh': refresh});

/// Odoo's PDF of a test delivery (delivery slip) or invoice: (file name,
/// bytes), or null when Odoo has none (a draft invoice).
Future<(String, Uint8List)?> fetchOdooTestDocPdf({required bool delivery, required int id}) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooTestDocPdf', options: HttpsCallableOptions(timeout: const Duration(minutes: 1)))
      .call<Object?>({'kind': delivery ? 'delivery' : 'invoice', 'id': id});
  final d = res.data is Map ? (res.data as Map).map((k, v) => MapEntry('$k', v)) : const <String, Object?>{};
  if (d['missing'] == true || d['base64'] is! String) return null;
  return ('${d['name'] ?? (delivery ? 'delivery.pdf' : 'invoice.pdf')}', base64Decode(d['base64'] as String));
}
