const test = require('node:test');
const assert = require('node:assert');
const { shapeAnalytics, lastMonths, monthBounds, saudiDayOf } = require('./odooAnalytics');

test('months and Saudi month bounds', () => {
  assert.deepStrictEqual(lastMonths('2026-12-13', 3), ['2026-10', '2026-11', '2026-12']);
  assert.deepStrictEqual(lastMonths('2026-02-28', 3), ['2025-12', '2026-01', '2026-02']);
  assert.deepStrictEqual(monthBounds('2026-12'), ['2026-11-30 21:00:00', '2026-12-31 21:00:00']);
  assert.strictEqual(saudiDayOf('2026-11-30 22:30:00'), '2026-12-01');
  assert.strictEqual(saudiDayOf(''), '');
});

test('orders and lines tied to clients through links and commercial partners', () => {
  const r = shapeAnalytics({
    links: [{ clientId: 'A', odooIds: [10] }],
    partners: [
      { id: 10, commercial_partner_id: [10, 'Alpha'], display_name: 'Alpha' },
      { id: 11, commercial_partner_id: [10, 'Alpha'], display_name: 'Alpha, Ali' },
      { id: 20, commercial_partner_id: [20, 'Beta'], display_name: 'Beta' },
    ],
    orders: [
      { id: 1, state: 'sale', date_order: '2026-11-30 22:00:00', partner_id: [11, 'Alpha, Ali'], amount_untaxed: 100, amount_total: 115, company_id: [1, 'Wood Panels Co'], user_id: [7, 'Eddy'] },
      { id: 2, state: 'draft', date_order: '2026-12-02 08:00:00', partner_id: [20, 'Beta'], amount_untaxed: 50, amount_total: 57.5, company_id: [4, 'WPC Service Center'] },
      { id: 3, state: 'draft', date_order: '2026-12-02 08:00:00', partner_id: [20, 'Beta'], amount_untaxed: 0, amount_total: 0 },
    ],
    groups: [
      { month: '2026-12', product_id: [5, '[139] PVC 139'], order_partner_id: [11, 'Alpha, Ali'], company_id: [1, 'Wood Panels Co'], price_subtotal: 100, product_uom_qty: 4 },
    ],
    products: [{ id: 5, display_name: '[139] PVC 139', x_studio_internal_reference: '139', x_studio_color_1: [3, 'Beige'], uom_id: [1, 'm'] }],
    months: ['2026-12'],
  });
  assert.deepStrictEqual(r.orders, [
    { id: 1, c: 'A', s: 'sale', d: '2026-12-01', u: 100, co: 1, sp: 'Eddy' },
    { id: 2, p: 20, s: 'draft', d: '2026-12-02', u: 50, co: 4, sp: '' },
  ]);
  assert.deepStrictEqual(r.lines, [{ m: '2026-12', pr: 5, c: 'A', co: 1, a: 100, q: 4 }]);
  assert.deepStrictEqual(r.products, [{ id: 5, n: 'PVC 139', dc: '139', cl: 'Beige', uom: 'm' }]);
  assert.deepStrictEqual(r.partners, [{ id: 20, n: 'Beta' }]);
  assert.deepStrictEqual(r.counts, { orders: 2, linkedOrders: 1, lines: 1 });
});
