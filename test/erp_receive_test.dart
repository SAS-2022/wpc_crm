import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/purchase/erp_receive.dart';
import 'package:wpc_crm/features/erp/sales/erp_sales.dart';

void main() {
  final moves = [
    ErpDeliveryMove({'id': 1, 'product': 'PVC 002', 'demand': 10, 'uom': 'm'}),
    ErpDeliveryMove({'id': 2, 'product': 'SW 062', 'demand': 5, 'uom': 'Sheet'}),
  ];

  test('receiveCheck: empty / short / over', () {
    expect(receiveCheck(moves, {}), (empty: true, short: true, over: false));
    expect(receiveCheck(moves, {1: 10, 2: 5}), (empty: false, short: false, over: false));
    expect(receiveCheck(moves, {1: 4, 2: 5}), (empty: false, short: true, over: false));
    expect(receiveCheck(moves, {1: 12, 2: 5}), (empty: false, short: false, over: true));
  });

  test('receiveLines: every move, blank = 0', () {
    expect(receiveLines(moves, {1: 3}), [
      {'moveId': 1, 'qty': 3.0},
      {'moveId': 2, 'qty': 0.0},
    ]);
  });

  test('sortReceipts: oldest planned first, undated last', () {
    final r = sortReceipts([
      erpReceiptOf({'id': 1, 'name': 'B', 'scheduled': '2026-12-20 09:00:00'}),
      erpReceiptOf({'id': 2, 'name': 'A'}),
      erpReceiptOf({'id': 3, 'name': 'C', 'scheduled': '2026-12-10 09:00:00'}),
    ]);
    expect(r.map((x) => x.id), [3, 1, 2]);
  });

  test('receiving access: the switch needs Stock all; warehouse supervisors by default', () {
    expect(ErpAccess.fromMap({'stock': 'all', 'receives': true}).canReceive, isTrue);
    expect(ErpAccess.fromMap({'receives': true}).canReceive, isFalse);
    expect(ErpAccess.roleDefault(UserRole.warehouseSupervisor).canReceive, isTrue);
    expect(ErpAccess.roleDefault(UserRole.logisticsManager).canReceive, isFalse);
    expect(ErpAccess.roleDefault(UserRole.gm).canReceive, isTrue);
    expect(seesReceiving(ErpAccess.fromMap({'purchasing': 'all'})), isTrue);
    expect(seesReceiving(ErpAccess.fromMap({'sales': 'all'})), isFalse);
    final a = ErpAccess.fromMap({'stock': 'all', 'receives': true});
    expect(ErpAccess.fromMap(a.toMap()), a);
  });

  test('returns: what can go back, problems', () {
    final got = [
      ErpDeliveryMove({'id': 1, 'product': 'PVC 002', 'demand': 2, 'done': 2, 'returned': 0.5, 'uom': 'm'}),
      ErpDeliveryMove({'id': 2, 'product': 'SW 062', 'demand': 1, 'done': 1, 'returned': 1, 'uom': 'Sheet'}),
    ];
    expect(returnLeft(got[0]), 1.5);
    expect(returnLeft(got[1]), 0);
    expect(returnProblems(got, {}, null, ''), ['qty', 'reason']);
    expect(returnProblems(got, {1: 2}, 'damaged', ''), ['tooMuch']);
    expect(returnProblems(got, {1: 1}, 'other', ' '), ['note']);
    expect(returnProblems(got, {1: 1.5}, 'damaged', ''), isEmpty);
    final done = erpReceiptOf({'id': 5, 'state': 'done'}).withMoves([
      {'id': 1, 'demand': 2, 'done': 2, 'returned': 2},
    ]);
    expect(canReturnSome(done), isFalse);
    expect(canReturnSome(erpReceiptOf({'id': 5, 'state': 'done'}).withMoves([{'id': 1, 'demand': 2, 'done': 2}])), isTrue);
    expect(canReturnSome(erpReceiptOf({'id': 6, 'state': 'done', 'isReturn': true}).withMoves([{'id': 1, 'demand': 2, 'done': 2}])), isFalse);
  });

  group('own warehouse', () {
    final whs = [
      ErpWarehouse({'id': 1, 'name': 'WH Riyadh', 'code': 'WHR'}),
      ErpWarehouse({'id': 8, 'name': 'Service Center - سرفس سنتر', 'code': 'WH SC'}),
    ];
    final riyadh = erpReceiptOf({'id': 1, 'name': 'WH/IN/1', 'warehouse': 'WH Riyadh'});
    final sc = erpReceiptOf({'id': 2, 'name': 'WH SC/IN/1', 'warehouse': 'Service Center - سرفس سنتر'});
    final unknown = erpReceiptOf({'id': 3, 'name': 'X/IN/1', 'warehouse': 'Mother Warehouse'});
    const recv = ErpAccess({ErpArea.stock: ErpLevel.all}, receives: true);

    test('warehouse id from the name', () {
      expect(warehouseIdOf(sc, whs), 8);
      expect(warehouseIdOf(unknown, whs), null);
    });

    test('no warehouses set = every warehouse', () {
      expect(receivesHere(recv, unknown, whs), true);
      expect(ofMyWarehouses(recv, [riyadh, sc, unknown], whs).length, 3);
    });

    test('only the listed warehouses', () {
      final mine = recv.withWarehouses([8]);
      expect(receivesHere(mine, sc, whs), true);
      expect(receivesHere(mine, riyadh, whs), false);
      expect(receivesHere(mine, unknown, whs), false);
      expect(ofMyWarehouses(mine, [riyadh, sc, unknown], whs).map((r) => r.id), [2]);
      // Without the switch nobody receives, whatever the warehouse.
      expect(receivesHere(const ErpAccess({ErpArea.stock: ErpLevel.all}).withWarehouses([8]), sc, whs), false);
    });

    test('saved and read back; merge: all wins, else both lists', () {
      final a = recv.withWarehouses([8, 1, 8]);
      expect(a.warehouses, [1, 8]);
      expect(ErpAccess.fromMap(a.toMap()), a);
      expect(ErpAccess.fromMap(a.toMap()).warehouses, [1, 8]);
      expect(a.merge(recv).warehouses, isEmpty);
      expect(recv.withWarehouses([1]).merge(recv.withWarehouses([10])).warehouses, [1, 10]);
      expect(a == recv, false);
    });
  });

  test('receipt photos from the mirror doc', () {
    final d = erpReceiptOf({
      'id': 5,
      'photos': [
        {'path': 'erp_receive_photos/u/1_a.jpg', 'name': 'a.jpg', 'contentType': 'image/jpeg', 'stage': 'received', 'odooId': 77, 'at': 1766000000000},
        {'path': 'erp_receive_photos/u/1_b.pdf', 'name': 'b.pdf', 'contentType': 'application/pdf', 'stage': 'added', 'odooId': null},
        'junk',
      ],
    });
    final p = receiptPhotos(d);
    expect(p.length, 2);
    expect(p[0].isImage && p[0].inOdoo, true);
    expect(p[1].isImage || p[1].inOdoo, false);
    expect(p[0].at, DateTime.fromMillisecondsSinceEpoch(1766000000000));
    expect(receiptPhotos(erpReceiptOf({'id': 6})), isEmpty);
  });

  test('receivableMoves leaves out cancelled and done lines (KSA/IN/00032)', () {
    final ms = [
      ErpDeliveryMove({'id': 1, 'product': 'SW 287', 'demand': 49, 'state': 'assigned'}),
      ErpDeliveryMove({'id': 2, 'product': 'PVC 046', 'demand': 0, 'state': 'cancel'}),
      ErpDeliveryMove({'id': 3, 'product': 'PVC 161', 'demand': 300, 'state': 'done'}),
      ErpDeliveryMove({'product': 'no id', 'demand': 1, 'state': 'assigned'}),
    ];
    expect(receivableMoves(ms).map((m) => m.id), [1]);
    expect(receiveLines(receivableMoves(ms), {1: 49}), [
      {'moveId': 1, 'qty': 49.0},
    ]);
  });
}
