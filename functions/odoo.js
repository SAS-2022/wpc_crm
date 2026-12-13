// Odoo client for Cloud Functions (Odoo Online 18.0, JSON-RPC /jsonrpc).
// READ-ONLY for now (user decision 2026-12-13): `call` refuses every method
// that isn't in READ_METHODS. Writes will be added only after testing on a
// duplicate database with a separate bot user.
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

module.exports = { odooClient, IGNORED_COMPANY_IDS, ALLOWED_COMPANY_IDS, READ_METHODS, ODOO_URL, ODOO_DB };
