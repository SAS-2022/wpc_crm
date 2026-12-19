// Change log of every transaction (2026-12-19, user: "in Odoo every change
// in sales, purchase, client is logged and we need the same here … if we use
// a bot user we need to see the changes happening in the app").
//
// Odoo logs a bot user's writes under the bot, so WPC keeps its own log of
// WHO did WHAT: one entry per command / client write, in a `log`
// subcollection of the record it touched (read rules = the record's, by
// get() of the parent):
//
//   erp_test_sale_orders/{id}/log, erp_test_purchase_orders/{id}/log,
//   erp_test_vendor_bills/{id}/log, erp_test_receipts/{id}/log,
//   erp_test_vendors/{id}/log, clients/{id}/log
//
// Entry {at (server time), byId, byName, action, kind (command kind), status
// done|conflict|failed, error, note, commandId, target 'test',
// changes [{f, line?, from, to}]} — values as short text, field keys `f`
// labelled by the app (change_log.dart). Changes come from the WPC copy of
// the record before and after (Odoo-like tracked fields only).
//
// This file: the pure parts, node tested in changeLog.test.js.

const MAX_TEXT = 200;
const MAX_CHANGES = 150;

/** A value as short text ('' = empty). */
function fmt(v) {
  if (v === null || v === undefined) return '';
  if (typeof v === 'boolean') return v ? 'yes' : 'no';
  if (typeof v === 'number') return Number.isInteger(v) ? String(v) : String(Math.round(v * 10000) / 10000);
  if (v && typeof v.toDate === 'function') return v.toDate().toISOString();
  if (Array.isArray(v)) return v.map(fmt).filter((x) => x !== '').join(', ').slice(0, MAX_TEXT);
  if (typeof v === 'object') return JSON.stringify(v).slice(0, MAX_TEXT);
  const s = String(v).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
  return s.length > MAX_TEXT ? `${s.slice(0, MAX_TEXT - 1)}…` : s;
}

/** Value at a dotted path ('bank.account'). */
function at(o, path) {
  let x = o;
  for (const p of path.split('.')) {
    if (x === null || x === undefined || typeof x !== 'object') return undefined;
    x = x[p];
  }
  return x;
}

// Tracked fields per record kind (like Odoo's tracking=True fields).
const SPECS = {
  sale: {
    fields: ['name', 'state', 'customer', 'customerRef', 'validity', 'salesperson', 'company', 'templateName',
      'terms', 'total', 'invoiceStatus', 'deliveryStatus'],
    line: ['qty', 'priceUnit', 'discount', 'description', 'delivered', 'invoiced'],
  },
  purchase: {
    fields: ['name', 'state', 'vendor', 'vendorRef', 'planned', 'company', 'deliverTo', 'currency', 'paymentTerm',
      'terms', 'total', 'receiptStatus', 'invoiceStatus', 'fileCount'],
    line: ['qty', 'priceUnit', 'discount', 'description', 'received', 'billed', 'planned'],
  },
  bill: {
    fields: ['name', 'state', 'paymentState', 'vendor', 'ref', 'day', 'due', 'company', 'currency', 'paymentTerm',
      'reversedName', 'reversedOf', 'total', 'residual', 'fileCount'],
    line: ['qty', 'priceUnit', 'discount', 'description'],
  },
  receipt: {
    fields: ['name', 'state', 'scheduled', 'doneAt', 'qty', 'returnReason', 'returnNote'],
    line: ['demand', 'done', 'returned', 'state'],
    lineKey: 'moves',
  },
  // Landed costs and vendor payments (2026-12-19). A landed cost's lines are
  // in its own doc (no lines collection).
  landed: {
    fields: ['name', 'state', 'day', 'description', 'amount', 'receiptNames', 'poNames', 'billName'],
    line: ['amount', 'split'],
  },
  payment: {
    fields: ['name', 'state', 'amount', 'day', 'journal', 'memo', 'billNames'],
  },
  vendor: {
    fields: ['name', 'isCompany', 'vat', 'cr', 'phone', 'mobile', 'email', 'street', 'city', 'country', 'currency',
      'notes', 'active', 'bank.account', 'bank.holder', 'bank.bankName', 'bank.bic',
      'paymentTerms.1.name', 'paymentTerms.4.name'],
  },
};

/** Label of a line: product, else its text. */
function lineLabel(l) {
  return fmt(l.product || l.name || l.text || l.description || (l.id !== undefined ? `#${l.id}` : ''));
}

/** A line in a few words: "4 × 260 −10%" (quantity, price, discount). */
function lineSummary(l) {
  const q = fmt(l.qty ?? l.demand);
  const p = fmt(l.priceUnit);
  const d = Number(l.discount) ? ` −${fmt(l.discount)}%` : '';
  return [q, p].filter((x) => x !== '').join(' × ') + d;
}

/**
 * Field changes between two versions of a record, its lines too
 * ([beforeLines] / [afterLines], keyed by `id`): added {f: 'lineAdded',
 * line, to}, removed {f: 'lineRemoved', line, from}, changed {f, line, from,
 * to}. [before] null = created: nothing (2026-12-19, user: "creation is
 * mentioned, no need to put all these details"; only what changes later).
 * Amounts that follow from others (untaxed, tax, line subtotals) aren't
 * tracked; the total is.
 */
function diffRecord(spec, before, after, beforeLines = [], afterLines = []) {
  const out = [];
  if (!before) return out;
  for (const f of spec.fields || []) {
    const a = fmt(before ? at(before, f) : undefined);
    const b = fmt(after ? at(after, f) : undefined);
    if (a !== b) out.push({ f, from: a, to: b });
  }
  if (spec.line) {
    const old = new Map((beforeLines || []).filter((l) => l && l.id !== undefined).map((l) => [l.id, l]));
    const now = new Map((afterLines || []).filter((l) => l && l.id !== undefined).map((l) => [l.id, l]));
    const summary = lineSummary;
    for (const [id, l] of now) {
      const o = old.get(id);
      if (!o) { out.push({ f: 'lineAdded', line: lineLabel(l), from: '', to: summary(l) || lineLabel(l) }); continue; }
      for (const k of spec.line) {
        const a = fmt(o[k]);
        const b = fmt(l[k]);
        if (a !== b) out.push({ f: `line.${k}`, line: lineLabel(l), from: a, to: b });
      }
    }
    for (const [id, o] of old) if (!now.has(id)) out.push({ f: 'lineRemoved', line: lineLabel(o), from: summary(o) || lineLabel(o), to: '' });
  }
  return out.slice(0, MAX_CHANGES);
}

// What a command did, as an action key the app words ("Confirmed", …).
const ACTIONS = {
  'quote.create': 'created', 'quote.update': 'edited', 'quote.confirm': 'confirmed',
  'quote.cancel': 'cancelled', 'quote.draft': 'draft',
  'po.create': 'created', 'po.update': 'edited', 'po.confirm': 'confirmed', 'po.cancel': 'cancelled', 'po.draft': 'draft',
  'minmax.apply': 'minmax',
  'receipt.validate': 'received', 'receipt.return': 'returned', 'receipt.photos': 'files',
  'vendor.create': 'created', 'vendor.update': 'edited',
  'bill.create': 'created', 'bill.update': 'edited', 'bill.post': 'posted', 'bill.draft': 'draft',
  'bill.cancel': 'cancelled', 'bill.files': 'files',
  'landed.create': 'created', 'landed.update': 'edited', 'landed.validate': 'validated', 'landed.cancel': 'cancelled',
  'payment.create': 'paid',
};

/** Where a record's WPC copy lives: {spec, doc, lines, lineKey}. */
const PLACES = {
  sale: { doc: 'erp_test_sale_orders', lines: 'erp_test_sale_lines' },
  purchase: { doc: 'erp_test_purchase_orders', lines: 'erp_test_purchase_lines' },
  bill: { doc: 'erp_test_vendor_bills', lines: 'erp_test_vendor_bill_lines' },
  receipt: { doc: 'erp_test_receipts', lines: 'erp_test_receipt_moves' },
  vendor: { doc: 'erp_test_vendors' },
  landed: { doc: 'erp_test_landed_costs', linesInDoc: true },
  payment: { doc: 'erp_test_vendor_payments' },
};

const num = (v) => (Number.isInteger(Number(v)) && v !== null && v !== '' && v !== undefined ? Number(v) : null);

/**
 * The records a command touches: [{type, id, main}] — known before it runs
 * from the command, after it from the result too (new records, a bill's or
 * receipt's purchase order, a return / backorder). [docs] = the main
 * record's WPC copy when read ({testOrderId, purchaseId}).
 */
function recordsOf(cmd, result = {}, main = null) {
  const r = result || {};
  const k = String(cmd.kind || '');
  const out = [];
  const add = (type, id, isMain = false) => {
    const n = num(id);
    if (n !== null && !out.some((x) => x.type === type && x.id === n)) out.push({ type, id: n, main: isMain });
  };
  if (k.startsWith('quote.')) add('sale', r.orderId ?? cmd.orderId, true);
  else if (k.startsWith('po.')) add('purchase', r.orderId ?? cmd.orderId, true);
  else if (k.startsWith('vendor.')) add('vendor', r.vendorId ?? cmd.partnerId, true);
  else if (k.startsWith('bill.')) {
    add('bill', r.billId ?? cmd.billId, true);
    add('purchase', cmd.orderId ?? (main && main.testOrderId));
  } else if (k.startsWith('landed.')) {
    add('landed', r.landedId ?? cmd.landedId, true);
    add('bill', cmd.billId ?? (main && main.billId));
  } else if (k.startsWith('payment.')) {
    add('payment', r.paymentId, true);
    for (const id of cmd.billIds || []) add('bill', id);
  } else if (k.startsWith('receipt.')) {
    add('receipt', r.pickingId ?? cmd.pickingId, true);
    add('receipt', r.returnId);
    add('receipt', r.backorderId);
    add('purchase', main && (main.testOrderId ?? main.purchaseId));
  }
  return out;
}

/** The note of an entry: what else came of it (return, backorder, PDF …). */
function noteOf(cmd, result = {}) {
  const r = result || {};
  const parts = [];
  if (r.backorderName) parts.push(`backorder ${r.backorderName}`);
  if (r.returnName) parts.push(`return ${r.returnName}`);
  if (cmd.kind === 'receipt.return' && cmd.reason) parts.push(`reason ${cmd.reason}${cmd.reasonNote ? `: ${cmd.reasonNote}` : ''}`);
  if (cmd.kind === 'receipt.validate' && r.backorderName === null && cmd.backorder === false) parts.push('no backorder');
  if (r.postError) parts.push(`not confirmed: ${r.postError}`);
  if (r.computeError) parts.push(`not computed: ${r.computeError}`);
  if (cmd.kind === 'payment.create' && !(cmd.billIds || []).length) parts.push('without a bill');
  if (Array.isArray(cmd.photos) && cmd.photos.length) parts.push(`${cmd.photos.length} file(s)`);
  if (cmd.kind === 'minmax.apply') parts.push(`updated ${r.updated || 0}, created ${r.created || 0}, failed ${r.failed || 0}`);
  return fmt(parts.join(' · '));
}

/** Min / max changes: one line per product {f: 'minmax', line, to}. */
function minmaxChanges(items = [], names = new Map()) {
  return (items || []).slice(0, MAX_CHANGES).map((it) => ({
    f: 'minmax', line: names.get(it.productId) || `#${it.productId}`, from: '', to: `min ${fmt(it.min)} · max ${fmt(it.max)}`,
  }));
}

// ---------------------------------------------------------------- clients

// Tracked client fields (by the `clientLogged` trigger). Ids → names are
// resolved by the caller ([names]: users / tags / location types / clients).
const CLIENT_FIELDS = ['name', 'legalName', 'aliases', 'clientType', 'companyId', 'vat', 'category', 'tagIds',
  'contactPerson', 'phone', 'mobile', 'email', 'address', 'street', 'city', 'state', 'country', 'notes',
  'googlePin', 'location', 'mainLocationType', 'mainLocationName', 'extraLocations', 'contacts', 'assignedTo',
  'hidden', 'status', 'statusRequest', 'parentId', 'visitorIds', 'receivable', 'payable', 'currency',
  'notDuplicates'];

function clientValue(c, f, names) {
  if (!c) return '';
  const name = (id) => (id ? names.get(id) || id : '');
  switch (f) {
    case 'category': // missing = B, as the app shows it
      return c.category || 'B';
    case 'location':
      return typeof c.lat === 'number' && typeof c.lng === 'number' ? `${c.lat.toFixed(6)}, ${c.lng.toFixed(6)}` : '';
    case 'assignedTo': case 'parentId': case 'mainLocationType':
      return fmt(name(c[f]));
    case 'tagIds': case 'visitorIds': case 'notDuplicates':
      return fmt((c[f] || []).map(name).sort());
    case 'extraLocations':
      return fmt((c.extraLocations || []).map((l) => [name(l.typeId), l.name].filter(Boolean).join(' · ') || 'location'));
    case 'contacts':
      return fmt((c.contacts || []).map((x) => [x.name, x.phone || x.mobile].filter(Boolean).join(' ')));
    case 'statusRequest':
      return c.statusRequest ? fmt(`${c.statusRequest.status || ''} ${c.statusRequest.note || ''}`) : '';
    default:
      return fmt(c[f]);
  }
}

/** Field changes of a client write (added = nothing, like records). */
function clientChanges(before, after, names = new Map()) {
  const out = [];
  if (!before) return out;
  for (const f of CLIENT_FIELDS) {
    const a = clientValue(before, f, names);
    const b = clientValue(after, f, names);
    if (a !== b) out.push({ f: `client.${f}`, from: a, to: b });
  }
  // Catalogs / stands handed over (givenLog grows).
  const oldIds = new Set(((before && before.givenLog) || []).map((e) => e.id));
  for (const e of ((after && after.givenLog) || [])) {
    if (!oldIds.has(e.id)) out.push({ f: 'client.given', line: fmt(e.item), from: '', to: fmt(e.qty) });
  }
  return out.slice(0, MAX_CHANGES);
}

/** The action of a client write. */
function clientAction(before, after) {
  if (!before) return after && after.source === 'import' ? 'imported' : 'created';
  const lastTransfer = (after.transfers || []).length > (before.transfers || []).length;
  if (lastTransfer) return 'transferred';
  if ((after.mergedFrom || []).length > (before.mergedFrom || []).length) return 'merged';
  if (after.importBatchId && after.importBatchId !== before.importBatchId) return 'imported';
  return 'edited';
}

/**
 * Who made a client write: the stamp (`changedBy` with a new `changedAt`),
 * else what the write itself names (transfer, status decision, catalog,
 * creator), else null (unknown / automatic).
 */
function clientActor(before, after) {
  const t = (v) => (v && typeof v.toMillis === 'function' ? v.toMillis() : v && v._seconds !== undefined ? v._seconds * 1000 + (v._nanoseconds || 0) / 1e6 : v);
  if (after.changedBy && (!before || t(after.changedAt) !== t(before.changedAt))) return after.changedBy;
  const last = (a) => (Array.isArray(a) && a.length ? a[a.length - 1] : null);
  if ((after.transfers || []).length > ((before && before.transfers) || []).length) return last(after.transfers).byId || null;
  if ((after.statusLog || []).length > ((before && before.statusLog) || []).length) return last(after.statusLog).decidedBy || null;
  if ((after.givenLog || []).length > ((before && before.givenLog) || []).length) return last(after.givenLog).byId || null;
  if (after.statusRequest && (!before || !before.statusRequest)) return after.statusRequest.byId || null;
  if ((after.mergedFrom || []).length > ((before && before.mergedFrom) || []).length) return last(after.mergedFrom).byId || null;
  if (!before) return after.createdBy || null;
  return null;
}

/** Changes of a client sent to Odoo: one line per Odoo field. */
function odooSentChanges(sent = [], vals = {}) {
  return (sent || []).slice(0, MAX_CHANGES).map((f) => ({ f: `odoo.${f}`, from: '', to: fmt(Array.isArray(vals[f]) ? vals[f][1] ?? vals[f][0] : vals[f]) }));
}

module.exports = {
  fmt, diffRecord, SPECS, PLACES, ACTIONS, recordsOf, noteOf, minmaxChanges,
  CLIENT_FIELDS, clientChanges, clientAction, clientActor, odooSentChanges, MAX_CHANGES,
};
