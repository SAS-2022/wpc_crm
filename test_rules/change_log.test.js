// Change log (2026-12-19): who changed what, in a `log` subcollection of each
// record; read like the record, written by functions only. Client writes
// may carry the writer's own stamp.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, doc, getDoc, getDocs, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

let env;
const users = {
  kam: { role: 'kam' },
  exec: { role: 'sales_exec', erpAccess: { sales: 'own' } },
  other: { role: 'sales_exec', erpAccess: { sales: 'own' } },
  buyer: { role: 'procurement', erpAccess: { purchasing: 'all' } },
  store: { role: 'warehouse_supervisor', erpAccess: { stock: 'all' } },
};

before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-wpc-rules', firestore: { rules: readFileSync('../firestore.rules', 'utf8') } });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    for (const [uid, u] of Object.entries(users)) await setDoc(doc(db, 'users', uid), { name: uid, active: true, ...u });
    await setDoc(doc(db, 'clients/c1'), { name: 'A', assignedTo: 'exec', source: 'manual' });
    await setDoc(doc(db, 'clients/c1/log/e1'), { action: 'edited' });
    await setDoc(doc(db, 'erp_test_sale_orders/1'), { name: 'S1', ownerIds: ['exec'] });
    await setDoc(doc(db, 'erp_test_sale_orders/1/log/e1'), { action: 'created' });
    await setDoc(doc(db, 'erp_test_purchase_orders/2/log/e1'), { action: 'created' });
    await setDoc(doc(db, 'erp_test_receipts/3/log/e1'), { action: 'received' });
    await setDoc(doc(db, 'erp_test_vendor_bills/4/log/e1'), { action: 'created' });
    await setDoc(doc(db, 'erp_test_vendors/5/log/e1'), { action: 'created' });
    await setDoc(doc(db, 'erp_meta/reorderTest/log/e1'), { action: 'minmax' });
  });
});

const fs = (uid) => env.authenticatedContext(uid, { email: `${uid}@test.com` }).firestore();

test('client log: supervisors and the owner read it, nobody writes it', async () => {
  await assertSucceeds(getDocs(collection(fs('kam'), 'clients/c1/log')));
  await assertSucceeds(getDocs(collection(fs('exec'), 'clients/c1/log')));
  await assertFails(getDocs(collection(fs('other'), 'clients/c1/log')));
  await assertFails(setDoc(doc(fs('kam'), 'clients/c1/log/x'), { action: 'edited' }));
});

test('client writes may carry only the writer\'s own stamp', async () => {
  await assertSucceeds(updateDoc(doc(fs('exec'), 'clients/c1'), { phone: '1', changedBy: 'exec', changedAt: serverTimestamp() }));
  await assertFails(updateDoc(doc(fs('exec'), 'clients/c1'), { phone: '2', changedBy: 'kam', changedAt: serverTimestamp() }));
  await assertFails(updateDoc(doc(fs('kam'), 'clients/c1'), { phone: '3', changedBy: 'kam', changedAt: new Date(2020, 1, 1) }));
  await assertSucceeds(updateDoc(doc(fs('kam'), 'clients/c1'), { phone: '4', changedBy: 'kam', changedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(doc(fs('kam'), 'clients/c1'), { phone: '5' }));
});

test('ERP logs are read like their record', async () => {
  await assertSucceeds(getDocs(collection(fs('exec'), 'erp_test_sale_orders/1/log')));
  await assertFails(getDocs(collection(fs('other'), 'erp_test_sale_orders/1/log')));
  for (const p of ['erp_test_purchase_orders/2', 'erp_test_vendor_bills/4', 'erp_test_vendors/5', 'erp_meta/reorderTest']) {
    await assertSucceeds(getDocs(collection(fs('buyer'), `${p}/log`)));
    await assertFails(getDocs(collection(fs('exec'), `${p}/log`)));
  }
  await assertSucceeds(getDoc(doc(fs('store'), 'erp_test_receipts/3/log/e1')));
  await assertFails(getDoc(doc(fs('store'), 'erp_test_purchase_orders/2/log/e1')));
  await assertFails(setDoc(doc(fs('buyer'), 'erp_test_purchase_orders/2/log/x'), {}));
});
