const test = require('node:test');
const assert = require('node:assert/strict');
const l = require('./odooLanded');
const pay = require('./odooVendorPayments');
const { checkValues } = require('./odoo');

test('mayLand: Purchasing all + the Landed costs switch, or the developer', () => {
  assert.equal(l.mayLand({ access: { purchasing: 'all', landed: true } }), true);
  assert.equal(l.mayLand({ access: { purchasing: 'all' } }), false);
  assert.equal(l.mayLand({ access: { purchasing: 'none', landed: true } }), false);
  assert.equal(l.mayLand({ developer: true }), true);
});

test('checkLanded: transfers required, ids cleaned, update lines checked', () => {
  assert.throws(() => l.checkLanded({ billId: 5, date: '2026-12-19', receiptIds: [] }), /received transfer/);
  assert.throws(() => l.checkLanded({ date: '2026-12-19', receiptIds: [1] }), /bill/);
  assert.throws(() => l.checkLanded({ billId: 5, date: '19/12', receiptIds: [1] }), /date/);
  const c = l.checkLanded({ billId: 5, date: '2026-12-19', receiptIds: [3, 3, 4], description: '  SW 5x40  ' });
  assert.deepEqual(c, { date: '2026-12-19', receiptIds: [3, 4], poIds: [], description: 'SW 5x40', lines: [] });
  assert.throws(() => l.checkLanded({ date: '2026-12-19', receiptIds: [1], lines: [{ lineId: 9, amount: 10, split: 'magic' }] }, { update: true }), /split/);
  assert.throws(() => l.checkLanded({ date: '2026-12-19', receiptIds: [1], lines: [{ lineId: 9, amount: -1, split: 'equal' }] }, { update: true }), /amount/);
  const u = l.checkLanded({ date: '2026-12-19', receiptIds: [1], lines: [{ lineId: 9, amount: 10.456, split: 'by_quantity' }] }, { update: true });
  assert.deepEqual(u.lines, [{ lineId: 9, amount: 10.46, split: 'by_quantity' }]);
});

test('landedWriteVals: replace commands only, lines changed in place; the writer accepts them', () => {
  const c = l.checkLanded({ date: '2026-12-19', receiptIds: [13543], lines: [{ lineId: 314, amount: 150, split: 'equal' }] }, { update: true });
  const v = l.landedWriteVals(c, { poIds: [610, 610], existingLines: [314] });
  assert.deepEqual(v, {
    picking_ids: [[6, 0, [13543]]], x_studio_purchase_orders: [[6, 0, [610]]], date: '2026-12-19', description: false,
    cost_lines: [[1, 314, { price_unit: 150, split_method: 'equal' }]],
  });
  checkValues('stock.landed.cost', 'write', v);
  assert.throws(() => l.landedWriteVals(c, { existingLines: [1] }), /removed in Odoo/);
  // The writer refuses anything else.
  assert.throws(() => checkValues('stock.landed.cost', 'write', { picking_ids: [[4, 1]] }), /picking_ids/);
  assert.throws(() => checkValues('stock.landed.cost', 'write', { cost_lines: [[0, 0, { price_unit: 1 }]] }), /landed cost line command/);
  assert.throws(() => checkValues('stock.landed.cost', 'write', { cost_lines: [[1, 3, { account_id: 1 }]] }), /account_id/);
  assert.throws(() => checkValues('stock.landed.cost', 'create', {}), /Refused/);
});

test('checkReceipts: received receipts of the bill\'s company; their orders', () => {
  const rows = [
    { id: 1, name: 'KSA/IN/00049', state: 'done', picking_type_code: 'incoming', company_id: [1, 'WPC'], purchase_id: [610, 'P00599'] },
    { id: 2, name: 'KSA/IN/00052', state: 'assigned', picking_type_code: 'incoming', company_id: [1, 'WPC'], purchase_id: false },
    { id: 3, name: 'WH SC/IN/1', state: 'done', picking_type_code: 'incoming', company_id: [4, 'SC'], purchase_id: false },
    { id: 4, name: 'WH/OUT/1', state: 'done', picking_type_code: 'outgoing', company_id: [1, 'WPC'], purchase_id: false },
  ];
  assert.deepEqual(l.checkReceipts([1], rows, 1), [610]);
  assert.throws(() => l.checkReceipts([2], rows, 1), /isn't received yet/);
  assert.throws(() => l.checkReceipts([3], rows, 1), /other company/);
  assert.throws(() => l.checkReceipts([4], rows, 1), /isn't a receipt/);
  assert.throws(() => l.checkReceipts([9], rows, 1), /test database/);
});

test('landedStateAllows and error words', () => {
  assert.equal(l.landedStateAllows('landed.validate', 'draft'), true);
  assert.equal(l.landedStateAllows('landed.cancel', 'done'), false);
  assert.equal(l.landedStateAllows('landed.update', 'cancel'), false);
  assert.match(l.landedErrorText('Odoo: You cannot apply landed costs on the chosen transfer(s). Landed costs can only be applied for products with FIFO or average costing method.'), /FIFO/);
  assert.equal(l.landedErrorText('Odoo: other'), 'other');
});

test('bill lines can carry the landed-cost flag (Odoo\'s form sets it)', () => {
  checkValues('account.move', 'write', { invoice_line_ids: [[0, 0, { product_id: 1099, quantity: 1, price_unit: 10, is_landed_costs_line: true }]] });
});

// --- Vendor payments ---------------------------------------------------------

test('mayPay: Purchasing all + the Pay vendors switch', () => {
  assert.equal(pay.mayPay({ access: { purchasing: 'all', payVendors: true } }), true);
  assert.equal(pay.mayPay({ access: { purchasing: 'all', bills: true } }), false);
  assert.equal(pay.mayPay({ developer: true }), true);
});

test('checkPayment: bills or a vendor + company; journal, date, amount', () => {
  assert.throws(() => pay.checkPayment({ journalId: 14, date: '2026-12-19', amount: 5 }), /vendor and the company/);
  assert.throws(() => pay.checkPayment({ billIds: [1], date: '2026-12-19', amount: 5 }), /journal/);
  assert.throws(() => pay.checkPayment({ billIds: [1], journalId: 14, date: '2026-12-19', amount: 0 }), /amount/);
  assert.deepEqual(pay.checkPayment({ billIds: [1, 1], journalId: 14, date: '2026-12-19', amount: 99.999, memo: ' x ' }), {
    billIds: [1], partnerId: null, companyId: null, journalId: 14, date: '2026-12-19', amount: 100, memo: 'x',
  });
  assert.equal(pay.checkPayment({ partnerId: 7, companyId: 4, journalId: 65, date: '2026-12-19', amount: 50 }).companyId, 4);
});

test('checkBillsToPay: confirmed unpaid bills of one vendor / company / currency, journal of that company, not over the due', () => {
  const bill = (o) => ({
    id: 1, name: 'BILL/1', move_type: 'in_invoice', state: 'posted', payment_state: 'not_paid', commercial_partner_id: [7, 'V'],
    company_id: [1, 'WPC'], currency_id: [150, 'SAR'], amount_residual: 1000, ...o,
  });
  const bsf = { id: 14, type: 'bank', company_id: [1, 'WPC'], currency_id: false, active: true };
  assert.deepEqual(pay.checkBillsToPay([bill(), bill({ id: 2, amount_residual: 500.5 })], bsf, 1500.5), { companyId: 1, currencyId: 150, residual: 1500.5 });
  assert.throws(() => pay.checkBillsToPay([bill()], bsf, 1000.02), /More than the amount due/);
  assert.throws(() => pay.checkBillsToPay([bill({ state: 'draft' })], bsf, 1), /Confirm/);
  assert.throws(() => pay.checkBillsToPay([bill({ payment_state: 'paid' })], bsf, 1), /already paid/);
  assert.throws(() => pay.checkBillsToPay([bill({ move_type: 'in_refund' })], bsf, 1), /isn't a vendor bill/);
  assert.throws(() => pay.checkBillsToPay([bill(), bill({ commercial_partner_id: [8, 'W'] })], bsf, 1), /one vendor/);
  assert.throws(() => pay.checkBillsToPay([bill()], { ...bsf, company_id: [4, 'SC'] }, 1), /other company/);
  assert.throws(() => pay.checkBillsToPay([bill()], { ...bsf, type: 'general' }, 1), /bank or cash/);
  // A SAR journal pays a EUR bill (Odoo converts); a USD journal doesn't.
  pay.checkBillsToPay([bill({ currency_id: [1, 'EUR'] })], bsf, 1);
  assert.throws(() => pay.checkBillsToPay([bill({ currency_id: [1, 'EUR'] })], { ...bsf, currency_id: [2, 'USD'] }, 1), /another currency/);
});

test('registerVals / directVals go through the writer\'s whitelist', () => {
  const c = pay.checkPayment({ billIds: [1], journalId: 14, date: '2026-12-19', amount: 100, memo: 'INV 133' });
  const r = pay.registerVals(c);
  assert.deepEqual(r, {
    payment_date: '2026-12-19', amount: 100, journal_id: 14, payment_difference_handling: 'open', group_payment: true, communication: 'INV 133',
  });
  checkValues('account.payment.register', 'create', r);
  const d = pay.directVals(pay.checkPayment({ partnerId: 7, companyId: 1, journalId: 14, date: '2026-12-19', amount: 50 }));
  checkValues('account.payment', 'create', d);
  assert.equal(d.payment_type, 'outbound');
  assert.throws(() => checkValues('account.payment', 'create', { ...d, payment_type: 'inbound' }), /only payments to vendors/);
  assert.throws(() => checkValues('account.payment', 'create', { ...d, partner_type: 'customer' }), /only payments to vendors/);
  assert.throws(() => checkValues('account.payment.register', 'create', { writeoff_account_id: 5 }), /writeoff_account_id/);
});

test('billPayments reads Odoo\'s payments widget', () => {
  const w = {
    content: [
      { account_payment_id: false, move_id: 82742, ref: 'RBILL/2026/12/0001', date: '2026-12-19', amount: 103.5, journal_name: 'Vendor Bills', is_refund: true },
      { account_payment_id: 10860, move_id: 82743, ref: 'PBNK1/2026/00806 (WPC test payment)', date: '2026-12-19', amount: 100, journal_name: 'BSF' },
    ],
  };
  assert.deepEqual(pay.billPayments(w), [
    { paymentId: null, moveId: 82742, name: 'RBILL/2026/12/0001', day: '2026-12-19', amount: 103.5, journal: 'Vendor Bills', credit: true },
    { paymentId: 10860, moveId: 82743, name: 'PBNK1/2026/00806', day: '2026-12-19', amount: 100, journal: 'BSF', credit: false },
  ]);
  assert.deepEqual(pay.billPayments(false), []);
});
