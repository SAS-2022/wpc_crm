const test = require('node:test');
const assert = require('node:assert');
const a = require('./waAccess');

const users = {
  sami: { role: 'sales_exec', active: true, kamId: 'eddy' },
  eddy: { role: 'kam', active: true },
  ali: { role: 'sales_exec', extraRoles: ['kam'], active: true, kamId: 'ibrahim' },
  ibrahim: { role: 'kam', active: false },
  under: { role: 'sales_exec', active: true, kamId: 'ali' },
  worker: { role: 'worker', active: true },
};

test('a number is seen by its owner and their KAM', () => {
  assert.deepStrictEqual(a.waAccess('sami', users), { ownerId: 'sami', viewerIds: ['eddy', 'sami'] });
  assert.deepStrictEqual(a.waAccess('eddy', users), { ownerId: 'eddy', viewerIds: ['eddy'] });
  assert.deepStrictEqual(a.waAccess('under', users).viewerIds, ['ali', 'under'], 'KAM as an extra role');
  assert.deepStrictEqual(a.waAccess('ali', users).viewerIds, ['ali'], 'an inactive KAM does not');
  assert.deepStrictEqual(a.waAccess(null, users), { ownerId: null, viewerIds: [] });
  assert.deepStrictEqual(a.waAccess('gone', users).viewerIds, ['gone']);
});

test('the KAM reads, only the owner writes; managers both', () => {
  const n = a.waAccess('sami', users);
  const sales = (uid) => ({ uid, manager: false, sales: true });
  assert.ok(a.mayRead(sales('sami'), n) && a.mayWrite(sales('sami'), n));
  assert.ok(a.mayRead(sales('eddy'), n) && !a.mayWrite(sales('eddy'), n));
  assert.ok(!a.mayRead(sales('ali'), n) && !a.mayWrite(sales('ali'), n));
  assert.ok(!a.mayRead({ uid: 'sami', manager: false, sales: false }, n), 'no longer in sales');
  assert.ok(a.mayWrite({ uid: 'gm', manager: true }, undefined));
  assert.ok(!a.mayWrite(sales('sami'), undefined), 'number without an owner');
});

test('who is in the sales team', () => {
  assert.ok(a.isWaSales(users.sami) && a.isWaSales(users.eddy));
  assert.ok(!a.isWaSales(users.ibrahim) && !a.isWaSales(users.worker) && !a.isWaSales(undefined));
});

test('only changes that matter', () => {
  assert.ok(a.userAffectsWa({ kamId: 'x' }, { kamId: 'y' }));
  assert.ok(a.userAffectsWa({ kamId: 'x' }, null));
  assert.ok(!a.userAffectsWa({ name: 'a', kamId: null }, { name: 'b' }));
  assert.ok(a.sameAccess({ ownerId: 'sami', viewerIds: ['eddy', 'sami'] }, a.waAccess('sami', users)));
  assert.ok(!a.sameAccess({ ownerId: 'sami' }, a.waAccess('sami', users)));
  assert.ok(!a.sameAccess({}, a.waAccess(null, users)), 'a chat from before gets its empty list');
});
