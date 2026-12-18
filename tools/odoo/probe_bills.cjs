#!/usr/bin/env node
// READ-ONLY look at the Odoo TEST database before vendor / vendor bill writes
// (2026-12-18): what res.partner and account.move (in_invoice) need.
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
const ctx = { allowed_company_ids: [1, 4] };
(async () => {
  const pf = await odoo.call('res.partner', 'fields_get', [], { attributes: ['required', 'type', 'readonly', 'relation', 'selection'] });
  const want = ['name', 'is_company', 'company_type', 'supplier_rank', 'customer_rank', 'vat', 'company_registry', 'phone', 'mobile', 'email', 'street', 'street2', 'city', 'zip', 'state_id', 'country_id', 'ref', 'lang', 'property_supplier_payment_term_id', 'property_purchase_currency_id', 'company_id', 'comment', 'website', 'l10n_sa_additional_identification_scheme', 'l10n_sa_additional_identification_number', 'building_number', 'l10n_sa_edi_building_number', 'l10n_sa_edi_plot_identification', 'category_id', 'bank_ids', 'parent_id', 'x_studio_google_pin', 'x_studio_contact_person'];
  for (const k of want) console.log('partner', k, pf[k] ? `${pf[k].type}${pf[k].required ? ' REQ' : ''}${pf[k].readonly ? ' ro' : ''} ${pf[k].relation || ''} ${pf[k].selection ? JSON.stringify(pf[k].selection).slice(0, 200) : ''}` : 'MISSING');
  console.log('partner required', Object.entries(pf).filter(([, v]) => v.required).map(([k]) => k).join(', '));
  const sa = await odoo.call('res.country', 'search_read', [[['code', '=', 'SA']]], { fields: ['name'] });
  console.log('SA', sa);
  const vendors = await odoo.call('res.partner', 'search_read', [[['supplier_rank', '>', 0]]], { fields: ['name', 'vat', 'company_registry', 'country_id', 'is_company', 'company_id', 'property_supplier_payment_term_id', 'property_purchase_currency_id', 'lang', 'l10n_sa_additional_identification_scheme'], limit: 5, order: 'id desc', context: ctx });
  console.log('latest vendors', JSON.stringify(vendors, null, 0));
  console.log('vendor count', await odoo.call('res.partner', 'search_count', [[['supplier_rank', '>', 0]]]));
  const mf = await odoo.call('account.move', 'fields_get', [], { attributes: ['required', 'type', 'readonly', 'relation'] });
  for (const k of ['move_type', 'partner_id', 'invoice_date', 'invoice_date_due', 'date', 'ref', 'payment_reference', 'journal_id', 'currency_id', 'company_id', 'invoice_origin', 'invoice_payment_term_id', 'fiscal_position_id', 'purchase_id', 'purchase_vendor_bill_id', 'invoice_user_id', 'narration', 'invoice_line_ids', 'l10n_sa_confirmation_datetime']) console.log('move', k, mf[k] ? `${mf[k].type}${mf[k].required ? ' REQ' : ''}${mf[k].readonly ? ' ro' : ''} ${mf[k].relation || ''}` : 'MISSING');
  const lf = await odoo.call('account.move.line', 'fields_get', [], { attributes: ['required', 'type', 'readonly', 'relation'] });
  for (const k of ['product_id', 'name', 'quantity', 'price_unit', 'discount', 'tax_ids', 'product_uom_id', 'purchase_line_id', 'account_id', 'display_type', 'sequence', 'analytic_distribution']) console.log('line', k, lf[k] ? `${lf[k].type}${lf[k].required ? ' REQ' : ''}${lf[k].readonly ? ' ro' : ''} ${lf[k].relation || ''}` : 'MISSING');
  const j = await odoo.call('account.journal', 'search_read', [[['type', '=', 'purchase']]], { fields: ['name', 'code', 'company_id'], context: ctx });
  console.log('purchase journals', JSON.stringify(j));
  const bill = await odoo.call('account.move', 'search_read', [[['move_type', '=', 'in_invoice'], ['invoice_origin', '!=', false], ['state', '=', 'posted']]], { fields: ['name', 'ref', 'invoice_origin', 'partner_id', 'journal_id', 'currency_id', 'company_id', 'invoice_date', 'invoice_date_due', 'invoice_payment_term_id', 'fiscal_position_id', 'invoice_line_ids', 'amount_untaxed', 'amount_tax'], limit: 1, order: 'id desc', context: ctx });
  console.log('bill', JSON.stringify(bill));
  if (bill[0]) {
    const lines = await odoo.call('account.move.line', 'read', [bill[0].invoice_line_ids], { fields: ['product_id', 'name', 'quantity', 'price_unit', 'discount', 'tax_ids', 'product_uom_id', 'purchase_line_id', 'account_id', 'display_type'] });
    console.log('bill lines', JSON.stringify(lines));
  }
  const pol = await odoo.call('purchase.order.line', 'fields_get', [], { attributes: ['type', 'relation'] });
  for (const k of ['qty_received', 'qty_invoiced', 'qty_to_invoice', 'taxes_id', 'product_uom', 'invoice_lines', 'price_unit', 'discount']) console.log('pol', k, pol[k] ? pol[k].type : 'MISSING');
  const po = await odoo.call('purchase.order', 'fields_get', [], { attributes: ['type', 'relation'] });
  for (const k of ['invoice_ids', 'invoice_status', 'payment_term_id', 'fiscal_position_id', 'currency_id', 'partner_ref']) console.log('po', k, po[k] ? po[k].type : 'MISSING');
  const terms = await odoo.call('account.payment.term', 'search_read', [[]], { fields: ['name', 'company_id'] });
  console.log('terms', terms.map((t) => `${t.id} ${t.name}`).join(' | '));
  const cur = await odoo.call('res.currency', 'search_read', [[['active', '=', true]]], { fields: ['name'] });
  console.log('currencies', cur.map((c) => `${c.id} ${c.name}`).join(' | '));
})().catch((e) => { console.error(String(e.message || e)); process.exit(1); });
