// WhatsApp (2026-12-20): chats + messages + numbers readable by the developer
// account only; nobody writes them from the app (functions only).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';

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
