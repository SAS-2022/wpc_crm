#!/usr/bin/env node
// READ-ONLY look at the Odoo TEST database (2026-12-19) before landed-cost and
// vendor-payment writes: how they are made today, and the incoming ("at sea")
// stock at Saudi Warehouse.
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
const j = (x) => JSON.stringify(x);
const desc = (f) => f ? `${f.type}${f.required ? ' REQ' : ''}${f.readonly ? ' ro' : ''} ${f.relation || ''} ${f.selection ? j(f.selection).slice(0, 160) : ''}` : 'MISSING';
(async () => {
  const what = process.argv[2] || 'landed';
  if (what === 'landed') {
    const lf = await odoo.call('stock.landed.cost', 'fields_get', [], { attributes: ['required', 'type', 'readonly', 'relation', 'selection', 'string'] });
    for (const [k, f] of Object.entries(lf)) if (!['message_', 'activity_', 'website_'].some((p) => k.startsWith(p))) console.log('lc', k, `"${f.string}"`, desc(f));
    const cf = await odoo.call('stock.landed.cost.lines', 'fields_get', [], { attributes: ['required', 'type', 'readonly', 'relation', 'selection'] });
    for (const k of Object.keys(cf)) console.log('lcl', k, desc(cf[k]));
    const lcs = await odoo.call('stock.landed.cost', 'search_read', [[]], { fields: ['name', 'state', 'date', 'target_model', 'picking_ids', 'vendor_bill_id', 'cost_lines', 'amount_total', 'account_journal_id', 'company_id', 'create_uid', 'x_studio_purchase_order', 'x_studio_purchase_orders'], limit: 6, order: 'id desc', context: ctx });
    console.log('latest', j(lcs));
    console.log('states', j(await odoo.call('stock.landed.cost', 'read_group', [[], ['state'], ['state']], { lazy: false, context: ctx })));
    console.log('with bill', await odoo.call('stock.landed.cost', 'search_count', [[['vendor_bill_id', '!=', false]]], { context: ctx }));
    if (lcs[0]) {
      const lines = await odoo.call('stock.landed.cost.lines', 'read', [lcs[0].cost_lines], { fields: ['product_id', 'name', 'price_unit', 'split_method', 'account_id'] });
      console.log('lines of latest', j(lines));
      const adj = await odoo.call('stock.valuation.adjustment.lines', 'search_read', [[['cost_id', '=', lcs[0].id]]], { fields: ['product_id', 'quantity', 'weight', 'volume', 'former_cost', 'additional_landed_cost', 'cost_line_id'], limit: 6 });
      console.log('adjustment lines', j(adj));
    }
    const prods = await odoo.call('product.product', 'search_read', [[['landed_cost_ok', '=', true]]], { fields: ['name', 'default_code', 'split_method_landed_cost', 'company_id', 'property_account_expense_id', 'standard_price'], context: { ...ctx, active_test: true } });
    console.log('landed cost products', prods.length, j(prods));
    const jr = await odoo.call('account.journal', 'search_read', [[]], { fields: ['name', 'code', 'type', 'company_id'], context: ctx });
    console.log('journals', jr.map((x) => `${x.id} ${x.code} ${x.type} ${x.name} c${x.company_id[0]}`).join(' | '));
    const mvf = await odoo.call('account.move', 'fields_get', [], { attributes: ['type', 'relation'] });
    for (const k of ['landed_costs_ids', 'landed_costs_visible', 'is_landed_costs_line']) console.log('move', k, desc(mvf[k]));
    const mlf = await odoo.call('account.move.line', 'fields_get', [], { attributes: ['type', 'relation'] });
    for (const k of ['is_landed_costs_line']) console.log('line', k, desc(mlf[k]));
    const billLines = await odoo.call('account.move.line', 'search_read', [[['is_landed_costs_line', '=', true]]], { fields: ['move_id', 'product_id', 'name', 'price_subtotal'], limit: 5, order: 'id desc', context: ctx });
    console.log('landed bill lines', j(billLines));
  }
  if (what === 'pay') {
    const pf = await odoo.call('account.payment', 'fields_get', [], { attributes: ['required', 'type', 'readonly', 'relation', 'selection', 'string'] });
    for (const k of ['payment_type', 'partner_type', 'partner_id', 'amount', 'currency_id', 'date', 'journal_id', 'payment_method_line_id', 'partner_bank_id', 'memo', 'ref', 'state', 'is_reconciled', 'is_matched', 'reconciled_bill_ids', 'reconciled_bills_count', 'company_id', 'move_id', 'destination_account_id', 'outstanding_account_id']) console.log('pay', k, desc(pf[k]));
    const pays = await odoo.call('account.payment', 'search_read', [[['partner_type', '=', 'supplier']]], { fields: ['name', 'state', 'payment_type', 'amount', 'currency_id', 'date', 'journal_id', 'payment_method_line_id', 'partner_bank_id', 'memo', 'reconciled_bill_ids', 'company_id', 'create_uid', 'is_reconciled', 'is_matched', 'move_id'], limit: 10, order: 'id desc', context: ctx });
    console.log('latest supplier payments', j(pays));
    console.log('supplier states', j(await odoo.call('account.payment', 'read_group', [[['partner_type', '=', 'supplier']], ['state'], ['state']], { lazy: false, context: ctx })));
    console.log('supplier by journal', j(await odoo.call('account.payment', 'read_group', [[['partner_type', '=', 'supplier'], ['date', '>=', '2026-01-01']], ['journal_id'], ['journal_id']], { lazy: false, context: ctx })));
    const rf = await odoo.call('account.payment.register', 'fields_get', [], { attributes: ['required', 'type', 'readonly', 'relation', 'selection'] });
    for (const k of ['payment_date', 'amount', 'currency_id', 'journal_id', 'payment_method_line_id', 'partner_bank_id', 'communication', 'group_payment', 'payment_difference_handling', 'writeoff_account_id', 'writeoff_label', 'available_journal_ids', 'available_payment_method_line_ids', 'installments_mode', 'can_group_payments']) console.log('reg', k, desc(rf[k]));
    const ml = await odoo.call('account.payment.method.line', 'search_read', [[]], { fields: ['name', 'journal_id', 'payment_type', 'payment_method_id'], context: ctx });
    console.log('method lines', ml.filter((m) => m.payment_type === 'outbound').map((m) => `${m.id} ${m.name} j${m.journal_id[0]} ${m.journal_id[1]}`).join(' | '));
    const bills = await odoo.call('account.move', 'search_read', [[['move_type', '=', 'in_invoice'], ['payment_state', 'in', ['paid', 'in_payment', 'partial']]]], { fields: ['name', 'payment_state', 'amount_total', 'amount_residual', 'invoice_payments_widget', 'currency_id'], limit: 3, order: 'id desc', context: ctx });
    console.log('paid bills', j(bills).slice(0, 3000));
  }
  if (what === 'sea') {
    const pf = await odoo.call('product.product', 'fields_get', [], { attributes: ['type', 'string', 'store'] });
    for (const [k, f] of Object.entries(pf)) if (k.startsWith('x_')) console.log('prod', k, `"${f.string}"`, f.type, f.store ? 'stored' : '');
    const wh = await odoo.call('stock.warehouse', 'search_read', [[]], { fields: ['name', 'code', 'company_id', 'lot_stock_id', 'in_type_id', 'reception_steps'], context: ctx });
    console.log('warehouses', j(wh));
    const rec = await odoo.call('stock.picking', 'read_group', [[['picking_type_code', '=', 'incoming'], ['state', 'not in', ['done', 'cancel']]], ['picking_type_id'], ['picking_type_id']], { lazy: false, context: ctx });
    console.log('open receipts by type', j(rec));
    const ksa = await odoo.call('stock.picking', 'search_read', [[['picking_type_code', '=', 'incoming'], ['state', 'not in', ['done', 'cancel']]]], { fields: ['name', 'state', 'scheduled_date', 'origin', 'partner_id', 'picking_type_id', 'location_dest_id'], limit: 40, order: 'scheduled_date', context: ctx });
    console.log('open receipts', ksa.map((p) => `${p.name} ${p.state} ${p.scheduled_date} ${p.origin} ${p.partner_id && p.partner_id[1]} → ${p.location_dest_id[1]}`).join('\n'));
    const tr = await odoo.call('stock.picking', 'search_read', [[['picking_type_code', '=', 'internal'], ['location_id.warehouse_id', '=', 9]]], { fields: ['name', 'state', 'scheduled_date', 'location_id', 'location_dest_id'], limit: 10, order: 'id desc', context: ctx });
    console.log('internal from KSA', tr.map((p) => `${p.name} ${p.state} ${p.scheduled_date} ${p.location_id[1]} → ${p.location_dest_id[1]}`).join('\n'));
    const types = await odoo.call('stock.picking.type', 'search_read', [[['warehouse_id', '=', 9]]], { fields: ['name', 'code', 'sequence_code', 'default_location_src_id', 'default_location_dest_id'], context: ctx });
    console.log('KSA types', j(types));
    const done = await odoo.call('stock.picking', 'read_group', [[['picking_type_code', '=', 'incoming'], ['state', '=', 'done'], ['date_done', '>=', '2026-01-01']], ['picking_type_id'], ['picking_type_id']], { lazy: false, context: ctx });
    console.log('done receipts 2026 by type', j(done));
  }
})().catch((e) => { console.error(String(e.message || e)); process.exit(1); });
