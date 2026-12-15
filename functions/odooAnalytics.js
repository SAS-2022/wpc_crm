// Sales analytics for the dashboard (2026-12-13, read only, developer page
// for now). Read nightly (and on request) instead of per client:
//  - every sales order / quotation as a small row (no lines),
//  - order lines summed by product × customer for each of the last 24 months
//    (read_group, one call a month),
// tied to CRM clients through `odoo_links` (customer → its commercial
// partner → the client linked to it). "DONT USE - SC" is never read.

const { IGNORED_COMPANY_IDS, ALLOWED_COMPANY_IDS } = require('./odoo');

const ANALYTICS_MONTHS = 24;
const ORDER_FIELDS = ['state', 'date_order', 'partner_id', 'amount_untaxed', 'amount_total', 'company_id', 'user_id'];
const PRODUCT_FIELDS = ['display_name', 'default_code', 'x_studio_internal_reference', 'x_studio_color_1', 'uom_id'];
const SAUDI_MS = 3 * 3600 * 1000;

const m2o = (v) => (Array.isArray(v) ? { id: v[0], name: String(v[1] || '') } : null);
const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : 0);
const str = (v) => (typeof v === 'string' ? v : '');
const round2 = (v) => Math.round(v * 100) / 100;

/** Odoo UTC 'yyyy-MM-dd HH:mm:ss' → Saudi day 'yyyy-MM-dd'. */
function saudiDayOf(utc) {
  if (!utc) return '';
  const t = Date.parse(`${utc.replace(' ', 'T')}Z`);
  return Number.isFinite(t) ? new Date(t + SAUDI_MS).toISOString().slice(0, 10) : '';
}

/** The last `n` months ending with the month of `today` ('yyyy-MM-dd'), oldest first, as 'yyyy-MM'. */
function lastMonths(today, n = ANALYTICS_MONTHS) {
  const [y, m] = today.split('-').map(Number);
  const out = [];
  for (let i = n - 1; i >= 0; i--) {
    const d = new Date(Date.UTC(y, m - 1 - i, 1));
    out.push(d.toISOString().slice(0, 7));
  }
  return out;
}

/** Saudi month 'yyyy-MM' → [start, end) as Odoo UTC datetimes. */
function monthBounds(month) {
  const [y, m] = month.split('-').map(Number);
  const fmt = (ms) => new Date(ms - SAUDI_MS).toISOString().slice(0, 19).replace('T', ' ');
  return [fmt(Date.UTC(y, m - 1, 1)), fmt(Date.UTC(y, m, 1))];
}

/** Reads the aggregates (~35 calls, ~45 s). `links` = [{clientId, odooIds}]. */
async function readAnalytics(odoo, links, today) {
  const ctx = { context: { active_test: false, allowed_company_ids: ALLOWED_COMPANY_IDS } };
  const orders = await odoo.searchReadAll('sale.order', [['company_id', 'not in', IGNORED_COMPANY_IDS]], ORDER_FIELDS, ctx);
  const months = lastMonths(today);
  const groups = [];
  for (const month of months) {
    const [from, to] = monthBounds(month);
    const rows = await odoo.call('sale.order.line', 'read_group', [
      [['state', '=', 'sale'], ['company_id', 'in', ALLOWED_COMPANY_IDS], ['display_type', '=', false],
        ['order_id.date_order', '>=', from], ['order_id.date_order', '<', to]],
      ['price_subtotal:sum', 'product_uom_qty:sum'],
      ['product_id', 'order_partner_id', 'company_id'],
    ], { lazy: false, ...ctx });
    for (const r of rows) groups.push({ ...r, month });
  }
  const partnerIds = [...new Set([
    ...orders.map((o) => (m2o(o.partner_id) || {}).id),
    ...groups.map((g) => (m2o(g.order_partner_id) || {}).id),
  ].filter(Boolean))];
  const partners = [];
  for (let i = 0; i < partnerIds.length; i += 500) {
    partners.push(...await odoo.call('res.partner', 'read',
      [partnerIds.slice(i, i + 500), ['commercial_partner_id', 'display_name']], ctx));
  }
  const productIds = [...new Set(groups.map((g) => (m2o(g.product_id) || {}).id).filter(Boolean))];
  const products = [];
  for (let i = 0; i < productIds.length; i += 500) {
    products.push(...await odoo.call('product.product', 'read', [productIds.slice(i, i + 500), PRODUCT_FIELDS], ctx));
  }
  return shapeAnalytics({ orders, groups, partners, products, links, months });
}

/** Odoo rows → compact rows for the app. Pure (tested). */
function shapeAnalytics({ orders = [], groups = [], partners = [], products = [], links = [], months = [] }) {
  // Odoo id → CRM client: a linked id, else its commercial partner's.
  const clientOfOdoo = new Map();
  for (const l of links) for (const id of l.odooIds || []) clientOfOdoo.set(id, l.clientId);
  const partnerById = new Map(partners.map((p) => [p.id, p]));
  const top = (id) => (m2o((partnerById.get(id) || {}).commercial_partner_id) || {}).id || id;
  const clientOf = (id) => clientOfOdoo.get(id) ?? clientOfOdoo.get(top(id)) ?? null;
  // Customers we keep a name for: those not linked to a client.
  const names = {};
  const keyOf = (id) => {
    const c = clientOf(id);
    if (c) return { c };
    const t = top(id);
    names[t] ||= str((partnerById.get(t) || {}).display_name) || `#${t}`;
    return { p: t };
  };

  const shapedOrders = [];
  for (const o of orders) {
    const partner = m2o(o.partner_id);
    const day = saudiDayOf(o.date_order);
    if (!partner || !day) continue;
    if (num(o.amount_total) === 0 && o.state !== 'sale') continue; // empty quotation
    shapedOrders.push({
      id: o.id,
      ...keyOf(partner.id),
      s: o.state,
      d: day,
      u: round2(num(o.amount_untaxed)),
      co: (m2o(o.company_id) || {}).id || null,
      sp: (m2o(o.user_id) || {}).name || '',
    });
  }

  const lines = [];
  for (const g of groups) {
    const prod = m2o(g.product_id);
    const partner = m2o(g.order_partner_id);
    if (!prod || !partner) continue;
    lines.push({
      m: g.month,
      pr: prod.id,
      ...keyOf(partner.id),
      co: (m2o(g.company_id) || {}).id || null,
      a: round2(num(g.price_subtotal)),
      q: round2(num(g.product_uom_qty)),
    });
  }

  const shapedProducts = products.map((p) => ({
    id: p.id,
    n: str(p.display_name).replace(/^\[[^\]]*\]\s*/, ''),
    dc: str(p.x_studio_internal_reference),
    cl: (m2o(p.x_studio_color_1) || {}).name || '',
    uom: (m2o(p.uom_id) || {}).name || '',
  }));

  return {
    months,
    orders: shapedOrders,
    lines,
    products: shapedProducts,
    partners: Object.entries(names).map(([id, n]) => ({ id: Number(id), n })),
    counts: {
      orders: shapedOrders.length,
      linkedOrders: shapedOrders.filter((o) => o.c).length,
      lines: lines.length,
    },
  };
}

module.exports = { readAnalytics, shapeAnalytics, lastMonths, monthBounds, saudiDayOf, ANALYTICS_MONTHS };
