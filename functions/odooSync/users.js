// Odoo users (ERP plan: app user ↔ Odoo user link, 2026-12-14). READ-ONLY on Odoo.
//   res.users (internal, archived too) → ONE doc erp_meta/odooUsers {users: [...]}
// Small (~20 users), so one doc the link page and the "Mine" filters read at
// once. Order / invoice counts per user help pick the right one.

const { ALLOWED_COMPANY_IDS } = require('../odoo');
const { CTX, m2oId, m2oName, str } = require('./sales');

const COMPANY = ['company_id', 'in', ALLOWED_COMPANY_IDS];

async function readOdooUsers(odoo) {
  const users = await odoo.searchReadAll('res.users', [['share', '=', false]], ['name', 'login', 'active', 'company_ids', 'sale_team_id'], { context: CTX });
  const orders = await odoo.call('sale.order', 'read_group', [[COMPANY], ['user_id'], ['user_id']], { lazy: false, context: CTX });
  const invoices = await odoo.call('account.move', 'read_group',
    [[COMPANY, ['move_type', 'in', ['out_invoice', 'out_refund']]], ['invoice_user_id'], ['invoice_user_id']], { lazy: false, context: CTX });
  const count = (groups, field) => new Map(groups.map((g) => [m2oId(g[field]), g.__count]));
  return { rows: [{ id: 'odooUsers', users }], extra: { orders: count(orders, 'user_id'), invoices: count(invoices, 'invoice_user_id') } };
}

/** All Odoo users → the one erp_meta doc. Pure (tested). Logins are left out. */
function toOdooUsersDoc(row, { orders = new Map(), invoices = new Map() } = {}) {
  const users = (row.users || [])
    .filter((u) => u.id !== 1) // OdooBot
    .map((u) => ({
      id: u.id,
      name: str(u.name),
      active: u.active !== false,
      team: m2oName(u.sale_team_id),
      companyIds: (u.company_ids || []).filter((c) => ALLOWED_COMPANY_IDS.includes(c)),
      orders: orders.get(u.id) || 0,
      invoices: invoices.get(u.id) || 0,
    }))
    .sort((a, b) => b.orders - a.orders || a.name.localeCompare(b.name));
  return { id: 'odooUsers', doc: { users } };
}

const odooUsersSpec = {
  id: 'odoo_users',
  collection: 'erp_meta',
  mode: 'full',
  read: (odoo) => readOdooUsers(odoo),
  toDocs: toOdooUsersDoc,
};

module.exports = { odooUsersSpec, toOdooUsersDoc };
