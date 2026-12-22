import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/features/erp/erp_access_providers.dart';

// ERP access per person (step 8, 2026-12-15).
void main() {
  AppUser u(UserRole role, {List<UserRole> extra = const [], ErpAccess access = ErpAccess.none, String email = ''}) => AppUser(
        id: 'u', name: 'u', email: email, phone: '', role: role, kamId: null, active: true, extraRoles: extra, erpAccess: access,
      );

  test('stored map: unknown or not-allowed levels are none; round trip', () {
    final a = ErpAccess.fromMap({'sales': 'own', 'products': 'own', 'stock': 'all', 'purchasing': 'weird', 'costs': true});
    expect(a.of(ErpArea.sales), ErpLevel.own);
    expect(a.of(ErpArea.products), ErpLevel.none); // products has no "own"
    expect(a.of(ErpArea.stock), ErpLevel.all);
    expect(a.of(ErpArea.purchasing), ErpLevel.none);
    expect(a.costs, isTrue);
    expect(ErpAccess.fromMap(a.toMap()), a);
    expect(ErpAccess.fromMap(null).any, isFalse);
  });

  test('role defaults (plan section 5, costs only procurement / GM / SM); extra roles add up', () {
    final exec = ErpAccess.defaultsFor(u(UserRole.salesExec));
    expect([exec.of(ErpArea.products), exec.of(ErpArea.sales), exec.of(ErpArea.accounting), exec.of(ErpArea.purchasing)],
        [ErpLevel.all, ErpLevel.own, ErpLevel.own, ErpLevel.none]);
    expect(exec.costs, isFalse);
    expect(ErpAccess.defaultsFor(u(UserRole.kam)).of(ErpArea.sales), ErpLevel.team);
    expect(ErpAccess.defaultsFor(u(UserRole.gm)), ErpAccess.full);
    expect(ErpAccess.defaultsFor(u(UserRole.accounting)).costs, isFalse);
    expect(ErpAccess.defaultsFor(u(UserRole.procurement)).costs, isTrue);
    expect(ErpAccess.defaultsFor(u(UserRole.driver)).any, isFalse);
    final kamAcc = ErpAccess.defaultsFor(u(UserRole.kam, extra: [UserRole.accounting]));
    expect(kamAcc.of(ErpArea.sales), ErpLevel.all);
    expect(kamAcc.of(ErpArea.purchasing), ErpLevel.all);
  });

  test('erpAccessOf: saved levels; the developer everything; inactive nothing', () {
    final a = ErpAccess.none.withLevel(ErpArea.sales, ErpLevel.team);
    // Developer only for now (erpForEveryone false, 2026-12-20): saved levels wait.
    expect(erpAccessOf(u(UserRole.salesExec, access: a)), erpForEveryone ? a : ErpAccess.none);
    expect(erpAccessOf(u(UserRole.gm)), ErpAccess.full); // GM = developer (2026-12-21)
    expect(erpAccessOf(u(UserRole.salesManager, email: 'wissam.b@woodpanelsco.com')), ErpAccess.full);
  });

  test('pages: by area; deliveries via sales or stock; receipts via purchasing or stock; analytics = sales all', () {
    final me = u(UserRole.salesExec);
    final own = ErpAccess.none.withLevel(ErpArea.sales, ErpLevel.own);
    expect(erpAllowsLocation(me, own, '/erp/sales/orders'), isTrue);
    expect(erpAllowsLocation(me, own, '/erp/sales/deliveries/5'), isTrue);
    expect(erpAllowsLocation(me, own, '/odoo/analytics'), isFalse);
    expect(erpAllowsLocation(me, own, '/erp/accounting'), isFalse);
    expect(erpAllowsLocation(me, own, '/erp/access'), isFalse);
    expect(erpAllowsLocation(me, own, '/clients'), isNull);
    final stock = ErpAccess.none.withLevel(ErpArea.stock, ErpLevel.all);
    expect(erpAllowsLocation(me, stock, '/erp/sales/deliveries'), isTrue);
    expect(erpAllowsLocation(me, stock, '/erp/sales/orders'), isFalse);
    expect(erpAllowsLocation(me, stock, '/erp/purchase/receipts/3'), isTrue);
    expect(erpAllowsLocation(me, stock, '/erp/purchase/orders'), isFalse);
    expect(erpAllowsLocation(u(UserRole.gm), ErpAccess.none, '/erp/access'), isTrue);
    expect(erpAllowsLocation(u(UserRole.gm, email: 'wissam.b@woodpanelsco.com'), ErpAccess.none, '/erp/access'), isTrue);
  });

  test('collection levels used for the list queries', () {
    final a = ErpAccess.none.withLevel(ErpArea.sales, ErpLevel.own).withLevel(ErpArea.accounting, ErpLevel.team);
    expect(erpLevelFor(a, 'erp_sale_orders'), ErpLevel.own);
    expect(erpLevelFor(a, 'erp_deliveries'), ErpLevel.own);
    expect(erpLevelFor(a.withLevel(ErpArea.stock, ErpLevel.all), 'erp_deliveries'), ErpLevel.all);
    expect(erpLevelFor(a, 'erp_receivables'), ErpLevel.team);
    expect(erpLevelFor(a, 'erp_receipts'), ErpLevel.none);
    expect(erpLevelFor(a, 'erp_products'), ErpLevel.all);
  });
}
