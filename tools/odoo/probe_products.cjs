#!/usr/bin/env node
// READ-ONLY probe for the Products sync (ERP plan step 4): warehouses,
// pricelists, sample products and stock rows. Output tools/odoo/out/products_probe.json.
const { readFileSync, writeFileSync } = require('node:fs');
const { homedir } = require('node:os');
const { join } = require('node:path');
const { odooClient } = require(join(__dirname, '..', '..', 'functions', 'odoo.js'));
const env = {};
for (const line of readFileSync(join(homedir(), '.config', 'wpc-crm', 'odoo.env'), 'utf8').split('\n')) {
  const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/);
  if (m) env[m[1]] = m[2];
}
(async () => {
  const o = odooClient({ login: env.ODOO_LOGIN, apiKey: env.ODOO_API_KEY });
  const out = {};
  out.warehouses = await o.call('stock.warehouse', 'search_read', [[]], { fields: ['name', 'code', 'company_id', 'lot_stock_id', 'active'], context: { active_test: false } });
  out.pricelists = await o.call('product.pricelist', 'search_read', [[]], { fields: ['name', 'currency_id', 'company_id', 'active'] });
  out.pricelistItems = await o.call('product.pricelist.item', 'read_group', [[], ['pricelist_id', 'applied_on', 'compute_price'], ['pricelist_id', 'applied_on', 'compute_price']], { lazy: false });
  out.productCounts = await o.call('product.product', 'read_group', [[], ['type', 'is_storable', 'sale_ok', 'active'], ['type', 'is_storable', 'sale_ok', 'active']], { lazy: false, context: { active_test: false } });
  out.sample = await o.call('product.product', 'search_read', [[['sale_ok', '=', true]]], {
    fields: ['default_code', 'display_name', 'lst_price', 'standard_price', 'qty_available', 'virtual_available', 'incoming_qty', 'outgoing_qty', 'free_qty', 'uom_id', 'categ_id', 'type', 'is_storable', 'company_id', 'barcode', 'product_tmpl_id', 'write_date', 'x_studio_internal_reference', 'x_studio_color_1', 'x_studio_brand', 'x_custom_at_sea_qty', 'x_at_sea_qty', 'x_studio_vendor_price', 'x_studio_vendor', 'product_template_attribute_value_ids'],
    limit: 6, order: 'write_date desc',
  });
  out.quantLocations = await o.call('stock.quant', 'read_group', [[['location_id.usage', '=', 'internal']], ['quantity:sum', 'reserved_quantity:sum'], ['location_id']], { lazy: false });
  out.locationWarehouses = await o.call('stock.location', 'search_read', [[['usage', '=', 'internal']]], { fields: ['complete_name', 'warehouse_id', 'company_id'], context: { active_test: false } });
  out.categories = await o.call('product.category', 'search_read', [[]], { fields: ['complete_name'] });
  writeFileSync(join(__dirname, 'out', 'products_probe.json'), JSON.stringify(out, null, 2));
  console.log('warehouses', JSON.stringify(out.warehouses.map((w) => [w.id, w.name, w.code, w.company_id?.[1], w.active, w.lot_stock_id?.[1]])));
  console.log('pricelists', JSON.stringify(out.pricelists.map((p) => [p.id, p.name, p.company_id?.[1]])));
  console.log('pricelistItems', JSON.stringify(out.pricelistItems.map((g) => [g.pricelist_id?.[1], g.applied_on, g.compute_price, g.__count])));
  console.log('productCounts', JSON.stringify(out.productCounts.map((g) => [g.type, g.is_storable, g.sale_ok, g.active, g.__count])));
  console.log('quantLocations', out.quantLocations.length, 'locations with stock');
  console.log('categories', out.categories.length);
  console.log('sample', JSON.stringify(out.sample.slice(0, 3), null, 1).slice(0, 3000));
})().catch((e) => { console.error(e.message); process.exit(1); });
