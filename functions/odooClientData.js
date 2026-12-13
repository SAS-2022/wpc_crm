// One CRM client's Odoo data (2026-12-13, read only, developer page for now):
// quotations + sales orders with their lines, and the statement ledger
// (posted receivable journal items) with a running balance. Read from Odoo
// only for the client asked for (user: each salesperson reads only their
// clients, never everything), then kept in Firestore `odoo_clients/{clientId}`.
// "DONT USE - SC" is never read.

const { IGNORED_COMPANY_IDS, ALLOWED_COMPANY_IDS } = require('./odoo');

const ORDER_FIELDS = [
  'name', 'state', 'date_order', 'validity_date', 'user_id', 'partner_id', 'amount_untaxed', 'amount_tax',
  'amount_total', 'currency_id', 'invoice_status', 'delivery_status', 'company_id', 'client_order_ref',
  'commitment_date', 'write_date', 'access_token',
];
const LINE_FIELDS = [
  'order_id', 'product_id', 'name', 'product_uom_qty', 'qty_delivered', 'qty_invoiced', 'price_unit',
  'discount', 'price_subtotal', 'price_total', 'product_uom',
];
const LEDGER_FIELDS = [
  'date', 'move_id', 'move_name', 'ref', 'name', 'journal_id', 'debit', 'credit', 'balance',
  'amount_residual', 'date_maturity', 'matching_number', 'company_id', 'move_type',
];
// Color Code (decor) and Color are Studio fields on products.
const PRODUCT_FIELDS = ['default_code', 'x_studio_internal_reference', 'x_studio_color_1'];
const PARTNER_FIELDS = ['credit_limit', 'use_partner_credit_limit', 'property_payment_term_id'];

const m2o = (v) => (Array.isArray(v) ? { id: v[0], name: String(v[1] || '') } : null);
const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : 0);
const str = (v) => (typeof v === 'string' ? v : '');
const round2 = (v) => Math.round(v * 100) / 100;
const QUOTE_STATES = new Set(['draft', 'sent']);
const clampOverdue = (v, open) => {
  const due = open.reduce((s, l) => s + l.residual, 0);
  return round2(Math.max(0, Math.min(v, due)));
};

/** Reads everything for one client's Odoo contacts (5–6 calls). */
async function readClientData(odoo, partnerIds, today) {
  const ctx = { context: { active_test: false, allowed_company_ids: ALLOWED_COMPANY_IDS } };
  const notIgnored = ['company_id', 'not in', IGNORED_COMPANY_IDS];
  const partners = await odoo.call('res.partner', 'read', [partnerIds, PARTNER_FIELDS], ctx);
  const orders = await odoo.searchReadAll('sale.order',
    [['partner_id', 'child_of', partnerIds], notIgnored], ORDER_FIELDS, ctx);
  const lines = orders.length
    ? await odoo.searchReadAll('sale.order.line',
      [['order_id', 'in', orders.map((o) => o.id)], ['display_type', '=', false]], LINE_FIELDS, ctx)
    : [];
  const productIds = [...new Set(lines.map((l) => (m2o(l.product_id) || {}).id).filter(Boolean))];
  const products = [];
  for (let i = 0; i < productIds.length; i += 500) {
    products.push(...await odoo.call('product.product', 'read', [productIds.slice(i, i + 500), PRODUCT_FIELDS], ctx));
  }
  const ledger = await odoo.searchReadAll('account.move.line', [
    ['partner_id', 'child_of', partnerIds], ['parent_state', '=', 'posted'],
    ['account_id.account_type', '=', 'asset_receivable'], notIgnored,
  ], LEDGER_FIELDS, { ...ctx, order: 'date, id' });
  return shapeClientData({ partners, orders, lines, products, ledger, today });
}

/** Odoo rows → what the app shows. Pure (tested). `today` = 'yyyy-MM-dd'. */
function shapeClientData({ partners = [], orders = [], lines = [], products = [], ledger = [], today }) {
  const productById = new Map(products.map((p) => [p.id, p]));
  const linesByOrder = new Map();
  for (const l of lines) {
    const order = m2o(l.order_id);
    if (!order) continue;
    const prod = m2o(l.product_id);
    const info = (prod && productById.get(prod.id)) || {};
    const row = {
      id: l.id,
      productId: prod ? prod.id : null,
      product: prod ? prod.name.replace(/^\[[^\]]*\]\s*/, '') : '',
      ref: str(info.default_code),
      decorCode: str(info.x_studio_internal_reference),
      color: (m2o(info.x_studio_color_1) || {}).name || '',
      description: str(l.name),
      qty: num(l.product_uom_qty),
      delivered: num(l.qty_delivered),
      invoiced: num(l.qty_invoiced),
      priceUnit: num(l.price_unit),
      discount: num(l.discount),
      subtotal: num(l.price_subtotal),
      total: num(l.price_total),
      uom: (m2o(l.product_uom) || {}).name || '',
    };
    if (!linesByOrder.has(order.id)) linesByOrder.set(order.id, []);
    linesByOrder.get(order.id).push(row);
  }

  const shapedOrders = orders.map((o) => ({
    id: o.id,
    name: str(o.name),
    state: str(o.state),
    date: str(o.date_order),
    validity: str(o.validity_date),
    commitment: str(o.commitment_date),
    salesperson: (m2o(o.user_id) || {}).name || '',
    salespersonId: (m2o(o.user_id) || {}).id || null,
    company: (m2o(o.company_id) || {}).name || '',
    contact: (m2o(o.partner_id) || {}).name || '',
    customerRef: str(o.client_order_ref),
    untaxed: num(o.amount_untaxed),
    tax: num(o.amount_tax),
    total: num(o.amount_total),
    currency: (m2o(o.currency_id) || {}).name || 'SAR',
    invoiceStatus: str(o.invoice_status),
    // Odoo's PDF can be fetched only for orders with a portal link (the
    // token itself stays on the server: it opens the order to anyone).
    hasPdf: !!str(o.access_token),
    deliveryStatus: str(o.delivery_status),
    lines: linesByOrder.get(o.id) || [],
  })).sort((a, b) => (a.date < b.date ? 1 : a.date > b.date ? -1 : b.id - a.id));

  let running = 0;
  const shapedLedger = [...ledger]
    .sort((a, b) => (a.date < b.date ? -1 : a.date > b.date ? 1 : a.id - b.id))
    .map((l) => {
      running = round2(running + num(l.debit) - num(l.credit));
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
        residual: num(l.amount_residual),
        due: str(l.date_maturity),
        matching: str(l.matching_number),
      };
    });

  const confirmed = shapedOrders.filter((o) => o.state === 'sale');
  const open = shapedLedger.filter((l) => Math.abs(l.residual) >= 0.005);
  const limitOf = (p) => (p.use_partner_credit_limit ? num(p.credit_limit) : 0);
  const summary = {
    balance: running,
    due: round2(open.reduce((s, l) => s + l.residual, 0)),
    // Like Odoo's total_overdue: open items past their due date, payments and
    // credit notes not yet matched to an invoice included (they lower it).
    overdue: clampOverdue(open.filter((l) => (l.due || l.date) < today).reduce((s, l) => s + l.residual, 0), open),
    creditLimit: Math.max(0, ...partners.map(limitOf)),
    paymentTerm: partners.map((p) => (m2o(p.property_payment_term_id) || {}).name).find(Boolean) || '',
    quotations: shapedOrders.filter((o) => QUOTE_STATES.has(o.state)).length,
    orders: confirmed.length,
    salesUntaxed: round2(confirmed.reduce((s, o) => s + o.untaxed, 0)),
    lastOrderDate: confirmed.length ? confirmed[0].date : '',
  };
  return { summary, orders: shapedOrders, ledger: shapedLedger };
}

/** Odoo partner ids named in a webhook payload (`_model`, `_id` + chosen fields). */
function webhookPartnerIds(body) {
  const ids = new Set();
  const add = (v) => {
    const id = Array.isArray(v) ? v[0] : (v && typeof v === 'object' ? v.id : v);
    if (Number.isInteger(Number(id)) && Number(id) > 0) ids.add(Number(id));
  };
  if (!body || typeof body !== 'object') return [];
  if (body._model === 'res.partner') add(body._id ?? body.id);
  for (const k of ['partner_id', 'commercial_partner_id', 'order_partner_id']) if (k in body) add(body[k]);
  return [...ids];
}

module.exports = {
  readClientData, shapeClientData, webhookPartnerIds, ORDER_FIELDS, LINE_FIELDS, LEDGER_FIELDS,
};
