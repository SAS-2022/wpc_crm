// Odoo mirror (ERP plan step 4, 2026-12-13): erp_* docs are written only by
// the sync functions. ERP access (step 8, 2026-12-15): each person's level per
// area is users/{uid}.erpAccess, set by the sales manager / GM; own / team =
// the doc's ownerIds / teamIds; the developer account reads everything.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { addDoc, collection, deleteDoc, doc, getDoc, getDocs, query, serverTimestamp, setDoc, updateDoc, where } from 'firebase/firestore';

let env;
const users = {
  wissam: { role: 'sales_manager', email: 'wissam.b@woodpanelsco.com' },
  gm: { role: 'gm', email: 'gm@woodpanelsco.com' },
  exec: { role: 'sales_exec', email: 'exec@woodpanelsco.com', kamId: 'kam', erpAccess: { products: 'all', sales: 'own', accounting: 'own' } },
  other: { role: 'sales_exec', email: 'other@woodpanelsco.com' },
  kam: { role: 'kam', email: 'kam@woodpanelsco.com', erpAccess: { products: 'all', sales: 'team', accounting: 'team' } },
  procurement: { role: 'procurement', email: 'buy@woodpanelsco.com', erpAccess: { products: 'all', purchasing: 'all', stock: 'all', costs: true } },
  logistics: { role: 'logistics_manager', email: 'lm@woodpanelsco.com', erpAccess: { products: 'all', stock: 'all' } },
  ws: { role: 'warehouse_supervisor', email: 'ws@woodpanelsco.com', erpAccess: { products: 'all', stock: 'all', receives: true } },
  hr: { role: 'hr', email: 'hr@woodpanelsco.com' },
  lmEditor: { role: 'logistics_manager', email: 'lm2@woodpanelsco.com' },
  driver: { role: 'driver', email: 'd@woodpanelsco.com' },
};
const paths = [
  'erp_products/909', 'erp_product_costs/909', 'erp_meta/products',
  'erp_sale_orders/909', 'erp_sale_lines/909', 'erp_sale_report/909', 'erp_deliveries/909', 'erp_delivery_moves/909',
  'erp_invoices/909', 'erp_invoice_lines/909', 'erp_payments/909', 'erp_receivables/909',
  'erp_purchase_orders/909', 'erp_purchase_lines/909', 'erp_receipts/909', 'erp_receipt_moves/909',
  'erp_vendor_bills/909', 'erp_vendor_bill_lines/909', 'erp_landed_costs/909',
  'erp_test_sale_orders/909', 'erp_test_sale_lines/909',
  'erp_test_deliveries/909', 'erp_test_delivery_moves/909', 'erp_test_invoices/909', 'erp_test_invoice_lines/909',
  'erp_test_purchase_orders/909', 'erp_test_purchase_lines/909', 'erp_reorder/909',
  'erp_test_receipts/909', 'erp_test_receipt_moves/909', 'erp_test_vendor_bills/909', 'erp_test_vendor_bill_lines/909',
  'erp_test_vendors/909', 'erp_test_landed_costs/909', 'erp_test_landed_values/909', 'erp_test_vendor_payments/909',
];
// 909 belongs to exec (team: kam); 910 to nobody.
const owners = { ownerIds: ['exec'], teamIds: ['exec', 'kam'] };

before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-wpc-rules', firestore: { rules: readFileSync('../firestore.rules', 'utf8') } });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    for (const [uid, u] of Object.entries(users)) await setDoc(doc(ctx.firestore(), 'users', uid), { name: uid, active: true, ...u });
    for (const p of paths) {
      await setDoc(doc(ctx.firestore(), p), { odooId: 909, ...owners });
      await setDoc(doc(ctx.firestore(), p.replace('909', '910')), { odooId: 910, ownerIds: [], teamIds: [] });
    }
  });
});

const fs = (uid) => env.authenticatedContext(uid, { email: users[uid].email }).firestore();
const read = (uid, p) => getDoc(doc(fs(uid), p));

test('the developer reads the whole mirror, nobody writes it', async () => {
  for (const p of paths) {
    await assertSucceeds(read('wissam', p));
    await assertSucceeds(read('wissam', p.replace('909', '910')));
    await assertFails(setDoc(doc(fs('wissam'), p), { odooId: 1 }));
  }
});

test('no ERP access = nothing (HR, a driver)', async () => {
  for (const uid of ['hr', 'driver', 'other']) {
    for (const p of paths) await assertFails(read(uid, p));
  }
});

test('the GM reads everything like the developer account (2026-12-21)', async () => {
  for (const p of paths) await assertSucceeds(read('gm', p));
});

test('sales exec "own": their orders, lines, report rows, deliveries, invoices, payments, open items only', async () => {
  for (const p of ['erp_sale_orders', 'erp_sale_lines', 'erp_sale_report', 'erp_deliveries', 'erp_delivery_moves',
    'erp_invoices', 'erp_invoice_lines', 'erp_payments', 'erp_receivables']) {
    await assertSucceeds(read('exec', `${p}/909`));
    await assertFails(read('exec', `${p}/910`));
  }
  await assertSucceeds(read('exec', 'erp_products/909'));
  await assertSucceeds(read('exec', 'erp_meta/products'));
  // Test quotations' deliveries / invoices go by Sales (2026-12-16).
  for (const p of ['erp_test_deliveries', 'erp_test_delivery_moves', 'erp_test_invoices', 'erp_test_invoice_lines']) {
    await assertSucceeds(read('exec', `${p}/909`));
    await assertFails(read('exec', `${p}/910`));
  }
  for (const p of ['erp_product_costs/909', 'erp_purchase_orders/909', 'erp_vendor_bills/909', 'erp_receipts/909', 'erp_landed_costs/909']) {
    await assertFails(read('exec', p));
  }
});

test('own / team list queries: only with the matching array-contains', async () => {
  await assertSucceeds(getDocs(query(collection(fs('exec'), 'erp_sale_orders'), where('ownerIds', 'array-contains', 'exec'))));
  await assertFails(getDocs(collection(fs('exec'), 'erp_sale_orders')));
  await assertFails(getDocs(query(collection(fs('exec'), 'erp_sale_orders'), where('teamIds', 'array-contains', 'exec'))));
  await assertSucceeds(getDocs(query(collection(fs('kam'), 'erp_invoices'), where('teamIds', 'array-contains', 'kam'))));
  await assertSucceeds(getDocs(query(collection(fs('kam'), 'erp_receivables'), where('gone', '==', false), where('teamIds', 'array-contains', 'kam'))));
  await assertFails(getDocs(collection(fs('kam'), 'erp_invoices')));
  const r = await getDocs(query(collection(fs('kam'), 'erp_sale_report'), where('teamIds', 'array-contains', 'kam')));
  assert(r.size === 1);
});

test('KAM "team": the team\'s docs, not others', async () => {
  await assertSucceeds(read('kam', 'erp_sale_orders/909'));
  await assertSucceeds(read('kam', 'erp_invoice_lines/909'));
  await assertFails(read('kam', 'erp_sale_orders/910'));
});

test('procurement: purchasing, receipts, deliveries (stock), costs; no sales orders or invoices', async () => {
  for (const p of ['erp_purchase_orders', 'erp_purchase_lines', 'erp_receipts', 'erp_receipt_moves', 'erp_vendor_bills',
    'erp_vendor_bill_lines', 'erp_landed_costs', 'erp_deliveries', 'erp_delivery_moves', 'erp_product_costs', 'erp_products']) {
    await assertSucceeds(read('procurement', `${p}/910`));
  }
  for (const p of ['erp_sale_orders/909', 'erp_sale_lines/909', 'erp_invoices/909', 'erp_payments/909']) await assertFails(read('procurement', p));
  await assertSucceeds(getDocs(collection(fs('procurement'), 'erp_deliveries')));
});

test('logistics "stock": every delivery and receipt, no orders, bills or costs', async () => {
  await assertSucceeds(getDocs(collection(fs('logistics'), 'erp_receipts')));
  await assertSucceeds(read('logistics', 'erp_delivery_moves/910'));
  for (const p of ['erp_sale_orders/909', 'erp_purchase_orders/909', 'erp_vendor_bills/909', 'erp_product_costs/909']) {
    await assertFails(read('logistics', p));
  }
});

test('erpAccess: set by the sales manager / GM only, never by the person or LM / HR', async () => {
  await assertSucceeds(updateDoc(doc(fs('gm'), 'users/exec'), { erpAccess: { sales: 'all' } }));
  await assertFails(updateDoc(doc(fs('exec'), 'users/exec'), { erpAccess: { sales: 'all', accounting: 'all' } }));
  await assertFails(updateDoc(doc(fs('lmEditor'), 'users/driver'), { erpAccess: { sales: 'all' } }));
  await assertFails(updateDoc(doc(fs('hr'), 'users/driver'), { erpAccess: { sales: 'all' } }));
});

test('erp_meta: also the sales manager / GM without ERP access (linking Odoo users)', async () => {
  await assertSucceeds(read('gm', 'erp_meta/odooUsers'));
  await assertFails(read('hr', 'erp_meta/odooUsers'));
});

// --- Quotations from WPC (phase 2, 2026-12-15) ---------------------------------
const quote = (uid, extra = {}) => ({
  kind: 'quote.create', target: 'test', byId: uid, at: serverTimestamp(), status: 'queued',
  clientId: 'c1', partnerId: 55, companyId: 1, lines: [{ productId: 9, qty: 1 }], ...extra,
});

test('commands: queued by oneself, test target only, nobody changes them; only own read', async () => {
  const ref = await assertSucceeds(addDoc(collection(fs('exec'), 'odoo_commands'), quote('exec')));
  // The form sends the terms template, sections / notes and descriptions.
  await assertSucceeds(addDoc(collection(fs('exec'), 'odoo_commands'), quote('exec', {
    templateId: 5, validity: '2026-12-30', customerRef: 'PO-1', note: 'x',
    lines: [{ kind: 'section', text: 'Panels' }, { productId: 9, qty: 2, price: 10, description: 'a\nb' }],
  })));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), quote('kam')));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), quote('exec', { target: 'live' })));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), quote('exec', { status: 'done' })));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), quote('exec', { kind: 'partner.create' })));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), quote('exec', { user_id: 3 })));
  // No Sales level: no commands.
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), quote('procurement')));
  await assertSucceeds(getDoc(doc(fs('exec'), 'odoo_commands', ref.id)));
  await assertFails(getDoc(doc(fs('kam'), 'odoo_commands', ref.id)));
  await assertFails(updateDoc(doc(fs('exec'), 'odoo_commands', ref.id), { status: 'done' }));
  await assertFails(deleteDoc(doc(fs('exec'), 'odoo_commands', ref.id)));
});

// --- RFQs / POs and min / max from WPC (phase 2, Purchasing, 2026-12-17) -------
test('purchase commands: Purchasing "all" only, test target, known keys', async () => {
  const po = (uid, extra = {}) => ({
    kind: 'po.create', target: 'test', byId: uid, at: serverTimestamp(), status: 'queued',
    partnerId: 70, companyId: 1, plannedDate: '2027-02-01', vendorRef: 'Q1', lines: [{ productId: 9, qty: 100 }], ...extra,
  });
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), po('procurement')));
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), po('procurement', {
    kind: 'minmax.apply', partnerId: null, companyId: null, plannedDate: null, vendorRef: null, lines: null,
    items: [{ productId: 9, min: 10, max: 20 }],
  })));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), po('exec')));
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), po('procurement', { target: 'live' })));
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), po('procurement', { validity: '2026-12-30' })));
  // A quotation key list doesn't carry purchase keys.
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), quote('exec', { plannedDate: '2027-01-01' })));
});

// --- Vendors and vendor bills from WPC (2026-12-18) ---------------------------
test('vendor / bill commands: Purchasing "all" only, test target, known keys', async () => {
  const vendor = (uid, extra = {}) => ({
    kind: 'vendor.create', target: 'test', byId: uid, at: serverTimestamp(), status: 'queued',
    vendor: { name: 'Al Noor', vat: '300123456789003', country: 'SA' }, ...extra,
  });
  const bill = (uid, extra = {}) => ({
    kind: 'bill.create', target: 'test', byId: uid, at: serverTimestamp(), status: 'queued',
    orderId: 633, billDate: '2026-12-18', vendorRef: 'INV-1', lines: [{ poLineId: 5, qty: 2, price: 10 }], post: true, ...extra,
  });
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), vendor('procurement')));
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), vendor('procurement', { kind: 'vendor.update', partnerId: 9, baseWriteDate: 'x' })));
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), bill('procurement')));
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), bill('procurement', {
    kind: 'bill.post', orderId: null, billDate: null, vendorRef: null, lines: null, post: null, billId: 82700, baseWriteDate: 'x',
  })));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), vendor('exec')));
  await assertFails(addDoc(collection(fs('ws'), 'odoo_commands'), bill('ws')));
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), bill('procurement', { target: 'live' })));
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), bill('procurement', { bankAccount: 10 })));
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), bill('procurement', { kind: 'invoice.create' })));
  // Credit notes and files (2026-12-18).
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), bill('procurement', {
    orderId: null, refund: true, reversedId: 82740, photos: [{ path: 'erp_bill_files/procurement/1_cn.pdf', name: 'cn.pdf' }],
  })));
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), bill('procurement', {
    kind: 'bill.files', orderId: null, billDate: null, vendorRef: null, lines: null, post: null, billId: 82700, photos: [],
  })));
  await assertFails(addDoc(collection(fs('ws'), 'odoo_commands'), bill('ws', { kind: 'bill.files', billId: 1 })));
});

test('landed costs + vendor payments (2026-12-19): Purchasing "all" queues them; values need costs', async () => {
  const cmd = (uid, extra = {}) => ({ kind: 'landed.create', target: 'test', byId: uid, at: serverTimestamp(), status: 'queued',
    billId: 80621, receiptIds: [13543], date: '2026-12-19', description: 'Customs', ...extra });
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), cmd('procurement')));
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), cmd('procurement', {
    kind: 'landed.update', billId: null, landedId: 203, baseWriteDate: 'x', poIds: [610], lines: [{ lineId: 1, amount: 5, split: 'equal' }],
  })));
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), cmd('procurement', {
    kind: 'landed.validate', billId: null, receiptIds: null, date: null, description: null, landedId: 203, baseWriteDate: 'x',
  })));
  const pay = (uid, extra = {}) => ({ kind: 'payment.create', target: 'test', byId: uid, at: serverTimestamp(), status: 'queued',
    billIds: [82736], journalId: 14, date: '2026-12-19', amount: 100, memo: 'BILL/2026/12/0010', ...extra });
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), pay('procurement')));
  await assertSucceeds(addDoc(collection(fs('procurement'), 'odoo_commands'), pay('procurement', { billIds: null, partnerId: 9, companyId: 1 })));
  await assertFails(addDoc(collection(fs('ws'), 'odoo_commands'), pay('ws')));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), cmd('exec')));
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), pay('procurement', { kind: 'payment.cancel' })));
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), pay('procurement', { target: 'live' })));
  await assertFails(addDoc(collection(fs('procurement'), 'odoo_commands'), pay('procurement', { bankAccount: 'x' })));
  for (const p of ['erp_test_landed_costs/910', 'erp_test_vendor_payments/910', 'erp_test_landed_values/910']) {
    await assertSucceeds(read('procurement', p));
    await assertFails(read('exec', p));
    await assertFails(read('logistics', p));
    await assertFails(setDoc(doc(fs('procurement'), p), { x: 1 }));
  }
  // Values before / after = product costs: Purchasing "all" without the costs switch can't read them.
  await env.withSecurityRulesDisabled((ctx) => updateDoc(doc(ctx.firestore(), 'users/procurement'), { 'erpAccess.costs': false }));
  await assertFails(read('procurement', 'erp_test_landed_values/910'));
  await assertSucceeds(read('procurement', 'erp_test_landed_costs/910'));
});

test('test POs + reorder data: Purchasing "all"; settings/reorder writable by it and admins', async () => {
  for (const p of ['erp_test_purchase_orders/910', 'erp_test_purchase_lines/910', 'erp_reorder/910',
    'erp_test_vendor_bills/910', 'erp_test_vendor_bill_lines/910', 'erp_test_vendors/910']) {
    await assertSucceeds(read('procurement', p));
    await assertFails(read('exec', p));
    await assertFails(read('logistics', p));
  }
  await assertSucceeds(setDoc(doc(fs('procurement'), 'settings/reorder'), { coverMonths: 3 }));
  await assertFails(setDoc(doc(fs('procurement'), 'settings/visitRules'), { a: 1 }));
  await assertFails(setDoc(doc(fs('exec'), 'settings/reorder'), { coverMonths: 3 }));
});

test('receiving: Stock "all" reads test receipts and queues receipt.validate only', async () => {
  for (const p of ['erp_test_receipts/910', 'erp_test_receipt_moves/910']) {
    await assertSucceeds(read('ws', p));
    await assertFails(read('exec', p));
  }
  await assertFails(read('ws', 'erp_test_vendor_bills/910'));
  await assertFails(read('ws', 'erp_test_purchase_orders/910'));
  const rc = (uid, extra = {}) => ({
    kind: 'receipt.validate', target: 'test', byId: uid, at: serverTimestamp(), status: 'queued',
    pickingId: 14280, baseWriteDate: '2026-12-17 07:50:57', lines: [{ moveId: 1, qty: 2 }], backorder: true, ...extra,
  });
  await assertSucceeds(addDoc(collection(fs('ws'), 'odoo_commands'), rc('ws')));
  await assertFails(addDoc(collection(fs('ws'), 'odoo_commands'), rc('exec')));
  await assertFails(addDoc(collection(fs('ws'), 'odoo_commands'), rc('ws', { target: 'live' })));
  await assertFails(addDoc(collection(fs('ws'), 'odoo_commands'), rc('ws', { partnerId: 70 })));
  await assertFails(addDoc(collection(fs('ws'), 'odoo_commands'), rc('ws', { kind: 'po.create' })));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), rc('exec')));
  // Returns to the vendor (same people).
  const ret = { kind: 'receipt.return', backorder: null, baseWriteDate: null, reason: 'damaged', reasonNote: 'cracked' };
  await assertSucceeds(addDoc(collection(fs('ws'), 'odoo_commands'), rc('ws', ret)));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), rc('exec', ret)));
  await assertFails(addDoc(collection(fs('ws'), 'odoo_commands'), rc('ws', { ...ret, kind: 'receipt.delete' })));
  // Photos with a receipt / return, or alone (2026-12-17).
  const photos = [{ path: 'erp_receive_photos/ws/1_note.jpg', name: 'note.jpg' }];
  await assertSucceeds(addDoc(collection(fs('ws'), 'odoo_commands'), rc('ws', { photos })));
  await assertSucceeds(addDoc(collection(fs('ws'), 'odoo_commands'), {
    kind: 'receipt.photos', target: 'test', byId: 'ws', at: serverTimestamp(), status: 'queued', pickingId: 14280, photos,
  }));
  await assertFails(addDoc(collection(fs('exec'), 'odoo_commands'), {
    kind: 'receipt.photos', target: 'test', byId: 'exec', at: serverTimestamp(), status: 'queued', pickingId: 14280, photos,
  }));
});

test('odoo_links: readable with a Sales level, not without', async () => {
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'odoo_links/c1'), { odooIds: [55] }));
  await assertSucceeds(read('exec', 'odoo_links/c1'));
  await assertFails(read('procurement', 'odoo_links/c1'));
  await assertFails(setDoc(doc(fs('wissam'), 'odoo_links/c1'), { odooIds: [1] }));
});

test('odoo_test_links: Sales level or whoever added the client; nobody writes', async () => {
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'odoo_test_links/c1'), { partnerId: 10973, clientCreatedBy: 'driver' }));
  await assertSucceeds(read('exec', 'odoo_test_links/c1'));
  await assertSucceeds(read('driver', 'odoo_test_links/c1'));
  await assertFails(read('procurement', 'odoo_test_links/c1'));
  await assertFails(setDoc(doc(fs('wissam'), 'odoo_test_links/c1'), { partnerId: 1 }));
});

function assert(ok) { if (!ok) throw new Error('assertion failed'); }
