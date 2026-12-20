import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_user.dart';
import '../../core/erp_access.dart';
import '../../core/providers.dart';
import 'purchase/erp_receive.dart' show seesReceiving;

// ERP access in the app (step 8, 2026-12-15): what the signed-in person may
// see, and list queries limited to their level so the security rules
// (firestore.rules `erpSees`) accept them: own = `ownerIds` contains me,
// team = `teamIds` contains me, all = everything.

/// The signed-in person's ERP access (developer: everything).
final erpAccessProvider = Provider<ErpAccess>((ref) => erpAccessOf(ref.watch(currentUserProvider).value));

final _myUidProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider.select((u) => u.value?.active == true ? u.value!.id : null)),
);

/// [q] limited to [level] (null = none: read nothing).
Query<Map<String, dynamic>>? scopedQuery(Query<Map<String, dynamic>> q, ErpLevel level, String? uid) {
  if (uid == null) return null;
  return switch (level) {
    ErpLevel.none => null,
    ErpLevel.own => q.where('ownerIds', arrayContains: uid),
    ErpLevel.team => q.where('teamIds', arrayContains: uid),
    ErpLevel.all => q,
  };
}

/// Level for a collection: sales / accounting docs by the area's level,
/// deliveries by Sales unless Stock gives all.
ErpLevel erpLevelFor(ErpAccess a, String collection) => switch (collection) {
      'erp_sale_orders' || 'erp_sale_report' || 'erp_test_sale_orders' || 'erp_test_deliveries' || 'erp_test_invoices' =>
        a.of(ErpArea.sales),
      'erp_deliveries' => a.can(ErpArea.stock) ? ErpLevel.all : a.of(ErpArea.sales),
      'erp_invoices' || 'erp_payments' || 'erp_receivables' => a.of(ErpArea.accounting),
      'erp_receipts' => a.receipts ? ErpLevel.all : ErpLevel.none,
      'erp_purchase_orders' || 'erp_vendor_bills' || 'erp_landed_costs' => a.of(ErpArea.purchasing),
      'erp_products' || 'erp_meta' => a.any ? ErpLevel.all : ErpLevel.none,
      _ => ErpLevel.none,
    };

/// The collection (optionally narrowed by [build]) within the person's level.
Query<Map<String, dynamic>>? erpQuery(Ref ref, String collection,
    [Query<Map<String, dynamic>> Function(Query<Map<String, dynamic>> q)? build]) {
  final level = erpLevelFor(ref.watch(erpAccessProvider), collection);
  Query<Map<String, dynamic>> q = FirebaseFirestore.instance.collection(collection);
  if (build != null) q = build(q);
  return scopedQuery(q, level, ref.watch(_myUidProvider));
}

/// Whether the person may open a single doc of [collection] at all (a doc
/// outside their own / team is refused by the rules; pages show the error).
bool erpCanRead(Ref ref, String collection) => erpLevelFor(ref.watch(erpAccessProvider), collection) != ErpLevel.none;

/// Settings → ERP access: the sales manager / GM (and the developer).
bool canSetErpAccess(AppUser? me) =>
    me != null && me.active && (isDeveloper(me) || (erpForEveryone && me.can.isAdmin));

/// Which ERP page [location] is and whether [a] / [me] may open it; null =
/// not an ERP page. Same areas as the workspaces in app_shell.dart.
bool? erpAllowsLocation(AppUser me, ErpAccess a, String loc) {
  bool under(String p) => loc == p || loc.startsWith('$p/');
  if (under('/erp/access') || under('/erp/odoo-users')) return canSetErpAccess(me);
  if (under('/erp/products') || under('/erp/decors')) return a.can(ErpArea.products);
  if (under('/erp/sales/deliveries')) return a.deliveries;
  if (loc == '/erp/sales/test/new' || (under('/erp/sales/test') && loc.endsWith('/edit'))) return a.canQuote;
  if (under('/erp/sales')) return a.can(ErpArea.sales);
  if (under('/erp/accounting/to-invoice')) return a.can(ErpArea.accounting) && a.can(ErpArea.sales);
  if (under('/erp/accounting')) return a.can(ErpArea.accounting) || (loc.contains('statements') && a.can(ErpArea.purchasing));
  if (under('/erp/purchase/receive')) return seesReceiving(a);
  // Landed costs / vendor payments (2026-12-19): their own switches.
  if (loc == '/erp/purchase/test/landed/new' || (under('/erp/purchase/test/landed') && loc.endsWith('/edit'))) return a.canLand;
  if (loc == '/erp/purchase/test/payments/new') return a.canPayVendors;
  // Stock at sea (2026-12-19): buyers and the warehouse.
  if (under('/erp/purchase/at-sea')) return a.receipts || a.can(ErpArea.purchasing);
  // Vendor bills (2026-12-18): their own switch; vendors go with purchase orders.
  if (loc == '/erp/purchase/test/bills/new' || (under('/erp/purchase/test/bills') && loc.endsWith('/edit'))) return a.canBill;
  if (loc == '/erp/purchase/test/new' || loc == '/erp/purchase/test/vendors/new' || (under('/erp/purchase/test') && loc.endsWith('/edit'))) return a.canPurchase;
  if (under('/erp/purchase/test') || under('/erp/purchase/reorder')) return a.of(ErpArea.purchasing) == ErpLevel.all;
  if (under('/erp/purchase/receipts')) return a.receipts;
  if (under('/erp/purchase')) return a.can(ErpArea.purchasing);
  if (loc == '/odoo/analytics') return a.salesAll;
  if (under('/erp')) return isDeveloper(me);
  return null;
}
