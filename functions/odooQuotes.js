// Quotations written from WPC (ERP phase 2, Sales first, 2026-12-15).
//
// The app writes a command doc `odoo_commands/{id}`:
//   { kind: 'quote.create' | 'quote.update' | 'quote.confirm' | 'quote.cancel' | 'quote.draft',
//     target: 'test', byId, at, status: 'queued', ...payload }
// create:  { clientId, partnerId, companyId, validity?, customerRef?, note?, lines: [line] }
// update:  { orderId, baseWriteDate, validity?, customerRef?, note?, lines: [line + lineId?] }
// confirm / cancel / draft: { orderId, baseWriteDate }
// line = { productId, qty, price? (null = Odoo's pricelist price), discount?, description? (full line text) }
//      | { kind: 'section' | 'note', text }   (+ lineId when editing)
// create also: templateId? (quotation template; terms come from it unless note is typed)
//
// The function `odooCommandCreated` (index.js) runs them one at a time on the
// TEST database only (odoo.js odooWriter) and reads the order back into
// `erp_test_sale_orders` / `erp_test_sale_lines`. This file: the pure parts
// (checks and Odoo values), node tested in odooQuotes.test.js.

const KINDS = ['quote.create', 'quote.update', 'quote.confirm', 'quote.cancel', 'quote.draft'];
const MAX_LINES = 200;
const ACTION_OF = { 'quote.confirm': 'action_confirm', 'quote.cancel': 'action_cancel', 'quote.draft': 'action_draft' };

const isDay = (v) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v);
const cleanText = (v, max) => (typeof v === 'string' ? v.trim().slice(0, max) : '');
const posInt = (v) => Number.isInteger(v) && v > 0;
const finite = (v) => typeof v === 'number' && Number.isFinite(v);

const LINE_KINDS = { section: 'line_section', note: 'line_note' };

/** Throws a readable error unless [lines] are valid quotation lines
 *  (products, plus sections / notes like Odoo's "Add a section" / "Add a note"). */
function checkLines(lines, { update = false } = {}) {
  if (!Array.isArray(lines) || !lines.some((l) => l && !l.kind)) throw new Error('Add at least one product');
  if (lines.length > MAX_LINES) throw new Error(`At most ${MAX_LINES} lines`);
  for (const l of lines) {
    if (!l) throw new Error('Bad line');
    if (update && l.lineId != null && !posInt(l.lineId)) throw new Error('Bad line');
    if (l.kind) {
      if (!LINE_KINDS[l.kind]) throw new Error('Bad line');
      if (!cleanText(l.text, 2000)) throw new Error('A section or note needs a text');
      continue;
    }
    if (!posInt(l.productId)) throw new Error('Each line needs a product');
    if (!finite(l.qty) || l.qty <= 0) throw new Error('Each line needs a quantity above 0');
    if (l.price != null && (!finite(l.price) || l.price < 0)) throw new Error('A price can\'t be negative');
    if (l.discount != null && (!finite(l.discount) || l.discount < 0 || l.discount > 100)) throw new Error('Discount must be 0–100 %');
  }
}

/** Odoo values of one line. Products: price / discount only when given,
 *  `description` = the line's full text (Odoo's own when left out). Sections /
 *  notes: their text; an existing one keeps its type (Odoo can't change it). */
function lineVals(l, sequence, { existing = false } = {}) {
  if (l.kind) {
    const v = { name: cleanText(l.text, 2000), sequence };
    if (!existing) v.display_type = LINE_KINDS[l.kind];
    return v;
  }
  const v = { product_id: l.productId, product_uom_qty: l.qty, sequence };
  if (l.price != null) v.price_unit = l.price;
  if (l.discount != null) v.discount = l.discount;
  const d = cleanText(l.description, 2000);
  if (d) v.name = d;
  return v;
}

const escapeHtml = (t) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** Plain text (lines) → Odoo HTML for the terms. */
function textToHtml(text) {
  return text.split('\n').map((l) => (l.trim() ? `<p>${escapeHtml(l)}</p>` : '<p><br></p>')).join('');
}

/** Odoo HTML → plain text (terms shown in the app). */
function htmlToText(html) {
  if (typeof html !== 'string' || !html) return '';
  return html
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<\/(p|div|h\d|li|tr)>/gi, '\n')
    .replace(/<li[^>]*>/gi, '• ')
    .replace(/<[^>]+>/g, '')
    .replace(/&nbsp;/g, ' ').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&amp;/g, '&')
    .split('\n').map((l) => l.replace(/[ \t]+/g, ' ').trim()).join('\n')
    .replace(/\n{3,}/g, '\n\n')
    .trim();
}

/** Header fields shared by create and update. The terms (`note`) are sent
 *  only when typed: otherwise Odoo fills them from the quotation template. */
function headerVals(p) {
  const v = {};
  if (p.validity !== undefined) v.validity_date = isDay(p.validity) ? p.validity : false;
  if (p.customerRef !== undefined) v.client_order_ref = cleanText(p.customerRef, 200) || false;
  const note = cleanText(p.note, 8000);
  if (note) v.note = textToHtml(note);
  return v;
}

/** sale.order create values. [salespersonId] = Odoo user to show as salesperson. */
function createVals(p, { salespersonId = null } = {}) {
  if (!posInt(p.partnerId)) throw new Error('Pick a customer linked to Odoo');
  if (![1, 4].includes(p.companyId)) throw new Error('Pick the company');
  checkLines(p.lines);
  const vals = {
    partner_id: p.partnerId,
    company_id: p.companyId,
    ...headerVals(p),
    order_line: p.lines.map((l, i) => [0, 0, lineVals(l, (i + 1) * 10)]),
  };
  if (posInt(p.templateId)) vals.sale_order_template_id = p.templateId;
  if (posInt(salespersonId)) vals.user_id = salespersonId;
  return vals;
}

/**
 * sale.order write values for an edit: kept lines changed (1), new ones added
 * (0), lines no longer in the list removed (2). [existing] = the order's
 * current lines {id, kind: null | 'section' | 'note'}.
 */
function updateVals(p, existing) {
  checkLines(p.lines, { update: true });
  const kindOf = new Map(existing.map((e) => (typeof e === 'number' ? [e, null] : [e.id, e.kind || null])));
  const keep = new Set();
  const cmds = p.lines.map((l, i) => {
    if (l.lineId != null) {
      if (!kindOf.has(l.lineId)) throw new Error('A line was removed in Odoo meanwhile');
      if ((kindOf.get(l.lineId) || null) !== (l.kind || null)) throw new Error('A line changed type');
      keep.add(l.lineId);
      return [1, l.lineId, lineVals(l, (i + 1) * 10, { existing: true })];
    }
    return [0, 0, lineVals(l, (i + 1) * 10)];
  });
  for (const id of kindOf.keys()) if (!keep.has(id)) cmds.push([2, id]);
  return { ...headerVals(p), order_line: cmds };
}

/** Which states a command may run on (Odoo sale.order state). */
function stateAllows(kind, state) {
  switch (kind) {
    case 'quote.update': return state === 'draft' || state === 'sent';
    case 'quote.confirm': return state === 'draft' || state === 'sent';
    case 'quote.cancel': return state === 'draft' || state === 'sent' || state === 'sale';
    case 'quote.draft': return state === 'cancel';
    default: return false;
  }
}

/**
 * Whether the caller may quote for a customer / order: Sales level own = the
 * client is theirs (or the order lists them as owner), team = theirs or their
 * team's, all = anyone. [client] = {assignedTo} of the CRM client (null =
 * none), [ownerKam] = KAM of the client's salesperson, [doc] = test order doc.
 */
function mayQuote({ uid, level, client = null, ownerKam = null, doc = null }) {
  if (level === 'all') return true;
  if (level !== 'own' && level !== 'team') return false;
  if (doc) return (level === 'team' ? doc.teamIds : doc.ownerIds || []).includes(uid);
  const owner = client && client.assignedTo;
  if (!owner) return false;
  if (owner === uid) return true;
  return level === 'team' && ownerKam === uid;
}

module.exports = { KINDS, ACTION_OF, LINE_KINDS, checkLines, lineVals, createVals, updateVals, stateAllows, mayQuote, htmlToText, textToHtml };
