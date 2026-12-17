const test = require('node:test');
const assert = require('node:assert/strict');
const p = require('./odooPurchases');
const { checkValues } = require('./odoo');

const line = (productId, qty, extra = {}) => ({ productId, qty, ...extra });

test('poCreateVals: vendor, company, buyer, planned date, vendor ref, lines with product_qty', () => {
  const v = p.poCreateVals({
    partnerId: 70, companyId: 1, plannedDate: '2027-02-01', vendorRef: ' Q-12 ', note: 'Ship by sea',
    lines: [line(9, 100), { kind: 'section', text: 'Panels' }, line(10, 50, { price: 12.5, discount: 3, description: 'SW 002 18mm' })],
  }, { buyerId: 8 });
  assert.deepEqual(v, {
    partner_id: 70, company_id: 1, user_id: 8, date_planned: '2027-02-01 09:00:00', partner_ref: 'Q-12',
    notes: '<p>Ship by sea</p>',
    order_line: [
      [0, 0, { product_id: 9, product_qty: 100, sequence: 10 }],
      [0, 0, { name: 'Panels', sequence: 20, display_type: 'line_section' }],
      [0, 0, { product_id: 10, product_qty: 50, sequence: 30, price_unit: 12.5, discount: 3, name: 'SW 002 18mm' }],
    ],
  });
  assert.doesNotThrow(() => checkValues('purchase.order', 'create', v));
});

test('poCreateVals refuses a missing vendor / company / lines', () => {
  assert.throws(() => p.poCreateVals({ partnerId: 0, companyId: 1, lines: [line(9, 1)] }), /vendor/);
  assert.throws(() => p.poCreateVals({ partnerId: 7, companyId: 2, lines: [line(9, 1)] }), /company/);
  assert.throws(() => p.poCreateVals({ partnerId: 7, companyId: 1, lines: [] }), /at least one/);
  assert.throws(() => p.poCreateVals({ partnerId: 7, companyId: 1, lines: [line(9, -2)] }), /quantity/);
});

test('poUpdateVals: keeps, adds, removes lines; refuses a type change', () => {
  const v = p.poUpdateVals({ vendorRef: '', lines: [line(9, 3, { lineId: 101 }), line(11, 1)] }, [{ id: 101, kind: null }, { id: 102, kind: 'note' }]);
  assert.deepEqual(v, {
    partner_ref: false,
    order_line: [
      [1, 101, { product_id: 9, product_qty: 3, sequence: 10 }],
      [0, 0, { product_id: 11, product_qty: 1, sequence: 20 }],
      [2, 102],
    ],
  });
  assert.doesNotThrow(() => checkValues('purchase.order', 'write', v));
  assert.throws(() => p.poUpdateVals({ lines: [{ kind: 'note', text: 'x', lineId: 101 }, line(9, 1)] }, [{ id: 101, kind: null }]), /type/);
  assert.throws(() => p.poUpdateVals({ lines: [line(9, 1, { lineId: 999 })] }, []), /removed/);
});

test('the whitelist refuses other purchase fields and models', () => {
  assert.throws(() => checkValues('purchase.order', 'write', { partner_id: 3 }), /Refused/);
  assert.throws(() => checkValues('purchase.order', 'create', { partner_id: 3, order_line: [[0, 0, { taxes_id: [] }]] }), /Refused/);
  assert.throws(() => checkValues('stock.warehouse.orderpoint', 'write', { qty_multiple: 5 }), /Refused/);
  assert.doesNotThrow(() => checkValues('stock.warehouse.orderpoint', 'write', { product_min_qty: 5, product_max_qty: 9 }));
  // Sale lines still use their own list.
  assert.throws(() => checkValues('sale.order', 'write', { order_line: [[0, 0, { product_qty: 1 }]] }), /Refused/);
});

test('poStateAllows', () => {
  assert.equal(p.poStateAllows('po.update', 'draft'), true);
  assert.equal(p.poStateAllows('po.update', 'purchase'), false);
  assert.equal(p.poStateAllows('po.confirm', 'sent'), true);
  assert.equal(p.poStateAllows('po.cancel', 'purchase'), true);
  assert.equal(p.poStateAllows('po.cancel', 'done'), false);
  assert.equal(p.poStateAllows('po.draft', 'cancel'), true);
  assert.equal(p.poStateAllows('po.draft', 'draft'), false);
});

test('mayBuy: purchasing all + the switch, or the developer', () => {
  assert.equal(p.mayBuy({ developer: true }), true);
  assert.equal(p.mayBuy({ access: { purchasing: 'all', purchases: true } }), true);
  assert.equal(p.mayBuy({ access: { purchasing: 'all' } }), false);
  assert.equal(p.mayBuy({ access: { purchasing: 'none', purchases: true } }), false);
});

test('checkMinMax + planMinMax', () => {
  assert.throws(() => p.checkMinMax([]), /at least one/);
  assert.throws(() => p.checkMinMax([{ productId: 1, min: 5, max: 2 }]), /below/);
  assert.throws(() => p.checkMinMax([{ productId: 1, min: -1, max: 2 }]), /0 or more/);
  const items = p.checkMinMax([{ productId: 1, min: 10, max: 20 }, { productId: 2, min: 5, max: 5 }, { productId: 3, min: 1, max: 2 }, { productId: 1, min: 11, max: 20 }]);
  assert.equal(items.length, 3);
  const plan = p.planMinMax(items, [{ id: 50, productId: 1, min: 10, max: 20 }, { id: 51, productId: 2, min: 5, max: 5 }]);
  assert.deepEqual(plan, { writes: [{ id: 50, min: 11, max: 20 }], creates: [{ productId: 3, min: 1, max: 2 }], unchanged: 1 });
});
