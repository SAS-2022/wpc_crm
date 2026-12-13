// Security rules for announcements (`announcements`, 2026-12-01).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, query, serverTimestamp, setDoc, updateDoc, where } from 'firebase/firestore';

let env;

const users = {
  hr: { role: 'hr' },
  sm: { role: 'sales_manager' },
  kam: { role: 'kam' },
  w1: { role: 'worker' },
  w2: { role: 'worker' },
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
    await setDoc(doc(ctx.firestore(), 'announcements/a1'), {
      title: 'Hi', body: 'Text', mustRead: true, sentBy: 'hr', recipientIds: ['w1', 'kam'], readBy: {},
    });
  });
});

const fs = (uid) => env.authenticatedContext(uid).firestore();
const draft = (by) => ({ title: 'T', body: 'B', mustRead: true, sentBy: by, recipientIds: ['w1'], readBy: {}, createdAt: serverTimestamp() });

test('HR / SM send; others cannot; sender must be themselves', async () => {
  await assertSucceeds(setDoc(doc(fs('hr'), 'announcements/n1'), draft('hr')));
  await assertSucceeds(setDoc(doc(fs('sm'), 'announcements/n2'), draft('sm')));
  await assertFails(setDoc(doc(fs('kam'), 'announcements/n3'), draft('kam')));
  await assertFails(setDoc(doc(fs('w1'), 'announcements/n4'), draft('w1')));
  await assertFails(setDoc(doc(fs('hr'), 'announcements/n5'), draft('sm')));
  await assertFails(setDoc(doc(fs('hr'), 'announcements/n6'), { ...draft('hr'), readBy: { w1: serverTimestamp() } }));
  // Arabic only is fine; no complete language, or nobody to send to, is not.
  await assertSucceeds(setDoc(doc(fs('hr'), 'announcements/n7'), { ...draft('hr'), title: '', body: '', titleAr: 'ع', bodyAr: 'ن' }));
  await assertFails(setDoc(doc(fs('hr'), 'announcements/n8'), { ...draft('hr'), body: '', titleAr: 'ع', bodyAr: '' }));
  await assertFails(setDoc(doc(fs('hr'), 'announcements/n9'), { ...draft('hr'), recipientIds: [] }));
});

test('recipients read their own; others not; senders read all', async () => {
  await assertSucceeds(getDoc(doc(fs('w1'), 'announcements/a1')));
  await assertFails(getDoc(doc(fs('w2'), 'announcements/a1')));
  await assertSucceeds(getDocs(query(collection(fs('w1'), 'announcements'), where('recipientIds', 'array-contains', 'w1'))));
  await assertFails(getDocs(collection(fs('w1'), 'announcements')));
  await assertSucceeds(getDocs(collection(fs('sm'), 'announcements')));
});

test('a recipient stamps only themselves, once, at server time', async () => {
  await assertFails(updateDoc(doc(fs('w1'), 'announcements/a1'), { 'readBy.kam': serverTimestamp() }));
  await assertFails(updateDoc(doc(fs('w1'), 'announcements/a1'), { 'readBy.w1': new Date(2020, 1, 1) }));
  await assertFails(updateDoc(doc(fs('w1'), 'announcements/a1'), { 'readBy.w1': serverTimestamp(), title: 'x' }));
  await assertFails(updateDoc(doc(fs('w2'), 'announcements/a1'), { 'readBy.w2': serverTimestamp() }));
  await assertSucceeds(updateDoc(doc(fs('w1'), 'announcements/a1'), { 'readBy.w1': serverTimestamp() }));
  await assertFails(updateDoc(doc(fs('w1'), 'announcements/a1'), { 'readBy.w1': serverTimestamp() }));
});

test('only senders delete', async () => {
  await assertFails(deleteDoc(doc(fs('w1'), 'announcements/a1')));
  await assertSucceeds(deleteDoc(doc(fs('hr'), 'announcements/a1')));
});

test('senders ask for a reminder (remindAt = server time, remindBy = self); nothing else', async () => {
  await assertSucceeds(updateDoc(doc(fs('sm'), 'announcements/a1'), { remindAt: serverTimestamp(), remindBy: 'sm' }));
  await assertFails(updateDoc(doc(fs('sm'), 'announcements/a1'), { remindAt: serverTimestamp(), remindBy: 'hr' }));
  await assertFails(updateDoc(doc(fs('sm'), 'announcements/a1'), { remindAt: new Date(2020, 1, 1), remindBy: 'sm' }));
  await assertFails(updateDoc(doc(fs('sm'), 'announcements/a1'), { remindAt: serverTimestamp(), remindBy: 'sm', title: 'x' }));
  await assertFails(updateDoc(doc(fs('w1'), 'announcements/a1'), { remindAt: serverTimestamp(), remindBy: 'w1' }));
});
