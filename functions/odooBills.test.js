const test = require('node:test');
const assert = require('node:assert/strict');
const b = require('./odooBills');
const { checkValues } = require('./odoo');

const order = {
  id: 633, name: 'P00633', state: 'purchase', partner_id: [70, 'Vendor'], company_id: [1, 'Wood Panels Co'], currency_id: [150, 'SAR'],
  fiscal_position_id: [7, 'KSA'], payment_term_id: false,
};
const poLines = new Map([
  [501, { id: 501, product_id: [9, 'SW 002'], name: 'SW 002 18mm', product_uom: [1, 'Unit'], taxes_id: [51], discount: 5, display_type: false }],
  [502, { id: 502, product_id: false, name: 'Panels', display_type: 'line_section' }],
]);

test('billCreateVals from a PO: header from the order, lines linked to the order lines', () => {
  const v = b.billCreateVals({
    orderId: 633, billDate: '2026-12-18', dueDate: '2027-01-17', vendorRef: ' INV-88 ',
    lines: [{ poLineId: 501, qty: 2, price: 100 }, { description: 'Freight', qty: 1, price: 50 }],
  }, { order, poLines, billerId: 8 });
  assert.deepEqual(v, {
    move_type: 'in_invoice', partner_id: 70, company_id: 1, currency_id: 150, invoice_origin: 'P00633', fiscal_position_id: 7,
    invoice_date: '2026-12-18', ref: 'INV-88', invoice_date_due: '2027-01-17', invoice_user_id: 8,
    invoice_line_ids: [
      [0, 0, { product_id: 9, name: 'P00633: SW 002 18mm', quantity: 2, price_unit: 100, discount: 5, tax_ids: [[6, 0, [51]]], purchase_line_id: 501, sequence: 10, product_uom_id: 1 }],
      [0, 0, { quantity: 1, price_unit: 50, sequence: 20, name: 'Freight' }],
    ],
  });
  assert.doesNotThrow(() => checkValues('account.move', 'create', v));
});

test('billCreateVals: payment terms decide the due date; unconfirmed orders and foreign lines refused', () => {
  const v = b.billCreateVals({ billDate: '2026-12-18', dueDate: '2027-01-17', lines: [{ poLineId: 501, qty: 1, price: 1 }] },
    { order: { ...order, payment_term_id: [21, '30 Days'] }, poLines });
  assert.equal(v.invoice_payment_term_id, 21);
  assert.equal('invoice_date_due' in v, false);
  assert.throws(() => b.billCreateVals({ billDate: '2026-12-18', lines: [{ poLineId: 501, qty: 1, price: 1 }] }, { order: { ...order, state: 'draft' }, poLines }), /Confirm/);
  assert.throws(() => b.billCreateVals({ billDate: '2026-12-18', lines: [{ poLineId: 999, qty: 1, price: 1 }] }, { order, poLines }), /isn't on this/);
  assert.throws(() => b.billCreateVals({ billDate: '2026-12-18', lines: [{ poLineId: 502, qty: 1, price: 1 }] }, { order, poLines }), /product line/);
});

test('billCreateVals without a PO: vendor + company, products or descriptions', () => {
  const v = b.billCreateVals({ partnerId: 70, companyId: 4, billDate: '2026-12-18', lines: [{ productId: 9, qty: 3, price: 10 }] });
  assert.deepEqual(v, {
    move_type: 'in_invoice', partner_id: 70, company_id: 4, invoice_date: '2026-12-18', ref: false,
    invoice_line_ids: [[0, 0, { quantity: 3, price_unit: 10, sequence: 10, product_id: 9 }]],
  });
  assert.throws(() => b.billCreateVals({ partnerId: 0, companyId: 1, billDate: '2026-12-18', lines: [{ productId: 9, qty: 1, price: 1 }] }), /vendor/);
  assert.throws(() => b.billCreateVals({ partnerId: 7, companyId: 2, billDate: '2026-12-18', lines: [{ productId: 9, qty: 1, price: 1 }] }), /company/);
  assert.throws(() => b.billCreateVals({ partnerId: 7, companyId: 1, billDate: '2026-12-18', lines: [{ poLineId: 501, qty: 1, price: 1 }] }), /purchase order/);
});

test('checkBill refuses bad dates and lines', () => {
  const ok = { billDate: '2026-12-18', lines: [{ productId: 9, qty: 1, price: 1 }] };
  assert.doesNotThrow(() => b.checkBill(ok));
  assert.throws(() => b.checkBill({ ...ok, billDate: '' }), /bill date/);
  assert.throws(() => b.checkBill({ ...ok, dueDate: '2026-12-01' }), /before/);
  assert.throws(() => b.checkBill({ ...ok, lines: [] }), /at least one/);
  assert.throws(() => b.checkBill({ ...ok, lines: [{ productId: 9, qty: 0, price: 1 }] }), /quantity/);
  assert.throws(() => b.checkBill({ ...ok, lines: [{ productId: 9, qty: 1, price: -1 }] }), /price/);
  assert.throws(() => b.checkBill({ ...ok, lines: [{ qty: 1, price: 1 }] }), /product or type/);
  assert.throws(() => b.checkBill({ ...ok, lines: [{ poLineId: 5, qty: 1, price: 1 }, { poLineId: 5, qty: 1, price: 1 }] }), /twice/);
});

test('billUpdateVals: keeps, adds, removes lines of a draft', () => {
  const v = b.billUpdateVals({
    billDate: '2026-12-19', vendorRef: 'INV-9', dueDate: '2027-01-01',
    lines: [{ lineId: 11, qty: 4, price: 9.5 }, { description: 'Customs', qty: 1, price: 30 }],
  }, [11, 12], { hasTerms: true });
  assert.deepEqual(v, {
    invoice_date: '2026-12-19', ref: 'INV-9',
    invoice_line_ids: [
      [1, 11, { quantity: 4, price_unit: 9.5, sequence: 10 }],
      [0, 0, { quantity: 1, price_unit: 30, sequence: 20, name: 'Customs' }],
      [2, 12],
    ],
  });
  assert.doesNotThrow(() => checkValues('account.move', 'write', v));
  assert.throws(() => b.billUpdateVals({ billDate: '2026-12-19', lines: [{ lineId: 99, qty: 1, price: 1 }] }, [11]), /removed in Odoo/);
  assert.throws(() => b.billUpdateVals({ billDate: '2026-12-19', lines: [{ poLineId: 501, qty: 1, price: 1 }] }, [11]), /created/);
});

test('billStateAllows', () => {
  assert.equal(b.billStateAllows('bill.update', 'draft'), true);
  assert.equal(b.billStateAllows('bill.update', 'posted'), false);
  assert.equal(b.billStateAllows('bill.post', 'draft'), true);
  assert.equal(b.billStateAllows('bill.cancel', 'posted'), false);
  assert.equal(b.billStateAllows('bill.draft', 'posted', 'not_paid'), true);
  assert.equal(b.billStateAllows('bill.draft', 'posted', 'partial'), false);
  assert.equal(b.billStateAllows('bill.draft', 'cancel'), true);
});

test('mayBill: Purchasing all + the Vendor bills switch', () => {
  assert.equal(b.mayBill({ developer: true }), true);
  assert.equal(b.mayBill({ access: { purchasing: 'all', bills: true } }), true);
  assert.equal(b.mayBill({ access: { purchasing: 'all' } }), false);
  assert.equal(b.mayBill({ access: { purchasing: 'own', bills: true } }), false);
});

test('the writer refuses anything but vendor bills and bad line commands', () => {
  assert.throws(() => checkValues('account.move', 'create', { move_type: 'out_invoice' }), /only vendor bills/);
  assert.throws(() => checkValues('account.move', 'write', { state: 'posted' }), /state/);
  assert.throws(() => checkValues('account.move', 'write', { invoice_line_ids: [[5, 0, 0]] }), /bill line command/);
  assert.throws(() => checkValues('account.move', 'write', { invoice_line_ids: [[0, 0, { account_id: 3 }]] }), /account_id/);
  assert.throws(() => checkValues('account.move', 'write', { invoice_line_ids: [[0, 0, { tax_ids: [[4, 51]] }]] }), /tax command/);
});

const bill = {
  id: 82740, name: 'BILL/2026/12/0003', move_type: 'in_invoice', state: 'posted', partner_id: [70, 'Vendor'], company_id: [4, 'WPC Service Center'],
  currency_id: [150, 'SAR'], fiscal_position_id: false, invoice_payment_term_id: [33, 'On Credit'], invoice_origin: 'P00633',
};
const billLines = new Map([
  [9001, { id: 9001, name: 'P00633: SW 002 18mm', product_id: [9, 'SW 002'], quantity: 3, product_uom_id: [1, 'Unit'], tax_ids: [51], discount: 0, purchase_line_id: [501, 'x'] }],
]);

test('credit notes: from a PO, from a bill (reversed, at most its qty), free', () => {
  const fromPo = b.billCreateVals({ refund: true, billDate: '2026-12-18', lines: [{ poLineId: 501, qty: 1, price: 100 }] }, { order, poLines });
  assert.equal(fromPo.move_type, 'in_refund');
  assert.equal(fromPo.invoice_line_ids[0][2].purchase_line_id, 501);
  const fromBill = b.billCreateVals({ refund: true, billDate: '2026-12-18', vendorRef: 'CN-1', lines: [{ fromLineId: 9001, qty: 2, price: 90 }] },
    { source: bill, sourceLines: billLines });
  assert.deepEqual(fromBill, {
    move_type: 'in_refund', partner_id: 70, company_id: 4, currency_id: 150, reversed_entry_id: 82740, invoice_origin: 'P00633',
    invoice_payment_term_id: 33, invoice_date: '2026-12-18', ref: 'CN-1',
    invoice_line_ids: [[0, 0, { product_id: 9, name: 'P00633: SW 002 18mm', quantity: 2, price_unit: 90, discount: 0, tax_ids: [[6, 0, [51]]], sequence: 10, product_uom_id: 1, purchase_line_id: 501 }]],
  });
  assert.doesNotThrow(() => checkValues('account.move', 'create', fromBill));
  assert.throws(() => b.billCreateVals({ refund: true, billDate: '2026-12-18', lines: [{ fromLineId: 9001, qty: 4, price: 90 }] }, { source: bill, sourceLines: billLines }), /At most 3/);
  assert.throws(() => b.billCreateVals({ billDate: '2026-12-18', lines: [{ fromLineId: 9001, qty: 1, price: 90 }] }, { source: bill, sourceLines: billLines }), /Only a credit note/);
  assert.throws(() => b.billCreateVals({ refund: true, billDate: '2026-12-18', lines: [{ fromLineId: 9001, qty: 1, price: 1 }] }, { source: { ...bill, state: 'draft' }, sourceLines: billLines }), /confirmed vendor bill/);
  assert.throws(() => b.billCreateVals({ refund: true, partnerId: 70, companyId: 1, billDate: '2026-12-18', lines: [{ fromLineId: 9001, qty: 1, price: 1 }] }), /need the bill/);
  const free = b.billCreateVals({ refund: true, partnerId: 70, companyId: 1, billDate: '2026-12-18', lines: [{ description: 'Discount', qty: 1, price: 10 }] });
  assert.equal(free.move_type, 'in_refund');
  assert.throws(() => checkValues('account.move', 'create', { move_type: 'out_refund' }), /only vendor/);
});

test('a free bill takes the vendor\'s payment terms (no due date then)', () => {
  const v = b.billCreateVals({ partnerId: 70, companyId: 1, billDate: '2026-12-18', dueDate: '2027-01-17', lines: [{ description: 'Rent', qty: 1, price: 10 }] }, { vendorTermId: 21 });
  assert.equal(v.invoice_payment_term_id, 21);
  assert.equal('invoice_date_due' in v, false);
  const w = b.billCreateVals({ partnerId: 70, companyId: 1, billDate: '2026-12-18', dueDate: '2027-01-17', lines: [{ description: 'Rent', qty: 1, price: 10 }] });
  assert.equal(w.invoice_date_due, '2027-01-17');
});

test('bill files: own folder only; files on transfers and bills only', () => {
  const { checkPhotos } = require('./odooReceipts');
  assert.deepEqual(checkPhotos([{ path: 'erp_bill_files/u1/1_inv.pdf', name: 'inv.pdf' }], 'u1', { folder: 'erp_bill_files' }), [{ path: 'erp_bill_files/u1/1_inv.pdf', name: 'inv.pdf' }]);
  assert.throws(() => checkPhotos([{ path: 'erp_receive_photos/u1/1.jpg' }], 'u1', { folder: 'erp_bill_files' }), /Bad photo/);
  assert.throws(() => checkPhotos([], 'u1', { folder: 'erp_bill_files', required: true }), /No photos/);
  checkValues('ir.attachment', 'create', { name: 'inv.pdf', datas: 'x', res_model: 'account.move', res_id: 5, mimetype: 'application/pdf' });
  assert.equal(b.billStateAllows('bill.files', 'posted'), true);
  assert.equal(b.BILL_KINDS.includes('bill.files'), true);
});

test('billRightsText explains the read-only Accounting refusal', () => {
  const { billRightsText } = require('./odooBills');
  assert.match(billRightsText("Odoo: You don't have the access rights to post an invoice."), /only read Accounting/);
  assert.equal(billRightsText('Odoo: Something else'), 'Something else');
});
