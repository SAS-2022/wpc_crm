const test = require('node:test');
const assert = require('node:assert');
const L = require('./changeLog');

test('fmt: short text for every kind of value', () => {
  assert.equal(L.fmt(null), '');
  assert.equal(L.fmt(true), 'yes');
  assert.equal(L.fmt(1.23456789), '1.2346');
  assert.equal(L.fmt('<p>Hello <b>you</b></p>'), 'Hello you');
  assert.equal(L.fmt(['a', null, 'b']), 'a, b');
  assert.equal(L.fmt('x'.repeat(300)).length, 200);
});

test('diffRecord: header fields, lines changed / added / removed', () => {
  const before = { name: 'S1', state: 'draft', total: 100, customerRef: '' };
  const after = { name: 'S1', state: 'sale', total: 150, customerRef: 'ABC' };
  const bl = [{ id: 1, product: 'SW 066', qty: 4, priceUnit: 25, subtotal: 100 }, { id: 2, product: 'PVC 002', qty: 1 }];
  const al = [{ id: 1, product: 'SW 066', qty: 6, priceUnit: 25, subtotal: 150 }, { id: 3, product: 'GZ 1', qty: 2, priceUnit: 5 }];
  const c = L.diffRecord(L.SPECS.sale, before, after, bl, al);
  assert.deepEqual(c.filter((x) => !x.line), [
    { f: 'state', from: 'draft', to: 'sale' }, { f: 'customerRef', from: '', to: 'ABC' }, { f: 'total', from: '100', to: '150' },
  ]);
  assert.deepEqual(c.find((x) => x.f === 'line.qty'), { f: 'line.qty', line: 'SW 066', from: '4', to: '6' });
  assert.deepEqual(c.find((x) => x.f === 'lineAdded'), { f: 'lineAdded', line: 'GZ 1', from: '', to: '2 × 5' });
  assert.equal(c.find((x) => x.f === 'lineRemoved').line, 'PVC 002');
});

test('diffRecord: created = nothing listed; nested vendor fields; amounts that follow left out', () => {
  assert.deepEqual(L.diffRecord(L.SPECS.sale, null, { name: 'S1', terms: 'Long terms', total: 5 }), []);
  const c = L.diffRecord(L.SPECS.vendor, { name: 'V', bank: {} }, { name: 'V', vat: '', bank: { account: 'SA1' }, paymentTerms: { 1: { name: '30 Days' } } });
  assert.deepEqual(c.map((x) => x.f), ['bank.account', 'paymentTerms.1.name']);
  const q = L.diffRecord(L.SPECS.sale, { terms: 'T', untaxed: 100, tax: 15, total: 115 }, { terms: 'T', untaxed: 200, tax: 30, total: 230 },
    [{ id: 1, product: 'SW', qty: 1, priceUnit: 100, subtotal: 100 }], [{ id: 1, product: 'SW', qty: 2, priceUnit: 100, subtotal: 200, discount: 5 }]);
  assert.deepEqual(q, [
    { f: 'total', from: '115', to: '230' },
    { f: 'line.qty', line: 'SW', from: '1', to: '2' },
    { f: 'line.discount', line: 'SW', from: '', to: '5' },
  ]);
});

test('recordsOf: main record + purchase order of a bill / receipt, return and backorder', () => {
  assert.deepEqual(L.recordsOf({ kind: 'quote.create' }, { orderId: 12 }), [{ type: 'sale', id: 12, main: true }]);
  assert.deepEqual(L.recordsOf({ kind: 'bill.post', billId: 5 }, {}, { testOrderId: 644 }),
    [{ type: 'bill', id: 5, main: true }, { type: 'purchase', id: 644, main: false }]);
  assert.deepEqual(L.recordsOf({ kind: 'receipt.validate', pickingId: '9' }, { backorderId: 10, returnId: null }, { purchaseId: 7 }),
    [{ type: 'receipt', id: 9, main: true }, { type: 'receipt', id: 10, main: false }, { type: 'purchase', id: 7, main: false }]);
  assert.deepEqual(L.recordsOf({ kind: 'po.create' }, {}), []);
});

test('noteOf: backorder, return reason, refused confirm', () => {
  assert.equal(L.noteOf({ kind: 'receipt.validate' }, { backorderName: 'WH/IN/2' }), 'backorder WH/IN/2');
  assert.equal(L.noteOf({ kind: 'receipt.return', reason: 'damaged' }, { returnName: 'WH/OUT/1' }), 'return WH/OUT/1 · reason damaged');
  assert.match(L.noteOf({ kind: 'bill.create' }, { postError: 'no rights' }), /not confirmed: no rights/);
});

test('clientChanges: names for ids, location, catalogs handed over', () => {
  const names = new Map([['u1', 'Eddy'], ['u2', 'Sami'], ['t1', 'Factory']]);
  const before = { name: 'A', assignedTo: 'u1', tagIds: [], lat: 24.1, lng: 46.2, givenLog: [{ id: 'g1', item: 'a4Samples', qty: 1 }] };
  const after = { name: 'A', assignedTo: 'u2', tagIds: ['t1'], lat: 24.1, lng: 46.2, givenLog: [{ id: 'g1' }, { id: 'g2', item: 'displayStand', qty: 2 }] };
  assert.deepEqual(L.clientChanges(before, after, names), [
    { f: 'client.tagIds', from: '', to: 'Factory' },
    { f: 'client.assignedTo', from: 'Eddy', to: 'Sami' },
    { f: 'client.given', line: 'displayStand', from: '', to: '2' },
  ]);
  assert.equal(L.clientChanges({}, { lat: 1, lng: 2 }).find((x) => x.f === 'client.location').to, '1.000000, 2.000000');
  assert.deepEqual(L.clientChanges(null, { name: 'New', lat: 1, lng: 2 }), []);
  assert.deepEqual(L.clientChanges({ category: undefined }, { category: 'A' }), [{ f: 'client.category', from: 'B', to: 'A' }]);
  assert.deepEqual(L.clientChanges({}, { category: 'B' }), []);
});

test('clientActor: stamp first, then what the write names', () => {
  const ts = (s) => ({ toMillis: () => s });
  assert.equal(L.clientActor({ changedAt: ts(1) }, { changedBy: 'a', changedAt: ts(2) }), 'a');
  assert.equal(L.clientActor({ changedBy: 'a', changedAt: ts(2) }, { changedBy: 'a', changedAt: ts(2), transfers: [{ byId: 'k' }] }), 'k');
  assert.equal(L.clientActor({ changedBy: 'a', changedAt: ts(2) }, { changedBy: 'a', changedAt: ts(2) }), null);
  assert.equal(L.clientActor(null, { createdBy: 'c' }), 'c');
  assert.equal(L.clientAction(null, { source: 'import' }), 'imported');
  assert.equal(L.clientAction({ transfers: [] }, { transfers: [{}] }), 'transferred');
});

test('odooSentChanges: values of the fields sent', () => {
  assert.deepEqual(L.odooSentChanges(['phone', 'user_id'], { phone: '+966', user_id: 24 }),
    [{ f: 'odoo.phone', from: '', to: '+966' }, { f: 'odoo.user_id', from: '', to: '24' }]);
});

test('landed costs and payments: records, actions, notes (2026-12-19)', () => {
  const c = require('./changeLog');
  assert.deepEqual(c.recordsOf({ kind: 'landed.create', billId: 82736 }, { landedId: 204 }), [
    { type: 'landed', id: 204, main: true }, { type: 'bill', id: 82736, main: false },
  ]);
  assert.deepEqual(c.recordsOf({ kind: 'landed.validate', landedId: 204 }, {}, { billId: 82736 }), [
    { type: 'landed', id: 204, main: true }, { type: 'bill', id: 82736, main: false },
  ]);
  assert.deepEqual(c.recordsOf({ kind: 'payment.create', billIds: [1, 2] }, {}), [
    { type: 'bill', id: 1, main: false }, { type: 'bill', id: 2, main: false },
  ]);
  assert.equal(c.recordsOf({ kind: 'payment.create', billIds: [1] }, { paymentId: 9 })[0].type, 'payment');
  assert.equal(c.ACTIONS['landed.validate'], 'validated');
  assert.equal(c.ACTIONS['payment.create'], 'paid');
  assert.equal(c.noteOf({ kind: 'payment.create' }, {}), 'without a bill');
  // Landed cost lines: amount / split changes.
  const d = c.diffRecord(c.SPECS.landed, { state: 'draft', amount: 100 }, { state: 'done', amount: 120 },
    [{ id: 1, product: 'Customs - LC', amount: 100, split: 'equal' }], [{ id: 1, product: 'Customs - LC', amount: 120, split: 'by_quantity' }]);
  assert.deepEqual(d.map((x) => x.f), ['state', 'amount', 'line.amount', 'line.split']);
});
