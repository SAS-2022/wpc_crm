import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/erp_access.dart';
import '../../../l10n/app_localizations.dart';
import '../erp_access_providers.dart';
import '../sales/erp_sales.dart' show ErpDelivery;
import 'erp_purchase.dart';
import 'erp_purchase_repository.dart' show erpReceiptsProvider;
import 'erp_receive.dart' show receivedTestReceiptsProvider;

// Landed costs written from WPC on the Odoo TEST copy (ERP phase 2,
// Purchasing, 2026-12-19, user: "we can build the landed cost now"). Odoo's
// own flow: a confirmed vendor bill with landed-cost lines (Customs,
// Forwarding & Clearance, Shipping / Freight, Fasah, Mawani, Other) →
// "Create landed cost" → the received transfers (the At Sea receipt of the
// shipment) → Odoo computes how the cost spreads over the products →
// Validate (the stock value goes up). Queue `odoo_commands` kinds landed.*,
// run by `odooCommandCreated`; read back into `erp_test_landed_costs` (+
// `erp_test_landed_values`, the costs before / after: costs switch). Server
// checks: functions/odooLanded.js. Tested in test/erp_landed_test.dart.

FirebaseFirestore get _db => FirebaseFirestore.instance;

/// Odoo's split methods, in Odoo's order.
const landedSplits = ['equal', 'by_quantity', 'by_current_cost_price', 'by_weight', 'by_volume'];

String landedSplitLabel(AppLocalizations l10n, String s) => switch (s) {
      'equal' => l10n.landedSplitEqual,
      'by_quantity' => l10n.landedSplitQty,
      'by_current_cost_price' => l10n.landedSplitCost,
      'by_weight' => l10n.landedSplitWeight,
      'by_volume' => l10n.landedSplitVolume,
      _ => s,
    };

String landedStateLabel(AppLocalizations l10n, String s) => switch (s) {
      'draft' => l10n.erpDraft,
      'done' => l10n.landedPosted,
      'cancel' => l10n.odooStateCancelled,
      _ => s,
    };

/// Confirmed bills (live mirror) with landed-cost lines and no landed cost
/// yet, newest first: Odoo's "Create Landed Costs" was never pressed.
List<ErpVendorBill> billsWaitingForLanded(Iterable<ErpVendorBill> bills) =>
    [for (final b in bills) if (!b.gone && b.waitsForLanded) b]..sort((a, b) => (b.day ?? DateTime(0)).compareTo(a.day ?? DateTime(0)));

/// The transfers a landed cost can go on: received receipts (not returns) of
/// [companyId], live mirror and test copy together (one id once), newest
/// first; those of the bill's orders ([poNames]) first.
List<ErpDelivery> landedReceiptOptions(Iterable<ErpDelivery> live, Iterable<ErpDelivery> test,
    {int? companyId, List<String> poNames = const []}) {
  final byId = <int, ErpDelivery>{};
  for (final r in [...test, ...live]) {
    if (r.gone || !r.isDone || r.isReturn) continue;
    if (companyId != null && r.companyId != null && r.companyId != companyId) continue;
    byId.putIfAbsent(r.id, () => r);
  }
  bool ofBill(ErpDelivery r) => poNames.any((p) => r.purchaseName.startsWith(p) || r.origin.contains(p));
  return byId.values.toList()
    ..sort((a, b) {
      final o = (ofBill(a) ? 0 : 1).compareTo(ofBill(b) ? 0 : 1);
      return o != 0 ? o : (b.doneAt ?? DateTime(0)).compareTo(a.doneAt ?? DateTime(0));
    });
}

/// What stops a landed cost from being saved.
enum LandedProblem { noReceipts, badAmount }

List<LandedProblem> landedProblems({required Set<int> receiptIds, List<double?> amounts = const []}) => [
      if (receiptIds.isEmpty) LandedProblem.noReceipts,
      if (amounts.any((a) => a == null || a < 0)) LandedProblem.badAmount,
    ];

/// Which buttons a test landed cost shows.
({bool edit, bool validate, bool cancel}) landedActions(ErpLandedCost c) =>
    (edit: c.isDraft && !c.gone, validate: c.isDraft && !c.gone && c.receiptIds.isNotEmpty, cancel: c.isDraft && !c.gone);

// --- Data -------------------------------------------------------------------------------

final _buyerProvider = Provider<bool>((ref) => ref.watch(erpAccessProvider).of(ErpArea.purchasing) == ErpLevel.all);

Map<String, Object?> _withId(DocumentSnapshot<Map<String, dynamic>> d) => {...?d.data(), 'id': int.tryParse(d.id) ?? 0};

/// Landed costs made from WPC on the test copy, newest first.
final testLandedCostsProvider = StreamProvider<List<ErpLandedCost>>((ref) {
  if (!ref.watch(_buyerProvider)) return Stream.value(const []);
  return _db.collection('erp_test_landed_costs').snapshots().map((s) => [
        for (final d in s.docs)
          if (d.data()['gone'] != true) ErpLandedCost(_withId(d)),
      ]..sort((a, b) => b.id.compareTo(a.id)));
});

final testLandedCostProvider = StreamProvider.family<ErpLandedCost?, int>((ref, id) {
  if (!ref.watch(_buyerProvider)) return Stream.value(null);
  return _db.doc('erp_test_landed_costs/$id').snapshots().map((s) => s.exists ? ErpLandedCost(_withId(s)) : null);
});

/// A product's stock value before / after a landed cost (product costs).
typedef LandedValue = ({double former, double finalValue});

/// Stock values of a test landed cost by product id; empty without the costs switch.
final testLandedValuesProvider = StreamProvider.family<Map<int, LandedValue>, int>((ref, id) {
  final a = ref.watch(erpAccessProvider);
  if (!(a.costs && a.of(ErpArea.purchasing) == ErpLevel.all)) return Stream.value(const {});
  return _db.doc('erp_test_landed_values/$id').snapshots().map((s) => {
        for (final r in (s.data()?['rows'] as List? ?? const []))
          if (r is Map && r['productId'] is num)
            (r['productId'] as num).toInt(): (former: (r['former'] as num? ?? 0).toDouble(), finalValue: (r['final'] as num? ?? 0).toDouble()),
      });
});

/// Received receipts a landed cost can go on (live mirror + test copy).
final landedReceiptsProvider = Provider<List<ErpDelivery>>((ref) => landedReceiptOptions(
      ref.watch(erpReceiptsProvider).value ?? const [],
      ref.watch(receivedTestReceiptsProvider).value ?? const [],
    ));
