#!/usr/bin/env node
// READ-ONLY probe: Odoo users (internal) and how many orders / invoices each has.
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
  const f = await o.call('res.users', 'fields_get', [['name', 'login', 'active', 'share', 'company_ids', 'company_id', 'partner_id', 'sale_team_id', 'employee_ids']], { attributes: ['string', 'type'] });
  console.log(Object.keys(f).join(', '));
  const users = await o.call('res.users', 'search_read', [[['share', '=', false]]], { fields: ['name', 'active', 'company_ids', 'sale_team_id'], context: ctx });
  const so = await o.call('sale.order', 'read_group', [[['company_id', 'in', [1, 4]]], ['user_id'], ['user_id']], { lazy: false, context: ctx });
  const counts = Object.fromEntries(so.map((g) => [g.user_id ? g.user_id[0] : 0, g.__count]));
  for (const u of users) console.log(u.id, JSON.stringify(u.name), u.active ? '' : '(archived)', 'companies', u.company_ids.join('/'), 'team', u.sale_team_id && u.sale_team_id[1], 'orders', counts[u.id] || 0);
  console.log('no salesperson', counts[0] || 0);
})().catch((e) => { console.error(e.message); process.exit(1); });
