const test = require('node:test');
const assert = require('node:assert/strict');
const { syncModel, stableJson, newestWriteDate } = require('./engine');
const { toProductDocs, stockOf, pricelistsOf } = require('./products');

function fakeStore() {
  const docs = {};
  const states = {};
  const locks = new Set();
  return {
    docs,
    states,
    writes: [],
    async getState(id) { return states[id] ? JSON.parse(JSON.stringify(states[id])) : null; },
    async setState(id, s) { states[id] = s; },
    async write(col, items) {
      this.writes.push([col, items.length]);
      for (const { id, data } of items) docs[`${col}/${id}`] = { ...(docs[`${col}/${id}`] || {}), ...data };
    },
    async lock(id) { if (locks.has(id)) return false; locks.add(id); return true; },
    async unlock(id) { locks.delete(id); },
  };
}

const fullSpec = (rows) => ({
  id: 'things',
  collection: 'erp_things',
  sensitiveCollection: 'erp_thing_costs',
  mode: 'full',
  read: async () => ({ rows: rows(), extra: {} }),
  toDocs: (r) => ({ id: r.id, doc: { name: r.name }, sensitive: { cost: r.cost } }),
});

test('full mode: first run writes all, then only changes; missing ids become gone and can come back', async () => {
  let rows = [{ id: 1, name: 'A', cost: 5 }, { id: 2, name: 'B', cost: 6 }];
  const store = fakeStore();
  const spec = fullSpec(() => rows);

  let r = await syncModel({ odoo: null, store, spec, now: 1 });
  assert.deepEqual(r, { read: 2, written: 2, gone: 0 });
  assert.deepEqual(store.docs['erp_things/1'], { name: 'A', gone: false, syncedAt: 1 });
  assert.deepEqual(store.docs['erp_thing_costs/2'], { cost: 6, syncedAt: 1 });

  r = await syncModel({ odoo: null, store, spec, now: 2 });
  assert.deepEqual(r, { read: 2, written: 0, gone: 0 });
  assert.equal(store.docs['erp_things/1'].syncedAt, 1);

  rows = [{ id: 1, name: 'A', cost: 7 }]; // cost changed, 2 left Odoo
  r = await syncModel({ odoo: null, store, spec, now: 3 });
  assert.deepEqual(r, { read: 1, written: 1, gone: 1 });
  assert.equal(store.docs['erp_thing_costs/1'].cost, 7);
  assert.equal(store.docs['erp_things/2'].gone, true);
  assert.equal(store.docs['erp_things/2'].name, 'B'); // kept, never deleted

  rows = [{ id: 1, name: 'A', cost: 7 }, { id: 2, name: 'B', cost: 6 }];
  r = await syncModel({ odoo: null, store, spec, now: 4 });
  assert.deepEqual(r, { read: 2, written: 1, gone: 0 });
  assert.equal(store.docs['erp_things/2'].gone, false);
});

test('a second run while one is going is skipped', async () => {
  const store = fakeStore();
  await store.lock('things');
  const r = await syncModel({ odoo: null, store, spec: fullSpec(() => []), now: 1 });
  assert.deepEqual(r, { skipped: 'running' });
});

test('cursor mode: reads since the newest write_date; sweep marks ids Odoo dropped', async () => {
  const store = fakeStore();
  const asked = [];
  let rows = [{ id: 1, write_date: '2026-12-01 10:00:00' }, { id: 2, write_date: '2026-12-02 08:00:00' }];
  let alive = [1, 2];
  const spec = {
    id: 'orders',
    collection: 'erp_orders',
    mode: 'cursor',
    read: async (_, { since }) => { asked.push(since); return { rows, extra: {} }; },
    toDocs: (r) => ({ id: r.id, doc: { w: r.write_date } }),
    sweep: async () => alive,
  };
  await syncModel({ odoo: null, store, spec, now: 1 });
  rows = [{ id: 3, write_date: '2026-12-03 09:00:00' }];
  alive = [1, 3];
  const r = await syncModel({ odoo: null, store, spec, now: 2, sweep: true });
  assert.deepEqual(asked, [null, '2026-12-02 08:00:00']);
  assert.deepEqual(r, { read: 1, written: 1, gone: 1 });
  assert.equal(store.docs['erp_orders/2'].gone, true);
  assert.equal(store.states.orders.cursor, '2026-12-03 09:00:00');
  assert.deepEqual(store.states.orders.known.sort(), ['1', '3']);
});

test('a new spec version reads everything again once (cursor and fingerprints ignored)', async () => {
  const store = fakeStore();
  const asked = [];
  const rows = [{ id: 1, write_date: '2026-12-01 10:00:00' }];
  const spec = {
    id: 'orders', collection: 'erp_orders', mode: 'cursor',
    read: async (_, { since }) => { asked.push(since); return { rows, extra: {} }; },
    toDocs: (r) => ({ id: r.id, doc: { w: r.write_date } }),
  };
  await syncModel({ odoo: null, store, spec, now: 1 });
  await syncModel({ odoo: null, store, spec: { ...spec, version: 2 }, now: 2 });
  await syncModel({ odoo: null, store, spec: { ...spec, version: 2 }, now: 3 });
  assert.deepEqual(asked, [null, null, '2026-12-01 10:00:00']);
  assert.equal(store.states.orders.version, 2);

  const full = fullSpec(() => [{ id: 1, name: 'a', cost: 1 }]);
  await syncModel({ odoo: null, store, spec: full, now: 1 });
  assert.equal((await syncModel({ odoo: null, store, spec: full, now: 2 })).written, 0);
  assert.equal((await syncModel({ odoo: null, store, spec: { ...full, version: 1 }, now: 3 })).written, 1);
});

test('stableJson ignores key order; newestWriteDate keeps the old cursor when nothing is newer', () => {
  assert.equal(stableJson({ b: 1, a: [{ d: 2, c: 3 }] }), stableJson({ a: [{ c: 3, d: 2 }], b: 1 }));
  assert.equal(newestWriteDate([], '2026-01-01 00:00:00'), '2026-01-01 00:00:00');
  assert.equal(newestWriteDate([{ write_date: '2025-01-01 00:00:00' }], '2026-01-01 00:00:00'), '2026-01-01 00:00:00');
});

test('products: stock per warehouse (zero rows left out) and totals; cost kept apart', () => {
  const stock = stockOf({
    1: [{ id: 909, qty_available: 4759, free_qty: 4659, incoming_qty: 0, outgoing_qty: 100, virtual_available: 4659 },
      { id: 910, qty_available: 0, free_qty: 0, incoming_qty: 0, outgoing_qty: 0, virtual_available: 0 }],
    10: [{ id: 909, qty_available: 10.5, free_qty: 10.5, incoming_qty: 200, outgoing_qty: 0, virtual_available: 210.5 }],
  });
  assert.deepEqual(Object.keys(stock), ['909']);
  const out = toProductDocs({
    id: 909, default_code: '002', name: 'PVC 002 SW Siyah Bute 1.0*22', display_name: '[002] PVC 002 SW Siyah Bute 1.0*22',
    lst_price: 1.4, standard_price: 0.8337218996, uom_id: [31, 'LM'], categ_id: [17, 'All / WH / SW / PVC / 22'],
    type: 'consu', is_storable: true, sale_ok: true, purchase_ok: true, active: true, company_id: false,
    product_tmpl_id: [700, 'x'], write_date: '2026-12-13 09:16:05', x_studio_internal_reference: ' 002 ',
    x_studio_color_1: [31, 'Black'], x_studio_brand: [1, 'Starwood'], x_studio_vendor_price: 0.125, x_studio_vendor: [2427, 'Starwood'],
    barcode: false,
  }, { stock });
  assert.equal(out.doc.ref, '002');
  assert.equal(out.doc.decorCode, '002');
  assert.equal(out.doc.color, 'Black');
  assert.equal(out.doc.uom, 'LM');
  assert.equal(out.doc.company, null);
  assert.equal(out.doc.onHand, 4769.5);
  assert.equal(out.doc.incoming, 200);
  assert.equal(out.doc.forecast, 4869.5);
  assert.deepEqual(Object.keys(out.doc.stock), ['1', '10']);
  assert.equal('cost' in out.doc, false);
  assert.deepEqual(out.sensitive, { odooId: 909, cost: 0.834, vendorPrice: 0.125, vendor: 'Starwood', vendorId: 2427 });
  const service = toProductDocs({ id: 5, name: 'Delivery', type: 'service', active: false });
  assert.equal(service.doc.service, true);
  assert.equal(service.doc.active, false);
  assert.equal(service.doc.onHand, 0);
});

test('pricelists: only lists with fixed prices, items by template or variant', () => {
  const lists = pricelistsOf(
    [{ id: 633, name: 'Service Center', company_id: [1, 'WPC'], currency_id: [1, 'SAR'] }, { id: 1, name: 'Default', company_id: false }],
    [{ pricelist_id: [633, 'x'], product_tmpl_id: [700, 'x'], product_id: false, fixed_price: 1.2, min_quantity: 0, date_start: false, date_end: '2027-01-01 00:00:00' }],
  );
  assert.deepEqual(lists, [{ id: 633, name: 'Service Center', company: 1, currency: 'SAR', items: [{ t: 700, p: null, price: 1.2, min: 0, from: null, to: '2027-01-01' }] }]);
});

test('more: further docs under the same id', async () => {
  const store = fakeStore();
  const spec = { ...fullSpec(() => [{ id: 1, name: 'A', cost: 5 }]), toDocs: (r) => ({ id: r.id, doc: { name: r.name }, more: { erp_extra: { r: [1, 2] } } }) };
  await syncModel({ odoo: null, store, spec, now: 1 });
  assert.deepEqual(store.docs['erp_extra/1'], { r: [1, 2], syncedAt: 1 });
});

test('products: every warehouse read has a key, null = no stock (merged writes clear old numbers)', () => {
  const stock = stockOf({ 7: [{ id: 827, qty_available: 1145, free_qty: 1145, virtual_available: 1145 }], 9: [{ id: 827, qty_available: 0 }] });
  const out = toProductDocs({ id: 827, name: 'SW 062 Vizon 280*210*18', type: 'consu', is_storable: true },
    { stock, warehouses: [{ id: 1 }, { id: 7 }, { id: 9 }] });
  assert.equal(out.doc.stock['9'], null);
  assert.equal(out.doc.stock['1'], null);
  assert.equal(out.doc.stock['7'].onHand, 1145);
  assert.equal(out.doc.onHand, 1145);
});
