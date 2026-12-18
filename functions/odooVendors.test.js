const test = require('node:test');
const assert = require('node:assert/strict');
const v = require('./odooVendors');
const { checkValues } = require('./odoo');

test('checkVendor cleans the form and refuses bad input', () => {
  const c = v.checkVendor({ name: '  Al  Noor   Trading ', vat: '300 1234 5678 9003', country: 'sa', currency: 'sar', email: ' A@B.COM ' });
  assert.equal(c.name, 'Al Noor Trading');
  assert.equal(c.vat, '300123456789003');
  assert.equal(c.country, 'SA');
  assert.equal(c.currency, 'SAR');
  assert.equal(c.email, 'a@b.com');
  assert.equal(c.isCompany, true);
  assert.throws(() => v.checkVendor({ name: 'x' }), /name/);
  assert.throws(() => v.checkVendor({ name: 'Al Noor', vat: '123', country: 'SA' }), /15 digits/);
  assert.doesNotThrow(() => v.checkVendor({ name: 'Cleaf SpA', vat: 'IT 01234567890', country: 'IT' }));
  assert.throws(() => v.checkVendor({ name: 'Al Noor', email: 'nope' }), /email/);
  assert.throws(() => v.checkVendor({ name: 'Al Noor', currency: 'GBP' }), /currency/);
});

test('vendorVals: supplier on create, every field on update (cleared = false)', () => {
  const c = v.checkVendor({ name: 'Al Noor', vat: '300123456789003', country: 'SA', notes: 'Pays by\ntransfer' });
  const create = v.vendorVals(c, { countryId: 192, currencyId: 150 });
  assert.equal(create.supplier_rank, 1);
  assert.equal(create.country_id, 192);
  assert.equal(create.property_purchase_currency_id, 150);
  assert.equal(create.phone, false);
  assert.match(create.comment, /Pays by/);
  assert.doesNotThrow(() => checkValues('res.partner', 'create', create));
  const update = v.vendorVals(c, { create: false });
  assert.equal('supplier_rank' in update, false);
  assert.equal(update.country_id, false);
  assert.doesNotThrow(() => checkValues('res.partner', 'write', update));
});

test('the writer refuses a contact that isn\'t a vendor', () => {
  assert.throws(() => checkValues('res.partner', 'create', { name: 'X' }), /only a vendor or a customer/);
  assert.throws(() => checkValues('res.partner', 'create', { name: 'X', supplier_rank: 1, customer_rank: 1 }), /only a vendor or a customer/);
  assert.doesNotThrow(() => checkValues('res.partner', 'create', { name: 'X', customer_rank: 1, user_id: 7, x_studio_google_pin: 'p' }));
  assert.throws(() => checkValues('res.partner', 'write', { company_id: 1 }), /Refused/);
  assert.throws(() => checkValues('res.partner', 'write', { customer_rank: 1 }), /customer_rank/);
});

test('nameKey ignores case, punctuation, Arabic forms and company words', () => {
  assert.equal(v.nameKey('Al-Noor Trading Co.'), v.nameKey('al noor'));
  assert.equal(v.nameKey('شركة الناب المضيء التجارية'), v.nameKey('الناب المضيء'));
  assert.equal(v.nameKey('مؤسسة النور'), v.nameKey('مؤسسه النور'));
});

test('findDuplicate: VAT, then CR, then name; skips the vendor itself', () => {
  const contacts = [
    { id: 1, name: 'Other Name', vat: '300123456789003', cr: '' },
    { id: 2, name: 'Al Noor Trading', vat: '', cr: '1010920813' },
  ];
  assert.deepEqual(v.findDuplicate({ name: 'New', vat: '300123456789003', cr: '' }, contacts), { id: 1, name: 'Other Name', why: 'vat' });
  assert.deepEqual(v.findDuplicate({ name: 'New', vat: '', cr: '1010920813' }, contacts), { id: 2, name: 'Al Noor Trading', why: 'cr' });
  assert.deepEqual(v.findDuplicate({ name: 'AL NOOR co.', vat: '', cr: '' }, contacts), { id: 2, name: 'Al Noor Trading', why: 'name' });
  assert.equal(v.findDuplicate({ name: 'Al Noor', vat: '', cr: '' }, contacts, { selfId: 2 }), null);
  assert.equal(v.findDuplicate({ name: 'Different', vat: '', cr: '' }, contacts), null);
});

test('searchWord picks the longest meaningful word', () => {
  assert.equal(v.searchWord('Al Noor Trading Company'), 'noor');
  assert.equal(v.searchWord('شركة الناب المضيء'), 'المضيء');
});

test('VAT and CR: Saudi lengths, foreign letters and digits', () => {
  const { checkVendor } = require('./odooVendors');
  const sa = { name: 'Vendor', country: 'SA' };
  assert.equal(checkVendor({ ...sa, vat: '300000000000003', cr: '1010123456' }).cr, '1010123456');
  assert.throws(() => checkVendor({ ...sa, vat: '3000000000000033' }), /15 digits/);
  assert.throws(() => checkVendor({ ...sa, cr: '101012345' }), /10 digits/);
  assert.throws(() => checkVendor({ ...sa, cr: '10101234567' }), /10 digits/);
  const de = checkVendor({ name: 'Vendor', country: 'DE', vat: 'de 123 456 789', cr: 'HRB-12345' });
  assert.equal(de.vat, 'DE123456789');
  assert.equal(de.cr, 'HRB12345');
  assert.throws(() => checkVendor({ name: 'Vendor', country: 'DE', vat: 'X'.repeat(21) }), /5 to 20/);
});

test('phones: Saudi numbers to +966, foreign need the code', () => {
  const { cleanPhone, checkVendor } = require('./odooVendors');
  assert.equal(cleanPhone('050 123 4567', 'SA'), '+966501234567');
  assert.equal(cleanPhone('+966 50 123 4567', 'SA'), '+966501234567');
  assert.equal(cleanPhone('00966501234567', 'AE'), '+966501234567');
  assert.equal(cleanPhone('011 234 5678', 'SA'), '+966112345678');
  assert.equal(cleanPhone('920012345', 'SA'), '920012345');
  assert.equal(cleanPhone('8001234567', 'SA'), '8001234567');
  assert.equal(cleanPhone('+971 4 123 4567', 'SA'), '+97141234567');
  assert.throws(() => cleanPhone('04 123 4567', 'AE'), /PHONE_CODE/);
  assert.throws(() => cleanPhone('0501234', 'SA'), /PHONE_BAD/);
  assert.throws(() => cleanPhone('011 234 5678', 'SA', { mobileOnly: true }), /MOBILE_BAD/);
  assert.throws(() => checkVendor({ name: 'Vendor', country: 'SA', mobile: '0112345678' }), /05X/);
  assert.throws(() => checkVendor({ name: 'Vendor', country: 'CN', phone: '1234' }), /country code/);
});

test('email check', () => {
  const { checkVendor } = require('./odooVendors');
  assert.equal(checkVendor({ name: 'Vendor', email: ' Sales@Vendor.com.sa ' }).email, 'sales@vendor.com.sa');
  for (const bad of ['a@b', 'a b@c.com', 'a@@c.com', 'a@c..com', '.a@c.com', 'a@c.c', 'a@-c.com']) {
    assert.throws(() => checkVendor({ name: 'Vendor', email: bad }), /email/, bad);
  }
});

test('bank: IBAN checked, Saudi bank filled in, holder = vendor', () => {
  const { checkBank, ibanValid } = require('./odooVendors');
  assert.equal(ibanValid('SA8255000000000R12133001'), false);
  // Real ones in Odoo (letters inside the Saudi account part too).
  for (const i of ['SA82550000000R1213300188', 'SA1480000349608013206438', 'SA8005000068207205523000']) assert.equal(ibanValid(i), true, i);
  const iban = 'SA0380000000608010167519'; // standard Al Rajhi example
  assert.equal(ibanValid(iban), true);
  const b = checkBank({ account: 'sa03 8000 0000 6080 1016 7519' }, { country: 'SA', name: 'Vendor' });
  assert.deepEqual(b, { account: iban, bankName: 'Al Rajhi Bank', bic: 'RJHISARI', holder: 'Vendor' });
  assert.throws(() => checkBank({ account: 'SA0380000000608010167518' }, { country: 'SA', name: 'V' }), /Saudi IBAN/);
  assert.throws(() => checkBank({ account: '123456789' }, { country: 'SA', name: 'V' }), /Saudi IBAN/);
  assert.equal(checkBank({ account: '' }, { country: 'SA', name: 'V' }), null);
  assert.throws(() => checkBank({ bankName: 'X' }, { country: 'SA', name: 'V' }), /IBAN or account/);
  const cn = checkBank({ account: '6222 0212 3456 7890', bankName: 'ICBC', bic: 'ICBKCNBJ' }, { country: 'CN', name: 'V' });
  assert.equal(cn.account, '6222021234567890');
  assert.throws(() => checkBank({ account: '6222021234567890', bic: 'ICB' }, { country: 'CN', name: 'V' }), /SWIFT/);
  assert.equal(ibanValid('DE89370400440532013000'), true);
});

test('writer: bank accounts add / change only', () => {
  const { checkValues } = require('./odoo');
  checkValues('res.partner', 'write', { bank_ids: [[0, 0, { acc_number: 'X', acc_holder_name: 'Y', bank_id: 3 }]] });
  checkValues('res.partner', 'write', { bank_ids: [[1, 5, { acc_number: 'X' }]] });
  assert.throws(() => checkValues('res.partner', 'write', { bank_ids: [[2, 5]] }), /bank account command/);
  assert.throws(() => checkValues('res.partner', 'write', { bank_ids: [[0, 0, { allow_out_payment: true }]] }), /bank account field/);
  checkValues('res.bank', 'create', { name: 'ICBC', bic: 'ICBKCNBJ', country: 5 });
});

test('payment terms per company', () => {
  const { checkVendor } = require('./odooVendors');
  assert.deepEqual(checkVendor({ name: 'Vendor', paymentTerms: { 1: 21, 4: null } }).paymentTerms, { 1: 21, 4: null });
  assert.deepEqual(checkVendor({ name: 'Vendor' }).paymentTerms, {});
  assert.throws(() => checkVendor({ name: 'Vendor', paymentTerms: { 2: 21 } }), /payment terms/);
  assert.throws(() => checkVendor({ name: 'Vendor', paymentTerms: { 1: 'x' } }), /payment terms/);
  checkValues('res.partner', 'write', { property_supplier_payment_term_id: 21 });
  const { poCreateVals } = require('./odooPurchases');
  const po = poCreateVals({ partnerId: 70, companyId: 1, lines: [{ productId: 9, qty: 1 }] }, { termId: 21 });
  assert.equal(po.payment_term_id, 21);
  checkValues('purchase.order', 'create', po);
});
