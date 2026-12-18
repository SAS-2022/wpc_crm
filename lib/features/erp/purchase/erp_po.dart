import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/erp_access.dart';
import '../../../core/saving.dart';
import '../erp_access_providers.dart';
import '../products/erp_product.dart';
import '../products/erp_products_repository.dart';
import '../sales/erp_quotes.dart' show QuoteLine;
import '../sales/erp_sales.dart' show ErpDelivery;
import 'erp_bills.dart';
import 'erp_purchase.dart';
import 'erp_purchase_repository.dart';
import 'erp_reorder.dart';

// RFQs / purchase orders from WPC (ERP phase 2, Purchasing, 2026-12-17): the
// same command queue as quotations (`odoo_commands`, kinds po.* and
// minmax.apply), run by `odooCommandCreated` on the Odoo TEST copy; RFQs are
// read back into `erp_test_purchase_orders` / `erp_test_purchase_lines`.
// Server checks: functions/odooPurchases.js. Pure parts tested in
// test/erp_reorder_test.dart.

FirebaseFirestore get _db => FirebaseFirestore.instance;

/// The form's problems before sending; same rules as odooPurchases.js.
enum PoProblem { noVendor, noCompany, noLines, badQty, badPrice, badDiscount, emptyText }

List<PoProblem> poProblems({required int? vendorId, required int? companyId, required List<QuoteLine> lines}) {
  final products = [for (final l in lines) if (l.isProduct) l];
  return [
    if (vendorId == null || vendorId <= 0) PoProblem.noVendor,
    if (companyId != 1 && companyId != 4) PoProblem.noCompany,
    if (products.isEmpty) PoProblem.noLines,
    if (products.any((l) => !(l.qty > 0))) PoProblem.badQty,
    if (products.any((l) => l.price != null && l.price! < 0)) PoProblem.badPrice,
    if (products.any((l) => l.discount != null && (l.discount! < 0 || l.discount! > 100))) PoProblem.badDiscount,
    if (lines.any((l) => !l.isProduct && l.text.trim().isEmpty)) PoProblem.emptyText,
  ];
}

/// What may be done with a test RFQ / PO now (Odoo purchase.order state).
({bool edit, bool confirm, bool cancel, bool toDraft}) poActions(String state) => (
      edit: state == 'draft' || state == 'sent',
      confirm: state == 'draft' || state == 'sent',
      cancel: const ['draft', 'sent', 'to approve', 'purchase'].contains(state),
      toDraft: state == 'cancel',
    );

/// A vendor to pick on the RFQ form.
class PoVendor {
  const PoVendor(this.id, this.name);
  final int id;
  final String name;
}

/// Vendors: those of past purchase orders + those with vendor prices + those
/// added from WPC on the test copy ([added], 2026-12-18), by name.
List<PoVendor> poVendors(List<ErpPurchaseOrder> orders, Iterable<ErpReorder> reorder, {Iterable<PoVendor> added = const []}) {
  final names = <int, String>{for (final v in added) v.id: v.name};
  for (final o in orders) {
    final id = o.vendorId;
    if (id != null && o.vendor.isNotEmpty) names.putIfAbsent(id, () => o.vendor);
  }
  for (final r in reorder) {
    for (final v in r.vendors) {
      if (v.id != null && v.name.isNotEmpty) names.putIfAbsent(v.id!, () => v.name);
    }
  }
  return [for (final e in names.entries) PoVendor(e.key, e.value)]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}

/// The vendor's price for a product (Odoo vendor price list), if any.
VendorPrice? vendorPriceFor(ErpReorder? data, int? vendorId) =>
    data == null || vendorId == null ? null : data.vendors.where((v) => v.id == vendorId).firstOrNull;

/// An RFQ started from the Min / max page: vendor + products to order.
class RfqDraft {
  const RfqDraft({this.vendorId, this.lines = const []});
  final int? vendorId;
  final List<({int productId, double qty})> lines;
}

/// Most common main vendor of [rows] (the RFQ's suggested vendor).
int? commonVendor(Iterable<ReorderRow> rows) {
  final count = <int, int>{};
  for (final r in rows) {
    final id = r.data.mainVendor?.id;
    if (id != null) count[id] = (count[id] ?? 0) + 1;
  }
  if (count.isEmpty) return null;
  return (count.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
}

// --- Data -------------------------------------------------------------------------

final _buyerProvider = Provider<bool>((ref) => ref.watch(erpAccessProvider).of(ErpArea.purchasing) == ErpLevel.all);

/// Min / max planning data per product (erp_reorder).
final erpReorderProvider = StreamProvider<Map<int, ErpReorder>>((ref) {
  if (!ref.watch(_buyerProvider)) return Stream.value(const {});
  return _db.collection('erp_reorder').snapshots().map((s) => {
        for (final d in s.docs)
          if (d.data()['gone'] != true) ErpReorder(d.data()).productId: ErpReorder(d.data()),
      });
});

/// When the planning data was last read from Odoo.
final erpReorderMetaProvider = StreamProvider<DateTime?>((ref) {
  if (!ref.watch(_buyerProvider)) return Stream.value(null);
  return _db.doc('erp_meta/reorder').snapshots().map((s) {
    final at = s.data()?['at'];
    return at is num ? DateTime.fromMillisecondsSinceEpoch(at.toInt()) : null;
  });
});

final reorderSettingsProvider = StreamProvider<ReorderSettings>((ref) =>
    _db.doc('settings/reorder').snapshots().map((s) => ReorderSettings.fromMap(s.data())));

Future<void> saveReorderSettings(ReorderSettings s) => saving(() => _db.doc('settings/reorder').set(s.toMap()));

/// Min / max last applied on the TEST database (erp_meta/reorderTest).
final reorderTestAppliedProvider = StreamProvider<Map<int, MinMax>>((ref) {
  if (!ref.watch(_buyerProvider)) return Stream.value(const {});
  return _db.doc('erp_meta/reorderTest').snapshots().map((s) {
    final applied = s.data()?['applied'];
    if (applied is! Map) return const {};
    return {
      for (final e in applied.entries)
        if (int.tryParse('${e.key}') case final id? when e.value is Map)
          id: MinMax(((e.value as Map)['min'] as num?)?.toDouble() ?? 0, ((e.value as Map)['max'] as num?)?.toDouble() ?? 0),
    };
  });
});

/// RFQs / POs written from WPC (test database), newest first.
final erpTestPurchaseOrdersProvider = StreamProvider<List<ErpPurchaseOrder>>((ref) {
  if (!ref.watch(_buyerProvider)) return Stream.value(const []);
  return _db.collection('erp_test_purchase_orders').snapshots().map((s) {
    final list = [for (final d in s.docs) ErpPurchaseOrder(d.data())];
    return list..sort((a, b) => b.id.compareTo(a.id));
  });
});

/// One test RFQ / PO with its lines.
final erpTestPurchaseOrderProvider = StreamProvider.family<ErpPurchaseOrder?, int>((ref, id) {
  if (!ref.watch(_buyerProvider)) return Stream.value(null);
  final lines = _db.doc('erp_test_purchase_lines/$id');
  return _db.doc('erp_test_purchase_orders/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final l = await lines.get();
    return ErpPurchaseOrder(s.data()!).withLines((l.data()?['lines'] as List?) ?? const []);
  });
});

Map<String, Object?> _withId(DocumentSnapshot<Map<String, dynamic>> d) => {...?d.data(), 'id': int.tryParse(d.id) ?? 0};

/// A test RFQ / PO's receipts (read from the test copy).
final erpTestPoReceiptsProvider = FutureProvider.family<List<ErpDelivery>, int>((ref, orderId) async {
  if (!ref.watch(_buyerProvider)) return const [];
  final ids = ref.watch(erpTestPurchaseOrderProvider(orderId).select((v) => v.value?.readReceiptIds.join(',') ?? ''));
  ref.watch(erpTestPurchaseOrderProvider(orderId).select((v) => v.value?.docsAt));
  if (ids.isEmpty) return const [];
  final snaps = await Future.wait([for (final id in ids.split(',')) _db.doc('erp_test_receipts/$id').get()]);
  return [for (final s in snaps) if (s.exists && s.data()?['gone'] != true) erpReceiptOf(_withId(s))];
});

/// A test RFQ / PO's vendor bills / refunds (read from the test copy).
final erpTestPoBillsProvider = FutureProvider.family<List<ErpVendorBill>, int>((ref, orderId) async {
  if (!ref.watch(_buyerProvider)) return const [];
  final ids = ref.watch(erpTestPurchaseOrderProvider(orderId).select((v) => v.value?.readBillIds.join(',') ?? ''));
  ref.watch(erpTestPurchaseOrderProvider(orderId).select((v) => v.value?.docsAt));
  if (ids.isEmpty) return const [];
  final snaps = await Future.wait([for (final id in ids.split(',')) _db.doc('erp_test_vendor_bills/$id').get()]);
  return [for (final s in snaps) if (s.exists && s.data()?['gone'] != true) ErpVendorBill(_withId(s))];
});

/// One test receipt with its moves.
final erpTestReceiptProvider = StreamProvider.family<ErpDelivery?, int>((ref, id) {
  if (!ref.watch(_buyerProvider)) return Stream.value(null);
  return _db.doc('erp_test_receipts/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final moves = await _db.doc('erp_test_receipt_moves/$id').get();
    return erpReceiptOf(_withId(s)).withMoves(moves.data()?['moves'] as List? ?? const []);
  });
});

/// One test vendor bill with its lines.
final erpTestVendorBillProvider = StreamProvider.family<ErpVendorBill?, int>((ref, id) {
  if (!ref.watch(_buyerProvider)) return Stream.value(null);
  return _db.doc('erp_test_vendor_bills/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final lines = await _db.doc('erp_test_vendor_bill_lines/$id').get();
    return ErpVendorBill(_withId(s)).withLines(lines.data()?['lines'] as List? ?? const []);
  });
});

/// Reads a test RFQ / PO's receipts and bills from the test copy again
/// (`odooTestPurchaseDocs`; skipped when read in the last minute unless [refresh]).
Future<void> refreshTestPurchaseDocs(int orderId, {bool refresh = false}) => FirebaseFunctions.instance
    .httpsCallable('odooTestPurchaseDocs', options: HttpsCallableOptions(timeout: const Duration(minutes: 2)))
    .call<Object?>({'orderId': orderId, 'refresh': refresh});

/// The rows of the Min / max page (and the info on RFQ lines).
final reorderRowsProvider = Provider<Map<int, ReorderRow>>((ref) {
  final products = ref.watch(erpProductsProvider).value ?? const <ErpProduct>[];
  final data = ref.watch(erpReorderProvider).value ?? const {};
  final settings = ref.watch(reorderSettingsProvider).value ?? const ReorderSettings();
  final applied = ref.watch(reorderTestAppliedProvider).value ?? const {};
  final tests = testOpenLines(ref.watch(erpTestPurchaseOrdersProvider).value ?? const []);
  final now = DateTime.now();
  final rows = reorderRows(
    products: products,
    data: data,
    settings: settings,
    today: DateTime(now.year, now.month, now.day),
    testApplied: applied,
    testOrders: tests,
  );
  return {for (final r in rows) r.product.id: r};
});

/// Vendors for the RFQ form.
final poVendorsProvider = Provider<List<PoVendor>>((ref) => poVendors(
      ref.watch(erpPurchaseOrdersProvider).value ?? const [],
      (ref.watch(erpReorderProvider).value ?? const {}).values,
      added: [for (final v in ref.watch(testVendorsProvider).value ?? const <TestVendor>[]) PoVendor(v.id, v.name)],
    ));

/// The currency of the vendor's newest purchase order; null = none yet.
String? vendorCurrency(List<ErpPurchaseOrder> orders, int? vendorId) {
  if (vendorId == null) return null;
  ErpPurchaseOrder? best;
  for (final o in orders) {
    if (o.vendorId != vendorId || o.currency.isEmpty) continue;
    if (best == null || (o.day ?? DateTime(0)).isAfter(best.day ?? DateTime(0))) best = o;
  }
  return best?.currency;
}

/// An RFQ prepared on the Min / max page, taken (once) by the next new RFQ form.
RfqDraft? pendingRfqDraft;

/// Odoo's PDF of a test RFQ / PO: (file name, bytes), null = no link.
Future<(String, Uint8List)?> fetchOdooTestPurchasePdf(int orderId) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooTestPurchasePdf', options: HttpsCallableOptions(timeout: const Duration(minutes: 1)))
      .call<Object?>({'orderId': orderId});
  final d = res.data is Map ? (res.data as Map).map((k, v) => MapEntry('$k', v)) : const <String, Object?>{};
  if (d['missing'] == true || d['base64'] is! String) return null;
  return ('${d['name'] ?? 'rfq.pdf'}', base64Decode(d['base64'] as String));
}
