const test = require('node:test');
const assert = require('node:assert');
const { mayReceive, receiveWrites, validateContext, returnable, checkReturn, returnNoteText } = require('./odooReceipts');

test('mayReceive: developer, or Stock all + the switch', () => {
  assert.equal(mayReceive({ developer: true }), true);
  assert.equal(mayReceive({ access: { stock: 'all', receives: true } }), true);
  assert.equal(mayReceive({ access: { stock: 'all' } }), false);
  assert.equal(mayReceive({ access: { stock: 'none', receives: true } }), false);
  assert.equal(mayReceive(), false);
});

test('receiveWrites: every move written, short / over found', () => {
  const moves = [{ id: 1, demand: 10 }, { id: 2, demand: 5 }];
  const full = receiveWrites([{ moveId: 1, qty: 10 }, { moveId: 2, qty: 5 }], moves);
  assert.deepEqual(full.writes, [{ id: 1, quantity: 10, picked: true }, { id: 2, quantity: 5, picked: true }]);
  assert.equal(full.short, false);
  assert.equal(full.over, false);
  // A line left out = nothing received of it.
  const part = receiveWrites([{ moveId: 1, qty: 4 }], moves);
  assert.deepEqual(part.writes[1], { id: 2, quantity: 0, picked: false });
  assert.equal(part.short, true);
  assert.equal(receiveWrites([{ moveId: 1, qty: 12 }, { moveId: 2, qty: 5 }], moves).over, true);
});

test('receiveWrites: refuses bad input', () => {
  const moves = [{ id: 1, demand: 10 }];
  assert.throws(() => receiveWrites([], moves), /Nothing/);
  assert.throws(() => receiveWrites([{ moveId: 1, qty: -1 }], moves), /0 or more/);
  assert.throws(() => receiveWrites([{ moveId: 1, qty: '3' }], moves), /0 or more/);
  assert.throws(() => receiveWrites([{ moveId: 9, qty: 1 }], moves), /not on this receipt/);
  assert.throws(() => receiveWrites([{ moveId: 1, qty: 0 }], moves), /at least one/);
});

test('validateContext: backorder or not', () => {
  assert.deepEqual(validateContext({ a: 1 }, 7, true), { a: 1, skip_backorder: true, picking_ids_not_to_backorder: [] });
  assert.deepEqual(validateContext({}, 7, false), { skip_backorder: true, picking_ids_not_to_backorder: [7] });
});

test('returnable: received minus returned before', () => {
  const r = returnable([{ id: 1, received: 10 }, { id: 2, received: 4 }], new Map([[1, 3], [2, 9]]));
  assert.deepEqual(r, [{ id: 1, received: 10, left: 7 }, { id: 2, received: 4, left: 0 }]);
});

test('checkReturn: reason required, at most what is left, zero lines dropped', () => {
  const moves = [{ id: 1, left: 7 }, { id: 2, left: 0 }];
  const ok = checkReturn({ lines: [{ moveId: 1, qty: 2 }, { moveId: 2, qty: 0 }], reason: 'damaged', reasonNote: ' cracked ' }, moves);
  assert.deepEqual(ok, { lines: [{ moveId: 1, qty: 2 }], reason: 'damaged', note: 'cracked' });
  assert.throws(() => checkReturn({ lines: [{ moveId: 1, qty: 2 }] }, moves), /reason/);
  assert.throws(() => checkReturn({ lines: [{ moveId: 1, qty: 2 }], reason: 'other' }, moves), /why/);
  assert.throws(() => checkReturn({ lines: [{ moveId: 1, qty: 8 }], reason: 'damaged' }, moves), /At most 7/);
  assert.throws(() => checkReturn({ lines: [{ moveId: 2, qty: 1 }], reason: 'damaged' }, moves), /At most 0/);
  assert.throws(() => checkReturn({ lines: [{ moveId: 1, qty: 0 }], reason: 'damaged' }, moves), /at least one/);
  assert.throws(() => checkReturn({ lines: [{ moveId: 9, qty: 1 }], reason: 'damaged' }, moves), /not on this receipt/);
});

test('returnNoteText', () => {
  assert.equal(returnNoteText('wrongItem', 'Sent 18mm, ordered 8mm', 'Ahmed'),
    'Return reason: Wrong item\nSent 18mm, ordered 8mm\nReturned from WPC by Ahmed');
  assert.equal(returnNoteText('damaged', '', ''), 'Return reason: Damaged');
});

test('writer whitelist: return wizard lines only quantity / to_refund, command 1', () => {
  const { checkValues } = require('./odoo');
  checkValues('stock.return.picking', 'write', { product_return_moves: [[1, 5, { quantity: 2, to_refund: true }]] });
  assert.throws(() => checkValues('stock.return.picking', 'write', { product_return_moves: [[0, 0, { quantity: 2 }]] }), /command/);
  assert.throws(() => checkValues('stock.return.picking', 'write', { product_return_moves: [[1, 5, { product_id: 3 }]] }), /product_id/);
  assert.throws(() => checkValues('stock.picking', 'write', { state: 'done' }), /state/);
  checkValues('stock.picking', 'write', { note: 'x' });
});

test('own warehouse: empty = all, else only the listed ids; developer always', () => {
  const r = require('./odooReceipts');
  assert.equal(r.warehouseAllowed({ access: {} }, 8), true);
  assert.equal(r.warehouseAllowed({ access: { warehouses: [] } }, 8), true);
  assert.equal(r.warehouseAllowed({ access: { warehouses: [8] } }, 8), true);
  assert.equal(r.warehouseAllowed({ access: { warehouses: [8] } }, 1), false);
  assert.equal(r.warehouseAllowed({ access: { warehouses: [8] } }, null), false);
  assert.equal(r.warehouseAllowed({ developer: true, access: { warehouses: [8] } }, 1), true);
});

test('photos: only the sender\'s own folder, at most 10', () => {
  const r = require('./odooReceipts');
  assert.deepEqual(r.checkPhotos(undefined, 'u1'), []);
  assert.throws(() => r.checkPhotos([], 'u1', { required: true }));
  assert.deepEqual(r.checkPhotos([{ path: 'erp_receive_photos/u1/1_a.jpg', name: 'a.jpg' }], 'u1'),
    [{ path: 'erp_receive_photos/u1/1_a.jpg', name: 'a.jpg' }]);
  assert.equal(r.checkPhotos([{ path: 'erp_receive_photos/u1/1_b.jpg' }], 'u1')[0].name, '1_b.jpg');
  assert.throws(() => r.checkPhotos([{ path: 'erp_receive_photos/u2/1_a.jpg' }], 'u1'));
  assert.throws(() => r.checkPhotos([{ path: 'erp_receive_photos/u1/../u2/a.jpg' }], 'u1'));
  assert.throws(() => r.checkPhotos([{ path: 'erp_receive_photos/u1/x/a.jpg' }], 'u1'));
  assert.throws(() => r.checkPhotos([{ path: 'clients/c/a.jpg' }], 'u1'));
  assert.throws(() => r.checkPhotos(Array.from({ length: 11 }, (_, i) => ({ path: `erp_receive_photos/u1/${i}.jpg` })), 'u1'));
});

test('writer: attachments only on transfers', () => {
  const { checkValues } = require('./odoo');
  checkValues('ir.attachment', 'create', { name: 'a.jpg', datas: 'x', res_model: 'stock.picking', res_id: 5, mimetype: 'image/jpeg' });
  assert.throws(() => checkValues('ir.attachment', 'create', { name: 'a', datas: 'x', res_model: 'res.partner', res_id: 5 }), /transfers/);
  assert.throws(() => checkValues('ir.attachment', 'create', { name: 'a', datas: 'x', res_model: 'stock.picking', res_id: 5, public: true }), /field/);
  assert.throws(() => checkValues('ir.attachment', 'write', { name: 'b' }));
});

test('receiveWrites skips 0 on cancelled moves, refuses a quantity there', () => {
  const open = [{ id: 1, demand: 49 }, { id: 4, demand: 300 }];
  const r = receiveWrites([{ moveId: 1, qty: 49 }, { moveId: 2, qty: 0 }, { moveId: 4, qty: 300 }], open, [2, 3]);
  assert.deepEqual(r.writes.map((w) => w.id), [1, 4]);
  assert.equal(r.short, false);
  assert.throws(() => receiveWrites([{ moveId: 2, qty: 5 }], open, [2]), /cancelled or done/);
  assert.throws(() => receiveWrites([{ moveId: 9, qty: 0 }, { moveId: 1, qty: 1 }], open, [2]), /not on this receipt/);
});
