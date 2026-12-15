const test = require('node:test');
const assert = require('node:assert/strict');
const { toOdooUsersDoc } = require('./users');

test('toOdooUsersDoc: internal users with counts, busiest first, OdooBot and company 2 left out, no logins', () => {
  const row = { id: 'odooUsers', users: [
    { id: 1, name: 'OdooBot', active: false, company_ids: [1], sale_team_id: false, login: '__system__' },
    { id: 22, name: 'Sami Mansour @ Sales', active: true, company_ids: [1, 4, 2], sale_team_id: [1, 'Sales'], login: 'sami@x' },
    { id: 23, name: 'Razan @ HR', active: false, company_ids: [1], sale_team_id: false },
    { id: 7, name: 'Eddy @ Sales', active: true, company_ids: [1, 4], sale_team_id: [1, 'Sales'] },
  ] };
  const out = toOdooUsersDoc(row, { orders: new Map([[7, 3836], [22, 851]]), invoices: new Map([[22, 10]]) });
  assert.equal(out.id, 'odooUsers');
  assert.deepEqual(out.doc.users.map((u) => u.id), [7, 22, 23]);
  assert.deepEqual(out.doc.users[1], { id: 22, name: 'Sami Mansour @ Sales', active: true, team: 'Sales', companyIds: [1, 4], orders: 851, invoices: 10 });
  assert.equal(out.doc.users[2].active, false);
  assert.equal(JSON.stringify(out).includes('login'), false);
});
