// Vendor bills written from WPC (ERP phase 2, Purchasing, 2026-12-18, user:
// "build vendors and vendor bills on the test database"). Same queue as RFQs
// (`odoo_commands`, run by `odooCommandCreated` on the Odoo TEST copy only).
//
//   bill.create  { orderId? (test PO) | partnerId + companyId, billDate, dueDate?, vendorRef?, lines, post? }
//   bill.update  { billId, baseWriteDate, billDate, dueDate?, vendorRef?, lines (+ lineId) }   (drafts)
//   bill.post | bill.draft | bill.cancel  { billId, baseWriteDate }
//   bill.files   { billId, photos }   (the vendor's invoice / papers, any state)
// line = { poLineId?, fromLineId?, lineId?, productId?, description?, qty, price }
//
// Vendor credit notes (2026-12-18, user: build 2, 3 and 4): `refund: true` on
// bill.create makes an in_refund — from a PO (e.g. after a return; Odoo lowers
// the billed qty through purchase_line_id), from a posted bill
// (`reversedId`: Odoo's reversed_entry_id, lines `fromLineId` = the bill's
// lines, at most their qty) or free. `photos` on create / update / bill.files
// = files uploaded to Storage `erp_bill_files/{uid}/…`, attached to the move
// (ir.attachment). Payment terms: a free bill takes the vendor's terms for the
// bill's company ([vendorTermId]); then no due date is sent.
//   poLineId = a line of the bill's purchase order (Odoo counts it as billed
//   there: purchase_line_id); else a product (Odoo's vendor taxes and account
//   apply) or a description only (the journal's default account, no tax).
//
// Odoo: account.move move_type in_invoice; from a PO the header (vendor,
// company, currency, fiscal position, payment terms) and each line's taxes,
// unit and discount come from the order, like Odoo's own "Create Bill". Only
// in_invoice moves are ever written (index.js checks before every action).
//
// This file: the pure parts, node tested in odooBills.test.js.

const BILL_KINDS = ['bill.create', 'bill.update', 'bill.post', 'bill.draft', 'bill.cancel', 'bill.files'];
const MOVE_TYPES = ['in_invoice', 'in_refund'];
const BILL_ACTION_OF = { 'bill.post': 'action_post', 'bill.draft': 'button_draft', 'bill.cancel': 'button_cancel' };
const MAX_LINES = 200;
const MAX_QTY = 10000000;

const isDay = (v) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v);
const posInt = (v) => Number.isInteger(v) && v > 0;
const finite = (v) => typeof v === 'number' && Number.isFinite(v);
const cleanText = (v, max) => (typeof v === 'string' ? v.trim().slice(0, max) : '');
const m2o = (v) => (Array.isArray(v) ? v[0] : Number.isInteger(v) ? v : null);

/** Whether the person may write vendor bills: Purchasing "all" plus the
 *  "Vendor bills" switch (or the developer account). */
function mayBill({ developer = false, access = {} } = {}) {
  if (developer) return true;
  return access.purchasing === 'all' && access.bills === true;
}

/** Checks the header and lines of a create / update; throws a readable message. */
function checkBill(p, { update = false } = {}) {
  if (!isDay(p.billDate)) throw new Error('Pick the bill date');
  if (p.dueDate != null && p.dueDate !== '' && !isDay(p.dueDate)) throw new Error('Bad due date');
  if (isDay(p.dueDate) && p.dueDate < p.billDate) throw new Error('The due date is before the bill date');
  const lines = p.lines;
  if (!Array.isArray(lines) || !lines.length) throw new Error('Add at least one line');
  if (lines.length > MAX_LINES) throw new Error(`At most ${MAX_LINES} lines`);
  const poLines = new Set();
  const fromLines = new Set();
  for (const l of lines) {
    if (!l || typeof l !== 'object') throw new Error('Bad line');
    if (!finite(l.qty) || l.qty <= 0 || l.qty > MAX_QTY) throw new Error('Every line needs a quantity above 0');
    if (!finite(l.price) || l.price < 0) throw new Error('Every line needs a price (0 or more)');
    if (l.lineId != null && !(update && posInt(l.lineId))) throw new Error('Bad line');
    if (l.poLineId != null) {
      if (!posInt(l.poLineId)) throw new Error('Bad order line');
      if (poLines.has(l.poLineId)) throw new Error('An order line is on the bill twice');
      poLines.add(l.poLineId);
    }
    if (l.fromLineId != null) {
      if (!posInt(l.fromLineId) || l.poLineId != null || update) throw new Error('Bad bill line');
      if (fromLines.has(l.fromLineId)) throw new Error('A bill line is on the credit note twice');
      fromLines.add(l.fromLineId);
    }
    if (l.lineId == null && l.poLineId == null && l.fromLineId == null && !posInt(l.productId) && !cleanText(l.description, 2000)) {
      throw new Error('Pick a product or type a description on every line');
    }
  }
}

/**
 * account.move.line values of a new line. [poLine] = the Odoo
 * purchase.order.line (product_id, name, product_uom, taxes_id, discount)
 * when the line comes from the order; [orderName] prefixes its text like
 * Odoo ("P00633: …").
 */
function billLineVals(l, sequence, { poLine = null, orderName = '', billLine = null } = {}) {
  if (billLine) {
    // Credit note from a bill: the bill line's product, text, taxes, unit,
    // discount and order line; quantity / price as typed.
    if (l.qty > Number(billLine.quantity) + 1e-9) throw new Error(`At most ${billLine.quantity} on "${String(billLine.name || '').split('\n')[0]}"`);
    const v = {
      product_id: m2o(billLine.product_id) || false,
      name: cleanText(l.description, 2000) || String(billLine.name || ''),
      quantity: l.qty,
      price_unit: l.price,
      discount: Number(billLine.discount) || 0,
      tax_ids: [[6, 0, billLine.tax_ids || []]],
      sequence,
    };
    const uom = m2o(billLine.product_uom_id);
    if (uom) v.product_uom_id = uom;
    const pol = m2o(billLine.purchase_line_id);
    if (pol) v.purchase_line_id = pol;
    return v;
  }
  if (poLine) {
    const text = cleanText(l.description, 2000) || String(poLine.name || '');
    const v = {
      product_id: m2o(poLine.product_id) || false,
      name: orderName ? `${orderName}: ${text}` : text,
      quantity: l.qty,
      price_unit: l.price,
      discount: Number(poLine.discount) || 0,
      tax_ids: [[6, 0, poLine.taxes_id || []]],
      purchase_line_id: poLine.id,
      sequence,
    };
    const uom = m2o(poLine.product_uom);
    if (uom) v.product_uom_id = uom;
    return v;
  }
  const v = { quantity: l.qty, price_unit: l.price, sequence };
  if (posInt(l.productId)) v.product_id = l.productId;
  const d = cleanText(l.description, 2000);
  if (d) v.name = d;
  return v;
}

/** Header values shared by create and update. A due date is sent only when
 *  given and the bill has no payment terms (Odoo works it out from them). */
function billHeaderVals(p, { hasTerms = false } = {}) {
  const v = { invoice_date: p.billDate, ref: cleanText(p.vendorRef, 200) || false };
  if (isDay(p.dueDate) && !hasTerms) v.invoice_date_due = p.dueDate;
  return v;
}

/**
 * account.move create values. [order] = the Odoo purchase.order (name,
 * partner_id, company_id, currency_id, fiscal_position_id, payment_term_id,
 * state) and [poLines] its lines by id; or [source] = the posted bill a
 * credit note reverses (partner_id, company_id, currency_id,
 * fiscal_position_id, invoice_payment_term_id, invoice_origin, name, state,
 * move_type) and [sourceLines] its product lines by id; or neither for a bill
 * without an order (then p.partnerId / p.companyId; [vendorTermId] = the
 * vendor's payment terms for that company). [billerId] = Odoo user shown on it.
 */
function billCreateVals(p, { order = null, poLines = new Map(), source = null, sourceLines = new Map(), billerId = null, vendorTermId = null } = {}) {
  checkBill(p);
  const refund = p.refund === true;
  const vals = { move_type: refund ? 'in_refund' : 'in_invoice' };
  if (source && !refund) throw new Error('Only a credit note can reverse a bill');
  if (source && order) throw new Error('Bad credit note');
  if (!source && p.lines.some((l) => l.fromLineId != null)) throw new Error('Bill lines need the bill');
  if (order) {
    if (!['purchase', 'done'].includes(order.state)) throw new Error(refund ? 'Confirm the purchase order first' : 'Confirm the purchase order before billing it');
    vals.partner_id = m2o(order.partner_id);
    vals.company_id = m2o(order.company_id);
    vals.currency_id = m2o(order.currency_id);
    vals.invoice_origin = order.name;
    const fp = m2o(order.fiscal_position_id);
    if (fp) vals.fiscal_position_id = fp;
    const term = m2o(order.payment_term_id);
    if (term) vals.invoice_payment_term_id = term;
    Object.assign(vals, billHeaderVals(p, { hasTerms: !!term }));
  } else if (source) {
    if (source.move_type !== 'in_invoice' || source.state !== 'posted') throw new Error('Only a confirmed vendor bill can get a credit note');
    if (p.lines.some((l) => l.poLineId != null)) throw new Error('Bad credit note');
    vals.partner_id = m2o(source.partner_id);
    vals.company_id = m2o(source.company_id);
    vals.currency_id = m2o(source.currency_id);
    vals.reversed_entry_id = source.id;
    vals.invoice_origin = source.invoice_origin || source.name || false;
    const fp = m2o(source.fiscal_position_id);
    if (fp) vals.fiscal_position_id = fp;
    const term = m2o(source.invoice_payment_term_id);
    if (term) vals.invoice_payment_term_id = term;
    Object.assign(vals, billHeaderVals(p, { hasTerms: !!term }));
  } else {
    if (!posInt(p.partnerId)) throw new Error('Pick the vendor');
    if (![1, 4].includes(p.companyId)) throw new Error('Pick the company');
    if (p.lines.some((l) => l.poLineId != null)) throw new Error('Order lines need the purchase order');
    vals.partner_id = p.partnerId;
    vals.company_id = p.companyId;
    if (posInt(vendorTermId)) vals.invoice_payment_term_id = vendorTermId;
    Object.assign(vals, billHeaderVals(p, { hasTerms: posInt(vendorTermId) }));
  }
  if (posInt(billerId)) vals.invoice_user_id = billerId;
  vals.invoice_line_ids = p.lines.map((l, i) => {
    const poLine = l.poLineId != null ? poLines.get(l.poLineId) : null;
    if (l.poLineId != null && !poLine) throw new Error('A line isn\'t on this purchase order');
    if (poLine && poLine.display_type) throw new Error('A line isn\'t a product line');
    const billLine = l.fromLineId != null ? sourceLines.get(l.fromLineId) : null;
    if (l.fromLineId != null && !billLine) throw new Error('A line isn\'t on this bill');
    return [0, 0, billLineVals(l, (i + 1) * 10, { poLine, billLine, orderName: order ? order.name : '' })];
  });
  return vals;
}

/**
 * account.move write values of a draft: kept lines (1: quantity, price,
 * text), new lines (0), removed (2). [existing] = ids of the bill's product
 * lines now; [hasTerms] = the bill has payment terms.
 */
function billUpdateVals(p, existing, { hasTerms = false } = {}) {
  checkBill(p, { update: true });
  if (p.lines.some((l) => l.poLineId != null && l.lineId == null)) throw new Error('Order lines can only be added when the bill is created');
  const ids = new Set(existing);
  const keep = new Set();
  const cmds = p.lines.map((l, i) => {
    if (l.lineId != null) {
      if (!ids.has(l.lineId)) throw new Error('A line was removed in Odoo meanwhile');
      keep.add(l.lineId);
      const v = { quantity: l.qty, price_unit: l.price, sequence: (i + 1) * 10 };
      const d = cleanText(l.description, 2000);
      if (d) v.name = d;
      return [1, l.lineId, v];
    }
    return [0, 0, billLineVals(l, (i + 1) * 10)];
  });
  for (const id of ids) if (!keep.has(id)) cmds.push([2, id]);
  return { ...billHeaderVals(p, { hasTerms }), invoice_line_ids: cmds };
}

/** Which Odoo bill states a command may run on ([paymentState] for reset). */
function billStateAllows(kind, state, paymentState = 'not_paid') {
  switch (kind) {
    case 'bill.update': return state === 'draft';
    case 'bill.post': return state === 'draft';
    case 'bill.cancel': return state === 'draft';
    // A paid / partly paid bill stays: unreconcile the payment in Odoo first.
    case 'bill.files': return ['draft', 'posted', 'cancel'].includes(state);
    case 'bill.draft': return (state === 'posted' && ['not_paid', 'invoicing_legacy'].includes(paymentState || 'not_paid')) || state === 'cancel';
    default: return false;
  }
}

/** Odoo's refusal when the API user's Accounting right is Read-only
 *  (test DB, 2026-12-18 / 19: "You don't have the access rights to post an
 *  invoice") said in WPC's words; other messages pass through. */
function billRightsText(msg) {
  const m = String(msg || '').replace(/^Odoo: /, '');
  if (/access rights to post/i.test(m)) {
    return 'The Odoo user WPC signs in with can only read Accounting, so Odoo refuses to confirm bills. '
      + 'The bill stays a draft. Confirming works once that user has Accounting = Billing (planned for the bot user).';
  }
  return m;
}

module.exports = {
  billRightsText,
  BILL_KINDS, MOVE_TYPES, BILL_ACTION_OF, MAX_LINES, mayBill, checkBill, billLineVals, billHeaderVals, billCreateVals, billUpdateVals, billStateAllows,
};
