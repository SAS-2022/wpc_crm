const test = require('node:test');
const assert = require('node:assert/strict');
const { toPurchaseOrderDocs, toReceiptDocs, toVendorBillDocs, toLandedCostDocs } = require('./purchase');

const partners = new Map([
  [11, { id: 11, display_name: 'Egger, Hans', commercial_partner_id: [10, 'Egger GmbH'] }],
  [10, { id: 10, display_name: 'Egger GmbH', commercial_partner_id: [10, 'Egger GmbH'] }],
]);

test('toPurchaseOrderDocs: vendor, EUR amounts in SAR, to receive / to bill, files, lines', () => {
  const o = {
    id: 610, name: 'P00551', state: 'purchase', date_order: '2026-11-01 21:30:00', date_approve: '2026-11-01 22:00:00',
    date_planned: '2026-12-01 08:00:00', effective_date: false, partner_id: [11, 'Egger GmbH, Hans'], partner_ref: 'PI-77',
    user_id: [15, 'Mohamad Hassan @ Supply Chain'], origin: false, amount_untaxed: 1000, amount_tax: 0, amount_total: 1000,
    amount_total_cc: 4100, currency_rate: 0.25, currency_id: [1, 'EUR'], invoice_status: 'to invoice', receipt_status: 'partial',
    company_id: [1, 'Wood Panels Co'], picking_type_id: [1, 'WH Riyadh: Receipts'], incoterm_id: [3, 'FOB'],
    invoice_ids: [900], picking_ids: [13543, 13544], access_token: false, write_date: '2026-12-10 11:00:00',
  };
  const lines = new Map([[610, [
    { id: 2, order_id: [610, 'P00551'], sequence: 2, product_id: [9, '[R1] Panel'], name: 'Panel', product_qty: 10, qty_received: 4, qty_invoiced: 0, qty_to_invoice: 4, price_unit: 80, discount: 0, price_subtotal: 800, price_total: 800, product_uom: [1, 'Units'], date_planned: '2026-12-01 08:00:00' },
    { id: 1, order_id: [610, 'P00551'], sequence: 1, product_id: [8, 'Edge'], name: 'Edge', product_qty: 2, qty_received: 2, qty_invoiced: 2, qty_to_invoice: 0, price_unit: 100, discount: 0, price_subtotal: 200, price_total: 200, product_uom: [1, 'Units'] },
  ]]]);
  const attachments = new Map([[610, [{ id: 5, res_id: 610, name: 'Customs.pdf', mimetype: 'application/pdf', file_size: 1200, create_date: '2026-12-02 10:00:00' }]]]);
  const out = toPurchaseOrderDocs(o, { lines, partners, products: new Map(), attachments });
  const d = out.doc;
  assert.equal(d.vendor, 'Egger GmbH');
  assert.equal(d.vendorId, 10);
  assert.equal(d.contact, 'Egger GmbH, Hans');
  assert.equal(d.day, '2026-11-02');
  assert.equal(d.month, '2026-11');
  assert.equal(d.currency, 'EUR');
  assert.equal(d.untaxedSar, 4000);
  assert.equal(d.totalSar, 4100);
  assert.equal(d.toReceiveSar, 1920); // 6 of 10 panels × 80 = 480 EUR
  assert.equal(d.toBillSar, 1280); // 4 × 80 = 320 EUR
  assert.equal(d.deliverTo, 'WH Riyadh');
  assert.deepEqual(d.receiptIds, [13543, 13544]);
  assert.deepEqual(d.files, [{ id: 5, name: 'Customs.pdf', type: 'application/pdf', size: 1200, at: '2026-12-02 10:00:00' }]);
  assert.equal(d.fileCount, 1);
  assert.deepEqual(out.detail.lines.map((l) => l.id), [1, 2]);
  assert.equal(out.detail.lines[1].received, 4);
  // Drafts have nothing to receive / bill.
  assert.equal(toPurchaseOrderDocs({ ...o, state: 'draft' }, { lines, partners }).doc.toReceiveSar, 0);
});

test('toReceiptDocs: delivery shape with vendor and purchase order, no customer / PoS fields', () => {
  const p = {
    id: 13543, name: 'WHR/IN/00100', state: 'done', scheduled_date: '2026-12-01 06:00:00', date_deadline: false, date_done: '2026-12-02 09:00:00',
    origin: 'P00551', partner_id: [11, 'Egger GmbH, Hans'], purchase_id: [610, 'P00551'], picking_type_id: [1, 'WH Riyadh: Receipts'],
    location_id: [4, 'Partners/Vendors'], company_id: [1, 'Wood Panels Co'], carrier_id: false, carrier_tracking_ref: false, user_id: false,
    backorder_id: false, priority: '0', write_date: '2026-12-02 09:00:00',
  };
  const moves = new Map([[13543, [{ id: 1, picking_id: [13543, 'x'], product_id: [9, '[R1] Panel'], product_uom_qty: 10, quantity: 10, product_uom: [1, 'Units'], state: 'done' }]]]);
  const d = toReceiptDocs(p, { moves, partners, products: new Map() }).doc;
  assert.equal(d.vendor, 'Egger GmbH');
  assert.equal(d.purchaseId, 610);
  assert.equal(d.purchaseName, 'P00551');
  assert.equal(d.warehouse, 'WH Riyadh');
  assert.equal(d.qty, 10);
  for (const k of ['customer', 'clientId', 'saleId', 'pos', 'pin']) assert.equal(k in d, false, k);
});

test('toVendorBillDocs: vendor, refund flag, SAR amounts from the signed fields, files', () => {
  const m = {
    id: 900, name: 'BILL/2026/12/0006', move_type: 'in_refund', state: 'posted', invoice_date: '2026-12-05', invoice_date_due: '2027-01-04',
    partner_id: [11, 'Egger GmbH, Hans'], commercial_partner_id: [10, 'Egger GmbH'], invoice_user_id: [15, 'Mohamad'], team_id: false,
    amount_untaxed: 100, amount_tax: 0, amount_total: 100, amount_residual: 100, payment_state: 'not_paid',
    amount_untaxed_signed: 410, amount_total_signed: 410, amount_residual_signed: 410,
    invoice_origin: 'P00551', ref: 'INV-77', company_id: [1, 'Wood Panels Co'], currency_id: [1, 'EUR'], write_date: '2026-12-05 10:00:00',
  };
  const out = toVendorBillDocs(m, { attachments: new Map([[900, [{ id: 7, name: 'bill.pdf', mimetype: 'application/pdf', file_size: 10 }]]]) });
  const d = out.doc;
  assert.equal(d.refund, true);
  assert.equal(d.vendor, 'Egger GmbH');
  assert.equal(d.vendorId, 10);
  assert.equal(d.buyer, 'Mohamad');
  assert.equal(d.totalSar, 410);
  assert.equal(d.residualSar, 410);
  assert.equal(d.origin, 'P00551');
  assert.equal(d.fileCount, 1);
  for (const k of ['customer', 'clientId', 'salesperson']) assert.equal(k in d, false, k);
  assert.equal(d.landedAmount, 0);
  assert.deepEqual(d.landedCostIds, []);
});

test('toVendorBillDocs: landed-cost lines and the landed costs made from the bill', () => {
  const m = {
    id: 901, name: 'BILL/2026/12/0005', move_type: 'in_invoice', state: 'posted', partner_id: [5, 'ZATCA'], commercial_partner_id: [5, 'ZATCA'],
    amount_total: 17000, amount_residual: 0, payment_state: 'paid', company_id: [1, 'Wood Panels Co'], currency_id: [150, 'SAR'],
    landed_costs_ids: [201],
  };
  const lines = new Map([[901, [
    { id: 1, move_id: [901, 'x'], product_id: [1099, 'Customs - LC'], name: 'جمارك', quantity: 1, price_unit: 15625.11, price_subtotal: 15625.11, is_landed_costs_line: true },
    { id: 2, move_id: [901, 'x'], product_id: [1100, 'Forwarding'], name: 'Forwarding', quantity: 1, price_unit: 500, price_subtotal: 500, is_landed_costs_line: true },
    { id: 3, move_id: [901, 'x'], product_id: false, name: 'Bank fee', quantity: 1, price_unit: 20, price_subtotal: 20, is_landed_costs_line: false },
  ]]]);
  const d = toVendorBillDocs(m, { lines }).doc;
  assert.equal(d.landedAmount, 16125.11);
  assert.deepEqual(d.landedCostIds, [201]);
});

test('toLandedCostDocs: cost lines, POs / receipts of our companies only, bill', () => {
  const c = {
    id: 202, name: 'LC/2026/0202', date: '2026-12-10', state: 'done', picking_ids: [13543, 999], cost_lines: [313], amount_total: 4450,
    vendor_bill_id: [82188, 'BILL/2026/12/0006'], company_id: [1, 'Wood Panels Co'], description: false, target_model: 'picking',
    x_studio_purchase_orders: [610], x_studio_purchase_order: [611, 'P00552'], write_date: '2026-12-10 11:09:09',
  };
  const lines = new Map([[202, [{ id: 313, cost_id: [202, 'x'], product_id: [1100, 'Forwarding & Clearance - LC'], name: 'Forwarding & Clearance - LC', price_unit: 4450, split_method: 'by_current_cost_price' }]]]);
  const d = toLandedCostDocs(c, { lines, poNames: new Map([[610, 'P00551']]), receiptNames: new Map([[13543, 'WHR/IN/00100']]) }).doc;
  assert.deepEqual(d.poIds, [610]); // 611 not readable in our companies
  assert.deepEqual(d.poNames, ['P00551']);
  assert.deepEqual(d.receiptIds, [13543]);
  assert.deepEqual(d.costTypes, ['Forwarding & Clearance - LC']);
  assert.equal(d.amount, 4450);
  assert.equal(d.billId, 82188);
  assert.equal(d.month, '2026-12');
});

test('readPurchaseOrders is exported (WPC reads test RFQs back with it)', () => {
  assert.equal(typeof require('./purchase').readPurchaseOrders, 'function');
});
