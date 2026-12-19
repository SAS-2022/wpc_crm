// Purchasing mirror (ERP plan step 7, 2026-12-14). READ-ONLY on Odoo.
//   purchase.order (+ lines)                  → erp_purchase_orders/{id} + erp_purchase_lines/{id} {lines}
//   incoming stock.picking (+ moves)          → erp_receipts/{id} + erp_receipt_moves/{id} {moves}
//   account.move in_invoice / in_refund       → erp_vendor_bills/{id} + erp_vendor_bill_lines/{id} {lines}
//   stock.landed.cost (+ cost lines)          → erp_landed_costs/{id}   (full mode, ~180)
// Companies 1 and 4 only. Amounts in the document's currency AND in SAR
// (`…Sar`): 80 POs are in EUR, 12 in USD. Files attached in Odoo (customs /
// import documents, quotations) are listed by name only; the file is fetched
// when opened (callable odooAttachment).

const { ALLOWED_COMPANY_IDS } = require('../odoo');
const {
  CTX, m2oId, m2oName, str, num, round2, chunks, productName, readPartners, readProducts, readWithChildren, groupBy,
  saudiDay, searchText, customerOf, typeParts, toDeliveryDocs, PICKING_FIELDS, MOVE_FIELDS, changedIds,
} = require('./sales');
const { toInvoiceDocs, INVOICE_FIELDS, INVOICE_LINE_FIELDS } = require('./accounting');

const COMPANY = ['company_id', 'in', ALLOWED_COMPANY_IDS];
const BILL_TYPES = ['in_invoice', 'in_refund'];
const INCOMING = ['picking_type_code', '=', 'incoming'];

const PO_FIELDS = [
  'name', 'state', 'date_order', 'date_approve', 'date_planned', 'effective_date', 'partner_id', 'partner_ref', 'user_id',
  'origin', 'amount_untaxed', 'amount_tax', 'amount_total', 'amount_total_cc', 'currency_rate', 'currency_id',
  'invoice_status', 'receipt_status', 'company_id', 'picking_type_id', 'incoterm_id', 'invoice_ids', 'picking_ids',
  'access_token', 'write_date',
];
const PO_LINE_FIELDS = [
  'order_id', 'product_id', 'name', 'product_qty', 'qty_received', 'qty_invoiced', 'qty_to_invoice', 'price_unit',
  'discount', 'price_subtotal', 'price_total', 'product_uom', 'date_planned', 'sequence', 'display_type', 'write_date',
];
// Landed costs (2026-12-19): the bill's landed costs and its landed-cost lines.
const BILL_FIELDS = [...INVOICE_FIELDS, 'amount_untaxed_signed', 'amount_total_signed', 'amount_residual_signed', 'landed_costs_ids'];
const BILL_LINE_FIELDS = [...INVOICE_LINE_FIELDS, 'is_landed_costs_line'];
const LC_FIELDS = [
  'name', 'date', 'state', 'picking_ids', 'cost_lines', 'amount_total', 'vendor_bill_id', 'company_id', 'description',
  'target_model', 'x_studio_purchase_orders', 'x_studio_purchase_order', 'write_date',
];
const LC_LINE_FIELDS = ['cost_id', 'product_id', 'name', 'price_unit', 'split_method'];
const ATTACHMENT_FIELDS = ['res_id', 'name', 'mimetype', 'file_size', 'create_date'];

/** Attachments (name / type / size only) of records, grouped by record id. */
async function readAttachments(odoo, model, ids) {
  const out = new Map();
  for (const part of chunks([...new Set(ids)], 1000)) {
    if (!part.length) continue;
    const rows = await odoo.searchReadAll('ir.attachment', [['res_model', '=', model], ['res_id', 'in', part]], ATTACHMENT_FIELDS, { context: CTX });
    for (const a of rows) {
      if (!out.has(a.res_id)) out.set(a.res_id, []);
      out.get(a.res_id).push(a);
    }
  }
  return out;
}

const shapeAttachments = (list) => [...(list || [])]
  .sort((a, b) => a.id - b.id)
  .map((a) => ({ id: a.id, name: str(a.name), type: str(a.mimetype), size: num(a.file_size), at: str(a.create_date) || null }));

/** Ids of records that got a new attachment since the cursor (attachments don't touch write_date). */
async function attachedSince(odoo, model, since) {
  if (!since) return [];
  const rows = await odoo.searchReadAll('ir.attachment', [['res_model', '=', model], ['create_date', '>=', since]], ['res_id'], { context: CTX });
  return rows.map((r) => r.res_id).filter(Boolean);
}

/** Headers changed since the cursor (own write_date, a child's, or a new attachment) + their children. */
async function readChanged(odoo, { model, fields, domain, since, childModel, childFields, parentField, childDomain }) {
  const base = await readWithChildren(odoo, { model, fields, domain, since, childModel, childFields, parentField, childDomain });
  const extraIds = (await attachedSince(odoo, model, since)).filter((id) => !base.rows.some((r) => r.id === id));
  if (!extraIds.length) return base;
  const more = await readWithChildren(odoo, { model, fields, domain: [...domain, ['id', 'in', extraIds]], since: null, childModel, childFields, parentField, childDomain });
  return { rows: [...base.rows, ...more.rows], children: [...base.children, ...more.children], newest: base.newest };
}

/** Vendor of a partner: its commercial partner (name / id). */
function vendorOf(partnerId, partners) {
  const c = customerOf(partnerId, { partners, links: new Map() });
  return { vendorId: c.customerId, vendor: c.customer };
}

// --- Purchase orders -------------------------------------------------------------

/** [ids] = only those orders (RFQs written from WPC on the test database),
 *  [sections] = also their section / note lines. */
async function readPurchaseOrders(odoo, { since, ids, sections = false } = {}) {
  const query = {
    model: 'purchase.order', fields: PO_FIELDS, domain: [COMPANY], since,
    childModel: 'purchase.order.line', childFields: PO_LINE_FIELDS, parentField: 'order_id',
    childDomain: sections ? [] : [['display_type', '=', false]],
  };
  const { rows, children, newest } = ids ? await readWithChildren(odoo, { ...query, since: null, ids }) : await readChanged(odoo, query);
  const partners = rows.length ? await readPartners(odoo, rows.map((r) => m2oId(r.partner_id))) : new Map();
  const products = children.length ? await readProducts(odoo, children.map((l) => m2oId(l.product_id))) : new Map();
  const attachments = rows.length ? await readAttachments(odoo, 'purchase.order', rows.map((r) => r.id)) : new Map();
  return { rows, extra: { lines: groupBy(children, 'order_id'), partners, products, attachments, newest } };
}

/** One purchase.order → header + lines. Pure (tested). */
function toPurchaseOrderDocs(o, { lines = new Map(), partners = new Map(), products = new Map(), attachments = new Map() } = {}) {
  if (!o || !o.id) return null;
  const rate = num(o.currency_rate) > 0 ? num(o.currency_rate) : 1;
  const sar = (v) => round2(v / rate);
  const shaped = [...(lines.get(o.id) || [])].sort((a, b) => num(a.sequence) - num(b.sequence) || a.id - b.id).map((l) => {
    const info = products.get(m2oId(l.product_id)) || {};
    const kind = l.display_type === 'line_section' ? 'section' : l.display_type === 'line_note' ? 'note' : null;
    return {
      id: l.id,
      ...(kind ? { kind } : {}),
      productId: m2oId(l.product_id),
      product: productName(l.product_id),
      ref: str(info.default_code),
      decorCode: str(info.x_studio_internal_reference),
      color: m2oName(info.x_studio_color_1),
      description: str(l.name),
      qty: num(l.product_qty),
      received: num(l.qty_received),
      billed: num(l.qty_invoiced),
      toBill: num(l.qty_to_invoice),
      priceUnit: num(l.price_unit),
      discount: num(l.discount),
      subtotal: num(l.price_subtotal),
      total: num(l.price_total),
      uom: m2oName(l.product_uom),
      planned: str(l.date_planned) || null,
    };
  });
  const part = (l, q) => (l.qty > 0 ? l.subtotal * Math.max(0, Math.min(q, l.qty)) / l.qty : 0);
  const partnerId = m2oId(o.partner_id);
  const confirmed = str(o.state) === 'purchase' || str(o.state) === 'done';
  const [deliverTo] = typeParts(o.picking_type_id);
  const files = shapeAttachments(attachments.get(o.id));
  return {
    id: o.id,
    doc: {
      id: o.id,
      name: str(o.name),
      state: str(o.state),
      ordered: str(o.date_order) || null,
      approved: str(o.date_approve) || null,
      planned: str(o.date_planned) || null,
      arrived: str(o.effective_date) || null,
      day: saudiDay(o.date_approve || o.date_order),
      month: (saudiDay(o.date_approve || o.date_order) || '').slice(0, 7),
      contact: m2oName(o.partner_id),
      partnerId,
      ...vendorOf(partnerId, partners),
      vendorRef: str(o.partner_ref),
      buyer: m2oName(o.user_id),
      buyerId: m2oId(o.user_id),
      origin: str(o.origin),
      untaxed: num(o.amount_untaxed),
      tax: num(o.amount_tax),
      total: num(o.amount_total),
      currency: m2oName(o.currency_id) || 'SAR',
      rate,
      untaxedSar: sar(num(o.amount_untaxed)),
      totalSar: num(o.amount_total_cc) || sar(num(o.amount_total)),
      invoiceStatus: str(o.invoice_status),
      receiptStatus: str(o.receipt_status),
      company: m2oName(o.company_id),
      companyId: m2oId(o.company_id),
      deliverTo,
      incoterm: m2oName(o.incoterm_id),
      billIds: [...(o.invoice_ids || [])],
      receiptIds: [...(o.picking_ids || [])],
      lineCount: shaped.filter((l) => !l.kind).length,
      // Value (excl. VAT, SAR) still to receive / to bill — confirmed orders only.
      toReceiveSar: confirmed ? sar(shaped.reduce((s, l) => s + part(l, l.qty - l.received), 0)) : 0,
      toBillSar: confirmed ? sar(shaped.reduce((s, l) => s + (l.toBill > 0 ? part(l, l.toBill) : 0), 0)) : 0,
      hasPdf: !!str(o.access_token),
      files,
      fileCount: files.length,
      products: searchText(shaped.flatMap((l) => [l.ref, l.decorCode, l.product])),
      writeDate: str(o.write_date) || null,
    },
    detail: { lines: shaped },
  };
}

const purchaseOrdersSpec = {
  id: 'purchase_orders',
  collection: 'erp_purchase_orders',
  detailCollection: 'erp_purchase_lines',
  mode: 'cursor',
  read: (odoo, opts) => readPurchaseOrders(odoo, opts),
  toDocs: toPurchaseOrderDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'purchase', data: { ordersAt: now } }]),
  sweep: async (odoo) => (await odoo.searchReadAll('purchase.order', [COMPANY], ['id'], { context: CTX })).map((r) => r.id),
};

// --- Receipts ------------------------------------------------------------------------

/** [ids] = only those receipts (a test RFQ's, read when its page opens);
 *  [withReturns] = also returns to the vendor (outgoing, `return_id` set). */
async function readReceipts(odoo, { since, ids, withReturns = false } = {}) {
  const fields = [...PICKING_FIELDS.filter((f) => f !== 'sale_id' && f !== 'x_studio_google_pin'), 'purchase_id'];
  const { rows, children, newest } = await readWithChildren(odoo, {
    model: 'stock.picking',
    fields: withReturns ? [...fields, 'return_id', 'picking_type_code'] : fields,
    domain: withReturns ? ['|', INCOMING, ['return_id', '!=', false], COMPANY] : [INCOMING, COMPANY],
    since: ids ? null : since, ids,
    childModel: 'stock.move', childFields: MOVE_FIELDS, parentField: 'picking_id',
    childDomain: withReturns ? [] : [['picking_id.picking_type_code', '=', 'incoming']],
  });
  const partners = rows.length ? await readPartners(odoo, rows.map((r) => m2oId(r.partner_id))) : new Map();
  const products = children.length ? await readProducts(odoo, children.map((m) => m2oId(m.product_id))) : new Map();
  return { rows, extra: { moves: groupBy(children, 'picking_id'), partners, products, newest } };
}

/** One incoming stock.picking → header + moves (the delivery shape, vendor instead of customer). Pure (tested). */
function toReceiptDocs(p, extra = {}) {
  const out = toDeliveryDocs(p, { ...extra, links: new Map() });
  if (!out) return null;
  const { customer, customerId, clientId, saleId, saleName, pos, pin, ...rest } = out.doc;
  out.doc = { ...rest, vendor: customer, vendorId: customerId, purchaseId: m2oId(p.purchase_id), purchaseName: m2oName(p.purchase_id) };
  return out;
}

const receiptsSpec = {
  id: 'receipts',
  collection: 'erp_receipts',
  detailCollection: 'erp_receipt_moves',
  mode: 'cursor',
  read: (odoo, opts) => readReceipts(odoo, opts),
  toDocs: toReceiptDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'purchase', data: { receiptsAt: now } }]),
  sweep: async (odoo) => (await odoo.searchReadAll('stock.picking', [INCOMING, COMPANY], ['id'], { context: CTX })).map((r) => r.id),
};

// --- Vendor bills ----------------------------------------------------------------------

/** [ids] = only those bills (a test RFQ's, read when its page opens). */
async function readVendorBills(odoo, { since, ids } = {}) {
  const query = {
    model: 'account.move', fields: BILL_FIELDS, domain: [COMPANY, ['move_type', 'in', BILL_TYPES]], since,
    childModel: 'account.move.line', childFields: BILL_LINE_FIELDS, parentField: 'move_id',
    childDomain: [['display_type', '=', 'product'], ['move_id.move_type', 'in', BILL_TYPES]],
  };
  const { rows, children, newest } = ids ? await readWithChildren(odoo, { ...query, since: null, ids }) : await readChanged(odoo, query);
  const products = children.length ? await readProducts(odoo, children.map((l) => m2oId(l.product_id))) : new Map();
  const attachments = rows.length ? await readAttachments(odoo, 'account.move', rows.map((r) => r.id)) : new Map();
  return { rows, extra: { lines: groupBy(children, 'move_id'), products, attachments, newest } };
}

/** One vendor bill / refund → header + lines. Pure (tested). */
function toVendorBillDocs(m, { lines = new Map(), products = new Map(), attachments = new Map() } = {}) {
  const out = toInvoiceDocs(m, { lines, products, links: new Map() });
  if (!out) return null;
  const { customer, customerId, clientId, salesperson, salespersonId, team, ...rest } = out.doc;
  const files = shapeAttachments(attachments.get(m.id));
  out.doc = {
    ...rest,
    refund: m.move_type === 'in_refund',
    vendor: customer,
    vendorId: customerId,
    buyer: salesperson,
    buyerId: salespersonId,
    untaxedSar: round2(Math.abs(num(m.amount_untaxed_signed))),
    totalSar: round2(Math.abs(num(m.amount_total_signed))),
    residualSar: round2(Math.abs(num(m.amount_residual_signed))),
    files,
    fileCount: files.length,
    // Landed costs (2026-12-19): the landed-cost lines' amount (untaxed, bill
    // currency) and the landed costs made from it; amount > 0 and none made =
    // waiting for its landed cost.
    landedAmount: round2((lines.get(m.id) || []).filter((l) => l.is_landed_costs_line).reduce((s, l) => s + num(l.price_subtotal), 0)),
    landedCostIds: (m.landed_costs_ids || []).filter(Number.isInteger),
  };
  return out;
}

const vendorBillsSpec = {
  id: 'vendor_bills',
  collection: 'erp_vendor_bills',
  version: 1, // 1: landedAmount, landedCostIds (2026-12-19)
  detailCollection: 'erp_vendor_bill_lines',
  mode: 'cursor',
  read: (odoo, opts) => readVendorBills(odoo, opts),
  toDocs: toVendorBillDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'purchase', data: { billsAt: now } }]),
  sweep: async (odoo) => (await odoo.searchReadAll('account.move', [COMPANY, ['move_type', 'in', BILL_TYPES]], ['id'], { context: CTX })).map((r) => r.id),
};

// --- Landed costs --------------------------------------------------------------------------

async function readLandedCosts(odoo) {
  const rows = await odoo.searchReadAll('stock.landed.cost', [COMPANY], LC_FIELDS, { context: CTX });
  const lines = [];
  for (const part of chunks(rows.map((r) => r.id), 1000)) {
    lines.push(...await odoo.searchReadAll('stock.landed.cost.lines', [['cost_id', 'in', part]], LC_LINE_FIELDS, { context: CTX }));
  }
  // Names of the purchase orders / receipts they're on (ids from Studio fields and picking_ids).
  const poIds = [...new Set(rows.flatMap((r) => [...(r.x_studio_purchase_orders || []), m2oId(r.x_studio_purchase_order)]).filter(Boolean))];
  const pickIds = [...new Set(rows.flatMap((r) => r.picking_ids || []))];
  const names = async (model, ids) => {
    const out = new Map();
    for (const part of chunks(ids, 1000)) {
      for (const r of await odoo.searchReadAll(model, [['id', 'in', part], COMPANY], ['name'], { context: CTX })) out.set(r.id, str(r.name));
    }
    return out;
  };
  return { rows, extra: { lines: groupBy(lines, 'cost_id'), poNames: await names('purchase.order', poIds), receiptNames: await names('stock.picking', pickIds) } };
}

/** One stock.landed.cost. Pure (tested). */
function toLandedCostDocs(c, { lines = new Map(), poNames = new Map(), receiptNames = new Map() } = {}) {
  if (!c || !c.id) return null;
  const shaped = [...(lines.get(c.id) || [])].sort((a, b) => a.id - b.id).map((l) => ({
    id: l.id,
    product: productName(l.product_id),
    description: str(l.name),
    amount: num(l.price_unit),
    split: str(l.split_method),
  }));
  const poIds = [...new Set([...(c.x_studio_purchase_orders || []), m2oId(c.x_studio_purchase_order)].filter((id) => id && poNames.has(id)))];
  const receiptIds = (c.picking_ids || []).filter((id) => receiptNames.has(id));
  return {
    id: c.id,
    doc: {
      id: c.id,
      name: str(c.name),
      day: str(c.date) || null,
      month: str(c.date).slice(0, 7),
      state: str(c.state),
      amount: num(c.amount_total),
      costTypes: [...new Set(shaped.map((l) => l.product || l.description).filter(Boolean))],
      lines: shaped,
      billId: m2oId(c.vendor_bill_id),
      billName: m2oName(c.vendor_bill_id),
      poIds,
      poNames: poIds.map((id) => poNames.get(id)),
      receiptIds,
      receiptNames: receiptIds.map((id) => receiptNames.get(id)),
      description: str(c.description),
      company: m2oName(c.company_id),
      companyId: m2oId(c.company_id),
      writeDate: str(c.write_date) || null,
    },
  };
}

const landedCostsSpec = {
  id: 'landed_costs',
  collection: 'erp_landed_costs',
  mode: 'full',
  read: (odoo) => readLandedCosts(odoo),
  toDocs: toLandedCostDocs,
  afterWrite: (store, _extra, now) => store.write('erp_meta', [{ id: 'purchase', data: { landedAt: now } }]),
};

// --- One attached file (opened from a PO / bill page) ------------------------------------

const ATTACHMENT_MODELS = new Set(['purchase.order', 'account.move', 'stock.landed.cost']);
const MAX_ATTACHMENT_BYTES = 9 * 1024 * 1024;

/**
 * The file of an attachment the Purchasing pages list: only on purchase
 * orders, vendor bills / refunds or landed costs of companies 1 / 4.
 */
async function readAttachmentFile(odoo, id) {
  const [a] = await odoo.call('ir.attachment', 'read', [[Number(id)], ['name', 'mimetype', 'file_size', 'res_model', 'res_id']], { context: CTX });
  if (!a || !ATTACHMENT_MODELS.has(a.res_model)) return { error: 'not-allowed' };
  const domain = [['id', '=', a.res_id], COMPANY];
  if (a.res_model === 'account.move') domain.push(['move_type', 'in', BILL_TYPES]);
  const owner = await odoo.call(a.res_model, 'search_count', [domain], { context: CTX });
  if (!owner) return { error: 'not-allowed' };
  if (num(a.file_size) > MAX_ATTACHMENT_BYTES) return { error: 'too-big', name: str(a.name), size: num(a.file_size) };
  const [d] = await odoo.call('ir.attachment', 'read', [[a.id], ['datas']], { context: CTX });
  return { name: str(a.name), type: str(a.mimetype), size: num(a.file_size), data: str(d && d.datas) };
}

module.exports = {
  purchaseOrdersSpec, receiptsSpec, vendorBillsSpec, landedCostsSpec,
  readPurchaseOrders, readReceipts, readVendorBills, toPurchaseOrderDocs, toReceiptDocs, toVendorBillDocs, toLandedCostDocs, shapeAttachments, readAttachmentFile,
  LC_FIELDS, LC_LINE_FIELDS,
};
