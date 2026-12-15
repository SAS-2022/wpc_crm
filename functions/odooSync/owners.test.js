const test = require('node:test');
const assert = require('node:assert/strict');
const { ownerContext, ownersOf, withOwners, ownerChanges } = require('./owners');

const ctx = ownerContext({
  clients: [{ id: 'c1', assignedTo: 'exec1' }, { id: 'c2', assignedTo: 'kam1' }, { id: 'c3', assignedTo: null }],
  users: [
    { id: 'exec1', odooUserId: 7, kamId: 'kam1' },
    { id: 'exec2', odooUserId: 22, kamId: 'kam1' },
    { id: 'kam1', odooUserId: null, kamId: null },
  ],
});

test('ownersOf: client salesperson + linked Odoo salesperson; team adds their KAM', () => {
  assert.deepEqual(ownersOf({ clientId: 'c1', salespersonId: 22 }, ctx), { ownerIds: ['exec1', 'exec2'], teamIds: ['exec1', 'exec2', 'kam1'] });
  assert.deepEqual(ownersOf({ clientId: 'c1', salespersonId: 7 }, ctx), { ownerIds: ['exec1'], teamIds: ['exec1', 'kam1'] });
  // A KAM's own client: the KAM is owner and team.
  assert.deepEqual(ownersOf({ clientId: 'c2', salespersonId: null }, ctx), { ownerIds: ['kam1'], teamIds: ['kam1'] });
});

test('ownersOf: no client owner and no linked salesperson = nobody (only "all" sees it)', () => {
  assert.deepEqual(ownersOf({ clientId: 'c3', salespersonId: 99 }, ctx), { ownerIds: [], teamIds: [] });
  assert.deepEqual(ownersOf({}, ctx), { ownerIds: [], teamIds: [] });
});

test('withOwners: owners on the doc and on its `more` docs; extra keeps its keys', async () => {
  const spec = {
    id: 'x',
    read: async () => ({ rows: [{ id: 1 }], extra: { newest: '2026-12-15 10:00:00' } }),
    toDocs: (row) => ({ id: row.id, doc: { clientId: 'c1', salespersonId: 22 }, more: { erp_sale_report: { r: [1] } } }),
  };
  const wrapped = withOwners(spec, async () => ctx);
  const { rows, extra } = await wrapped.read(null, {});
  assert.equal(extra.newest, '2026-12-15 10:00:00');
  const out = wrapped.toDocs(rows[0], extra);
  assert.deepEqual(out.doc.ownerIds, ['exec1', 'exec2']);
  assert.deepEqual(out.more.erp_sale_report, { r: [1], ownerIds: ['exec1', 'exec2'], teamIds: ['exec1', 'exec2', 'kam1'] });
});

test('ownerChanges: only docs whose owners changed', () => {
  const docs = [
    { id: 'a', data: { clientId: 'c1', salespersonId: 7, ownerIds: ['exec1'], teamIds: ['exec1', 'kam1'] } },
    { id: 'b', data: { clientId: 'c1', salespersonId: 7, ownerIds: ['old'], teamIds: ['old'] } },
    { id: 'c', data: { clientId: 'c3' } },
  ];
  assert.deepEqual(ownerChanges(docs, ctx), [
    { id: 'b', data: { ownerIds: ['exec1'], teamIds: ['exec1', 'kam1'] } },
    { id: 'c', data: { ownerIds: [], teamIds: [] } },
  ]);
});
