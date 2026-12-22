const test = require('node:test');
const assert = require('node:assert/strict');
const { buildReorderRows, toReorderDoc, firstMonth } = require('./reorder');

const range = (m) => ({ 'date:month': { from: `${m}-01 00:00:00`, to: 'x' } });

test('firstMonth: 25 months back including this one', () => {
  assert.equal(firstMonth(new Date('2026-12-17T10:00:00Z')), '2024-12');
  assert.equal(firstMonth(new Date('2026-01-05T10:00:00Z'), 3), '2025-11');
});

test('buildReorderRows: sold by month, rules, open orders, open quotations, vendors', () => {
  const rows = buildReorderRows({
    today: '2026-12-17',
    sold: [
      { product_id: [9, 'SW 002'], product_uom_qty: 40, __range: range('2026-10') },
      { product_id: [9, 'SW 002'], product_uom_qty: 60.5, __range: range('2026-11') },
      { product_id: [10, 'X'], product_uom_qty: 0, __range: range('2026-11') },
    ],
    rules: [{ id: 5, product_id: [9, 'SW 002'], warehouse_id: [9, 'Saudi Warehouse'], product_min_qty: 500, product_max_qty: 600, qty_multiple: 50, trigger: 'manual' }],
    poLines: [
      { order_id: [70, 'P00070'], product_id: [9, 'SW 002'], product_qty: 300, qty_received: 100, state: 'purchase', date_planned: '2027-01-10 09:00:00', partner_id: [3, 'Starwood'] },
      { order_id: [71, 'P00071'], product_id: [9, 'SW 002'], product_qty: 50, qty_received: 50, state: 'purchase', partner_id: [3, 'Starwood'] },
      { order_id: [72, 'P00072'], product_id: [11, 'Y'], product_qty: 20, qty_received: 0, state: 'draft', partner_id: [4, 'Gizir'] },
    ],
    quoteLines: [
      { order_id: [1, 'S1'], product_id: [9, 'SW 002'], product_uom_qty: 10 },
      { order_id: [1, 'S1'], product_id: [9, 'SW 002'], product_uom_qty: 5 },
      { order_id: [2, 'S2'], product_id: [9, 'SW 002'], product_uom_qty: 7 },
      { order_id: [3, 'S3'], product_id: [9, 'SW 002'], product_uom_qty: 99 }, // expired
    ],
    quoteOrders: [
      { id: 1, partner_id: [101, 'A, Ali'], validity_date: '2026-12-31' },
      { id: 2, partner_id: [100, 'A'], validity_date: false },
      { id: 3, partner_id: [200, 'B'], validity_date: '2026-12-01' },
    ],
    partners: new Map([[101, { commercial_partner_id: [100, 'A'] }], [100, { commercial_partner_id: [100, 'A'] }]]),
    vendorPrices: [
      { id: 2, partner_id: [4, 'Gizir'], product_id: [9, 'SW 002'], price: 11, currency_id: [1, 'USD'], min_qty: 0, sequence: 2 },
      { id: 1, partner_id: [3, 'Starwood'], product_id: false, product_tmpl_id: [90, 'SW 002'], price: 10, currency_id: [2, 'EUR'], min_qty: 100, sequence: 1 },
      { id: 3, partner_id: [5, 'Old'], product_id: [9, 'SW 002'], price: 9, currency_id: [2, 'EUR'], min_qty: 0, sequence: 0, date_end: '2026-01-01' },
    ],
    variants: [{ id: 9, product_tmpl_id: [90, 'SW 002'] }, { id: 12, product_tmpl_id: [90, 'SW 002'] }],
  });
  const p9 = rows.find((r) => r.id === 9);
  assert.deepEqual(p9.sold, { '2026-10': 40, '2026-11': 60.5 });
  assert.deepEqual(p9.rules, [{ id: 5, warehouseId: 9, warehouse: 'Saudi Warehouse', min: 500, max: 600, multiple: 50, trigger: 'manual' }]);
  assert.deepEqual(p9.onOrder, [{ orderId: 70, name: 'P00070', state: 'purchase', vendor: 'Starwood', qty: 300, received: 100, planned: '2027-01-10 09:00:00' }]);
  // S1 + S2 (same customer A via its contact), S3 expired.
  assert.deepEqual(p9.quotes, { orders: 2, customers: 1, qty: 22 });
  // Main vendor first (sequence), the expired price left out.
  assert.deepEqual(p9.vendors.map((v) => v.name), ['Starwood', 'Gizir']);
  assert.ok(!rows.some((r) => r.id === 10), 'zero sales make no row');
  assert.ok(!rows.some((r) => r.id === 12), 'a variant with nothing else gets no row from a vendor price');
  assert.equal(rows.find((r) => r.id === 11).onOrder[0].state, 'draft');
  assert.deepEqual(toReorderDoc(p9).doc.productId, 9);
});

test('toReorderDoc: every month of the window has a key, null = nothing sold', () => {
  const out = toReorderDoc({ id: 5, sold: { '2026-11': 40 }, rules: [], onOrder: [], quotes: {}, vendors: [] }, { from: '2026-09-01', months: 4 });
  assert.deepEqual(out.doc.sold, { '2026-09': null, '2026-10': null, '2026-11': 40, '2026-12': null });
});

test('lastBuys: newest price per vendor, discount taken off, Saudi day', () => {
  const rows = buildReorderRows({
    today: '2026-12-17',
    boughtLines: [
      { id: 1, product_id: [9, 'SW 002'], partner_id: [5, 'Starwood'], order_id: [40, 'P00040'], price_unit: 25, discount: 0, currency_id: [1, 'EUR'], date_order: '2026-05-01 08:00:00', product_qty: 100, product_uom: [3, 'Pnl'] },
      { id: 2, product_id: [9, 'SW 002'], partner_id: [5, 'Starwood'], order_id: [41, 'P00041'], price_unit: 28, discount: 10, currency_id: [1, 'EUR'], date_order: '2026-10-31 22:30:00', product_qty: 50, product_uom: [3, 'Pnl'] },
      { id: 3, product_id: [9, 'SW 002'], partner_id: [6, 'Other'], order_id: [42, 'P00042'], price_unit: 90, discount: 0, currency_id: [2, 'SAR'], date_order: '2026-08-01 08:00:00', product_qty: 5, product_uom: [3, 'Pnl'] },
    ],
  });
  const p9 = rows.find((r) => r.id === 9);
  assert.deepEqual(p9.lastBuys.map((b) => [b.order, b.price, b.currency, b.day]), [['P00041', 25.2, 'EUR', '2026-11-01'], ['P00042', 90, 'SAR', '2026-08-01']]);
  assert.equal(toReorderDoc(p9).doc.lastBuys.length, 2);
});

test('stock held for our own transfers is listed per product (2026-12-21)', () => {
  const rows = buildReorderRows({
    internalMoves: [
      { product_id: [850, 'SW 291'], quantity: 1052, reference: 'KSA/STOCK/00023', location_id: [1, 'KSA/Input - KSA'], location_dest_id: [2, 'KSA/Stock - KSA'] },
      { product_id: [850, 'SW 291'], quantity: 50, reference: 'WHJ/INT/00147', location_id: [3, 'WHJ/Stock'], location_dest_id: [4, 'WHD/Stock'] },
      { product_id: [9, 'x'], quantity: 0, reference: 'n', location_id: [1, 'a'], location_dest_id: [2, 'b'] },
    ],
    today: '2026-12-21',
  });
  const r = rows.find((x) => x.id === 850);
  assert.equal(r.inTransfer.qty, 1102);
  assert.equal(r.inTransfer.moves.length, 2);
  assert.equal(rows.find((x) => x.id === 9), undefined);
  assert.deepEqual(toReorderDoc(r, {}).doc.inTransfer, r.inTransfer);
});
