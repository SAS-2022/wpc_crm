import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../erp_access_providers.dart';
import 'erp_product.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;

/// Products are readable with any ERP access (orders and the Sales Report
/// show product details); the Products workspace itself needs Products.
final _erpReaderProvider = Provider<bool>((ref) => ref.watch(erpAccessProvider).any);

/// Every mirrored product (~920, archived and gone ones included).
final erpProductsProvider = StreamProvider<List<ErpProduct>>((ref) {
  if (!ref.watch(_erpReaderProvider)) return Stream.value(const []);
  return _db.collection('erp_products').snapshots().map((s) => [for (final d in s.docs) ErpProduct.fromMap(d.id, d.data())]);
});

final erpProductsByIdProvider = Provider<Map<int, ErpProduct>>(
  (ref) => {for (final p in ref.watch(erpProductsProvider).value ?? const <ErpProduct>[]) p.id: p},
);

/// Warehouses, pricelists and the time of the last sync.
final erpProductsMetaProvider = StreamProvider<ErpProductsMeta>((ref) {
  if (!ref.watch(_erpReaderProvider)) return Stream.value(ErpProductsMeta.empty);
  return _db.doc('erp_meta/products').snapshots().map((s) => ErpProductsMeta(s.data() ?? const {}));
});

/// Cost / vendor (sensitive collection); null when not readable or missing.
final erpProductCostProvider = FutureProvider.family<ErpProductCost?, int>((ref, id) async {
  if (!ref.watch(erpAccessProvider).costs) return null;
  try {
    final s = await _db.doc('erp_product_costs/$id').get();
    return s.exists ? ErpProductCost(s.data()!) : null;
  } on FirebaseException {
    return null;
  }
});

/// Reads Odoo now instead of waiting for the next 15-minute run.
Future<Map<String, Object?>> erpSyncNow(String what) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('erpSyncNow', options: HttpsCallableOptions(timeout: const Duration(minutes: 5)))
      .call<Object?>({'what': what});
  final d = res.data;
  return d is Map ? d.map((k, v) => MapEntry('$k', v)) : const {};
}
