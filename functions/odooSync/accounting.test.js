const test = require('node:test');
const assert = require('node:assert/strict');
const { syncModel } = require('./engine');
const { toInvoiceDocs, toPaymentDocs, toReceivableDocs, receivablesSpec } = require('./accounting');

const partners = new Map([
  [11, { id: 11, display_name: 'ACME, Ali', commercial_partner_id: [10, 'ACME'] }],
  [10, { id: 10, display_name: 'ACME', commercial_partner_id: [10, 'ACME'] }],
]);
const links = new Map([[10, 'c1']]);

test('toInvoiceDocs: invoice / credit note header, customer from the commercial partner, product lines', () => {
  const m = {
    id: 7, name: 'INV/2026/00007', move_type: 'out_refund', state: 'posted', invoice_date: '2026-12-02', invoice_date_due: '2026-12-31',
    partner_id: [11, 'ACME, Ali'], commercial_partner_id: [10, 'ACME'], invoice_user_id: [3, 'Sami'], amount_untaxed: 100, amount_tax: 15,
    amount_total: 115, amount_residual: 115, payment_state: 'not_paid', invoice_origin: 'S00005', company_id: [4, 'WPC Service Center'],
    currency_id: [1, 'SAR'], access_token: 'x', write_date: '2026-12-02 10:00:00',
  };
  const lines = new Map([[7, [{ id: 1, move_id: [7, 'x'], product_id: [9, '[R1] Panel'], name: 'Panel', quantity: 1, price_unit: 100, price_subtotal: 100, price_total: 115 }]]]);
  const out = toInvoiceDocs(m, { lines, links });
  assert.equal(out.doc.refund, true);
  assert.equal(out.doc.customer, 'ACME');
  assert.equal(out.doc.clientId, 'c1');
  assert.equal(out.doc.month, '2026-12');
  assert.equal(out.doc.residual, 115);
  assert.equal(out.doc.hasPdf, true);
  assert.equal(out.detail.lines[0].product, 'Panel');
  assert.equal('access_token' in out.doc, false);
  assert.equal(out.doc.pdfSaved, false);
  // Odoo's saved PDF counts too (no portal link needed).
  const saved = toInvoiceDocs({ ...m, access_token: false, invoice_pdf_report_id: [55, 'INV_1.pdf'] }, { lines, links });
  assert.equal(saved.doc.hasPdf, true);
  assert.equal(saved.doc.pdfSaved, true);
  assert.equal(toInvoiceDocs({ ...m, access_token: false }, { lines, links }).doc.hasPdf, false);
});

test('toPaymentDocs: customer, direction, matched invoice names', () => {
  const p = {
    id: 5, name: 'PCSH/1', date: '2026-12-13', amount: 350, partner_id: [11, 'ACME, Ali'], payment_type: 'inbound', state: 'paid',
    journal_id: [44, 'Cash Jeddah'], memo: 'INV/1', company_id: [1, 'Wood Panels Co'], is_matched: true, is_reconciled: true,
    reconciled_invoice_ids: [7],
  };
  const out = toPaymentDocs(p, { partners, invoiceNames: new Map([[7, 'INV/1']]), links });
  assert.equal(out.doc.inbound, true);
  assert.equal(out.doc.customer, 'ACME');
  assert.equal(out.doc.clientId, 'c1');
  assert.deepEqual(out.doc.invoices, [{ id: 7, name: 'INV/1' }]);
  assert.deepEqual(out.doc.invoiceIds, [7]);
});

test('toReceivableDocs: due falls back to the date; salesperson from the invoice; no partner = no customer', () => {
  const l = { id: 3, move_id: [7, 'INV/1'], move_name: 'INV/1', move_type: 'out_invoice', date: '2026-10-01', date_maturity: false,
    partner_id: [11, 'ACME, Ali'], amount_residual: 50.004, debit: 115, credit: 0, company_id: [1, 'Wood Panels Co'] };
  const out = toReceivableDocs(l, { partners, moves: new Map([[7, { invoice_user_id: [3, 'Sami'], invoice_origin: 'S5' }]]), links });
  assert.equal(out.doc.due, '2026-10-01');
  assert.equal(out.doc.residual, 50);
  assert.equal(out.doc.salesperson, 'Sami');
  assert.equal(out.doc.clientId, 'c1');
  assert.equal(toReceivableDocs({ ...l, partner_id: false }, {}).doc.customer, '');
});

test('receivables full mode: an item paid since the last run becomes gone', async () => {
  const docs = {};
  const states = {};
  const store = {
    async getState(id) { return states[id] || null; },
    async setState(id, s) { states[id] = s; },
    async write(col, items) { for (const { id, data } of items) docs[`${col}/${id}`] = { ...(docs[`${col}/${id}`] || {}), ...data }; },
    async lock() { return true; },
    async unlock() {},
  };
  let rows = [{ id: 1, move_id: [7, 'A'], amount_residual: 10 }, { id: 2, move_id: [8, 'B'], amount_residual: 20 }];
  const spec = { ...receivablesSpec, afterWrite: null, read: async () => ({ rows, extra: {} }) };
  await syncModel({ odoo: null, store, spec, now: 1 });
  rows = [rows[1]];
  const r = await syncModel({ odoo: null, store, spec, now: 2 });
  assert.equal(r.gone, 1);
  assert.equal(docs['erp_receivables/1'].gone, true);
  assert.equal(docs['erp_receivables/2'].gone, false);
});
