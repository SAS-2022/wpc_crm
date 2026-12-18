const test = require('node:test');
const assert = require('node:assert');
const c = require('./odooClients');

const client = {
  id: 'c1', name: 'Al Noor Furniture Co', clientType: 'company', vat: '310123456700003', companyId: '1010123456',
  phone: '0112345678', mobile: '0501234567', email: 'info@alnoor.sa', address: 'King Fahd Rd, Olaya', city: 'الرياض',
  lat: 24.7, lng: 46.6, contactPerson: 'Ahmed', assignedTo: 'u1',
};

test('values for a new customer', () => {
  const { vals, skipped } = c.partnerVals(client, { stateIds: { RUH: 1644 }, countryId: 192, salespersonId: 7, create: true });
  assert.deepStrictEqual(skipped, []);
  assert.strictEqual(vals.customer_rank, 1);
  assert.strictEqual(vals.is_company, true);
  assert.strictEqual(vals.vat, '310123456700003');
  assert.strictEqual(vals.company_registry, '1010123456');
  assert.strictEqual(vals.l10n_sa_additional_identification_scheme, 'CRN');
  assert.strictEqual(vals.state_id, 1644);
  assert.strictEqual(vals.country_id, 192);
  assert.strictEqual(vals.user_id, 7);
  assert.strictEqual(vals.street, 'King Fahd Rd, Olaya');
  assert.strictEqual(vals.x_studio_google_pin, 'https://maps.google.com/?q=24.7,46.6');
  assert.ok(!('supplier_rank' in vals));
});

test('blanks left out on create, false on update; bad values skipped', () => {
  const bare = { name: 'X', clientType: 'individual', vat: '123', email: 'bad@', companyId: '12' };
  const create = c.partnerVals(bare, { create: true });
  assert.strictEqual(create.vals.is_company, false);
  assert.ok(!('vat' in create.vals) && !('phone' in create.vals) && !('email' in create.vals));
  assert.deepStrictEqual(create.skipped.map((s) => s.field), ['vat', 'companyId', 'email']);
  const upd = c.partnerVals({ name: 'X' });
  assert.strictEqual(upd.vals.phone, false);
  assert.strictEqual(upd.vals.vat, false);
  assert.ok(!('user_id' in upd.vals), 'owner without Odoo user leaves the salesperson');
  assert.throws(() => c.partnerVals({ name: ' ' }), /no name/);
});

test('city to state', () => {
  assert.strictEqual(c.stateCodeOf('Riyadh'), 'RUH');
  assert.strictEqual(c.stateCodeOf('جدة'), 'JED');
  assert.strictEqual(c.stateCodeOf('Al Khobar'), 'ALK');
  assert.strictEqual(c.stateCodeOf('الأحساء'), 'ALH');
  assert.strictEqual(c.stateCodeOf('Nowhere'), null);
  assert.strictEqual(c.stateCodeOf(''), null);
});

test('changed fields and what they send', () => {
  const after = { ...client, phone: '0119999999', lastVisitAt: 5 };
  assert.deepStrictEqual(c.changedClientFields(client, after), ['phone']);
  assert.deepStrictEqual(c.changedClientFields(client, { ...client, lastVisitAt: 9 }), []);
  assert.deepStrictEqual(c.odooFieldsOf(['city', 'lat']).sort(),
    ['city', 'partner_latitude', 'partner_longitude', 'state_id', 'x_studio_google_pin'].sort());
  const { vals } = c.partnerVals({ ...client, phone: '' });
  assert.deepStrictEqual(c.pick(vals, c.odooFieldsOf(['phone'])), { phone: false });
});

test('a push sends only set values that differ', () => {
  const { vals } = c.partnerVals({ name: 'A', phone: '011', city: 'Riyadh' }, { stateIds: { RUH: 1644 } });
  const partner = { name: 'A', phone: '022', city: false, state_id: [1644, 'Riyadh'], email: 'x@y.com' };
  assert.deepStrictEqual(c.differingVals(vals, partner), { is_company: true, phone: '011', city: 'Riyadh' });
});

const p = (id, name, more = {}) => ({ id, name, active: true, parent_id: false, company_id: false, ...more });

test('find: one name hit links, VAT decides between names, none creates', () => {
  const partners = [p(1, 'Al Noor Furniture'), p(2, 'Other Co', { vat: '310123456700003' }), p(3, 'Al Noor Furniture Est', { parent_id: [1, 'x'] })];
  const r = c.findPartner(client, partners);
  assert.strictEqual(r.status, 'matched');
  assert.strictEqual(r.partnerId, 1);
  const byVat = c.findPartner({ ...client, name: 'Something else' }, partners);
  assert.deepStrictEqual([byVat.status, byVat.partnerId, byVat.via], ['matched', 2, ['vat']]);
  assert.strictEqual(c.findPartner({ id: 'z', name: 'Brand new' }, partners).status, 'none');
});

test('find: several wait for a person; one taken by another client waits too', () => {
  const partners = [p(1, 'Al Noor Furniture'), p(2, 'Al-Noor furniture co.')];
  const r = c.findPartner({ id: 'c1', name: 'Al Noor Furniture' }, partners);
  assert.strictEqual(r.status, 'several');
  assert.deepStrictEqual(r.candidates.map((x) => x.id), [1, 2]);
  const t = c.findPartner({ id: 'c1', name: 'Unique Name' }, [p(5, 'Unique Name')], new Map([[5, 'other']]));
  assert.strictEqual(t.status, 'several');
  assert.deepStrictEqual(t.taken, [{ id: 5, name: 'Unique Name', clientId: 'other' }]);
  const own = c.findPartner({ id: 'c1', name: 'Unique Name' }, [p(5, 'Unique Name')], new Map([[5, 'c1']]));
  assert.strictEqual(own.status, 'matched');
});

test('every value sent is allowed by the writer', () => {
  const { checkValues } = require('./odoo');
  const { vals } = c.partnerVals(client, { stateIds: { RUH: 1644 }, countryId: 192, salespersonId: 7, create: true });
  assert.doesNotThrow(() => checkValues('res.partner', 'create', vals));
  const upd = c.partnerVals(client, { stateIds: { RUH: 1644 }, countryId: 192, salespersonId: 7 }).vals;
  assert.doesNotThrow(() => checkValues('res.partner', 'write', upd));
});

test('nightly plan', () => {
  const partners = [p(1, 'Linked Live'), p(2, 'Match Me'), p(3, 'Twin'), p(4, 'Twin Co'), p(5, 'Old Test Link')];
  const clients = [
    { id: 'a', name: 'Has test link' }, { id: 'b', name: 'Linked Live' }, { id: 'c', name: 'Match Me' },
    { id: 'd', name: 'Twin' }, { id: 'e', name: 'Brand New' }, { id: 'f', name: '' }, { id: 'g', name: 'Gone Away' },
    { id: 'h', name: 'Match Me' }, // the same contact was just linked to c → waits
  ];
  const plan = c.planClients({
    clients,
    testLinks: new Map([['a', { partnerId: 5 }], ['g', { partnerId: 99 }]]),
    liveLinks: new Map([['b', [1, 777]]]), // 777 isn't on the copy
    testIds: new Set([1, 2, 3, 4, 5]),
    index: c.partnerIndex(partners),
  });
  assert.deepStrictEqual(plan.onOdoo, [{ clientId: 'a', partnerId: 5 }]);
  assert.deepStrictEqual(plan.gone, [{ clientId: 'g', partnerId: 99 }]);
  assert.deepStrictEqual(plan.linkLive, [{ clientId: 'b', partnerId: 1 }]);
  assert.deepStrictEqual(plan.linkMatch.map((x) => [x.clientId, x.partnerId]), [['c', 2]]);
  assert.deepStrictEqual(plan.several.map((x) => x.clientId), ['d', 'h']);
  assert.deepStrictEqual(plan.several[1].taken.map((t) => t.clientId), ['c']);
  assert.deepStrictEqual(plan.create.map((x) => x.clientId), ['e', 'g']);
  assert.deepStrictEqual(plan.noName, [{ clientId: 'f' }]);
});
