// Accounting mirror (ERP plan step 6, 2026-12-14). READ-ONLY on Odoo.
//   account.move out_invoice / out_refund (+ product lines) → erp_invoices/{id} + erp_invoice_lines/{id} {lines}
//   account.payment (customer)                              → erp_payments/{id}
//   open posted receivable journal items                    → erp_receivables/{id}   (full mode: paid ones become gone)
// Companies 1 and 4 only. Customers tied to CRM clients through `links` like sales.js.

const { ALLOWED_COMPANY_IDS } = require('../odoo');
const {
  CTX, m2oId, m2oName, str, num, round2, chunks, productName, readPartners, readProducts, readWithChildren, groupBy,
  saudiDay, searchText, customerOf,
} = require('./sales');

const COMPANY = ['company_id', 'in', ALLOWED_COMPANY_IDS];
const INVOICE_TYPES = ['out_invoice', 'out_refund'];

const INVOICE_FIELDS = [
  'name', 'move_type', 'state', 'invoice_date', 'invoice_date_due', 'date', 'partner_id', 'commercial_partner_id',
  'invoice_user_id', 'team_id', 'amount_untaxed', 'amount_tax', 'amount_total', 'amount_residual', 'payment_state',
  'invoice_origin', 'ref', 'company_id', 'currency_id', 'write_date', 'invoice_payment_term_id', 'journal_id',
  'reversed_entry_id', 'access_token', 'invoice_pdf_report_id',
];
const INVOICE_LINE_FIELDS = [
  'move_id', 'product_id', 'name', 'quantity', 'price_unit', 'discount', 'price_subtotal', 'price_total',
  'product_uom_id', 'sequence', 'write_date',
];
const PAYMENT_FIELDS = [
  'name', 'date', 'amount', 'partner_id', 'payment_type', 'state', 'journal_id', 'payment_method_line_id', 'memo',
  'company_id', 'currency_id', 'is_reconciled', 'is_matched', 'reconciled_invoice_ids', 'write_date',
];
const RECEIVABLE_FIELDS = [
  'move_id', 'move_name', 'move_type', 'date', 'date_maturity', 'partner_id', 'amount_residual', 'debit', 'credit',
  'ref', 'name', 'journal_id', 'company_id',
];
const RECEIVABLE_DOMAIN = [
  COMPANY, ['account_id.account_type', '=', 'asset_receivable'], ['parent_state', '=', 'posted'],
  ['reconciled', '=', false], ['amount_residual', '!=', 0],
];

/** CRM client of a move: its partner linked, else the commercial partner. */
function clientOfMove(partnerId, commercialId, links) {
  return (links && (links.get(partnerId) || links.get(commercialId))) || null;
}

// --- Invoices / credit notes -------------------------------------------------

async function readInvoices(odoo, { since, ids, links } = {}) {
  const { rows, children, newest } = await readWithChildren(odoo, {
    model: 'account.move', fields: INVOICE_FIELDS, domain: [COMPANY, ['move_type', 'in', INVOICE_TYPES]], since, ids,
    childModel: 'account.move.line', childFields: INVOICE_LINE_FIELDS, parentField: 'move_id',
    childDomain: [['display_type', '=', 'product'], ['move_id.move_type', 'in', INVOICE_TYPES]],
  });
  const products = children.length ? await readProducts(odoo, children.map((l) => m2oId(l.product_id))) : new Map();
  return { rows, extra: { lines: groupBy(children, 'move_id'), products, links: links || new Map(), newest } };
}

/** One customer invoice / credit note → header + lines. Pure (tested). */
function toInvoiceDocs(m, { lines = new Map(), products = new Map(), links = new Map() } = {}) {
  if (!m || !m.id) return null;
  const shaped = [...(lines.get(m.id) || [])].sort((a, b) => num(a.sequence) - num(b.sequence) || a.id - b.id).map((l) => {
    const info = products.get(m2oId(l.product_id)) || {};
    return {
      id: l.id,
      productId: m2oId(l.product_id),
      product: productName(l.product_id),
      ref: str(info.default_code),
      decorCode: str(info.x_studio_internal_reference),
      color: m2oName(info.x_studio_color_1),
      description: str(l.name),
      qty: num(l.quantity),
      priceUnit: num(l.price_unit),
      discount: num(l.discount),
      subtotal: num(l.price_subtotal),
      total: num(l.price_total),
      uom: m2oName(l.product_uom_id),
    };
  });
  const partnerId = m2oId(m.partner_id);
  const customerId = m2oId(m.commercial_partner_id) || partnerId;
  const day = str(m.invoice_date) || str(m.date);
  return {
    id: m.id,
    doc: {
      id: m.id,
      name: str(m.name),
      refund: m.move_type === 'out_refund',
      state: str(m.state),
      paymentState: str(m.payment_state),
      day: day || null,
      month: day.slice(0, 7),
      due: str(m.invoice_date_due) || null,
      contact: m2oName(m.partner_id),
      partnerId,
      customer: m2oName(m.commercial_partner_id) || m2oName(m.partner_id),
      customerId,
      clientId: clientOfMove(partnerId, customerId, links),
      salesperson: m2oName(m.invoice_user_id),
      salespersonId: m2oId(m.invoice_user_id),
      team: m2oName(m.team_id),
      untaxed: num(m.amount_untaxed),
      tax: num(m.amount_tax),
      total: num(m.amount_total),
      residual: num(m.amount_residual),
      origin: str(m.invoice_origin),
      ref: str(m.ref),
      company: m2oName(m.company_id),
      companyId: m2oId(m.company_id),
      currency: m2oName(m.currency_id) || 'SAR',
      paymentTerm: m2oName(m.invoice_payment_term_id),
      journal: m2oName(m.journal_id),
      reversedOf: m2oName(m.reversed_entry_id),
      // PDF (2026-12-19): Odoo's saved copy (printed / sent from Odoo) or its portal link.
      hasPdf: !!str(m.access_token) || !!m.invoice_pdf_report_id,
      pdfSaved: !!m.invoice_pdf_report_id,
      lineCount: shaped.length,
      products: searchText(shaped.flatMap((l) => [l.ref, l.decorCode, l.product])),
      writeDate: str(m.write_date) || null,
    },
    detail: { lines: shaped },
  };
}

const invoicesSpec = {
  id: 'invoices',
  collection: 'erp_invoices',
  detailCollection: 'erp_invoice_lines',
  mode: 'cursor',
  // 1 (2026-12-19): pdfSaved / hasPdf from Odoo's saved invoice PDF.
  version: 1,
  read: (odoo, opts) => readInvoices(odoo, opts),
  toDocs: toInvoiceDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'accounting', data: { invoicesAt: now } }]),
  sweep: async (odoo) => (await odoo.searchReadAll('account.move', [COMPANY, ['move_type', 'in', INVOICE_TYPES]], ['id'], { context: CTX })).map((r) => r.id),
};

// --- Customer payments ---------------------------------------------------------

async function readPayments(odoo, { since, links } = {}) {
  const { rows } = await readWithChildren(odoo, {
    model: 'account.payment', fields: PAYMENT_FIELDS, domain: [COMPANY, ['partner_type', '=', 'customer']], since,
  });
  const partners = rows.length ? await readPartners(odoo, rows.map((r) => m2oId(r.partner_id))) : new Map();
  const invoiceIds = [...new Set(rows.flatMap((r) => r.reconciled_invoice_ids || []))];
  const invoiceNames = new Map();
  for (const part of chunks(invoiceIds, 1000)) {
    // By domain, not by id: a payment can be matched to an invoice of the old company 2, which must never be read.
    for (const m of await odoo.searchReadAll('account.move', [['id', 'in', part], COMPANY], ['name'], { context: CTX })) invoiceNames.set(m.id, str(m.name));
  }
  return { rows, extra: { partners, invoiceNames, links: links || new Map() } };
}

/** One customer payment. Pure (tested). */
function toPaymentDocs(p, { partners = new Map(), invoiceNames = new Map(), links = new Map() } = {}) {
  if (!p || !p.id) return null;
  const partnerId = m2oId(p.partner_id);
  const day = str(p.date);
  return {
    id: p.id,
    doc: {
      id: p.id,
      name: str(p.name),
      day: day || null,
      month: day.slice(0, 7),
      amount: num(p.amount),
      inbound: p.payment_type !== 'outbound',
      state: str(p.state),
      journal: m2oName(p.journal_id),
      method: m2oName(p.payment_method_line_id),
      memo: str(p.memo),
      contact: m2oName(p.partner_id),
      partnerId,
      ...customerOf(partnerId, { partners, links }),
      company: m2oName(p.company_id),
      companyId: m2oId(p.company_id),
      currency: m2oName(p.currency_id) || 'SAR',
      matched: p.is_matched === true,
      reconciled: p.is_reconciled === true,
      invoices: (p.reconciled_invoice_ids || []).filter((id) => invoiceNames.has(id)).map((id) => ({ id, name: invoiceNames.get(id) })),
      invoiceIds: (p.reconciled_invoice_ids || []).filter((id) => invoiceNames.has(id)),
      writeDate: str(p.write_date) || null,
    },
  };
}

const paymentsSpec = {
  id: 'payments',
  collection: 'erp_payments',
  mode: 'cursor',
  read: (odoo, opts) => readPayments(odoo, opts),
  toDocs: toPaymentDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'accounting', data: { paymentsAt: now } }]),
  sweep: async (odoo) => (await odoo.searchReadAll('account.payment', [COMPANY, ['partner_type', '=', 'customer']], ['id'], { context: CTX })).map((r) => r.id),
};

// --- Open receivable items (aging) ----------------------------------------------

async function readReceivables(odoo, { links } = {}) {
  const rows = await odoo.searchReadAll('account.move.line', RECEIVABLE_DOMAIN, RECEIVABLE_FIELDS, { context: CTX });
  const partners = rows.length ? await readPartners(odoo, rows.map((r) => m2oId(r.partner_id))) : new Map();
  const moves = new Map();
  for (const part of chunks([...new Set(rows.map((r) => m2oId(r.move_id)).filter(Boolean))], 1000)) {
    for (const m of await odoo.call('account.move', 'read', [part, ['invoice_user_id', 'invoice_origin']], { context: CTX })) moves.set(m.id, m);
  }
  return { rows, extra: { partners, moves, links: links || new Map() } };
}

/** One open receivable item. Pure (tested). */
function toReceivableDocs(l, { partners = new Map(), moves = new Map(), links = new Map() } = {}) {
  if (!l || !l.id) return null;
  const partnerId = m2oId(l.partner_id);
  const move = moves.get(m2oId(l.move_id)) || {};
  return {
    id: l.id,
    doc: {
      id: l.id,
      moveId: m2oId(l.move_id),
      entry: str(l.move_name) || m2oName(l.move_id),
      type: str(l.move_type),
      day: str(l.date) || null,
      due: str(l.date_maturity) || str(l.date) || null,
      label: str(l.name),
      ref: str(l.ref),
      origin: str(move.invoice_origin),
      journal: m2oName(l.journal_id),
      residual: round2(num(l.amount_residual)),
      amount: round2(num(l.debit) - num(l.credit)),
      contact: m2oName(l.partner_id),
      partnerId,
      ...(partnerId ? customerOf(partnerId, { partners, links }) : { customerId: null, customer: '', clientId: null }),
      salesperson: m2oName(move.invoice_user_id),
      salespersonId: m2oId(move.invoice_user_id),
      company: m2oName(l.company_id),
      companyId: m2oId(l.company_id),
    },
  };
}

const receivablesSpec = {
  id: 'receivables',
  collection: 'erp_receivables',
  mode: 'full',
  read: (odoo, opts) => readReceivables(odoo, opts),
  toDocs: toReceivableDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'accounting', data: { receivablesAt: now } }]),
};

module.exports = {
  invoicesSpec, paymentsSpec, receivablesSpec, readInvoices, toInvoiceDocs, toPaymentDocs, toReceivableDocs, saudiDay,
  INVOICE_FIELDS, INVOICE_LINE_FIELDS, // shared with purchase.js
};
