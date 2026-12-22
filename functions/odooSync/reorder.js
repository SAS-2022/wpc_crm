// Min / max and purchase planning data (ERP phase 2, Purchasing, 2026-12-17).
// READ-ONLY on Odoo (live). One doc per product that was sold in the last 25
// months, has a reordering rule, is on an open RFQ / PO or on an open
// customer quotation:
//   erp_reorder/{productId} {
//     productId,
//     sold: {'yyyy-MM': qty}          sale.report, confirmed orders, product's own unit
//     rules: [{id, warehouseId, warehouse, min, max, multiple, trigger}]   Odoo reordering rules
//     onOrder: [{orderId, name, state, vendor, qty, received, planned}]    open RFQs / POs
//     quotes: {orders, customers, qty}  open customer quotations (validity not passed) —
//                                       counts only: names stay behind Sales access (odooProductDemand)
//     vendors: [{id, name, price, currency, minQty}]   Odoo vendor prices, main vendor first
//     inTransfer: {qty, moves: [{ref, from, to, qty}]}  stock Odoo holds for a
//       transfer between our own locations (e.g. the Saudi Warehouse's second
//       step KSA/Input → KSA/Stock, or WHJ → WHD). Odoo counts it as reserved,
//       so its "free" leaves it out; it is still ours and not promised to any
//       customer, so the app adds it back (2026-12-21, user: 1,052 of SW 291
//       in KSA/Input showed as 0 free).
//   }
// + erp_meta/reorder {at, months}. The min / max themselves are calculated in
// the app from the settings (settings/reorder): user decisions 2026-12-17 —
// Min = cover months (3) of average monthly sales, Max = Min + lead time,
// one company-wide number per product, written to the replenishment
// warehouse's rule (test database first).
// ~6 Odoo calls: sale.report read_group (one call for 25 months, ~2 s),
// orderpoints, open PO lines, open quotation lines + their orders, vendor
// prices (+ variants of template-wide prices).

const { ALLOWED_COMPANY_IDS } = require('../odoo');
const { CTX, m2oId, m2oName, str, num, round2, readPartners, customerOf } = require('./sales');

const COMPANY = ['company_id', 'in', ALLOWED_COMPANY_IDS];
const SOLD_MONTHS = 25;
const OPEN_PO_STATES = ['draft', 'sent', 'to approve', 'purchase'];

/** 'yyyy-MM' of the first month read: [months] back from [now]'s month (UTC). */
function firstMonth(now, months = SOLD_MONTHS) {
  const d = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() - (months - 1), 1));
  return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, '0')}`;
}

/** Saudi day of today 'yyyy-MM-dd'. */
const saudiToday = (now) => new Date(now.getTime() + 3 * 3600 * 1000).toISOString().slice(0, 10);

async function readReorder(odoo, { now = new Date() } = {}) {
  const from = `${firstMonth(now)}-01`;
  const sold = await odoo.call('sale.report', 'read_group', [
    [COMPANY, ['state', '=', 'sale'], ['date', '>=', from]],
    ['product_uom_qty:sum'], ['product_id', 'date:month'],
  ], { lazy: false, context: CTX });
  const rules = await odoo.searchReadAll('stock.warehouse.orderpoint', [COMPANY, ['active', '=', true]],
    ['product_id', 'warehouse_id', 'product_min_qty', 'product_max_qty', 'qty_multiple', 'trigger'], { context: { ...CTX, active_test: true } });
  const poLines = await odoo.searchReadAll('purchase.order.line', [
    COMPANY, ['display_type', '=', false], ['state', 'in', OPEN_PO_STATES], ['order_id.receipt_status', '!=', 'full'],
  ], ['order_id', 'product_id', 'product_qty', 'qty_received', 'state', 'date_planned', 'partner_id'], { context: CTX });
  // Last prices paid: lines of confirmed purchase orders (newest per vendor).
  const boughtLines = await odoo.searchReadAll('purchase.order.line', [
    COMPANY, ['display_type', '=', false], ['state', 'in', ['purchase', 'done']], ['price_unit', '>', 0],
  ], ['order_id', 'product_id', 'price_unit', 'discount', 'currency_id', 'partner_id', 'date_order', 'product_qty', 'product_uom'], { context: CTX });
  const quoteLines = await odoo.searchReadAll('sale.order.line', [
    COMPANY, ['display_type', '=', false], ['state', 'in', ['draft', 'sent']],
  ], ['order_id', 'product_id', 'product_uom_qty', 'order_partner_id'], { context: CTX });
  const orderIds = [...new Set(quoteLines.map((l) => m2oId(l.order_id)).filter(Boolean))];
  const quoteOrders = orderIds.length
    ? await odoo.call('sale.order', 'read', [orderIds, ['validity_date', 'partner_id']], { context: CTX })
    : [];
  const partners = quoteOrders.length ? await readPartners(odoo, quoteOrders.map((o) => m2oId(o.partner_id))) : new Map();
  const vendorPrices = await odoo.searchReadAll('product.supplierinfo', [['company_id', 'in', [false, ...ALLOWED_COMPANY_IDS]]],
    ['partner_id', 'product_id', 'product_tmpl_id', 'price', 'currency_id', 'min_qty', 'sequence', 'date_end'], { context: { ...CTX, active_test: true } });
  const tmplIds = [...new Set(vendorPrices.filter((v) => !v.product_id).map((v) => m2oId(v.product_tmpl_id)).filter(Boolean))];
  const variants = tmplIds.length
    ? await odoo.searchReadAll('product.product', [['product_tmpl_id', 'in', tmplIds]], ['product_tmpl_id'], { context: CTX })
    : [];
  // Reserved for transfers between our own locations (not for customers).
  const internalMoves = await odoo.searchReadAll('stock.move', [
    COMPANY, ['state', 'in', ['assigned', 'partially_available']],
    ['location_id.usage', '=', 'internal'], ['location_dest_id.usage', 'in', ['internal', 'transit']],
  ], ['product_id', 'quantity', 'reference', 'location_id', 'location_dest_id'], { context: CTX });
  return {
    rows: buildReorderRows({ sold, rules, poLines, boughtLines, quoteLines, quoteOrders, partners, vendorPrices, variants, internalMoves, today: saudiToday(now) }),
    extra: { months: SOLD_MONTHS, from },
  };
}

/** Month key 'yyyy-MM' of a sale.report month group. */
function monthOf(g) {
  const r = g.__range && g.__range['date:month'];
  if (r && typeof r.from === 'string') return r.from.slice(0, 7);
  return null;
}

/** Everything per product. Pure (tested). */
function buildReorderRows({ sold = [], rules = [], poLines = [], boughtLines = [], quoteLines = [], quoteOrders = [], partners = new Map(), vendorPrices = [], variants = [], internalMoves = [], today }) {
  const rows = new Map();
  const row = (id) => {
    if (!rows.has(id)) {
      rows.set(id, { id, sold: {}, rules: [], onOrder: [], quotes: { orders: 0, customers: 0, qty: 0 }, vendors: [], lastBuys: [], inTransfer: { qty: 0, moves: [] } });
    }
    return rows.get(id);
  };
  for (const g of sold) {
    const id = m2oId(g.product_id);
    const m = monthOf(g);
    const q = num(g.product_uom_qty);
    if (!id || !m || !q) continue;
    const r = row(id);
    r.sold[m] = round2((r.sold[m] || 0) + q);
  }
  for (const x of rules) {
    const id = m2oId(x.product_id);
    if (!id) continue;
    row(id).rules.push({
      id: x.id,
      warehouseId: m2oId(x.warehouse_id),
      warehouse: m2oName(x.warehouse_id),
      min: num(x.product_min_qty),
      max: num(x.product_max_qty),
      multiple: num(x.qty_multiple),
      trigger: str(x.trigger),
    });
  }
  for (const l of poLines) {
    const id = m2oId(l.product_id);
    const qty = num(l.product_qty);
    const received = num(l.qty_received);
    if (!id || qty <= 0 || received >= qty) continue;
    row(id).onOrder.push({
      orderId: m2oId(l.order_id),
      name: m2oName(l.order_id),
      state: str(l.state),
      vendor: m2oName(l.partner_id),
      qty,
      received,
      planned: str(l.date_planned) || null,
    });
  }
  // Last prices paid, newest first, one per vendor (at most 4).
  const bought = [...boughtLines].sort((a, b) => str(b.date_order).localeCompare(str(a.date_order)) || b.id - a.id);
  for (const l of bought) {
    const id = m2oId(l.product_id);
    if (!id) continue;
    const list = row(id).lastBuys;
    const vendorId = m2oId(l.partner_id);
    if (list.length >= 4 || list.some((x) => x.vendorId === vendorId)) continue;
    list.push({
      vendorId,
      vendor: m2oName(l.partner_id),
      price: round2(num(l.price_unit) * (1 - num(l.discount) / 100)),
      currency: m2oName(l.currency_id),
      orderId: m2oId(l.order_id),
      order: m2oName(l.order_id),
      day: str(l.date_order) ? saudiToday(new Date(`${str(l.date_order).replace(' ', 'T')}Z`)) : null,
      qty: num(l.product_qty),
      uom: m2oName(l.product_uom),
    });
  }
  // Open quotations: validity not passed (none = open), counted per order.
  const orders = new Map(quoteOrders.map((o) => [o.id, o]));
  const perProduct = new Map();
  for (const l of quoteLines) {
    const id = m2oId(l.product_id);
    const o = orders.get(m2oId(l.order_id));
    if (!id || !o) continue;
    const validity = str(o.validity_date);
    if (validity && validity < today) continue;
    if (!perProduct.has(id)) perProduct.set(id, { orders: new Set(), customers: new Set(), qty: 0 });
    const p = perProduct.get(id);
    p.orders.add(o.id);
    const c = customerOf(m2oId(o.partner_id), { partners, links: new Map() });
    p.customers.add(c.customerId || m2oId(o.partner_id));
    p.qty += num(l.product_uom_qty);
  }
  for (const [id, p] of perProduct) row(id).quotes = { orders: p.orders.size, customers: p.customers.size, qty: round2(p.qty) };
  // Vendor prices: per variant, or per template (every variant of it).
  const variantsOf = new Map();
  for (const v of variants) {
    const t = m2oId(v.product_tmpl_id);
    if (!variantsOf.has(t)) variantsOf.set(t, []);
    variantsOf.get(t).push(v.id);
  }
  const prices = [...vendorPrices]
    .filter((v) => !str(v.date_end) || str(v.date_end) >= today)
    .sort((a, b) => num(a.sequence) - num(b.sequence) || a.id - b.id);
  for (const v of prices) {
    const ids = v.product_id ? [m2oId(v.product_id)] : (variantsOf.get(m2oId(v.product_tmpl_id)) || []);
    for (const id of ids) {
      if (!rows.has(id)) continue; // only products that matter here
      const list = row(id).vendors;
      if (list.some((x) => x.id === m2oId(v.partner_id) && x.minQty === num(v.min_qty))) continue;
      if (list.length >= 6) continue;
      list.push({ id: m2oId(v.partner_id), name: m2oName(v.partner_id), price: num(v.price), currency: m2oName(v.currency_id), minQty: num(v.min_qty) });
    }
  }
  for (const m of internalMoves) {
    const id = m2oId(m.product_id);
    const qty = num(m.quantity);
    if (!id || qty <= 0) continue;
    const t = row(id).inTransfer;
    t.qty = round2(t.qty + qty);
    if (t.moves.length < 8) t.moves.push({ ref: str(m.reference), from: m2oName(m.location_id), to: m2oName(m.location_dest_id), qty });
  }
  for (const r of rows.values()) {
    r.rules.sort((a, b) => a.warehouseId - b.warehouseId || a.id - b.id);
    r.onOrder.sort((a, b) => a.orderId - b.orderId);
  }
  return [...rows.values()];
}

/** Every month of the window gets a key (null = nothing sold): writes merge,
 *  so a month that dropped to nothing would otherwise keep its old quantity. */
function soldDoc(sold, from, months = SOLD_MONTHS) {
  const out = {};
  if (from) {
    const [y, m] = from.split('-').map(Number);
    for (let i = 0; i < months; i++) {
      const d = new Date(Date.UTC(y, m - 1 + i, 1));
      out[`${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, '0')}`] = null;
    }
  }
  return { ...out, ...sold };
}

function toReorderDoc(r, extra = {}) {
  if (!r || !r.id) return null;
  return { id: r.id, doc: { productId: r.id, sold: soldDoc(r.sold, extra.from, extra.months), rules: r.rules, onOrder: r.onOrder, quotes: r.quotes, vendors: r.vendors, lastBuys: r.lastBuys || [],
    inTransfer: r.inTransfer || { qty: 0, moves: [] } } };
}

const reorderSpec = {
  id: 'reorder',
  collection: 'erp_reorder',
  mode: 'full',
  read: (odoo) => readReorder(odoo),
  toDocs: toReorderDoc,
  afterWrite: (store, extra, now) => store.write('erp_meta', [{ id: 'reorder', data: { at: now, months: extra.months, from: extra.from } }]),
};

module.exports = { reorderSpec, buildReorderRows, toReorderDoc, soldDoc, firstMonth, readReorder };
