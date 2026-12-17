import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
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
}
