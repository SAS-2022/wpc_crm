const test = require('node:test');
const assert = require('node:assert');
const { matchReport } = require('./odooMatch');
const { odooClient } = require('./odoo');

const partner = (id, o = {}) => ({ id, name: `P${id}`, active: true, parent_id: false, company_id: false, ...o });

const clients = [
  { id: 'a', name: 'Al Noor Furniture Co', vat: '300000000000003', companyId: '1010000001', phone: '0501111111' },
  { id: 'b', name: 'Al Noor Furniture', vat: '300000000000099', companyId: '1010000002', phone: '0502222222' },
  { id: 'c', name: 'Riyadh Wood', aliases: ['خشب الرياض'], vat: '311111111111113', mobile: '+966 50 333 3333' },
  { id: 'd', name: 'Desert Decor', contacts: [{ name: 'Sami', mobile: '0554444444' }] },
  { id: 'e', name: 'Twin One', vat: '322222222222223', companyId: '2020000001' },
  { id: 'f', name: 'Twin Two', vat: '322222222222223', companyId: '2020000002' },
];

test('a single name match decides', () => {
  const r = matchReport([partner(1, { name: 'riyadh  wood' })], clients);
  assert.deepStrictEqual(r.rows.matched.map((m) => [m.clientId, m.via]), [['c', ['name']]]);
});

test('aliases and Arabic letter forms count as names', () => {
  const r = matchReport([partner(1, { name: 'خشب الرياض' })], clients);
  assert.strictEqual(r.rows.matched[0].clientId, 'c');
});

test('two clients with the same name: VAT chooses', () => {
  const r = matchReport([partner(1, { name: 'Al Noor Furniture Est', vat: '300000000000099' })], clients);
  assert.deepStrictEqual(r.rows.matched.map((m) => [m.clientId, m.via]), [['b', ['name', 'vat']]]);
});

test('same name, no VAT on the contact: CR chooses, then phone', () => {
  let r = matchReport([partner(1, { name: 'Al Noor Furniture', company_registry: '1010000001' })], clients);
  assert.deepStrictEqual(r.rows.matched.map((m) => [m.clientId, m.via]), [['a', ['name', 'cr']]]);
  r = matchReport([partner(2, { name: 'Al Noor Furniture', phone: '+966502222222' })], clients);
  assert.deepStrictEqual(r.rows.matched.map((m) => [m.clientId, m.via]), [['b', ['name', 'phone']]]);
});

test('same name and nothing else: several possible', () => {
  const r = matchReport([partner(1, { name: 'Al Noor Furniture' })], clients);
  assert.strictEqual(r.rows.several.length, 1);
  assert.deepStrictEqual(r.rows.several[0].candidates.map((c) => c.clientId).sort(), ['a', 'b']);
});

test('no name match: VAT, then CR among the VAT matches', () => {
  let r = matchReport([partner(1, { name: 'Other name', vat: '311111111111113' })], clients);
  assert.deepStrictEqual(r.rows.matched.map((m) => [m.clientId, m.via]), [['c', ['vat']]]);
  r = matchReport([partner(2, { name: 'Twins', vat: '322222222222223', company_registry: '2020000002' })], clients);
  assert.deepStrictEqual(r.rows.matched.map((m) => [m.clientId, m.via]), [['f', ['vat', 'cr']]]);
});

test('Saudi CRN identification counts as CR', () => {
  const r = matchReport([partner(1, { name: 'X', l10n_sa_additional_identification_scheme: 'CRN',
    l10n_sa_additional_identification_number: '2020000001' })], clients);
  assert.strictEqual(r.rows.matched[0].clientId, 'e');
});

test('phone matches contacts of a client too', () => {
  const r = matchReport([partner(1, { name: 'Zzz', mobile: '00966554444444' })], clients);
  assert.deepStrictEqual(r.rows.matched.map((m) => [m.clientId, m.via]), [['d', ['phone']]]);
});

test('a step that narrows to nothing is skipped', () => {
  // Same name as a and b, VAT matches neither, CR picks a.
  const r = matchReport([partner(1, { name: 'Al Noor Furniture', vat: '399999999999993', company_registry: '1010000001' })], clients);
  assert.deepStrictEqual(r.rows.matched.map((m) => [m.clientId, m.via]), [['a', ['name', 'cr']]]);
  assert.deepStrictEqual(r.rows.matched[0].differs, ['vat']);
});

test('archived, old company and child contacts are left out', () => {
  const r = matchReport([
    partner(1, { name: 'Riyadh Wood', active: false }),
    partner(2, { name: 'Riyadh Wood', company_id: [2, 'DONT USE - SC'] }),
    partner(3, { name: 'Sami', parent_id: [9, 'Desert Decor'] }),
    partner(4, { name: 'Riyadh Wood', company_id: [1, 'Wood Panels Co'] }),
  ], clients);
  assert.deepStrictEqual(r.odoo.skipped, { archived: 1, oldCompany: 1, childContact: 1, noName: 0 });
  assert.strictEqual(r.odoo.matched, 1);
});

test('counts on both sides', () => {
  const r = matchReport([
    partner(1, { name: 'Riyadh Wood' }), partner(2, { name: 'Riyadh Wood Co' }),
    partner(3, { name: 'Nobody', customer_rank: 1 }),
  ], clients);
  assert.strictEqual(r.odoo.matched, 2);
  assert.strictEqual(r.odoo.unmatched, 1);
  assert.strictEqual(r.odoo.unmatchedCustomers, 1);
  assert.strictEqual(r.crm.matched, 1);
  assert.strictEqual(r.crm.matchedBySeveral, 1);
  assert.strictEqual(r.crm.unmatched, 5);
  assert.strictEqual(r.rows.matched[0].sharedWith, 1);
});

test('the Odoo client refuses anything but reads', async () => {
  const odoo = odooClient({ login: 'x', apiKey: 'y', fetchFn: () => { throw new Error('no network in tests'); } });
  for (const m of ['create', 'write', 'unlink']) {
    await assert.rejects(() => odoo.call('res.partner', m, [[1]]), /not read-only/);
  }
});
