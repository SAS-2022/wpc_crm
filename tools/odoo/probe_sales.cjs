#!/usr/bin/env node
// READ-ONLY probe for the Sales mirror (ERP plan step 5): sale.order, stock.picking
// (outgoing) and stock.move fields + counts. Output tools/odoo/out/sales_probe.json.
const { readFileSync, writeFileSync } = require('node:fs');
const { homedir } = require('node:os');
const { join } = require('node:path');
const { odooClient } = require(join(__dirname, '..', '..', 'functions', 'odoo.js'));
const env = {};
for (const line of readFileSync(join(homedir(), '.config', 'wpc-crm', 'odoo.env'), 'utf8').split('\n')) {
  const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/);
  if (m) env[m[1]] = m[2];
}
const ctx = { active_test: false, allowed_company_ids: [1, 4] };
(async () => {
  const o = odooClient({ login: env.ODOO_LOGIN, apiKey: env.ODOO_API_KEY });
  const out = {};
  const fg = async (model, names) => {
    const f = await o.call(model, 'fields_get', [], { attributes: ['string', 'type', 'relation', 'store', 'selection'] });
    return Object.fromEntries(names.filter((n) => f[n]).map((n) => [n, f[n]]));
  };
  out.pickingFields = await fg('stock.picking', ['name', 'state', 'scheduled_date', 'date_deadline', 'date_done', 'origin', 'partner_id', 'sale_id', 'picking_type_id', 'picking_type_code', 'location_id', 'location_dest_id', 'company_id', 'carrier_id', 'carrier_tracking_ref', 'user_id', 'backorder_id', 'priority', 'write_date', 'return_id', 'note', 'x_studio_driver', 'weight', 'shipping_weight']);
  out.moveFields = await fg('stock.move', ['picking_id', 'product_id', 'product_uom_qty', 'quantity', 'product_uom', 'state', 'sale_line_id', 'write_date', 'description_picking']);
  out.orderFields = await fg('sale.order', ['commitment_date', 'expected_date', 'delivery_status', 'invoice_status', 'validity_date', 'picking_ids', 'team_id', 'tag_ids', 'date_order', 'create_date', 'access_token']);
  const allPick = await o.call('stock.picking', 'fields_get', [], { attributes: ['string', 'type', 'relation'] });
  out.customPickingFields = Object.fromEntries(Object.entries(allPick).filter(([k]) => k.startsWith('x_')));
  out.pickTypes = await o.call('stock.picking.type', 'search_read', [[]], { fields: ['name', 'code', 'warehouse_id', 'company_id', 'sequence_code'], context: ctx });
  out.pickCounts = await o.call('stock.picking', 'read_group', [[], ['picking_type_code', 'state', 'company_id'], ['picking_type_code', 'state', 'company_id']], { lazy: false, context: ctx });
  out.orderCounts = await o.call('sale.order', 'read_group', [[], ['state', 'company_id'], ['state', 'company_id']], { lazy: false, context: ctx });
  out.samplePick = await o.call('stock.picking', 'search_read', [[['picking_type_code', '=', 'outgoing']]], { fields: Object.keys(out.pickingFields), limit: 3, order: 'id desc', context: ctx });
  writeFileSync(join(__dirname, 'out', 'sales_probe.json'), JSON.stringify(out, null, 2));
  console.log('picking fields', Object.keys(out.pickingFields).join(','));
  console.log('move fields', Object.keys(out.moveFields).join(','));
  console.log('order fields', Object.keys(out.orderFields).join(','));
  console.log('custom picking', JSON.stringify(Object.entries(out.customPickingFields).map(([k, f]) => [k, f.string, f.type])));
  console.log('types', JSON.stringify(out.pickTypes.map((t) => [t.id, t.name, t.code, t.warehouse_id?.[1], t.company_id?.[0]])));
  console.log('pick counts', JSON.stringify(out.pickCounts.map((g) => [g.picking_type_code, g.state, g.company_id?.[0], g.__count])));
  console.log('order counts', JSON.stringify(out.orderCounts.map((g) => [g.state, g.company_id?.[0], g.__count])));
  console.log('sample', JSON.stringify(out.samplePick[0]));
})().catch((e) => { console.error(e); process.exit(1); });
