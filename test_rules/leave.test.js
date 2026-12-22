// Security rules tests for leave requests and balances (cd test_rules && npm test).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, deleteDoc, deleteField, doc, getDoc, getDocs, query, setDoc, updateDoc, where } from 'firebase/firestore';

let env;

const users = {
  exec: { role: 'sales_exec', kamId: 'kam' },
  exec2: { role: 'sales_exec', kamId: 'kam2' },
  kam: { role: 'kam' },
  kam2: { role: 'kam' },
  sm: { role: 'sales_manager' },
  gm: { role: 'gm' },
  hr: { role: 'hr' },
  acc: { role: 'accounting' },
};

const steps = [
  { role: 'kam', uid: 'kam', status: 'pending' },
  { role: 'sales_manager', uid: null, status: 'pending' },
  { role: 'gm', uid: null, status: 'pending' },
  { role: 'hr', uid: null, status: 'pending' },
];
const request = (uid, over = {}) => ({
  uid, kamId: 'kam', typeId: 'annual', status: 'pending', steps, stepIndex: 0, awaitingKey: 'uid:kam', days: 2, year: 2026, ...over,
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-wpc-rules',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    for (const [uid, u] of Object.entries(users)) await setDoc(doc(db, 'users', uid), { name: uid, active: true, ...u });
    await setDoc(doc(db, 'leave_requests', 'r1'), request('exec'));
    await setDoc(doc(db, 'leave_balances', 'exec_2026'), { uid: 'exec', year: 2026, entitled: { annual: 21 } });
  });
});

const fs = (uid) => env.authenticatedContext(uid).firestore();
const r1 = (uid) => doc(fs(uid), 'leave_requests/r1');
const approveKamStep = { stepIndex: 1, awaitingKey: 'role:sales_manager', steps: steps.map((s, i) => (i === 0 ? { ...s, status: 'approved', byId: 'kam' } : s)) };

describe('sending and reading requests', () => {
  test('anyone sends their own pending request; not for someone else, not pre-approved', async () => {
    await assertSucceeds(setDoc(doc(fs('acc'), 'leave_requests/n1'), request('acc')));
    await assertFails(setDoc(doc(fs('acc'), 'leave_requests/n2'), request('exec')));
    await assertFails(setDoc(doc(fs('acc'), 'leave_requests/n3'), request('acc', { status: 'approved' })));
    await assertFails(setDoc(doc(fs('acc'), 'leave_requests/n4'), request('acc', { steps: [] })));
    // The chain must end with HR or the GM, not a friend.
    await assertFails(setDoc(doc(fs('acc'), 'leave_requests/n5'),
      request('acc', { steps: [{ role: 'kam', uid: 'exec', status: 'pending' }], awaitingKey: 'uid:exec' })));
  });

  test('owner, their KAM and the HR area read; other employees and KAMs don\'t', async () => {
    for (const uid of ['exec', 'kam', 'sm', 'gm', 'hr']) await assertSucceeds(getDoc(r1(uid)));
    for (const uid of ['exec2', 'kam2', 'acc']) await assertFails(getDoc(r1(uid)));
  });

  test('queries the app runs are allowed', async () => {
    await assertSucceeds(getDocs(query(collection(fs('exec'), 'leave_requests'), where('uid', '==', 'exec'))));
    await assertSucceeds(getDocs(query(collection(fs('kam'), 'leave_requests'), where('kamId', '==', 'kam'))));
    await assertSucceeds(getDocs(query(collection(fs('hr'), 'leave_requests'), where('awaitingKey', 'in', ['uid:hr', 'role:hr']))));
    await assertFails(getDocs(query(collection(fs('acc'), 'leave_requests'), where('awaitingKey', 'in', ['uid:acc', 'role:accounting']))));
  });
});

describe('past leave entered by HR', () => {
  const past = (uid, over = {}) => request(uid, {
    status: 'approved', awaitingKey: null, pastRecord: true, from: '2025-03-01', to: '2025-03-05',
    steps: [{ role: 'hr', uid: 'hr', status: 'approved', byId: 'hr' }], ...over,
  });
  test('HR / GM / SM record someone\'s past leave as approved; not their own, not others', async () => {
    await assertSucceeds(setDoc(doc(fs('hr'), 'leave_requests/p1'), past('exec')));
    await assertSucceeds(setDoc(doc(fs('gm'), 'leave_requests/p2'), past('exec')));
    await assertFails(setDoc(doc(fs('hr'), 'leave_requests/p3'), past('hr')));
    await assertFails(setDoc(doc(fs('kam'), 'leave_requests/p4'), past('exec')));
    await assertFails(setDoc(doc(fs('acc'), 'leave_requests/p5'), past('acc')));
    await assertFails(setDoc(doc(fs('hr'), 'leave_requests/p6'), past('exec', { pastRecord: false })));
    await assertSucceeds(deleteDoc(doc(fs('hr'), 'leave_requests/p1')));
    // The developer (SM, by email) may record their own.
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'users', 'dev'), { name: 'dev', active: true, role: 'sales_manager' }));
    const dev = env.authenticatedContext('dev', { email: 'wissam.b@woodpanelsco.com' }).firestore();
    await assertSucceeds(setDoc(doc(dev, 'leave_requests/p7'), past('dev')));
    await assertFails(setDoc(doc(fs('sm'), 'leave_requests/p8'), past('sm')));
  });
});

describe('approval in order', () => {
  test('only the current step\'s approver decides', async () => {
    await assertFails(updateDoc(r1('sm'), approveKamStep)); // SM before the KAM
    await assertFails(updateDoc(r1('kam2'), approveKamStep)); // another KAM
    await assertFails(updateDoc(r1('exec'), approveKamStep)); // the requester
    await assertSucceeds(updateDoc(r1('kam'), approveKamStep));
    // Now the sales manager's turn, not the GM's.
    await assertFails(updateDoc(r1('gm'), { stepIndex: 2, awaitingKey: 'role:gm' }));
    await assertSucceeds(updateDoc(r1('sm'), { stepIndex: 2, awaitingKey: 'role:gm' }));
  });

  test('an approver can\'t change dates, days or the owner', async () => {
    await assertFails(updateDoc(r1('kam'), { ...approveKamStep, days: 30 }));
    await assertFails(updateDoc(r1('kam'), { ...approveKamStep, uid: 'kam' }));
  });

  test('a manager can\'t approve their own request at their step', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'leave_requests/own'), request('sm', { awaitingKey: 'role:sales_manager', kamId: null })));
    await assertFails(updateDoc(doc(fs('sm'), 'leave_requests/own'), { status: 'approved', awaitingKey: null }));
  });

  test('the sales manager rejects a sales exec\'s waiting leave at any step, never approves out of turn', async () => {
    const rejected = { status: 'rejected', awaitingKey: null, steps: steps.map((s, i) => (i === 0 ? { ...s, status: 'rejected', byId: 'sm' } : s)) };
    for (const uid of ['gm', 'hr', 'kam2', 'exec', 'exec2']) await assertFails(updateDoc(r1(uid), rejected));
    await assertFails(updateDoc(r1('sm'), { ...rejected, status: 'approved' }));
    await assertFails(updateDoc(r1('sm'), { ...rejected, days: 0 }));
    await assertFails(updateDoc(r1('sm'), { ...rejected, awaitingKey: 'uid:kam' }));
    await assertSucceeds(updateDoc(r1('sm'), rejected));
    // Decided already: an approved leave can't be turned into a rejected one.
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'leave_requests/done'), request('exec', { status: 'approved', awaitingKey: null })));
    await assertFails(updateDoc(doc(fs('sm'), 'leave_requests/done'), rejected));
    // Not other staff, nor requests that aren't leave.
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'leave_requests/acc1'), request('acc'));
      await setDoc(doc(ctx.firestore(), 'leave_requests/letter'), request('exec', { isLeave: false }));
    });
    await assertFails(updateDoc(doc(fs('sm'), 'leave_requests/acc1'), rejected));
    await assertFails(updateDoc(doc(fs('sm'), 'leave_requests/letter'), rejected));
  });

  test('owner cancels while pending, can\'t approve it', async () => {
    await assertFails(updateDoc(r1('exec'), { status: 'approved', awaitingKey: null }));
    await assertSucceeds(updateDoc(r1('exec'), { status: 'cancelled', awaitingKey: null }));
    await assertFails(updateDoc(r1('exec'), { status: 'pending', awaitingKey: 'uid:kam' }));
  });

  test('HR, GM and (for now) SM may correct a request, not other managers', async () => {
    await assertSucceeds(updateDoc(r1('hr'), { days: 1 }));
    await assertSucceeds(updateDoc(r1('gm'), { days: 2 }));
    await assertSucceeds(updateDoc(r1('sm'), { days: 3 }));
    await assertFails(updateDoc(r1('kam'), { days: 4 }));
  });
});

describe('balances and settings', () => {
  test('owner and HR area read a balance; only HR / GM / SM change it', async () => {
    await assertSucceeds(getDoc(doc(fs('exec'), 'leave_balances/exec_2026')));
    await assertSucceeds(getDoc(doc(fs('exec2'), 'leave_balances/exec2_2026'))); // not created yet
    await assertSucceeds(getDoc(doc(fs('sm'), 'leave_balances/exec_2026')));
    await assertFails(getDoc(doc(fs('exec2'), 'leave_balances/exec_2026')));
    await assertFails(setDoc(doc(fs('exec'), 'leave_balances/exec_2026'), { entitled: { annual: 99 } }, { merge: true }));
    await assertFails(setDoc(doc(fs('kam'), 'leave_balances/exec_2026'), { entitled: { annual: 99 } }, { merge: true }));
    await assertSucceeds(setDoc(doc(fs('sm'), 'leave_balances/exec_2026'), { entitled: { annual: 30 } }, { merge: true }));
    await assertSucceeds(setDoc(doc(fs('hr'), 'leave_balances/exec_2026'), { entitled: { annual: deleteField() } }, { merge: true }));
  });

  test('HR / GM / SM edit leave types and holidays; others only read', async () => {
    await assertSucceeds(setDoc(doc(fs('sm'), 'settings/leaveTypes'), { types: [] }));
    await assertFails(setDoc(doc(fs('kam'), 'settings/holidays'), { dates: [] }));
    await assertSucceeds(setDoc(doc(fs('hr'), 'settings/leaveTypes'), { types: [] }));
    await assertSucceeds(setDoc(doc(fs('gm'), 'settings/holidays'), { dates: ['2026-09-23'] }));
    await assertFails(setDoc(doc(fs('exec'), 'settings/leaveTypes'), { types: [] }));
    await assertSucceeds(getDoc(doc(fs('exec'), 'settings/leaveTypes')));
  });
});

describe('request documents', () => {
  const put = (status, uploadedBy) => env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'leave_requests/r1'), request('exec', { status }));
    await setDoc(doc(ctx.firestore(), 'leave_requests/r1/attachments/a1'), { uploadedBy, fileName: 'r.pdf' });
  });
  const file = (uid) => doc(fs(uid), 'leave_requests/r1/attachments/a1');

  test('the owner removes their own document while it waits', async () => {
    await put('pending', 'exec');
    await assertSucceeds(deleteDoc(file('exec')));
  });

  test('not once decided, not one HR added, not the approver', async () => {
    await put('approved', 'exec');
    await assertFails(deleteDoc(file('exec')));
    await put('pending', 'hr');
    await assertFails(deleteDoc(file('exec')));
    await put('pending', 'exec');
    await assertFails(deleteDoc(file('kam')));
    await assertSucceeds(deleteDoc(file('hr')));
  });
});

describe('HR changes an approved leave (2026-12-06)', () => {
  const approved = () => env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'leave_requests/r1'), request('exec', { status: 'approved', awaitingKey: null, from: '2026-11-01', to: '2026-11-03' }));
  });
  const change = { from: '2026-11-02', to: '2026-11-03', days: 2, hrChanges: [{ action: 'changed', byId: 'hr', note: 'wrong dates' }] };
  const cancel = { status: 'cancelled', hrChanges: [{ action: 'cancelled', byId: 'hr', note: 'given by mistake' }] };

  test('HR / GM / SM change dates, type and days of an approved leave; others can\'t', async () => {
    await approved();
    for (const uid of ['hr', 'gm', 'sm']) await assertSucceeds(updateDoc(r1(uid), change));
    for (const uid of ['exec', 'kam', 'acc']) await assertFails(updateDoc(r1(uid), change));
  });

  test('HR / GM / SM cancel an approved leave; not the owner, not other managers', async () => {
    await approved();
    await assertFails(updateDoc(r1('exec'), cancel));
    await assertFails(updateDoc(r1('kam'), cancel));
    await assertSucceeds(updateDoc(r1('hr'), cancel));
  });

  test('cancelling can\'t touch other fields, nor re-approve or cancel a pending one', async () => {
    await approved();
    await assertFails(updateDoc(r1('hr'), { ...cancel, days: 0 }));
    await assertFails(updateDoc(r1('hr'), { status: 'pending' }));
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'leave_requests/r1'), request('exec')));
    await assertFails(updateDoc(r1('hr'), cancel));
  });

  test('HR can\'t cancel their own approved leave', async () => {
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'leave_requests/r1'),
      request('hr', { status: 'approved', awaitingKey: null })));
    await assertFails(updateDoc(r1('hr'), cancel));
  });
});
