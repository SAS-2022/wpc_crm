// WhatsApp (2026-12-20): chats + messages + numbers readable by the developer
// account and GMs, and by the sales team through `viewerIds` (2026-12-24); nobody writes them from the app (functions only).
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, doc, getDoc, getDocs, limit, orderBy, query, setDoc, updateDoc, where } from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-wpc-rules', firestore: { rules: readFileSync('../firestore.rules', 'utf8') } });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users/dev'), { name: 'Dev', role: 'sales_manager', active: true });
    await setDoc(doc(db, 'users/sm'), { name: 'SM', role: 'sales_manager', active: true });
    await setDoc(doc(db, 'users/gm'), { name: 'GM', role: 'gm', active: true, erpAccess: { sales: 'all' } });
    await setDoc(doc(db, 'wa_chats/p_966'), { waId: '966', unread: 1 });
    await setDoc(doc(db, 'wa_chats/p_966/messages/m1'), { text: 'Hi' });
    await setDoc(doc(db, 'wa_numbers/p'), { display: '1555' });
    // Sami (exec) under Eddy (KAM); Azat (exec) isn't Sami's team mate here.
    await setDoc(doc(db, 'users/sami'), { name: 'Sami', role: 'sales_exec', active: true, kamId: 'eddy' });
    await setDoc(doc(db, 'users/eddy'), { name: 'Eddy', role: 'kam', active: true });
    await setDoc(doc(db, 'users/azat'), { name: 'Azat', role: 'sales_exec', active: true });
    await setDoc(doc(db, 'users/left'), { name: 'Left', role: 'worker', active: true });
    const s = { ownerId: 'sami', viewerIds: ['eddy', 'sami', 'left'] };
    await setDoc(doc(db, 'wa_numbers/s'), s);
    await setDoc(doc(db, 'wa_chats/s_966'), { ...s, waId: '966', phoneNumberId: 's', lastAt: 1 });
    await setDoc(doc(db, 'wa_chats/s_966/messages/m1'), { text: 'Hi', at: 1 });
    await setDoc(doc(db, 'wa_numbers/e'), { ownerId: 'eddy', viewerIds: ['eddy'] });
    await setDoc(doc(db, 'wa_chats/e_966'), { ownerId: 'eddy', viewerIds: ['eddy'], waId: '966', phoneNumberId: 'e', lastAt: 2 });
  });
});
const dev = () => env.authenticatedContext('dev', { email: 'wissam.b@woodpanelsco.com' }).firestore();
const sm = () => env.authenticatedContext('sm', { email: 'sm@test.com' }).firestore();
const gm = () => env.authenticatedContext('gm', { email: 'gm@test.com' }).firestore();

test('developer reads chats, messages and numbers', async () => {
  await assertSucceeds(getDoc(doc(dev(), 'wa_chats/p_966')));
  await assertSucceeds(getDoc(doc(dev(), 'wa_chats/p_966/messages/m1')));
  await assertSucceeds(getDoc(doc(dev(), 'wa_numbers/p')));
});
test('the GM reads them too (2026-12-21); a sales manager without the developer email does not', async () => {
  await assertSucceeds(getDoc(doc(gm(), 'wa_chats/p_966')));
  await assertSucceeds(getDoc(doc(gm(), 'wa_chats/p_966/messages/m1')));
  await assertSucceeds(getDoc(doc(gm(), 'wa_numbers/p')));
  await assertFails(getDoc(doc(sm(), 'wa_chats/p_966')));
});
test('nobody writes from the app', async () => {
  await assertFails(updateDoc(doc(dev(), 'wa_chats/p_966'), { unread: 0 }));
  await assertFails(setDoc(doc(dev(), 'wa_chats/p_966/messages/m2'), { text: 'x' }));
});

const as = (uid) => env.authenticatedContext(uid, { email: `${uid}@test.com` }).firestore();
const mine = (uid) => query(collection(as(uid), 'wa_chats'), where('viewerIds', 'array-contains', uid), orderBy('lastAt', 'desc'), limit(300));
test('sales team (2026-12-24): an exec their own number, a KAM also their team\'s', async () => {
  assert.deepEqual((await assertSucceeds(getDocs(mine('sami')))).docs.map((d) => d.id), ['s_966']);
  assert.deepEqual((await assertSucceeds(getDocs(mine('eddy')))).docs.map((d) => d.id), ['e_966', 's_966']);
  assert.equal((await assertSucceeds(getDocs(mine('azat')))).size, 0);
  for (const uid of ['sami', 'eddy']) {
    await assertSucceeds(getDocs(query(collection(as(uid), 'wa_chats/s_966/messages'), orderBy('at', 'desc'), limit(300))));
    await assertSucceeds(getDocs(query(collection(as(uid), 'wa_numbers'), where('viewerIds', 'array-contains', uid))));
    await assertSucceeds(getDocs(query(collection(as(uid), 'wa_chats'), where('waId', '==', '966'), where('viewerIds', 'array-contains', uid))));
  }
});
test('nobody else\'s chats, and never the whole list', async () => {
  await assertFails(getDoc(doc(as('sami'), 'wa_chats/e_966')));
  await assertFails(getDoc(doc(as('sami'), 'wa_numbers/e')));
  await assertFails(getDoc(doc(as('azat'), 'wa_chats/s_966/messages/m1')));
  await assertFails(getDoc(doc(as('sami'), 'wa_chats/p_966')));
  await assertFails(getDocs(collection(as('eddy'), 'wa_chats')));
  await assertFails(getDocs(collection(as('eddy'), 'wa_numbers')));
  // Listed, but no longer in the sales team.
  await assertFails(getDoc(doc(as('left'), 'wa_chats/s_966')));
  await assertFails(updateDoc(doc(as('sami'), 'wa_chats/s_966'), { unread: 0 }));
});
