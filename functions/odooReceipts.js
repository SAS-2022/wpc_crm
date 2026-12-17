// Receiving goods from WPC (2026-12-17, user: warehouse supervisors receive,
// on phones and web, asked each time about a backorder). Same queue as the
// quotations / RFQs: the app writes `odoo_commands/{id}` and
// `odooCommandCreated` (index.js) runs it on the Odoo TEST database only.
//
//   receipt.validate { pickingId, baseWriteDate, lines: [{ moveId, qty }], backorder }
//   receipt.return   { pickingId, lines: [{ moveId, qty }], reason, reasonNote }
//     (user 2026-12-17: warehouse supervisors return, a reason is required,
//     the received quantity always goes down = `to_refund`; the return is
//     made with Odoo's return wizard and validated at once)
//
// Odoo 18: each stock.move gets `quantity` (received) + `picked`, then
// stock.picking button_validate with `skip_backorder` (no wizard) and, when
// the rest is NOT to come, `picking_ids_not_to_backorder` = [picking].
//
// This file: the pure parts, node tested in odooReceipts.test.js.

const RECEIPT_KIND = 'receipt.validate';
const OPEN_STATES = ['confirmed', 'waiting', 'assigned'];
const MAX_QTY = 10000000;

/** Whether the person may receive: developer, or Stock "all" + the
 *  "Receive goods" switch. */
function mayReceive({ developer = false, access = {} } = {}) {
  if (developer) return true;
  return access.stock === 'all' && access.receives === true;
}

/**
 * Checks the typed quantities against the receipt's moves ([moves] =
 * {id, demand}); returns {writes: [{id, quantity, picked}], short: bool,
 * over: bool}. Every move gets a write (a move left out = 0 received).
 */
function receiveWrites(lines, moves) {
  if (!Array.isArray(lines) || !lines.length) throw new Error('Nothing to receive');
  const typed = new Map();
  for (const l of lines) {
    if (!l || !Number.isInteger(l.moveId)) throw new Error('Bad line');
    const q = l.qty;
    if (typeof q !== 'number' || !Number.isFinite(q) || q < 0 || q > MAX_QTY) throw new Error('Quantities must be 0 or more');
    if (!moves.some((m) => m.id === l.moveId)) throw new Error('A line is not on this receipt any more');
    typed.set(l.moveId, q);
  }
  const writes = moves.map((m) => {
    const q = typed.get(m.id) || 0;
    return { id: m.id, quantity: q, picked: q > 0 };
  });
  if (!writes.some((w) => w.quantity > 0)) throw new Error('Enter at least one received quantity');
  const short = moves.some((m) => (typed.get(m.id) || 0) < m.demand - 1e-9);
  const over = moves.some((m) => (typed.get(m.id) || 0) > m.demand + 1e-9);
  return { writes, short, over };
}

/** Context of button_validate: never Odoo's wizard; the rest of a short
 *  receipt comes later (backorder) or not at all. */
function validateContext(base, pickingId, backorder) {
  return { ...base, skip_backorder: true, picking_ids_not_to_backorder: backorder ? [] : [pickingId] };
}

const RETURN_KIND = 'receipt.return';
const RETURN_REASONS = {
  damaged: 'Damaged',
  wrongItem: 'Wrong item',
  extra: 'More than ordered',
  quality: 'Quality problem',
  other: 'Other',
};

/** What can still go back per received move: received − returned before. */
function returnable(moves, returnedBefore) {
  return moves.map((m) => ({ id: m.id, received: m.received, left: Math.max(0, m.received - (returnedBefore.get(m.id) || 0)) }));
}

/**
 * Checks a return against [moves] ({id, left}); returns the cleaned lines
 * [{moveId, qty}] (only qty > 0), the reason key and the note.
 */
function checkReturn({ lines, reason, reasonNote }, moves) {
  if (!Object.prototype.hasOwnProperty.call(RETURN_REASONS, reason)) throw new Error('Pick a reason for the return');
  const note = typeof reasonNote === 'string' ? reasonNote.trim().slice(0, 1000) : '';
  if (reason === 'other' && !note) throw new Error('Write why the goods go back');
  if (!Array.isArray(lines) || !lines.length) throw new Error('Nothing to return');
  const out = [];
  for (const l of lines) {
    if (!l || !Number.isInteger(l.moveId)) throw new Error('Bad line');
    const q = l.qty;
    if (typeof q !== 'number' || !Number.isFinite(q) || q < 0) throw new Error('Quantities must be 0 or more');
    if (q === 0) continue;
    const m = moves.find((x) => x.id === l.moveId);
    if (!m) throw new Error('A line is not on this receipt');
    if (q > m.left + 1e-9) throw new Error(`At most ${m.left} can go back on a line`);
    out.push({ moveId: l.moveId, qty: q });
  }
  if (!out.length) throw new Error('Enter at least one quantity to return');
  return { lines: out, reason, note };
}

/** Odoo note of the return picking (plain text; Odoo shows it as HTML). */
function returnNoteText(reason, note, byName) {
  return [`Return reason: ${RETURN_REASONS[reason] || reason}`, note, byName ? `Returned from WPC by ${byName}` : '']
    .filter(Boolean).join('\n');
}

module.exports = {
  RECEIPT_KIND, OPEN_STATES, mayReceive, receiveWrites, validateContext,
  RETURN_KIND, RETURN_REASONS, returnable, checkReturn, returnNoteText,
};
