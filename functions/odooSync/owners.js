// Who owns an Odoo mirror doc in WPC (ERP plan step 8, 2026-12-15).
//
// Access is decided in WPC, not by Odoo's user rights: each person's level
// per area (`users/{uid}.erpAccess`, Settings → ERP access) is none / own /
// team / all. "Own" and "team" read these two arrays, written on every
// order / delivery / invoice / payment / receivable doc:
//   ownerIds = the CRM salesperson of the doc's client (clients.assignedTo)
//              + the app user linked to its Odoo salesperson (users.odooUserId)
//   teamIds  = ownerIds + each owner's KAM (users.kamId)
// Sorted, without duplicates. Docs without a client or a linked salesperson
// have none: only "all" sees them.
//
// Kept up to date by: the sync (each doc it writes, `withOwners`), the
// triggers erpOwnersOnClient (client moved) / erpOwnersOnUser (Odoo link or
// KAM changed) and the nightly full pass (`refreshOwners` without filters).

/** The mirror collections that carry owners; `more` = docs under the same id
 *  that need the same owners (the Sales Report rows, read as a list). */
const OWNED = [
  { collection: 'erp_sale_orders', more: ['erp_sale_report'] },
  { collection: 'erp_deliveries', more: [] },
  { collection: 'erp_invoices', more: [] },
  { collection: 'erp_payments', more: [] },
  { collection: 'erp_receivables', more: [] },
];

/** clients [{id, assignedTo}], users [{id, odooUserId, kamId}] → lookup maps. */
function ownerContext({ clients = [], users = [] } = {}) {
  const clientOwner = new Map();
  for (const c of clients) if (c.assignedTo) clientOwner.set(String(c.id), String(c.assignedTo));
  const odooUser = new Map();
  const kamOf = new Map();
  for (const u of users) {
    if (Number.isInteger(u.odooUserId)) odooUser.set(u.odooUserId, String(u.id));
    if (u.kamId) kamOf.set(String(u.id), String(u.kamId));
  }
  return { clientOwner, odooUser, kamOf };
}

/** {ownerIds, teamIds} of one doc (fields clientId, salespersonId). Pure. */
function ownersOf(doc, ctx) {
  const owners = new Set();
  const clientOwner = doc && doc.clientId ? ctx.clientOwner.get(String(doc.clientId)) : null;
  if (clientOwner) owners.add(clientOwner);
  const seller = doc && Number.isInteger(doc.salespersonId) ? ctx.odooUser.get(doc.salespersonId) : null;
  if (seller) owners.add(seller);
  const team = new Set(owners);
  for (const o of owners) {
    const kam = ctx.kamOf.get(o);
    if (kam) team.add(kam);
  }
  return { ownerIds: [...owners].sort(), teamIds: [...team].sort() };
}

const sameList = (a, b) => Array.isArray(a) && a.length === b.length && a.every((v, i) => v === b[i]);

/** Whether a stored doc's owners differ from [want]. */
const ownersDiffer = (stored, want) => !sameList(stored?.ownerIds, want.ownerIds) || !sameList(stored?.teamIds, want.teamIds);

/**
 * Wraps a sync spec so every doc it writes (and its `more` docs) carries its
 * owners. [getCtx] = async () => ownerContext (cached by the caller).
 */
function withOwners(spec, getCtx) {
  return {
    ...spec,
    read: async (odoo, opts) => {
      const r = await spec.read(odoo, opts);
      return { ...r, extra: { ...(r.extra || {}), owners: await getCtx() } };
    },
    toDocs: (row, extra) => {
      const out = spec.toDocs(row, extra);
      if (!out || !extra || !extra.owners) return out;
      const o = ownersOf(out.doc, extra.owners);
      const more = out.more
        ? Object.fromEntries(Object.entries(out.more).map(([col, data]) => [col, { ...data, ...o }]))
        : out.more;
      return { ...out, doc: { ...out.doc, ...o }, ...(more ? { more } : {}) };
    },
  };
}

/** Owner updates for [docs] ({id, data}) of one OWNED entry: only changed ones. Pure. */
function ownerChanges(docs, ctx) {
  const out = [];
  for (const { id, data } of docs) {
    const want = ownersOf(data, ctx);
    if (ownersDiffer(data, want)) out.push({ id, data: want });
  }
  return out;
}

const chunks = (list, n) => {
  const out = [];
  for (let i = 0; i < list.length; i += n) out.push(list.slice(i, i + n));
  return out;
};

/**
 * Recomputes owners in Firestore ([db] = admin.firestore()). Without filters:
 * every doc (nightly, ~33k reads). With filters: only docs of those clients,
 * Odoo salespeople, or currently owned by those uids (their KAM changed).
 * Returns {collection: changed count}.
 */
async function refreshOwners(db, ctx, { clientIds = [], odooUserIds = [], uids = [] } = {}) {
  const all = !clientIds.length && !odooUserIds.length && !uids.length;
  const fields = ['clientId', 'salespersonId', 'ownerIds', 'teamIds'];
  const result = {};
  for (const { collection, more } of OWNED) {
    const col = db.collection(collection);
    const found = new Map();
    const add = (snap) => { for (const d of snap.docs) found.set(d.id, d.data()); };
    if (all) {
      add(await col.select(...fields).get());
    } else {
      for (const part of chunks(clientIds, 30)) add(await col.where('clientId', 'in', part).select(...fields).get());
      for (const part of chunks(odooUserIds, 30)) add(await col.where('salespersonId', 'in', part).select(...fields).get());
      for (const uid of uids) add(await col.where('ownerIds', 'array-contains', uid).select(...fields).get());
    }
    const changes = ownerChanges([...found].map(([id, data]) => ({ id, data })), ctx);
    for (const part of chunks(changes, 200)) {
      const batch = db.batch();
      for (const { id, data } of part) {
        batch.set(col.doc(id), data, { merge: true });
        for (const m of more) batch.set(db.collection(m).doc(id), data, { merge: true });
      }
      await batch.commit();
    }
    result[collection] = changes.length;
  }
  return result;
}

/** Reads clients + users and builds the context ([db] = admin.firestore()). */
async function loadOwnerContext(db) {
  const [clients, users] = await Promise.all([
    db.collection('clients').select('assignedTo').get(),
    db.collection('users').select('odooUserId', 'kamId').get(),
  ]);
  return ownerContext({
    clients: clients.docs.map((d) => ({ id: d.id, assignedTo: d.get('assignedTo') || null })),
    users: users.docs.map((d) => ({ id: d.id, odooUserId: d.get('odooUserId') ?? null, kamId: d.get('kamId') || null })),
  });
}

module.exports = { OWNED, ownerContext, ownersOf, ownersDiffer, withOwners, ownerChanges, refreshOwners, loadOwnerContext };
