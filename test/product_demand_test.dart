import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/products/product_demand.dart';

void main() {
  test('parses reserved rows and active quotations from odooProductDemand', () {
    final d = ProductDemand({
      'reserved': [
        {'warehouseId': 1, 'warehouse': 'WH Riyadh', 'kind': 'delivery', 'ref': 'WHR/OUT/03607', 'customer': 'Fahad', 'saleId': 12813, 'saleName': 'S12808', 'day': '2026-12-16', 'qty': 3, 'uom': 'Pnl', 'partial': false},
        {'warehouseId': 10, 'warehouse': 'WH Dammam', 'kind': 'delivery', 'ref': 'WHD/OUT/1', 'customer': '', 'saleId': 5, 'qty': 2, 'uom': 'Pnl', 'partial': true, 'hidden': true},
      ],
      'quotations': [
        {'orderId': 12804, 'name': 'S12799', 'customer': 'Modern cube', 'salesperson': 'Eddy', 'validity': '2026-12-30', 'qty': 15, 'untaxed': 4575, 'uom': 'Pnl'},
        {'orderId': 12733, 'name': '', 'qty': 6, 'uom': 'Pnl', 'hidden': true},
      ],
      'at': 1765880000000,
    });
    expect(d.reserved.length, 2);
    expect(d.reservedIn(1).single.saleName, 'S12808');
    expect(d.reservedIn(null).length, 2);
    expect(d.reserved[1].hidden, isTrue);
    expect(d.reserved[1].partial, isTrue);
    expect(d.reserved.first.day, DateTime(2026, 12, 16));
    expect(d.quotedQty, 21);
    expect(d.quotations.first.validity, DateTime(2026, 12, 30));
    expect(d.quotations[1].hidden, isTrue);
    expect(d.at, isNotNull);
    expect(ProductDemand(const {}).reserved, isEmpty);
  });
}
