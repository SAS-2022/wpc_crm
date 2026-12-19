import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/purchase/erp_at_sea.dart';
import 'package:wpc_crm/features/erp/sales/erp_sales.dart';

ErpDelivery r(int id, {String state = 'assigned', String type = 'At Sea - KSA', String wh = 'Saudi Warehouse', String loc = 'Vendors', String? eta}) =>
    ErpDelivery({'id': id, 'name': 'KSA/IN/$id', 'state': state, 'type': type, 'warehouse': wh, 'location': loc, 'scheduled': ?eta});

void main() {
  test('at sea = open At Sea receipts, earliest ETA first', () {
    final out = atSeaShipments([
      r(1, eta: '2026-12-20 10:00:00'),
      r(2, eta: '2026-08-20 10:00:00'),
      r(3, state: 'done', eta: '2026-01-01 10:00:00'),
      r(4, type: 'Receipts', wh: 'Service Center', loc: 'Vendors'),
      r(5, type: 'Receipts', eta: '2026-10-01 10:00:00'),
      r(6),
      r(7, state: 'cancel'),
    ]);
    expect(out.map((x) => x.id), [2, 5, 1, 6]);
  });

  test('days past the ETA', () {
    final today = DateTime(2026, 12, 19, 15);
    expect(etaPassedDays(r(1, eta: '2026-12-17 10:00:00'), today), 2);
    expect(etaPassedDays(r(1, eta: '2026-12-25 08:00:00'), today), 0);
    expect(etaPassedDays(r(1), today), 0);
  });

  test('products: Saudi Warehouse incoming only, most first', () {
    ErpProduct p(int id, Map<String, Object?> stock) => ErpProduct.fromMap('$id', {'odooId': id, 'name': 'P$id', 'stock': stock});
    final out = atSeaProducts([
      p(1, {'9': {'incoming': 50}}),
      p(2, {'1': {'incoming': 500}}),
      p(3, {'9': {'incoming': 900}, '1': {'onHand': 3}}),
      p(4, {'9': null}),
    ]);
    expect(out.map((x) => x.product.id), [3, 1]);
    expect(out.first.qty, 900);
  });
}
