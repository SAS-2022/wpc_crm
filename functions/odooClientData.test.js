const test = require('node:test');
const assert = require('node:assert');
const { shapeClientData, webhookPartnerIds } = require('./odooClientData');

const orders = [
  { id: 1, name: 'S1', state: 'sale', date_order: '2026-11-01 08:00:00', user_id: [7, 'Eddy'], company_id: [1, 'Wood Panels Co'],
    amount_untaxed: 1000, amount_tax: 150, amount_total: 1150, currency_id: [150, 'SAR'], partner_id: [5, 'Client'],
    access_token: 'secret-token' },
  { id: 2, name: 'S2', state: 'draft', date_order: '2026-12-10 09:00:00', amount_untaxed: 0, amount_total: 0 },
  { id: 3, name: 'S3', state: 'sale', date_order: '2026-12-01 10:00:00', amount_untaxed: 500, amount_total: 575 },
  { id: 4, name: 'S4', state: 'cancel', date_order: '2026-12-05 10:00:00', amount_untaxed: 99, amount_total: 99 },
];
const lines = [
  { id: 10, order_id: [1, 'S1'], product_id: [77, '[139] PVC 139 Beige 1.0*22'], name: 'PVC edge', product_uom_qty: 100,
    qty_delivered: 100, qty_invoiced: 100, price_unit: 10, discount: 0, price_subtotal: 1000, price_total: 1150, product_uom: [1, 'm'] },
];
const products = [{ id: 77, default_code: '139', x_studio_internal_reference: '139', x_studio_color_1: [3, 'Beige'] }];
const ledger = [
  { id: 21, date: '2026-11-05', move_name: 'INV/2026/0002', debit: 1150, credit: 0, amount_residual: 650, date_maturity: '2026-12-05' },
  { id: 20, date: '2026-11-01', move_name: 'INV/2026/0001', debit: 575, credit: 0, amount_residual: 0, date_maturity: '2026-11-30' },
  { id: 22, date: '2026-11-20', move_name: 'PBNK/2026/0001', debit: 0, credit: 1075, amount_residual: 0 },
  { id: 23, date: '2026-12-12', move_name: 'INV/2026/0003', debit: 230, credit: 0, amount_residual: 230, date_maturity: '2027-01-11' },
];
const partners = [{ id: 5, credit_limit: 5000, use_partner_credit_limit: true, property_payment_term_id: [2, '30 Days'] }];

test('orders newest first, with their lines and product decor', () => {
  const d = shapeClientData({ partners, orders, lines, products, ledger, today: '2026-12-13' });
  assert.deepStrictEqual(d.orders.map((o) => o.name), ['S2', 'S4', 'S3', 'S1']);
  const s1 = d.orders.find((o) => o.name === 'S1');
  assert.strictEqual(s1.salesperson, 'Eddy');
  assert.strictEqual(s1.hasPdf, true);
  assert.strictEqual(d.orders.find((o) => o.name === 'S3').hasPdf, false);
  assert.ok(!JSON.stringify(d).includes('secret-token'), 'the portal token never leaves the server');
  assert.strictEqual(s1.lines.length, 1);
  assert.deepStrictEqual(
    { product: s1.lines[0].product, decorCode: s1.lines[0].decorCode, color: s1.lines[0].color, uom: s1.lines[0].uom },
    { product: 'PVC 139 Beige 1.0*22', decorCode: '139', color: 'Beige', uom: 'm' },
  );
});

test('ledger in date order with a running balance', () => {
  const d = shapeClientData({ ledger, today: '2026-12-13' });
  assert.deepStrictEqual(d.ledger.map((l) => [l.entry, l.balance]), [
    ['INV/2026/0001', 575], ['INV/2026/0002', 1725], ['PBNK/2026/0001', 650], ['INV/2026/0003', 880],
  ]);
});

test('summary: due, overdue, credit limit, counts', () => {
  const d = shapeClientData({ partners, orders, lines, products, ledger, today: '2026-12-13' });
  assert.deepStrictEqual(d.summary, {
    balance: 880, due: 880, overdue: 650, creditLimit: 5000, paymentTerm: '30 Days',
    quotations: 1, orders: 2, salesUntaxed: 1500, lastOrderDate: '2026-12-01 10:00:00',
  });
});

test('a payment not matched to an invoice lowers due and overdue', () => {
  const d = shapeClientData({ today: '2026-12-13', ledger: [
    { id: 1, date: '2026-10-01', debit: 1000, credit: 0, amount_residual: 1000, date_maturity: '2026-10-31' },
    { id: 2, date: '2026-11-01', debit: 0, credit: 600, amount_residual: -600, date_maturity: '2026-11-01' },
    { id: 3, date: '2026-12-01', debit: 500, credit: 0, amount_residual: 500, date_maturity: '2027-01-01' },
  ] });
  assert.strictEqual(d.summary.due, 900);
  assert.strictEqual(d.summary.overdue, 400);
  const paidAhead = shapeClientData({ today: '2026-12-13', ledger: [
    { id: 1, date: '2026-10-01', debit: 100, credit: 0, amount_residual: 100, date_maturity: '2026-10-31' },
    { id: 2, date: '2026-12-01', debit: 0, credit: 300, amount_residual: -300, date_maturity: '2026-12-01' },
  ] });
  assert.strictEqual(paidAhead.summary.overdue, 0);
});

test('credit limit only when Odoo uses it', () => {
  const d = shapeClientData({ partners: [{ id: 5, credit_limit: 5000, use_partner_credit_limit: false }], today: '2026-12-13' });
  assert.strictEqual(d.summary.creditLimit, 0);
});

test('webhook payload: partner ids from the record or its fields', () => {
  assert.deepStrictEqual(webhookPartnerIds({ _model: 'res.partner', _id: 9 }), [9]);
  assert.deepStrictEqual(webhookPartnerIds({ _model: 'sale.order', _id: 3, partner_id: 12 }), [12]);
  assert.deepStrictEqual(webhookPartnerIds({ _model: 'account.move', _id: 3, partner_id: [12, 'X'], commercial_partner_id: { id: 11 } }), [12, 11]);
  assert.deepStrictEqual(webhookPartnerIds({ _model: 'sale.order', _id: 3 }), []);
  assert.deepStrictEqual(webhookPartnerIds(null), []);
});
