// Statement of account for any Odoo partner (2026-12-14, developer only like
// all Odoo): a customer's posted receivable journal items or a supplier's
// posted payable items, both companies (1, 4), never "DONT USE - SC". Read
// from Odoo only when a statement is opened (2 calls), nothing saved.
// Customer: balance = what they owe us. Supplier: the sign is turned, so the
// balance (and open amounts) = what we owe them.

const { IGNORED_COMPANY_IDS, ALLOWED_COMPANY_IDS } = require('./odoo');
const { LEDGER_FIELDS } = require('./odooClientData');

const PARTNER_FIELDS = ['name', 'commercial_partner_id', 'vat', 'property_payment_term_id', 'property_supplier_payment_term_id'];
const ACCOUNT_TYPE = { customer: 'asset_receivable', vendor: 'liability_payable' };

const m2o = (v) => (Array.isArray(v) ? { id: v[0], name: String(v[1] || '') } : null);
const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : 0);
const str = (v) => (typeof v === 'string' ? v : '');
const round2 = (v) => Math.round(v * 100) / 100 + 0; // + 0 turns -0 into 0

async function readPartnerStatement(odoo, partnerId, kind, today) {
  if (!ACCOUNT_TYPE[kind]) throw new Error(`kind ${kind}`);
  const ctx = { context: { active_test: false, allowed_company_ids: ALLOWED_COMPANY_IDS } };
  const [partner] = await odoo.call('res.partner', 'read', [[partnerId], PARTNER_FIELDS], ctx);
  if (!partner) return null;
  const commercial = (m2o(partner.commercial_partner_id) || {}).id || partnerId;
  const [main] = commercial === partnerId ? [partner]
    : await odoo.call('res.partner', 'read', [[commercial], PARTNER_FIELDS], ctx);
  const ledger = await odoo.searchReadAll('account.move.line', [
    ['partner_id', 'child_of', [commercial]], ['parent_state', '=', 'posted'],
    ['account_id.account_type', '=', ACCOUNT_TYPE[kind]], ['company_id', 'not in', IGNORED_COMPANY_IDS],
  ], LEDGER_FIELDS, { ...ctx, order: 'date, id' });
  return shapeStatement(main || partner, ledger, kind, today);
}

/** Pure (tested). `today` = 'yyyy-MM-dd'. */
function shapeStatement(partner, ledger, kind, today) {
  const sign = kind === 'vendor' ? -1 : 1;
  let running = 0;
  const rows = [...ledger]
    .sort((a, b) => (a.date < b.date ? -1 : a.date > b.date ? 1 : a.id - b.id))
    .map((l) => {
      running = round2(running + sign * (num(l.debit) - num(l.credit)));
      return {
        id: l.id,
        date: str(l.date),
        entry: str(l.move_name) || (m2o(l.move_id) || {}).name || '',
        moveId: (m2o(l.move_id) || {}).id || null,
        type: str(l.move_type),
        ref: str(l.ref),
        label: str(l.name),
        journal: (m2o(l.journal_id) || {}).name || '',
        company: (m2o(l.company_id) || {}).name || '',
        debit: num(l.debit),
        credit: num(l.credit),
        balance: running,
        residual: round2(sign * num(l.amount_residual)),
        due: str(l.date_maturity),
        matching: str(l.matching_number),
      };
    });
  const open = rows.filter((r) => Math.abs(r.residual) >= 0.005);
  const due = round2(open.reduce((s, r) => s + r.residual, 0));
  const pastDue = open.filter((r) => (r.due || r.date) < today).reduce((s, r) => s + r.residual, 0);
  const term = kind === 'vendor' ? partner.property_supplier_payment_term_id : partner.property_payment_term_id;
  return {
    partner: { id: partner.id, name: str(partner.name), vat: str(partner.vat), paymentTerm: (m2o(term) || {}).name || '' },
    kind,
    summary: { balance: running, due, overdue: round2(Math.max(0, Math.min(pastDue, due))) },
    ledger: rows,
  };
}

module.exports = { readPartnerStatement, shapeStatement };
