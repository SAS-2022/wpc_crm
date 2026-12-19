// Odoo client for Cloud Functions (Odoo Online 18.0, JSON-RPC /jsonrpc).
// `odooClient` is READ-ONLY (user decision 2026-12-13): `call` refuses every
// method that isn't in READ_METHODS. Writes (ERP phase 2, 2026-12-15) go only
// through `odooWriter`, which works ONLY on the test copy (TEST_URL; it reads
// database.uuid / web.base.url and refuses the live database) and only for
// what WRITE_ALLOWED lists. Live writes need a separate bot user and a user
// decision; until then LIVE_WRITES stays false.
// Keep every Odoo call in this file: JSON-RPC is removed in Odoo 22, so the
// switch to the JSON-2 API should only touch this module.

const ODOO_URL = 'https://wood-panels-co.odoo.com';
const ODOO_DB = 'wood-panels-co';
// "DONT USE - SC": old company, never read its data (user 2026-12-13).
const IGNORED_COMPANY_IDS = [2];
// The companies we read: Wood Panels Co, WPC Service Center.
const ALLOWED_COMPANY_IDS = [1, 4];

const READ_METHODS = new Set(['fields_get', 'search_count', 'search_read', 'read', 'read_group']);
const PAUSE_MS = 1100; // Odoo Online fair use: ~1 call a second, one at a time

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function odooClient({ login, apiKey, url = ODOO_URL, db = ODOO_DB, fetchFn = fetch }) {
  let uid = null;
  let last = 0;
  let id = 0;

  async function rpc(service, method, args) {
    const wait = last + PAUSE_MS - Date.now();
    if (wait > 0) await sleep(wait);
    last = Date.now();
    const res = await fetchFn(`${url}/jsonrpc`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ jsonrpc: '2.0', method: 'call', id: ++id, params: { service, method, args } }),
    });
    if (!res.ok) throw new Error(`Odoo HTTP ${res.status}`);
    const body = await res.json();
    if (body.error) {
      const d = body.error.data || {};
      throw new Error(`Odoo: ${d.message || body.error.message}`);
    }
    return body.result;
  }

  async function signIn() {
    if (uid) return uid;
    uid = await rpc('common', 'authenticate', [db, login, apiKey, {}]);
    if (!uid) throw new Error('Odoo login failed');
    return uid;
  }

  async function call(model, method, args = [], kwargs = {}) {
    if (!READ_METHODS.has(method)) throw new Error(`Refused: ${method} is not read-only`);
    await signIn();
    return rpc('object', 'execute_kw', [db, uid, apiKey, model, method, args, kwargs]);
  }

  /** Every record of a search, read in pages of `page`. */
  async function searchReadAll(model, domain, fields, { page = 1000, context = {}, order = 'id' } = {}) {
    const out = [];
    for (let offset = 0; ; offset += page) {
      const rows = await call(model, 'search_read', [domain],
        { fields, offset, limit: page, order, context });
      out.push(...rows);
      if (rows.length < page) return out;
    }
  }

  return { call, searchReadAll };
}

// --- Writes (ERP phase 2) -----------------------------------------------------
// The Odoo test copy (Odoo Online duplicate of the live DB, ~15 days: update
// these when a new copy is made; the login / key are the secrets
// ODOO_TEST_LOGIN / ODOO_TEST_API_KEY).
const TEST_URL = 'https://wpc-test-data.odoo.com';
const TEST_DB = 'wpc-test-data';
const LIVE_UUID_PREFIX = 'e48e0e23'; // database.uuid of the live DB: never written
const LIVE_WRITES = false;

// What a writer may do: model → create / write fields and methods. Order
// lines are written only through sale.order's `order_line` commands
// (0 = add, 1 = change, 2 = remove a line of a quotation).
const LINE_FIELDS_ALLOWED = ['product_id', 'product_uom_qty', 'price_unit', 'discount', 'name', 'sequence', 'display_type'];
// Purchase order lines (ERP phase 2, Purchasing, 2026-12-17).
const PO_LINE_FIELDS_ALLOWED = ['product_id', 'product_qty', 'price_unit', 'discount', 'name', 'sequence', 'display_type', 'date_planned'];
// Vendor bill lines (2026-12-18).
const BILL_LINE_FIELDS_ALLOWED = ['product_id', 'name', 'quantity', 'price_unit', 'discount', 'tax_ids', 'product_uom_id', 'purchase_line_id', 'sequence',
  // Landed costs (2026-12-19): Odoo's form ticks it for landed-cost products.
  'is_landed_costs_line'];
// Landed cost lines (2026-12-19): amount and how it is split; change only.
const LC_LINE_FIELDS_ALLOWED = ['price_unit', 'split_method'];
const CUSTOMER_FIELDS = ['user_id', 'state_id', 'partner_latitude', 'partner_longitude', 'x_studio_google_pin',
  'x_studio_contact_person', 'l10n_sa_additional_identification_scheme', 'l10n_sa_additional_identification_number'];

const WRITE_ALLOWED = {
  'sale.order': {
    create: ['partner_id', 'company_id', 'user_id', 'validity_date', 'client_order_ref', 'note', 'sale_order_template_id', 'order_line'],
    write: ['validity_date', 'client_order_ref', 'note', 'order_line'],
    // get_portal_url makes the portal access token (for the PDF) when missing.
    methods: ['action_confirm', 'action_cancel', 'action_draft', 'get_portal_url'],
    lineFields: LINE_FIELDS_ALLOWED,
  },
  // Invoices: the portal link (Odoo's invoice PDF on test quotations). Vendor
  // bills from WPC (2026-12-18): in_invoice only (checkValues), lines through
  // invoice_line_ids commands 0 / 1 / 2; confirm, reset to draft, cancel —
  // index.js reads the move type before every action.
  'account.move': {
    create: ['move_type', 'partner_id', 'company_id', 'currency_id', 'invoice_date', 'invoice_date_due', 'ref', 'invoice_origin',
      'fiscal_position_id', 'invoice_payment_term_id', 'invoice_user_id', 'invoice_line_ids', 'reversed_entry_id'],
    write: ['invoice_date', 'invoice_date_due', 'ref', 'invoice_line_ids'],
    // button_create_landed_costs (2026-12-19): Odoo's "Create Landed Costs"
    // on a bill with landed-cost lines (index.js checks the move type first).
    methods: ['get_portal_url', 'action_post', 'button_draft', 'button_cancel', 'button_create_landed_costs'],
    billLineFields: BILL_LINE_FIELDS_ALLOWED,
  },
  // Landed costs from WPC (2026-12-19): made from a bill by Odoo, then the
  // transfers / purchase orders, date, note and line amounts / split are set,
  // computed, validated or cancelled. Never created directly.
  'stock.landed.cost': {
    write: ['picking_ids', 'x_studio_purchase_orders', 'date', 'description', 'cost_lines'],
    methods: ['compute_landed_cost', 'button_validate', 'button_cancel'],
    costLineFields: LC_LINE_FIELDS_ALLOWED,
  },
  // Vendor payments from WPC (2026-12-19, user: "follow the same process" as
  // Odoo): "Pay" on bills = Odoo's register-payment wizard; a payment without
  // a bill = an outbound vendor account.payment, posted. Cancel = reset to
  // draft, then cancel.
  'account.payment.register': {
    create: ['payment_date', 'amount', 'journal_id', 'payment_method_line_id', 'communication', 'payment_difference_handling', 'group_payment'],
    methods: ['action_create_payments'],
  },
  'account.payment': {
    create: ['payment_type', 'partner_type', 'partner_id', 'amount', 'date', 'journal_id', 'payment_method_line_id', 'memo', 'company_id'],
    methods: ['action_post', 'action_draft', 'action_cancel'],
  },
  // Vendors from WPC (2026-12-18): supplier contacts, no company (shared).
  // Customers from CRM clients (same day): customer_rank 1, salesperson,
  // CR as Odoo's Saudi ID (CRN), state, pin + contact person (Studio fields).
  'res.partner': {
    create: ['name', 'is_company', 'supplier_rank', 'vat', 'company_registry', 'phone', 'mobile', 'email', 'street', 'city',
      'country_id', 'property_purchase_currency_id', 'comment', 'bank_ids', ...CUSTOMER_FIELDS, 'customer_rank'],
    write: ['name', 'is_company', 'vat', 'company_registry', 'phone', 'mobile', 'email', 'street', 'city', 'country_id',
      'property_purchase_currency_id', 'comment', 'bank_ids', 'property_supplier_payment_term_id', ...CUSTOMER_FIELDS],
    // Vendor bank accounts (2026-12-18): add (0) or change (1) only.
    bankFields: ['acc_number', 'acc_holder_name', 'bank_id'],
  },
  // A vendor's bank when Odoo doesn't have it yet (by SWIFT / name).
  'res.bank': { create: ['name', 'bic', 'country'] },
  // RFQs / purchase orders from WPC (2026-12-17).
  'purchase.order': {
    create: ['partner_id', 'company_id', 'user_id', 'date_planned', 'partner_ref', 'notes', 'origin', 'order_line', 'payment_term_id'],
    write: ['date_planned', 'partner_ref', 'notes', 'order_line'],
    methods: ['button_confirm', 'button_cancel', 'button_draft', 'get_portal_url'],
    lineFields: PO_LINE_FIELDS_ALLOWED,
  },
  // Receiving from WPC (2026-12-17): received quantity per move, then validate.
  'stock.move': { write: ['quantity', 'picked'] },
  // Returns to the vendor (2026-12-17): the reason as the transfer's note;
  // action_assign reserves the goods to send back.
  'stock.picking': { write: ['note'], methods: ['button_validate', 'action_assign'] },
  // Odoo's return wizard: made for a receipt, quantity + to_refund per line.
  'stock.return.picking': {
    create: ['picking_id'],
    write: ['product_return_moves'],
    methods: ['action_create_returns'],
    returnLineFields: ['quantity', 'to_refund'],
  },
  // Delivery note / damage photos from WPC receiving (2026-12-17): attached
  // to the transfer's chatter. Only stock.picking records (checkValues).
  'ir.attachment': { create: ['name', 'datas', 'res_model', 'res_id', 'mimetype'] },
  // Min / max calculated in WPC (2026-12-17): reordering rules.
  'stock.warehouse.orderpoint': {
    create: ['product_id', 'warehouse_id', 'location_id', 'company_id', 'product_min_qty', 'product_max_qty', 'trigger'],
    write: ['product_min_qty', 'product_max_qty'],
  },
};

/** Throws unless [vals] only has allowed keys (and allowed order line commands). */
function checkValues(model, op, vals) {
  const allowed = WRITE_ALLOWED[model] && WRITE_ALLOWED[model][op];
  if (!allowed) throw new Error(`Refused: ${op} on ${model}`);
  for (const k of Object.keys(vals || {})) {
    if (!allowed.includes(k)) throw new Error(`Refused: field ${k} on ${model}`);
  }
  // Bills only: never a customer invoice / refund or a journal entry.
  if (model === 'account.move' && op === 'create' && !['in_invoice', 'in_refund'].includes(vals.move_type)) throw new Error('Refused: only vendor bills / credit notes');
  if (model === 'res.partner' && op === 'create' && (vals.supplier_rank === 1) === (vals.customer_rank === 1)) {
    throw new Error('Refused: only a vendor or a customer');
  }
  if (model === 'res.partner' && 'company_id' in vals) throw new Error('Refused: company on a contact');
  // Payments: vendor payments going out only.
  if (model === 'account.payment' && op === 'create' && (vals.payment_type !== 'outbound' || vals.partner_type !== 'supplier')) {
    throw new Error('Refused: only payments to vendors');
  }
  // Landed costs: transfers / purchase orders replaced (6) only; cost lines changed (1) only.
  for (const k of ['picking_ids', 'x_studio_purchase_orders']) {
    if (model !== 'stock.landed.cost' || !(k in (vals || {}))) continue;
    const v = vals[k];
    if (!Array.isArray(v) || v.length !== 1 || !Array.isArray(v[0]) || v[0][0] !== 6 || !Array.isArray(v[0][2]) || !v[0][2].every(Number.isInteger)) {
      throw new Error(`Refused: ${k} command`);
    }
  }
  for (const cmd of (model === 'stock.landed.cost' && vals.cost_lines) || []) {
    if (!Array.isArray(cmd) || cmd[0] !== 1) throw new Error('Refused: landed cost line command');
    for (const k of Object.keys(cmd[2] || {})) {
      if (!WRITE_ALLOWED[model].costLineFields.includes(k)) throw new Error(`Refused: landed cost line field ${k}`);
    }
  }
  for (const cmd of (model === 'res.partner' && vals.bank_ids) || []) {
    if (!Array.isArray(cmd) || ![0, 1].includes(cmd[0])) throw new Error('Refused: bank account command');
    for (const k of Object.keys(cmd[2] || {})) {
      if (!WRITE_ALLOWED[model].bankFields.includes(k)) throw new Error(`Refused: bank account field ${k}`);
    }
  }
  for (const cmd of vals.invoice_line_ids || []) {
    if (!Array.isArray(cmd) || ![0, 1, 2].includes(cmd[0])) throw new Error('Refused: bill line command');
    if (cmd[0] === 2) continue;
    for (const [k, v] of Object.entries(cmd[2] || {})) {
      if (!(WRITE_ALLOWED[model].billLineFields || []).includes(k)) throw new Error(`Refused: bill line field ${k}`);
      // Taxes: replace (6) only.
      if (k === 'tax_ids' && !(Array.isArray(v) && v.every((c) => Array.isArray(c) && c[0] === 6))) throw new Error('Refused: tax command');
    }
  }
  if (model === 'ir.attachment' && (!['stock.picking', 'account.move'].includes(vals.res_model) || !Number.isInteger(vals.res_id))) {
    throw new Error('Refused: attachments only on transfers and vendor bills');
  }
  // Return wizard lines: change only (command 1), quantity / to_refund.
  for (const cmd of vals.product_return_moves || []) {
    if (!Array.isArray(cmd) || cmd[0] !== 1) throw new Error('Refused: return line command');
    for (const k of Object.keys(cmd[2] || {})) {
      if (!(WRITE_ALLOWED[model].returnLineFields || []).includes(k)) throw new Error(`Refused: return line field ${k}`);
    }
  }
  for (const cmd of vals.order_line || []) {
    if (!Array.isArray(cmd) || ![0, 1, 2].includes(cmd[0])) throw new Error('Refused: order line command');
    if (cmd[0] === 2) continue;
    for (const k of Object.keys(cmd[2] || {})) {
      if (!(WRITE_ALLOWED[model].lineFields || []).includes(k)) throw new Error(`Refused: line field ${k}`);
    }
  }
}

/**
 * A client that may also write, on the TEST database only. Every write first
 * checks (once per writer) that the database answering is not the live one.
 */
function odooWriter({ login, apiKey, url = TEST_URL, db = TEST_DB, fetchFn = fetch, live = false }) {
  if (live && !LIVE_WRITES) throw new Error('Refused: live writes are off');
  if (!live && (url === ODOO_URL || db === ODOO_DB)) throw new Error('Refused: the test writer points at the live database');
  const reader = odooClient({ login, apiKey, url, db, fetchFn });
  let checked = false;
  let uid = null;
  let last = 0;
  let id = 0;

  async function rpc(service, method, args) {
    const wait = last + PAUSE_MS - Date.now();
    if (wait > 0) await sleep(wait);
    last = Date.now();
    const res = await fetchFn(`${url}/jsonrpc`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ jsonrpc: '2.0', method: 'call', id: ++id, params: { service, method, args } }),
    });
    if (!res.ok) throw new Error(`Odoo HTTP ${res.status}`);
    const body = await res.json();
    if (body.error) {
      const d = body.error.data || {};
      throw new Error(`Odoo: ${d.message || body.error.message}`);
    }
    return body.result;
  }

  async function guard() {
    if (checked) return;
    const params = await reader.call('ir.config_parameter', 'search_read',
      [[['key', 'in', ['database.uuid', 'web.base.url']]]], { fields: ['key', 'value'] });
    const p = Object.fromEntries(params.map((r) => [r.key, String(r.value || '')]));
    if (!live) {
      if (!p['database.uuid'] || p['database.uuid'].startsWith(LIVE_UUID_PREFIX)) throw new Error('Refused: this is the live database');
      if (p['web.base.url'] && p['web.base.url'].includes('wood-panels-co.odoo.com')) throw new Error('Refused: this is the live database');
    }
    uid = await rpc('common', 'authenticate', [db, login, apiKey, {}]);
    if (!uid) throw new Error('Odoo login failed');
    checked = true;
  }

  async function exec(model, method, args, kwargs = {}) {
    await guard();
    return rpc('object', 'execute_kw', [db, uid, apiKey, model, method, args, kwargs]);
  }

  return {
    ...reader,
    async create(model, vals, context = {}) {
      checkValues(model, 'create', vals);
      return exec(model, 'create', [vals], { context });
    },
    async write(model, ids, vals, context = {}) {
      checkValues(model, 'write', vals);
      return exec(model, 'write', [ids, vals], { context });
    },
    async action(model, method, ids, context = {}) {
      if (!(WRITE_ALLOWED[model]?.methods || []).includes(method)) throw new Error(`Refused: ${method} on ${model}`);
      return exec(model, method, [ids], { context });
    },
  };
}

module.exports = { odooWriter, checkValues, WRITE_ALLOWED, LINE_FIELDS_ALLOWED, PO_LINE_FIELDS_ALLOWED, BILL_LINE_FIELDS_ALLOWED, LC_LINE_FIELDS_ALLOWED, TEST_URL, TEST_DB, LIVE_WRITES, odooClient, IGNORED_COMPANY_IDS, ALLOWED_COMPANY_IDS, READ_METHODS, ODOO_URL, ODOO_DB };
