#!/usr/bin/env node
// READ-ONLY look at the Odoo TEST database (wpc-test-data) before Phase 2
// writes: is it the copy (uuid / base url), neutralized (no outgoing mail),
// and what a quotation needs. Credentials: ~/.config/wpc-crm/odoo.test.env.
const { readFileSync } = require('node:fs');
const { homedir } = require('node:os');
const { join } = require('node:path');
const { odooClient } = require(join(__dirname, '..', '..', 'functions', 'odoo.js'));

const env = {};
for (const line of readFileSync(join(homedir(), '.config', 'wpc-crm', 'odoo.test.env'), 'utf8').split('\n')) {
  const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/);
  if (m) env[m[1]] = m[2].replace(/^["']|["']$/g, '');
}
const url = new URL(env.ODOO_URL).origin;
const odoo = odooClient({ login: env.ODOO_LOGIN, apiKey: env.ODOO_API_KEY, url, db: env.ODOO_DB });

(async () => {
  const params = await odoo.call('ir.config_parameter', 'search_read',
    [[['key', 'in', ['database.uuid', 'web.base.url', 'database.is_neutralized', 'database.expiration_date']]]], { fields: ['key', 'value'] });
  console.log('params', Object.fromEntries(params.map((p) => [p.key, p.key === 'database.uuid' ? p.value.slice(0, 8) + '…' : p.value])));
  const servers = await odoo.call('ir.mail_server', 'search_read', [[]], { fields: ['name', 'active'], context: { active_test: false } });
  console.log('mail servers', servers);
  const crons = await odoo.call('ir.cron', 'search_count', [[['active', '=', true]]]);
  console.log('active crons', crons);
  const me = await odoo.call('res.users', 'search_read', [[['login', '=', env.ODOO_LOGIN]]], { fields: ['name', 'company_ids'] });
  console.log('signed in as', me.map((u) => u.name));
  const f = await odoo.call('sale.order', 'fields_get', [], { attributes: ['required', 'type', 'readonly'] });
  console.log('sale.order required', Object.entries(f).filter(([, v]) => v.required).map(([k]) => k).join(', '));
  const lf = await odoo.call('sale.order.line', 'fields_get', [], { attributes: ['required', 'type'] });
  console.log('line required', Object.entries(lf).filter(([, v]) => v.required).map(([k]) => k).join(', '));
  const last = await odoo.call('sale.order', 'search_read', [[]], { fields: ['name', 'state', 'create_date'], limit: 3, order: 'id desc' });
  console.log('latest orders', last);
  const pl = await odoo.call('product.pricelist', 'search_read', [[]], { fields: ['name', 'company_id', 'currency_id'] });
  console.log('pricelists', pl.map((p) => `${p.id} ${p.name} ${p.company_id && p.company_id[1]}`));
  const terms = await odoo.call('account.payment.term', 'search_read', [[]], { fields: ['name'] });
  console.log('payment terms', terms.map((t) => `${t.id} ${t.name}`).join(' | '));
  const teams = await odoo.call('crm.team', 'search_read', [[]], { fields: ['name', 'company_id'] });
  console.log('teams', teams.map((t) => `${t.id} ${t.name}`).join(' | '));
})().catch((e) => { console.error(String(e.message || e)); process.exit(1); });
