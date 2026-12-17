#!/usr/bin/env node
// READ-ONLY: how purchase returns work on the Odoo TEST database (2026-12-17):
// the return wizard's fields, past returns to vendors, vendor refunds.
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
  const w = await odoo.call('stock.return.picking', 'fields_get', [], { attributes: ['type', 'string'], context: CTX });
  console.log('wizard fields', Object.keys(w).filter((k) => !/^(create|write|__|display|id$)/.test(k)).join(', '));
  const l = await odoo.call('stock.return.picking.line', 'fields_get', [], { attributes: ['type', 'string'], context: CTX });
  console.log('wizard line fields', Object.keys(l).filter((k) => !/^(create|write|__|display|id$)/.test(k)).join(', '));
  const ret = await odoo.call('stock.picking', 'search_read', [[['return_id', '!=', false], ['picking_type_code', '=', 'outgoing'], ['company_id', 'in', [1, 4]], ['purchase_id', '!=', false]]],
    { fields: ['name', 'state', 'origin', 'date_done', 'purchase_id'], order: 'id desc', limit: 5, context: CTX });
  const n = await odoo.call('stock.picking', 'search_count', [[['return_id', '!=', false], ['company_id', 'in', [1, 4]]]], { context: CTX });
  console.log('returns of any kind', n, '· latest returns to vendors', ret);
  const refunds = await odoo.call('account.move', 'search_count', [[['move_type', '=', 'in_refund'], ['company_id', 'in', [1, 4]]]], { context: CTX });
  console.log('vendor refunds', refunds);
  const types = await odoo.call('stock.picking.type', 'search_read', [[['code', '=', 'incoming'], ['company_id', 'in', [1, 4]]]],
    { fields: ['name', 'warehouse_id', 'return_picking_type_id'], context: CTX });
  console.log('receipt types → return type', types.map((t) => `${t.warehouse_id && t.warehouse_id[1]}: ${t.return_picking_type_id ? t.return_picking_type_id[1] : 'none'}`).join(' | '));
})().catch((e) => { console.error(String(e.message || e)); process.exit(1); });
// Moves of a past return: link to the received move, refund flag.
(async () => {
  await new Promise((r) => setTimeout(r, 8000));
  const mv = await odoo.call('stock.move', 'search_read', [[['picking_id', '=', 13978]]],
    { fields: ['product_id', 'product_uom_qty', 'quantity', 'origin_returned_move_id', 'to_refund', 'state', 'location_dest_id'], context: CTX });
  console.log('return moves', mv);
  const [p] = await odoo.call('stock.picking', 'read', [[13978], ['note', 'return_id', 'picking_type_code', 'partner_id']], { context: CTX });
  console.log('return picking', p);
  const sf = await odoo.call('stock.picking', 'fields_get', [['note', 'return_id', 'return_ids']], { attributes: ['type'], context: CTX });
  console.log('picking fields', sf);
})().catch((e) => { console.error(String(e.message || e)); process.exit(1); });
