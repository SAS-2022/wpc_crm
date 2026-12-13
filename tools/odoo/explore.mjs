#!/usr/bin/env node
// READ-ONLY exploration of the Odoo database (JSON-RPC, Odoo 18).
//
//   node tools/odoo/explore.mjs
//
// Credentials: ~/.config/wpc-crm/odoo.env (ODOO_URL, ODOO_DB, ODOO_LOGIN,
// ODOO_API_KEY) — outside the repo, never commit it.
// Output: tools/odoo/out/ (git-ignored: it holds customer data).
//
// Safety: every model call goes through `call()`, which refuses any method
// that is not in READ_METHODS. There is no create / write / unlink here.

import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const READ_METHODS = new Set([
  'fields_get', 'search_count', 'search_read', 'read', 'read_group',
]);
const PAUSE_MS = 1100; // Odoo Online fair use: about 1 call a second, one at a time

const here = dirname(fileURLToPath(import.meta.url));
const outDir = join(here, 'out');
mkdirSync(outDir, { recursive: true });

function loadEnv() {
  const path = join(homedir(), '.config', 'wpc-crm', 'odoo.env');
  const env = {};
  for (const line of readFileSync(path, 'utf8').split('\n')) {
    const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/);
    if (m) env[m[1]] = m[2].replace(/^["']|["']$/g, '');
  }
  for (const k of ['ODOO_URL', 'ODOO_DB', 'ODOO_LOGIN', 'ODOO_API_KEY']) {
    if (!env[k]) throw new Error(`${k} is empty in ${path}`);
  }
  return env;
}

const env = loadEnv();
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let rpcId = 0;

async function rpc(service, method, args) {
  await sleep(PAUSE_MS);
  const res = await fetch(`${env.ODOO_URL}/jsonrpc`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      jsonrpc: '2.0', method: 'call', id: ++rpcId,
      params: { service, method, args },
    }),
  });
  if (!res.ok) throw new Error(`HTTP ${res.status} ${res.statusText}`);
  const body = await res.json();
  if (body.error) {
    const d = body.error.data || {};
    throw new Error(`${d.name || 'Odoo error'}: ${d.message || body.error.message}`);
  }
  return body.result;
}

let uid;
async function call(model, method, args = [], kwargs = {}) {
  if (!READ_METHODS.has(method)) {
    throw new Error(`Refused: ${method} is not a read-only method`);
  }
  return rpc('object', 'execute_kw',
    [env.ODOO_DB, uid, env.ODOO_API_KEY, model, method, args, kwargs]);
}

function save(name, data) {
  writeFileSync(join(outDir, name), JSON.stringify(data, null, 2));
}

async function safe(label, fn) {
  try { return await fn(); } catch (e) {
    console.log(`  ! ${label}: ${e.message}`);
    return null;
  }
}

// ---------------------------------------------------------------------------

const version = await rpc('common', 'version', []);
console.log(`Odoo ${version.server_version}`);

uid = await rpc('common', 'authenticate',
  [env.ODOO_DB, env.ODOO_LOGIN, env.ODOO_API_KEY, {}]);
if (!uid) throw new Error('Login failed: check ODOO_LOGIN and ODOO_API_KEY');
console.log(`Signed in, uid ${uid}`);

const companies = await call('res.company', 'search_read', [[]],
  { fields: ['id', 'name', 'vat', 'partner_id'] });
save('companies.json', companies);
console.log(`\nCompanies (${companies.length}):`);
for (const c of companies) console.log(`  ${c.id}  ${c.name}`);
const ctx = { active_test: false, allowed_company_ids: companies.map((c) => c.id) };

const modules = await safe('modules', () => call('ir.module.module', 'search_read',
  [[['state', '=', 'installed'], ['name', 'in', [
    'contacts', 'sale', 'sale_management', 'crm', 'stock', 'account',
    'account_accountant', 'base_automation', 'web_studio', 'l10n_sa',
    'product', 'project', 'hr',
  ]]]], { fields: ['name', 'shortdesc'] }));
if (modules) {
  save('modules.json', modules);
  console.log(`\nInstalled apps of interest: ${modules.map((m) => m.name).sort().join(', ')}`);
}

// Every field on contacts, custom ones listed apart.
const fields = await call('res.partner', 'fields_get', [],
  { attributes: ['string', 'type', 'relation', 'required', 'readonly', 'store', 'selection', 'company_dependent'] });
save('partner_fields.json', fields);
const custom = Object.entries(fields).filter(([k]) => k.startsWith('x_'));
console.log(`\nContact fields: ${Object.keys(fields).length}, custom: ${custom.length}`);
for (const [k, f] of custom) {
  console.log(`  ${k}  (${f.type}${f.relation ? ' → ' + f.relation : ''})  "${f.string}"`);
}
const required = Object.entries(fields).filter(([, f]) => f.required).map(([k]) => k);
console.log(`Required on contacts: ${required.join(', ') || 'none'}`);

// Counts.
const count = (domain) => call('res.partner', 'search_count', [domain], { context: ctx });
const counts = {
  all: await count([]),
  active: await count([['active', '=', true]]),
  archived: await count([['active', '=', false]]),
  companies: await count([['is_company', '=', true]]),
  persons: await count([['is_company', '=', false]]),
  children: await count([['parent_id', '!=', false]]),
  withVat: await count([['vat', '!=', false]]),
  withSalesperson: await count([['user_id', '!=', false]]),
  customers: await count([['customer_rank', '>', 0]]),
  noCompany: await count([['company_id', '=', false]]),
  byCompany: {},
};
for (const c of companies) counts.byCompany[c.name] = await count([['company_id', '=', c.id]]);
for (const [k] of custom) {
  if (fields[k].store) counts[`with ${k}`] = await safe(k, () => count([[k, '!=', false]]));
}
save('partner_counts.json', counts);
console.log('\nContact counts:');
for (const [k, v] of Object.entries(counts)) {
  console.log(`  ${k}: ${typeof v === 'object' ? JSON.stringify(v) : v}`);
}

// A small sample of company contacts with the fields the sync would use.
const want = [
  'id', 'name', 'display_name', 'complete_name', 'is_company', 'parent_id',
  'company_id', 'user_id', 'vat', 'company_registry', 'phone', 'mobile',
  'email', 'street', 'street2', 'city', 'state_id', 'country_id', 'zip',
  'partner_latitude', 'partner_longitude', 'category_id', 'customer_rank',
  'credit', 'debit', 'active', 'create_date', 'write_date', 'write_uid',
  'lang', 'ref', 'comment',
  ...custom.map(([k]) => k),
].filter((k) => fields[k]);
const sample = await call('res.partner', 'search_read',
  [[['is_company', '=', true]]],
  { fields: want, limit: 15, order: 'write_date desc', context: ctx });
save('partner_sample.json', sample);
console.log(`\nSaved ${sample.length} sample contacts (newest edits first).`);

// Salespeople (internal users).
const users = await call('res.users', 'search_read',
  [[['share', '=', false]]],
  { fields: ['id', 'name', 'login', 'active', 'company_id', 'company_ids'], context: { active_test: false } });
save('users.json', users);
console.log(`\nInternal users: ${users.length} (${users.filter((u) => u.active).length} active)`);

const bySales = await safe('salesperson counts', () => call('res.partner', 'read_group',
  [[['user_id', '!=', false]], ['user_id'], ['user_id']], { context: ctx, lazy: true }));
if (bySales) {
  save('partners_by_salesperson.json', bySales);
  console.log('Contacts per salesperson:');
  for (const g of bySales) console.log(`  ${g.user_id?.[1]}: ${g.user_id_count}`);
}

const tags = await safe('tags', () => call('res.partner.category', 'search_read', [[]],
  { fields: ['id', 'name', 'parent_id'] }));
if (tags) { save('partner_tags.json', tags); console.log(`\nContact tags: ${tags.map((t) => t.name).join(', ')}`); }

const rules = await safe('automation rules', () => call('base.automation', 'search_read',
  [[['model_name', '=', 'res.partner']]],
  { fields: ['id', 'name', 'trigger', 'active', 'action_server_ids', 'filter_domain'] }));
if (rules) { save('partner_automations.json', rules); console.log(`\nAutomation rules on contacts: ${rules.length}`); for (const r of rules) console.log(`  ${r.name} (${r.trigger}${r.active ? '' : ', off'})`); }

console.log(`\nDone. Files in ${outDir}`);
