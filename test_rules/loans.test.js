// Security rules for salary advances / loans (`hr_loans`, 2026-12-08):
// payroll editors record them, only a GM approves (never their own).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

let env;
const users = {
  wissam: { role: 'sales_manager', email: 'wissam.b@woodpanelsco.com' },
  sm2: { role: 'sales_manager', email: 'other.sm@woodpanelsco.com' },
  gm: { role: 'gm', email: 'gm@woodpanelsco.com' },
  gm2: { role: 'gm', email: 'gm2@woodpanelsco.com' },
  hr: { role: 'hr', email: 'hr@woodpanelsco.com' },
  worker: { role: 'worker', email: 'worker@woodpanelsco.com' },
};

const loan = (by, extra = {}) => ({
  uid: 'worker', kind: 'advance', amount: 3000, date: '2026-12-01',
  installments: [{ month: '2026-12', amount: 1500 }, { month: '2027-01', amount: 1500 }],
  status: 'pending', decision: null, createdBy: by, updatedBy: by, ...extra,
});

before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-wpc-rules', firestore: { rules: readFileSync('../firestore.rules', 'utf8') } });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    for (const [uid, u] of Object.entries(users)) await setDoc(doc(ctx.firestore(), 'users', uid), { name: uid, active: true, ...u });
    await setDoc(doc(ctx.firestore(), 'hr_loans', 'l1'), loan('hr'));
    await setDoc(doc(ctx.firestore(), 'hr_loans', 'ofGm'), loan('hr', { uid: 'gm' }));
  });
});

const fs = (uid) => env.authenticatedContext(uid, { email: users[uid].email }).firestore();
const decision = (by) => ({ byId: by, at: serverTimestamp(), comment: '' });

test('payroll editors record one, always waiting for a GM', async () => {
  for (const uid of ['wissam', 'hr', 'gm']) {
    await assertSucceeds(setDoc(doc(fs(uid), `hr_loans/new_${uid}`), loan(uid)));
  }
  await assertFails(setDoc(doc(fs('hr'), 'hr_loans/x'), loan('hr', { status: 'approved' })));
  await assertFails(setDoc(doc(fs('hr'), 'hr_loans/y'), loan('hr', { amount: 0 })));
  await assertFails(setDoc(doc(fs('hr'), 'hr_loans/z'), loan('hr', { installments: [] })));
  // HR not on their own.
  await assertFails(setDoc(doc(fs('hr'), 'hr_loans/own'), loan('hr', { uid: 'hr' })));
});

test('nobody else reads or writes them: another SM, the employee', async () => {
  for (const uid of ['sm2', 'worker']) {
    await assertFails(getDoc(doc(fs(uid), 'hr_loans/l1')));
    await assertFails(setDoc(doc(fs(uid), `hr_loans/n_${uid}`), loan(uid)));
  }
});

test('only a GM approves or rejects, stamping themselves', async () => {
  await assertFails(updateDoc(doc(fs('hr'), 'hr_loans/l1'), { status: 'approved', decision: decision('hr') }));
  await assertFails(updateDoc(doc(fs('wissam'), 'hr_loans/l1'), { status: 'approved', decision: decision('wissam') }));
  await assertFails(updateDoc(doc(fs('gm'), 'hr_loans/l1'), { status: 'approved', decision: decision('gm2') }));
  await assertFails(updateDoc(doc(fs('gm'), 'hr_loans/l1'), { status: 'approved', decision: decision('gm'), amount: 1 }));
  await assertSucceeds(updateDoc(doc(fs('gm'), 'hr_loans/l1'), { status: 'approved', decision: decision('gm') }));
  // Already decided.
  await assertFails(updateDoc(doc(fs('gm2'), 'hr_loans/l1'), { status: 'rejected', decision: decision('gm2') }));
});

test('a GM never decides their own; another GM does', async () => {
  await assertFails(updateDoc(doc(fs('gm'), 'hr_loans/ofGm'), { status: 'approved', decision: decision('gm') }));
  await assertSucceeds(updateDoc(doc(fs('gm2'), 'hr_loans/ofGm'), { status: 'rejected', decision: decision('gm2') }));
});

test('a change sends an approved one back to pending; cancel stops it; approved ones are not deleted', async () => {
  await env.withSecurityRulesDisabled((ctx) => updateDoc(doc(ctx.firestore(), 'hr_loans/l1'), { status: 'approved', decision: { byId: 'gm' } }));
  // Can't keep it approved while changing it.
  await assertFails(updateDoc(doc(fs('hr'), 'hr_loans/l1'), { amount: 2000, installments: [{ month: '2026-12', amount: 2000 }] }));
  await assertFails(deleteDoc(doc(fs('hr'), 'hr_loans/l1')));
  await assertSucceeds(updateDoc(doc(fs('hr'), 'hr_loans/l1'), {
    amount: 2000, installments: [{ month: '2026-12', amount: 2000 }], status: 'pending', decision: null,
  }));
  await assertSucceeds(updateDoc(doc(fs('hr'), 'hr_loans/l1'), { status: 'cancelled', cancelNote: 'paid back in cash', cancelledBy: 'hr' }));
  // Cancelled stays cancelled.
  await assertFails(updateDoc(doc(fs('hr'), 'hr_loans/l1'), { status: 'pending' }));
  await assertSucceeds(deleteDoc(doc(fs('hr'), 'hr_loans/l1')));
});
