// Odoo → Firestore mirror (ERP plan step 4, 2026-12-13). READ-ONLY on Odoo.
//
// A model is synced by a spec:
//   { id, collection, sensitiveCollection?, detailCollection?, mode: 'full' | 'cursor',
//     read(odoo, { since }) -> { rows, extra },   // Odoo reads (all in ./odoo.js calls)
//     toDocs(row, extra) -> { id, doc, sensitive?, detail? } | null,
//     sweep?(odoo) -> ids }                       // cursor mode: ids still in Odoo
//
// 'full': every run reads everything and writes only docs whose content
//   changed (a fingerprint per id kept in the state doc); ids that are no
//   longer read get `gone: true`. For small models (products, ~900).
// 'cursor': reads rows with write_date > cursor and writes them all; a
//   sweep (nightly) marks ids Odoo no longer has as gone. For big models
//   (orders, invoices — step 5).
// Nothing is ever deleted. Every doc gets `syncedAt` and `gone`.
// `detail` (e.g. an order's lines) goes to detailCollection under the same
// id, so lists read small header docs and a record page reads its detail.
// `more` ({collection: data}) writes further docs under the same id (e.g. the
// compact line rows of the Sales analysis report, erp_sale_report).
// Cursor mode: `since` = the newest write_date seen; specs read rows with
// write_date >= since (the same second again is harmless).
// `version` (number): raise it when the saved doc shape changes — the next
// run then reads and writes everything once (cursor and fingerprints ignored).
//
// Storage goes through a small `store` interface (Firestore in index.js,
// a fake in engine.test.js):
//   getState(specId) / setState(specId, state)
//   write(collection, [{ id, data }])            // merge writes, batched
//   lock(specId, ms) -> bool / unlock(specId)

const crypto = require('crypto');

const fingerprint = (doc) => crypto.createHash('sha1').update(stableJson(doc)).digest('base64').slice(0, 16);

/** JSON with sorted keys, so the same content always gives the same text. */
function stableJson(v) {
  if (Array.isArray(v)) return `[${v.map(stableJson).join(',')}]`;
  if (v && typeof v === 'object') {
    return `{${Object.keys(v).sort().map((k) => `${JSON.stringify(k)}:${stableJson(v[k])}`).join(',')}}`;
  }
  return JSON.stringify(v === undefined ? null : v);
}

/** Odoo datetime "2026-12-13 09:16:05" (UTC) of the newest row, or the old cursor. */
function newestWriteDate(rows, cursor) {
  let max = cursor || '';
  for (const r of rows) if (typeof r.write_date === 'string' && r.write_date > max) max = r.write_date;
  return max || null;
}

async function syncModel({ odoo, store, spec, now = Date.now(), sweep = false, lockMs = 10 * 60 * 1000 }) {
  if (!(await store.lock(spec.id, lockMs))) return { skipped: 'running' };
  try {
    const state = (await store.getState(spec.id)) || {};
    const version = spec.version || 0;
    const reshaped = (state.version || 0) !== version;
    const since = spec.mode === 'cursor' && !reshaped ? state.cursor || null : null;
    const { rows, extra } = await spec.read(odoo, { since });
    const main = [];
    const secret = [];
    const details = [];
    const more = {};
    const seen = new Set();
    const hashes = spec.mode === 'full' ? {} : null;
    let changed = 0;
    for (const row of rows) {
      const out = spec.toDocs(row, extra);
      if (!out) continue;
      const id = String(out.id);
      seen.add(id);
      const doc = { ...out.doc, gone: false };
      if (hashes) {
        const h = fingerprint({ doc, sensitive: out.sensitive || null, detail: out.detail || null, more: out.more || null });
        hashes[id] = h;
        if (!reshaped && state.hashes?.[id] === h) continue;
      }
      changed++;
      main.push({ id, data: { ...doc, syncedAt: now } });
      if (out.sensitive && spec.sensitiveCollection) secret.push({ id, data: { ...out.sensitive, syncedAt: now } });
      if (out.detail && spec.detailCollection) details.push({ id, data: { ...out.detail, syncedAt: now } });
      for (const [col, data] of Object.entries(out.more || {})) (more[col] ||= []).push({ id, data: { ...data, syncedAt: now } });
    }

    let goneIds = [];
    if (spec.mode === 'full') {
      goneIds = Object.keys(state.hashes || {}).filter((id) => !seen.has(id));
    } else if (sweep && spec.sweep) {
      const alive = new Set((await spec.sweep(odoo)).map(String));
      goneIds = (state.known || []).filter((id) => !alive.has(id));
    }
    const gone = goneIds.map((id) => ({ id, data: { gone: true, syncedAt: now } }));

    await store.write(spec.collection, [...main, ...gone]);
    if (secret.length) await store.write(spec.sensitiveCollection, secret);
    if (details.length) await store.write(spec.detailCollection, details);
    for (const [col, items] of Object.entries(more)) await store.write(col, items);
    if (spec.afterWrite) await spec.afterWrite(store, extra, now);

    const next = {
      at: now,
      read: rows.length,
      written: changed,
      gone: gone.length,
      version,
    };
    if (hashes) next.hashes = hashes;
    if (spec.mode === 'cursor') {
      // extra.newest: the newest write_date of child rows (order lines, moves).
      const base = [state.cursor, extra?.newest].filter(Boolean).sort().pop() || null;
      next.cursor = newestWriteDate(rows, base);
      const known = new Set(state.known || []);
      for (const id of seen) known.add(id);
      for (const id of goneIds) known.delete(id);
      next.known = [...known];
    }
    await store.setState(spec.id, next);
    return { read: rows.length, written: changed, gone: gone.length };
  } finally {
    await store.unlock(spec.id);
  }
}

module.exports = { syncModel, fingerprint, stableJson, newestWriteDate };
