#!/usr/bin/env node
// READ-ONLY inventory of the Odoo database for the ERP plan
// (docs/erp_expansion_plan.md, phase 1 step 1): installed modules, record
// counts per model (split by type / state / company), date ranges, warehouses,
// journals, and the fields of every model the ERP workspaces will read.
//
//   node tools/odoo/inventory.mjs
//
// Credentials: ~/.config/wpc-crm/odoo.env (as explore.mjs). Output in the
// git-ignored tools/odoo/out/: inventory.json, inventory.md, fields/<model>.json.
// Safety: only fields_get / search_count / search_read / read / read_group;
// company 2 ("DONT USE - SC") is never read.

import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const READ_METHODS = new Set(['fields_get', 'search_count', 'search_read', 'read', 'read_group']);
const PAUSE_MS = 1100;
const COMPANIES = [1, 4]; // Wood Panels Co, WPC Service Center (never 2)

const here = dirname(fileURLToPath(import.meta.url));
const outDir = join(here, 'out');
mkdirSync(join(outDir, 'fields'), { recursive: true });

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
let calls = 0;

async function rpc(service, method, args) {
  await sleep(PAUSE_MS);
  calls++;
  const res = await fetch(`${env.ODOO_URL}/jsonrpc`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ jsonrpc: '2.0', method: 'call', id: ++rpcId, params: { service, method, args } }),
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
const ctx = { active_test: false, allowed_company_ids: COMPANIES };
async function call(model, method, args = [], kwargs = {}) {
  if (!READ_METHODS.has(method)) throw new Error(`Refused: ${method} is not a read-only method`);
  return rpc('object', 'execute_kw',
    [env.ODOO_DB, uid, env.ODOO_API_KEY, model, method, args, { context: ctx, ...kwargs }]);
}
async function safe(label, fn) {
  try { return await fn(); } catch (e) {
    const msg = e.message.split('\n')[0].slice(0, 160);
    console.log(`  ! ${label}: ${msg}`);
    return { error: msg };
  }
}

// Records of companies 1 / 4 or shared (no company).
const ourCompanies = ['|', ['company_id', '=', false], ['company_id', 'in', COMPANIES]];
const inCompanies = [['company_id', 'in', COMPANIES]];

const out = { readAt: new Date().toISOString(), models: {} };
const fieldsGot = new Set();

async function fieldsOf(model) {
  if (fieldsGot.has(model)) return;
  fieldsGot.add(model);
  const f = await safe(`${model} fields`, () => call(model, 'fields_get', [],
    { attributes: ['string', 'type', 'relation', 'required', 'readonly', 'store', 'selection', 'company_dependent'] }));
  if (!f || f.error) return f;
  writeFileSync(join(outDir, 'fields', `${model}.json`), JSON.stringify(f, null, 2));
  const custom = Object.entries(f).filter(([k]) => k.startsWith('x_'))
    .map(([k, v]) => `${k} (${v.type}${v.relation ? ' → ' + v.relation : ''}) "${v.string}"`);
  out.models[model] = { ...(out.models[model] || {}), fieldCount: Object.keys(f).length, customFields: custom };
  return f;
}

/** Count + optional group split + first / last date. */
async function survey(model, { domain = [], groupby = [], dateField, label = model } = {}) {
  console.log(`- ${label}`);
  const f = await fieldsOf(model);
  if (f && f.error) { out.models[label] = { error: f.error }; return; }
  const entry = out.models[label] = { ...(out.models[label] || {}), model };
  entry.count = await safe(`${label} count`, () => call(model, 'search_count', [domain]));
  if (groupby.length) {
    const groups = await safe(`${label} groups`, () => call(model, 'read_group', [domain, ['__count'], groupby], { lazy: false }));
    if (Array.isArray(groups)) {
      entry.groups = groups.map((g) => {
        const key = groupby.map((k) => {
          const v = g[k];
          return Array.isArray(v) ? v[1] : (v === false ? '—' : v);
        }).join(' · ');
        return { key, count: g.__count };
      }).sort((a, b) => b.count - a.count);
    } else entry.groups = groups;
  }
  if (dateField) {
    for (const [name, order] of [['first', 'asc'], ['last', 'desc']]) {
      const r = await safe(`${label} ${name}`, () => call(model, 'search_read', [[...domain, [dateField, '!=', false]]],
        { fields: [dateField], limit: 1, order: `${dateField} ${order}` }));
      entry[name] = Array.isArray(r) && r[0] ? r[0][dateField] : null;
    }
    const since = new Date(Date.now() - 365 * 864e5).toISOString().slice(0, 10);
    entry.last12Months = await safe(`${label} 12m`, () => call(model, 'search_count', [[...domain, [dateField, '>=', since]]]));
  }
  console.log(`    ${entry.count}`);
}

// ---------------------------------------------------------------------------

const version = await rpc('common', 'version', []);
uid = await rpc('common', 'authenticate', [env.ODOO_DB, env.ODOO_LOGIN, env.ODOO_API_KEY, {}]);
if (!uid) throw new Error('Login failed');
out.version = version.server_version;
console.log(`Odoo ${version.server_version}, uid ${uid}`);

// Every installed module (apps and technical ones).
const mods = await call('ir.module.module', 'search_read', [[['state', '=', 'installed']]],
  { fields: ['name', 'shortdesc', 'application', 'category_id'], order: 'name' });
out.modules = mods.map((m) => ({ name: m.name, title: m.shortdesc, app: m.application, category: m.category_id && m.category_id[1] }));
console.log(`Installed modules: ${mods.length} (${mods.filter((m) => m.application).length} apps)`);
const has = (n) => mods.some((m) => m.name === n);
for (const n of ['purchase', 'purchase_requisition', 'approvals', 'stock_landed_costs', 'whatsapp',
  'documents', 'mrp', 'account_reports', 'account_followup', 'sale_stock', 'stock_account', 'sale_margin',
  'product_expiry', 'delivery', 'l10n_sa_edi']) {
  console.log(`  ${has(n) ? 'yes' : 'no '}  ${n}`);
}

// Products & inventory
await survey('product.template', { domain: ourCompanies, groupby: ['type', 'active'] });
await survey('product.product', { domain: ourCompanies, groupby: ['active'] });
await survey('product.category', {});
await survey('product.pricelist', { domain: ourCompanies, groupby: ['active'] });
await survey('product.pricelist.item', { domain: ourCompanies });
await survey('uom.uom', { groupby: ['category_id'] });
await survey('stock.warehouse', { domain: inCompanies, groupby: ['company_id'] });
const warehouses = await safe('warehouses', () => call('stock.warehouse', 'search_read', [inCompanies],
  { fields: ['name', 'code', 'company_id', 'active'] }));
out.warehouses = warehouses;
await survey('stock.location', { domain: [...ourCompanies, ['usage', '=', 'internal']], groupby: ['company_id', 'active'], label: 'stock.location (internal)' });
await survey('stock.quant', { domain: [['location_id.usage', '=', 'internal'], ...inCompanies], groupby: ['company_id'], label: 'stock.quant (internal)' });
await survey('stock.picking', { domain: inCompanies, groupby: ['picking_type_code', 'state'], dateField: 'scheduled_date' });
await survey('stock.move', { domain: inCompanies, groupby: ['state'], dateField: 'date' });
await survey('stock.lot', { domain: ourCompanies });

// Sales
await survey('sale.order', { domain: inCompanies, groupby: ['company_id', 'state'], dateField: 'date_order' });
await survey('sale.order.line', { domain: inCompanies, dateField: 'create_date' });
await survey('crm.lead', { domain: ourCompanies, groupby: ['type', 'active'], dateField: 'create_date' });

// Purchasing (Purchase app may be missing)
await survey('purchase.order', { domain: inCompanies, groupby: ['company_id', 'state'], dateField: 'date_order' });
await survey('purchase.requisition', { domain: inCompanies, groupby: ['state'] });

// Accounting
await survey('account.move', { domain: inCompanies, groupby: ['company_id', 'move_type', 'state'], dateField: 'date' });
await survey('account.move.line', { domain: [...inCompanies, ['parent_state', '=', 'posted']], dateField: 'date', label: 'account.move.line (posted)' });
await survey('account.move.line', { domain: [...inCompanies, ['parent_state', '=', 'posted'], ['account_id.account_type', 'in', ['asset_receivable', 'liability_payable']], ['reconciled', '=', false]], groupby: ['company_id', 'account_type'], label: 'open receivable / payable items' });
await survey('account.payment', { domain: inCompanies, groupby: ['company_id', 'payment_type', 'state'], dateField: 'date' });
await survey('account.journal', { domain: inCompanies, groupby: ['company_id', 'type'] });
out.journals = await safe('journals', () => call('account.journal', 'search_read', [inCompanies],
  { fields: ['name', 'code', 'type', 'company_id', 'active'] }));
await survey('account.account', { groupby: ['account_type'] });
await survey('account.tax', { domain: inCompanies, groupby: ['company_id', 'type_tax_use'] });
await survey('account.payment.term', { domain: ourCompanies });
await survey('account.analytic.account', { domain: ourCompanies });

// Purchase requests, landed costs, documents, WhatsApp, manufacturing, POS
await survey('approval.category', { groupby: ['approval_type', 'active'] });
out.approvalCategories = await safe('approval categories', () => call('approval.category', 'search_read', [[]],
  { fields: ['name', 'approval_type', 'active', 'company_id'] }));
await survey('approval.request', { domain: ourCompanies, groupby: ['category_id', 'request_status'], dateField: 'create_date' });
await survey('stock.landed.cost', { domain: inCompanies, groupby: ['company_id', 'state'], dateField: 'date' });
await survey('documents.document', { groupby: ['res_model'], label: 'documents.document' });
// WhatsApp: names / numbers only, never tokens or secrets.
await fieldsOf('whatsapp.account');
out.whatsappAccounts = await safe('whatsapp accounts', () => call('whatsapp.account', 'search_read', [[]],
  { fields: ['name', 'active', 'phone_uid', 'allowed_company_ids', 'notify_user_ids'] }));
await survey('whatsapp.template', { groupby: ['status', 'model'] });
await survey('whatsapp.message', { groupby: ['message_type', 'state'], dateField: 'create_date' });
await survey('discuss.channel', { domain: [['channel_type', '=', 'whatsapp']], label: 'discuss.channel (WhatsApp chats)' });
await survey('mrp.production', { domain: inCompanies, groupby: ['company_id', 'state'], dateField: 'date_start' });
await survey('pos.order', { domain: inCompanies, groupby: ['company_id', 'state'], dateField: 'date_order' });
await survey('sale.order', { domain: [...inCompanies, ['website_id', '!=', false]], label: 'sale.order (website)' });
await survey('hr.expense', { domain: inCompanies, groupby: ['state'], dateField: 'date' });

// People & other
await survey('res.partner', { domain: [...ourCompanies, ['customer_rank', '>', 0]], label: 'res.partner (customers)' });
await survey('res.partner', { domain: [...ourCompanies, ['supplier_rank', '>', 0]], label: 'res.partner (vendors)' });
await survey('res.users', { domain: [['share', '=', false]], groupby: ['active'], label: 'res.users (internal)' });
await survey('base.automation', { groupby: ['model_id', 'trigger'] });
await survey('project.project', { domain: ourCompanies });
await survey('project.task', { domain: ourCompanies, dateField: 'create_date' });
await survey('mail.message', { domain: [['model', 'in', ['sale.order', 'account.move', 'res.partner']]], groupby: ['model'], label: 'mail.message (chatter)' });

out.calls = calls;
writeFileSync(join(outDir, 'inventory.json'), JSON.stringify(out, null, 2));

// Readable summary
const md = [`# Odoo inventory ${out.readAt.slice(0, 10)} (Odoo ${out.version}, ${calls} calls)`, '',
  `## Apps (${out.modules.filter((m) => m.app).length})`,
  out.modules.filter((m) => m.app).map((m) => `${m.title} (${m.name})`).join(', '), '',
  `All modules: ${out.modules.length}`, '', '## Models', ''];
for (const [label, e] of Object.entries(out.models)) {
  if (e.error) { md.push(`### ${label}\nnot available: ${e.error}\n`); continue; }
  if (e.count === undefined) continue;
  md.push(`### ${label}: ${e.count}`);
  if (e.first || e.last) md.push(`dates ${e.first} → ${e.last}; last 12 months: ${e.last12Months}`);
  if (Array.isArray(e.groups)) for (const g of e.groups) md.push(`- ${g.key}: ${g.count}`);
  if (e.customFields && e.customFields.length) md.push(`custom fields: ${e.customFields.join('; ')}`);
  md.push('');
}
writeFileSync(join(outDir, 'inventory.md'), md.join('\n'));
console.log(`\nDone: ${calls} calls → tools/odoo/out/inventory.md`);
