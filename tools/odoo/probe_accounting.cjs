#!/usr/bin/env node
// READ-ONLY probe for the Accounting mirror (ERP plan step 6): account.move
// (customer invoices / credit notes), account.payment, open receivable items.
// Output tools/odoo/out/accounting_probe.json (git-ignored).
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
    out[`${model}_custom`] = Object.entries(f).filter(([k]) => k.startsWith('x_')).map(([k, v]) => [k, v.string, v.type]);
    return Object.fromEntries(names.map((n) => [n, f[n] ? [f[n].type, f[n].store, f[n].selection ? f[n].selection.map((s) => s[0]).join('|') : ''] : 'MISSING']));
  };
  out.move = await fg('account.move', ['name', 'move_type', 'state', 'invoice_date', 'invoice_date_due', 'date', 'partner_id', 'commercial_partner_id', 'invoice_user_id', 'team_id', 'amount_untaxed', 'amount_tax', 'amount_total', 'amount_residual', 'amount_untaxed_signed', 'amount_total_signed', 'amount_residual_signed', 'payment_state', 'invoice_origin', 'ref', 'company_id', 'currency_id', 'write_date', 'invoice_payment_term_id', 'journal_id', 'reversed_entry_id', 'access_token', 'l10n_sa_confirmation_datetime', 'edi_state', 'l10n_sa_qr_code_str']);
  out.payment = await fg('account.payment', ['name', 'date', 'amount', 'amount_company_currency_signed', 'partner_id', 'partner_type', 'payment_type', 'state', 'journal_id', 'payment_method_line_id', 'memo', 'ref', 'company_id', 'currency_id', 'is_reconciled', 'is_matched', 'reconciled_invoice_ids', 'reconciled_invoices_count', 'write_date', 'move_id', 'create_uid']);
  out.line = await fg('account.move.line', ['move_id', 'display_type', 'product_id', 'name', 'quantity', 'price_unit', 'discount', 'price_subtotal', 'price_total', 'product_uom_id', 'write_date', 'amount_residual', 'date_maturity', 'reconciled', 'account_type', 'sale_line_ids']);
  out.moveCounts = await o.call('account.move', 'read_group', [[['company_id', 'in', [1, 4]]], ['move_type', 'state', 'payment_state'], ['move_type', 'state', 'payment_state']], { lazy: false, context: ctx });
  out.payCounts = await o.call('account.payment', 'read_group', [[['company_id', 'in', [1, 4]]], ['partner_type', 'payment_type', 'state'], ['partner_type', 'payment_type', 'state']], { lazy: false, context: ctx });
  out.openRecv = await o.call('account.move.line', 'read_group', [[['company_id', 'in', [1, 4]], ['account_id.account_type', '=', 'asset_receivable'], ['parent_state', '=', 'posted'], ['reconciled', '=', false]], ['amount_residual:sum'], ['move_type']], { lazy: false, context: ctx });
  out.journals = await o.call('account.journal', 'search_read', [[['company_id', 'in', [1, 4]]]], { fields: ['name', 'type', 'code', 'company_id'], context: ctx });
  out.samplePay = await o.call('account.payment', 'search_read', [[['partner_type', '=', 'customer']]], { fields: ['name', 'date', 'amount', 'state', 'memo', 'journal_id', 'payment_method_line_id', 'reconciled_invoice_ids', 'is_reconciled', 'is_matched'], limit: 2, order: 'id desc', context: ctx });
  writeFileSync(join(__dirname, 'out', 'accounting_probe.json'), JSON.stringify(out, null, 2));
  for (const k of ['move', 'payment', 'line']) console.log(k, JSON.stringify(out[k]));
  console.log('move custom', JSON.stringify(out['account.move_custom']));
  console.log('payment custom', JSON.stringify(out['account.payment_custom']));
  console.log('move counts', JSON.stringify(out.moveCounts.map((g) => [g.move_type, g.state, g.payment_state, g.__count])));
  console.log('pay counts', JSON.stringify(out.payCounts.map((g) => [g.partner_type, g.payment_type, g.state, g.__count])));
  console.log('open receivable', JSON.stringify(out.openRecv.map((g) => [g.move_type, g.__count, g.amount_residual])));
  console.log('journals', JSON.stringify(out.journals.map((j) => [j.id, j.name, j.type, j.company_id?.[0]])));
  console.log('samplePay', JSON.stringify(out.samplePay));
})().catch((e) => { console.error(e); process.exit(1); });
