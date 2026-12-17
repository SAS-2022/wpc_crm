// Who a product's reserved stock is for, and the open quotations asking for
// it (2026-12-16, user: on the stock pop-up, under "Reserved"). Read from the
// LIVE Odoo (read only) when the pop-up opens; nothing saved.
//
// Reserved = stock moves of the product, reserved (assigned / partially
// available) from an internal location of companies 1 + 4: deliveries,
// internal transfers, manufacturing components. Quotations = sale order
// lines of the product on draft / sent orders whose "valid until" hasn't
// passed (none = still open). Logic pure + node tested (odooProductDemand.test.js).

const { m2oId, m2oName, str, num, round2, saudiDay, typeParts } = require('./odooSync/sales');
const { ALLOWED_COMPANY_IDS } = require('./odoo');

const CTX = { allowed_company_ids: ALLOWED_COMPANY_IDS };
const COMPANY = ['company_id', 'in', ALLOWED_COMPANY_IDS];
const MOVE_FIELDS = ['picking_id', 'picking_type_id', 'location_id', 'quantity', 'product_uom_qty', 'product_uom', 'origin', 'reference',
  'raw_material_production_id', 'partner_id', 'state', 'date'];

/** ~4 Odoo calls (1.1 s apart). */
async function readProductDemand(odoo, productId) {
  const moves = await odoo.call('stock.move', 'search_read', [[
    ['product_id', '=', productId], ['state', 'in', ['assigned', 'partially_available']],
    ['location_id.usage', '=', 'internal'], ['quantity', '>', 0], COMPANY,
  ]], { fields: MOVE_FIELDS, limit: 500, order: 'date, id', context: CTX });
  const locIds = [...new Set(moves.map((m) => m2oId(m.location_id)).filter(Boolean))];
  const pickIds = [...new Set(moves.map((m) => m2oId(m.picking_id)).filter(Boolean))];
  const locations = locIds.length
    ? await odoo.call('stock.location', 'read', [locIds, ['warehouse_id']], { context: CTX }) : [];
  const pickings = pickIds.length
    ? await odoo.call('stock.picking', 'read', [pickIds, ['partner_id', 'sale_id', 'scheduled_date']], { context: CTX }) : [];
  const lines = await odoo.call('sale.order.line', 'search_read', [[
    ['product_id', '=', productId], ['order_id.state', 'in', ['draft', 'sent']], ['display_type', '=', false], COMPANY,
  ]], { fields: ['order_id', 'product_uom_qty', 'product_uom', 'price_subtotal', 'order_partner_id', 'salesman_id'], limit: 500, context: CTX });
  const orderIds = [...new Set(lines.map((l) => m2oId(l.order_id)).filter(Boolean))];
  const orders = orderIds.length
    ? await odoo.call('sale.order', 'read', [orderIds, ['validity_date', 'date_order', 'state', 'partner_id']], { context: CTX }) : [];
  return { moves, locations, pickings, lines, orders };
}

/** Raw Odoo rows → {reserved, quotations}. Pure. [today] = 'yyyy-MM-dd' (Saudi). */
function shapeDemand({ moves = [], locations = [], pickings = [], lines = [], orders = [] }, today) {
  const loc = new Map(locations.map((l) => [l.id, l]));
  const pick = new Map(pickings.map((p) => [p.id, p]));
  const reserved = moves.map((m) => {
    const p = pick.get(m2oId(m.picking_id)) || {};
    const l = loc.get(m2oId(m.location_id)) || {};
    const [typeWarehouse, type] = typeParts(m.picking_type_id);
    const mo = m2oId(m.raw_material_production_id);
    return {
      moveId: m.id,
      warehouseId: m2oId(l.warehouse_id),
      warehouse: m2oName(l.warehouse_id) || typeWarehouse,
      kind: mo ? 'production' : /deliver|out/i.test(type) || /\/OUT\//.test(m2oName(m.picking_id)) ? 'delivery' : 'transfer',
      type,
      ref: m2oName(m.picking_id) || m2oName(m.raw_material_production_id) || str(m.reference),
      pickingId: m2oId(m.picking_id),
      customer: m2oName(p.partner_id) || m2oName(m.partner_id),
      saleId: m2oId(p.sale_id),
      saleName: m2oName(p.sale_id) || (/^S\d+$/.test(str(m.origin)) ? str(m.origin) : ''),
      scheduled: str(p.scheduled_date) || str(m.date),
      day: saudiDay(str(p.scheduled_date) || str(m.date)),
      qty: round2(num(m.quantity)),
      uom: m2oName(m.product_uom),
      demand: round2(num(m.product_uom_qty)),
      partial: m.state === 'partially_available',
    };
  }).sort((a, b) => (a.scheduled || '').localeCompare(b.scheduled || '') || a.moveId - b.moveId);

  const ord = new Map(orders.map((o) => [o.id, o]));
  const byOrder = new Map();
  for (const l of lines) {
    const id = m2oId(l.order_id);
    const o = ord.get(id);
    if (!o || !['draft', 'sent'].includes(o.state)) continue;
    const validity = str(o.validity_date);
    if (validity && validity < today) continue; // expired
    const q = byOrder.get(id) || {
      orderId: id, name: m2oName(l.order_id), customer: m2oName(l.order_partner_id) || m2oName(o.partner_id),
      salesperson: m2oName(l.salesman_id).replace(/\s*@.*$/, ''), state: o.state, validity: validity || null,
      day: saudiDay(str(o.date_order)), qty: 0, untaxed: 0, uom: m2oName(l.product_uom),
    };
    q.qty = round2(q.qty + num(l.product_uom_qty));
    q.untaxed = round2(q.untaxed + num(l.price_subtotal));
    byOrder.set(id, q);
  }
  const quotations = [...byOrder.values()].sort((a, b) => b.qty - a.qty || b.orderId - a.orderId);
  return { reserved, quotations };
}

/** Hides customer / order names of orders the caller may not see (own /
 *  team Sales access); [sees](saleId) → bool. Rows without an order (internal
 *  transfers, manufacturing) stay. Pure. */
function maskDemand({ reserved, quotations }, sees) {
  const hide = (r, id) => (id && !sees(id) ? { ...r, customer: '', saleName: '', name: '', salesperson: '', hidden: true } : r);
  return {
    reserved: reserved.map((r) => hide(r, r.saleId)),
    quotations: quotations.map((q) => hide({ ...q }, q.orderId)).map((q) => (q.hidden ? { ...q, untaxed: 0 } : q)),
  };
}

module.exports = { readProductDemand, shapeDemand, maskDemand };
