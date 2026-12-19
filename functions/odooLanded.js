// Landed costs written from WPC (ERP phase 2, Purchasing, 2026-12-19, user:
// "we can build the landed cost now"). Same queue as the bills (`odoo_commands`,
// run by `odooCommandCreated` on the Odoo TEST copy only).
//
// Odoo's process (178 of 180 live landed costs, read 2026-12-19): a vendor
// bill from the forwarder / customs / supplier has lines with landed-cost
// products (Customs, Forwarding & Clearance, Shipping / Freight, Fasah,
// Mawani, Other; `is_landed_costs_line`) → "Create Landed Costs" on the bill
// (account.move.button_create_landed_costs: cost lines with Odoo's account
// and split method, `vendor_bill_id`) → the received transfers (picking_ids,
// the At Sea receipt of the shipment) and the purchase orders (Studio field
// x_studio_purchase_orders) → Compute (how the cost spreads over the
// products) → Validate (posts it: the stock value goes up).
//
//   landed.create   { billId, receiptIds, poIds?, date, description? }
//   landed.update   { landedId, baseWriteDate, receiptIds, poIds?, date, description?, lines [{lineId, amount, split}] }  (drafts)
//   landed.validate | landed.cancel  { landedId, baseWriteDate }
//
// This file: the pure parts, node tested in odooLanded.test.js.

const LANDED_KINDS = ['landed.create', 'landed.update', 'landed.validate', 'landed.cancel'];
const LANDED_ACTION_OF = { 'landed.validate': 'button_validate', 'landed.cancel': 'button_cancel' };
const SPLITS = ['equal', 'by_quantity', 'by_current_cost_price', 'by_weight', 'by_volume'];
const MAX_RECEIPTS = 50;
const MAX_LINES = 50;

const isDay = (v) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v);
const posInt = (v) => Number.isInteger(v) && v > 0;
const finite = (v) => typeof v === 'number' && Number.isFinite(v);
const cleanText = (v, max) => (typeof v === 'string' ? v.trim().slice(0, max) : '');

/** Whether the person may make landed costs: Purchasing "all" plus the
 *  "Landed costs" switch (or the developer account). */
function mayLand({ developer = false, access = {} } = {}) {
  if (developer) return true;
  return access.purchasing === 'all' && access.landed === true;
}

function ids(list, label, max) {
  if (list == null) return [];
  if (!Array.isArray(list) || list.length > max || !list.every(posInt)) throw new Error(`Bad ${label}`);
  return [...new Set(list)];
}

/** Checks a create / update; throws a readable message. Returns the clean values. */
function checkLanded(p, { update = false } = {}) {
  if (!isDay(p.date)) throw new Error('Pick the date');
  const receiptIds = ids(p.receiptIds, 'transfers', MAX_RECEIPTS);
  if (!receiptIds.length) throw new Error('Pick the received transfer(s) the costs go on');
  const poIds = ids(p.poIds, 'purchase orders', MAX_RECEIPTS);
  const lines = [];
  if (update) {
    if (!Array.isArray(p.lines) || p.lines.length > MAX_LINES) throw new Error('Bad lines');
    for (const l of p.lines) {
      if (!l || !posInt(l.lineId)) throw new Error('Bad line');
      if (!finite(l.amount) || l.amount < 0 || l.amount > 1e9) throw new Error('Every cost needs an amount (0 or more)');
      if (!SPLITS.includes(l.split)) throw new Error('Pick how each cost is split');
      lines.push({ lineId: l.lineId, amount: Math.round(l.amount * 100) / 100, split: l.split });
    }
  } else if (!posInt(p.billId)) {
    throw new Error('Pick the bill');
  }
  return { date: p.date, receiptIds, poIds, description: cleanText(p.description, 500), lines };
}

/**
 * stock.landed.cost write values. [poIds] = the order ids to show (given, else
 * the transfers' orders, found by the caller). [existingLines] = ids of the
 * landed cost's lines now (update: every line sent must still be there).
 */
function landedWriteVals(c, { poIds = [], existingLines = null } = {}) {
  const v = {
    picking_ids: [[6, 0, c.receiptIds]],
    x_studio_purchase_orders: [[6, 0, [...new Set(poIds)].filter(posInt)]],
    date: c.date,
    description: c.description || false,
  };
  if (existingLines) {
    const have = new Set(existingLines);
    for (const l of c.lines) if (!have.has(l.lineId)) throw new Error('A cost line was removed in Odoo meanwhile');
    if (c.lines.length) v.cost_lines = c.lines.map((l) => [1, l.lineId, { price_unit: l.amount, split_method: l.split }]);
  }
  return v;
}

/** Which Odoo landed-cost states a command may run on. */
function landedStateAllows(kind, state) {
  switch (kind) {
    case 'landed.update': case 'landed.validate': case 'landed.cancel': return state === 'draft';
    default: return false;
  }
}

/**
 * The transfers a landed cost may go on: done incoming receipts of the bill's
 * company. [pickings] = stock.picking rows (id, state, picking_type_code,
 * company_id, purchase_id). Returns the purchase order ids they come from.
 */
function checkReceipts(receiptIds, pickings, companyId) {
  const byId = new Map((pickings || []).map((p) => [p.id, p]));
  const poIds = [];
  for (const id of receiptIds) {
    const p = byId.get(id);
    if (!p) throw new Error('A transfer isn\'t on the test database');
    if (p.picking_type_code !== 'incoming') throw new Error(`${p.name || id} isn't a receipt`);
    if (p.state !== 'done') throw new Error(`${p.name || id} isn't received yet: landed costs go on received goods`);
    const c = Array.isArray(p.company_id) ? p.company_id[0] : p.company_id;
    if (companyId && c !== companyId) throw new Error(`${p.name || id} belongs to the other company`);
    const po = Array.isArray(p.purchase_id) ? p.purchase_id[0] : null;
    if (po) poIds.push(po);
  }
  return [...new Set(poIds)];
}

/** Odoo's refusals in WPC words; others pass through. */
function landedErrorText(msg) {
  const m = String(msg || '').replace(/^Odoo: /, '');
  if (/landed costs can only be applied for products with/i.test(m) || /cannot apply landed costs on the chosen transfer/i.test(m)) {
    return 'Odoo can\'t put landed costs on these transfers: their products aren\'t valued by FIFO or average cost.';
  }
  if (/access rights/i.test(m)) {
    return 'The Odoo user WPC signs in with may not do this in Odoo (Inventory / Accounting rights). Nothing was changed.';
  }
  return m;
}

module.exports = {
  LANDED_KINDS, LANDED_ACTION_OF, SPLITS, mayLand, checkLanded, landedWriteVals, landedStateAllows, checkReceipts, landedErrorText,
};
