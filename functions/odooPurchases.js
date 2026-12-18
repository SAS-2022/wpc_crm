// RFQs / purchase orders and min / max written from WPC (ERP phase 2,
// Purchasing, 2026-12-17). Same queue as quotations: the app writes
// `odoo_commands/{id}` and `odooCommandCreated` (index.js) runs it on the
// Odoo TEST database only.
//
//   po.create  { partnerId (vendor), companyId, plannedDate?, vendorRef?, note?, lines }
//   po.update  { orderId, baseWriteDate, plannedDate?, vendorRef?, note?, lines (+ lineId) }
//   po.confirm | po.cancel | po.draft  { orderId, baseWriteDate }
//   minmax.apply { items: [{ productId, min, max }] }  → reordering rules of the
//                 replenishment warehouse (settings/reorder.warehouseId)
// line = { productId, qty, price? (null = Odoo's vendor price), discount?, description? }
//      | { kind: 'section' | 'note', text }
//
// This file: the pure parts (checks and Odoo values), node tested in
// odooPurchases.test.js.

const { checkLines, textToHtml, LINE_KINDS } = require('./odooQuotes');

const PO_KINDS = ['po.create', 'po.update', 'po.confirm', 'po.cancel', 'po.draft'];
const MINMAX_KIND = 'minmax.apply';
const PO_ACTION_OF = { 'po.confirm': 'button_confirm', 'po.cancel': 'button_cancel', 'po.draft': 'button_draft' };
const MAX_MINMAX_ITEMS = 300;
const MAX_QTY = 10000000;

const isDay = (v) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v);
const cleanText = (v, max) => (typeof v === 'string' ? v.trim().slice(0, max) : '');
const posInt = (v) => Number.isInteger(v) && v > 0;
const finite = (v) => typeof v === 'number' && Number.isFinite(v);

/** Saudi day 'yyyy-MM-dd' → Odoo datetime (UTC), noon in Riyadh. */
const plannedOf = (day) => `${day} 09:00:00`;

/** Odoo values of one purchase line (product_qty, not product_uom_qty). */
function poLineVals(l, sequence, { existing = false } = {}) {
  if (l.kind) {
    const v = { name: cleanText(l.text, 2000), sequence };
    if (!existing) v.display_type = LINE_KINDS[l.kind];
    return v;
  }
  const v = { product_id: l.productId, product_qty: l.qty, sequence };
  if (l.price != null) v.price_unit = l.price;
  if (l.discount != null) v.discount = l.discount;
  const d = cleanText(l.description, 2000);
  if (d) v.name = d;
  return v;
}

/** Header fields shared by create and update. Notes = Odoo's "Terms and
 *  conditions" of the RFQ, sent only when typed. */
function poHeaderVals(p) {
  const v = {};
  if (p.plannedDate !== undefined && isDay(p.plannedDate)) v.date_planned = plannedOf(p.plannedDate);
  if (p.vendorRef !== undefined) v.partner_ref = cleanText(p.vendorRef, 200) || false;
  const note = cleanText(p.note, 8000);
  if (note) v.notes = textToHtml(note);
  return v;
}

/** purchase.order create values. [buyerId] = Odoo user shown as the buyer. */
function poCreateVals(p, { buyerId = null, termId = null } = {}) {
  if (!posInt(p.partnerId)) throw new Error('Pick the vendor');
  if (![1, 4].includes(p.companyId)) throw new Error('Pick the company');
  checkLines(p.lines);
  const vals = {
    partner_id: p.partnerId,
    company_id: p.companyId,
    ...poHeaderVals(p),
    order_line: p.lines.map((l, i) => [0, 0, poLineVals(l, (i + 1) * 10)]),
  };
  if (posInt(buyerId)) vals.user_id = buyerId;
  // The vendor's payment terms for this company (Odoo's form does it on change).
  if (posInt(termId)) vals.payment_term_id = termId;
  const origin = cleanText(p.origin, 200);
  if (origin) vals.origin = origin;
  return vals;
}

/** purchase.order write values: kept lines (1), new (0), removed (2). */
function poUpdateVals(p, existing) {
  checkLines(p.lines, { update: true });
  const kindOf = new Map(existing.map((e) => [e.id, e.kind || null]));
  const keep = new Set();
  const cmds = p.lines.map((l, i) => {
    if (l.lineId != null) {
      if (!kindOf.has(l.lineId)) throw new Error('A line was removed in Odoo meanwhile');
      if ((kindOf.get(l.lineId) || null) !== (l.kind || null)) throw new Error('A line changed type');
      keep.add(l.lineId);
      return [1, l.lineId, poLineVals(l, (i + 1) * 10, { existing: true })];
    }
    return [0, 0, poLineVals(l, (i + 1) * 10)];
  });
  for (const id of kindOf.keys()) if (!keep.has(id)) cmds.push([2, id]);
  return { ...poHeaderVals(p), order_line: cmds };
}

/** Which Odoo purchase.order states a command may run on. */
function poStateAllows(kind, state) {
  switch (kind) {
    case 'po.update': return state === 'draft' || state === 'sent';
    case 'po.confirm': return state === 'draft' || state === 'sent';
    case 'po.cancel': return ['draft', 'sent', 'to approve', 'purchase'].includes(state);
    case 'po.draft': return state === 'cancel';
    default: return false;
  }
}

/** Whether the person may write RFQs / POs and min / max: Purchasing "all"
 *  plus the "Create purchase orders" switch (or the developer account). */
function mayBuy({ developer = false, access = {} } = {}) {
  if (developer) return true;
  return access.purchasing === 'all' && access.purchases === true;
}

/** Checks min / max items; returns them cleaned (one per product, last wins). */
function checkMinMax(items) {
  if (!Array.isArray(items) || !items.length) throw new Error('Pick at least one product');
  if (items.length > MAX_MINMAX_ITEMS) throw new Error(`At most ${MAX_MINMAX_ITEMS} products at once`);
  const out = new Map();
  for (const it of items) {
    if (!it || !posInt(it.productId)) throw new Error('Bad product');
    if (!finite(it.min) || !finite(it.max) || it.min < 0 || it.max < 0 || it.min > MAX_QTY || it.max > MAX_QTY) {
      throw new Error('Min and max must be 0 or more');
    }
    if (it.max < it.min) throw new Error('Max can\'t be below min');
    out.set(it.productId, { productId: it.productId, min: it.min, max: it.max });
  }
  return [...out.values()];
}

/**
 * What to write for [items] given the warehouse's current rules on the test
 * DB ([rules] = {id, productId, min, max}). Returns {writes: [{id, min, max}],
 * creates: [{productId, min, max}], unchanged: n}.
 */
function planMinMax(items, rules) {
  const byProduct = new Map();
  for (const r of rules) if (!byProduct.has(r.productId)) byProduct.set(r.productId, r);
  const writes = [];
  const creates = [];
  let unchanged = 0;
  for (const it of items) {
    const r = byProduct.get(it.productId);
    if (!r) creates.push(it);
    else if (Math.abs(r.min - it.min) > 1e-9 || Math.abs(r.max - it.max) > 1e-9) writes.push({ id: r.id, min: it.min, max: it.max });
    else unchanged += 1;
  }
  return { writes, creates, unchanged };
}

module.exports = {
  PO_KINDS, MINMAX_KIND, PO_ACTION_OF, poLineVals, poHeaderVals, poCreateVals, poUpdateVals, poStateAllows,
  mayBuy, checkMinMax, planMinMax, plannedOf,
};
