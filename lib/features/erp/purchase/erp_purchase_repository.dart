import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/erp_access.dart';
import '../erp_access_providers.dart';
import '../sales/erp_sales.dart';
import 'erp_purchase.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;

/// Purchasing is all or nothing (ERP access); receipts also for Stock.
final _readerProvider = Provider<bool>((ref) => ref.watch(erpAccessProvider).can(ErpArea.purchasing));
final _receiptsReaderProvider = Provider<bool>((ref) => ref.watch(erpAccessProvider).receipts);

Map<String, Object?> _withId(DocumentSnapshot<Map<String, dynamic>> d) => {...?d.data(), 'id': int.tryParse(d.id) ?? 0};

/// Every mirrored purchase order / RFQ header (~450; no lines).
final erpPurchaseOrdersProvider = StreamProvider<List<ErpPurchaseOrder>>((ref) {
  if (!ref.watch(_readerProvider)) return Stream.value(const []);
  return _db.collection('erp_purchase_orders').snapshots().map((s) => [for (final d in s.docs) ErpPurchaseOrder(_withId(d))]);
});

/// One purchase order with its lines.
final erpPurchaseOrderProvider = StreamProvider.family<ErpPurchaseOrder?, int>((ref, id) {
  if (!ref.watch(_readerProvider)) return Stream.value(null);
  return _db.doc('erp_purchase_orders/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final lines = await _db.doc('erp_purchase_lines/$id').get();
    return ErpPurchaseOrder(_withId(s)).withLines(lines.data()?['lines'] as List? ?? const []);
  });
});

/// Every incoming transfer (~600; no moves).
final erpReceiptsProvider = StreamProvider<List<ErpDelivery>>((ref) {
  if (!ref.watch(_receiptsReaderProvider)) return Stream.value(const []);
  return _db.collection('erp_receipts').snapshots().map((s) => [for (final d in s.docs) erpReceiptOf(_withId(d))]);
});

/// One receipt with its moves.
final erpReceiptProvider = StreamProvider.family<ErpDelivery?, int>((ref, id) {
  if (!ref.watch(_receiptsReaderProvider)) return Stream.value(null);
  return _db.doc('erp_receipts/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final moves = await _db.doc('erp_receipt_moves/$id').get();
    return erpReceiptOf(_withId(s)).withMoves(moves.data()?['moves'] as List? ?? const []);
  });
});

/// Every vendor bill / refund header (~1,150; no lines).
final erpVendorBillsProvider = StreamProvider<List<ErpVendorBill>>((ref) {
  if (!ref.watch(_readerProvider)) return Stream.value(const []);
  return _db.collection('erp_vendor_bills').snapshots().map((s) => [for (final d in s.docs) ErpVendorBill(_withId(d))]);
});

final erpVendorBillProvider = StreamProvider.family<ErpVendorBill?, int>((ref, id) {
  if (!ref.watch(_readerProvider)) return Stream.value(null);
  return _db.doc('erp_vendor_bills/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final lines = await _db.doc('erp_vendor_bill_lines/$id').get();
    return ErpVendorBill(_withId(s)).withLines(lines.data()?['lines'] as List? ?? const []);
  });
});

/// Every landed cost (~180).
final erpLandedCostsProvider = StreamProvider<List<ErpLandedCost>>((ref) {
  if (!ref.watch(_readerProvider)) return Stream.value(const []);
  return _db.collection('erp_landed_costs').snapshots().map((s) => [for (final d in s.docs) ErpLandedCost(_withId(d))]);
});

final erpPurchaseMetaProvider = StreamProvider<({DateTime? orders, DateTime? receipts, DateTime? bills, DateTime? landed})>((ref) {
  if (!ref.watch(_receiptsReaderProvider)) return Stream.value((orders: null, receipts: null, bills: null, landed: null));
  DateTime? at(Object? v) => v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;
  return _db.doc('erp_meta/purchase').snapshots().map((s) {
    final d = s.data();
    return (orders: at(d?['ordersAt']), receipts: at(d?['receiptsAt']), bills: at(d?['billsAt']), landed: at(d?['landedAt']));
  });
});

/// Odoo's PDF of a purchase order (null = never sent from Odoo, no link yet).
Future<(String, Uint8List)?> fetchOdooPurchasePdf(int orderId) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooPurchasePdf', options: HttpsCallableOptions(timeout: const Duration(minutes: 1)))
      .call<Object?>({'orderId': orderId});
  final d = res.data is Map ? (res.data as Map).map((k, v) => MapEntry('$k', v)) : const <String, Object?>{};
  if (d['missing'] == true || d['base64'] is! String) return null;
  return ('${d['name'] ?? 'purchase.pdf'}', base64Decode(d['base64'] as String));
}

/// A file attached in Odoo: (name, type, bytes), or null when it is over the size limit.
Future<(String, String, Uint8List)?> fetchOdooAttachment(int id) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooAttachment', options: HttpsCallableOptions(timeout: const Duration(minutes: 2)))
      .call<Object?>({'id': id});
  final d = res.data is Map ? (res.data as Map).map((k, v) => MapEntry('$k', v)) : const <String, Object?>{};
  if (d['tooBig'] == true || d['base64'] is! String) return null;
  return ('${d['name'] ?? 'file'}', '${d['type'] ?? 'application/octet-stream'}', base64Decode(d['base64'] as String));
}
