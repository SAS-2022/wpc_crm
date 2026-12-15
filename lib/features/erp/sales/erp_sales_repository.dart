import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../erp_access_providers.dart';
import '../../odoo/odoo_client_data.dart';
import 'erp_sales.dart';
import 'sales_report.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;


Map<String, Object?> _withId(DocumentSnapshot<Map<String, dynamic>> d) => {...?d.data(), 'id': int.tryParse(d.id) ?? 0};

/// Every mirrored order / quotation header (~8,400; no lines).
final erpSaleOrdersProvider = StreamProvider<List<OdooOrder>>((ref) {
  // Within the person's Sales level (ERP access): own / team / all.
  final q = erpQuery(ref, 'erp_sale_orders');
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => [for (final d in s.docs) OdooOrder(_withId(d))]);
});

/// One order with its lines (two docs).
final erpSaleOrderProvider = StreamProvider.family<OdooOrder?, int>((ref, id) {
  if (!erpCanRead(ref, 'erp_sale_orders')) return Stream.value(null);
  return _db.doc('erp_sale_orders/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final lines = await _db.doc('erp_sale_lines/$id').get();
    final rows = [for (final l in (lines.data()?['lines'] as List? ?? const [])) if (l is Map) l.map((k, v) => MapEntry('$k', v))];
    return OdooOrder(_withId(s)).withLines(rows);
  });
});

/// Every mirrored outgoing delivery header (~8,400; no moves).
final erpDeliveriesProvider = StreamProvider<List<ErpDelivery>>((ref) {
  final q = erpQuery(ref, 'erp_deliveries');
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => [for (final d in s.docs) ErpDelivery(_withId(d))]);
});

/// One delivery with its moves.
final erpDeliveryProvider = StreamProvider.family<ErpDelivery?, int>((ref, id) {
  if (!erpCanRead(ref, 'erp_deliveries')) return Stream.value(null);
  return _db.doc('erp_deliveries/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final moves = await _db.doc('erp_delivery_moves/$id').get();
    return ErpDelivery(_withId(s)).withMoves(moves.data()?['moves'] as List? ?? const []);
  });
});

/// Deliveries of one order (order page tab).
final erpOrderDeliveriesProvider = StreamProvider.family<List<ErpDelivery>, int>((ref, saleId) {
  final q = erpQuery(ref, 'erp_deliveries', (q) => q.where('saleId', isEqualTo: saleId));
  if (q == null) return Stream.value(const []);
  return q.snapshots().map(
        (s) => [for (final d in s.docs) ErpDelivery(_withId(d))]..sort((a, b) => a.id.compareTo(b.id)),
      );
});

/// When orders / deliveries last changed in the mirror.
final erpSalesMetaProvider = StreamProvider<({DateTime? orders, DateTime? deliveries})>((ref) {
  if (!erpCanRead(ref, 'erp_meta')) return Stream.value((orders: null, deliveries: null));
  DateTime? at(Object? v) => v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;
  return _db.doc('erp_meta/sales').snapshots().map((s) => (orders: at(s.data()?['ordersAt']), deliveries: at(s.data()?['deliveriesAt'])));
});

/// Sales analysis line numbers per order (`erp_sale_report`, ~8,400 small docs),
/// read once when the report opens and kept for the session; Refresh invalidates.
final erpSalesReportRowsProvider = FutureProvider<Map<int, SalesReportRows>>((ref) async {
  ref.keepAlive();
  final q = erpQuery(ref, 'erp_sale_report');
  if (q == null) return const {};
  final snap = await q.get();
  return {for (final d in snap.docs) ?int.tryParse(d.id): SalesReportRows.fromMap(d.data())};
});
