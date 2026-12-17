// Products mirror (ERP plan step 4, 2026-12-13): product.product → erp_products/{id},
// cost / vendor → erp_product_costs/{id} (sensitive: procurement, GM, SM only —
// user decision 3), warehouses + pricelists → erp_meta/products.
//
// Stock per warehouse comes from Odoo's own product quantities read with a
// warehouse context and companies 1 + 4 only (the "DONT USE - SC" company 2 is
// never read: its warehouse and products are left out). Odoo's plain on-hand
// total would include company 2's warehouse.

const { ALLOWED_COMPANY_IDS } = require('../odoo');
const { htmlToText } = require('../odooQuotes');

const CTX = { allowed_company_ids: ALLOWED_COMPANY_IDS, active_test: false };

const PRODUCT_FIELDS = [
  'default_code', 'name', 'display_name', 'barcode', 'lst_price', 'standard_price', 'uom_id', 'categ_id',
  'type', 'is_storable', 'sale_ok', 'purchase_ok', 'active', 'company_id', 'product_tmpl_id', 'write_date',
  'x_studio_internal_reference', 'x_studio_color_1', 'x_studio_brand', 'x_studio_vendor_price', 'x_studio_vendor',
];
const STOCK_FIELDS = ['qty_available', 'free_qty', 'incoming_qty', 'outgoing_qty', 'virtual_available'];

const m2oId = (v) => (Array.isArray(v) ? v[0] : null);
const m2oName = (v) => (Array.isArray(v) ? String(v[1] || '') : '');
const str = (v) => (typeof v === 'string' ? v.trim() : '');
const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : 0);
const round = (v) => Math.round(v * 1000) / 1000;

/** Our active warehouses (companies 1 and 4). */
async function readWarehouses(odoo) {
  const rows = await odoo.call('stock.warehouse', 'search_read',
    [[['company_id', 'in', ALLOWED_COMPANY_IDS]]], { fields: ['name', 'code', 'company_id'], context: { allowed_company_ids: ALLOWED_COMPANY_IDS } });
  return rows.map((w) => ({ id: w.id, name: str(w.name), code: str(w.code), company: m2oId(w.company_id) }))
    .sort((a, b) => a.id - b.id);
}

/** Fixed prices of active pricelists other than the default ones. */
async function readPricelists(odoo) {
  const lists = await odoo.call('product.pricelist', 'search_read',
    [[['company_id', 'in', [false, ...ALLOWED_COMPANY_IDS]]]], { fields: ['name', 'company_id', 'currency_id'], context: { allowed_company_ids: ALLOWED_COMPANY_IDS } });
  const ids = lists.map((l) => l.id);
  const items = ids.length ? await odoo.call('product.pricelist.item', 'search_read',
    [[['pricelist_id', 'in', ids], ['compute_price', '=', 'fixed'], ['applied_on', 'in', ['1_product', '0_product_variant']]]],
    { fields: ['pricelist_id', 'product_tmpl_id', 'product_id', 'fixed_price', 'min_quantity', 'date_start', 'date_end'], context: { allowed_company_ids: ALLOWED_COMPANY_IDS } }) : [];
  return pricelistsOf(lists, items);
}

function pricelistsOf(lists, items) {
  return lists.map((l) => ({
    id: l.id,
    name: str(l.name),
    company: m2oId(l.company_id),
    currency: m2oName(l.currency_id) || 'SAR',
    items: items.filter((i) => m2oId(i.pricelist_id) === l.id).map((i) => ({
      t: m2oId(i.product_tmpl_id),
      p: m2oId(i.product_id),
      price: num(i.fixed_price),
      min: num(i.min_quantity),
      from: str(i.date_start).slice(0, 10) || null,
      to: str(i.date_end).slice(0, 10) || null,
    })),
  })).filter((l) => l.items.length > 0);
}

/** productId → { warehouseId → {onHand, free, incoming, outgoing, forecast} } (non-zero only). */
function stockOf(byWarehouse) {
  const out = {};
  for (const [wh, rows] of Object.entries(byWarehouse)) {
    for (const r of rows) {
      const s = {
        onHand: round(num(r.qty_available)),
        free: round(num(r.free_qty)),
        incoming: round(num(r.incoming_qty)),
        outgoing: round(num(r.outgoing_qty)),
        forecast: round(num(r.virtual_available)),
      };
      if (!s.onHand && !s.incoming && !s.outgoing && !s.free && !s.forecast) continue;
      (out[r.id] ||= {})[wh] = s;
    }
  }
  return out;
}

/** Quotation templates (their note = the terms and conditions) and each
 *  company's default one, for quotations written from WPC. */
async function readQuoteTemplates(odoo) {
  const ctx = { allowed_company_ids: ALLOWED_COMPANY_IDS };
  const rows = await odoo.call('sale.order.template', 'search_read',
    [[['company_id', 'in', [false, ...ALLOWED_COMPANY_IDS]]]], { fields: ['name', 'company_id', 'note'], context: ctx });
  const companies = await odoo.call('res.company', 'read', [ALLOWED_COMPANY_IDS, ['sale_order_template_id']], { context: ctx });
  const defaults = {};
  for (const c of companies) if (m2oId(c.sale_order_template_id)) defaults[c.id] = m2oId(c.sale_order_template_id);
  return {
    templates: rows.map((t) => ({ id: t.id, name: str(t.name), companyId: m2oId(t.company_id), terms: htmlToText(t.note) }))
      .sort((a, b) => a.id - b.id),
    defaults,
  };
}

async function readProducts(odoo) {
  const rows = await odoo.searchReadAll('product.product', [['company_id', 'in', [false, ...ALLOWED_COMPANY_IDS]]], PRODUCT_FIELDS, { context: CTX });
  const warehouses = await readWarehouses(odoo);
  const byWarehouse = {};
  for (const w of warehouses) {
    byWarehouse[w.id] = await odoo.searchReadAll('product.product',
      [['is_storable', '=', true], ['company_id', 'in', [false, ...ALLOWED_COMPANY_IDS]]], STOCK_FIELDS,
      { context: { ...CTX, warehouse_id: w.id, warehouse: w.id } });
  }
  const pricelists = await readPricelists(odoo);
  const quoteTemplates = await readQuoteTemplates(odoo);
  return { rows, extra: { warehouses, pricelists, quoteTemplates, stock: stockOf(byWarehouse) } };
}

const ZERO = { onHand: 0, free: 0, incoming: 0, outgoing: 0, forecast: 0 };

/** Every warehouse read gets a key: its stock, or null when it has none.
 *  Sync writes MERGE, so a warehouse left out would keep its old numbers
 *  (2026-12-17: SW 062 still showed 1,056 in Saudi Warehouse after the stock
 *  moved to Jeddah). */
function stockDoc(byWh, warehouses) {
  const out = {};
  for (const w of warehouses || []) out[w.id] = null;
  for (const [wh, s] of Object.entries(byWh)) out[wh] = s;
  return out;
}

function toProductDocs(r, { stock = {}, warehouses = [] } = {}) {
  if (!r || !r.id) return null;
  const byWh = stock[r.id] || {};
  const total = { ...ZERO };
  for (const s of Object.values(byWh)) for (const k of Object.keys(total)) total[k] = round(total[k] + s[k]);
  const service = r.type === 'service';
  return {
    id: r.id,
    doc: {
      odooId: r.id,
      tmplId: m2oId(r.product_tmpl_id),
      name: str(r.name) || str(r.display_name),
      displayName: str(r.display_name),
      ref: str(r.default_code),
      barcode: str(r.barcode),
      decorCode: str(r.x_studio_internal_reference),
      color: m2oName(r.x_studio_color_1),
      brand: m2oName(r.x_studio_brand),
      category: m2oName(r.categ_id),
      uom: m2oName(r.uom_id),
      price: num(r.lst_price),
      service,
      storable: r.is_storable === true,
      saleOk: r.sale_ok === true,
      purchaseOk: r.purchase_ok === true,
      active: r.active !== false,
      company: m2oId(r.company_id),
      stock: stockDoc(byWh, warehouses),
      ...total,
      writeDate: str(r.write_date) || null,
    },
    sensitive: {
      odooId: r.id,
      cost: round(num(r.standard_price)),
      vendorPrice: num(r.x_studio_vendor_price),
      vendor: m2oName(r.x_studio_vendor),
      vendorId: m2oId(r.x_studio_vendor),
    },
  };
}

const productsSpec = {
  id: 'products',
  collection: 'erp_products',
  sensitiveCollection: 'erp_product_costs',
  mode: 'full',
  read: (odoo) => readProducts(odoo),
  toDocs: toProductDocs,
  /** Warehouses and pricelists for the pages (one small doc). */
  afterWrite: (store, extra, now) => store.write('erp_meta', [{
    id: 'products',
    data: { warehouses: extra.warehouses, pricelists: extra.pricelists, quoteTemplates: extra.quoteTemplates || null, syncedAt: now },
  }]),
};

module.exports = { productsSpec, toProductDocs, stockOf, stockDoc, pricelistsOf, PRODUCT_FIELDS, STOCK_FIELDS };
