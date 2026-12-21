'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { POKE_GAP_MS, mayPoke, pokeWait, pokersOf, pokeIssue } = require('./poke');

const base = { callerId: 'm1', callerRoles: ['logistics_manager'], targetId: 'w1', managerIds: [], alert: null };

test('people told about the open follow-up may poke', () => {
  assert.equal(mayPoke({ ...base, alert: { status: 'open', uid: 'w1', allIds: ['m1', 'gm1'] } }), true);
  assert.equal(mayPoke({ ...base, alert: { status: 'done', uid: 'w1', allIds: ['m1'] } }), false);
  assert.equal(mayPoke({ ...base, alert: { status: 'open', uid: 'other', allIds: ['m1'] } }), false);
});

test('managers and the HR area may poke without a follow-up', () => {
  assert.equal(mayPoke({ ...base, managerIds: ['m1'] }), true);
  assert.equal(mayPoke({ ...base, callerRoles: ['worker', 'hr'] }), true);
  assert.equal(mayPoke({ ...base, callerRoles: ['sales_manager'] }), true);
  assert.equal(mayPoke(base), false);
});

test('never oneself', () => {
  assert.equal(mayPoke({ ...base, targetId: 'm1', callerRoles: ['gm'] }), false);
});

test('one poke every 5 minutes', () => {
  assert.equal(pokeWait(null, 1000), 0);
  assert.equal(pokeWait(1000, 1000 + 60_000), POKE_GAP_MS - 60_000);
  assert.equal(pokeWait(1000, 1000 + POKE_GAP_MS), 0);
});

test('replies go to each poker once, newest first', () => {
  assert.deepEqual(pokersOf([{ byId: 'a', at: 1 }, { byId: 'b', at: 3 }, { byId: 'a', at: 5 }, {}]), ['a', 'b']);
  assert.deepEqual(pokersOf(undefined), []);
});

test('a checked-in person or one without attendance gets the general text', () => {
  const worker = { attendanceRequired: true, workSiteIds: ['s1'] };
  assert.equal(pokeIssue({ target: worker, attendance: null, alert: null }), 'late');
  assert.equal(pokeIssue({ target: worker, attendance: { events: [{ type: 'in' }] }, alert: null }), 'general');
  assert.equal(pokeIssue({ target: worker, attendance: { checkInAt: 1 }, alert: null }), 'general');
  assert.equal(pokeIssue({ target: { workSiteIds: [] }, attendance: null, alert: null }), 'general');
  assert.equal(pokeIssue({ target: { attendanceRequired: false, workSiteIds: ['s1'] }, attendance: null, alert: null }), 'general');
  assert.equal(pokeIssue({ target: {}, attendance: { checkInAt: 1 }, alert: { status: 'open', kind: 'late' } }), 'late');
});
