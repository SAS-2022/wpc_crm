// Attendance (user rules 2026-10-19). Phones only record events on
// `attendance/{uid}_{yyyy-MM-dd}.events` [{type, at, siteId, source}]:
//   in       – arrived at a work site (geofence)
//   out      – left the work site (geofence)
//   checkIn  – "Check in" button (only inside a site)
//   checkOut – "Check out" button
//   seen     – still at the site, from a site check (2026-10-25: after the
//              end of the work day the server asks the phone every 30 min
//              with a silent push; it answers with one GPS fix)
//   out with `check: true` – a site check found them gone
//   otStart  – "Start overtime" (2026-10-25: asked at the end + 10 min)
//   otDecline – "Not today" to that question
// The day's result is worked out here (same rules as attendance_rules.dart):
// - checked in at the first arrival, whatever the time;
// - leaving after the end of the work day (17:00) checks out at that time;
// - a manual check-out checks out at once;
// - people not allowed to leave the site (user form "Allowed to leave the
//   site", default: everyone outside the sales team and drivers; 2026-10-22)
//   who leave before the end and stay away longer than the grace time (App
//   settings `awayGraceMin`, 30 min) are checked out at the time they left;
//   coming back to the site before the end checks them in again, and the
//   time away doesn't count. Leaving within the last half hour: checked out
//   at the time they left once the work day ends;
// - people allowed to leave the site (sales team, drivers by default) stay
//   checked in when they leave early; the day closes at the end of the work day;
// - a manual check-in reopens a closed day; the time between the check-out
//   and coming back doesn't count (awayMin);
// - still open late in the evening (no exit seen): closed at the end of the
//   work day, marked 'auto' — with overtime allowed, at the last time they
//   were seen at the site instead (an arrival event, or a GPS fix the server
//   passes as lastSeenAt; 2026-10-24: a phone that stopped reporting lost the
//   evening's overtime), at most the overtime cap after the end;
// - site checks (2026-10-25, after Worker Number Two's 24 Oct: phone silent
//   from 08:04, day closed at 17:00 without overtime): `seen` moves the last
//   time seen at the site; a check that finds them gone checks out at the
//   last time they were seen there (not the time of the check: they left
//   somewhere in between). A day closed 'auto' with overtime allowed whose
//   check-out is before end + cap is `overtimeUnconfirmed` (nobody can tell
//   when they left; HR corrects it if they stayed);
// - overtime must be started (user decision 2026-10-25): site staff are
//   asked 10 min after their end ("Start overtime?", reminded once after
//   30 min) and only a confirmation (otStart, while still checked in) makes
//   the time after the end count — from the end, whenever they confirm.
//   Drivers aren't asked: on the road at end + 10 min their overtime starts
//   by itself (server, `o.drive`) and ends when they arrive home
//   (`users.homeLocation`) or at a work site; a driver at a site / home then
//   gets none. While driving, phone events after the end are ignored except
//   a manual check-out;
// - overtime allowed and started: time after the end counts (overtime) up to the
//   person's cap (`users.overtimeMaxMin`, default 3 h — user decision
//   2026-10-24); time beyond the cap and, without overtime, all time stayed
//   after the end is recorded as afterHoursMin, not counted (2026-10-20);
// - HR correction (2026-10-22, `correction` on the day, see correctedEvents):
//   replaces what the phone recorded; checkOutType 'hr';
// - arrived earlier than the check-in (2026-10-28, after Driver Number Two's
//   27 Oct: GPS at the Dammam site from 08:42, the geofence never fired, he
//   pressed Check in at 09:22): the day's first check-in starts at the
//   arrival of that stay seen by GPS (`o.arrivedAt`, server: `siteArrival`
//   over location_history; tracked people only); checkInEventAt keeps the
//   event's own time;
// - lateMin: minutes after the start of the work day they checked in
//   (startMs null = not a work day for them: no lateness); up to 15 minutes
//   is on time (grace period).

const MINUTE = 60 * 1000;

/** Check-ins up to this many whole minutes after the start aren't late (user decision 2026-10-20: 8:15 on time, 8:16 late). */
const LATE_GRACE_MIN = 15;

/** Away from the site longer than this (not allowed to leave) → checked out when they left. */
/** Break time a day before the rest is deducted (App setting `breakAllowanceMin`, user 2026-11-05). */
const BREAK_ALLOWANCE_MIN = 60;
const AWAY_GRACE_MIN = 30;

/** Overtime shorter than this counts as none (App setting `minOvertimeMin`, user decision 2026-11-10). */
const MIN_OVERTIME_MIN = 29;

/** Most overtime counted a day unless the user form sets more (user decision 2026-10-24). */
const OVERTIME_MAX_MIN = 180;

/** `users.overtimeMaxMin` when set (1 min – 24 h), else [OVERTIME_MAX_MIN]. Same as AppUser.overtimeCapMin. */
const overtimeCap = (v) => (typeof v === 'number' && v > 0 && v <= 1440 ? Math.round(v) : OVERTIME_MAX_MIN);

/** Whole minutes after the start (seconds dropped); 0 within the grace period. Same as lateMinutes in attendance_rules.dart. */
function lateMinutes(ms, graceMin = LATE_GRACE_MIN) {
  const m = Math.floor(ms / MINUTE);
  return m > graceMin ? m : 0;
}

/** Epoch ms of [minutes] past midnight, Saudi time (UTC+3), on 'yyyy-MM-dd'. */
function saudiTime(date, minutes) {
  const [y, m, d] = date.split('-').map(Number);
  return Date.UTC(y, m - 1, d) + minutes * MINUTE - 3 * 60 * MINUTE;
}

/**
 * @param {Array<{type: string, at: number, siteId?: string, source?: string, check?: boolean}>} events
 * @param {{startMs?: number|null, endMs: number, closeAllMs: number, now: number, leavesSite: boolean, overtimeAllowed: boolean, overtimeMaxMin?: number, lastSeenAt?: number|null, graceMin?: number, awayGraceMin?: number, drive?: {startAt: number, endAt?: number|null, place?: string|null}|null}} o
 *   drive: driver overtime (server: `driveOvertime` running / done on the day); place 'home' | 'site' | 'cap' | null (end unknown).
 *   graceMin: App settings `lateGraceMin` (default LATE_GRACE_MIN); awayGraceMin: `awayGraceMin` (AWAY_GRACE_MIN);
 *   overtimeMaxMin: the person's cap (OVERTIME_MAX_MIN); lastSeenAt: last GPS fix at the site (server only);
 *   arrivedAt: GPS arrival of the stay the day's first check-in falls in (server: `siteArrival`).
 *   breakAllowanceMin: break time a day before it's deducted (App setting, 60) — only for people who request
 *     breaks (else breakMin / breakOverMin stay null);
 *   breaks: the day's break requests [{id, at (asked), minutes, status pending|approved|rejected}] (2026-11-05).
 */
/** A break asked up to this long after the exit still covers it (`breakMatchSlack` in attendance_rules.dart). */
const BREAK_SLACK_MS = 5 * MINUTE;

/**
 * Gives each exit (called in time order) the latest unused break asked
 * before it (or within BREAK_SLACK_MS after); null = none. Same as
 * `breakTaker` in attendance_rules.dart.
 * @param {Array<{id?: string, at: number, minutes: number, status: string}>} breaks
 */
function breakTaker(breaks) {
  const newestFirst = breaks.filter((b) => typeof b.at === 'number').map((b, i) => ({ ...b, key: b.id ?? i }))
    .sort((a, b) => b.at - a.at);
  const used = new Set();
  return (exitAt) => {
    for (const b of newestFirst) {
      if (used.has(b.key) || b.at > exitAt + BREAK_SLACK_MS) continue;
      used.add(b.key);
      return b;
    }
    return null;
  };
}

/**
 * Overtime day (2026-11-08, user: someone needed on a Friday without making
 * Friday a work day): a manager allows overtime for one person on one date
 * (`overtime_days/{uid}_{date}`, copied to the day as `overtimeDay`;
 * o.overtimeDay = {dayOff}). On a day off / holiday (dayOff) the whole stay,
 * arrival → leaving, is overtime (no cap; time out and back isn't counted);
 * on a work day the time after the end counts as overtime without the
 * "Start overtime?" confirmation (up to the person's cap). Overtime
 * approval as usual. Same in attendance_rules.dart.
 *
 * Assigned overtime (2026-11-25, user; drivers only): o.overtimeDay.assignedMin
 * = hours a manager gave the driver for the day. The day then runs as an
 * ordinary day (no driving overtime, nothing recorded for staying late: the
 * time after the end is after-hours) and the overtime is the assigned
 * minutes, also without a check-in (user decision); a day without one closes
 * at 23:55 with no check-out.
 */
function deriveDay(events, o) {
  const assignedMin = o.overtimeDay && o.overtimeDay.assignedMin > 0 ? Math.round(o.overtimeDay.assignedMin) : null;
  if (assignedMin !== null) o = { ...o, overtimeDay: null, overtimeAllowed: false, drive: null, assignedDayOff: o.overtimeDay.dayOff === true };
  const otDay = o.overtimeDay && typeof o.overtimeDay === 'object' ? o.overtimeDay : null;
  const otDayOff = otDay !== null && otDay.dayOff === true;
  // Day off: the work day "ends" at midnight, so everything is after it.
  if (otDayOff) o = { ...o, startMs: null, endMs: o.closeAllMs - (23 * 60 + 55) * MINUTE, overtimeMaxMin: 24 * 60 };
  const s = {
    checkInAt: null, checkInSource: null, siteId: null, inside: false, lastExitAt: null,
    checkOutAt: null, checkOutType: null, closed: false, checkInEventAt: null,
  };
  const close = (at, type) => {
    s.checkOutAt = at;
    s.checkOutType = type;
    s.closed = true;
  };
  // Time between a check-out and coming back, before / after the end of the work day.
  let awayBefore = 0, awayAfter = 0;
  const reopen = (at) => {
    awayBefore += Math.max(0, Math.min(at, o.endMs) - s.checkOutAt);
    awayAfter += Math.max(0, at - Math.max(s.checkOutAt, o.endMs));
    s.closed = false;
    s.checkOutAt = null;
    s.checkOutType = null;
  };
  const graceMs = (o.awayGraceMin ?? AWAY_GRACE_MIN) * MINUTE;
  // Breaks (2026-11-05): an approved break covering the last exit gives its
  // minutes on top of the grace time before "away too long" checks out.
  const takeBreak = breakTaker(o.breaks || []);
  let allowanceMs = 0;
  // Time out of the site before the end while checked in (people who
  // request breaks): the daily break; beyond o.breakAllowanceMin it's
  // taken off the counted time (user decision 2026-11-05).
  let breakMs = 0, outSince = null;
  const backIn = (t) => {
    if (outSince !== null && !s.closed) breakMs += Math.max(0, Math.min(t, o.endMs) - outSince);
    outSince = null;
  };
  // Leaving before the work day starts isn't leaving work (2026-11-07: workers
  // moved from one site to another at 07:59): away time counts from the start.
  const startMs = typeof o.startMs === 'number' ? o.startMs : null;
  const fromStart = (t) => (startMs !== null ? Math.max(t, startMs) : t);
  // The site the person is in ('*' = unknown): an exit from another site
  // while inside one isn't leaving (2026-11-07: Wissam at the Service Center,
  // the phone's first report for the Showroom 20 km away said "exit").
  let inSite = null;
  const enter = (e) => { inSite = e.siteId || '*'; };
  const strayExit = (e) => s.inside && inSite !== null && inSite !== '*' && e.source !== 'gps' && e.check !== true
    && typeof e.siteId === 'string' && e.siteId !== '' && e.siteId !== inSite;
  const capMs = (o.overtimeMaxMin ?? OVERTIME_MAX_MIN) * MINUTE;
  // Last time the person was seen at the site (arrival / check-in events, GPS).
  let seenAt = typeof o.lastSeenAt === 'number' ? o.lastSeenAt : null;
  // Not allowed to leave, left before the end and away longer than the grace time at [t].
  const awayTooLong = (t) => !o.leavesSite && s.checkInAt !== null && !s.closed && !s.inside
    && s.lastExitAt !== null && s.lastExitAt < o.endMs && t >= fromStart(s.lastExitAt) + graceMs + allowanceMs;
  const driven = o.drive && typeof o.drive.startAt === 'number' ? o.drive : null;
  // Overtime day allowed by a manager and the drive ended at a work site
  // (2026-12-22, Alaa 20 Dec: back at 17:10, stayed until 20:18, got 10 min):
  // they work on there, so the day goes on from the arrival like anyone's.
  const resumeAt = otDay && driven && driven.place === 'site' && typeof driven.endAt === 'number' ? driven.endAt : null;
  const drive = resumeAt === null ? driven : null;
  if (resumeAt !== null) events = [...events, { type: 'in', at: resumeAt, siteId: null }];
  // Overtime started ("Start overtime") / declined.
  let confirmedAt = null, declined = false;
  const sorted = [...events].filter((e) => typeof e.at === 'number')
    // Driving overtime: only a check-out counts after it started.
    .filter((e) => !driven || e.at <= driven.startAt || (resumeAt !== null && e.at >= resumeAt) || e.type === 'checkOut' || e.type === 'hrOut')
    .sort((a, b) => a.at - b.at);
  for (const e of sorted) {
    if (awayTooLong(e.at)) { close(s.lastExitAt, 'leftSite'); outSince = null; }
    if (e.type === 'in' || e.type === 'checkIn' || e.type === 'hrIn') {
      backIn(e.at);
      seenAt = Math.max(seenAt ?? 0, e.at);
      if (s.checkInAt === null) {
        s.checkInAt = e.at;
        // At the site before the check-in (GPS): the day starts then.
        if (e.type !== 'hrIn' && typeof o.arrivedAt === 'number' && o.arrivedAt < e.at) {
          s.checkInAt = o.arrivedAt;
          s.checkInEventAt = e.at;
        }
        s.checkInSource = e.type === 'checkIn' ? 'manual' : e.type === 'hrIn' ? 'hr' : 'auto';
        s.siteId = e.siteId || null;
      } else if (s.closed) {
        // Back after the day closed: a manual check-in opens it again, and so
        // does arriving before the end after being checked out for leaving.
        const back = e.type !== 'in' || (s.checkOutType === 'leftSite' && e.at < o.endMs)
          // Overtime day allowed: coming back to a site goes on with it.
          || (otDay !== null && ['left', 'leftSite', 'endOfDay'].includes(s.checkOutType));
        if (!back) { s.inside = true; enter(e); continue; }
        reopen(e.at);
      }
      s.inside = true;
      enter(e);
      s.lastExitAt = null;
    } else if (e.type === 'otStart') {
      if (s.checkInAt !== null && !s.closed && confirmedAt === null) confirmedAt = e.at;
    } else if (e.type === 'otDecline') {
      if (s.checkInAt !== null && !s.closed) declined = true;
    } else if (e.type === 'seen') {
      backIn(e.at);
      seenAt = Math.max(seenAt ?? 0, e.at);
      if (s.checkInAt !== null && !s.closed) {
        s.inside = true;
        enter(e);
        s.lastExitAt = null;
      }
    } else if (e.type === 'out') {
      if (strayExit(e)) continue;
      const wasInside = s.inside;
      s.inside = false;
      inSite = null;
      if (s.checkInAt === null || s.closed) continue;
      // Already away when the end came (allowed to leave): the day closed at
      // the end; a later exit (e.g. geofences registered again) doesn't move it.
      if (!wasInside && o.leavesSite && !drive && e.at >= o.endMs) {
        close(Math.max(o.endMs, s.checkInAt), 'endOfDay');
        continue;
      }
      // Found gone by a site check: left after they were last seen.
      const at = e.check === true && seenAt !== null ? Math.min(e.at, Math.max(seenAt, o.endMs, s.checkInAt)) : e.at;
      s.lastExitAt = at;
      if (e.at >= o.endMs) close(at, 'left');
      else {
        const b = takeBreak(at);
        allowanceMs = b && b.status === 'approved' ? (b.minutes || 0) * MINUTE : 0;
        if (wasInside) outSince = fromStart(at);
      }
    } else if (e.type === 'checkOut' || e.type === 'hrOut') {
      if (s.checkInAt !== null && !s.closed) close(e.at, e.type === 'hrOut' ? 'hr' : 'manual');
      outSince = null;
    }
  }
  // Still out and the day still open (not checked out below for it): counts up to now.
  if (outSince !== null && !s.closed && o.now < o.endMs && !awayTooLong(o.now)) backIn(o.now);
  const overtimeOn = otDay !== null || (o.overtimeAllowed && (drive !== null || confirmedAt !== null));
  if (drive && s.checkInAt !== null && !s.closed) {
    // Driving: open until the server finds the arrival (or the cap).
    if (typeof drive.endAt === 'number') {
      const type = { home: 'arrivedHome', site: 'arrivedSite', cap: 'overtimeCap', lastJob: 'lastJob' }[drive.place] || 'auto';
      close(Math.max(drive.endAt, o.endMs, s.checkInAt), type);
    }
  } else {
    if (awayTooLong(o.now)) close(s.lastExitAt, 'leftSite');
    if (s.checkInAt !== null && !s.closed && o.now >= o.endMs && !s.inside) {
      if (o.leavesSite) close(Math.max(o.endMs, s.checkInAt), 'endOfDay');
      else close(s.lastExitAt ?? o.endMs, 'leftEarly');
    }
    if (s.checkInAt !== null && !s.closed && o.now >= o.closeAllMs) {
      // No exit seen: the end of the work day, or with overtime started the
      // last time they were seen at the site (up to the cap).
      const from = Math.max(o.endMs, s.checkInAt);
      close(overtimeOn && seenAt !== null ? Math.min(Math.max(seenAt, from), from + capMs) : from, 'auto');
    }
  }
  // Assigned overtime with no check-in: nothing to wait for after 23:55.
  if (assignedMin !== null && s.checkInAt === null && o.now >= o.closeAllMs) s.closed = true;
  let workedMin = null, countedMin = null, overtimeMin = null, afterHoursMin = null;
  if (s.closed && s.checkInAt !== null) {
    workedMin = Math.max(0, Math.round((s.checkOutAt - s.checkInAt - awayBefore - awayAfter) / MINUTE));
    const extra = Math.max(0, s.checkOutAt - Math.max(o.endMs, s.checkInAt) - awayAfter);
    let overtime = overtimeOn ? Math.min(extra, capMs) : 0;
    // Shorter than the minimum: not overtime, the time is after-hours instead.
    if (Math.round(overtime / MINUTE) < (o.minOvertimeMin ?? MIN_OVERTIME_MIN)) overtime = 0;
    overtimeMin = Math.round(overtime / MINUTE);
    afterHoursMin = Math.round((extra - overtime) / MINUTE);
    countedMin = overtimeOn
      ? Math.max(0, workedMin - afterHoursMin)
      : Math.max(0, Math.round((Math.min(s.checkOutAt, o.endMs) - s.checkInAt - awayBefore) / MINUTE));
  }
  const awayMin = Math.round((awayBefore + awayAfter) / MINUTE);
  // Breaks over the daily allowance: taken off the counted time.
  const tracksBreaks = typeof o.breakAllowanceMin === 'number';
  const breakMin = tracksBreaks ? Math.round(breakMs / MINUTE) : null;
  const breakOverMin = tracksBreaks ? Math.max(0, breakMin - o.breakAllowanceMin) : null;
  if (countedMin !== null && breakOverMin) countedMin = Math.max(0, countedMin - breakOverMin);
  if (assignedMin !== null) {
    // Staying late isn't overtime; the assigned hours are (counted on top of the normal day).
    overtimeMin = assignedMin;
    if (countedMin !== null) countedMin = (o.assignedDayOff ? 0 : countedMin) + assignedMin;
  }
  // Overtime started, no exit / arrival seen and not seen up to the cap: when it ended is unknown.
  const overtimeEndUnknown = s.closed && s.checkOutType === 'auto' && overtimeOn
    && s.checkOutAt < Math.max(o.endMs, s.checkInAt) + capMs;
  const lateMin = s.checkInAt === null || o.startMs === null || o.startMs === undefined
    ? null : lateMinutes(s.checkInAt - o.startMs, o.graceMin ?? LATE_GRACE_MIN);
  return { ...s, workedMin, countedMin, overtimeMin, afterHoursMin, lateMin, awayMin, breakMin, breakOverMin, lastSeenAt: seenAt,
    overtimeOn, overtimeConfirmedAt: confirmedAt, overtimeDeclined: declined, overtimeEndUnknown, overtimeAssignedMin: assignedMin };
}

/**
 * The day's events with HR's correction applied (`attendance.correction`
 * {checkInAt, checkOutAt?, siteId?} in epoch ms): checked in at checkInAt;
 * out at checkOutAt when given, else the phone's events after the check-in
 * go on as usual. Events of the HR types never come from phones.
 */
function correctedEvents(events, c) {
  const phone = events.filter((e) => e.type !== 'hrIn' && e.type !== 'hrOut');
  if (!c || typeof c.checkInAt !== 'number') return phone;
  const first = { type: 'hrIn', at: c.checkInAt, siteId: c.siteId || null };
  if (typeof c.checkOutAt === 'number') return [first, { type: 'hrOut', at: c.checkOutAt }];
  return [first, ...phone.filter((e) => e.at > c.checkInAt)];
}

/** Site checks this often after the end of the work day (a little early: the schedule runs every 10 min). */
const SITE_CHECK_EVERY_MS = 30 * MINUTE;
const SITE_CHECK_SLACK_MS = 5 * MINUTE;

/**
 * Whether to send a site check now (2026-10-25): overtime started, still
 * checked in and inside after the end of the work day, the overtime cap not
 * reached yet, and the last check (lastCheckAt) 30 min ago or more.
 * @param {object} d deriveDay's result
 * @param {{now: number, endMs: number, closeAllMs: number, overtimeAllowed: boolean, overtimeMaxMin?: number, lastCheckAt?: number|null}} o
 */
function siteCheckDue(d, o) {
  // An overtime day (2026-11-08) needs no "Start overtime"; o.overtimeDay = {dayOff}.
  const otDay = o.overtimeDay ? o.overtimeDay : null;
  if (otDay?.dayOff) o = { ...o, endMs: o.closeAllMs - (23 * 60 + 55) * MINUTE, overtimeMaxMin: 24 * 60 };
  if (otDay === null && (!o.overtimeAllowed || d.overtimeConfirmedAt === null)) return false;
  if (d.checkInAt === null || d.closed || !d.inside) return false;
  if (o.drive) return false;
  const from = Math.max(o.endMs, d.checkInAt);
  const capMs = (o.overtimeMaxMin ?? OVERTIME_MAX_MIN) * MINUTE;
  if (o.now < from || o.now > from + capMs || o.now >= o.closeAllMs) return false;
  return typeof o.lastCheckAt !== 'number' || o.now - o.lastCheckAt >= SITE_CHECK_EVERY_MS - SITE_CHECK_SLACK_MS;
}

/** "Start overtime?" this long after the end (user decision 2026-10-25), reminded once this much later. */
const ASK_AFTER_MS = 10 * MINUTE;
const REMIND_AFTER_MS = 30 * MINUTE;

/**
 * 'ask' | 'remind' | null (2026-10-25): site staff with overtime allowed,
 * still checked in and inside 10 min after the end, who haven't started or
 * declined overtime; asked once, reminded once 30 min later, never after
 * the cap. Drivers are never asked.
 * @param {object} d deriveDay's result
 * @param {{now: number, endMs: number, closeAllMs: number, overtimeAllowed: boolean, overtimeMaxMin?: number, driver?: boolean, askedAt?: number|null, remindedAt?: number|null}} o
 */
function overtimeAskDue(d, o) {
  if (o.overtimeDay) return null; // overtime already allowed for the day (2026-11-08)
  if (!o.overtimeAllowed || o.driver || d.checkInAt === null || d.closed || !d.inside) return null;
  if (d.overtimeConfirmedAt !== null || d.overtimeDeclined) return null;
  const from = Math.max(o.endMs, d.checkInAt);
  const capMs = (o.overtimeMaxMin ?? OVERTIME_MAX_MIN) * MINUTE;
  if (o.now < o.endMs + ASK_AFTER_MS || o.now > from + capMs || o.now >= o.closeAllMs) return null;
  if (typeof o.askedAt !== 'number') return 'ask';
  if (typeof o.remindedAt !== 'number' && o.now - o.askedAt >= REMIND_AFTER_MS - SITE_CHECK_SLACK_MS) return 'remind';
  return null;
}

/** Home counts within this radius (m) for drivers' overtime. */
const HOME_RADIUS_M = 150;
/** No position near the end by the decision time + this long: not decided, no overtime. */
const DRIVE_DECIDE_UNTIL_MS = 60 * MINUTE;
/** A fix this close to the end tells where the driver was at the end. */
const DRIVE_FRESH_MS = 15 * MINUTE;
/** Arriving home this soon after the end is the drive home, not overtime (App setting `driveHomeGraceMin`). */
const DRIVE_HOME_GRACE_MIN = 30;

/** Meters between two {lat, lng}. */
function meters(a, b) {
  const rad = Math.PI / 180;
  const dLat = (b.lat - a.lat) * rad, dLng = (b.lng - a.lng) * rad;
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(a.lat * rad) * Math.cos(b.lat * rad) * Math.sin(dLng / 2) ** 2;
  return 2 * 6371000 * Math.asin(Math.sqrt(h));
}

/** 'home' | 'site' when [p] (with accuracy) is at one of [places] [{lat, lng, radius, kind}], else null. */
function placeAt(p, places) {
  const margin = Math.min(Math.max(p.accuracy || 0, 0), 100);
  for (const pl of places) {
    if (typeof pl?.lat === 'number' && typeof pl.lng === 'number' && meters(p, pl) <= pl.radius + margin) return pl.kind;
  }
  return null;
}

/**
 * A driver's overtime (user rules 2026-10-27), from the day's GPS points
 * ({lat, lng, accuracy, t}), decided at end + the home grace (at least 10 min):
 * - at a work site or home at the end → 'none' (a drive home afterwards is
 *   not overtime);
 * - still driving at the end: arriving home within the grace → 'none' (the
 *   drive home); arriving at a site, or home later → {status: 'done', endAt,
 *   place} (overtime = end → arrival); not arrived yet → {status: 'running'}
 *   (`driveEnd` finds the arrival later);
 * - 'wait' (too early, or no fix near the end yet), 'late' (still no fix
 *   near the end an hour after the decision time: no overtime).
 * @param {{points: Array, endMs: number, now: number, homeGraceMs: number, places: Array}} o
 */
function driveDecide({ points, endMs, now, homeGraceMs, places }) {
  const decideAt = endMs + Math.max(ASK_AFTER_MS, homeGraceMs);
  if (now < decideAt) return 'wait';
  const pts = points.filter((p) => typeof p?.t === 'number' && typeof p.lat === 'number' && (p.accuracy ?? 0) <= 100)
    .sort((a, b) => a.t - b.t);
  // Where they were at the end: the last fix in the 15 min before it, else the first in the 15 min after.
  const atEnd = pts.filter((p) => p.t <= endMs && p.t >= endMs - DRIVE_FRESH_MS).at(-1)
    ?? pts.find((p) => p.t > endMs && p.t <= endMs + DRIVE_FRESH_MS);
  if (!atEnd) return now > decideAt + DRIVE_DECIDE_UNTIL_MS ? 'late' : 'wait';
  if (placeAt(atEnd, places)) return 'none';
  const arrival = firstArrival(pts.filter((p) => p.t >= endMs), places);
  if (!arrival) return { status: 'running' };
  if (arrival.place === 'home' && arrival.endAt <= endMs + homeGraceMs) return 'none';
  return { status: 'done', ...arrival };
}

/** Fixes further apart than this end a stay (nobody knows where they were in between). */
const STAY_GAP_MS = 30 * MINUTE;

/**
 * When the stay at [site] {lat, lng, radius} that [atMs] falls in began,
 * from GPS points {lat, lng, accuracy, t} (2026-10-28): walking back from
 * the last fix at or before [atMs], the earliest fix inside (radius + its
 * accuracy, up to 100 m) before a fix clearly outside (50 m more) or a gap
 * over 30 min. Rough fixes (worse than 100 m) and fixes at the edge are
 * skipped. Null when the last fix is clearly outside or older than 30 min.
 */
function siteArrival(points, site, atMs) {
  const pts = points.filter((p) => typeof p?.t === 'number' && typeof p.lat === 'number' && p.t <= atMs
    && (p.accuracy ?? 0) <= 100).sort((a, b) => b.t - a.t);
  let arrival = null, prevT = atMs;
  for (const p of pts) {
    if (prevT - p.t > STAY_GAP_MS) break;
    prevT = p.t;
    const margin = Math.min(Math.max(p.accuracy || 0, 0), 100);
    const d = meters(p, site);
    if (d <= site.radius + margin) arrival = p.t;
    else if (d - margin > site.radius + 50) break;
  }
  return arrival;
}

/** GPS presence uses fixes this fresh (2026-10-31). */
const PRESENCE_FRESH_MS = 15 * MINUTE;
/** The fixes that decide `gpsPresence` must span at least this long. */
const PRESENCE_SPAN_MS = 20 * 1000;

/**
 * Where the phone's GPS puts someone now (user report 2026-10-31: Azat showed
 * "On site" on the Attendance page while the live map had him elsewhere —
 * the phone never sent the geofence exit). [points] = the day's (or the
 * latest) location_history fixes, [sites] = their sites {id, lat, lng,
 * radius}. The last two good fixes (accuracy ≤ 100 m, not mocked, the last
 * within 15 min) must agree:
 * - both clearly outside every site (radius + accuracy + 50 m) →
 *   {inside: false, at: the first fix outside since the last one at a site};
 * - both at the same site (radius + accuracy) → {inside: true, siteId, at:
 *   the first fix of that stay};
 * - else null (can't tell). [fromStart] = the stay runs back to the first
 *   point given (the caller may look further back).
 */
function gpsPresence(points, sites, now) {
  const pts = points
    .filter((p) => typeof p?.t === 'number' && typeof p.lat === 'number' && typeof p.lng === 'number'
      && (p.accuracy ?? 0) <= 100 && p.mocked !== true)
    .sort((a, b) => a.t - b.t);
  if (pts.length < 2 || now - pts[pts.length - 1].t > PRESENCE_FRESH_MS) return null;
  // 'out' | site id | null (unsure, near the edge).
  const where = (p) => {
    const margin = Math.min(Math.max(p.accuracy || 0, 0), 100);
    let near = false;
    for (const s of sites) {
      const d = meters(p, s);
      if (d <= (s.radius || 100) + margin) return s.id;
      if (d <= (s.radius || 100) + margin + 50) near = true;
    }
    return near ? null : 'out';
  };
  const marks = pts.map(where);
  const b = marks[marks.length - 1];
  // Two fixes at least PRESENCE_SPAN_MS apart, all agreeing (2026-11-07: two
  // cached fixes of the same second when recording started said "left").
  const last = pts[pts.length - 1].t;
  let j = pts.length - 2;
  while (j >= 0 && pts[j].t > last - PRESENCE_SPAN_MS) j--;
  if (b === null || j < 0 || marks.slice(j).some((m) => m !== b)) return null;
  // Back to where the current state began.
  let i = pts.length - 1;
  if (b === 'out') {
    while (i > 0 && marks[i - 1] !== null && marks[i - 1] === 'out') i--;
    // Unsure fixes between the site and outside: the move started at the first one.
    while (i > 0 && marks[i - 1] === null) i--;
    return { inside: false, siteId: null, at: pts[i].t, fromStart: i === 0 };
  }
  while (i > 0 && marks[i - 1] === b) i--;
  return { inside: true, siteId: b, at: pts[i].t, fromStart: i === 0 };
}

/** At-site reminder (not checked in) at most this often, twice a day (2026-10-28). */
const AT_SITE_REMIND_MS = 30 * MINUTE;

/**
 * Whether to tell someone who isn't checked in that they're at their site
 * (2026-10-28): 'ask' | 'remind' | null. [sent] = RTDB
 * `attendance_at_site/{uid}` {date, count, at}.
 */
function atSiteReminderDue(sent, date, now) {
  if (!sent || sent.date !== date) return 'ask';
  if ((sent.count || 0) < 2 && now - (sent.at || 0) >= AT_SITE_REMIND_MS - 2 * MINUTE) return 'remind';
  return null;
}

/** The first arrival in [pts] (sorted): two fixes in a row at the same place (one could be driving past). */
function firstArrival(pts, places, beforeMs = Infinity) {
  for (let i = 0; i + 1 < pts.length; i++) {
    if (pts[i].t >= beforeMs) break;
    const kind = placeAt(pts[i], places);
    if (kind && placeAt(pts[i + 1], places) === kind) return { endAt: pts[i].t, place: kind };
  }
  return null;
}

/**
 * The end of a driver's overtime from their GPS points ({lat, lng, accuracy,
 * t}): arriving home or at a work site = the first of two fixes in a row
 * there (one fix could be driving past); else the cap ('cap') once a fix
 * reaches it; else, past the cap with the phone silent, the last fix with
 * place null (end unknown). Null while still driving.
 * @returns {{endAt: number, place: string|null}|null}
 */
function driveEnd({ points, startAt, now, capMs, places }) {
  const pts = points.filter((p) => typeof p?.t === 'number' && p.t >= startAt && typeof p.lat === 'number'
    && (p.accuracy ?? 0) <= 100).sort((a, b) => a.t - b.t);
  const capAt = startAt + capMs;
  const arrival = firstArrival(pts, places, capAt);
  if (arrival) return arrival;
  if (pts.some((p) => p.t >= capAt)) return { endAt: capAt, place: 'cap' };
  if (now >= capAt) return { endAt: pts.length ? pts[pts.length - 1].t : startAt, place: null };
  return null;
}

// Overtime away from the work sites (2026-11-21, user decisions; Ali Sbag's
// evenings at the Showroom / on jobs were never counted): people with
// overtime allowed AND allowed to leave the site (not drivers, who have
// their own rules above). Stored like the drivers' in `driveOvertime` with
// kind 'field'. Decided 10 min after the end from the GPS:
// - at home at the end (users.homeLocation, 150 m) → none;
// - elsewhere → running from the end (also when they don't confirm: it is
//   recorded as not confirmed and the manager approves or rejects it); the
//   phone asks "Still working?" (otStart = confirmed, otDecline = none);
// - no home set → only asked; it runs once they press Start overtime.
// It ends at the "End overtime" button (check-out), at the cap, or when they
// get home — then at the moment they LEFT the last place they stayed 10+
// min before going home: the drive home doesn't count (user decision).

/** A stay: fixes within this distance of its first one for at least STAY_MIN_MS. */
const STAY_RADIUS_M = 150;
const STAY_MIN_MS = 10 * MINUTE;

function goodPoints(points) {
  return points.filter((p) => typeof p?.t === 'number' && typeof p.lat === 'number' && typeof p.lng === 'number'
    && (p.accuracy ?? 0) <= 100 && p.mocked !== true).sort((a, b) => a.t - b.t);
}

/** Stays in sorted [pts]: [{from, to, lat, lng}] of 10+ min within 150 m of their first fix (gaps over 30 min end them). */
function staysOf(pts) {
  const out = [];
  let i = 0;
  while (i < pts.length) {
    let j = i;
    while (j + 1 < pts.length && pts[j + 1].t - pts[j].t <= STAY_GAP_MS && meters(pts[i], pts[j + 1]) <= STAY_RADIUS_M) j++;
    if (pts[j].t - pts[i].t >= STAY_MIN_MS) {
      out.push({ from: pts[i].t, to: pts[j].t, lat: pts[i].lat, lng: pts[i].lng });
      i = j + 1;
    } else i++;
  }
  return out;
}

const atHome = (p, home) => !!home && placeAt(p, [{ ...home, radius: HOME_RADIUS_M, kind: 'home' }]) === 'home';

/**
 * Field overtime decided at end + 10 min: 'wait' | 'late' | 'none' |
 * 'ask' (no home set: ask only) | 'running'.
 * @param {{points: Array, endMs: number, now: number, home: {lat: number, lng: number}|null}} o
 */
function fieldDecide({ points, endMs, now, home }) {
  const decideAt = endMs + ASK_AFTER_MS;
  if (now < decideAt) return 'wait';
  const pts = goodPoints(points);
  const atEnd = pts.filter((p) => p.t <= endMs && p.t >= endMs - DRIVE_FRESH_MS).at(-1)
    ?? pts.find((p) => p.t > endMs && p.t <= endMs + DRIVE_FRESH_MS);
  if (!home) return 'ask';
  if (!atEnd) return now > decideAt + DRIVE_DECIDE_UNTIL_MS ? 'late' : 'wait';
  return atHome(atEnd, home) ? 'none' : 'running';
}

/**
 * When field overtime started at [startAt] ended, from the GPS: home
 * reached (two fixes in a row there) → when they left the last place they
 * stayed 10+ min before it (not before the start; the drive home isn't
 * overtime), place 'lastJob'; a fix past the cap → the cap ('cap'); the
 * phone silent past the cap → the end of the last stay (else the last fix),
 * place null (end unknown). Null while it's still running.
 * [points] may start before [startAt] (a stay can run across it).
 * @returns {{endAt: number, place: string|null}|null}
 */
function fieldEnd({ points, startAt, now, capMs, home }) {
  const pts = goodPoints(points);
  const capAt = startAt + capMs;
  const after = pts.filter((p) => p.t >= startAt);
  let arrivedAt = null;
  for (let i = 0; i + 1 < after.length; i++) {
    if (after[i].t >= capAt) break;
    if (atHome(after[i], home) && atHome(after[i + 1], home)) { arrivedAt = after[i].t; break; }
  }
  const lastStayEnd = (before) => {
    const stays = staysOf(pts.filter((p) => p.t <= before && !atHome(p, home)));
    const last = stays.filter((x) => x.to >= startAt).at(-1);
    return last ? Math.min(last.to, before) : null;
  };
  if (arrivedAt !== null) return { endAt: Math.max(startAt, lastStayEnd(arrivedAt) ?? startAt), place: 'lastJob' };
  if (after.some((p) => p.t >= capAt)) return { endAt: capAt, place: 'cap' };
  if (now >= capAt) {
    const last = lastStayEnd(capAt) ?? (after.length ? after[after.length - 1].t : startAt);
    return { endAt: Math.min(Math.max(startAt, last), capAt), place: null };
  }
  return null;
}

module.exports = {
  gpsPresence, siteArrival, atSiteReminderDue, overtimeAskDue, driveDecide, driveEnd, HOME_RADIUS_M, DRIVE_HOME_GRACE_MIN,
  fieldDecide, fieldEnd, staysOf,
  deriveDay, correctedEvents, siteCheckDue, saudiTime, overtimeCap, LATE_GRACE_MIN, AWAY_GRACE_MIN, OVERTIME_MAX_MIN, BREAK_ALLOWANCE_MIN, MIN_OVERTIME_MIN, breakTaker,
};
