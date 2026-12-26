const test = require('node:test');
const assert = require('node:assert');
const {
  gpsPresence,
  deriveDay, correctedEvents, siteCheckDue, siteArrival, atSiteReminderDue, overtimeAskDue, driveDecide, driveEnd, saudiTime, overtimeCap, breakTaker,
} = require('./attendance');

const day = '2026-10-20';
const t = (h, m = 0) => saudiTime(day, h * 60 + m);
const base = { endMs: t(17), closeAllMs: t(23, 55), leavesSite: false, overtimeAllowed: false };
// With overtime allowed the tests confirm it at 17:01 ("Start overtime", 2026-10-25) unless `confirm: false`.
const run = (events, o = {}) => deriveDay(
  o.overtimeAllowed && o.confirm !== false ? [...events, { type: 'otStart', at: t(17, 1) }] : events,
  { ...base, now: t(12), ...o },
);

test('checked in at the first arrival, whatever the time', () => {
  const d = run([{ type: 'in', at: t(9, 40), siteId: 'hq' }, { type: 'in', at: t(10) }]);
  assert.equal(d.checkInAt, t(9, 40));
  assert.equal(d.siteId, 'hq');
  assert.equal(d.checkInSource, 'auto');
  assert.equal(d.closed, false);
});

test('leaving after 5 pm checks out at that time; overtime counts only when allowed', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(18, 30) }];
  const no = run(events, { now: t(19) });
  assert.deepEqual([no.checkOutAt, no.checkOutType, no.workedMin, no.countedMin, no.overtimeMin],
    [t(18, 30), 'left', 630, 540, 0]);
  const yes = run(events, { now: t(19), overtimeAllowed: true });
  assert.deepEqual([yes.countedMin, yes.overtimeMin], [630, 90]);
});

test('overtime under 29 minutes counts as none (after hours instead)', () => {
  const short = run([{ type: 'in', at: t(8) }, { type: 'out', at: t(17, 28) }], { now: t(19), overtimeAllowed: true });
  assert.deepEqual([short.overtimeMin, short.afterHoursMin, short.countedMin], [0, 28, 540]);
  const enough = run([{ type: 'in', at: t(8) }, { type: 'out', at: t(17, 29) }], { now: t(19), overtimeAllowed: true });
  assert.deepEqual([enough.overtimeMin, enough.afterHoursMin, enough.countedMin], [29, 0, 569]);
  const setting = run([{ type: 'in', at: t(8) }, { type: 'out', at: t(17, 10) }], { now: t(19), overtimeAllowed: true, minOvertimeMin: 0 });
  assert.equal(setting.overtimeMin, 10);
});

test('office: left at 2:40 pm and away over 30 min → checked out at 2:40', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(14, 40) }];
  assert.equal(run(events, { now: t(15, 5) }).closed, false); // could still come back
  const d = run(events, { now: t(15, 10) });
  assert.deepEqual([d.checkOutAt, d.checkOutType, d.workedMin], [t(14, 40), 'leftSite', 400]);
  assert.equal(run(events, { now: t(15, 20), awayGraceMin: 45 }).closed, false); // App settings
});

test('office: left at 4:45 pm → checked out at 4:45 once the day ends', () => {
  const d = run([{ type: 'in', at: t(8) }, { type: 'out', at: t(16, 45) }], { now: t(17, 5) });
  assert.deepEqual([d.checkOutAt, d.checkOutType], [t(16, 45), 'leftEarly']);
});

test('office: out 20 min and back → stays checked in, the time counts', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(12) }, { type: 'in', at: t(12, 20) }];
  const d = run(events, { now: t(16) });
  assert.deepEqual([d.inside, d.lastExitAt, d.closed, d.awayMin], [true, null, false, 0]);
  const out = run([...events, { type: 'out', at: t(17, 10) }], { now: t(18) });
  assert.equal(out.countedMin, 540);
});

test('office: out for an hour and back → checked in again, the hour away does not count', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(12) }, { type: 'in', at: t(13) }];
  const d = run(events, { now: t(16) });
  assert.deepEqual([d.inside, d.closed, d.checkInAt, d.awayMin], [true, false, t(8), 60]);
  const out = run([...events, { type: 'out', at: t(17, 10) }], { now: t(18) });
  assert.deepEqual([out.checkOutType, out.countedMin, out.workedMin, out.afterHoursMin], ['left', 480, 490, 10]);
});

test('office: checked out for leaving, back only after 5 pm → stays checked out', () => {
  const d = run([{ type: 'in', at: t(8) }, { type: 'out', at: t(15) }, { type: 'in', at: t(17, 20) }], { now: t(18) });
  assert.deepEqual([d.checkOutAt, d.checkOutType], [t(15), 'leftSite']);
});

test('sales / drivers: leaving during the day keeps them in; closed at 5 pm', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(9) }];
  const d = run(events, { now: t(17, 5), leavesSite: true });
  assert.deepEqual([d.checkOutAt, d.checkOutType, d.workedMin], [t(17), 'endOfDay', 540]);
});

test('sales / drivers: away at 5 pm, a later exit (geofences again) keeps the 5 pm check-out', () => {
  // Worker Number Two, 26 Oct: left at 15:27, two exits at 18:18 had moved it to 18:18.
  const events = [{ type: 'in', at: t(8, 46) }, { type: 'out', at: t(15, 27) }, { type: 'out', at: t(18, 18) }];
  const d = run(events, { now: t(18, 20), leavesSite: true, overtimeAllowed: true, confirm: false });
  assert.deepEqual([d.checkOutAt, d.checkOutType, d.afterHoursMin], [t(17), 'endOfDay', 0]);
});

test('still at the site at 5 pm: open until they leave', () => {
  const d = run([{ type: 'in', at: t(8) }], { now: t(17, 30) });
  assert.equal(d.closed, false);
});

test('no exit seen by the evening: closed at the end of the work day, marked auto', () => {
  const d = run([{ type: 'in', at: t(8) }], { now: t(23, 56) });
  assert.deepEqual([d.checkOutAt, d.checkOutType], [t(17), 'auto']);
});

test('manual check-out at once; arriving again later doesn\'t reopen, a manual check-in does', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'checkOut', at: t(15) }, { type: 'in', at: t(15, 30) }];
  const d = run(events, { now: t(16) });
  assert.deepEqual([d.checkOutAt, d.checkOutType, d.closed], [t(15), 'manual', true]);
  const again = run([...events, { type: 'checkIn', at: t(15, 31) }], { now: t(16) });
  assert.equal(again.closed, false);
  assert.equal(again.checkInAt, t(8));
  // The 31 minutes between the check-out and the check-in don't count.
  const out = run([...events, { type: 'checkIn', at: t(15, 31) }, { type: 'checkOut', at: t(16) }], { now: t(16) });
  assert.deepEqual([out.awayMin, out.countedMin], [31, 449]);
});

test('leaving before any check-in is ignored; events are taken in time order', () => {
  const d = run([{ type: 'in', at: t(9) }, { type: 'out', at: t(7) }], { now: t(10) });
  assert.equal(d.checkInAt, t(9));
  assert.equal(d.inside, true);
});

test('arriving after 5 pm: counted 0 without overtime', () => {
  const d = run([{ type: 'in', at: t(18) }, { type: 'out', at: t(19) }], { now: t(20) });
  assert.deepEqual([d.workedMin, d.countedMin, d.overtimeMin], [60, 0, 0]);
});

test('lateness from the start of the work day; none on a day off', () => {
  const events = [{ type: 'in', at: t(8, 22) }];
  assert.equal(run(events, { startMs: t(8) }).lateMin, 22);
  assert.equal(run([{ type: 'in', at: t(8, 15) + 59000 }], { startMs: t(8) }).lateMin, 0); // 8:15:59 – grace
  assert.equal(run([{ type: 'in', at: t(8, 16) }], { startMs: t(8) }).lateMin, 16);
  assert.equal(run([{ type: 'in', at: t(7, 50) }], { startMs: t(8) }).lateMin, 0);
  assert.equal(run(events, { startMs: null }).lateMin, null);
  assert.equal(run([], { startMs: t(8) }).lateMin, null);
});

test('without overtime the time stayed after the end is recorded, not counted', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(17, 45) }];
  const no = run(events, { now: t(19) });
  assert.deepEqual([no.countedMin, no.overtimeMin, no.afterHoursMin], [540, 0, 45]);
  const yes = run(events, { now: t(19), overtimeAllowed: true });
  assert.deepEqual([yes.countedMin, yes.overtimeMin, yes.afterHoursMin], [585, 45, 0]);
});

test('HR correction replaces the phone\'s events', () => {
  const phone = [{ type: 'in', at: t(9, 30) }, { type: 'out', at: t(12) }, { type: 'in', at: t(14) }];
  const full = run(correctedEvents(phone, { checkInAt: t(8), checkOutAt: t(17), siteId: 'hq' }), { now: t(18) });
  assert.deepEqual([full.checkInAt, full.checkInSource, full.siteId, full.checkOutAt, full.checkOutType, full.countedMin],
    [t(8), 'hr', 'hq', t(17), 'hr', 540]);
  // Only the check-in corrected: the phone's later events go on.
  const inOnly = run(correctedEvents(phone.slice(0, 2), { checkInAt: t(8) }), { now: t(13) });
  assert.deepEqual([inOnly.checkInAt, inOnly.closed, inOnly.checkOutType], [t(8), true, 'leftSite']);
  // No correction: HR event types written by a phone are dropped.
  assert.deepEqual(correctedEvents([...phone, { type: 'hrOut', at: t(10) }], null), phone);
});

test('overtime is capped at 3 hours unless the person has a higher cap', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(21, 30) }];
  const d = run(events, { now: t(22), overtimeAllowed: true });
  assert.deepEqual([d.workedMin, d.overtimeMin, d.afterHoursMin, d.countedMin], [810, 180, 90, 720]);
  const more = run(events, { now: t(22), overtimeAllowed: true, overtimeMaxMin: 300 });
  assert.deepEqual([more.overtimeMin, more.afterHoursMin, more.countedMin], [270, 0, 810]);
  assert.equal(overtimeCap(undefined), 180);
  assert.equal(overtimeCap(300), 300);
  assert.equal(overtimeCap(0), 180);
});

test('no exit seen, overtime allowed: closed when last seen at the site (GPS), within the cap', () => {
  const events = [{ type: 'in', at: t(8) }];
  const seen = run(events, { now: t(23, 55), overtimeAllowed: true, lastSeenAt: t(19, 10) });
  assert.deepEqual([seen.checkOutAt, seen.checkOutType, seen.overtimeMin], [t(19, 10), 'auto', 130]);
  const late = run(events, { now: t(23, 55), overtimeAllowed: true, lastSeenAt: t(23) });
  assert.deepEqual([late.checkOutAt, late.overtimeMin], [t(20), 180]);
  // Last seen before the end (the phone went quiet): the end of the work day, as before.
  const quiet = run([...events, { type: 'in', at: t(11, 20) }], { now: t(23, 55), overtimeAllowed: true, lastSeenAt: t(12, 10) });
  assert.deepEqual([quiet.checkOutAt, quiet.overtimeMin], [t(17), 0]);
  // Without overtime the evidence doesn't matter.
  const no = run(events, { now: t(23, 55), lastSeenAt: t(19, 10) });
  assert.deepEqual([no.checkOutAt, no.overtimeMin], [t(17), 0]);
});

test('an arrival event after the end counts as being seen there', () => {
  const d = run([{ type: 'in', at: t(8) }, { type: 'in', at: t(18, 30) }], { now: t(23, 55), overtimeAllowed: true });
  assert.deepEqual([d.checkOutAt, d.overtimeMin], [t(18, 30), 90]);
});

// Site checks (2026-10-25): Worker Number Two's 24 Oct — arrived 06:56, phone
// silent from 08:04, never left; closed at 17:00 without overtime.
test('silent phone, no site check answered: closed at the end, overtime unconfirmed', () => {
  const ot = { overtimeAllowed: true, now: t(23, 55) };
  const d = run([{ type: 'in', at: t(6, 56) }], { ...ot, lastSeenAt: t(8, 4) });
  assert.deepEqual([d.checkOutAt, d.checkOutType, d.overtimeMin, d.overtimeEndUnknown, d.lastSeenAt],
    [t(17), 'auto', 0, true, t(8, 4)]);
  // Without overtime there is nothing to confirm.
  assert.equal(run([{ type: 'in', at: t(6, 56) }], { now: t(23, 55) }).overtimeEndUnknown, false);
});

test('site checks answered "still here": overtime up to the last one', () => {
  const events = [{ type: 'in', at: t(6, 56) }, { type: 'seen', at: t(17, 2) }, { type: 'seen', at: t(17, 32) },
    { type: 'seen', at: t(18, 2) }];
  const open = run(events, { overtimeAllowed: true, now: t(18, 10) });
  assert.deepEqual([open.closed, open.inside], [false, true]);
  const d = run(events, { overtimeAllowed: true, now: t(23, 55) });
  assert.deepEqual([d.checkOutAt, d.checkOutType, d.overtimeMin, d.overtimeEndUnknown], [t(18, 2), 'auto', 62, true]);
  // Seen up to the cap: nothing left to confirm.
  const capped = run([...events, { type: 'seen', at: t(20, 5) }], { overtimeAllowed: true, now: t(23, 55) });
  assert.deepEqual([capped.checkOutAt, capped.overtimeMin, capped.overtimeEndUnknown], [t(20), 180, false]);
});

test('a site check that finds them gone checks out at the last time seen', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'seen', at: t(17, 2) }, { type: 'out', at: t(17, 32), check: true }];
  const d = run(events, { overtimeAllowed: true, now: t(17, 40) });
  assert.deepEqual([d.checkOutAt, d.checkOutType, d.overtimeMin, d.overtimeEndUnknown], [t(17, 2), 'left', 0, false]); // 2 min: under the 29-min minimum
  // Not seen since the end: the end of the work day.
  const early = run([{ type: 'in', at: t(8) }, { type: 'out', at: t(17, 2), check: true }], { overtimeAllowed: true, now: t(17, 5) });
  assert.deepEqual([early.checkOutAt, early.overtimeMin], [t(17), 0]);
  // A geofence exit keeps its own time.
  assert.equal(run([{ type: 'in', at: t(8) }, { type: 'out', at: t(18) }], { now: t(19) }).checkOutAt, t(18));
});

test('site checks are sent after the end, every 30 min, until the cap', () => {
  const inside = { checkInAt: t(8), closed: false, inside: true, overtimeConfirmedAt: t(17, 5) };
  const o = { endMs: t(17), closeAllMs: t(23, 55), overtimeAllowed: true };
  assert.equal(siteCheckDue({ ...inside, overtimeConfirmedAt: null }, { ...o, now: t(17, 13) }), false); // not started
  assert.equal(siteCheckDue(inside, { ...o, now: t(16, 55) }), false);
  assert.equal(siteCheckDue(inside, { ...o, now: t(17, 3) }), true);
  assert.equal(siteCheckDue(inside, { ...o, now: t(17, 13), lastCheckAt: t(17, 3) }), false);
  assert.equal(siteCheckDue(inside, { ...o, now: t(17, 30), lastCheckAt: t(17, 3) }), true); // schedule jitter
  assert.equal(siteCheckDue(inside, { ...o, now: t(20, 5) }), false); // past the 3 h cap
  assert.equal(siteCheckDue(inside, { ...o, now: t(21), overtimeMaxMin: 300 }), true);
  assert.equal(siteCheckDue(inside, { ...o, now: t(17, 3), overtimeAllowed: false }), false);
  assert.equal(siteCheckDue({ ...inside, inside: false }, { ...o, now: t(17, 3) }), false);
  assert.equal(siteCheckDue({ ...inside, closed: true }, { ...o, now: t(17, 3) }), false);
});

// Overtime has to be started (user decisions 2026-10-25).
test('site staff: staying without "Start overtime" counts nothing after the end', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(18, 30) }];
  const d = run(events, { overtimeAllowed: true, confirm: false, now: t(19) });
  assert.deepEqual([d.overtimeOn, d.overtimeMin, d.afterHoursMin, d.countedMin], [false, 0, 90, 540]);
  // Silent phone, never confirmed: no "end unknown" either.
  assert.equal(run([{ type: 'in', at: t(8) }], { overtimeAllowed: true, confirm: false, now: t(23, 55) }).overtimeEndUnknown, false);
});

test('confirmed at 6 pm, still on site → overtime counts from 5 pm', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'otStart', at: t(18) }, { type: 'out', at: t(18, 40) }];
  const d = run(events, { overtimeAllowed: true, confirm: false, now: t(19) });
  assert.deepEqual([d.overtimeConfirmedAt, d.overtimeMin, d.checkOutType], [t(18), 100, 'left']);
  // Confirming after leaving the site doesn't count.
  const after = run([{ type: 'in', at: t(8) }, { type: 'out', at: t(18) }, { type: 'otStart', at: t(18, 10) }],
    { overtimeAllowed: true, confirm: false, now: t(19) });
  assert.deepEqual([after.overtimeConfirmedAt, after.overtimeMin], [null, 0]);
  // Without overtime allowed a confirmation changes nothing.
  assert.equal(run(events, { now: t(19) }).overtimeMin, 0);
});

test('"Not today" then "Start overtime" (pressed by mistake) → overtime counts from the end', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'otDecline', at: t(17, 12) }, { type: 'otStart', at: t(17, 40) },
    { type: 'out', at: t(18) }];
  const d = run(events, { overtimeAllowed: true, confirm: false, now: t(19) });
  assert.deepEqual([d.overtimeOn, d.overtimeDeclined, d.overtimeConfirmedAt, d.overtimeMin], [true, true, t(17, 40), 60]);
});

test('"Start overtime?" asked at end + 10 min, reminded once 30 min later', () => {
  const d = { checkInAt: t(8), closed: false, inside: true, overtimeConfirmedAt: null, overtimeDeclined: false };
  const o = { endMs: t(17), closeAllMs: t(23, 55), overtimeAllowed: true };
  assert.equal(overtimeAskDue(d, { ...o, now: t(17, 5) }), null);
  assert.equal(overtimeAskDue(d, { ...o, now: t(17, 10) }), 'ask');
  assert.equal(overtimeAskDue(d, { ...o, now: t(17, 20), askedAt: t(17, 10) }), null);
  assert.equal(overtimeAskDue(d, { ...o, now: t(17, 40), askedAt: t(17, 10) }), 'remind');
  assert.equal(overtimeAskDue(d, { ...o, now: t(18, 30), askedAt: t(17, 10), remindedAt: t(17, 40) }), null);
  assert.equal(overtimeAskDue({ ...d, overtimeConfirmedAt: t(17, 12) }, { ...o, now: t(17, 40), askedAt: t(17, 10) }), null);
  assert.equal(overtimeAskDue({ ...d, overtimeDeclined: true }, { ...o, now: t(17, 40), askedAt: t(17, 10) }), null);
  assert.equal(overtimeAskDue({ ...d, inside: false }, { ...o, now: t(17, 10) }), null);
  assert.equal(overtimeAskDue(d, { ...o, now: t(17, 10), driver: true }), null);
  assert.equal(overtimeAskDue(d, { ...o, now: t(17, 10), overtimeAllowed: false }), null);
});

const site = { lat: 24.786, lng: 46.796, radius: 100, kind: 'site' };
const home = { lat: 24.70, lng: 46.70, radius: 150, kind: 'home' };
const road = { lat: 24.74, lng: 46.75 };

test('driver overtime (2026-10-27 rules): the drive home is not overtime, still on a job at 5 pm is', () => {
  const o = { endMs: t(17), homeGraceMs: 30 * 60000, places: [site, home] };
  const at = (p, h, m) => ({ ...p, accuracy: 10, t: t(h, m) });
  const decide = (points, now = t(17, 30)) => driveDecide({ ...o, points, now });
  // Decided only at end + grace.
  assert.equal(decide([at(road, 17, 0)], t(17, 20)), 'wait');
  // At the site at 5 pm, drove home 17:15–17:30: none.
  assert.equal(decide([at(site, 16, 58), at(road, 17, 15), at(home, 17, 29)]), 'none');
  // At home at 5 pm: none.
  assert.equal(decide([at(home, 16, 59), at(home, 17, 5)]), 'none');
  // Left the site before 5, home by 17:15 (two fixes): the drive home, none.
  const commute = [at(site, 16, 40), at(road, 16, 55), at(road, 17, 5), at(home, 17, 15), at(home, 17, 16)];
  assert.equal(decide(commute), 'none');
  // Driving at 5 pm and arriving at the site after it: overtime until then.
  assert.deepEqual(decide([at(road, 16, 58), at(road, 17, 10), at(site, 17, 25), at(site, 17, 26)]),
    { status: 'done', endAt: t(17, 25), place: 'site' });
  // Driving at 5 pm, not arrived by 17:30: running (driveEnd finds the arrival).
  assert.deepEqual(decide([at(road, 16, 58), at(road, 17, 29)]), { status: 'running' });
  // Home only after the grace: overtime until home.
  assert.deepEqual(decide([at(road, 16, 58), at(road, 17, 30), at(home, 17, 45), at(home, 17, 46)], t(17, 50)),
    { status: 'done', endAt: t(17, 45), place: 'home' });
  // Grace 0: any arrival home after 5 counts.
  assert.deepEqual(driveDecide({ ...o, homeGraceMs: 0, points: commute, now: t(17, 30) }),
    { status: 'done', endAt: t(17, 15), place: 'home' });
  // No fix near 5 pm: wait, then late an hour after the decision time.
  assert.equal(decide([at(road, 16, 30)], t(17, 40)), 'wait');
  assert.equal(decide([at(road, 16, 30)], t(18, 31)), 'late');
  // Rough fixes don't count.
  assert.equal(decide([{ ...road, accuracy: 300, t: t(17) }], t(17, 40)), 'wait');
});

test('driver overtime ends on arriving home or at a site (two fixes there), else the cap', () => {
  const o = { startAt: t(17), capMs: 180 * 60000, places: [site, home] };
  const at = (p, h, m) => ({ ...p, accuracy: 10, t: t(h, m) });
  const points = [at(road, 17, 10), at(home, 18, 20), at(home, 18, 21)];
  assert.deepEqual(driveEnd({ ...o, points, now: t(18, 30) }), { endAt: t(18, 20), place: 'home' });
  // Driving past the site: one fix there doesn't end it.
  assert.equal(driveEnd({ ...o, points: [at(site, 17, 30), at(road, 17, 31)], now: t(17, 40) }), null);
  assert.deepEqual(driveEnd({ ...o, points: [at(road, 19, 50), at(road, 20, 1)], now: t(20, 5) }), { endAt: t(20), place: 'cap' });
  assert.deepEqual(driveEnd({ ...o, points: [at(road, 17, 40)], now: t(20, 5) }), { endAt: t(17, 40), place: null });
  assert.equal(driveEnd({ ...o, points: [at(road, 17, 40)], now: t(19) }), null);
});

test('driving overtime on the day: open while driving, closed at the arrival', () => {
  const events = [{ type: 'in', at: t(7) }, { type: 'out', at: t(15) }, { type: 'in', at: t(18, 30) }, { type: 'out', at: t(18, 40) }];
  const o = { overtimeAllowed: true, confirm: false, leavesSite: true };
  const driving = run(events, { ...o, now: t(18), drive: { startAt: t(17) } });
  assert.deepEqual([driving.closed, driving.overtimeOn], [false, true]);
  const home = run(events, { ...o, now: t(19), drive: { startAt: t(17), endAt: t(18, 50), place: 'home' } });
  assert.deepEqual([home.checkOutAt, home.checkOutType, home.overtimeMin, home.overtimeEndUnknown], [t(18, 50), 'arrivedHome', 110, false]);
  const unknown = run(events, { ...o, now: t(20, 5), drive: { startAt: t(17), endAt: t(17, 40), place: null } });
  assert.deepEqual([unknown.checkOutType, unknown.overtimeMin, unknown.overtimeEndUnknown], ['auto', 40, true]);
  // A check-out while driving ends it.
  const out = run([...events, { type: 'checkOut', at: t(17, 30) }], { ...o, now: t(18), drive: { startAt: t(17) } });
  assert.deepEqual([out.checkOutAt, out.checkOutType, out.overtimeMin], [t(17, 30), 'manual', 30]);
  // No driving overtime: the phone's events as before (back at the site, left at 18:40).
  assert.deepEqual([run(events, { ...o, now: t(19) }).checkOutType, run(events, { ...o, now: t(19) }).overtimeMin], ['left', 0]);
});

test('GPS arrival before the check-in: the day starts then (Driver Number Two, 27 Oct)', () => {
  const events = [{ type: 'out', at: t(7, 54) }, { type: 'checkIn', at: t(9, 22), siteId: 'dmm' }];
  const d = run(events, { startMs: t(8), arrivedAt: t(8, 42), now: t(12) });
  assert.deepEqual([d.checkInAt, d.checkInEventAt, d.checkInSource, d.lateMin], [t(8, 42), t(9, 22), 'manual', 42]);
  const plain = run(events, { startMs: t(8), now: t(12) });
  assert.deepEqual([plain.checkInAt, plain.checkInEventAt], [t(9, 22), null]);
  // Never later than the event, never for HR's correction.
  assert.equal(run(events, { arrivedAt: t(9, 30) }).checkInAt, t(9, 22));
  assert.equal(run([{ type: 'hrIn', at: t(9) }], { arrivedAt: t(8) }).checkInAt, t(9));
});

test('siteArrival: start of the stay the check-in falls in', () => {
  const site = { lat: 26.4432, lng: 50.0405, radius: 100 };
  const at = (h, m, dLat, accuracy = 5) => ({ t: t(h, m), lat: site.lat + dLat, lng: site.lng, accuracy });
  const far = 0.01, near = 0.0003; // ~1.1 km, ~33 m
  const pts = [at(7, 50, far), at(8, 30, far), at(8, 42, near), at(8, 50, near), at(9, 0, far, 300) /* rough */,
    at(9, 10, 0.0012) /* edge: 133 m */, at(9, 20, near)];
  assert.equal(siteArrival(pts, site, t(9, 22)), t(8, 42));
  // Left and came back: only the last stay.
  assert.equal(siteArrival([...pts, at(9, 40, far), at(10, 0, near)], site, t(10, 5)), t(10, 0));
  // Last fix outside, or too old.
  assert.equal(siteArrival([at(8, 42, near), at(9, 0, far)], site, t(9, 22)), null);
  assert.equal(siteArrival([at(8, 42, near)], site, t(9, 22)), null);
  // A gap over 30 min ends the stay.
  assert.equal(siteArrival([at(8, 0, near), at(8, 40, near), at(9, 0, near)], site, t(9, 5)), t(8, 40));
});

test('at-site reminder: once, again 30 min later, then no more that day', () => {
  assert.equal(atSiteReminderDue(null, day, t(9)), 'ask');
  assert.equal(atSiteReminderDue({ date: '2026-10-19', count: 2, at: 0 }, day, t(9)), 'ask');
  assert.equal(atSiteReminderDue({ date: day, count: 1, at: t(9) }, day, t(9, 20)), null);
  assert.equal(atSiteReminderDue({ date: day, count: 1, at: t(9) }, day, t(9, 30)), 'remind');
  assert.equal(atSiteReminderDue({ date: day, count: 2, at: t(9) }, day, t(11)), null);
});

// gpsPresence (2026-10-31): the phone's GPS vs the geofence's "inside".
const office = { id: 'office', lat: 24.786, lng: 46.796, radius: 100 };
// ≈ 111 m per 0.001° latitude.
const fix = (min, dLat, extra = {}) => ({ t: t(9, min), lat: office.lat + dLat, lng: office.lng, accuracy: 10, ...extra });

test('gpsPresence: left the site — out since the first fix outside', () => {
  const pts = [fix(0, 0), fix(1, 0.0005), fix(2, 0.003), fix(3, 0.006), fix(4, 0.01)];
  assert.deepStrictEqual(gpsPresence(pts, [office], t(9, 5)), { inside: false, siteId: null, at: t(9, 2), fromStart: false });
});

test('gpsPresence: at the site — since the stay began', () => {
  const pts = [fix(0, 0.01), fix(1, 0.003), fix(2, 0.0002), fix(3, 0)];
  assert.deepStrictEqual(gpsPresence(pts, [office], t(9, 4)), { inside: true, siteId: 'office', at: t(9, 2), fromStart: false });
});

test('gpsPresence: one stray fix, the edge, old or rough fixes tell nothing', () => {
  // Last fix outside, one before at the site: not yet.
  assert.strictEqual(gpsPresence([fix(0, 0), fix(1, 0), fix(2, 0.01)], [office], t(9, 3)), null);
  // Just past the radius (within accuracy + 50 m).
  assert.strictEqual(gpsPresence([fix(0, 0.0013), fix(1, 0.0013)], [office], t(9, 2)), null);
  // Older than 15 min.
  assert.strictEqual(gpsPresence([fix(0, 0.01), fix(1, 0.01)], [office], t(9, 20)), null);
  // Rough or mocked fixes are left out.
  assert.strictEqual(gpsPresence([fix(0, 0.01, { accuracy: 300 }), fix(1, 0.01, { mocked: true })], [office], t(9, 2)), null);
});

test('gpsPresence: out the whole time given = fromStart', () => {
  const r = gpsPresence([fix(0, 0.01), fix(1, 0.02)], [office], t(9, 2));
  assert.strictEqual(r.inside, false);
  assert.strictEqual(r.fromStart, true);
});

test('break approved: away for the break + grace before leftSite; refused / pending: the usual grace', () => {
  const events = [{ type: 'in', at: t(8) }, { type: 'out', at: t(12) }];
  const asked = (status) => [{ id: 'b1', at: t(11, 58), minutes: 30, status }];
  // 30 min break + 30 min grace: still open at 12:50, checked out (at 12:00) from 13:00.
  assert.equal(run(events, { now: t(12, 50), breaks: asked('approved') }).closed, false);
  const late = run(events, { now: t(13), breaks: asked('approved') });
  assert.deepEqual([late.checkOutAt, late.checkOutType], [t(12), 'leftSite']);
  assert.equal(run(events, { now: t(12, 30), breaks: asked('rejected') }).checkOutType, 'leftSite');
  assert.equal(run(events, { now: t(12, 30), breaks: asked('pending') }).checkOutType, 'leftSite');
  // Asked after leaving (beyond 5 min): doesn't cover the exit.
  assert.equal(run(events, { now: t(12, 40), breaks: [{ id: 'b1', at: t(12, 10), minutes: 30, status: 'approved' }] }).checkOutType, 'leftSite');
});

test('breakTaker: each exit takes the latest unused request asked before it', () => {
  const take = breakTaker([
    { id: 'old', at: t(9), minutes: 15, status: 'rejected' },
    { id: 'new', at: t(13, 55), minutes: 30, status: 'approved' },
  ]);
  assert.equal(take(t(14)).id, 'new');
  assert.equal(take(t(15)).id, 'old');
  assert.equal(take(t(16)), null);
  assert.equal(breakTaker([{ id: 'x', at: t(10, 4), minutes: 15, status: 'approved' }])(t(10)).id, 'x'); // slack
});

test('daily break: up to the allowance free, the rest off the counted time', () => {
  const trips = (back1, back2) => [
    { type: 'in', at: t(8) },
    { type: 'out', at: t(10) }, { type: 'in', at: back1 },
    { type: 'out', at: t(13) }, { type: 'in', at: back2 },
    { type: 'out', at: t(17, 5) },
  ];
  const o = { now: t(18), breakAllowanceMin: 60, awayGraceMin: 240 };
  const ok = run(trips(t(10, 30), t(13, 30)), o); // 30 + 30 min
  assert.deepEqual([ok.breakMin, ok.breakOverMin, ok.countedMin], [60, 0, 540]);
  const over = run(trips(t(10, 30), t(13, 50)), o); // 30 + 50 min
  assert.deepEqual([over.breakMin, over.breakOverMin, over.countedMin], [80, 20, 520]);
  // Not tracked for people who don't request breaks.
  assert.equal(run(trips(t(10, 30), t(13, 50)), { now: t(18), awayGraceMin: 240 }).breakMin, null);
  // Still out now: counted so far.
  assert.equal(run([{ type: 'in', at: t(8) }, { type: 'out', at: t(10) }], { now: t(10, 20), breakAllowanceMin: 60 }).breakMin, 20);
});

// 2026-11-07: an exit from another site while inside one; leaving before the start.
test('exit from another site while inside one is not leaving', () => {
  const events = [
    { type: 'in', at: t(8, 32), siteId: 'service' },
    { type: 'out', at: t(8, 33), siteId: 'showroom' },
  ];
  const d = run(events, { now: t(10), leavesSite: true });
  assert.equal(d.inside, true);
  assert.equal(d.lastExitAt, null);
  // An exit from the site they are in still counts.
  const left = run([...events, { type: 'out', at: t(9), siteId: 'service' }], { now: t(10), leavesSite: true });
  assert.equal(left.inside, false);
  assert.equal(left.lastExitAt, t(9));
  // A GPS exit means outside every site, whichever site it names.
  const gps = run([...events, { type: 'out', at: t(9), siteId: 'showroom', source: 'gps' }], { now: t(10), leavesSite: true });
  assert.equal(gps.inside, false);
});

test('moving between sites before the start: no break time, no leftSite', () => {
  const events = [
    { type: 'in', at: t(7, 30), siteId: 'a' },
    { type: 'out', at: t(7, 59), siteId: 'a' },
    { type: 'in', at: t(8, 6), siteId: 'b' },
  ];
  const d = run(events, { now: t(10), startMs: t(8), breakAllowanceMin: 60 });
  assert.equal(d.inside, true);
  assert.equal(d.breakMin, 6);
  // Left at 07:00, grace counted from the 08:00 start: still open at 08:20.
  const early = run([{ type: 'in', at: t(6, 50) }, { type: 'out', at: t(7) }], { now: t(8, 20), startMs: t(8) });
  assert.equal(early.closed, false);
  assert.equal(run([{ type: 'in', at: t(6, 50) }, { type: 'out', at: t(7) }], { now: t(8, 31), startMs: t(8) }).checkOutType, 'leftSite');
});

test('gpsPresence: fixes of the same second tell nothing', () => {
  const p = (dLat) => ({ t: t(9, 0), lat: office.lat + dLat, lng: office.lng, accuracy: 50 });
  assert.strictEqual(gpsPresence([p(0.01), p(0.005)], [office], t(9, 1)), null);
});

// Overtime on a chosen day (2026-11-08).
test('overtime day: on a day off the whole stay is overtime, time out and back not counted', () => {
  const date = '2026-11-13'; // a Friday
  const t = (h, m = 0) => saudiTime(date, h * 60 + m);
  const base = {
    startMs: null, endMs: t(17), closeAllMs: t(23, 55), now: t(23, 59), leavesSite: false,
    overtimeAllowed: false, overtimeDay: { dayOff: true },
  };
  const events = [
    { type: 'in', at: t(8), siteId: 's' },
    { type: 'out', at: t(12), siteId: 's' },
    { type: 'in', at: t(13), siteId: 's' },
    { type: 'out', at: t(19), siteId: 's' },
  ];
  const d = deriveDay(events, base);
  assert.equal(d.checkOutAt, t(19));
  assert.equal(d.workedMin, 10 * 60);
  assert.equal(d.overtimeMin, 10 * 60);
  assert.equal(d.countedMin, 10 * 60);
  assert.equal(d.lateMin, null);
  // Without the permission the same Friday counts no overtime.
  const plain = deriveDay(events, { ...base, overtimeDay: null });
  assert.equal(plain.overtimeMin, 0);
});

test('overtime day on a work day: time after the end counts without "Start overtime", up to the cap', () => {
  const date = '2026-11-12';
  const t = (h, m = 0) => saudiTime(date, h * 60 + m);
  const o = {
    startMs: t(8), endMs: t(17), closeAllMs: t(23, 55), now: t(23, 59), leavesSite: false,
    overtimeAllowed: false, overtimeMaxMin: 180, overtimeDay: { dayOff: false },
  };
  const d = deriveDay([{ type: 'in', at: t(8), siteId: 's' }, { type: 'out', at: t(22), siteId: 's' }], o);
  assert.equal(d.overtimeMin, 180);
  assert.equal(d.overtimeOn, true);
  assert.equal(overtimeAskDue(d, { ...o, now: t(17, 15) }), null);
});

// Assigned overtime hours for drivers (2026-11-25).
test('assigned overtime: staying late records nothing, the assigned hours are the overtime', () => {
  const date = '2026-11-26';
  const t = (h, m = 0) => saudiTime(date, h * 60 + m);
  const o = {
    startMs: t(8), endMs: t(17), closeAllMs: t(23, 55), now: t(23, 59), leavesSite: true,
    overtimeAllowed: true, overtimeMaxMin: 180, overtimeDay: { dayOff: false, assignedMin: 120 },
    drive: { startAt: t(17), endAt: t(21), place: 'home' },
  };
  const d = deriveDay([{ type: 'in', at: t(8), siteId: 's' }, { type: 'out', at: t(20), siteId: 's' }], o);
  assert.equal(d.overtimeMin, 120);
  assert.equal(d.afterHoursMin, 180);
  assert.equal(d.countedMin, 9 * 60 + 120);
  assert.equal(d.overtimeAssignedMin, 120);
  // Left at the end: the hours still count.
  const early = deriveDay([{ type: 'in', at: t(8), siteId: 's' }, { type: 'checkOut', at: t(17) }], o);
  assert.equal(early.overtimeMin, 120);
});

test('assigned overtime counts without a check-in; the day closes at 23:55', () => {
  const date = '2026-11-27'; // Friday, day off
  const t = (h, m = 0) => saudiTime(date, h * 60 + m);
  const o = { startMs: null, endMs: t(17), closeAllMs: t(23, 55), now: t(12), leavesSite: true,
    overtimeAllowed: false, overtimeDay: { dayOff: true, assignedMin: 300 } };
  const open = deriveDay([], o);
  assert.equal(open.overtimeMin, 300);
  assert.equal(open.closed, false);
  const late = deriveDay([], { ...o, now: t(23, 59) });
  assert.equal(late.closed, true);
  assert.equal(late.checkInAt, null);
  assert.equal(late.workedMin, null);
  // Came in on the day off: only the assigned hours count, not the stay.
  const came = deriveDay([{ type: 'in', at: t(9), siteId: 's' }, { type: 'out', at: t(15), siteId: 's' }], { ...o, now: t(23, 59) });
  assert.equal(came.overtimeMin, 300);
  assert.equal(came.countedMin, 300);
});

// Overtime day allowed for a driver (2026-12-22): Alaa's real 20 Dec evening.
test('allowed overtime day: a driver back at the site goes on until leaving', () => {
  const T = (h, m, sec = 0) => Date.UTC(2026, 11, 20, h - 3, m, sec);
  const ev = (type, at, siteId = 'SC', more = {}) => ({ type, at, siteId, ...more });
  const events = [
    ev('in', T(7, 54, 48)), ev('out', T(16, 0, 40), 'SC', { source: 'gps' }), ev('in', T(16, 8, 37), 'WP'), ev('out', T(16, 39, 22), 'WP'),
    ev('in', T(17, 1, 10)), ev('out', T(17, 1, 11), 'SC', { source: 'gps' }), ev('in', T(17, 10, 29)), ev('checkIn', T(17, 11, 18)),
    ev('out', T(17, 39, 12)), ev('in', T(18, 1, 39)), ev('checkIn', T(19, 55, 33)), ev('in', T(20, 7, 57)),
    ev('out', T(20, 18, 45)), ev('out', T(22, 42, 56), 'WP'),
  ];
  const run = (more, now = T(23, 59)) => deriveDay(events.filter((e) => e.at <= now), {
    startMs: T(8, 0), endMs: T(17, 0), closeAllMs: T(23, 55), now, leavesSite: true, overtimeAllowed: true, overtimeMaxMin: 180,
    drive: { startAt: T(17, 0), endAt: T(17, 10, 8), place: 'site' }, ...more,
  });
  const d = run({ overtimeDay: { dayOff: false } });
  assert.equal(d.checkOutAt, T(20, 18, 45));
  assert.equal(d.checkOutType, 'left');
  assert.equal(d.overtimeMin, 176); // 17:00 to 20:18 without 17:39 to 18:01
  // Still there at 19:00: open.
  assert.equal(run({ overtimeDay: { dayOff: false } }, T(19, 0)).closed, false);
  // Without a manager's permission, or arrived home: as before.
  assert.equal(run({ overtimeDay: null }).overtimeMin, 0);
  assert.equal(run({ overtimeDay: { dayOff: false }, drive: { startAt: T(17, 0), endAt: T(18, 0), place: 'home' } }).checkOutType, 'arrivedHome');
});
