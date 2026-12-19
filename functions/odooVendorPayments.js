// Vendor payments written from WPC (ERP phase 2, Purchasing, 2026-12-19,
// user: "paying vendors we are already doing that on odoo, try to follow the
// same process"). Same queue as the bills (`odoo_commands`, run by
// `odooCommandCreated` on the Odoo TEST copy only).
//
// Odoo's process (read 2026-12-19: 1,086 paid vendor payments, by finance):
//   - "Pay" on confirmed bills = the register-payment wizard
//     (account.payment.register with active_ids = the bills): journal (a bank
//     / cash journal of the bill's company), date, amount (in the bill's
//     currency; a SAR journal pays a EUR bill at Odoo's rate), memo. A
//     smaller amount keeps the rest open (no write-off from WPC).
//   - "On account" payments without a bill = an outbound vendor
//     account.payment, posted; Odoo matches it to bills later.
// Odoo keeps payments in its audit trail: a payment can't be reset or
// deleted through the API (test 2026-12-19: "You cannot remove parts of the
// audit trail"), so WPC never cancels one — undo in Odoo (reverse).
//
//   payment.create  { billIds [..] | partnerId + companyId, journalId, date, amount, memo? }
//
// This file: the pure parts, node tested in odooVendorPayments.test.js.

const PAYMENT_KINDS = ['payment.create'];
const MAX_BILLS = 20;
const PAY_JOURNAL_TYPES = ['bank', 'cash', 'credit'];

const isDay = (v) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v);
const posInt = (v) => Number.isInteger(v) && v > 0;
const finite = (v) => typeof v === 'number' && Number.isFinite(v);
const cleanText = (v, max) => (typeof v === 'string' ? v.trim().slice(0, max) : '');
const m2o = (v) => (Array.isArray(v) ? v[0] : Number.isInteger(v) ? v : null);

/** Whether the person may pay vendors: Purchasing "all" plus the "Pay
 *  vendors" switch (or the developer account). */
function mayPay({ developer = false, access = {} } = {}) {
  if (developer) return true;
  return access.purchasing === 'all' && access.payVendors === true;
}

/** Checks a payment command; throws a readable message. Returns the clean values. */
function checkPayment(p) {
  const billIds = p.billIds == null ? [] : p.billIds;
  if (!Array.isArray(billIds) || billIds.length > MAX_BILLS || !billIds.every(posInt)) throw new Error('Bad bills');
  const withBills = billIds.length > 0;
  if (!withBills && !(posInt(p.partnerId) && [1, 4].includes(p.companyId))) throw new Error('Pick the vendor and the company');
  if (!posInt(p.journalId)) throw new Error('Pick the bank or cash journal');
  if (!isDay(p.date)) throw new Error('Pick the payment date');
  if (!finite(p.amount) || p.amount <= 0 || p.amount > 1e9) throw new Error('Enter the amount');
  return {
    billIds: [...new Set(billIds)], partnerId: withBills ? null : p.partnerId, companyId: withBills ? null : p.companyId,
    journalId: p.journalId, date: p.date, amount: Math.round(p.amount * 100) / 100, memo: cleanText(p.memo, 200),
  };
}

/**
 * The bills being paid together (account.move rows: move_type, state,
 * payment_state, commercial_partner_id, company_id, currency_id,
 * amount_residual, name) and the journal (type, company_id, currency_id,
 * active). Throws when they can't be paid together; returns {companyId,
 * currencyId, residual}.
 */
function checkBillsToPay(bills, journal, amount) {
  if (!bills.length) throw new Error('Bill not found');
  const first = bills[0];
  let residual = 0;
  for (const b of bills) {
    if (b.move_type !== 'in_invoice') throw new Error(`${b.name || b.id} isn't a vendor bill`);
    if (b.state !== 'posted') throw new Error(`Confirm ${b.name || 'the bill'} before paying it`);
    if (['paid', 'in_payment', 'reversed'].includes(b.payment_state)) throw new Error(`${b.name} is already paid`);
    if (m2o(b.commercial_partner_id) !== m2o(first.commercial_partner_id)) throw new Error('Bills of one vendor at a time');
    if (m2o(b.company_id) !== m2o(first.company_id)) throw new Error('Bills of one company at a time');
    if (m2o(b.currency_id) !== m2o(first.currency_id)) throw new Error('Bills in one currency at a time');
    residual += Number(b.amount_residual) || 0;
  }
  const companyId = m2o(first.company_id);
  checkJournal(journal, companyId, m2o(first.currency_id));
  if (amount > Math.round(residual * 100) / 100 + 0.005) throw new Error(`More than the amount due (${Math.round(residual * 100) / 100})`);
  return { companyId, currencyId: m2o(first.currency_id), residual: Math.round(residual * 100) / 100 };
}

/** A journal payments may go out of: a bank / cash / card journal of the
 *  company, in its currency (or none = the company's, any bill currency). */
function checkJournal(journal, companyId, currencyId = null) {
  if (!journal || journal.active === false) throw new Error('Journal not found');
  if (!PAY_JOURNAL_TYPES.includes(journal.type)) throw new Error('Pick a bank or cash journal');
  if (m2o(journal.company_id) !== companyId) throw new Error('That journal belongs to the other company');
  const jc = m2o(journal.currency_id);
  if (jc && currencyId && jc !== currencyId) throw new Error('That journal is in another currency');
}

/** account.payment.register values ("Pay" on bills); context active_ids = the bills. */
function registerVals(c) {
  const v = {
    payment_date: c.date, amount: c.amount, journal_id: c.journalId,
    // The rest stays open (WPC never writes the difference off).
    payment_difference_handling: 'open', group_payment: true,
  };
  if (c.memo) v.communication = c.memo;
  return v;
}

/** account.payment values of a payment without a bill (posted afterwards). */
function directVals(c) {
  const v = {
    payment_type: 'outbound', partner_type: 'supplier', partner_id: c.partnerId, amount: c.amount, date: c.date,
    journal_id: c.journalId, company_id: c.companyId,
  };
  if (c.memo) v.memo = c.memo;
  return v;
}

/** The payments shown on a bill, from Odoo's invoice_payments_widget. */
function billPayments(widget) {
  const content = widget && Array.isArray(widget.content) ? widget.content : [];
  return content.map((c) => ({
    paymentId: Number.isInteger(c.account_payment_id) ? c.account_payment_id : null,
    moveId: Number.isInteger(c.move_id) ? c.move_id : null,
    name: String(c.ref || c.name || '').replace(/ \(.*\)$/, ''),
    day: typeof c.date === 'string' ? c.date : null,
    amount: Number(c.amount) || 0,
    journal: String(c.journal_name || ''),
    // A credit note / reversal applied to it rather than a payment.
    credit: c.is_refund === true,
  }));
}

module.exports = {
  PAYMENT_KINDS, PAY_JOURNAL_TYPES, mayPay, checkPayment, checkBillsToPay, checkJournal, registerVals, directVals, billPayments,
};
