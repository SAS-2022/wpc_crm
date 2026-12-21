'use strict';
/**
 * Poke (2026-12-20, user: "a poke button that sends a loud notification with
 * vibration" to someone late in the morning). Pure rules here, node tested in
 * poke.test.js; the callables `pokeEmployee` / `pokeReply` are in index.js.
 *
 * Who may poke [target]:
 *  - anyone told about their open follow-up (team_alerts allIds), from it,
 *  - their direct managers, department heads or warehouse supervisor,
 *  - the HR area (HR, GM, sales manager).
 * Never oneself; one poke every POKE_GAP_MS per person (by anyone).
 */
const POKE_GAP_MS = 5 * 60 * 1000;

/**
 * @param {string} callerId
 * @param {string[]} callerRoles   main + extra roles
 * @param {string} targetId
 * @param {string[]} managerIds    direct managers + department heads + supervisor
 * @param {{status?: string, uid?: string, allIds?: string[]}|null} alert
 */
function mayPoke({ callerId, callerRoles, targetId, managerIds, alert }) {
  if (!callerId || !targetId || callerId === targetId) return false;
  if (alert && alert.status === 'open' && alert.uid === targetId && (alert.allIds || []).includes(callerId)) return true;
  if ((callerRoles || []).some((r) => r === 'hr' || r === 'gm' || r === 'sales_manager')) return true;
  return (managerIds || []).includes(callerId);
}

/** Ms until [targetId] may be poked again (0 = now), from the last poke's time. */
function pokeWait(lastAtMs, nowMs) {
  if (!lastAtMs) return 0;
  return Math.max(0, lastAtMs + POKE_GAP_MS - nowMs);
}

/** The people to tell "I'm on my way": everyone who poked today, once each, newest first. */
function pokersOf(pokes) {
  const seen = new Set();
  const out = [];
  for (const p of [...(pokes || [])].sort((a, b) => (b.at || 0) - (a.at || 0))) {
    if (!p?.byId || seen.has(p.byId)) continue;
    seen.add(p.byId);
    out.push(p.byId);
  }
  return out;
}

/**
 * 'late' = "please check in" (not checked in today, checks attendance, or
 * poked from a late follow-up); 'general' = "… is asking for you" (2026-12-21,
 * user: SM / GM poke anyone, checked in or not).
 */
function pokeIssue({ target, attendance, alert }) {
  if (alert && alert.status === 'open' && alert.kind === 'late') return 'late';
  const checkedIn = !!attendance && (!!attendance.checkInAt || (attendance.events || []).length > 0);
  const checksAttendance = target?.attendanceRequired !== false && (target?.workSiteIds || []).length > 0;
  return checksAttendance && !checkedIn ? 'late' : 'general';
}

module.exports = { POKE_GAP_MS, mayPoke, pokeWait, pokersOf, pokeIssue };
