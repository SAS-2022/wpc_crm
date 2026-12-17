// Who a product's reserved stock is for, and the open quotations asking for
// it (2026-12-16, user: under "Reserved" on the stock pop-up). Read from the
// live Odoo by `odooProductDemand` when shown (functions/odooProductDemand.js).

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _s(Object? v) => v is String ? v : '';
double _n(Object? v) => v is num ? v.toDouble() : 0;
int? _i(Object? v) => v is num ? v.toInt() : null;
DateTime? _day(Object? v) => v is String && v.length >= 10 ? DateTime.tryParse(v.substring(0, 10)) : null;
List<Map<String, Object?>> _rows(Object? v) =>
    [for (final x in (v is List ? v : const [])) if (x is Map) x.map((k, v) => MapEntry('$k', v))];

/// One reserving stock move.
class ReservedFor {
  ReservedFor(Map<String, Object?> m)
      : warehouseId = _i(m['warehouseId']),
        warehouse = _s(m['warehouse']),
        kind = _s(m['kind']),
        ref = _s(m['ref']),
        customer = _s(m['customer']),
        saleId = _i(m['saleId']),
        saleName = _s(m['saleName']),
        day = _day(m['day']),
        qty = _n(m['qty']),
        demand = _n(m['demand']),
        uom = _s(m['uom']),
        partial = m['partial'] == true,
        hidden = m['hidden'] == true;

  final int? warehouseId, saleId;

  /// 'delivery' | 'transfer' | 'production'.
  final String kind;
  final String warehouse, ref, customer, saleName, uom;
  final DateTime? day;
  final double qty;

  /// What the delivery / transfer asks for (0 = not known, older answers).
  final double demand;

  /// Only part of the demand is reserved yet.
  final bool partial;

  /// An order outside the person's Sales level: no names.
  final bool hidden;
}

/// One open quotation with this product (all its lines of it summed).
class QuotedIn {
  QuotedIn(Map<String, Object?> m)
      : orderId = _i(m['orderId']) ?? 0,
        name = _s(m['name']),
        customer = _s(m['customer']),
        salesperson = _s(m['salesperson']),
        state = _s(m['state']),
        validity = _day(m['validity']),
        day = _day(m['day']),
        qty = _n(m['qty']),
        untaxed = _n(m['untaxed']),
        uom = _s(m['uom']),
        hidden = m['hidden'] == true;

  final int orderId;
  final String name, customer, salesperson, state, uom;
  final DateTime? validity, day;
  final double qty, untaxed;
  final bool hidden;
}

class ProductDemand {
  ProductDemand(Map<String, Object?> m)
      : reserved = [for (final r in _rows(m['reserved'])) ReservedFor(r)],
        quotations = [for (final q in _rows(m['quotations'])) QuotedIn(q)],
        at = _i(m['at']) == null ? null : DateTime.fromMillisecondsSinceEpoch(_i(m['at'])!);

  final List<ReservedFor> reserved;
  final List<QuotedIn> quotations;

  /// When it was read from Odoo.
  final DateTime? at;

  /// Reserved for customers only (deliveries; internal transfers and
  /// manufacturing left out — 2026-12-16, user).
  List<ReservedFor> get forClients => [for (final r in reserved) if (r.kind == 'delivery') r];

  /// Reserved rows of one warehouse (null = all).
  List<ReservedFor> reservedIn(int? warehouseId) =>
      warehouseId == null ? reserved : [for (final r in reserved) if (r.warehouseId == warehouseId) r];

  double get quotedQty => quotations.fold(0, (s, q) => s + q.qty);
}

/// Read when shown (autoDispose); the server keeps it 5 min.
final productDemandProvider = FutureProvider.autoDispose.family<ProductDemand, int>((ref, productId) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooProductDemand', options: HttpsCallableOptions(timeout: const Duration(minutes: 1)))
      .call<Object?>({'productId': productId});
  final d = res.data;
  return ProductDemand(d is Map ? d.map((k, v) => MapEntry('$k', v)) : const {});
});
