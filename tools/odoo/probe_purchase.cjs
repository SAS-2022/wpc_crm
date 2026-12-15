#!/usr/bin/env node
// READ-ONLY probe for the Purchasing mirror (ERP plan step 7). Output tools/odoo/out/purchase_probe.json.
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
const CO = ['company_id', 'in', [1, 4]];
(async () => {
  const o = odooClient({ login: env.ODOO_LOGIN, apiKey: env.ODOO_API_KEY });
  const out = {};
  const fields = async (model) => {
    const f = await o.call(model, 'fields_get', [], { attributes: ['string', 'type', 'relation', 'store'] });
    return f;
  };
  const pick = (f, names) => Object.fromEntries(names.filter((n) => f[n]).map((n) => [n, `${f[n].type}${f[n].relation ? ' ' + f[n].relation : ''}${f[n].store ? '' : ' (computed)'} — ${f[n].string}`]));
  const custom = (f) => Object.fromEntries(Object.entries(f).filter(([k]) => k.startsWith('x_')).map(([k, v]) => [k, `${v.type}${v.relation ? ' ' + v.relation : ''} — ${v.string}`]));
  const po = await fields('purchase.order');
  out.po = pick(po, ['name', 'state', 'date_order', 'date_approve', 'date_planned', 'partner_id', 'partner_ref', 'user_id', 'origin', 'amount_untaxed', 'amount_tax', 'amount_total', 'currency_id', 'invoice_status', 'receipt_status', 'company_id', 'picking_type_id', 'incoterm_id', 'write_date', 'notes', 'invoice_ids', 'picking_ids', 'effective_date', 'access_token', 'dest_address_id']);
  out.poCustom = custom(po);
  const pol = await fields('purchase.order.line');
  out.pol = pick(pol, ['order_id', 'product_id', 'name', 'product_qty', 'qty_received', 'qty_invoiced', 'qty_to_invoice', 'price_unit', 'discount', 'price_subtotal', 'price_total', 'product_uom', 'date_planned', 'write_date', 'sequence', 'display_type']);
  out.polCustom = custom(pol);
  const lc = await fields('stock.landed.cost');
  out.lc = pick(lc, ['name', 'date', 'state', 'picking_ids', 'cost_lines', 'valuation_adjustment_lines', 'amount_total', 'vendor_bill_id', 'company_id', 'description', 'account_journal_id', 'write_date', 'target_model', 'currency_id']);
  out.lcCustom = custom(lc);
  const lcl = await fields('stock.landed.cost.lines');
  out.lcl = pick(lcl, ['cost_id', 'product_id', 'name', 'price_unit', 'split_method', 'account_id']);
  const am = await fields('account.move');
  out.billCustom = custom(am);
  out.counts = {
    po: await o.call('purchase.order', 'read_group', [[CO], ['state'], ['state']], { lazy: false, context: ctx }),
    poLines: await o.call('purchase.order.line', 'search_count', [[CO]], { context: ctx }),
    receipts: await o.call('stock.picking', 'read_group', [[CO, ['picking_type_code', '=', 'incoming']], ['state'], ['state']], { lazy: false, context: ctx }),
    bills: await o.call('account.move', 'read_group', [[CO, ['move_type', 'in', ['in_invoice', 'in_refund']]], ['state', 'move_type'], ['state', 'move_type']], { lazy: false, context: ctx }),
    lc: await o.call('stock.landed.cost', 'read_group', [[CO], ['state'], ['state']], { lazy: false, context: ctx }),
    lcAttachments: await o.call('ir.attachment', 'search_count', [[['res_model', '=', 'stock.landed.cost']]], { context: ctx }),
    poAttachments: await o.call('ir.attachment', 'search_count', [[['res_model', '=', 'purchase.order']]], { context: ctx }),
  };
  out.samplePo = await o.call('purchase.order', 'search_read', [[CO, ['state', '=', 'purchase']]], { fields: [...Object.keys(out.po), ...Object.keys(out.poCustom)].filter((k) => k !== 'notes'), limit: 2, order: 'id desc', context: ctx });
  out.sampleLc = await o.call('stock.landed.cost', 'search_read', [[CO]], { fields: [...Object.keys(out.lc), ...Object.keys(out.lcCustom)], limit: 2, order: 'id desc', context: ctx });
  if (out.sampleLc[0]) out.sampleLcLines = await o.call('stock.landed.cost.lines', 'read', [out.sampleLc[0].cost_lines, Object.keys(out.lcl)], { context: ctx });
  out.lcAttach = await o.call('ir.attachment', 'search_read', [[['res_model', '=', 'stock.landed.cost']]], { fields: ['name', 'res_id', 'mimetype', 'file_size', 'create_date'], limit: 5, order: 'id desc', context: ctx });
  out.vendorCount = (await o.call('purchase.order', 'read_group', [[CO], ['partner_id'], ['partner_id']], { lazy: false, context: ctx })).length;
  writeFileSync(join(__dirname, 'out', 'purchase_probe.json'), JSON.stringify(out, null, 1));
  console.log('ok');
})().catch((e) => { console.error(e.message); process.exit(1); });
