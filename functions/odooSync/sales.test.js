const test = require('node:test');
const assert = require('node:assert/strict');
const { syncModel } = require('./engine');
const { toOrderDocs, toDeliveryDocs, saudiDay, searchText, customerOf, placeOf, typeParts, saleOrdersSpec } = require('./sales');

const partners = new Map([
  [11, { id: 11, display_name: 'ACME, Ali', commercial_partner_id: [10, 'ACME'] }],
  [10, { id: 10, display_name: 'ACME', commercial_partner_id: [10, 'ACME'], country_id: [192, 'Saudi Arabia'], state_id: [1, 'Riyadh'] }],
  [20, { id: 20, display_name: 'Solo', commercial_partner_id: [20, 'Solo'] }],
]);

test('saudiDay moves UTC evening times to the next Saudi day', () => {
  assert.equal(saudiDay('2026-12-13 21:30:00'), '2026-12-14');
  assert.equal(saudiDay('2026-12-13 08:00:00'), '2026-12-13');
  assert.equal(saudiDay('2026-12-13'), '2026-12-13');
  assert.equal(saudiDay(false), null);
});

test('customerOf: linked partner, else the commercial partner; name of the commercial partner', () => {
  assert.deepEqual(customerOf(11, { partners, links: new Map([[10, 'c1']]) }), { customerId: 10, customer: 'ACME', clientId: 'c1' });
  assert.deepEqual(customerOf(11, { partners, links: new Map([[11, 'c2'], [10, 'c1']]) }).clientId, 'c2');
  assert.deepEqual(customerOf(20, { partners, links: new Map() }), { customerId: 20, customer: 'Solo', clientId: null });
});

test('placeOf: the commercial partner\'s country / state, else the contact\'s', () => {
  assert.deepEqual(placeOf(11, partners), { country: 'Saudi Arabia', region: 'Riyadh' });
  const own = new Map([[30, { id: 30, commercial_partner_id: [31, 'X'], country_id: [5, 'Jordan'] }]]);
  assert.deepEqual(placeOf(30, own), { country: 'Jordan', region: '' });
  assert.deepEqual(placeOf(99, partners), { country: '', region: '' });
});

test('searchText drops repeats and stops at 600 characters', () => {
  assert.equal(searchText(['A', '', 'B', 'A', false]), 'A B');
  assert.ok(searchText(Array.from({ length: 200 }, (_, i) => `word${i}`)).length <= 600);
});

test('typeParts splits warehouse and operation type', () => {
  assert.deepEqual(typeParts([2, 'WH Riyadh: Delivery Orders - WHR']), ['WH Riyadh', 'Delivery Orders - WHR']);
  assert.deepEqual(typeParts(false), ['', '']);
});

test('toOrderDocs: header with customer, Saudi day, lines in sequence order, value left to deliver', () => {
  const order = {
    id: 5, name: 'S00005', state: 'sale', date_order: '2026-12-13 22:00:00', validity_date: false, commitment_date: false,
    user_id: [7, 'Sami'], team_id: [1, 'Sales'], partner_id: [11, 'ACME, Ali'], amount_untaxed: 300, amount_tax: 45, amount_total: 345,
    currency_id: [1, 'SAR'], invoice_status: 'to invoice', delivery_status: 'partial', company_id: [1, 'Wood Panels Co'],
    client_order_ref: 'PO-9', write_date: '2026-12-14 07:00:00', access_token: 'tok',
  };
  const lines = new Map([[5, [
    { id: 2, order_id: [5, 'S00005'], sequence: 20, product_id: [9, '[R1] Panel 291'], name: 'Panel', product_uom_qty: 2, qty_delivered: 1, price_unit: 100, discount: 0, price_subtotal: 200, price_total: 230, product_uom: [1, 'Units'], qty_to_invoice: 1, untaxed_amount_to_invoice: 100 },
    { id: 1, order_id: [5, 'S00005'], sequence: 10, product_id: [8, 'Edge'], name: 'Edge', product_uom_qty: 1, qty_delivered: 1, price_unit: 100, discount: 0, price_subtotal: 100, price_total: 115, product_uom: [1, 'Units'] },
  ]]]);
  const products = new Map([[9, { id: 9, default_code: 'R1', x_studio_internal_reference: '291', x_studio_color_1: [3, 'Oak'], weight: 12.5, volume: 0.05 }]]);
  const out = toOrderDocs(order, { lines, partners, products, links: new Map([[10, 'c1']]) });
  assert.equal(out.id, 5);
  assert.equal(out.doc.day, '2026-12-14');
  assert.equal(out.doc.month, '2026-12');
  assert.equal(out.doc.customer, 'ACME');
  assert.equal(out.doc.clientId, 'c1');
  assert.equal(out.doc.contact, 'ACME, Ali');
  assert.equal(out.doc.hasPdf, true);
  assert.equal(out.doc.lineCount, 2);
  assert.equal(out.doc.toDeliver, 100);
  assert.equal(out.doc.fullyDelivered, false);
  assert.equal(out.doc.toInvoice, 100);
  assert.equal(out.detail.lines[1].toInvoice, 100);
  assert.equal(out.doc.products, 'Edge R1 291 Panel 291');
  assert.deepEqual(out.detail.lines.map((l) => l.id), [1, 2]);
  assert.equal(out.detail.lines[1].product, 'Panel 291');
  assert.equal(out.detail.lines[1].color, 'Oak');
  assert.equal('access_token' in out.doc, false);
  // Sales analysis rows: product, qty, delivered, invoiced, qty / amount to invoice, subtotal, total,
  // amount invoiced, unit price, discount %, discount amount, weight, volume; units apart.
  const rep = out.more.erp_sale_report;
  assert.equal(rep.s, 14);
  assert.deepEqual(rep.u, ['Units', 'Units']);
  assert.deepEqual(rep.r, [8, 1, 1, 0, 0, 0, 100, 115, 0, 100, 0, 0, 0, 0, 9, 2, 1, 0, 1, 100, 200, 230, 0, 100, 0, 0, 25, 0.1]);
});

test('toDeliveryDocs: warehouse from the operation type, done day, PoS flag, moves', () => {
  const p = {
    id: 3, name: 'WHR/OUT/1', state: 'done', scheduled_date: '2026-12-10 06:00:00', date_deadline: false, date_done: '2026-12-11 21:10:00',
    origin: 'S00005', partner_id: [20, 'Solo'], sale_id: [5, 'S00005'], picking_type_id: [2, 'WH Riyadh: Delivery Orders - WHR'],
    location_id: [8, 'WHR/Stock'], company_id: [1, 'Wood Panels Co'], carrier_id: false, carrier_tracking_ref: false, user_id: false,
    backorder_id: false, priority: '1', write_date: '2026-12-11 21:10:00', x_studio_google_pin: 'https://maps.app.goo.gl/x',
  };
  const moves = new Map([[3, [{ id: 1, picking_id: [3, 'x'], product_id: [9, '[R1] Panel'], product_uom_qty: 4, quantity: 4, product_uom: [1, 'Units'], state: 'done', description_picking: '' }]]]);
  const out = toDeliveryDocs(p, { moves, partners, products: new Map(), links: new Map() });
  assert.equal(out.doc.warehouse, 'WH Riyadh');
  assert.equal(out.doc.type, 'Delivery Orders - WHR');
  assert.equal(out.doc.day, '2026-12-12');
  assert.equal(out.doc.saleId, 5);
  assert.equal(out.doc.urgent, true);
  assert.equal(out.doc.pos, false);
  assert.equal(out.doc.qty, 4);
  assert.equal(out.detail.moves[0].product, 'Panel');
  assert.equal(toDeliveryDocs({ ...p, picking_type_id: [97, 'Service Center: PoS Orders'] }, {}).doc.pos, true);
});

test('cursor sync of orders: lines go to the detail collection, cursor = newest of orders and lines', async () => {
  const docs = {};
  const states = {};
  const store = {
    async getState(id) { return states[id] || null; },
    async setState(id, s) { states[id] = s; },
    async write(col, items) { for (const { id, data } of items) docs[`${col}/${id}`] = data; },
    async lock() { return true; },
    async unlock() {},
  };
  const spec = {
    ...saleOrdersSpec,
    read: async (_odoo, { since }) => {
      assert.equal(since, null);
      return {
        rows: [{ id: 1, name: 'S1', state: 'draft', date_order: '2026-12-01 10:00:00', partner_id: [20, 'Solo'], write_date: '2026-12-01 10:00:00' }],
        extra: { lines: new Map([[1, [{ id: 9, order_id: [1, 'S1'], product_id: false, name: 'Note', product_uom_qty: 1, price_subtotal: 5 }]]]), partners, newest: '2026-12-02 08:00:00' },
      };
    },
  };
  await syncModel({ odoo: null, store, spec, now: 1 });
  assert.equal(docs['erp_sale_orders/1'].customer, 'Solo');
  assert.equal(docs['erp_sale_lines/1'].lines.length, 1);
  assert.equal(states.sale_orders.cursor, '2026-12-02 08:00:00');
});
