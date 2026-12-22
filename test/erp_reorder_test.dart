import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/purchase/erp_po.dart';
import 'package:wpc_crm/features/erp/purchase/erp_purchase.dart';
import 'package:wpc_crm/features/erp/purchase/erp_reorder.dart';
import 'package:wpc_crm/features/erp/sales/erp_quotes.dart' show QuoteLine;

ErpProduct product(int id, {double free = 0, String uom = 'Pnl'}) => ErpProduct.fromMap('$id', {
      'odooId': id,
      'name': 'SW 040 Kumsal MFC 280*210*18',
      'displayName': '[040] SW 040 Kumsal MFC 280*210*18',
      'uom': uom,
      'purchaseOk': true,
      'storable': true,
      'onHand': free,
      'free': free,
    });

void main() {
  final today = DateTime(2026, 12, 17);

  test('averageMonthly: the full months before this one', () {
    final sold = {'2026-12': 500.0, '2026-11': 60.0, '2026-10': 30.0, '2025-12': 30.0, '2025-11': 999.0};
    // 12 months = Dec 2025 … Nov 2026 (December 2026 is not over).
    expect(averageMonthly(sold, today, 12), (60 + 30 + 30) / 12);
    expect(averageMonthly(sold, today, 2), 45);
    expect(averageMonthly(const {}, today, 12), 0);
  });

  test('roundUpTo: order multiple, whole units without one', () {
    expect(roundUpTo(287.5, 50), 300);
    expect(roundUpTo(300, 50), 300);
    expect(roundUpTo(12.2, 0), 13);
    expect(roundUpTo(0, 50), 0);
  });

  test('suggestMinMax: min = cover months, max = min + lead time', () {
    const s = ReorderSettings(coverMonths: 3, leadDays: 60);
    expect(suggestMinMax(average: 96, settings: s, leadDays: 60), const MinMax(288, 480));
    expect(suggestMinMax(average: 96, settings: s, leadDays: 60, multiple: 50), const MinMax(300, 500));
    expect(suggestMinMax(average: 0, settings: s, leadDays: 60), const MinMax(0, 0));
  });

  test('ReorderSettings: defaults, limits and per-vendor lead time', () {
    final s = ReorderSettings.fromMap({'salesMonths': 40, 'coverMonths': 2.5, 'leadDays': 90, 'warehouseId': 1, 'vendorLeadDays': {'2427': 75, 'x': 3}});
    expect(s.salesMonths, 12); // out of range → default
    expect(s.coverMonths, 2.5);
    expect(s.leadDaysFor(2427), 75);
    expect(s.leadDaysFor(5), 90);
    expect(s.leadDaysFor(null), 90);
    expect(ReorderSettings.fromMap(s.toMap()).vendorLeadDays, {2427: 75});
    expect(ReorderSettings.fromMap(null).coverMonths, 3);
  });

  ErpReorder data({Map<String, double> sold = const {}, List<Map<String, Object?>> onOrder = const [], double? ruleMin, double? ruleMax}) =>
      ErpReorder({
        'productId': 1419,
        'sold': sold,
        'rules': [
          if (ruleMin != null) {'id': 5, 'warehouseId': 9, 'warehouse': 'Saudi Warehouse', 'min': ruleMin, 'max': ruleMax, 'multiple': 50},
          {'id': 6, 'warehouseId': 8, 'min': 0, 'max': 0, 'multiple': 0},
        ],
        'onOrder': onOrder,
        'quotes': {'orders': 2, 'customers': 1, 'qty': 22},
        'vendors': [
          {'id': 2427, 'name': 'Starwood', 'price': 26.6, 'currency': 'EUR'},
        ],
      });

  // 100 a month over Dec 2025 … Nov 2026.
  final sold = {for (var m = 0; m < 12; m++) '${DateTime(2025, 12 + m).year}-${DateTime(2025, 12 + m).month.toString().padLeft(2, '0')}': 100.0};

  test('ReorderRow: position, below min, to order up to max, differs from Odoo', () {
    final row = ReorderRow(
      product: product(1419, free: 150),
      data: data(sold: sold, ruleMin: 500, ruleMax: 600, onOrder: [
        {'orderId': 1, 'name': 'P1', 'state': 'purchase', 'qty': 100, 'received': 40},
        {'orderId': 2, 'name': 'P2', 'state': 'draft', 'qty': 200},
      ]),
      settings: const ReorderSettings(leadDays: 60, vendorLeadDays: {2427: 90}),
      today: today,
    );
    expect(row.average, 100);
    expect(row.leadDays, 90); // main vendor's lead time
    expect(row.suggested, const MinMax(300, 600)); // 3 months; + 90 days; multiple 50
    expect(row.odoo, const MinMax(500, 600));
    expect(row.differsFromOdoo, isTrue);
    expect(row.onOrder, 60); // confirmed, not received
    expect(row.onRfq, 200); // RFQ, not counted in the position
    expect(row.position, 210);
    expect(row.belowMin, isTrue);
    expect(row.toOrder, 400); // 600 − 210 = 390 → multiple of 50
    expect(row.monthsOfStock, 1.5);
  });

  test('ReorderRow: no sales = no suggestion, nothing to order', () {
    final row = ReorderRow(product: product(1419, free: 0), data: data(), settings: const ReorderSettings(), today: today);
    expect(row.hasSales, isFalse);
    expect(row.belowMin, isFalse);
    expect(row.toOrder, 0);
    expect(row.differsFromOdoo, isFalse);
    expect(row.monthsOfStock, isNull);
  });

  test('only live Odoo orders are counted: test-database RFQs never (2026-12-21)', () {
    final rows = reorderRows(
      products: [product(1419), product(2)],
      data: {1419: data(sold: sold)},
      settings: const ReorderSettings(),
      today: today,
    );
    expect(rows.map((r) => r.product.id), [1419]);
    expect(rows.single.onRfq, 0);
    expect(rows.single.openLines, isEmpty);
  });

  test('poProblems, poActions, vendors, common vendor', () {
    expect(poProblems(vendorId: null, companyId: 1, lines: const [QuoteLine(productId: 1, qty: 1)]), [PoProblem.noVendor]);
    expect(poProblems(vendorId: 3, companyId: 2, lines: const []), [PoProblem.noCompany, PoProblem.noLines]);
    expect(poProblems(vendorId: 3, companyId: 1, lines: const [QuoteLine(productId: 1, qty: 0)]), [PoProblem.badQty]);
    expect(poActions('purchase').edit, isFalse);
    expect(poActions('purchase').cancel, isTrue);
    expect(poActions('cancel').toDraft, isTrue);
    final vendors = poVendors(
      [ErpPurchaseOrder({'id': 1, 'vendorId': 3, 'vendor': 'Zeta'})],
      [data()],
    );
    expect(vendors.map((v) => v.name), ['Starwood', 'Zeta']);
    expect(vendorPriceFor(data(), 2427)?.price, 26.6);
    expect(vendorPriceFor(data(), 1), isNull);
    final row = ReorderRow(product: product(1419), data: data(sold: sold), settings: const ReorderSettings(), today: today);
    expect(commonVendor([row, row]), 2427);
  });

  test('ERP access: "Purchase orders" needs Purchasing all; role defaults', () {
    final a = ErpAccess.fromMap({'purchasing': 'all', 'purchases': true});
    expect(a.canPurchase, isTrue);
    expect(ErpAccess.fromMap({'purchases': true}).canPurchase, isFalse);
    expect(ErpAccess.roleDefault(UserRole.procurement).purchases, isTrue);
    expect(ErpAccess.roleDefault(UserRole.accounting).purchases, isFalse);
    expect(ErpAccess.roleDefault(UserRole.gm).canPurchase, isTrue);
    expect(ErpAccess.fromMap(a.toMap()), a);
  });

  test('RFQ price: last price paid to the vendor, else their price list, else the newest paid, else Odoo', () {
    final d = ErpReorder({
      'productId': 827,
      'vendors': [
        {'id': 2427, 'name': 'Starwood', 'price': 26.65, 'currency': 'EUR'},
        {'id': 9, 'name': 'Listed only', 'price': 120, 'currency': 'SAR'},
      ],
      'lastBuys': [
        {'vendorId': 1, 'vendor': 'Wood Panels Co', 'price': 230, 'currency': 'SAR', 'order': 'P00620 (S12850)', 'day': '2026-12-02', 'qty': 91, 'uom': 'Pnl'},
        {'vendorId': 2427, 'vendor': 'Starwood', 'price': 23.99, 'currency': 'EUR', 'order': 'P00618 (STW 8*40)', 'day': '2026-11-29', 'qty': 1056, 'uom': 'Pnl'},
      ],
    });
    expect(d.lastBuys.first.order, 'P00620');
    expect(suggestedPoPrice(d, 2427)?.price, 23.99);
    expect(suggestedPoPrice(d, 2427)?.last?.order, 'P00618');
    expect(suggestedPoPrice(d, 9)?.price, 120);
    expect(suggestedPoPrice(d, 9)?.last, isNull);
    // No price of this vendor: the newest price paid to anyone…
    expect(suggestedPoPrice(d, 77)?.price, 230);
    expect(suggestedPoPrice(d, null)?.last?.order, 'P00620');
    // …in the vendor's currency only.
    expect(suggestedPoPrice(d, 77, vendorCurrency: 'EUR')?.price, 23.99);
    expect(suggestedPoPrice(d, 77, vendorCurrency: 'USD'), isNull);
    expect(suggestedPoPrice(ErpReorder({'productId': 1}), 77), isNull);
    expect(suggestedPoPrice(null, 2427), isNull);
  });

  test('stock held for transfers between our warehouses counts as free (SW 291, 2026-12-21)', () {
    final p = ErpProduct.fromMap('850', {'odooId': 850, 'name': 'SW 291', 'uom': 'Pnl', 'purchaseOk': true, 'storable': true, 'onHand': 1170, 'free': 61});
    final data = ErpReorder({
      'productId': 850,
      'inTransfer': {
        'qty': 1102,
        'moves': [
          {'ref': 'KSA/STOCK/00023', 'from': 'KSA/Input', 'to': 'KSA/Stock', 'qty': 1052},
          {'ref': 'WHJ/INT/00147', 'from': 'WHJ/Stock', 'to': 'WHD/Stock', 'qty': 50},
        ],
      },
    });
    final row = ReorderRow(product: p, data: data, settings: const ReorderSettings(), today: today);
    expect(row.free, 1163);
    expect(data.inTransfer.first.ref, 'KSA/STOCK/00023');
    // Never above on hand; old docs without the field = Odoo's free.
    final over = ReorderRow(product: p, data: ErpReorder({'productId': 850, 'inTransfer': {'qty': 5000}}), settings: const ReorderSettings(), today: today);
    expect(over.free, 1170);
    expect(ReorderRow(product: p, data: ErpReorder({'productId': 850}), settings: const ReorderSettings(), today: today).free, 61);
  });
}
