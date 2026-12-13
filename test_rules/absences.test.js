// Security rules for "not coming to work" reports (`absences/{uid}_{date}`).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { addDoc, collection, deleteDoc, doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';

let env;

const users = {
  worker: { role: 'worker' },
  other: { role: 'worker' },
  exec: { role: 'sales_exec', kamId: 'kam' },
  kam: { role: 'kam' },
  hr: { role: 'hr' },
  gm: { role: 'gm' },
  sm: { role: 'sales_manager' },
  fm: { role: 'factory_manager' },
  op: { role: 'operator' },
};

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
    for (const [uid, u] of Object.entries(users)) {
      await setDoc(doc(ctx.firestore(), 'users', uid), { name: uid, active: true, ...u });
    }
  });
});

const fs = (uid) => env.authenticatedContext(uid).firestore();
const absence = (uid, extra = {}) => ({
  uid, date: '2026-10-22', month: '2026-10', reason: 'sick', note: 'fever', status: 'pending', ...extra,
});

describe('absences', () => {
  test('the person reports their own day and takes it back', async () => {
    await assertSucceeds(setDoc(doc(fs('worker'), 'absences/worker_2026-10-22'), absence('worker')));
    await assertSucceeds(getDoc(doc(fs('worker'), 'absences/worker_2026-10-22')));
    await assertSucceeds(deleteDoc(doc(fs('worker'), 'absences/worker_2026-10-22')));
  });

  test('not for someone else, not under another id, only known reasons and fields', async () => {
    await assertFails(setDoc(doc(fs('other'), 'absences/worker_2026-10-22'), absence('worker')));
    await assertFails(setDoc(doc(fs('worker'), 'absences/worker_2026-10-23'), absence('worker')));
    await assertFails(setDoc(doc(fs('worker'), 'absences/worker_2026-10-22'), absence('worker', { reason: 'holiday' })));
    await assertFails(setDoc(doc(fs('worker'), 'absences/worker_2026-10-22'), absence('worker', { approved: true })));
  });

  test('others read it only from the HR area or as a supervisor', async () => {
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'absences/exec_2026-10-22'), absence('exec')));
    await assertSucceeds(getDoc(doc(fs('hr'), 'absences/exec_2026-10-22')));
    await assertSucceeds(getDoc(doc(fs('kam'), 'absences/exec_2026-10-22')));
    await assertFails(getDoc(doc(fs('worker'), 'absences/exec_2026-10-22')));
    await assertFails(deleteDoc(doc(fs('worker'), 'absences/exec_2026-10-22')));
  });

  test('the person can\'t decide; only HR / the GM, never on their own', async () => {
    await assertFails(setDoc(doc(fs('worker'), 'absences/worker_2026-10-22'), absence('worker', { status: 'accepted' })));
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'absences/worker_2026-10-22'), absence('worker')));
    const decision = { status: 'accepted', countAs: 'annual', comment: '', decidedBy: 'hr', leaveRequestId: 'r1' };
    await assertFails(updateDoc(doc(fs('worker'), 'absences/worker_2026-10-22'), { ...decision, decidedBy: 'worker' }));
    await assertFails(updateDoc(doc(fs('exec'), 'absences/worker_2026-10-22'), { ...decision, decidedBy: 'exec' }));
    await assertFails(updateDoc(doc(fs('hr'), 'absences/worker_2026-10-22'), { ...decision, decidedBy: 'gm' }));
    // The sales manager acts as HR for now (testing).
    await assertSucceeds(updateDoc(doc(fs('sm'), 'absences/worker_2026-10-22'), { ...decision, decidedBy: 'sm' }));
    // Decided: the person can no longer change or take it back.
    await assertFails(deleteDoc(doc(fs('worker'), 'absences/worker_2026-10-22')));
  });

  test('HR / GM save the approved leave for an accepted absence, not for themselves', async () => {
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'absences/worker_2026-10-22'), absence('worker')));
    const leave = (uid) => ({ uid, status: 'approved', absenceId: `${uid}_2026-10-22`, stepIndex: 0, steps: [{ role: 'hr' }] });
    await assertSucceeds(addDoc(collection(fs('hr'), 'leave_requests'), leave('worker')));
    await assertFails(addDoc(collection(fs('worker'), 'leave_requests'), leave('worker')));
    await assertFails(addDoc(collection(fs('hr'), 'leave_requests'), { ...leave('worker'), absenceId: 'nope' }));
  });

  test('HR area corrects an attendance day; the person can\'t', async () => {
    const day = { uid: 'worker', date: '2026-10-22', month: '2026-10', correction: { note: 'forgot phone' } };
    await assertFails(setDoc(doc(fs('worker'), 'attendance/worker_2026-10-22'), day));
    await assertSucceeds(setDoc(doc(fs('hr'), 'attendance/worker_2026-10-22'), day));
    await assertFails(updateDoc(doc(fs('hr'), 'attendance/worker_2026-10-22'), { closed: true }));
    await assertFails(setDoc(doc(fs('hr'), 'attendance/other_2026-10-22'), day)); // id must match
  });

  test('overtime approval: HR area / managers, never their own, only overtimeReview', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'attendance/worker_2026-10-25'), { uid: 'worker', date: '2026-10-25', overtimeMin: 90 });
      await setDoc(doc(ctx.firestore(), 'attendance/kam_2026-10-25'), { uid: 'kam', date: '2026-10-25', overtimeMin: 30 });
    });
    const review = { overtimeReview: { minutes: 60, byId: 'x', note: '' } };
    await assertSucceeds(updateDoc(doc(fs('hr'), 'attendance/worker_2026-10-25'), review));
    await assertSucceeds(updateDoc(doc(fs('kam'), 'attendance/worker_2026-10-25'), review));
    await assertFails(updateDoc(doc(fs('kam'), 'attendance/kam_2026-10-25'), review)); // own
    const changed = { overtimeReview: { minutes: 90, byId: 'y', note: '' } }; // (an unchanged write changes nothing)
    await assertFails(updateDoc(doc(fs('worker'), 'attendance/worker_2026-10-25'), changed));
    await assertFails(updateDoc(doc(fs('other'), 'attendance/worker_2026-10-25'), changed));
    await assertFails(updateDoc(doc(fs('hr'), 'attendance/worker_2026-10-25'), { ...review, overtimeMin: 200 }));
  });
});

describe('absence documents', () => {
  const put = (status, uploadedBy) => env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'absences/worker_2026-10-22'), absence('worker', { status }));
    await setDoc(doc(ctx.firestore(), 'absences/worker_2026-10-22/attachments/a1'), { uploadedBy, fileName: 'r.pdf' });
  });
  const file = (uid) => doc(fs(uid), 'absences/worker_2026-10-22/attachments/a1');

  test('the person removes their own document while it waits', async () => {
    await put('pending', 'worker');
    await assertSucceeds(deleteDoc(file('worker')));
  });

  test('not once decided, not one HR added, not someone else', async () => {
    await put('accepted', 'worker');
    await assertFails(deleteDoc(file('worker')));
    await put('pending', 'hr');
    await assertFails(deleteDoc(file('worker')));
    await put('pending', 'worker');
    await assertFails(deleteDoc(file('other')));
    await assertSucceeds(deleteDoc(file('hr')));
  });
});

describe('direct manager first (2026-10-31)', () => {
  const id = 'absences/op_2026-10-22';
  const stamped = () => env.withSecurityRulesDisabled((ctx) =>
    setDoc(doc(ctx.firestore(), id), absence('op', { managerIds: ['fm'] })));
  const step = (by, status) => ({ managerStep: { status, byId: by, comment: '' }, status: status === 'approved' ? 'pending' : 'rejected' });

  test('the manager approves: still pending, for HR', async () => {
    await stamped();
    await assertSucceeds(updateDoc(doc(fs('fm'), id), step('fm', 'approved')));
    // Once only.
    await assertFails(updateDoc(doc(fs('fm'), id), step('fm', 'rejected')));
  });

  test('the manager rejects; HR can still accept it', async () => {
    await stamped();
    await assertSucceeds(updateDoc(doc(fs('fm'), id), step('fm', 'rejected')));
    await assertSucceeds(updateDoc(doc(fs('hr'), id), { status: 'accepted', countAs: 'annual', comment: '', decidedBy: 'hr', leaveRequestId: 'r1' }));
  });

  test('nobody else takes the manager step, and it must match', async () => {
    await stamped();
    await assertFails(updateDoc(doc(fs('kam'), id), step('kam', 'approved')));
    await assertFails(updateDoc(doc(fs('op'), id), step('op', 'approved')));
    await assertFails(updateDoc(doc(fs('fm'), id), step('hr', 'approved')));
    await assertFails(updateDoc(doc(fs('fm'), id), { ...step('fm', 'approved'), status: 'accepted' }));
    await assertFails(updateDoc(doc(fs('fm'), id), { ...step('fm', 'rejected'), status: 'pending' }));
  });

  test('the person keeps but can\'t change the managers', async () => {
    await stamped();
    await assertSucceeds(setDoc(doc(fs('op'), id), absence('op', { note: 'changed' }), { merge: true }));
    await assertFails(updateDoc(doc(fs('op'), id), { managerIds: ['op'] }));
    await assertFails(setDoc(doc(fs('op'), id), absence('op')));
    await assertFails(setDoc(doc(fs('op'), 'absences/op_2026-10-23'), absence('op', { date: '2026-10-23', managerIds: ['kam'] })));
  });

  test('after the manager\'s step the person can\'t edit it', async () => {
    await stamped();
    await assertSucceeds(updateDoc(doc(fs('fm'), id), step('fm', 'approved')));
    await assertFails(setDoc(doc(fs('op'), id), absence('op', { note: 'x' }), { merge: true }));
  });
});


describe('changing a decision (2026-12-06)', () => {
  const id = 'absences/worker_2026-10-22';
  const decided = () => env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), id), absence('worker', { status: 'accepted', countAs: 'sick', decidedBy: 'gm', leaveRequestId: 'old' }));
    await setDoc(doc(ctx.firestore(), 'leave_requests/old'), { uid: 'worker', status: 'approved', absenceId: 'worker_2026-10-22' });
  });
  const change = (by) => ({
    status: 'accepted', countAs: 'annual', comment: 'no report after all', decidedBy: by, leaveRequestId: 'new',
    decisionLog: [{ status: 'accepted', countAs: 'sick', decidedBy: 'gm', changedBy: by }],
  });

  test('HR / GM / SM change an earlier decision and remove its leave', async () => {
    await decided();
    await assertSucceeds(updateDoc(doc(fs('hr'), id), change('hr')));
    await assertSucceeds(deleteDoc(doc(fs('hr'), 'leave_requests/old')));
    await assertSucceeds(updateDoc(doc(fs('sm'), id), { ...change('sm'), status: 'rejected', countAs: null, leaveRequestId: null }));
  });

  test('not the person, not a manager', async () => {
    await decided();
    await assertFails(updateDoc(doc(fs('worker'), id), change('worker')));
    await assertFails(updateDoc(doc(fs('fm'), id), change('fm')));
    await assertFails(deleteDoc(doc(fs('fm'), 'leave_requests/old')));
  });
});

describe('weather reason (2026-12-06)', () => {
  test('the person reports a day lost to weather / roads; unknown reasons still refused', async () => {
    await assertSucceeds(setDoc(doc(fs('worker'), 'absences/worker_2026-10-22'), absence('worker', { reason: 'weather' })));
    await assertFails(setDoc(doc(fs('other'), 'absences/other_2026-10-22'), absence('other', { reason: 'holiday' })));
  });
});
