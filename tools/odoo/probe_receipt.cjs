#!/usr/bin/env node
// READ-ONLY look at a receipt on the Odoo TEST database before WPC validates
// receipts (2026-12-17): move fields, tracking, backorder settings.
const { readFileSync } = require('node:fs');
const { homedir } = require('node:os');
const { join } = require('node:path');
const { odooClient } = require(join(__dirname, '..', '..', 'functions', 'odoo.js'));
const env = {};
for (const line of readFileSync(join(homedir(), '.config', 'wpc-crm', 'odoo.test.env'), 'utf8').split('\n')) {
  const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/);
  if (m) env[m[1]] = m[2].replace(/^["']|["']$/g, '');
}
const odoo = odooClient({ login: env.ODOO_LOGIN, apiKey: env.ODOO_API_KEY, url: new URL(env.ODOO_URL).origin, db: env.ODOO_DB });
const CTX = { allowed_company_ids: [1, 4] };
(async () => {
  const id = Number(process.argv[2] || 14280);
  const mf = await odoo.call('stock.move', 'fields_get', [], { attributes: ['type', 'readonly'], context: CTX });
  console.log('move fields', ['quantity', 'picked', 'product_uom_qty', 'move_line_ids', 'has_tracking'].map((k) => `${k}:${mf[k] ? mf[k].type + (mf[k].readonly ? ' ro' : '') : 'MISSING'}`).join(' '));
  const [p] = await odoo.call('stock.picking', 'read', [[id], ['name', 'state', 'picking_type_id', 'move_ids', 'write_date', 'backorder_id', 'company_id']], { context: CTX });
  console.log('picking', p);
  const moves = await odoo.call('stock.move', 'read', [p.move_ids, ['product_id', 'product_uom_qty', 'quantity', 'picked', 'state', 'has_tracking']], { context: CTX });
  console.log('moves', moves);
  const [t] = await odoo.call('stock.picking.type', 'read', [[p.picking_type_id[0]], ['name', 'create_backorder', 'use_create_lots', 'use_existing_lots']], { context: CTX });
  console.log('type', t);
  const tracked = await odoo.call('product.product', 'search_count', [[['tracking', '!=', 'none']]], { context: CTX });
  console.log('tracked products', tracked);
  const open = await odoo.call('stock.picking', 'search_count', [[['picking_type_code', '=', 'incoming'], ['state', 'in', ['assigned', 'confirmed', 'waiting']], ['company_id', 'in', [1, 4]]]], { context: CTX });
  console.log('open receipts on test db', open);
})().catch((e) => { console.error(String(e.message || e)); process.exit(1); });
