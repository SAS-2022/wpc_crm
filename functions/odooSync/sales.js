// Sales mirror (ERP plan step 5, 2026-12-14). READ-ONLY on Odoo.
//   sale.order (+ lines)          → erp_sale_orders/{id} (header) + erp_sale_lines/{id} {lines}
//   stock.picking outgoing (+ moves) → erp_deliveries/{id} (header) + erp_delivery_moves/{id} {moves}
// Cursor mode: each run reads the orders / deliveries whose own write_date or
// one of whose lines / moves changed since the last run. Companies 1 and 4
// only ("DONT USE - SC" = 2 is never read). Customers are tied to CRM clients
// by `odoo_links` (a linked partner id, else its commercial partner's), passed
// in by index.js as `links` (Map partnerId → clientId).

const { ALLOWED_COMPANY_IDS } = require('../odoo');

const CTX = { active_test: false, allowed_company_ids: ALLOWED_COMPANY_IDS };
const COMPANY = ['company_id', 'in', ALLOWED_COMPANY_IDS];

const ORDER_FIELDS = [
  'name', 'state', 'date_order', 'validity_date', 'commitment_date', 'user_id', 'partner_id', 'amount_untaxed',
  'amount_tax', 'amount_total', 'currency_id', 'invoice_status', 'delivery_status', 'company_id', 'client_order_ref',
  'write_date', 'access_token', 'team_id',
];
const LINE_FIELDS = [
  'order_id', 'product_id', 'name', 'product_uom_qty', 'qty_delivered', 'qty_invoiced', 'price_unit',
  'discount', 'price_subtotal', 'price_total', 'product_uom', 'sequence', 'write_date',
  'qty_to_invoice', 'untaxed_amount_to_invoice', 'untaxed_amount_invoiced', 'display_type',
];
const PICKING_FIELDS = [
  'name', 'state', 'scheduled_date', 'date_deadline', 'date_done', 'origin', 'partner_id', 'sale_id',
  'picking_type_id', 'location_id', 'company_id', 'carrier_id', 'carrier_tracking_ref', 'user_id', 'backorder_id',
  'priority', 'write_date', 'x_studio_google_pin',
];
const MOVE_FIELDS = ['picking_id', 'product_id', 'product_uom_qty', 'quantity', 'product_uom', 'state', 'description_picking', 'write_date'];
const PRODUCT_FIELDS = ['default_code', 'x_studio_internal_reference', 'x_studio_color_1', 'weight', 'volume'];

const m2oId = (v) => (Array.isArray(v) ? v[0] : null);
const m2oName = (v) => (Array.isArray(v) ? String(v[1] || '') : '');
const str = (v) => (typeof v === 'string' ? v.trim() : '');
const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : 0);
const round2 = (v) => Math.round(v * 100) / 100;
const chunks = (ids, n) => { const out = []; for (let i = 0; i < ids.length; i += n) out.push(ids.slice(i, i + n)); return out; };
const productName = (v) => m2oName(v).replace(/^\[[^\]]*\]\s*/, '');

/** Odoo UTC datetime "2026-12-13 21:30:00" → Saudi day "2026-12-14" (UTC+3). */
function saudiDay(s) {
  const t = Date.parse(`${str(s).replace(' ', 'T')}Z`);
  if (!Number.isFinite(t)) return str(s).slice(0, 10) || null;
  return new Date(t + 3 * 3600 * 1000).toISOString().slice(0, 10);
}

/** A short search text from line names / refs / decors (≤ 600 characters). */
function searchText(parts) {
  const seen = new Set();
  let out = '';
  for (const p of parts) {
    const t = str(p);
    if (!t || seen.has(t)) continue;
    seen.add(t);
    if (out.length + t.length + 1 > 600) break;
    out += (out ? ' ' : '') + t;
  }
  return out;
}

/** CRM client of an Odoo partner: the partner linked, else its commercial partner. */
function customerOf(partnerId, { partners, links }) {
  const p = partners.get(partnerId) || {};
  const topId = m2oId(p.commercial_partner_id) || partnerId;
  const top = partners.get(topId) || {};
  return {
    customerId: topId || null,
    customer: str(top.display_name) || m2oName(p.commercial_partner_id) || str(p.display_name),
    clientId: (links && (links.get(partnerId) || links.get(topId))) || null,
  };
}

/** Country and state of a customer (the commercial partner's, else the
 * contact's) — Sales Report rules / groups (2026-12-22). */
function placeOf(partnerId, partners) {
  const p = partners.get(partnerId) || {};
  const top = partners.get(m2oId(p.commercial_partner_id)) || {};
  const country = m2oName(top.country_id) || m2oName(p.country_id);
  // `region`, not `state`: the order doc's `state` is its Odoo status.
  const region = m2oName(top.state_id) || m2oName(p.state_id);
  return { country, region };
}

/** Partners (with their commercial partner) + products of the rows. */
const PARTNER_FIELDS = ['display_name', 'commercial_partner_id', 'country_id', 'state_id'];
async function readPartners(odoo, ids) {
  const out = new Map();
  for (const part of chunks([...new Set(ids.filter(Boolean))], 500)) {
    const rows = await odoo.call('res.partner', 'read', [part, PARTNER_FIELDS], { context: CTX });
    for (const r of rows) out.set(r.id, r);
  }
  // Commercial partners not read yet (their name).
  const tops = [...new Set([...out.values()].map((p) => m2oId(p.commercial_partner_id)).filter((id) => id && !out.has(id)))];
  for (const part of chunks(tops, 500)) {
    const rows = await odoo.call('res.partner', 'read', [part, PARTNER_FIELDS], { context: CTX });
    for (const r of rows) out.set(r.id, r);
  }
  return out;
}

async function readProducts(odoo, ids) {
  const out = new Map();
  for (const part of chunks([...new Set(ids.filter(Boolean))], 500)) {
    const rows = await odoo.call('product.product', 'read', [part, PRODUCT_FIELDS], { context: CTX });
    for (const r of rows) out.set(r.id, r);
  }
  return out;
}

/** Ids of records changed since the cursor, directly or through a child line. */
async function changedIds(odoo, { model, since, domain, childModel, parentField, childDomain = [] }) {
  const ids = new Set();
  const own = await odoo.searchReadAll(model, [...domain, ['write_date', '>=', since]], ['id'], { context: CTX });
  for (const r of own) ids.add(r.id);
  if (!childModel) return [...ids];
  const kids = await odoo.searchReadAll(childModel, [...childDomain, ['write_date', '>=', since]], [parentField], { context: CTX });
  for (const k of kids) if (m2oId(k[parentField])) ids.add(m2oId(k[parentField]));
  return [...ids];
}

/** Headers (all, or those changed since) + their children, in chunks of 1000. */
async function readWithChildren(odoo, { model, fields, domain, since, ids: only, childModel, childFields, parentField, childDomain = [] }) {
  let rows;
  if (only) {
    rows = await odoo.searchReadAll(model, [...domain, ['id', 'in', only]], fields, { context: CTX });
  } else if (!since) {
    rows = await odoo.searchReadAll(model, domain, fields, { context: CTX });
  } else {
    const ids = await changedIds(odoo, { model, since, domain, childModel, parentField, childDomain });
    rows = [];
    for (const part of chunks(ids, 1000)) {
      rows.push(...await odoo.searchReadAll(model, [...domain, ['id', 'in', part]], fields, { context: CTX }));
    }
  }
  const children = [];
  if (!childModel) return { rows, children, newest: null };
  for (const part of chunks(rows.map((r) => r.id), 1000)) {
    children.push(...await odoo.searchReadAll(childModel, [...childDomain, [parentField, 'in', part]], childFields, { context: CTX }));
  }
  const newest = children.reduce((m, c) => (typeof c.write_date === 'string' && c.write_date > m ? c.write_date : m), '') || null;
  return { rows, children, newest };
}

// --- Sale orders -------------------------------------------------------------

/** [sections] = also section / note lines (quotations written from WPC). */
async function readOrders(odoo, { since, ids, links, sections = false } = {}) {
  const { rows, children, newest } = await readWithChildren(odoo, {
    model: 'sale.order', fields: ORDER_FIELDS, domain: [COMPANY], since, ids,
    childModel: 'sale.order.line', childFields: LINE_FIELDS, parentField: 'order_id',
    childDomain: sections ? [] : [['display_type', '=', false]],
  });
  const partners = rows.length ? await readPartners(odoo, rows.map((r) => m2oId(r.partner_id))) : new Map();
  const products = children.length ? await readProducts(odoo, children.map((l) => m2oId(l.product_id))) : new Map();
  return { rows, extra: { lines: groupBy(children, 'order_id'), partners, products, links: links || new Map(), newest } };
}

function groupBy(rows, field) {
  const out = new Map();
  for (const r of rows) {
    const id = m2oId(r[field]);
    if (!id) continue;
    if (!out.has(id)) out.set(id, []);
    out.get(id).push(r);
  }
  return out;
}

function lineOf(l, products) {
  const info = products.get(m2oId(l.product_id)) || {};
  return {
    id: l.id,
    productId: m2oId(l.product_id),
    product: productName(l.product_id),
    ref: str(info.default_code),
    decorCode: str(info.x_studio_internal_reference),
    color: m2oName(info.x_studio_color_1),
    description: str(l.name),
    qty: num(l.product_uom_qty),
    delivered: num(l.qty_delivered),
    invoiced: num(l.qty_invoiced),
    toInvoiceQty: num(l.qty_to_invoice),
    toInvoice: num(l.untaxed_amount_to_invoice),
    invoicedAmount: num(l.untaxed_amount_invoiced),
    priceUnit: num(l.price_unit),
    discount: num(l.discount),
    subtotal: num(l.price_subtotal),
    total: num(l.price_total),
    uom: m2oName(l.product_uom),
    ...(l.display_type === 'line_section' ? { kind: 'section' } : l.display_type === 'line_note' ? { kind: 'note' } : {}),
  };
}

// Sales analysis (Odoo's sale.report): per order a flat number list `r`,
// REPORT_STRIDE (`s`) numbers a line — product id (0 = none), qty ordered,
// delivered, invoiced, qty to invoice, untaxed amount to invoice, subtotal (excl.
// VAT), total (incl. VAT), untaxed amount invoiced, unit price, discount %,
// discount amount, gross weight, volume — and `u` the unit of measure of each
// line. Order fields (date, salesperson, customer, state …) come from the
// header doc, product fields from erp_products, so the report reads little.
// (Rows written before 2026-12-15 v4 have 8 numbers a line and no `s` / `u`.)
const REPORT_STRIDE = 14;
function reportOf(shaped, products = new Map()) {
  const r = [];
  const u = [];
  for (const l of shaped) {
    if (!l.productId && !l.subtotal && !l.qty) continue; // sections / notes
    const info = products.get(l.productId) || {};
    r.push(
      l.productId || 0, l.qty, l.delivered, l.invoiced, l.toInvoiceQty, round2(l.toInvoice), round2(l.subtotal), round2(l.total),
      round2(l.invoicedAmount || 0), l.priceUnit, l.discount, round2((l.qty * l.priceUnit * l.discount) / 100),
      round2(num(info.weight) * l.qty), Math.round(num(info.volume) * l.qty * 1e6) / 1e6,
    );
    u.push(l.uom || '');
  }
  return { r, s: REPORT_STRIDE, u };
}

/** One sale.order → header doc + lines. Pure (tested). */
function toOrderDocs(o, { lines = new Map(), partners = new Map(), products = new Map(), links = new Map() } = {}) {
  if (!o || !o.id) return null;
  const rows = [...(lines.get(o.id) || [])].sort((a, b) => num(a.sequence) - num(b.sequence) || a.id - b.id);
  const shaped = rows.map((l) => lineOf(l, products));
  const partnerId = m2oId(o.partner_id);
  const delivered = shaped.length > 0 && shaped.every((l) => l.delivered >= l.qty);
  return {
    id: o.id,
    doc: {
      id: o.id,
      name: str(o.name),
      state: str(o.state),
      date: str(o.date_order),
      day: saudiDay(o.date_order),
      month: (saudiDay(o.date_order) || '').slice(0, 7),
      validity: str(o.validity_date),
      commitment: str(o.commitment_date),
      salesperson: m2oName(o.user_id),
      salespersonId: m2oId(o.user_id),
      team: m2oName(o.team_id),
      company: m2oName(o.company_id),
      companyId: m2oId(o.company_id),
      contact: m2oName(o.partner_id),
      partnerId,
      ...customerOf(partnerId, { partners, links }),
      ...placeOf(partnerId, partners),
      customerRef: str(o.client_order_ref),
      untaxed: num(o.amount_untaxed),
      tax: num(o.amount_tax),
      total: num(o.amount_total),
      currency: m2oName(o.currency_id) || 'SAR',
      invoiceStatus: str(o.invoice_status),
      deliveryStatus: str(o.delivery_status),
      // Value not yet delivered (confirmed orders; excl. VAT, by line).
      toDeliver: round2(shaped.reduce((s, l) => s + (l.qty > 0 && l.delivered < l.qty ? l.subtotal * (1 - l.delivered / l.qty) : 0), 0)),
      fullyDelivered: delivered,
      // Odoo's "To invoice" (excl. VAT): what the lines may be invoiced for now
      // (ordered or delivered qty, by the product's invoicing policy, minus invoiced).
      toInvoice: round2(shaped.reduce((s, l) => s + (l.toInvoice || 0), 0)),
      hasPdf: !!str(o.access_token),
      lineCount: shaped.length,
      products: searchText(shaped.flatMap((l) => [l.ref, l.decorCode, l.product])),
      writeDate: str(o.write_date) || null,
    },
    detail: { lines: shaped },
    more: { erp_sale_report: reportOf(shaped, products) },
  };
}

const saleOrdersSpec = {
  id: 'sale_orders',
  collection: 'erp_sale_orders',
  detailCollection: 'erp_sale_lines',
  mode: 'cursor',
  version: 5, // 5: country / state (2026-12-22); 2: toInvoice (2026-12-14); 3: erp_sale_report rows; 4: + uom, invoiced, price, discount, weight, volume (2026-12-15)
  read: (odoo, opts) => readOrders(odoo, opts),
  toDocs: toOrderDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'sales', data: { ordersAt: now } }]),
  sweep: async (odoo) => (await odoo.searchReadAll('sale.order', [COMPANY], ['id'], { context: CTX })).map((r) => r.id),
};

// --- Deliveries ----------------------------------------------------------------

const OUTGOING = ['picking_type_code', '=', 'outgoing'];

async function readDeliveries(odoo, { since, ids, links } = {}) {
  const { rows, children, newest } = await readWithChildren(odoo, {
    model: 'stock.picking', fields: PICKING_FIELDS, domain: [OUTGOING, COMPANY], since, ids,
    childModel: 'stock.move', childFields: MOVE_FIELDS, parentField: 'picking_id',
    childDomain: [['picking_id.picking_type_code', '=', 'outgoing']],
  });
  const partners = rows.length ? await readPartners(odoo, rows.map((r) => m2oId(r.partner_id))) : new Map();
  const products = children.length ? await readProducts(odoo, children.map((m) => m2oId(m.product_id))) : new Map();
  return { rows, extra: { moves: groupBy(children, 'picking_id'), partners, products, links: links || new Map(), newest } };
}

/** "WH Riyadh: Delivery Orders - WHR" → ["WH Riyadh", "Delivery Orders - WHR"]. */
function typeParts(v) {
  const name = m2oName(v);
  const i = name.indexOf(': ');
  return i < 0 ? ['', name] : [name.slice(0, i), name.slice(i + 2)];
}

/** One outgoing stock.picking → header doc + moves. Pure (tested). */
function toDeliveryDocs(p, { moves = new Map(), partners = new Map(), products = new Map(), links = new Map() } = {}) {
  if (!p || !p.id) return null;
  const shaped = [...(moves.get(p.id) || [])].sort((a, b) => a.id - b.id).map((m) => {
    const info = products.get(m2oId(m.product_id)) || {};
    return {
      id: m.id,
      productId: m2oId(m.product_id),
      product: productName(m.product_id),
      ref: str(info.default_code),
      decorCode: str(info.x_studio_internal_reference),
      description: str(m.description_picking),
      demand: num(m.product_uom_qty),
      done: num(m.quantity),
      uom: m2oName(m.product_uom),
      state: str(m.state),
    };
  });
  const partnerId = m2oId(p.partner_id);
  const [warehouse, type] = typeParts(p.picking_type_id);
  return {
    id: p.id,
    doc: {
      id: p.id,
      name: str(p.name),
      state: str(p.state),
      scheduled: str(p.scheduled_date),
      deadline: str(p.date_deadline),
      doneAt: str(p.date_done),
      day: saudiDay(p.date_done || p.scheduled_date),
      origin: str(p.origin),
      saleId: m2oId(p.sale_id),
      saleName: m2oName(p.sale_id),
      warehouse,
      type,
      typeId: m2oId(p.picking_type_id),
      pos: /pos/i.test(type),
      location: m2oName(p.location_id),
      company: m2oName(p.company_id),
      companyId: m2oId(p.company_id),
      contact: m2oName(p.partner_id),
      partnerId,
      ...customerOf(partnerId, { partners, links }),
      carrier: m2oName(p.carrier_id),
      tracking: str(p.carrier_tracking_ref),
      responsible: m2oName(p.user_id),
      backorderOf: m2oName(p.backorder_id),
      urgent: str(p.priority) === '1',
      pin: str(p.x_studio_google_pin),
      moveCount: shaped.length,
      qty: round2(shaped.reduce((s, m) => s + m.demand, 0)),
      products: searchText(shaped.flatMap((m) => [m.ref, m.decorCode, m.product])),
      writeDate: str(p.write_date) || null,
    },
    detail: { moves: shaped },
  };
}

const deliveriesSpec = {
  id: 'deliveries',
  collection: 'erp_deliveries',
  detailCollection: 'erp_delivery_moves',
  mode: 'cursor',
  read: (odoo, opts) => readDeliveries(odoo, opts),
  toDocs: toDeliveryDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'sales', data: { deliveriesAt: now } }]),
  sweep: async (odoo) => (await odoo.searchReadAll('stock.picking', [OUTGOING, COMPANY], ['id'], { context: CTX })).map((r) => r.id),
};

module.exports = {
  // shared with accounting.js
  CTX, m2oId, m2oName, str, num, round2, chunks, productName, readPartners, readProducts, readWithChildren, groupBy,
  saleOrdersSpec, deliveriesSpec, toOrderDocs, toDeliveryDocs, saudiDay, searchText, customerOf, placeOf, typeParts,
  readOrders, readDeliveries, PICKING_FIELDS, MOVE_FIELDS, changedIds,
};
