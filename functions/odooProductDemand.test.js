const test = require('node:test');
const assert = require('node:assert');
const { shapeDemand, maskDemand } = require('./odooProductDemand');

const raw = {
  moves: [
    { id: 2, picking_id: [14344, 'WHR/OUT/03607'], picking_type_id: [2, 'WH Riyadh: Delivery Orders - WHR'], location_id: [8, 'WHR/Stock'], quantity: 3, product_uom: [30, 'Pnl'], origin: 'S12808', partner_id: [10978, 'Fahad'], state: 'assigned', date: '2026-12-16 11:00:00', raw_material_production_id: false },
    { id: 1, picking_id: [14300, 'WHR/INT/00010'], picking_type_id: [5, 'WH Riyadh: Internal Transfers'], location_id: [8, 'WHR/Stock'], quantity: 2, product_uom: [30, 'Pnl'], origin: '', partner_id: false, state: 'partially_available', date: '2026-12-15 08:00:00', raw_material_production_id: false },
  ],
  locations: [{ id: 8, warehouse_id: [1, 'WH Riyadh'] }],
  pickings: [
    { id: 14344, partner_id: [10978, 'Fahad'], sale_id: [12813, 'S12808'], scheduled_date: '2026-12-16 11:00:00' },
    { id: 14300, partner_id: false, sale_id: false, scheduled_date: '2026-12-15 08:00:00' },
  ],
  lines: [
    { order_id: [12804, 'S12799'], product_uom_qty: 13, product_uom: [30, 'Pnl'], price_subtotal: 3965, order_partner_id: [9749, 'Modern cube'], salesman_id: [7, 'Eddy Abi Khalil @ Sales'] },
    { order_id: [12804, 'S12799'], product_uom_qty: 2, product_uom: [30, 'Pnl'], price_subtotal: 610, order_partner_id: [9749, 'Modern cube'], salesman_id: [7, 'Eddy Abi Khalil @ Sales'] },
    { order_id: [12700, 'S12695'], product_uom_qty: 50, product_uom: [30, 'Pnl'], price_subtotal: 9000, order_partner_id: [1, 'Old'], salesman_id: [7, 'Eddy'] },
    { order_id: [12733, 'S12728'], product_uom_qty: 6, product_uom: [30, 'Pnl'], price_subtotal: 1830, order_partner_id: [2070, 'Lamsa'], salesman_id: [8, 'Sami @ Sales'] },
  ],
  orders: [
    { id: 12804, validity_date: '2026-12-30', date_order: '2026-12-10 09:00:00', state: 'sent', partner_id: [9749, 'Modern cube'] },
    { id: 12700, validity_date: '2026-12-01', date_order: '2026-11-01 09:00:00', state: 'draft', partner_id: [1, 'Old'] },
    { id: 12733, validity_date: false, date_order: '2026-12-01 09:00:00', state: 'draft', partner_id: [2070, 'Lamsa'] },
  ],
};

test('reserved: per move, oldest first, with customer, order and warehouse', () => {
  const { reserved } = shapeDemand(raw, '2026-12-16');
  assert.deepStrictEqual(reserved.map((r) => [r.ref, r.kind, r.warehouseId, r.qty, r.partial]), [
    ['WHR/INT/00010', 'transfer', 1, 2, true],
    ['WHR/OUT/03607', 'delivery', 1, 3, false],
  ]);
  assert.strictEqual(reserved[1].customer, 'Fahad');
  assert.strictEqual(reserved[1].saleId, 12813);
  assert.strictEqual(reserved[1].saleName, 'S12808');
  assert.strictEqual(reserved[1].day, '2026-12-16');
});

test('quotations: one row per open quotation, expired left out, most asked first', () => {
  const { quotations } = shapeDemand(raw, '2026-12-16');
  assert.deepStrictEqual(quotations.map((q) => [q.name, q.qty, q.untaxed, q.salesperson]), [
    ['S12799', 15, 4575, 'Eddy Abi Khalil'],
    ['S12728', 6, 1830, 'Sami'],
  ]);
  assert.strictEqual(quotations[1].validity, null);
});

test('mask: names of orders the caller may not see are hidden, quantities stay', () => {
  const m = maskDemand(shapeDemand(raw, '2026-12-16'), (id) => id === 12804);
  assert.strictEqual(m.reserved[1].customer, '');
  assert.strictEqual(m.reserved[1].hidden, true);
  assert.strictEqual(m.reserved[1].qty, 3);
  assert.strictEqual(m.reserved[0].hidden, undefined); // internal transfer: no order
  assert.strictEqual(m.quotations[0].customer, 'Modern cube');
  assert.deepStrictEqual([m.quotations[1].name, m.quotations[1].qty, m.quotations[1].untaxed, m.quotations[1].hidden], ['', 6, 0, true]);
});
