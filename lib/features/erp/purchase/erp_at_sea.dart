import '../products/erp_product.dart';
import '../sales/erp_sales.dart' show ErpDelivery;

// Stock at sea (2026-12-19, user: "we do record the at sea stock … in the
// incoming, and we have a warehouse called Saudi Warehouse … where the
// incoming stock is mainly recorded until it's moved to other warehouses").
// Odoo: Saudi Warehouse (KSA, id 9) receives in two steps — "At Sea - KSA"
// (Vendors → KSA/Input) when the shipment arrives, then "Stock - KSA" (Input
// → KSA/Stock). Odoo's own x_at_sea_qty fields are 0 everywhere, so at sea =
// the OPEN "At Sea" receipts (one per shipment, ETA = scheduled date) and per
// product the Saudi Warehouse's incoming quantity. Read only, from the mirror.
// Tested in test/erp_at_sea_test.dart.

/// Saudi Warehouse (KSA) in Odoo.
const saudiWarehouseId = 9;

/// An open receipt of a shipment still at sea.
bool isAtSea(ErpDelivery r) {
  if (r.gone || r.isDone || r.state == 'cancel' || r.isReturn) return false;
  if (r.type.toLowerCase().contains('at sea')) return true;
  return r.warehouse == 'Saudi Warehouse' && r.location == 'Vendors';
}

/// Shipments at sea, earliest ETA first (no ETA last).
List<ErpDelivery> atSeaShipments(Iterable<ErpDelivery> receipts) => [for (final r in receipts) if (isAtSea(r)) r]
  ..sort((a, b) => (a.scheduled ?? DateTime(9999)).compareTo(b.scheduled ?? DateTime(9999)));

/// Days past the ETA (0 = not yet).
int etaPassedDays(ErpDelivery r, DateTime today) {
  final s = r.scheduled;
  if (s == null) return 0;
  final d = DateTime(today.year, today.month, today.day).difference(DateTime(s.year, s.month, s.day)).inDays;
  return d > 0 ? d : 0;
}

/// A product with stock on the way to Saudi Warehouse.
typedef AtSeaProduct = ({ErpProduct product, double qty});

/// Products with incoming stock at Saudi Warehouse, most first.
List<AtSeaProduct> atSeaProducts(Iterable<ErpProduct> products) => [
      for (final p in products)
        if ((p.stock[saudiWarehouseId]?.incoming ?? 0) > 0.0005) (product: p, qty: p.stock[saudiWarehouseId]!.incoming),
    ]..sort((a, b) => b.qty.compareTo(a.qty));
