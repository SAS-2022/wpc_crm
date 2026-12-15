#!/usr/bin/env node
// READ-ONLY probe: "To invoice" fields on sale.order / sale.order.line.
const { readFileSync } = require('node:fs');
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
  const fl = await o.call('sale.order.line', 'fields_get', [['qty_to_invoice', 'untaxed_amount_to_invoice', 'invoice_status']], { attributes: ['string', 'type', 'store'] });
  const fo = await o.call('sale.order', 'fields_get', [['amount_to_invoice', 'invoice_status']], { attributes: ['string', 'type', 'store'] });
  console.log(JSON.stringify({ fl, fo }, null, 1));
  const dom = [['company_id', 'in', [1, 4]], ['invoice_status', '=', 'to invoice'], ['state', '=', 'sale']];
  console.log('orders to invoice', await o.call('sale.order', 'search_count', [dom], { context: ctx }));
  const g = await o.call('sale.order.line', 'read_group', [[['company_id', 'in', [1, 4]], ['invoice_status', '=', 'to invoice'], ['state', '=', 'sale']], ['untaxed_amount_to_invoice:sum'], []], { lazy: false, context: ctx });
  console.log('lines to invoice', JSON.stringify(g));
})().catch((e) => { console.error(e.message); process.exit(1); });
