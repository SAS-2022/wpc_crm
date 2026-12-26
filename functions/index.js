const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { onDocumentCreated, onDocumentDeleted, onDocumentWritten, onDocumentUpdated } = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const { onValueWritten } = require('firebase-functions/v2/database');
const admin = require('firebase-admin');
const { findMatches } = require('./duplicates');
const { coordsFromPlusCode } = require('./plusCode');
const {
  gpsPresence, deriveDay, correctedEvents, siteCheckDue, siteArrival, atSiteReminderDue, overtimeAskDue, driveDecide, driveEnd, HOME_RADIUS_M,
  fieldDecide, fieldEnd, DRIVE_HOME_GRACE_MIN, saudiTime, overtimeCap, BREAK_ALLOWANCE_MIN,
  LATE_GRACE_MIN, AWAY_GRACE_MIN, MIN_OVERTIME_MIN,
} = require('./attendance');

const SALES_ROLES = ['sales_exec', 'kam', 'sales_manager', 'gm'];

/**
 * A user's main role + extra roles (2026-11-11, `users.extraRoles`): extra
 * roles add capabilities and notices (who receives what, what a caller may
 * do); the main role alone describes the person (tracked, driver, …).
 * [u]: a DocumentSnapshot or a plain data object.
 */
function rolesOf(u) {
  const get = (k) => (u && typeof u.get === 'function' ? u.get(k) : u?.[k]);
  const extra = get('extraRoles');
  return [get('role'), ...(Array.isArray(extra) ? extra : [])].filter(Boolean);
}
/** "3 h" / "2 h 30 min" (Arabic: "3 س" / "2 س 30 د") for push texts. */
function hoursText(min, lang) {
  const h = Math.floor(min / 60), m = min % 60;
  const [hs, ms] = lang === 'ar' ? ['س', 'د'] : ['h', 'min'];
  return [h ? `${h} ${hs}` : '', m ? `${m} ${ms}` : ''].filter(Boolean).join(' ');
}

function hasRole(u, ...roles) {
  const mine = rolesOf(u);
  return roles.flat().some((r) => mine.includes(r));
}
/** Active users having any of [roles] (main or extra), as DocumentSnapshots. */
async function activeWithRoles(roles) {
  const all = await admin.firestore().collection('users').where('active', '==', true).get();
  return all.docs.filter((d) => hasRole(d, roles));
}

admin.initializeApp();

// Only Google Maps short links are followed, so this can't be used to fetch arbitrary URLs.
const ALLOWED_HOSTS = new Set([
  'maps.app.goo.gl', 'goo.gl', 'share.google', 'g.co',
  'www.google.com', 'google.com', 'maps.google.com', 'www.google.com.sa', 'google.com.sa',
]);
const NUM = '(-?\\d{1,3}\\.\\d+)';
const PATTERNS = [
  new RegExp(`!3d${NUM}!4d${NUM}`),
  new RegExp(`[?&](?:q|query|ll|destination|center)=${NUM},\\s*${NUM}`),
  new RegExp(`@${NUM},${NUM}`),
];

function coordsFromUrl(url) {
  let s = url.replace(/\+/g, ' ');
  try { s = decodeURIComponent(s); } catch (_) { /* keep raw */ }
  for (const re of PATTERNS) {
    const m = s.match(re);
    if (!m) continue;
    const lat = Number(m[1]);
    const lng = Number(m[2]);
    if (Math.abs(lat) <= 90 && Math.abs(lng) <= 180) return { lat, lng };
  }
  // Place links shared without coordinates carry a Plus Code instead.
  return coordsFromPlusCode(s);
}

async function resolve(url) {
  let current = url;
  for (let hop = 0; hop < 6; hop++) {
    let parsed;
    try { parsed = new URL(current); } catch (_) { return null; }
    if (!ALLOWED_HOSTS.has(parsed.hostname)) return null;
    const coords = coordsFromUrl(current);
    if (coords) return coords;
    const res = await fetch(current, { redirect: 'manual', signal: AbortSignal.timeout(8000) });
    const next = res.headers.get('location');
    if (!next) return null;
    current = new URL(next, current).toString();
  }
  return null;
}

/**
 * Turns Google Maps short links into coordinates, for the web app (browsers
 * can't follow them). Any active user: KAMs and sales execs paste a client's
 * link on the dashboard; imports (sales manager / GM) send up to 50 at once.
 */
exports.resolvePins = onCall({ timeoutSeconds: 120, maxInstances: 2 }, async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const me = await admin.firestore().doc(`users/${req.auth.uid}`).get();
  if (!me.exists || me.get('active') !== true) throw new HttpsError('permission-denied', 'Active users only');
  const max = hasRole(me, 'sales_manager', 'gm') ? 50 : 5;
  const urls = Array.isArray(req.data?.urls) ? req.data.urls.filter((u) => typeof u === 'string').slice(0, max) : [];
  const results = {};
  await Promise.all(urls.map(async (url) => {
    try { results[url] = await resolve(url); } catch (_) { results[url] = null; }
  }));
  return results;
});

/**
 * Before a client is added in the app: clients that look like it (see
 * duplicates.js). Runs on the server because a sales exec can only read
 * their own clients. Returns {matches: [{id, name, city, assignedTo,
 * ownerName, reasons}]}, at most 5.
 */
exports.findClientDuplicates = onCall({ maxInstances: 5 }, async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const db = admin.firestore();
  const me = await db.doc(`users/${req.auth.uid}`).get();
  if (!me.exists || me.get('active') !== true || !hasRole(me, SALES_ROLES)) {
    throw new HttpsError('permission-denied', 'Sales users only');
  }
  const d = req.data || {};
  const str = (v) => (typeof v === 'string' ? v.slice(0, 200) : '');
  const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : null);
  const draft = {
    name: str(d.name), vat: str(d.vat), companyId: str(d.companyId),
    phone: str(d.phone), mobile: str(d.mobile), lat: num(d.lat), lng: num(d.lng),
  };
  if (!draft.name.trim()) return { matches: [] };
  const snap = await db.collection('clients')
    .select('name', 'aliases', 'vat', 'companyId', 'phone', 'mobile', 'lat', 'lng', 'city', 'assignedTo')
    .get();
  const clients = snap.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
  const matches = findMatches(draft, clients);
  const owners = new Map();
  await Promise.all([...new Set(matches.map((m) => m.client.assignedTo).filter(Boolean))].map(async (uid) => {
    owners.set(uid, (await db.doc(`users/${uid}`).get()).get('name') || '');
  }));
  return {
    matches: matches.map(({ client: c, reasons }) => ({
      id: c.id,
      name: c.name || '',
      city: c.city || '',
      assignedTo: c.assignedTo || null,
      ownerName: owners.get(c.assignedTo) || '',
      reasons,
    })),
  };
});

// Push texts, same wording as the in-app list (app_en.arb / app_ar.arb).
// Leave notices that carry the approver's note in `note`.
const LEAVE_NOTE_TYPES = ['leaveRequested', 'leaveApproved', 'leaveRejected', 'leaveStepApproved', 'leaveUpdate', 'leaveChanged'];

const TEXTS = {
  en: {
    title: 'WPC CRM',
    planSubmitted: (n, c, d) => `${n} added ${c} items to their plan for ${d} – waiting for your approval`,
    planApproved: (n, c, d) => `${n} approved your plan for ${d}`,
    planRejected: (n, c, d) => `${n} rejected an item in your plan for ${d}`,
    planChanged: (n, c, d) => `${n} changed your plan for ${d}`,
    planItemsAdded: (n, c, d) => `${n} added ${c} item(s) to your plan for ${d}`,
    visitComment: (n, c, d, o, x) => `${x.reply ? `${n} replied on the visit to` : `${n} commented on your visit to`} ${x.client}: “${x.note}”`,
    clientVisitAssigned: (n, c, d, o, x) => c > 0 ? `${n} asked you to visit ${x.client} (${c} location${c === 1 ? '' : 's'})` : `${n} asked you to visit ${x.client}`,
    clientVisitedByOther: (n, c, d, o, x) => `${n} ${x.call ? 'called' : 'visited'} your client ${x.client}${x.note ? ` · ${x.note}` : ''}`,
    kamMeeting: (n, c, d, o, x) => x.kamTasks
      ? `${n} added ${c} task${c === 1 ? '' : 's'} to your meeting of ${d}`
      : `${n} set a meeting with you on ${d}${c > 0 ? ` with ${c} task${c === 1 ? '' : 's'}` : ''}`,
    kamTaskDone: (n, c, d, o, x) => `${n} finished “${x.client}”: “${x.note}”`,
    kamTaskByKam: (n, c, d, o, x) => x.reopened ? `${n} opened “${x.client}” again` : `${n} added a task: “${x.client}”`,
    hrActionIssued: (n, c, d, o, x) => `HR sent you ${x.hrKind}: “${x.note}” – open the app to read and accept it`,
    hrActionAccepted: (n, c, d, o, x) => `${o} accepted ${x.hrKind}: “${x.note}”`,
    hrKind: { warning: 'a warning', deduction: 'a deduction', reward: 'a reward', note: 'a note' },
    loanRequested: (n, c, d, o, x) => `${n} asks you to approve ${o}'s ${x.loanKind} of ${c} SAR`,
    loanApproved: (n, c, d, o, x) => `${n} approved ${o}'s ${x.loanKind} of ${c} SAR${x.note ? ` – “${x.note}”` : ''}`,
    loanRejected: (n, c, d, o, x) => `${n} rejected ${o}'s ${x.loanKind} of ${c} SAR${x.note ? ` – “${x.note}”` : ''}`,
    loanKind: { advance: 'salary advance', loan: 'loan', other: 'other payment' },
    clientsTransferredIn: (n, c) => `${n} moved ${c} clients to you`,
    clientsTransferredOut: (n, c, d, o) => `${n} moved ${c} of your clients to ${o || 'Unassigned'}`,
    tracking_gpsOff: (n) => `${n} turned off location (GPS)`,
    tracking_locationDenied: (n) => `${n} removed the app's location permission`,
    tracking_notAlways: (n) => `${n} allowed location only while using the app – tracking stops in the background`,
    tracking_battery: (n) => `${n} turned on battery optimization for WPC CRM – tracking may stop`,
    tracking_notificationsOff: (n) => `${n} turned off notifications for WPC CRM`,
    tracking_offline: (n) => `${n} has been offline for over 30 minutes during work hours`,
    tracking_noAnswer: (n, c, d, o, x) => `${n}'s phone has sent nothing since ${x.time} (${c} min) and didn't answer a wake-up check – the app may be closed, or the phone off or without signal`,
    leaveRequested: (n, c, d, o) => `Leave request from ${o} – waiting for your approval`,
    leaveApproved: (n) => `${n} approved your request`,
    leaveRejected: (n) => `${n} rejected your request`,
    leaveStepApproved: (n) => `${n} approved your request – now waiting for the final approval`,
    leaveChanged: (n, c, d, o, x) => x.hrCancelled ? `${n} cancelled your approved leave` : `${n} changed your approved leave`,
    leaveReminder: (n, c, d, o) => `Reminder: ${o}'s request has been waiting ${c} day(s) for your approval`,
    leaveUpdate_sent: (n, c, d, o) => `${o} sent a leave request – for your information`,
    leaveUpdate_stepApproved: (n, c, d, o) => `${n} approved ${o}'s request – now waiting for the final approval`,
    leaveUpdate_approved: (n, c, d, o) => `${n} gave the final approval to ${o}'s request`,
    leaveUpdate_rejected: (n, c, d, o) => `${n} rejected ${o}'s request`,
    leaveUpdate_cancelled: (n, c, d, o) => `${o} cancelled their request`,
    clientStatusRequested: (n, c, d, o, x) => `${n} asked to mark ${x.client} as ${x.status} – waiting for your approval`,
    clientStatusApproved: (n, c, d, o, x) => `${n} approved: ${x.client} is now ${x.status}`,
    clientStatusRejected: (n, c, d, o, x) => `${n} rejected marking ${x.client} as ${x.status}`,
    updateReminder: (n) => `${n} asks you to update WPC CRM to the latest version – tap to update`,
    registrationRequested: (n, c, d, o) => `${o} registered an account – waiting for your approval`,
    attendanceCheckedIn: (n, c, d, o, x) => `${x.self ? 'You are checked in' : `${n} checked in`}${x.site ? ` at ${x.site}` : ''} at ${x.time}${c > 0 ? ` – ${c} min late` : ''}`,
    attendanceLate: (n, c, d, o, x) => `You haven't checked in yet – your work day started at ${x.time}. Please be at work soon.`,
    attendanceAtSite: (n, c, d, o, x) => `You're at ${x.site || 'your work site'} since ${x.time} but not checked in – open the app and check in.`,
    overtimeStarted: (n, c, d, o, x) => (x.field
      ? `${n} is still working away from the work site after the end of the shift (${x.time}) – overtime is recorded; approve it later on the Attendance page`
      : x.driving
      ? (x.self
        ? `Your shift ended at ${x.time} while you're on the road – overtime started. It ends when you arrive home or at the work site.`
        : `${n} is still driving after the end of the shift (${x.time}) – overtime started, until they arrive home or at the work site`)
      : `${n} started overtime${x.site ? ` at ${x.site}` : ''} (counted from ${x.time}) – approve it later on the Attendance page`),
    overtimeAsk: (n, c, d, o, x) => x.fieldAsk
      ? `Your shift ended at ${x.time}. Still working? Open the app and tap "Start overtime" – it counts from ${x.time} until you end it.`
      : x.field
      ? `Your shift ended at ${x.time} and you're not at home – your overtime is being recorded. Open the app to confirm you're working, or tap "I'm not working".`
      : `${c > 0 ? 'Reminder: ' : ''}Your shift ended at ${x.time} and you're still at ${x.site || 'the work site'}. Working overtime? Open the app and tap "Start overtime" – it counts from ${x.time}.`,
    absenceReported: (n, c, d, o, x) => `${o} won't be at work on ${d} – ${x.reason}${x.note ? `: ${x.note}` : ''}`,
    status: { active: 'Active', closed: 'Closed', notWorking: 'Not working' },
    absence: { sick: 'Sick', tired: 'Tired', cantCome: "Can't come", weather: 'Weather / roads' },
    absenceAccepted: (n, c, d, o, x) => `${n} accepted your absence on ${d} as ${x.leave}`,
    absenceRejected: (n, c, d) => `${n} didn't accept your absence on ${d} – it counts as an absence day`,
    teamOnLeave: (n, c, d, o, x) => `${o} is on leave: ${x.range}`,
    leave: { sick: 'sick leave', annual: 'annual leave', excused: 'an excused absence (not deducted)' },
    earlyCheckoutRequested: (n, c, d, o, x) => `${o} asks to leave early today${x.note ? ` – ${x.note}` : ''}`,
    earlyCheckoutApproved: (n) => `${n} approved your early check-out – you can check out now`,
    earlyCheckoutRejected: (n, c, d, o, x) => `${n} didn't approve your early check-out${x.note ? ` – ${x.note}` : ''}`,
    breakRequested: (n, c, d, o, x) => `${o} asks for a ${c} min break${x.note ? ` – ${x.note}` : ''}`,
    // Team follow-ups (2026-11-11): first notice (late only) / escalation.
    teamAlert: (n, c, d, o, x) => (x.first
      ? `${o} hasn't checked in yet – their work day started at ${x.time}. Tap to record the action taken.`
      : `No action yet (${c} min): ${o} ${x.alertWhat}. ${n} was told first. Tap to take action.`),
    // Poke (2026-12-20): a manager's loud nudge to someone late, and the reply.
    poke: (n, c, d, o, x) => x.general ? `${n} is asking for you – please answer now.` : `${n} is waiting for you – please check in now.`,
    pokeReply: (n) => `${n} is on the way.`,
    alertWhat: {
      late: (x) => `hasn't checked in (work day started at ${x.time})`,
      break: () => 'asked for a break',
      earlyCheckout: () => 'asked to leave early',
      absence: () => "reported they won't come to work",
    },
    breakApproved: (n, c) => `${n} approved your ${c} min break – you may leave the site`,
    overtimeDayAllowed: (n, c, d, o, x) => (c > 0
      ? `${n} gave you ${hoursText(c, 'en')} of overtime on ${d} – staying late that day isn't recorded as overtime`
      : `${n} allowed you overtime on ${d} – your time at the site counts as overtime`) + (x.note ? ` – ${x.note}` : ''),
    breakRejected: (n, c, d, o, x) => `${n} didn't approve your break${x.note ? ` – ${x.note}` : ''}`,
    vehicleRenewalDue: (n, c, d, o, x) => (c > 0
      ? `${x.vehicle}: ${x.renewal} expires in ${c} days (${d})`
      : `${x.vehicle}: ${x.renewal} has expired (${d})`),
    renewal: { registration: 'registration (Istimara)', insurance: 'insurance', inspection: 'periodic inspection (Fahas)', operatingCard: 'operating card (work permit)' },
    vehicleOilDue: (n, c, d, o, x) => (c > 0
      ? `${x.vehicle}: oil change due in ${c} km (at ${x.km} km)`
      : `${x.vehicle}: oil change is due (was due at ${x.km} km)`),
    companyDocExpiry: (n, c, d, o, x) => (c > 0
      ? `${x.note} expires in ${c} days (${d})`
      : `${x.note} has expired (${d})`),
    idExpiry: (n, c, d, o, x) => (c > 0
      ? `${x.note}'s ${x.idType} expires in ${c} days (${d})`
      : `${x.note}'s ${x.idType} has expired (${d})`),
  },
  ar: {
    title: 'WPC CRM',
    planSubmitted: (n, c, d) => `أضاف ${n} ${c} عنصر إلى خطته ليوم ${d} – بانتظار موافقتك`,
    planApproved: (n, c, d) => `وافق ${n} على خطتك ليوم ${d}`,
    planRejected: (n, c, d) => `رفض ${n} عنصراً في خطتك ليوم ${d}`,
    planChanged: (n, c, d) => `عدّل ${n} خطتك ليوم ${d}`,
    planItemsAdded: (n, c, d) => `أضاف ${n} ${c} عنصر إلى خطتك ليوم ${d}`,
    visitComment: (n, c, d, o, x) => `${x.reply ? `ردّ ${n} على زيارة` : `علّق ${n} على زيارتك إلى`} ${x.client}: «${x.note}»`,
    clientVisitAssigned: (n, c, d, o, x) => c > 0 ? `طلب منك ${n} زيارة ${x.client} (${c} موقع)` : `طلب منك ${n} زيارة ${x.client}`,
    clientVisitedByOther: (n, c, d, o, x) => `${x.call ? 'اتصل' : 'زار'} ${n} عميلك ${x.client}${x.note ? ` · ${x.note}` : ''}`,
    kamMeeting: (n, c, d, o, x) => x.kamTasks
      ? `أضاف ${n} ${c} مهمة إلى اجتماعك بتاريخ ${d}`
      : `حدد ${n} اجتماعًا معك بتاريخ ${d}${c > 0 ? ` مع ${c} مهمة` : ''}`,
    kamTaskDone: (n, c, d, o, x) => `أنهى ${n} «${x.client}»: «${x.note}»`,
    kamTaskByKam: (n, c, d, o, x) => x.reopened ? `أعاد ${n} فتح «${x.client}»` : `أضاف ${n} مهمة: «${x.client}»`,
    hrActionIssued: (n, c, d, o, x) => `أرسلت لك الموارد البشرية ${x.hrKind}: «${x.note}» – افتح التطبيق لقراءته وقبوله`,
    hrActionAccepted: (n, c, d, o, x) => `قبل ${o} ${x.hrKind}: «${x.note}»`,
    hrKind: { warning: 'إنذارًا', deduction: 'خصمًا', reward: 'مكافأة', note: 'ملاحظة' },
    loanRequested: (n, c, d, o, x) => `يطلب ${n} موافقتك على ${x.loanKind} لـ ${o} بمبلغ ${c} ريال`,
    loanApproved: (n, c, d, o, x) => `وافق ${n} على ${x.loanKind} لـ ${o} بمبلغ ${c} ريال${x.note ? ` – «${x.note}»` : ''}`,
    loanRejected: (n, c, d, o, x) => `رفض ${n} ${x.loanKind} لـ ${o} بمبلغ ${c} ريال${x.note ? ` – «${x.note}»` : ''}`,
    loanKind: { advance: 'سلفة على الراتب', loan: 'قرض', other: 'دفعة أخرى' },
    clientsTransferredIn: (n, c) => `نقل ${n} ${c} عميل إليك`,
    clientsTransferredOut: (n, c, d, o) => `نقل ${n} ${c} من عملائك إلى ${o || 'غير مُسند'}`,
    tracking_gpsOff: (n) => `أوقف ${n} خدمة الموقع (GPS)`,
    tracking_locationDenied: (n) => `ألغى ${n} إذن الموقع للتطبيق`,
    tracking_notAlways: (n) => `سمح ${n} بالموقع أثناء استخدام التطبيق فقط – يتوقف التتبع في الخلفية`,
    tracking_battery: (n) => `فعّل ${n} تحسين البطارية لتطبيق WPC CRM – قد يتوقف التتبع`,
    tracking_notificationsOff: (n) => `أوقف ${n} الإشعارات لتطبيق WPC CRM`,
    tracking_offline: (n) => `${n} غير متصل منذ أكثر من 30 دقيقة خلال ساعات العمل`,
    tracking_noAnswer: (n, c, d, o, x) => `لم يرسل هاتف ${n} شيئاً منذ الساعة ${x.time} (${c} دقيقة) ولم يستجب لفحص التنبيه – قد يكون التطبيق مغلقاً أو الهاتف مطفأً أو بلا شبكة`,
    leaveRequested: (n, c, d, o) => `طلب من ${o} – بانتظار موافقتك`,
    leaveApproved: (n) => `وافق ${n} على طلبك`,
    leaveRejected: (n) => `رفض ${n} طلبك`,
    leaveStepApproved: (n) => `وافق ${n} على طلبك – بانتظار الموافقة النهائية`,
    leaveChanged: (n, c, d, o, x) => x.hrCancelled ? `ألغى ${n} إجازتك الموافق عليها` : `عدّل ${n} إجازتك الموافق عليها`,
    leaveReminder: (n, c, d, o) => `تذكير: طلب ${o} بانتظار موافقتك منذ ${c} يوم`,
    leaveUpdate_sent: (n, c, d, o) => `طلب إجازة جديد من ${o} – للعلم`,
    leaveUpdate_stepApproved: (n, c, d, o) => `وافق ${n} على طلب ${o} – بانتظار الموافقة النهائية`,
    leaveUpdate_approved: (n, c, d, o) => `أعطى ${n} الموافقة النهائية على طلب ${o}`,
    leaveUpdate_rejected: (n, c, d, o) => `رفض ${n} طلب ${o}`,
    leaveUpdate_cancelled: (n, c, d, o) => `أُلغي طلب ${o}`,
    clientStatusRequested: (n, c, d, o, x) => `طلب ${n} تحويل ${x.client} إلى ${x.status} – بانتظار موافقتك`,
    clientStatusApproved: (n, c, d, o, x) => `وافق ${n}: ${x.client} أصبح ${x.status}`,
    clientStatusRejected: (n, c, d, o, x) => `رفض ${n} تحويل ${x.client} إلى ${x.status}`,
    updateReminder: (n) => `يطلب ${n} تحديث تطبيق WPC CRM إلى أحدث إصدار – اضغط للتحديث`,
    registrationRequested: (n, c, d, o) => `سجّل ${o} حساباً – بانتظار موافقتك`,
    attendanceCheckedIn: (n, c, d, o, x) => `${x.self ? 'تم تسجيل حضورك' : `سجّل ${n} حضوره`}${x.site ? ` في ${x.site}` : ''} الساعة ${x.time}${c > 0 ? ` – متأخر ${c} دقيقة` : ''}`,
    attendanceLate: (n, c, d, o, x) => `لم تسجّل حضورك بعد – بدأ يوم عملك الساعة ${x.time}. يرجى الحضور إلى العمل قريباً.`,
    attendanceAtSite: (n, c, d, o, x) => `أنت في ${x.site || 'موقع العمل'} منذ الساعة ${x.time} ولم تسجّل حضورك – افتح التطبيق وسجّل الحضور.`,
    overtimeStarted: (n, c, d, o, x) => (x.field
      ? `${n} ما زال يعمل خارج موقع العمل بعد نهاية الدوام (${x.time}) – يُسجَّل العمل الإضافي؛ اعتمده لاحقاً من صفحة الحضور`
      : x.driving
      ? (x.self
        ? `انتهى دوامك الساعة ${x.time} وأنت في الطريق – بدأ العمل الإضافي. ينتهي عند وصولك إلى المنزل أو موقع العمل.`
        : `${n} ما زال يقود بعد نهاية الدوام (${x.time}) – بدأ العمل الإضافي حتى يصل إلى المنزل أو موقع العمل`)
      : `بدأ ${n} العمل الإضافي${x.site ? ` في ${x.site}` : ''} (يُحتسب من ${x.time}) – اعتمده لاحقاً من صفحة الحضور`),
    overtimeAsk: (n, c, d, o, x) => x.fieldAsk
      ? `انتهى دوامك الساعة ${x.time}. هل ما زلت تعمل؟ افتح التطبيق واضغط «بدء العمل الإضافي» – يُحتسب من ${x.time} حتى تنهيه.`
      : x.field
      ? `انتهى دوامك الساعة ${x.time} ولست في المنزل – يُسجَّل عملك الإضافي. افتح التطبيق لتأكيد أنك تعمل، أو اضغط «لا أعمل».`
      : `${c > 0 ? 'تذكير: ' : ''}انتهى دوامك الساعة ${x.time} وما زلت في ${x.site || 'موقع العمل'}. هل ستعمل وقتاً إضافياً؟ افتح التطبيق واضغط «بدء العمل الإضافي» – يُحتسب من ${x.time}.`,
    absenceReported: (n, c, d, o, x) => `${o} لن يحضر إلى العمل يوم ${d} – ${x.reason}${x.note ? `: ${x.note}` : ''}`,
    status: { active: 'نشط', closed: 'مغلق', notWorking: 'لا يتعامل معنا' },
    absence: { sick: 'مريض', tired: 'متعب', cantCome: 'لا أستطيع الحضور', weather: 'الطقس / الطرق' },
    absenceAccepted: (n, c, d, o, x) => `قبل ${n} غيابك يوم ${d} ك${x.leave}`,
    absenceRejected: (n, c, d) => `لم يقبل ${n} غيابك يوم ${d} – يُحتسب يوم غياب`,
    teamOnLeave: (n, c, d, o, x) => `${o} في إجازة: ${x.range}`,
    leave: { sick: 'إجازة مرضية', annual: 'إجازة سنوية', excused: 'غياب بعذر (لا يُخصم)' },
    earlyCheckoutRequested: (n, c, d, o, x) => `يطلب ${o} الانصراف مبكراً اليوم${x.note ? ` – ${x.note}` : ''}`,
    earlyCheckoutApproved: (n) => `وافق ${n} على انصرافك المبكر – يمكنك تسجيل الانصراف الآن`,
    earlyCheckoutRejected: (n, c, d, o, x) => `لم يوافق ${n} على انصرافك المبكر${x.note ? ` – ${x.note}` : ''}`,
    breakRequested: (n, c, d, o, x) => `يطلب ${o} استراحة لمدة ${c} دقيقة${x.note ? ` – ${x.note}` : ''}`,
    teamAlert: (n, c, d, o, x) => (x.first
      ? `لم يسجّل ${o} حضوره بعد – بدأ يوم عمله الساعة ${x.time}. اضغط لتسجيل الإجراء المتخذ.`
      : `لم يُتخذ إجراء بعد (${c} دقيقة): ${o} ${x.alertWhat}. أُبلغ ${n} أولاً. اضغط لاتخاذ إجراء.`),
    poke: (n, c, d, o, x) => x.general ? `${n} يطلبك – يرجى الرد الآن.` : `${n} بانتظارك – يرجى تسجيل الحضور الآن.`,
    pokeReply: (n) => `${n} في الطريق.`,
    alertWhat: {
      late: (x) => `لم يسجّل حضوره (بدأ يوم العمل الساعة ${x.time})`,
      break: () => 'طلب استراحة',
      earlyCheckout: () => 'طلب الانصراف مبكراً',
      absence: () => 'أبلغ أنه لن يحضر إلى العمل',
    },
    breakApproved: (n, c) => `وافق ${n} على استراحتك (${c} دقيقة) – يمكنك مغادرة الموقع`,
    overtimeDayAllowed: (n, c, d, o, x) => (c > 0
      ? `خصّص لك ${n} ${hoursText(c, 'ar')} عملاً إضافياً يوم ${d} – البقاء بعد الدوام في ذلك اليوم لا يُسجَّل عملاً إضافياً`
      : `سمح لك ${n} بالعمل الإضافي يوم ${d} – يُحتسب وقتك في الموقع عملاً إضافياً`) + (x.note ? ` – ${x.note}` : ''),
    breakRejected: (n, c, d, o, x) => `لم يوافق ${n} على استراحتك${x.note ? ` – ${x.note}` : ''}`,
    vehicleRenewalDue: (n, c, d, o, x) => (c > 0
      ? `${x.vehicle}: ينتهي ${x.renewal} بعد ${c} يوماً (${d})`
      : `${x.vehicle}: انتهى ${x.renewal} (${d})`),
    renewal: { registration: 'تسجيل المركبة (الاستمارة)', insurance: 'التأمين', inspection: 'الفحص الدوري', operatingCard: 'بطاقة التشغيل' },
    vehicleOilDue: (n, c, d, o, x) => (c > 0
      ? `${x.vehicle}: تغيير الزيت بعد ${c} كم (عند ${x.km} كم)`
      : `${x.vehicle}: حان موعد تغيير الزيت (كان عند ${x.km} كم)`),
    companyDocExpiry: (n, c, d, o, x) => (c > 0
      ? `ينتهي ${x.note} بعد ${c} يوماً (${d})`
      : `انتهى ${x.note} (${d})`),
    idExpiry: (n, c, d, o, x) => (c > 0
      ? `${x.note}: تنتهي ${x.idType} بعد ${c} يوماً (${d})`
      : `${x.note}: انتهت ${x.idType} (${d})`),
  },
};

function formatDay(date, lang) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date || '')) return date || '';
  return new Intl.DateTimeFormat(lang, { weekday: 'short', month: 'short', day: 'numeric', timeZone: 'UTC' })
    .format(new Date(`${date}T00:00:00Z`));
}

/** '08:15' → '8:15 AM' / '8:15 ص'. */
function formatClock(hhmm, lang) {
  if (!/^\d{2}:\d{2}$/.test(hhmm || '')) return hhmm || '';
  return new Intl.DateTimeFormat(lang, { hour: 'numeric', minute: '2-digit', timeZone: 'UTC' })
    .format(new Date(`2026-01-01T${hhmm}:00Z`));
}

/**
 * Turns each new in-app notification into a phone push to every device of the
 * recipient (tokens in `users/{uid}/devices/{token}`, saved by the app).
 */
/**
 * Overtime alerts (user request 2026-10-25): their own sound and a
 * high-importance Android channel 'overtime' (created by the app,
 * MainActivity.kt; sound res/raw/overtime_alert), shown on the lock screen;
 * iOS plays Library/Sounds/overtime_alert.caf (copied there by the app).
 */
/**
 * Visit comments (user request 2026-11-05): their own sound and Android
 * channel 'comments' (MainActivity.kt, res/raw/comment_alert); iOS plays
 * Library/Sounds/comment_alert.caf (copied there by the app).
 */
const COMMENT_PUSH = {
  android: { priority: 'high', notification: { channelId: 'comments', sound: 'comment_alert' } },
  apns: { payload: { aps: { sound: 'comment_alert.caf' } } },
};

const OVERTIME_PUSH = {
  android: {
    priority: 'high',
    notification: {
      channelId: 'overtime', sound: 'overtime_alert', visibility: 'public',
      priority: 'max', defaultVibrateTimings: true,
    },
  },
  apns: { headers: { 'apns-priority': '10' }, payload: { aps: { sound: 'overtime_alert.caf' } } },
};

/**
 * Poke (2026-12-20): Android gets a DATA-only message; the app's
 * PokeAlarmReceiver (PokeAlarm.kt) posts the notice (channel 'poke_alarm':
 * vibrates, no sound, "Stop ringing" button) and plays res/raw/poke_alert
 * itself on the ALARM volume (rings on silent) in a foreground service —
 * Android plays channel sounds as notifications even with USAGE_ALARM. iOS plays Library/Sounds/poke_alert.caf as a time-sensitive
 * alert (gets through Focus; iOS has no alarm volume for apps).
 */
const pokePush = (title, body) => ({
  // Android: DATA only — the app posts the notice itself (title / body below)
  // (title / body in the message data) with a "Stop ringing" button while
  // PokeAlarmService rings.
  android: { priority: 'high', ttl: 15 * 60 * 1000 },
  apns: {
    headers: { 'apns-priority': '10', 'apns-push-type': 'alert' },
    payload: { aps: { alert: { title, body }, sound: 'poke_alert.caf', 'interruption-level': 'time-sensitive' } },
  },
});

exports.sendPush = onDocumentCreated({ document: 'notifications/{id}', maxInstances: 5 }, async (event) => {
  const n = event.data?.data();
  if (!n?.toId) return;
  const db = admin.firestore();
  // For client transfers ownerId is the other sales executive (empty = unassigned);
  // for leave requests it is the person who asked.
  const other = ['clientsTransferredOut', 'leaveRequested', 'leaveReminder', 'leaveUpdate', 'registrationRequested', 'absenceReported', 'teamOnLeave', 'earlyCheckoutRequested', 'breakRequested', 'hrActionAccepted', 'teamAlert', 'loanRequested', 'loanApproved', 'loanRejected'].includes(n.type) && n.ownerId ? `users/${n.ownerId}` : null;
  const [to, from, devices, otherUser] = await Promise.all([
    db.doc(`users/${n.toId}`).get(),
    db.doc(`users/${n.fromId}`).get(),
    db.collection(`users/${n.toId}/devices`).get(),
    other ? db.doc(other).get() : null,
  ]);
  if (to.get('active') !== true || devices.empty) return;

  const fromName = from.get('name') || '';
  const byLang = {};
  for (const d of devices.docs) {
    const lang = d.get('lang') === 'ar' ? 'ar' : 'en';
    (byLang[lang] ||= []).push(d.id);
  }

  // The person's own overtime alerts (2026-10-25): their own sound and channel.
  const overtimeAlert = n.type === 'overtimeAsk' || n.type === 'attendanceAtSite' || (n.type === 'overtimeStarted' && n.toId === n.ownerId);
  const stale = [];
  await Promise.all(Object.entries(byLang).map(async ([lang, tokens]) => {
    const t = TEXTS[lang];
    const key = n.type === 'trackingIssue' ? `tracking_${n.issue}` : n.type === 'leaveUpdate' ? `leaveUpdate_${n.issue}` : n.type;
    const extra = {
      client: n.clientName || '', status: t.status[n.issue] || n.issue || '',
      site: n.siteName || '', time: formatClock(n.time, lang), self: n.toId === n.fromId, driving: n.issue === 'driving',
      field: n.issue === 'field', fieldAsk: n.issue === 'fieldAsk',
      reason: t.absence[n.issue] || '', note: n.note || '', leave: t.leave[n.issue] || '',
      vehicle: n.vehicleName || '', renewal: t.renewal[n.issue] || '', km: String(n.note || ''),
      idType: lang === 'ar' ? (n.issue === 'nationalId' ? 'الهوية الوطنية' : 'الإقامة') : (n.issue === 'nationalId' ? 'national ID' : 'Iqama'),
      reply: n.issue === 'reply',
      hrCancelled: n.type === 'leaveChanged' && n.issue === 'cancelled',
      kamTasks: n.type === 'kamMeeting' && n.issue === 'tasks',
      reopened: n.issue === 'reopened',
      call: n.issue === 'call',
      general: n.type === 'poke' && n.issue === 'general',
      hrKind: t.hrKind[n.issue] || t.hrKind.note,
      loanKind: t.loanKind[n.issue] || t.loanKind.other,
      first: n.fromId === n.ownerId,
      range: n.note && n.note !== n.date ? `${formatDay(n.date, lang)} – ${formatDay(n.note, lang)}` : formatDay(n.date, lang),
    };
    extra.alertWhat = n.type === 'teamAlert' ? (t.alertWhat[n.issue] || t.alertWhat.late)(extra) : '';
    let body = (t[key] || t.planChanged)(fromName, n.count || 0, formatDay(n.date, lang), otherUser?.get('name') || '', extra);
    // The approver's note on a leave decision (2026-11-21, user).
    if (LEAVE_NOTE_TYPES.includes(n.type) && n.note) body += lang === 'ar' ? ` – «${n.note}»` : ` – “${n.note}”`;
    const res = await admin.messaging().sendEachForMulticast({
      tokens,
      // Poke: no notification block (Android gets data only, iOS the alert in aps).
      ...(n.type === 'poke' ? {} : { notification: { title: t.title, body } }),
      data: {
        route: n.type === 'registrationRequested' ? `/users/${n.ownerId}`
          : n.type.startsWith('absence') && n.ref ? `/absence/${n.ref}`
          : n.type === 'teamOnLeave' && n.ref ? `/leave/${n.ref}`
          : n.type.startsWith('earlyCheckout') || n.type.startsWith('break') || n.type === 'overtimeDayAllowed' ? '/'
          // Managers too: Home has their "Overtime to approve" card on top (2026-11-03).
          : n.type === 'overtimeStarted' ? '/'
          : n.type === 'overtimeAsk' || n.type === 'attendanceAtSite' || n.type === 'poke' ? '/'
          : n.type === 'pokeReply' && n.ref ? `/team-alerts/${n.ref}`
          : n.type === 'visitComment' && n.ref ? `/visits/${n.ref}`
          : n.type === 'clientVisitedByOther' && n.ref ? `/visits/${n.ref}`
          : n.type === 'clientVisitAssigned' && n.ref ? `/clients/${n.ref}`
          : n.type === 'teamAlert' && n.ref ? `/team-alerts/${n.ref}`
          // The app covers the screen with it until accepted.
          : n.type === 'hrActionIssued' ? '/'
          : n.type === 'hrActionAccepted' && n.ref ? `/hr/action/${n.ref}`
          : n.type.startsWith('loan') && n.ref ? `/hr/loan/${n.ref}`
          : n.type.startsWith('kam') && n.ref ? `/kam-meetings/${n.ref}`
          : !n.ref ? '/notifications'
          : n.type.startsWith('leave') ? `/leave/${n.ref}`
          : n.type.startsWith('clientStatus') ? `/clients/${n.ref}`
          : (n.type === 'vehicleRenewalDue' || n.type === 'vehicleOilDue') ? `/vehicles/${n.ref}`
          : n.type === 'companyDocExpiry' ? `/documents/file/${n.ref}`
          : n.type === 'idExpiry' ? `/hr/employee/${n.ref}`
          : '/notifications',
        notificationId: event.params.id,
        ...(n.type === 'poke' ? { type: 'poke', title: t.title, body } : {}),
      },
      ...(n.type === 'poke' ? pokePush(t.title, body) : overtimeAlert ? OVERTIME_PUSH : n.type === 'visitComment' ? COMMENT_PUSH : { android: { priority: 'high' }, apns: { payload: { aps: { sound: 'default' } } } }),
    });
    res.responses.forEach((r, i) => {
      const code = r.error?.code;
      if (code === 'messaging/registration-token-not-registered' || code === 'messaging/invalid-registration-token') {
        stale.push(tokens[i]);
      }
    });
  }));
  await Promise.all(stale.map((token) => db.doc(`users/${n.toId}/devices/${token}`).delete()));
});

// Tracking problems of a sales exec or KAM, from their presence (written by the phone).
// Only while online and on duty: outside work hours location may be off.
function trackingIssues(p) {
  if (!p || p.online === false || p.onDuty !== true) return [];
  const issues = [];
  if (p.gpsOn === false) issues.push('gpsOff');
  if (p.permission === 'denied' || p.permission === 'deniedForever') issues.push('locationDenied');
  else if (p.permission === 'whileInUse') issues.push('notAlways');
  if (p.batteryOptimized === true) issues.push('battery');
  if (p.notifications === false) issues.push('notificationsOff');
  return issues;
}

/** Tracking log days kept (user decision: 30). */
const EVENT_DAYS = 30;

const saudiDay = (ms) => new Date(ms + 3 * 3600 * 1000).toISOString().slice(0, 10);

// What changed between two presence values, for the tracking log. GPS,
// permission and battery are logged only when a previous value existed
// (a first report is not a change).
function presenceEvents(before, after) {
  if (!after) return [];
  const b = before || {};
  const events = [];
  if (typeof after.online === 'boolean' && b.online !== after.online) events.push({ type: after.online ? 'online' : 'offline' });
  if (typeof after.onDuty === 'boolean' && b.onDuty !== undefined && b.onDuty !== after.onDuty) {
    events.push({ type: after.onDuty ? 'onDuty' : 'offDuty' });
  }
  if (typeof after.gpsOn === 'boolean' && b.gpsOn !== undefined && b.gpsOn !== after.gpsOn) {
    events.push({ type: after.gpsOn ? 'gpsOn' : 'gpsOff' });
  }
  if (after.permission && b.permission && b.permission !== after.permission) {
    events.push({ type: 'permission', value: after.permission });
  }
  if (typeof after.batteryOptimized === 'boolean' && typeof b.batteryOptimized === 'boolean'
    && b.batteryOptimized !== after.batteryOptimized) {
    events.push({ type: after.batteryOptimized ? 'batteryOn' : 'batteryOff' });
  }
  if (typeof after.notifications === 'boolean' && typeof b.notifications === 'boolean'
    && b.notifications !== after.notifications) {
    events.push({ type: after.notifications ? 'notificationsOn' : 'notificationsOff' });
  }
  // Started again after the phone closed the app (2026-11-08): Android
  // watchdog / iPhone relaunch, value = 'watchdog' | 'ios'.
  if (typeof after.restartedAt === 'number' && after.restartedAt !== b.restartedAt) {
    events.push({ type: 'restarted', value: after.restartBy || null });
  }
  return events;
}

const { issuesToReport } = require('./trackingAlerts');

/**
 * On every presence change: writes the tracking log (RTDB
 * `tracking_events/{uid}/{day}`, kept EVENT_DAYS), and warns the sales
 * managers, the GM and, for a sales exec, their KAM (in-app + push through
 * sendPush) when a sales exec or KAM turns off GPS, reduces the location
 * permission, turns off notifications or turns on battery optimization during
 * work hours. Going offline is warned about by
 * offlineAlerts, only after OFFLINE_ALERT_MS. Outside work hours (server
 * clock, RTDB settings/workHours) nothing is logged or sent.
 */
exports.trackingAlerts = onValueWritten({ ref: '/presence/{uid}', maxInstances: 5 }, async (event) => {
  const beforeVal = event.data.before.val();
  const afterVal = event.data.after.val();
  const changes = presenceEvents(beforeVal, afterVal);
  // Issues are judged only while online and on duty; the problems already
  // reported are kept in tracking_alerts/{uid}/active, so a phone that keeps
  // reconnecting with GPS still off is not reported again on every reconnect.
  const checkIssues = !!afterVal && afterVal.online !== false && afterVal.onDuty === true;
  if (changes.length === 0 && !checkIssues) return;

  // Silent outside work hours (user decision): nothing is logged or sent
  // except the start / end of duty itself.
  const [companySnap, scheduleSnap] = await Promise.all([
    admin.database().ref('settings/workHours').get(),
    admin.database().ref(`settings/trackingSchedules/${event.params.uid}`).get(),
  ]);
  const hours = trackingHours(workHours(companySnap.val()), scheduleSnap.val());
  const working = workStartToday(hours, Date.now()) !== null;
  const events = working ? changes : changes.filter((e) => e.type === 'onDuty' || e.type === 'offDuty');
  if (events.length > 0) {
    // Going offline is stamped when the server noticed it (lastSeen).
    const t = typeof afterVal.lastSeen === 'number' && afterVal.online === false ? afterVal.lastSeen : Date.now();
    const dayRef = admin.database().ref(`tracking_events/${event.params.uid}/${saudiDay(t)}`);
    await Promise.all(events.map((e) => dayRef.push({ ...e, t })));
  }

  if (!working || !checkIssues) return;

  const uid = event.params.uid;
  const now = Date.now();
  const today = saudiDay(now);
  const current = trackingIssues(afterVal);
  const sentRef = admin.database().ref(`tracking_alerts/${uid}`);
  const sent = (await sentRef.get()).val() || {};
  const active = sent.active || {};
  const { issues, active: nextActive } = issuesToReport(current, active, sent, now, today);
  if (JSON.stringify(nextActive) !== JSON.stringify(active)) await sentRef.child('active').set(nextActive);
  if (issues.length === 0) return;

  const db = admin.firestore();
  const user = await db.doc(`users/${uid}`).get();
  const role = user.get('role');
  // Drivers are tracked too (2026-10-20): reported to the sales managers and GMs;
  // anyone switched on by hand too, and nobody switched off (2026-11-18).
  if (!tracksLive({ role, liveTracking: user.get('liveTracking') }) || user.get('active') !== true) return;

  // Drivers: also the logistics managers (2026-10-20).
  const managerRoles = role === 'driver' ? ['sales_manager', 'gm', 'logistics_manager'] : ['sales_manager', 'gm'];
  const managers = await activeWithRoles(managerRoles);
  const to = new Set(managers.map((d) => d.id));
  const kamId = role === 'sales_exec' ? user.get('kamId') : null;
  if (kamId) {
    const kam = await db.doc(`users/${kamId}`).get();
    if (kam.get('active') === true) to.add(kamId);
  }
  to.delete(uid);
  if (to.size === 0) return;

  const day = new Date(now + 3 * 3600 * 1000).toISOString().slice(0, 10); // Saudi date
  const batch = db.batch();
  for (const toId of to) {
    for (const issue of issues) {
      batch.set(db.collection('notifications').doc(), {
        toId,
        type: 'trackingIssue',
        issue,
        fromId: uid,
        ownerId: uid,
        date: day,
        count: 0,
        read: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
  }
  await batch.commit();
  await sentRef.update(Object.fromEntries(issues.map((i) => [i, now])));
});

/** A sales exec offline this long during work hours is reported (user decision: 30 min). */
const OFFLINE_ALERT_MS = 30 * 60 * 1000;

/**
 * Limits edited in App settings (RTDB `settings/app`, app_settings.dart):
 * [key] when it's a number within [min, max], else [def].
 */
async function appSetting(key, def, min, max) {
  const v = (await admin.database().ref(`settings/app/${key}`).get()).val();
  return typeof v === 'number' && v >= min && v <= max ? Math.floor(v) : def;
}

/**
 * Hours a person's tracking log and alerts follow: their own schedule (App
 * settings → Tracking schedules, {mode: 'own', days, start, end}), else the
 * company work hours — also for 'allDay', as for drivers. Same as
 * tracking_schedule.dart.
 */
function trackingHours(company, schedule) {
  const own = schedule?.mode === 'own' && Array.isArray(schedule.days) && schedule.days.length > 0
    && typeof schedule.start === 'number' && typeof schedule.end === 'number' && schedule.end > schedule.start;
  return own ? workHours(schedule) : company;
}

// Saturday to Thursday 08:00–17:00 Saudi time; same as WorkHours.defaults.
const DEFAULT_WORK_HOURS = { days: [6, 7, 1, 2, 3, 4], start: 8 * 60, end: 17 * 60 };

/** Work hours from RTDB settings/workHours (same rules as work_hours.dart). */
function workHours(v) {
  if (!v || !Array.isArray(v.days) || typeof v.start !== 'number' || typeof v.end !== 'number' || v.end <= v.start) {
    return DEFAULT_WORK_HOURS;
  }
  return { days: v.days.filter((d) => d >= 1 && d <= 7), start: v.start, end: v.end };
}

/** Today's work start (ms) when [now] is within work hours, else null. */
function workStartToday(hours, now) {
  const saudi = new Date(now + 3 * 3600 * 1000);
  const weekday = saudi.getUTCDay() === 0 ? 7 : saudi.getUTCDay(); // Monday = 1 … Sunday = 7
  const minute = saudi.getUTCHours() * 60 + saudi.getUTCMinutes();
  if (!hours.days.includes(weekday) || minute < hours.start || minute >= hours.end) return null;
  return now - (minute - hours.start) * 60 * 1000 - saudi.getUTCSeconds() * 1000 - saudi.getUTCMilliseconds();
}

const { wakeStep, REPING_MS } = require('./wakePing');
const { tracksLive } = require('./liveTracking');

/**
 * Silent push to a person's phones (no title or text: nothing is shown):
 * "wake" by default, or a site check ({type: 'siteCheck'}, attendance).
 */
async function sendWakePing(uid, data = { type: 'wake' }) {
  const devices = await admin.firestore().collection(`users/${uid}/devices`).get();
  const tokens = devices.docs.filter((d) => ['android', 'iOS', 'ios'].includes(d.get('platform'))).map((d) => d.id);
  if (tokens.length === 0) return;
  await admin.messaging().sendEachForMulticast({
    tokens,
    data,
    // Kept until the next ping (2026-10-26, was 10 min): a phone without
    // signal gets it as soon as it's back online.
    android: { priority: 'high', ttl: REPING_MS },
    apns: {
      headers: { 'apns-push-type': 'background', 'apns-priority': '5', 'apns-expiration': String(Math.floor((Date.now() + REPING_MS) / 1000)) },
      payload: { aps: { 'content-available': 1 } },
    },
  });
}

/**
 * Every 5 minutes (user request 2026-10-24, replaces the presence-based
 * offline alert): every tracked person whose phone should be sharing but has
 * sent nothing for 10 minutes (no position, heartbeat or wake answer) gets a
 * silent wake push; the app answers (`presence.wokenAt`), restarts tracking
 * if Android stopped it and sends a position. No answer and quiet for the
 * App setting `offlineAlertMin` (30) → one `trackingIssue` / `noAnswer`
 * notification per quiet spell to their managers (sales exec: KAM, else the
 * sales managers; KAM: sales managers; driver: sales managers, GMs, logistics
 * managers and their warehouse supervisor). Logged and notified only within
 * the person's hours (tracking hours, or their own attendance schedule — a
 * driver working Fridays); pings go out whenever the phone should share
 * (drivers / "all day": always). Logic in wakePing.js.
 */
exports.offlineAlerts = onSchedule(
  { schedule: 'every 5 minutes', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    const rtdb = admin.database();
    const db = admin.firestore();
    const now = Date.now();
    const [hoursSnap, schedulesSnap, presenceSnap, liveSnap, deviceSnap, alertsSnap, usersSnap, alertMin] = await Promise.all([
      rtdb.ref('settings/workHours').get(),
      rtdb.ref('settings/trackingSchedules').get(),
      rtdb.ref('presence').get(),
      rtdb.ref('live_locations').get(),
      rtdb.ref('tracking_device').get(),
      rtdb.ref('tracking_alerts').get(),
      db.collection('users').get(),
      appSetting('offlineAlertMin', OFFLINE_ALERT_MS / 60000, 10, 240),
    ]);
    const company = workHours(hoursSnap.val());
    const schedules = schedulesSnap.val() || {};
    const presence = presenceSnap.val() || {};
    const live = liveSnap.val() || {};
    const phones = deviceSnap.val() || {};
    const alerts = alertsSnap.val() || {};
    const users = usersSnap.docs.map((d) => ({ id: d.id, ...d.data() }));
    const active = (role) => users.filter((u) => hasRole(u, role) && u.active === true).map((u) => u.id);

    const updates = {};
    const batch = db.batch();
    let notes = 0;
    const pings = [];
    for (const user of users) {
      const uid = user.id;
      if (user.active !== true || !tracksLive(user) || !phones[uid]) continue;
      const schedule = schedules[uid];
      const hours = trackingHours(company, schedule);
      const started = workStartToday(hours, now);
      const allDay = schedule?.mode === 'allDay' || (schedule?.mode !== 'own' && user.role === 'driver');
      const on = allDay || started !== null;
      const own = user.workSchedule ? scheduleOf(user, company) : null;
      const ownStart = own === null ? null : workStartToday(own, now);
      const inHours = started !== null || ownStart !== null;
      const p = presence[uid] || {};
      const signs = [live[uid]?.updatedAt, p.lastSeen, p.wokenAt].filter((v) => typeof v === 'number');
      const state = alerts[uid]?.wake || null;
      const r = wakeStep({
        now, on, inHours,
        lastSign: signs.length ? Math.max(...signs) : null,
        windowStart: allDay ? null : started,
        hoursStart: inHours ? Math.min(...[started, ownStart].filter((v) => v !== null)) : null,
        state,
        alertMs: alertMin * 60000,
      });
      if (JSON.stringify(r.state) !== JSON.stringify(state)) updates[`tracking_alerts/${uid}/wake`] = r.state;
      for (const e of r.log) updates[`tracking_events/${uid}/${saudiDay(e.t)}/${rtdb.ref().push().key}`] = e;
      if (r.ping) pings.push(uid);
      if (r.notify) {
        const kam = user.role === 'sales_exec' ? users.find((u) => u.id === user.kamId && u.active === true) : null;
        const to = new Set(kam ? [kam.id]
          : user.role === 'driver'
            ? [...active('sales_manager'), ...active('gm'), ...active('logistics_manager'),
              ...users.filter((u) => u.id === user.supervisorId && u.active === true).map((u) => u.id)]
            : active('sales_manager'));
        to.delete(uid);
        for (const toId of to) {
          notes++;
          batch.set(db.collection('notifications').doc(), {
            toId, type: 'trackingIssue', issue: 'noAnswer', fromId: uid, ownerId: uid,
            date: saudiDay(now), count: r.notify.minutes, time: saudiClock(r.notify.since),
            read: false, createdAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }
      }
    }
    await Promise.all(pings.map((uid) => sendWakePing(uid).catch((e) => console.warn('wake ping', uid, e.message))));
    if (Object.keys(updates).length > 0) await rtdb.ref().update(updates);
    if (notes > 0) await batch.commit();
  },
);

/** Route points are kept this many days (user decision), visits are kept. */
const ROUTE_DAYS = 90;

/**
 * Every night deletes RTDB `location_history/{uid}/{yyyy-MM-dd}` days older
 * than ROUTE_DAYS and `tracking_events/{uid}/{yyyy-MM-dd}` days older than
 * EVENT_DAYS (Saudi time). Day keys sort as dates, so one key-range
 * query per person finds the old days. People come from Firestore `users`
 * and RTDB `roles`, which also covers deleted users whose role is still there.
 */
exports.cleanRouteHistory = onSchedule(
  { schedule: '0 3 * * *', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    // Last day to delete for a retention of [days].
    const lastOld = (days) => saudiDay(Date.now() - (days + 1) * 24 * 3600 * 1000);

    const rtdb = admin.database();
    const [users, roles] = await Promise.all([
      admin.firestore().collection('users').select().get(),
      rtdb.ref('roles').get(),
    ]);
    const uids = new Set([...users.docs.map((d) => d.id), ...Object.keys(roles.val() || {})]);

    let removed = 0;
    for (const uid of uids) {
      for (const [path, days] of [['location_history', ROUTE_DAYS], ['route_snapped', ROUTE_DAYS], ['tracking_events', EVENT_DAYS]]) {
        const ref = rtdb.ref(`${path}/${uid}`);
        const old = await ref.orderByKey().endAt(lastOld(days)).get();
        const updates = {};
        old.forEach((day) => { updates[day.key] = null; });
        const count = Object.keys(updates).length;
        if (count === 0) continue;
        await ref.update(updates);
        removed += count;
      }
    }
    console.log(`cleanRouteHistory: removed ${removed} day(s) of routes / tracking log`);
  },
);

/**
 * When a sales manager / GM deletes a visit, removes its comments and
 * attachment records and the attachment files in Storage.
 */
/**
 * A comment on a visit (user request 2026-11-05) notifies both ends: the
 * person who made the visit ('own') and everyone who commented on it before
 * ('reply'), never the author. ref = visit id, note = the comment (cut).
 */
exports.visitCommented = onDocumentCreated({ document: 'visits/{visitId}/comments/{commentId}', maxInstances: 5 }, async (event) => {
  const c = event.data?.data();
  const author = c?.authorId;
  if (!author) return;
  const db = admin.firestore();
  const visitRef = db.doc(`visits/${event.params.visitId}`);
  const [visit, earlier] = await Promise.all([visitRef.get(), visitRef.collection('comments').get()]);
  if (!visit.exists) return;
  const v = visit.data();
  const to = new Set();
  if (v.salesExecId) to.add(v.salesExecId);
  for (const d of earlier.docs) if (d.id !== event.params.commentId && d.get('authorId')) to.add(d.get('authorId'));
  to.delete(author);
  const body = String(c.body || '').trim();
  const note = body.length > 140 ? `${body.slice(0, 137)}…` : body;
  const checked = v.checkedInAt?.toDate?.() ?? new Date();
  const date = new Date(checked.getTime() + 3 * 3600 * 1000).toISOString().slice(0, 10);
  const batch = db.batch();
  for (const uid of to) {
    batch.set(db.collection('notifications').doc(`comment_${event.params.commentId}_${uid}`), {
      toId: uid, fromId: author, ownerId: v.salesExecId || '', type: 'visitComment',
      issue: uid === v.salesExecId ? 'own' : 'reply', ref: event.params.visitId,
      clientName: v.clientName || '', note, date, count: 0, read: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
  if (to.size) await batch.commit();
});

/**
 * HR records (2026-11-07, `hr_actions`): one sent to the employee and
 * waiting for "Agreed and Accepted" → `hrActionIssued` to them (the app
 * covers its screen with it); accepted → `hrActionAccepted` to every active
 * HR user and whoever recorded it. issue = kind, note = title, ref = id.
 */
const { hrActionEvents } = require('./hrActions');

exports.hrActionWritten = onDocumentWritten({ document: 'hr_actions/{id}', maxInstances: 5 }, async (event) => {
  const before = event.data?.before?.exists ? event.data.before.data() : null;
  const after = event.data?.after?.exists ? event.data.after.data() : null;
  if (!after?.uid) return;
  const { issued, accepted } = hrActionEvents(before, after);
  if (!issued && !accepted) return;
  const db = admin.firestore();
  const base = {
    ownerId: after.uid, type: '', issue: after.kind || 'note', ref: event.params.id,
    note: String(after.title || '').slice(0, 140), date: saudiDay(Date.now()), count: 0, read: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };
  const batch = db.batch();
  if (issued) {
    batch.set(db.collection('notifications').doc(), {
      ...base, type: 'hrActionIssued', toId: after.uid, fromId: after.updatedBy || after.createdBy || '',
    });
  }
  if (accepted) {
    const hr = (await activeWithRoles(['hr'])).map((d) => d.id);
    const to = new Set([...hr, ...(after.createdBy ? [after.createdBy] : [])]);
    to.delete(after.uid);
    for (const toId of to) {
      batch.set(db.collection('notifications').doc(), { ...base, type: 'hrActionAccepted', toId, fromId: after.uid });
    }
  }
  await batch.commit();
});

/**
 * Announcements (2026-12-01, `announcements`): HR / SM / GM send one to every
 * employee; push it to the recipients' phones (title = the announcement's
 * title, body = its text). The app covers its screen with it until it's read.
 */
exports.announcementCreated = onDocumentCreated({ document: 'announcements/{id}', maxInstances: 2 }, async (event) => {
  const a = event.data?.data();
  const ids = Array.isArray(a?.recipientIds) ? a.recipientIds : [];
  const delivery = await pushAnnouncement(event.params.id, a, ids, false);
  if (delivery) await event.data.ref.update({ delivery });
});

/**
 * "Remind the ones who haven't read" (2026-12-02, user: make sure everyone
 * reads it): the sender's app sets `remindAt` (rules: managesHr, server time);
 * push again to the recipients not in `readBy` and log it in `reminders`.
 */
exports.announcementRemind = onDocumentWritten({ document: 'announcements/{id}', maxInstances: 2 }, async (event) => {
  const before = event.data?.before?.data();
  const after = event.data?.after?.data();
  if (!before || !after || !after.remindAt) return;
  if (before.remindAt && before.remindAt.isEqual(after.remindAt)) return;
  const read = after.readBy || {};
  const unread = (Array.isArray(after.recipientIds) ? after.recipientIds : []).filter((id) => !(id in read));
  const d = await pushAnnouncement(event.params.id, after, unread, true);
  await event.data.after.ref.update({
    reminders: admin.firestore.FieldValue.arrayUnion({
      at: after.remindAt,
      byId: typeof after.remindBy === 'string' ? after.remindBy : null,
      people: unread.length,
      phones: d?.phones ?? 0,
      sent: d?.sent ?? 0,
      failed: d?.failed ?? 0,
    }),
  });
});

/**
 * Pushes announcement [a] to [uids]' phones, each in its own language.
 * Returns {at, people, phones, sent, failed, noPhone [uids]} (null without
 * recipients); dead tokens are removed.
 */
async function pushAnnouncement(id, a, uids, reminder) {
  const ids = [...new Set((uids || []).filter((v) => typeof v === 'string'))];
  if (!ids.length) return null;
  const db = admin.firestore();
  const tokens = []; // [token, uid, lang]
  const people = [];
  for (let i = 0; i < ids.length; i += 30) {
    const chunk = ids.slice(i, i + 30);
    const users = await db.collection('users').where(admin.firestore.FieldPath.documentId(), 'in', chunk).get();
    const active = users.docs.filter((u) => u.get('active') === true).map((u) => u.id);
    people.push(...active);
    await Promise.all(active.map(async (uid) => {
      const devices = await db.collection(`users/${uid}/devices`).get();
      for (const d of devices.docs) tokens.push([d.id, uid, d.get('lang') === 'ar' ? 'ar' : 'en']);
    }));
  }
  // Each phone in its own language (2026-12-01, user): the text written in
  // it, else the other one.
  const str = (v) => (typeof v === 'string' ? v.trim() : '');
  const texts = { en: [str(a.title), str(a.body)], ar: [str(a.titleAr), str(a.bodyAr)] };
  const pick = (lang) => {
    const own = texts[lang];
    return own[0] && own[1] ? own : texts[lang === 'ar' ? 'en' : 'ar'];
  };
  const stale = [];
  const reached = new Set();
  let sent = 0;
  let failed = 0;
  for (const lang of ['en', 'ar']) {
    const mine = tokens.filter((t) => t[2] === lang);
    const [t, text] = pick(lang);
    const prefix = reminder ? (lang === 'ar' ? 'تذكير: ' : 'Reminder: ') : '';
    const title = `${prefix}${t || 'WPC CRM'}`.slice(0, 120);
    const body = text.length > 300 ? `${text.slice(0, 297)}…` : text;
    for (let i = 0; i < mine.length; i += 500) {
      const part = mine.slice(i, i + 500);
      const res = await admin.messaging().sendEachForMulticast({
        tokens: part.map(([tok]) => tok),
        notification: { title, body },
        data: { route: '/', announcementId: id },
        android: { priority: 'high' },
        apns: { payload: { aps: { sound: 'default' } } },
      });
      res.responses.forEach((r, j) => {
        if (r.success) {
          sent++;
          reached.add(part[j][1]);
          return;
        }
        failed++;
        const code = r.error?.code;
        if (code === 'messaging/registration-token-not-registered' || code === 'messaging/invalid-registration-token') {
          stale.push(part[j]);
        }
      });
    }
  }
  await Promise.all(stale.map(([t, uid]) => db.doc(`users/${uid}/devices/${t}`).delete()));
  return {
    at: admin.firestore.FieldValue.serverTimestamp(),
    people: people.length,
    phones: tokens.length,
    sent,
    failed,
    noPhone: people.filter((uid) => !reached.has(uid)),
  };
}

exports.cleanDeletedVisit = onDocumentDeleted({ document: 'visits/{id}', maxInstances: 5 }, async (event) => {
  const id = event.params.id;
  await admin.firestore().recursiveDelete(admin.firestore().doc(`visits/${id}`));
  await admin.storage().bucket().deleteFiles({ prefix: `visits/${id}/` });
});

// --- Road-following route history ---------------------------------------

const ROUTE_MAX_ACCURACY = 100; // same as _maxAccuracy in report.dart
const ROUTE_GAP_MS = 15 * 60 * 1000; // same as routeGap in report.dart
const ROUTE_MIN_MOVE = 150; // closer fixes count as standing still (no routing between them)
// Fixes come every 30 s (2 min before 2026-10-18); routing between waypoints
// at least this far apart in time keeps the Routes API calls as before.
const ROUTE_MIN_GAP_MS = 100 * 1000;
const ROUTE_LEGS_PER_CALL = 10; // ≤10 intermediate waypoints stays on the cheaper Routes SKU
const ROUTE_MAX_LEGS = 400; // per call, a safety cap on cost
// Loops the car never drove are refused, single rough spikes ignored (2026-10-26).
const { spikeTimes, legFixes, legValue, recheckLeg } = require('./routeCheck');

function metersBetween(a, b) {
  const rad = (d) => (d * Math.PI) / 180;
  const dLat = rad(b.lat - a.lat);
  const dLng = rad(b.lng - a.lng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * 6371000 * Math.asin(Math.sqrt(h));
}

const TRACK_MAX_KMH = 200; // same as _maxTrackKmh in report.dart

/**
 * The points of one continuous track (same as mainTrack in report.dart):
 * drops a second phone signed in to the same account elsewhere, and far
 * GPS glitches. [path] is sorted by time.
 */
function mainTrack(path) {
  const tracks = [];
  for (const p of path) {
    let best = null;
    for (const track of tracks) {
      const last = track[track.length - 1];
      const m = metersBetween(last, p);
      const hours = (p.t - last.t) / 3600000;
      const ok = m <= 5000 || m / 1000 <= TRACK_MAX_KMH * hours; // 5 km: queued offline points share one time
      if (ok && (!best || last.t > best[best.length - 1].t)) best = track;
    }
    if (best) best.push(p); else tracks.push([p]);
  }
  if (tracks.length < 2) return path;
  tracks.sort((a, b) => b.length - a.length);
  const main = tracks[0];
  const first = main[0].t;
  const last = main[main.length - 1].t;
  return [
    ...main,
    ...tracks.slice(1).filter((t) => t.length >= 5 && (t[t.length - 1].t < first || t[0].t > last)).flat(),
  ].sort((a, b) => a.t - b.t);
}

/** A day's usable fixes: good accuracy, one phone's track, sorted. */
function routePath(raw) {
  return mainTrack(Object.values(raw || {})
    .filter((p) => typeof p?.lat === 'number' && typeof p?.lng === 'number' && typeof p?.t === 'number')
    .filter((p) => (p.accuracy || 0) <= ROUTE_MAX_ACCURACY)
    .sort((a, b) => a.t - b.t));
}

/** Fixes of [path] worth routing between, per run of continuous tracking, stops collapsed. */
function routeLegs(path) {
  const legs = [];
  let last = null; // last kept fix
  let prev = null; // last fix seen
  for (const p of path) {
    if (!prev || p.t - prev.t > ROUTE_GAP_MS) {
      last = p; // new run
    } else if (p.t - last.t >= ROUTE_MIN_GAP_MS
      && metersBetween(last, p) > Math.max(ROUTE_MIN_MOVE, (last.accuracy || 0) + (p.accuracy || 0))) {
      legs.push([last, p]);
      last = p;
    }
    prev = p;
  }
  return legs;
}

/** Drives through [points]; returns one {p, m, s} per leg, or null when no route was found. */
async function computeRoute(points, token) {
  const wp = (p) => ({ location: { latLng: { latitude: p.lat, longitude: p.lng } } });
  const res = await fetch('https://routes.googleapis.com/directions/v2:computeRoutes', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
      'X-Goog-FieldMask': 'routes.legs.polyline.encodedPolyline,routes.legs.distanceMeters,routes.legs.duration',
    },
    body: JSON.stringify({
      origin: wp(points[0]),
      destination: wp(points[points.length - 1]),
      intermediates: points.slice(1, -1).map(wp),
      travelMode: 'DRIVE',
      routingPreference: 'TRAFFIC_UNAWARE',
    }),
    signal: AbortSignal.timeout(15000),
  });
  const body = await res.json().catch(() => ({}));
  if (!res.ok) {
    // No route between some of the points: drawn straight. Anything else (API off, no permission) is an error.
    if (res.status === 400 || res.status === 404) return null;
    throw new HttpsError('failed-precondition', `Routes API ${res.status}: ${body?.error?.message || ''}`);
  }
  return body.routes?.[0]?.legs || null;
}

/**
 * Whether a caller (not SM / GM) may see this person's route: a KAM their
 * team, the logistics manager every driver, a warehouse supervisor their
 * own drivers (`supervisorId`, 2026-10-23).
 */
function followsPerson(caller, callerId, target) {
  return (hasRole(caller, 'kam') && target.get('kamId') === callerId)
    || (hasRole(caller, 'logistics_manager') && target.get('role') === 'driver')
    || (hasRole(caller, 'warehouse_supervisor') && target.get('role') === 'driver' && target.get('supervisorId') === callerId);
}

/**
 * [followsPerson], or the caller is one of the target's location viewers
 * (`location_viewers/{uid}/{caller}`: direct manager, department head,
 * warehouse supervisor) — department heads' Route history (2026-11-14).
 */
async function followsOrViews(caller, callerId, target) {
  if (followsPerson(caller, callerId, target)) return true;
  const v = await admin.database().ref(`location_viewers/${target.id}/${callerId}`).get();
  return v.val() === true;
}

/**
 * Snaps one person's day of `location_history` to roads with the Routes API
 * and saves it in RTDB `route_snapped/{uid}/{day}` {n: history points handled,
 * legs: {"<fromT>_<toT>": {p: encoded polyline, m: meters} | {s: true, m}}}.
 * Legs already saved are not asked again, so each stretch is paid for once.
 * A road route much longer than the path through the phone's fixes, or
 * slower than the time between them allows, is replaced by the fixes'
 * path (s: true, m = distance along the fixes; routeCheck.js), and saved
 * legs are re-checked the same way. Callable by supervisors (KAM for
 * their team) and the person themselves.
 */
exports.snapRoute = onCall({ timeoutSeconds: 120, maxInstances: 3 }, async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const { uid, day } = req.data || {};
  if (typeof uid !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(day || '')) throw new HttpsError('invalid-argument', 'uid and day');
  const db = admin.firestore();
  const me = await db.doc(`users/${req.auth.uid}`).get();
  if (!me.exists || me.get('active') !== true) throw new HttpsError('permission-denied', 'Active users only');
  if (uid !== req.auth.uid && !hasRole(me, 'sales_manager', 'gm', 'hr')) {
    const target = await db.doc(`users/${uid}`).get();
    if (!(await followsOrViews(me, req.auth.uid, target))) throw new HttpsError('permission-denied', 'Not your team');
  }

  const rtdb = admin.database();
  const outRef = rtdb.ref(`route_snapped/${uid}/${day}`);
  const [history, saved] = await Promise.all([rtdb.ref(`location_history/${uid}/${day}`).get(), outRef.child('legs').get()]);
  const raw = history.val() || {};
  const done = saved.val() || {};
  const key = ([a, b]) => `${a.t}_${b.t}`;
  const path = routePath(raw);
  const spikes = spikeTimes(path);
  const legs = routeLegs(path);
  const missing = legs.filter((leg) => !done[key(leg)]).slice(0, ROUTE_MAX_LEGS);

  // Legs saved before are checked again with today's rules (no API call).
  const updates = {};
  for (const leg of legs) {
    const stored = done[key(leg)];
    const next = stored && recheckLeg(stored, legFixes(path, spikes, leg[0], leg[1]));
    if (next) updates[`legs/${key(leg)}`] = next;
  }

  // Consecutive missing legs (sharing a fix) go into one request.
  const chains = [];
  for (const leg of missing) {
    const chain = chains[chains.length - 1];
    if (chain && chain.length < ROUTE_LEGS_PER_CALL && chain[chain.length - 1][1] === leg[0]) chain.push(leg);
    else chains.push([leg]);
  }

  if (chains.length) {
    const { access_token: token } = await admin.credential.applicationDefault().getAccessToken();
    await Promise.all(chains.map(async (chain) => {
      const legs = await computeRoute([chain[0][0], ...chain.map((l) => l[1])], token);
      chain.forEach(([a, b], i) => {
        const r = legs?.[i];
        const route = r?.polyline?.encodedPolyline
          ? { p: r.polyline.encodedPolyline, m: r.distanceMeters ?? 0, seconds: parseInt(r.duration || '0', 10) }
          : null;
        updates[`legs/${a.t}_${b.t}`] = legValue(route, legFixes(path, spikes, a, b));
      });
    }));
  }
  updates.n = Object.keys(raw).length;
  await outRef.update(updates);
  return { snapped: Object.keys(updates).length - 1 };
});

// For tests and one-off scripts.
exports._mainTrack = mainTrack;
exports._routePath = routePath;
exports._routeLegs = routeLegs;

// ---------------------------------------------------------------------------
// Self-registration and attendance (user request 2026-10-19).

/**
 * A new self-registered account (`approval: 'pending'`) is announced to every
 * active sales manager and GM, who approve it on the Users page. Written
 * here because the pending user may not create notifications themselves.
 */
exports.registrationRequested = onDocumentCreated('users/{uid}', async (event) => {
  const u = event.data?.data();
  if (!u || u.approval !== 'pending') return;
  const db = admin.firestore();
  const admins = await activeWithRoles(['gm', 'sales_manager']);
  const batch = db.batch();
  for (const a of admins) {
    if (a.get('active') !== true) continue;
    batch.set(db.collection('notifications').doc(), {
      toId: a.id, fromId: event.params.uid, ownerId: event.params.uid, type: 'registrationRequested',
      date: '', count: 0, read: false, createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
});

const { registrationRecord } = require('./registration');

/**
 * Called by the app right after a self-registration (2026-11-12, user: an
 * account kept being registered and nobody could tell by whom): saves the
 * phone / browser details plus the IP once on `users/{uid}.registeredFrom`,
 * shown on the user form. Only for the caller's own pending account.
 */
exports.noteRegistration = onCall({ maxInstances: 2 }, async (req) => {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in first.');
  const ref = admin.firestore().doc(`users/${uid}`);
  const snap = await ref.get();
  if (!snap.exists || snap.get('approval') !== 'pending' || snap.get('registeredFrom')) return { saved: false };
  const raw = req.rawRequest;
  await ref.update({
    registeredFrom: { ...registrationRecord(req.data, raw?.headers, raw?.ip), at: admin.firestore.FieldValue.serverTimestamp() },
  });
  return { saved: true };
});

const LEAVES_SITE_ROLES = ['sales_exec', 'kam', 'driver'];
// Request breaks before leaving the site (UserRole.asksForBreaks, 2026-11-05).
const BREAK_ROLES = ['worker', 'operator', 'warehouse_supervisor', 'forklift_driver'];
const DERIVED = ['breakMin', 'breakOverMin', 'checkInAt', 'checkInSource', 'siteId', 'inside', 'lastExitAt', 'checkOutAt', 'checkOutType',
  'closed', 'workedMin', 'countedMin', 'overtimeMin', 'lateMin', 'afterHoursMin', 'awayMin', 'lastSeenAt',
  'overtimeOn', 'overtimeConfirmedAt', 'overtimeDeclined', 'overtimeEndUnknown', 'overtimeStatus', 'checkInEventAt'];
const TIME_FIELDS = ['checkInAt', 'lastExitAt', 'checkOutAt', 'lastSeenAt', 'overtimeConfirmedAt', 'checkInEventAt'];

/** The person's own schedule (`users.workSchedule`, user form) or the company work hours. */
function scheduleOf(user, hours) {
  const v = user.workSchedule;
  if (v && Array.isArray(v.days) && typeof v.start === 'number' && typeof v.end === 'number' && v.end > v.start) {
    return { days: v.days.filter((d) => d >= 1 && d <= 7), start: v.start, end: v.end };
  }
  return hours;
}

/** Monday = 1 … Sunday = 7 of 'yyyy-MM-dd'. */
const weekdayOf = (date) => {
  const d = new Date(`${date}T00:00:00Z`).getUTCDay();
  return d === 0 ? 7 : d;
};

/** 'HH:mm' Saudi time of epoch ms. */
const saudiClock = (ms) => new Date(ms + 3 * 3600 * 1000).toISOString().slice(11, 16);

/** Check-ins older than this aren't announced (e.g. days recalculated after a deploy). */
const CHECK_IN_NOTICE_MS = 3 * 3600 * 1000;

/**
 * First check-in of the day: tells the employee and every active GM (user
 * decision 2026-10-20). Fixed ids, so a day is announced once even when two
 * events are processed at the same time.
 */
async function announceCheckIn(data, d, user, now) {
  const db = admin.firestore();
  const site = d.siteId ? (await db.doc(`work_sites/${d.siteId}`).get()).get('name') || '' : '';
  // The employee and the people they report to (user decision 2026-11-11,
  // replaces "every GM"): direct managers + their warehouse supervisor; the
  // GM only for people who report to the GM.
  const users = (await db.collection('users').where('active', '==', true).get()).docs
    .map((x) => ({ id: x.id, ...x.data() }));
  const to = new Set([data.uid, ...lateManagers({ ...user, id: data.uid }, data.uid, users)]);
  await Promise.all([...to].map((toId) => db.doc(`notifications/checkIn_${data.uid}_${data.date}_${toId}`).create({
    toId, fromId: data.uid, ownerId: data.uid, type: 'attendanceCheckedIn', date: data.date,
    count: d.lateMin || 0, siteName: site, time: saudiClock(d.checkInAt), read: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  }).catch((e) => { if (e.code !== 6) throw e; }))); // 6 = already exists
}

/**
 * Last GPS fix at the site on [date] (location_history; tracked people only),
 * for a day with no exit seen (2026-10-24). Null without one.
 */
async function lastSeenAtSite(uid, date, siteId) {
  if (!siteId) return null;
  const [history, site] = await Promise.all([
    admin.database().ref(`location_history/${uid}/${date}`).get(),
    admin.firestore().doc(`work_sites/${siteId}`).get(),
  ]);
  const lat = site.get('lat'), lng = site.get('lng');
  if (typeof lat !== 'number' || typeof lng !== 'number') return null;
  const radius = (site.get('radius') || 100) + 50;
  let last = null;
  for (const p of Object.values(history.val() || {})) {
    if (typeof p?.t !== 'number' || typeof p.lat !== 'number' || (p.accuracy || 0) > ROUTE_MAX_ACCURACY) continue;
    if (metersBetween(p, { lat, lng }) <= radius && (last === null || p.t > last)) last = p.t;
  }
  return last;
}

/** A site's {lat, lng, radius}, or null. */
async function siteOf(siteId) {
  if (!siteId) return null;
  const site = await admin.firestore().doc(`work_sites/${siteId}`).get();
  const lat = site.get('lat'), lng = site.get('lng');
  return typeof lat === 'number' && typeof lng === 'number' ? { lat, lng, radius: site.get('radius') || 100 } : null;
}

/**
 * GPS arrival (2026-10-28) of the stay the day's first check-in event
 * falls in, from location_history (tracked people; others have none).
 * Worked out once per first event: `arrivalFor` = that event's time,
 * `arrivedAt` = the arrival (null = none earlier). Returns {arrivedAt, update}.
 */
async function gpsArrival(data, events) {
  const ms = (v) => (v?.toMillis ? v.toMillis() : v);
  const first = events.filter((e) => ['in', 'checkIn', 'hrIn'].includes(e.type) && typeof e.at === 'number')
    .sort((a, b) => a.at - b.at)[0];
  if (!first || first.type === 'hrIn') return { arrivedAt: null, update: {} };
  if (ms(data.arrivalFor) === first.at) return { arrivedAt: ms(data.arrivedAt) ?? null, update: {} };
  const [history, site] = await Promise.all([
    admin.database().ref(`location_history/${data.uid}/${data.date}`).get(),
    siteOf(first.siteId),
  ]);
  const found = site ? siteArrival(Object.values(history.val() || {}), site, first.at) : null;
  const arrivedAt = found !== null && found < first.at ? found : null;
  const ts = admin.firestore.Timestamp.fromMillis;
  return { arrivedAt, update: { arrivalFor: ts(first.at), arrivedAt: arrivedAt === null ? null : ts(arrivedAt) } };
}

/**
 * A missed geofence exit / return from the phone's GPS (2026-10-31; tracked
 * people and office staff whose GPS is recorded): while the day is open,
 * the latest fixes (`gpsPresence`) vs `inside`. Returns the event to add
 * {type 'out' | 'in', at, siteId, source 'gps'} or null. Placed after the
 * day's latest event, and only when it really changes "inside" ([check]),
 * so it can't repeat.
 */
async function gpsSiteEvent(data, d, user, events, now, check) {
  if (d.closed || d.checkInAt === null) return null;
  const ids = Array.isArray(user.workSiteIds) ? user.workSiteIds : [];
  const sites = (await Promise.all(ids.map(siteOf))).map((x, k) => x && { ...x, id: ids[k] }).filter(Boolean);
  if (!sites.length) return null;
  const ref = admin.database().ref(`location_history/${data.uid}/${data.date}`);
  const latest = Object.values((await ref.orderByKey().limitToLast(60).get()).val() || {});
  let p = gpsPresence(latest, sites, now);
  // Left (or came back) before these fixes: the whole day tells when.
  if (p?.fromStart && latest.length >= 60) p = gpsPresence(Object.values((await ref.get()).val() || {}), sites, now);
  if (!p || p.inside === d.inside) return null;
  const lastEvent = Math.max(d.checkInAt, ...events.map((e) => e.at).filter((t) => typeof t === 'number'));
  const at = Math.max(p.at, lastEvent + 1000);
  const event = { type: p.inside ? 'in' : 'out', at, siteId: p.inside ? p.siteId : d.siteId ?? null, source: 'gps' };
  return check(event) ? event : null;
}

/**
 * Overtime started (2026-10-25): site staff confirmed it (issue 'site') →
 * their direct manager(s), who approve it later on the Attendance page; a
 * driver still on the road at end + 10 min (issue 'driving') → the driver
 * too (overtime sound). Once a day (fixed ids).
 */
async function announceOvertime(data, siteId, user, endMs, issue) {
  const db = admin.firestore();
  const users = (await db.collection('users').where('active', '==', true).get()).docs
    .map((x) => ({ id: x.id, ...x.data() }));
  const site = siteId ? (await db.doc(`work_sites/${siteId}`).get()).get('name') || '' : '';
  const to = new Set([...(issue === 'driving' ? [data.uid] : []), ...directManagers(user, data.uid, users),
    ...departmentHeads(user, data.uid, users)]);
  await Promise.all([...to].map((toId) => db.doc(`notifications/overtime_${data.uid}_${data.date}_${toId}`).create({
    toId, fromId: data.uid, ownerId: data.uid, type: 'overtimeStarted', issue, date: data.date,
    siteName: site, time: saudiClock(endMs), count: 0, read: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  }).catch((e) => { if (e.code !== 6) throw e; }))); // 6 = already exists
}

/** "Start overtime?" to the person (2026-10-25; count 1 = the reminder). */
async function askOvertime(data, siteId, endMs, remind, issue = null) {
  const db = admin.firestore();
  const site = siteId ? (await db.doc(`work_sites/${siteId}`).get()).get('name') || '' : '';
  await db.doc(`notifications/${remind ? 'otAsk2' : 'otAsk'}_${data.uid}_${data.date}`).create({
    toId: data.uid, fromId: data.uid, ownerId: data.uid, type: 'overtimeAsk', date: data.date, ...(issue ? { issue } : {}),
    siteName: site, time: saudiClock(endMs), count: remind ? 1 : 0, read: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  }).catch((e) => { if (e.code !== 6) throw e; });
}

/** Shift-end notices only this soon after the end (not for days recalculated later). */
const OVERTIME_NOTICE_MS = 2 * 3600 * 1000;

/** Works the day out from its events (see attendance.js) and saves the result when it changed. */
async function updateAttendance(ref, data, hours, now, { graceMin, awayGraceMin, breakAllowanceMin, minOvertimeMin }) {
  if (!data?.uid || !/^\d{4}-\d{2}-\d{2}$/.test(data.date || '')) return;
  const user = (await admin.firestore().doc(`users/${data.uid}`).get()).data() || {};
  const mine = scheduleOf(user, hours);
  const ms = (v) => (v?.toMillis ? v.toMillis() : v);
  const c = data.correction;
  const events = correctedEvents(
    (data.events || []).map((e) => ({ ...e, at: ms(e.at) })),
    c ? { checkInAt: ms(c.checkInAt), checkOutAt: ms(c.checkOutAt), siteId: c.siteId } : null,
  );
  const leavesSite = typeof user.leaveSiteAllowed === 'boolean' ? user.leaveSiteAllowed : LEAVES_SITE_ROLES.includes(user.role);
  const options = {
    startMs: mine.days.includes(weekdayOf(data.date)) ? saudiTime(data.date, mine.start) : null,
    endMs: saudiTime(data.date, mine.end),
    closeAllMs: saudiTime(data.date, 23 * 60 + 55),
    now,
    // User form "Allowed to leave the site" (2026-10-22); not set = sales team and drivers.
    leavesSite,
    // People who request breaks (AppUser.requestsBreaks): time out over the daily allowance is deducted.
    breakAllowanceMin: BREAK_ROLES.includes(user.role) && !leavesSite ? breakAllowanceMin : null,
    overtimeAllowed: user.overtimeAllowed === true,
    overtimeMaxMin: overtimeCap(user.overtimeMaxMin),
    graceMin,
    awayGraceMin,
    minOvertimeMin,
    driver: user.role === 'driver',
    // Driver overtime (driverOvertime below): running or done.
    drive: ['running', 'done'].includes(data.driveOvertime?.status) && ms(data.driveOvertime.startAt)
      ? { startAt: ms(data.driveOvertime.startAt), endAt: ms(data.driveOvertime.endAt) ?? null, place: data.driveOvertime.place ?? null }
      : null,
    // Break requests of the day (copied here by breakRequestWritten, 2026-11-05).
    breaks: (Array.isArray(data.breaks) ? data.breaks : [])
      .map((b) => ({ id: b.id, at: ms(b.at), minutes: b.minutes || 0, status: b.status || 'pending' })),
  };
  // Overtime day allowed by a manager (2026-11-08, `overtime_days`): copied
  // onto the day for the app; a day off / holiday = the whole stay is overtime.
  const otDoc = await admin.firestore().doc(`overtime_days/${data.uid}_${data.date}`).get();
  if (otDoc.exists) {
    const holidays = options.startMs === null ? [] : (await admin.firestore().doc('settings/holidays').get()).get('dates') || [];
    options.overtimeDay = { dayOff: options.startMs === null || holidays.includes(data.date) };
    // Assigned overtime hours (drivers, 2026-11-25): replaces what staying late would record.
    if (user.role === 'driver' && otDoc.get('assignedMin') > 0) options.overtimeDay.assignedMin = otDoc.get('assignedMin');
  } else options.overtimeDay = null;
  const assignedMin = options.overtimeDay?.assignedMin ?? null;
  if (assignedMin) options.drive = null;
  const otField = otDoc.exists
    ? { byId: otDoc.get('byId') || null, note: otDoc.get('note') || '', dayOff: options.overtimeDay.dayOff,
      ...(assignedMin ? { assignedMin } : {}) }
    : null;
  const oldOt = data.overtimeDay ?? null;
  const sameOt = oldOt === null || otField === null ? oldOt === otField
    : oldOt.byId === otField.byId && oldOt.note === otField.note && oldOt.dayOff === otField.dayOff
      && (oldOt.assignedMin ?? null) === (otField.assignedMin ?? null);
  if (!sameOt) {
    await ref.update({ overtimeDay: otField ?? admin.firestore.FieldValue.delete() });
    return; // runs again with it
  }
  // At the site before the first check-in event (GPS): the day starts then (2026-10-28).
  const arrival = await gpsArrival(data, events);
  options.arrivedAt = arrival.arrivedAt;
  let d = deriveDay(events, options);
  // The phone missed leaving / coming back: the GPS says so (2026-10-31).
  // Saved as an event; this trigger runs again with it.
  const gps = await gpsSiteEvent(data, d, user, events, now, (e) => deriveDay([...events, e], options).inside === (e.type === 'in'))
    .catch((e) => { console.warn('gps site event', data.uid, e.message); return null; });
  if (gps) {
    await ref.update({ events: admin.firestore.FieldValue.arrayUnion({ ...gps, at: admin.firestore.Timestamp.fromMillis(gps.at) }) });
    return;
  }
  // Closed with no exit seen: with overtime, the last GPS fix at the site
  // tells how long they stayed.
  if (d.checkOutType === 'auto' && (options.overtimeAllowed || options.overtimeDay)) {
    const lastSeenAt = await lastSeenAtSite(data.uid, data.date, d.siteId);
    if (lastSeenAt !== null) d = deriveDay(events, { ...options, lastSeenAt });
  }
  // For the managers' approval (Attendance page, Home card): 'pending' until
  // a manager saves `overtimeReview` {minutes, byId, at, note, rejected?}
  // (rejected 2026-10-27: minutes 0).
  const update = { ...arrival.update };
  // Assigned overtime is approved by assigning it (user decision 2026-11-25):
  // an automatic review, kept in step with the hours; a manager's own review stays.
  let review = data.overtimeReview ?? null;
  if (assignedMin && (!review || (review.assigned === true && review.minutes !== assignedMin))) {
    review = { minutes: assignedMin, byId: otField.byId, at: admin.firestore.Timestamp.fromMillis(now), note: otField.note, assigned: true };
    update.overtimeReview = review;
  } else if (!assignedMin && review?.assigned === true) {
    review = null; // assignment taken back
    update.overtimeReview = admin.firestore.FieldValue.delete();
  }
  d.overtimeStatus = assignedMin
    ? (review?.rejected === true ? 'rejected' : 'approved')
    : d.closed && d.overtimeMin > 0
    ? (review ? (review.rejected === true ? 'rejected' : 'approved') : 'pending')
    : d.overtimeOn && !d.closed ? 'running' : null;
  if (data.overtimeUnconfirmed !== undefined) update.overtimeUnconfirmed = admin.firestore.FieldValue.delete();
  for (const k of DERIVED) {
    const v = TIME_FIELDS.includes(k) && d[k] !== null ? admin.firestore.Timestamp.fromMillis(d[k]) : d[k];
    const old = data[k];
    const same = old?.toMillis && v?.toMillis ? old.toMillis() === v.toMillis() : old === v || (old === undefined && v === null);
    if (!same) update[k] = v;
  }
  if (d.checkInAt !== null && data.checkInNotified !== true) {
    update.checkInNotified = true;
    if (now - d.checkInAt < CHECK_IN_NOTICE_MS) await announceCheckIn(data, d, user, now);
  }
  // "Start overtime?" 10 min after the end, reminded once (site staff, 2026-10-25).
  const ask = options.startMs === null ? null : overtimeAskDue(d, {
    ...options, askedAt: ms(data.overtimeAskedAt) ?? null, remindedAt: ms(data.overtimeRemindedAt) ?? null,
  });
  if (ask) {
    update[ask === 'ask' ? 'overtimeAskedAt' : 'overtimeRemindedAt'] = admin.firestore.Timestamp.fromMillis(now);
    await askOvertime(data, d.siteId, options.endMs, ask === 'remind');
  }
  // Confirmed: the direct managers are told (they approve it later).
  if (d.overtimeConfirmedAt !== null && !options.drive && data.overtimeNotified !== true) {
    update.overtimeNotified = true;
    if (now - d.overtimeConfirmedAt < OVERTIME_NOTICE_MS) await announceOvertime(data, d.siteId, user, options.endMs, 'site');
  }
  // Still inside after the end with overtime: ask the phone (silent push)
  // whether they're still at the site, every 30 min up to the cap
  // (2026-10-25; a sleeping phone sends no exit, so the overtime was lost).
  if (siteCheckDue(d, { ...options, lastCheckAt: ms(data.siteCheckAt) ?? null })) {
    update.siteCheckAt = admin.firestore.Timestamp.fromMillis(now);
    update.siteChecks = (data.siteChecks || 0) + 1;
    await sendWakePing(data.uid, { type: 'siteCheck', date: data.date })
      .catch((e) => console.warn('site check', data.uid, e.message));
  }
  if (Object.keys(update).length > 0) await ref.update(update);
}

/** App settings the day rules use (same ranges as `AppSetting` in app_settings.dart). */
async function attendanceSettings() {
  const [graceMin, awayGraceMin, breakAllowanceMin, minOvertimeMin] = await Promise.all([
    appSetting('lateGraceMin', LATE_GRACE_MIN, 0, 60),
    appSetting('awayGraceMin', AWAY_GRACE_MIN, 5, 240),
    appSetting('breakAllowanceMin', BREAK_ALLOWANCE_MIN, 0, 240),
    appSetting('minOvertimeMin', MIN_OVERTIME_MIN, 0, 120),
  ]);
  return { graceMin, awayGraceMin, breakAllowanceMin, minOvertimeMin };
}

/** Recalculates a day whenever a phone adds an event. */
exports.attendanceUpdated = onDocumentWritten('attendance/{id}', async (event) => {
  const after = event.data?.after;
  if (!after?.exists) return;
  // Checked in: their late follow-up ends, nobody above is told (2026-11-11).
  const before = event.data?.before?.exists ? event.data.before.data() : null;
  if (!teamAlerts.checkedIn(before) && teamAlerts.checkedIn(after.data())) {
    await closeTeamAlert(teamAlerts.alertId('late', event.params.id), teamAlerts.checkedInAction());
  }
  const hours = workHours((await admin.database().ref('settings/workHours').get()).val());
  await updateAttendance(after.ref, after.data(), hours, Date.now(), await attendanceSettings());
});

/**
 * Break requests (2026-11-05, break_request.dart): copies the person's
 * requests of that day onto their attendance day (`breaks` [{id, at,
 * minutes, status, decidedBy}]) so deriveDay sees them; the update runs
 * attendanceUpdated again. No attendance day yet: nothing to do (the app
 * asks only while checked in).
 */
exports.breakRequestWritten = onDocumentWritten('break_requests/{id}', async (event) => {
  const d = event.data?.after?.data() || event.data?.before?.data();
  if (!d?.uid || !/^\d{4}-\d{2}-\d{2}$/.test(d.date || '')) return;
  await followRequest('break', event, (r) => ({ toIds: r.approverIds || [], note: r.reason, count: r.minutes || 0 }));
  const db = admin.firestore();
  const ref = db.doc(`attendance/${d.uid}_${d.date}`);
  const [day, list] = await Promise.all([
    ref.get(),
    db.collection('break_requests').where('uid', '==', d.uid).where('date', '==', d.date).get(),
  ]);
  if (!day.exists) return;
  const breaks = list.docs
    .filter((x) => x.get('createdAt'))
    .map((x) => ({
      id: x.id, at: x.get('createdAt'), minutes: x.get('minutes') || 0,
      status: x.get('status') || 'pending', decidedBy: x.get('decidedBy') || null,
    }))
    .sort((a, b) => a.at.toMillis() - b.at.toMillis());
  await ref.update({ breaks });
});

/** Every 10 minutes: closes open days whose time has come (end of the work day, late evening). */
/**
 * Overtime day allowed / taken back (2026-11-08): the person's attendance
 * day picks it up (updateAttendance copies it and recalculates); a day not
 * started yet reads it when the first event comes. The employee is told.
 */
exports.overtimeDayWritten = onDocumentWritten('overtime_days/{id}', async (event) => {
  const before = event.data?.before?.data();
  const after = event.data?.after?.data();
  const d = after || before;
  if (!d?.uid || !/^\d{4}-\d{2}-\d{2}$/.test(d.date || '')) return;
  const db = admin.firestore();
  const day = await db.doc(`attendance/${d.uid}_${d.date}`).get();
  if (day.exists) {
    const hours = workHours((await admin.database().ref('settings/workHours').get()).val());
    await updateAttendance(day.ref, day.data(), hours, Date.now(), await attendanceSettings());
  } else if (after?.assignedMin > 0) {
    // Assigned hours count without a check-in (2026-11-25): the day is made
    // here, and attendanceUpdated works it out.
    await day.ref.set({ uid: d.uid, date: d.date, month: d.date.slice(0, 7), events: [] });
  }
  if (after && !before) {
    await db.doc(`notifications/otDay_${d.uid}_${d.date}`).set({
      toId: d.uid, fromId: d.byId || '', ownerId: d.uid, type: 'overtimeDayAllowed', date: d.date,
      note: (d.note || '').slice(0, 140), count: after.assignedMin > 0 ? after.assignedMin : 0, read: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
});

exports.closeAttendance = onSchedule(
  { schedule: 'every 10 minutes', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    const open = await admin.firestore().collection('attendance').where('closed', '==', false).get();
    const hours = workHours((await admin.database().ref('settings/workHours').get()).val());
    const now = Date.now();
    if (!open.empty) {
      const settings = await attendanceSettings();
      for (const d of open.docs) await updateAttendance(d.ref, d.data(), hours, now, settings);
    }
    // Also with no open day: a driver who left the site earlier is closed at
    // the end ('endOfDay') and still has to be checked for driving overtime
    // (26 Oct: Worker Number Two's overtime never started because of that).
    await driverOvertime(hours, now).catch((e) => console.error('driver overtime', e));
    await fieldOvertime(hours, now).catch((e) => console.error('field overtime', e));
  },
);

/** A driver's places that end their overtime: their work sites (else every active one) and home. */
async function driverPlaces(user) {
  const sites = (await admin.firestore().collection('work_sites').where('active', '==', true).get()).docs
    .map((d) => ({ id: d.id, ...d.data() }));
  const ids = Array.isArray(user.workSiteIds) ? user.workSiteIds : [];
  const mine = sites.filter((x) => ids.includes(x.id));
  const places = (mine.length ? mine : sites).map((x) => ({ lat: x.lat, lng: x.lng, radius: x.radius || 100, kind: 'site' }));
  const h = user.homeLocation;
  if (typeof h?.lat === 'number' && typeof h.lng === 'number') places.push({ lat: h.lat, lng: h.lng, radius: HOME_RADIUS_M, kind: 'home' });
  return places;
}

/**
 * Driver overtime (user decisions 2026-10-25, rules 2026-10-27), run with
 * closeAttendance, decided at end + `driveHomeGraceMin` (App settings, 30;
 * at least 10 min) from location_history (`driveDecide`):
 * - at a work site or home at the end, or still driving and home within the
 *   grace (the drive home) → {status 'none'};
 * - still driving at the end and already arrived at a site (or home after
 *   the grace) → {status 'done', startAt = end, endAt, place};
 * - still driving, not arrived → {status 'running'}, the driver and their
 *   direct managers told; `driveEnd` later finds the arrival → 'done';
 * - no fix near the end by an hour after the decision time → {status 'late'}.
 * The day closes at the arrival; the manager approves / changes / rejects it.
 */
async function driverOvertime(hours, now) {
  const db = admin.firestore();
  const rtdb = admin.database();
  const drivers = await db.collection('users').where('role', '==', 'driver').where('overtimeAllowed', '==', true).get();
  // Arriving home this soon after the end = the drive home (App settings, 2026-10-27).
  const homeGraceMs = (await appSetting('driveHomeGraceMin', DRIVE_HOME_GRACE_MIN, 0, 120)) * 60000;
  const decideAfterMs = Math.max(10 * 60000, homeGraceMs);
  for (const u of drivers.docs) {
    const user = u.data();
    if (user.active !== true) continue;
    const date = saudiDay(now);
    const mine = scheduleOf(user, hours);
    if (!mine.days.includes(weekdayOf(date))) continue;
    const endMs = saudiTime(date, mine.end);
    if (now < endMs + decideAfterMs || now > endMs + decideAfterMs + 70 * 60000) continue;
    const ref = db.doc(`attendance/${u.id}_${date}`);
    const day = await ref.get();
    if (!day.exists || !day.get('checkInAt') || day.get('driveOvertime')) continue;
    if (day.get('overtimeDay')?.assignedMin > 0) continue; // hours assigned: staying late isn't recorded
    const [history, places] = await Promise.all([rtdb.ref(`location_history/${u.id}/${date}`).get(), driverPlaces(user)]);
    const r = driveDecide({ points: Object.values(history.val() || {}), endMs, now, homeGraceMs, places });
    if (r === 'wait') continue;
    const ts = admin.firestore.Timestamp.fromMillis;
    if (r.status === 'running') {
      await ref.update({ driveOvertime: { status: 'running', startAt: ts(endMs), startedAt: ts(now) } });
      await announceOvertime({ uid: u.id, date }, null, user, endMs, 'driving');
    } else if (r.status === 'done') {
      // Already back (e.g. at the site at 17:25): recorded, waits for the manager's approval.
      await ref.update({ driveOvertime: { status: 'done', startAt: ts(endMs), startedAt: ts(now), endAt: ts(r.endAt), place: r.place } });
    } else {
      await ref.update({ driveOvertime: { status: r } });
    }
  }
  const running = await db.collection('attendance').where('driveOvertime.status', '==', 'running').get();
  for (const doc of running.docs) {
    const data = doc.data();
    if (data.driveOvertime.kind === 'field') continue; // fieldOvertime below
    if (data.overtimeDay?.assignedMin > 0) continue; // assigned after it started: not recorded
    const startAt = data.driveOvertime.startAt?.toMillis?.();
    if (!startAt || !data.uid) continue;
    const user = (await db.doc(`users/${data.uid}`).get()).data() || {};
    const capMs = overtimeCap(user.overtimeMaxMin) * 60000;
    // The cap can run past midnight.
    const days = [...new Set([data.date, saudiDay(Math.min(now, startAt + capMs))])];
    const [places, ...histories] = await Promise.all([
      driverPlaces(user),
      ...days.map((day) => rtdb.ref(`location_history/${data.uid}/${day}`).get()),
    ]);
    const points = histories.flatMap((h) => Object.values(h.val() || {}));
    const r = driveEnd({ points, startAt, now, capMs, places });
    if (!r) continue;
    await doc.ref.update({
      'driveOvertime.status': 'done',
      'driveOvertime.endAt': admin.firestore.Timestamp.fromMillis(r.endAt),
      'driveOvertime.place': r.place,
    });
  }
}

/** RTDB `overtime_tracking/{uid}` {until}: keeps the phone recording GPS while field overtime runs. */
const overtimeTracking = (uid) => admin.database().ref(`overtime_tracking/${uid}`);

/**
 * Overtime away from the work sites (2026-11-21, `fieldDecide` / `fieldEnd`
 * in attendance.js): people with overtime allowed and allowed to leave the
 * site, not drivers. Decided 10 min after their end when they're checked in
 * and not inside a site (site staff get the usual "Start overtime?"):
 * at home → {kind 'field', status 'none'}; elsewhere → 'running' from the end
 * (not confirmed until they press Start; recorded either way, the manager
 * approves), the person asked and their managers told; no home location →
 * 'asked' (runs only once they press Start overtime). Then every run: their
 * otStart confirms (or starts an 'asked' one), otDecline ends it with no
 * overtime, a check-out ("End overtime") ends it, else `fieldEnd` finds the
 * end from the GPS (last job before home / cap / phone silent).
 */
async function fieldOvertime(hours, now) {
  const db = admin.firestore();
  const rtdb = admin.database();
  const ts = admin.firestore.Timestamp.fromMillis;
  const ms = (v) => (v?.toMillis ? v.toMillis() : v);
  const people = await db.collection('users').where('overtimeAllowed', '==', true).get();
  const date = saudiDay(now);
  for (const u of people.docs) {
    const user = u.data();
    if (user.active !== true || user.role === 'driver') continue;
    const leavesSite = typeof user.leaveSiteAllowed === 'boolean' ? user.leaveSiteAllowed : LEAVES_SITE_ROLES.includes(user.role);
    if (!leavesSite) continue;
    const mine = scheduleOf(user, hours);
    if (!mine.days.includes(weekdayOf(date))) continue;
    const endMs = saudiTime(date, mine.end);
    if (now < endMs + 10 * 60000 || now > endMs + 80 * 60000) continue;
    const ref = db.doc(`attendance/${u.id}_${date}`);
    const day = await ref.get();
    if (!day.exists || !day.get('checkInAt') || day.get('driveOvertime')) continue;
    // At a work site after the end: the site's own "Start overtime?" applies.
    if (day.get('inside') === true && day.get('closed') !== true) continue;
    if (day.get('overtimeDay')?.dayOff === true) continue;
    // Checked out by hand before the end: done for the day.
    if (day.get('checkOutType') === 'manual' || day.get('checkOutType') === 'hr') continue;
    const h = user.homeLocation;
    const home = typeof h?.lat === 'number' && typeof h.lng === 'number' ? { lat: h.lat, lng: h.lng } : null;
    const history = await rtdb.ref(`location_history/${u.id}/${date}`).get();
    const r = fieldDecide({ points: Object.values(history.val() || {}), endMs, now, home });
    if (r === 'wait') continue;
    const capMs = overtimeCap(user.overtimeMaxMin) * 60000;
    const data = { uid: u.id, date };
    if (r === 'running') {
      await ref.update({ driveOvertime: { kind: 'field', status: 'running', startAt: ts(endMs), startedAt: ts(now), confirmed: false } });
      await overtimeTracking(u.id).set({ until: endMs + capMs, date });
      await askOvertime(data, null, endMs, false, 'field');
      await announceOvertime(data, null, user, endMs, 'field');
    } else if (r === 'ask') {
      await ref.update({ driveOvertime: { kind: 'field', status: 'asked', startAt: ts(endMs), startedAt: ts(now), confirmed: false } });
      await askOvertime(data, null, endMs, false, 'fieldAsk');
    } else {
      await ref.update({ driveOvertime: { kind: 'field', status: r } });
    }
  }
  // Running / asked: the person's answer, the button, or the GPS ends it.
  const open = await db.collection('attendance').where('driveOvertime.status', 'in', ['running', 'asked']).get();
  for (const doc of open.docs) {
    const data = doc.data();
    const f = data.driveOvertime;
    if (f.kind !== 'field' || !data.uid) continue;
    const startAt = ms(f.startAt);
    if (!startAt) continue;
    const user = (await db.doc(`users/${data.uid}`).get()).data() || {};
    const capMs = overtimeCap(user.overtimeMaxMin) * 60000;
    const events = (data.events || []).map((e) => ({ type: e.type, at: ms(e.at) })).filter((e) => typeof e.at === 'number' && e.at >= startAt - 10 * 60000);
    const firstOf = (type) => events.filter((e) => e.type === type).sort((a, b) => a.at - b.at)[0];
    const decline = firstOf('otDecline');
    const start = firstOf('otStart');
    const out = firstOf('checkOut');
    const stop = async (fields) => {
      await doc.ref.update(fields);
      await overtimeTracking(data.uid).remove();
    };
    if (decline && (!start || decline.at > start.at)) {
      await stop({ driveOvertime: { kind: 'field', status: 'none', declinedAt: ts(decline.at) } });
      continue;
    }
    if (f.status === 'asked') {
      if (start) {
        await doc.ref.update({ 'driveOvertime.status': 'running', 'driveOvertime.confirmed': true, 'driveOvertime.confirmedAt': ts(start.at) });
        await overtimeTracking(data.uid).set({ until: startAt + capMs, date: data.date });
        await announceOvertime(data, null, user, startAt, 'field');
      } else if (now >= startAt + capMs) {
        await doc.ref.update({ driveOvertime: { kind: 'field', status: 'none' } });
      }
      continue;
    }
    if (start && f.confirmed !== true) {
      await doc.ref.update({ 'driveOvertime.confirmed': true, 'driveOvertime.confirmedAt': ts(start.at) });
    }
    if (out) {
      await stop({ 'driveOvertime.status': 'done', 'driveOvertime.endAt': ts(Math.max(out.at, startAt)), 'driveOvertime.place': 'button' });
      continue;
    }
    // Home has no location: only the button, the cap or the silent phone end it.
    const hl = user.homeLocation;
    const home = typeof hl?.lat === 'number' && typeof hl.lng === 'number' ? { lat: hl.lat, lng: hl.lng } : null;
    const days = [...new Set([data.date, saudiDay(Math.min(now, startAt + capMs))])];
    const histories = await Promise.all(days.map((d) => rtdb.ref(`location_history/${data.uid}/${d}`).get()));
    const points = histories.flatMap((x) => Object.values(x.val() || {}));
    const r = fieldEnd({ points, startAt, now, capMs, home });
    if (!r) continue;
    await stop({
      'driveOvertime.status': 'done',
      'driveOvertime.endAt': ts(r.endAt),
      'driveOvertime.place': r.place,
    });
  }
}

/**
 * A person's direct manager(s) (user decision 2026-10-22, teams 2026-10-30):
 * a sales exec's KAM, else the sales managers; a KAM's sales managers;
 * drivers, warehouse supervisors and workers the logistics manager;
 * engineers, operators and Production workers the factory manager;
 * everyone else's GMs (also when no one fits). Same as `directManagersOf`
 * in notifications.dart.
 */
function directManagers(person, uid, users) {
  // Chosen on the user form (2026-10-23).
  const chosen = users.find((u) => u.id === person.managerId && u.active === true && u.id !== uid);
  if (chosen) return [chosen.id];
  const withRole = (r) => users.filter((u) => u.active === true && hasRole(u, r) && u.id !== uid).map((u) => u.id);
  if (person.role === 'gm') return [];
  let found = [];
  if (person.role === 'sales_exec') {
    found = users.filter((u) => u.id === person.kamId && u.active === true && hasRole(u, 'kam')).map((u) => u.id);
    if (found.length === 0) found = withRole('sales_manager');
  } else if (person.role === 'kam') {
    found = withRole('sales_manager');
  } else if (person.role === 'engineer' || person.role === 'operator'
    || (person.role === 'worker' && person.department === 'production')) {
    found = withRole('factory_manager');
  } else if (person.role === 'driver' || person.role === 'warehouse_supervisor' || person.role === 'worker'
    || person.role === 'forklift_driver') {
    found = withRole('logistics_manager');
  } else {
    found = withRole('gm');
  }
  return found.length > 0 ? found : withRole('gm');
}

const MANAGER_ROLES = ['gm', 'sales_manager', 'kam', 'logistics_manager', 'factory_manager'];
/** `AppUser.departmentId`: the chosen department, else the role's default. */
function departmentOf(u) {
  if (u.department) return u.department;
  return {
    sales_exec: 'sales', kam: 'sales', sales_manager: 'sales', driver: 'logistics', forklift_driver: 'logistics',
    logistics_manager: 'logistics',
    warehouse_supervisor: 'warehouse', factory_manager: 'production', operator: 'production', engineer: 'production',
    gm: 'admin', hr: 'hr', accounting: 'accounting', procurement: 'procurement',
  }[u.role] || null;
}

/**
 * Head(s) of a person's department (2026-11-02): active managers of that
 * department whose own direct manager isn't another of them. They approve
 * the department's overtime. Same as `departmentHeadsOf` in notifications.dart.
 */
function departmentHeads(person, uid, users) {
  const dept = departmentOf(person);
  if (!dept) return [];
  const managers = new Set(users.filter((u) => u.active === true && departmentOf(u) === dept
    && (hasRole(u, MANAGER_ROLES) || u.isManager === true)).map((u) => u.id));
  return users.filter((u) => managers.has(u.id) && u.id !== uid
    && !directManagers(u, u.id, users).some((id) => managers.has(id))).map((u) => u.id);
}


/**
 * An active manager whose own direct manager isn't another manager of their
 * department (2026-11-17) = `isDepartmentHead` in notifications.dart.
 */
function isDepartmentHead(u, users) {
  const dept = departmentOf(u);
  if (u.active !== true || !dept || !(hasRole(u, MANAGER_ROLES) || u.isManager === true)) return false;
  const managers = new Set(users.filter((m) => m.active === true && departmentOf(m) === dept
    && (hasRole(m, MANAGER_ROLES) || m.isManager === true)).map((m) => m.id));
  return !directManagers(u, u.id, users).some((id) => managers.has(id));
}

/**
 * Who may read each person's location data besides the roles that read
 * everyone (KAM, SM, GM, logistics manager): RTDB `location_viewers/{uid}`
 * {viewerUid: true} (2026-11-04, employee map for department heads and
 * warehouse supervisors) = the app's `peopleUnder`: their warehouse
 * supervisor (`supervisorId`), direct managers and department heads. Read by
 * the RTDB rules of live_locations, presence, location_history and
 * device_status. Rebuilt for everyone on every users write (a change to one
 * person can change who heads a department).
 */
function locationViewers(users) {
  const active = users.filter((u) => u.active === true);
  // The GM is tracked since 2026-11-17 (user: "people who can see Fadi are
  // the department heads").
  const heads = active.filter((u) => isDepartmentHead(u, active)).map((u) => u.id);
  const out = {};
  for (const u of active) {
    const viewers = new Set();
    if (u.role === 'gm') for (const id of heads) viewers.add(id);
    if (u.supervisorId && u.supervisorId !== u.id && active.some((s) => s.id === u.supervisorId)) viewers.add(u.supervisorId);
    for (const id of directManagers(u, u.id, active)) viewers.add(id);
    for (const id of departmentHeads(u, u.id, active)) viewers.add(id);
    viewers.delete(u.id);
    if (viewers.size > 0) out[u.id] = Object.fromEntries([...viewers].sort().map((id) => [id, true]));
  }
  return out;
}

exports.syncLocationViewers = onDocumentWritten('users/{uid}', async () => {
  const users = (await admin.firestore().collection('users').get()).docs.map((d) => ({ id: d.id, ...d.data() }));
  await admin.database().ref('location_viewers').set(locationViewers(users));
});

/**
 * "Not coming to work" reported on the attendance card (2026-10-22,
 * `absences/{uid}_{date}`). Since 2026-10-31 the person's direct managers
 * who don't decide absences (factory / logistics manager, KAM, …) approve
 * first: saved as `managerIds` and only they are told; the app tells HR
 * after one approves. Without such a manager: HR and every GM (who decide
 * it) are told at once. `ref` = the absence id.
 */
/** The sales manager acts as HR until HR has an account (user request 2026-10-22, testing; `smActsAsHr` in absence.dart). */
const SM_ACTS_AS_HR = true;

exports.absenceReported = onDocumentCreated('absences/{id}', async (event) => {
  const a = event.data?.data();
  if (!a?.uid || !a.date) return;
  const db = admin.firestore();
  const users = (await db.collection('users').where('active', '==', true).get()).docs
    .map((d) => ({ id: d.id, ...d.data() }));
  const person = users.find((u) => u.id === a.uid) || {};
  const deciders = users.filter((u) => hasRole(u, 'hr', 'gm') || (SM_ACTS_AS_HR && hasRole(u, 'sales_manager'))).map((u) => u.id);
  // The direct manager approves first (2026-10-31): those who don't decide
  // absences themselves; HR is told once one of them approves (app side).
  const managers = directManagers(person, a.uid, users).filter((id) => !deciders.includes(id));
  if (managers.length) await event.data.ref.update({ managerIds: managers });
  const to = new Set(managers.length ? managers : deciders);
  to.delete(a.uid);
  // Follow-up (2026-11-11): told people must act, else it goes up.
  await openTeamAlert({ kind: 'absence', uid: a.uid, date: a.date, ref: event.params.id, note: a.note, toIds: [...to] });
  const batch = db.batch();
  for (const toId of to) {
    batch.set(db.collection('notifications').doc(), {
      toId, fromId: a.uid, ownerId: a.uid, type: 'absenceReported', date: a.date, count: 0,
      issue: a.reason || '', note: String(a.note || '').slice(0, 300), ref: event.params.id, read: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
});

const { leaveReminderDue, awaitingUids } = require('./leaveReminders');

/**
 * Leave approval reminders (user request 2026-10-30): every hour from 08:00
 * to 20:00 Riyadh, each pending request whose current step has waited 24 h
 * since it started (or since the last reminder) sends `leaveReminder`
 * (count = days waiting, ownerId = the requester) to that step's people
 * and stores `reminded` {step, at} on the request (logic leaveReminders.js).
 */
exports.leaveReminders = onSchedule(
  { schedule: '0 8-20 * * *', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    const now = Date.now();
    const db = admin.firestore();
    const pending = (await db.collection('leave_requests').where('status', '==', 'pending').get()).docs;
    const due = pending.map((d) => ({ d, ...leaveReminderDue(d.data(), now) })).filter((x) => x.due);
    if (due.length === 0) return;
    const users = (await db.collection('users').where('active', '==', true).get()).docs
      .map((d) => ({ id: d.id, ...d.data() }));
    const batch = db.batch();
    for (const { d, days } of due) {
      const r = d.data();
      for (const toId of awaitingUids(r.awaitingKey, r.uid, users)) {
        batch.set(db.collection('notifications').doc(), {
          toId, fromId: r.uid, ownerId: r.uid, type: 'leaveReminder', date: '', count: Math.max(days, 1),
          ref: d.id, read: false, createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
      batch.update(d.ref, { reminded: { step: r.stepIndex || 0, at: admin.firestore.Timestamp.fromMillis(now) } });
    }
    await batch.commit();
  },
);

/** Reminder this long after the start of the work day (user request 2026-10-20). */
const LATE_REMINDER_MIN = 15;

/** Needs attendance (user form switch; not set = anyone with a work site) and has a site. */
const checksAttendance = (u) => u.active === true && u.attendanceRequired !== false
  && Array.isArray(u.workSiteIds) && u.workSiteIds.length > 0;

/**
 * Every 5 minutes: anyone who needs attendance and isn't checked in 15
 * minutes after the start of their work day gets one reminder that day
 * (employee only, user decision 2026-10-20). Skips their days off, public
 * holidays (`settings/holidays`) and approved leave. Sent days in RTDB
 * `attendance_reminders/{uid}` = 'yyyy-MM-dd' (admin only).
 */
exports.attendanceReminders = onSchedule(
  { schedule: 'every 5 minutes', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    const now = Date.now();
    const today = saudiDay(now);
    const saudi = new Date(now + 3 * 3600 * 1000);
    const minute = saudi.getUTCHours() * 60 + saudi.getUTCMinutes();
    const weekday = weekdayOf(today);
    const db = admin.firestore();
    const rtdb = admin.database();

    const holidays = (await db.doc('settings/holidays').get()).get('dates') || [];
    if (holidays.includes(today)) return;
    const hours = workHours((await rtdb.ref('settings/workHours').get()).val());
    const activeDocs = (await db.collection('users').where('active', '==', true).get()).docs;
    const everyone = activeDocs.map((d) => ({ id: d.id, ...d.data() }));
    const users = activeDocs
      .filter((d) => checksAttendance(d.data()))
      .filter((d) => {
        const h = scheduleOf(d.data(), hours);
        return h.days.includes(weekday) && minute >= h.start + LATE_REMINDER_MIN && minute < h.end;
      });
    if (users.length === 0) return;

    const [sentSnap, daySnap, leaveSnap, absentSnap] = await Promise.all([
      rtdb.ref('attendance_reminders').get(),
      db.collection('attendance').where('date', '==', today).get(),
      db.collection('leave_requests').where('to', '>=', today).get(),
      db.collection('absences').where('date', '==', today).get(),
    ]);
    const sent = sentSnap.val() || {};
    const checkedIn = new Set(daySnap.docs
      .filter((d) => d.get('checkInAt') || (d.get('events') || []).some((e) => e.type === 'in' || e.type === 'checkIn'))
      .map((d) => d.get('uid')));
    const onLeave = new Set(leaveSnap.docs
      .filter((d) => d.get('status') === 'approved' && d.get('isLeave') !== false && d.get('from') <= today)
      .map((d) => d.get('uid')));
    // Told the company beforehand they won't come (2026-10-22).
    const absent = new Set(absentSnap.docs.map((d) => d.get('uid')));

    const batch = db.batch();
    const marks = {};
    const lateAlerts = [];
    for (const u of users) {
      if (sent[u.id] === today || checkedIn.has(u.id) || onLeave.has(u.id) || absent.has(u.id)) continue;
      const h = scheduleOf(u.data(), hours);
      marks[u.id] = today;
      const time = `${String(Math.floor(h.start / 60)).padStart(2, '0')}:${String(h.start % 60).padStart(2, '0')}`;
      batch.set(db.collection('notifications').doc(), {
        toId: u.id, fromId: u.id, ownerId: u.id, type: 'attendanceLate', date: today, count: 0,
        time, read: false, createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      lateAlerts.push({ kind: 'late', uid: u.id, date: today, ref: `${u.id}_${today}`, time, toIds: lateManagers(u.data(), u.id, everyone) });
    }
    if (Object.keys(marks).length === 0) return;
    await batch.commit();
    // Their managers are told and must record the action taken (2026-11-11).
    for (const a of lateAlerts) await openTeamAlert(a, { notify: true });
    await rtdb.ref('attendance_reminders').update(marks);
  },
);

/** Office staff whose GPS is recorded 08:00–18:00, not shared live (2026-10-28; `UserRole.recordsGps`). */
const GPS_RECORDED_ROLES = ['hr', 'accounting', 'procurement', 'worker', 'engineer', 'logistics_manager', 'warehouse_supervisor', 'factory_manager', 'operator', 'forklift_driver'];

/**
 * Every 5 minutes (2026-10-28, after Driver Number Two's 27 Oct: at the
 * site from 08:42, the geofence never fired, checked in by hand at 09:22):
 * tracked people (sales exec, KAM, driver) and office staff whose GPS is
 * recorded (2026-10-28, `GPS_RECORDED_ROLES`) who need attendance, aren't
 * checked in and whose last GPS point (≤15 min old) has been at one of their
 * sites (two fixes or more, `siteArrival`) are told to check in
 * (`attendanceAtSite`, alert sound, opens Home); reminded once 30 min later.
 * Work days, from 2 h before the start until the end; not on leave / absent.
 * Their check-in then starts at that GPS arrival anyway (`gpsArrival`).
 * Sent in RTDB `attendance_at_site/{uid}` {date, count, at} (admin only).
 */
exports.atSiteReminders = onSchedule(
  { schedule: 'every 5 minutes', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    const now = Date.now();
    const today = saudiDay(now);
    const saudi = new Date(now + 3 * 3600 * 1000);
    const minute = saudi.getUTCHours() * 60 + saudi.getUTCMinutes();
    const db = admin.firestore();
    const rtdb = admin.database();
    const holidays = (await db.doc('settings/holidays').get()).get('dates') || [];
    if (holidays.includes(today)) return;
    const hours = workHours((await rtdb.ref('settings/workHours').get()).val());
    const users = (await db.collection('users').where('role', 'in', ['sales_exec', 'kam', 'driver', ...GPS_RECORDED_ROLES]).get()).docs
      .filter((d) => checksAttendance(d.data()))
      .filter((d) => {
        const h = scheduleOf(d.data(), hours);
        return h.days.includes(weekdayOf(today)) && minute >= h.start - 120 && minute < h.end;
      });
    if (users.length === 0) return;
    const [sentSnap, sitesSnap] = await Promise.all([
      rtdb.ref('attendance_at_site').get(),
      db.collection('work_sites').where('active', '==', true).get(),
    ]);
    const sites = Object.fromEntries(sitesSnap.docs.map((d) => [d.id, { id: d.id, ...d.data(), radius: d.get('radius') || 100 }]));
    const sent = sentSnap.val() || {};
    for (const u of users) {
      const due = atSiteReminderDue(sent[u.id], today, now);
      if (!due) continue;
      // The latest point of today's route history (push keys sort by time).
      const last = await rtdb.ref(`location_history/${u.id}/${today}`).orderByKey().limitToLast(1).get();
      const p = Object.values(last.val() || {})[0];
      if (typeof p?.lat !== 'number' || typeof p.t !== 'number' || now - p.t > 15 * 60000 || (p.accuracy || 0) > 100) continue;
      const mine = (u.get('workSiteIds') || []).map((id) => sites[id]).filter(Boolean);
      const margin = Math.min(p.accuracy || 0, 100);
      const site = mine.find((x) => metersBetween(p, x) <= x.radius + margin);
      if (!site) continue;
      const [day, absence, leave, history] = await Promise.all([
        db.doc(`attendance/${u.id}_${today}`).get(),
        db.doc(`absences/${u.id}_${today}`).get(),
        db.collection('leave_requests').where('uid', '==', u.id).where('status', '==', 'approved').get(),
        rtdb.ref(`location_history/${u.id}/${today}`).get(),
      ]);
      if (day.get('checkInAt') || (day.get('events') || []).some((e) => e.type === 'in' || e.type === 'checkIn')) continue;
      if (absence.exists) continue;
      if (leave.docs.some((l) => l.get('isLeave') !== false && l.get('from') <= today && l.get('to') >= today)) continue;
      const points = Object.values(history.val() || {});
      const arrivedAt = siteArrival(points, site, now);
      // Two fixes there at least (one could be driving past).
      if (arrivedAt === null || points.filter((x) => x.t >= arrivedAt).length < 2) continue;
      await db.collection('notifications').add({
        toId: u.id, fromId: u.id, ownerId: u.id, type: 'attendanceAtSite', date: today, count: due === 'remind' ? 1 : 0,
        siteName: site.name || '', time: saudiClock(arrivedAt), read: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      await rtdb.ref(`attendance_at_site/${u.id}`).set({ date: today, count: due === 'remind' ? 2 : 1, at: now });
    }
  },
);

// Day timelines (user request 2026-10-20; drivers' deliveries 2026-10-24): each salesperson's / driver's working day
// split into client / driving / office / lunch / stopped / no data from their
// GPS points, saved in Firestore `day_timelines/{uid}_{yyyy-MM-dd}` for the
// Reports routing section and Route history (see timeline.js).
const { buildDayTimeline } = require('./timeline');

/**
 * Builds and saves one person's day; null when there's nothing to build.
 * [places] = client locations for drivers (deliveries matched by distance,
 * 2026-10-24); null for salespeople, whose client time comes from check-ins.
 */
async function saveTimeline(uid, day, hours, sites, places = null) {
  const isDriver = places !== null;
  if (!isDriver && !hours.days.includes(weekdayOf(day))) return null;
  const db = admin.firestore();
  const [history, visitSnap] = await Promise.all([
    admin.database().ref(`location_history/${uid}/${day}`).get(),
    isDriver ? null : db.collection('visits').where('salesExecId', '==', uid).where('month', '==', day.slice(0, 7)).get(),
  ]);
  const points = mainTrack(Object.values(history.val() || {})
    .filter((p) => typeof p?.lat === 'number' && typeof p?.lng === 'number' && typeof p?.t === 'number')
    .filter((p) => (p.accuracy || 0) <= ROUTE_MAX_ACCURACY)
    .sort((a, b) => a.t - b.t));
  const visits = (visitSnap?.docs ?? [])
    .map((d) => ({ id: d.id, ...d.data() }))
    .filter((v) => v.type !== 'call' && v.checkedInAt?.toMillis && typeof v.checkInLat === 'number' && typeof v.checkInLng === 'number')
    .map((v) => ({ id: v.id, clientId: v.clientId, at: v.checkedInAt.toMillis(), lat: v.checkInLat, lng: v.checkInLng }))
    .filter((v) => saudiDay(v.at) === day)
    .sort((a, b) => a.at - b.at);
  if (points.length === 0 && visits.length === 0) return null;
  const now = Date.now();
  const workDay = hours.days.includes(weekdayOf(day));
  // Work hours, stretched to cover visits made a little before / after them.
  let startMs = saudiTime(day, hours.start);
  let endMs = saudiTime(day, hours.end);
  if (visits.length) {
    startMs = Math.min(startMs, visits[0].at - 30 * 60000);
    endMs = Math.max(endMs, visits[visits.length - 1].at + 60 * 60000);
  }
  if (isDriver) {
    // Drivers are tracked all day (they keep the car): find the deliveries
    // over the whole day, then stretch the work hours to cover them; off days
    // only from the first delivery to the last.
    const whole = buildDayTimeline({ points, visits, sites, places, startMs: saudiTime(day, 0), endMs: saudiTime(day, 1440) - 1 });
    const stays = whole.clientStays;
    if (!workDay && stays.length === 0) return null;
    if (stays.length) {
      startMs = workDay ? Math.min(startMs, stays[0].from) : stays[0].from;
      endMs = workDay ? Math.max(endMs, stays[stays.length - 1].to) : stays[stays.length - 1].to;
    }
  }
  endMs = Math.min(endMs, Math.max(startMs, now)); // today: up to now
  const t = buildDayTimeline({ points, visits, sites, places: places ?? [], startMs, endMs });
  const doc = { uid, day, month: day.slice(0, 7), ...t, final: now > endMs + 3600000, builtAt: now };
  await db.doc(`day_timelines/${uid}_${day}`).set(doc);
  return doc;
}

async function timelineContext() {
  const [hoursSnap, siteSnap] = await Promise.all([
    admin.database().ref('settings/workHours').get(),
    admin.firestore().collection('work_sites').get(),
  ]);
  const sites = siteSnap.docs
    .map((d) => ({ id: d.id, ...d.data() }))
    .filter((s) => s.active !== false && typeof s.lat === 'number' && typeof s.lng === 'number');
  return { hours: workHours(hoursSnap.val()), sites };
}

/** Client locations (main + extras) for drivers' deliveries; kept 10 minutes per instance. */
let clientPlacesCache = null;
async function clientPlaces() {
  if (clientPlacesCache && Date.now() - clientPlacesCache.at < 10 * 60000) return clientPlacesCache.places;
  const snap = await admin.firestore().collection('clients').select('name', 'lat', 'lng', 'extraLocations').get();
  const places = [];
  for (const d of snap.docs) {
    const c = d.data();
    if (typeof c.lat !== 'number' || typeof c.lng !== 'number') continue; // extras only count with a main
    places.push({ clientId: d.id, name: c.name ?? '', locationId: null, lat: c.lat, lng: c.lng });
    for (const x of Array.isArray(c.extraLocations) ? c.extraLocations : []) {
      if (typeof x?.lat === 'number' && typeof x?.lng === 'number') {
        places.push({ clientId: d.id, name: c.name ?? '', locationId: x.id ?? null, lat: x.lat, lng: x.lng });
      }
    }
  }
  clientPlacesCache = { at: Date.now(), places };
  return places;
}

/** Days kept for the benchmarks when back-filling. */
const TIMELINE_BACKFILL_DAYS = 30;

/** Nightly: yesterday's timelines, plus any missing day of the last 30 (first run back-fills). */
exports.buildTimelines = onSchedule(
  { schedule: '30 0 * * *', timeZone: 'Asia/Riyadh', timeoutSeconds: 540, memory: '512MiB', maxInstances: 1 },
  async () => {
    const db = admin.firestore();
    const { hours, sites } = await timelineContext();
    const users = (await db.collection('users').where('role', 'in', ['sales_exec', 'kam', 'driver']).get()).docs
      .filter((d) => d.get('active') === true);
    const people = users.map((d) => d.id);
    const drivers = new Set(users.filter((d) => d.get('role') === 'driver').map((d) => d.id));
    const places = drivers.size ? await clientPlaces() : null;
    const today = saudiDay(Date.now());
    const days = [];
    for (let k = 1; k <= TIMELINE_BACKFILL_DAYS; k++) {
      days.push(saudiDay(Date.parse(`${today}T12:00:00Z`) - k * 86400000));
    }
    const refs = people.flatMap((uid) => days.map((day) => db.doc(`day_timelines/${uid}_${day}`)));
    const existing = new Map((await db.getAll(...refs)).map((s) => [s.id, s]));
    let built = 0;
    for (const uid of people) {
      for (const day of days) {
        const old = existing.get(`${uid}_${day}`);
        if (old?.exists && old.get('final') === true) continue;
        await saveTimeline(uid, day, hours, sites, drivers.has(uid) ? places : null);
        if (++built >= 400) return; // the rest tomorrow
      }
    }
  },
);

/** Route history: (re)builds one day now (today's is rebuilt as the day goes on). */
exports.buildTimeline = onCall({ timeoutSeconds: 60, maxInstances: 3 }, async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const { uid, day } = req.data || {};
  if (typeof uid !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(day || '')) throw new HttpsError('invalid-argument', 'uid and day');
  const db = admin.firestore();
  const me = await db.doc(`users/${req.auth.uid}`).get();
  if (!me.exists || me.get('active') !== true) throw new HttpsError('permission-denied', 'Active users only');
  const target = uid === req.auth.uid ? me : await db.doc(`users/${uid}`).get();
  if (uid !== req.auth.uid && !hasRole(me, 'sales_manager', 'gm', 'hr')) {
    if (!(await followsOrViews(me, req.auth.uid, target))) throw new HttpsError('permission-denied', 'Not your team');
  }
  const { hours, sites } = await timelineContext();
  const places = target.exists && target.get('role') === 'driver' ? await clientPlaces() : null;
  const doc = await saveTimeline(uid, day, hours, sites, places);
  return { built: doc !== null };
});

/**
 * Deletes a user for good (user request 2026-10-21; only the accounts in
 * USER_DELETERS and, since 2026-11-16 (user), the GM — `mayManageAccounts`):
 * the login account (so the email can be used again), `users/{uid}` with its
 * push tokens, the RTDB role, live location, presence, tracking phone,
 * tracking schedule, route history and tracking log. Their clients become
 * unassigned and their team loses its KAM; visits, plans, attendance and
 * leave stay as history. Nobody deletes themselves.
 */
/** Accounts that may delete users and set passwords, besides the GM (user decisions 2026-10-23 / 2026-11-16); `userDeleterEmails` in app_user.dart. */
const USER_DELETERS = ['wissam.b@woodpanelsco.com'];
/** Delete users / set passwords: those accounts or a GM (2026-11-16) = `mayManageAccounts` in app_user.dart. */
function mayManageAccounts(caller, token) {
  const email = String(token?.email || '').toLowerCase();
  return caller?.active === true && (USER_DELETERS.includes(email) || hasRole(caller, 'gm'));
}

exports.deleteUser = onCall({ timeoutSeconds: 120, maxInstances: 2 }, async (req) => {
  const callerId = req.auth?.uid;
  if (!callerId) throw new HttpsError('unauthenticated', 'Sign in first.');
  const db = admin.firestore();
  const caller = (await db.doc(`users/${callerId}`).get()).data();
  // The signed-in account's own email (from Auth, not the profile, which admins can edit).
  if (!mayManageAccounts(caller, req.auth.token)) {
    throw new HttpsError('permission-denied', 'You are not allowed to delete users.');
  }
  const uid = req.data?.uid;
  if (typeof uid !== 'string' || uid === '' || uid.includes('/')) throw new HttpsError('invalid-argument', 'uid missing.');
  if (uid === callerId) throw new HttpsError('invalid-argument', 'You cannot delete your own account.');
  const userRef = db.doc(`users/${uid}`);
  const target = (await userRef.get()).data();

  const [clients, team, devices] = await Promise.all([
    db.collection('clients').where('assignedTo', '==', uid).get(),
    db.collection('users').where('kamId', '==', uid).get(),
    userRef.collection('devices').get(),
  ]);
  const writes = [
    ...clients.docs.map((d) => (b) => b.update(d.ref, { assignedTo: null, updatedAt: admin.firestore.FieldValue.serverTimestamp() })),
    ...team.docs.map((d) => (b) => b.update(d.ref, {
      kamId: null, changedBy: callerId, changedAt: admin.firestore.FieldValue.serverTimestamp(),
    })),
    ...devices.docs.map((d) => (b) => b.delete(d.ref)),
  ];
  for (let i = 0; i < writes.length; i += 400) {
    const batch = db.batch();
    writes.slice(i, i + 400).forEach((w) => w(batch));
    await batch.commit();
  }
  await userRef.delete();
  await logUserEvent({ action: 'deleted', targetId: uid, targetName: target?.name || '', actorId: callerId, changes: [] });
  await admin.database().ref().update(Object.fromEntries([
    'roles', 'live_locations', 'presence', 'tracking_device', 'settings/trackingSchedules', 'location_history',
    'route_snapped', 'tracking_events', 'tracking_alerts', 'attendance_reminders', 'attendance_at_site', 'device_status', 'overtime_tracking',
  ].map((path) => [`${path}/${uid}`, null])));
  try {
    await admin.auth().deleteUser(uid);
  } catch (e) {
    if (e.code !== 'auth/user-not-found') throw e;
  }
  return { clients: clients.size };
});

/**
 * Sets another user's password (2026-10-23), mainly for username accounts:
 * their email is a hidden `<username>@staff.wpc-crm-a9247.web.app` with no
 * mailbox, so no reset email reaches them. Since 2026-11-16 (user) only the
 * GM and the USER_DELETERS accounts (`mayManageAccounts`), for anyone
 * (before: also SM, logistics / factory manager and HR for their roles).
 * Never oneself (Profile page does that with the current password).
 */
exports.setUserPassword = onCall({ maxInstances: 2 }, async (req) => {
  const callerId = req.auth?.uid;
  if (!callerId) throw new HttpsError('unauthenticated', 'Sign in first.');
  const db = admin.firestore();
  const caller = (await db.doc(`users/${callerId}`).get()).data();
  const uid = req.data?.uid;
  const password = req.data?.password;
  if (typeof uid !== 'string' || uid === '' || uid.includes('/')) throw new HttpsError('invalid-argument', 'uid missing.');
  if (typeof password !== 'string' || password.length < 6) throw new HttpsError('invalid-argument', 'At least 6 characters.');
  if (uid === callerId) throw new HttpsError('invalid-argument', 'Change your own password on the Profile page.');
  const target = (await db.doc(`users/${uid}`).get()).data();
  if (!mayManageAccounts(caller, req.auth.token)) throw new HttpsError('permission-denied', 'You cannot change this user\'s password.');
  await admin.auth().updateUser(uid, { password });
  await logUserEvent({ action: 'passwordSet', targetId: uid, targetName: target?.name || '', actorId: callerId, changes: [] });
  return { ok: true };
});

/**
 * A visit or call ticks the visitor's open plan items for that client on
 * that day (Saudi date), whichever screen it was saved from (user rule
 * 2026-10-21). The app ticks them itself right after saving; this is the
 * safety net for when that step never ran (3 items stayed open
 * 2026-10-18…20: lost signal or the app closed right after saving) and for
 * older app builds.
 */
exports.tickPlanOnVisit = onDocumentCreated({ document: 'visits/{id}', maxInstances: 5 }, async (event) => {
  const v = event.data?.data();
  if (!v?.clientId || !v.salesExecId) return;
  const at = v.checkedInAt?.toMillis ? v.checkedInAt.toMillis() : Date.now();
  const open = await admin.firestore().collection('tasks')
    .where('ownerId', '==', v.salesExecId)
    .where('date', '==', saudiDay(at))
    .where('clientId', '==', v.clientId)
    .where('done', '==', false)
    .get();
  await Promise.all(open.docs.map((d) => d.ref.update({
    done: true, doneAt: admin.firestore.Timestamp.fromMillis(at), visitId: event.params.id,
  })));
});

/**
 * The other way round: a client put on someone's plan for a day they
 * already visited or called that client is ticked at once.
 */
exports.tickPlanOnPlanned = onDocumentCreated({ document: 'tasks/{id}', maxInstances: 5 }, async (event) => {
  const t = event.data?.data();
  if (!t?.clientId || !t.ownerId || t.done === true || !/^\d{4}-\d{2}-\d{2}$/.test(t.date || '')) return;
  const visits = await admin.firestore().collection('visits')
    .where('clientId', '==', t.clientId)
    .where('salesExecId', '==', t.ownerId)
    .where('month', '==', t.date.slice(0, 7))
    .get();
  const done = visits.docs.find((d) => d.get('checkedInAt')?.toMillis && saudiDay(d.get('checkedInAt').toMillis()) === t.date);
  if (!done) return;
  await event.data.ref.update({ done: true, doneAt: done.get('checkedInAt'), visitId: done.id });
});

// --- Vehicles (2026-10-24) ------------------------------------------------
// Kilometres per driver per day from their GPS points, for the vehicles'
// odometer estimate: Firestore `driver_km/{uid}_{day}` {uid, day, km, points,
// final}. Renewal reminders for registration / insurance / inspection.
const { dayDistances, renewalAlerts, lastReading, vehicleEstimate, oilAlerts, DUE_SOON_DAYS, OIL_DUE_SOON_KM } = require('./vehicles');

/** Days back that location history still has (cleanRouteHistory keeps 90). */
const DRIVER_KM_DAYS = 89;

/** Days built by an older rule are built again (2 = walking left out, 2026-10-31). */
const DRIVER_KM_VERSION = 2;

async function saveDriverKm(uid, day, today) {
  const history = await admin.database().ref(`location_history/${uid}/${day}`).get();
  const points = mainTrack(Object.values(history.val() || {})
    .filter((p) => typeof p?.lat === 'number' && typeof p?.lng === 'number' && typeof p?.t === 'number')
    .filter((p) => (p.accuracy || 0) <= ROUTE_MAX_ACCURACY)
    .sort((a, b) => a.t - b.t));
  const spikes = spikeTimes(points);
  const { km, walkKm } = dayDistances(points.filter((p) => !spikes.has(p.t)));
  const doc = { uid, day, km, walkKm, points: points.length, final: day < today, v: DRIVER_KM_VERSION, builtAt: Date.now() };
  await admin.firestore().doc(`driver_km/${uid}_${day}`).set(doc);
  return doc;
}

/** Builds the missing or unfinished days of [uids] from [from] to today; at most [limit]. */
async function fillDriverKm(uids, from, limit) {
  const db = admin.firestore();
  const today = saudiDay(Date.now());
  const oldest = saudiDay(Date.parse(`${today}T12:00:00Z`) - DRIVER_KM_DAYS * 86400000);
  const start = from && from > oldest ? from : oldest;
  const days = [];
  for (let ms = Date.parse(`${start}T12:00:00Z`); saudiDay(ms) <= today; ms += 86400000) days.push(saudiDay(ms));
  if (!uids.length || !days.length) return 0;
  const refs = uids.flatMap((uid) => days.map((day) => db.doc(`driver_km/${uid}_${day}`)));
  const done = new Set();
  for (let i = 0; i < refs.length; i += 300) {
    for (const s of await db.getAll(...refs.slice(i, i + 300))) if (s.exists && s.get('final') === true && s.get('v') === DRIVER_KM_VERSION) done.add(s.id);
  }
  let built = 0;
  for (const uid of uids) {
    for (const day of days) {
      if (done.has(`${uid}_${day}`)) continue;
      await saveDriverKm(uid, day, today);
      if (++built >= limit) return built;
    }
  }
  return built;
}

/** The drivers whose km are needed: active drivers and anyone on a vehicle. */
async function vehicleDrivers() {
  const db = admin.firestore();
  const [drivers, vehicles] = await Promise.all([
    db.collection('users').where('role', '==', 'driver').where('active', '==', true).get(),
    db.collection('vehicles').get(),
  ]);
  const uids = new Set(drivers.docs.map((d) => d.id));
  for (const v of vehicles.docs) for (const uid of v.get('driverIds') || []) uids.add(uid);
  return [...uids];
}

/** Nightly: yesterday's km, plus any day still missing (the first run back-fills 89 days). */
exports.driverKm = onSchedule(
  { schedule: '45 0 * * *', timeZone: 'Asia/Riyadh', timeoutSeconds: 540, memory: '512MiB', maxInstances: 1 },
  async () => {
    await fillDriverKm(await vehicleDrivers(), null, 1500);
  },
);

/** Vehicles page: today's km and missing days of these drivers, now. SM / GM / logistics manager / HR. */
exports.refreshDriverKm = onCall({ timeoutSeconds: 120, maxInstances: 3 }, async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const me = await admin.firestore().doc(`users/${req.auth.uid}`).get();
  if (me.get('active') !== true || !hasRole(me, 'sales_manager', 'gm', 'logistics_manager', 'hr')) {
    throw new HttpsError('permission-denied', 'Not allowed');
  }
  const { uids, from } = req.data || {};
  if (!Array.isArray(uids) || uids.length > 30 || uids.some((u) => typeof u !== 'string' || !u || u.includes('/'))) {
    throw new HttpsError('invalid-argument', 'uids');
  }
  const day = /^\d{4}-\d{2}-\d{2}$/.test(from || '') ? from : null;
  return { built: await fillDriverKm(uids, day, 300) };
});

/**
 * Every morning: reminds the GMs, sales managers and logistics managers
 * (user decisions 2026-10-24) once when a vehicle's registration, insurance, periodic
 * inspection or operating card is App settings `vehicleRenewalDays` (default 14) days from expiring (`vehicleRenewalDue`; count = days
 * left, date = the expiry). It stays on their Home until a new date is
 * entered. Sent keys are kept in `vehicles.renewalNotified`. Oil changes
 * (2026-10-26): `vehicleOilDue` once when the estimate is App settings
 * `oilDueSoonKm` (500) from the next change and once when it's reached
 * (count = km left, note = the km it's due at).
 */
exports.vehicleRenewals = onSchedule(
  { schedule: '0 8 * * *', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    const db = admin.firestore();
    const today = saudiDay(Date.now());
    const [vehicles, managers, dueSoonDays, oilSoonKm] = await Promise.all([
      db.collection('vehicles').get(),
      activeWithRoles(['logistics_manager', 'sales_manager', 'gm']),
      appSetting('vehicleRenewalDays', DUE_SOON_DAYS, 1, 90),
      appSetting('oilDueSoonKm', OIL_DUE_SOON_KM, 100, 5000),
    ]);
    if (managers.length === 0) return;
    // Oil changes (2026-10-26): odometer estimate from the drivers' GPS km
    // (yesterday's were built at 00:45), one driver_km range read for all.
    const oilCars = vehicles.docs.filter((v) => v.get('oilIntervalKm') > 0 && (v.get('oilLog') || []).length && lastReading(v.data()));
    const since = oilCars.map((v) => lastReading(v.data()).day).sort()[0];
    const kmDocs = since
      ? (await db.collection('driver_km').where('day', '>', since).get()).docs.map((d) => d.data())
      : [];
    for (const v of vehicles.docs) {
      const notified = v.get('renewalNotified') || [];
      const alerts = renewalAlerts(v.data(), today, notified, dueSoonDays);
      const oil = oilCars.includes(v) ? oilAlerts(v.data(), vehicleEstimate(v.data(), kmDocs), notified, oilSoonKm) : [];
      if (!alerts.length && !oil.length) continue;
      const batch = db.batch();
      for (const a of oil) {
        for (const m of managers) {
          batch.set(db.collection('notifications').doc(), {
            toId: m.id, fromId: m.id, ownerId: '', type: 'vehicleOilDue', date: today,
            count: a.kmLeft, note: String(a.nextKm), ref: v.id, vehicleName: v.get('plate') || '',
            read: false, createdAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }
      }
      for (const a of alerts) {
        for (const m of managers) {
          batch.set(db.collection('notifications').doc(), {
            toId: m.id, fromId: m.id, ownerId: '', type: 'vehicleRenewalDue', issue: a.item,
            date: a.expiry, count: a.days, ref: v.id, vehicleName: v.get('plate') || '',
            read: false, createdAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }
      }
      batch.update(v.ref, { renewalNotified: admin.firestore.FieldValue.arrayUnion(...[...alerts, ...oil].map((a) => a.key)) });
      await batch.commit();
    }
  },
);

// --- Company documents (2026-11-01) ---------------------------------------
const { expiryAlerts, docExpiryAlerts, keptNotified, DOC_DUE_SOON_DAYS, EXPIRING_SECTIONS } = require('./companyDocs');

/**
 * Every morning: reminds HR, the sales managers and the GMs when a service
 * that expires (health insurance, Moqeem …) or a subscription is App
 * settings `docRenewalDays` (default 30) days from its expiry, again 15 days
 * before, and every day once it has expired until it's renewed
 * (`companyDocExpiry`; count = days left, date = the expiry, note = the
 * item's name with the employee's). Same for employees' Iqamas / national
 * IDs in `employee_records` (`idExpiry`; ref = the person, issue = id type,
 * note = their name; active people only) — user decisions 2026-11-03. They
 * stay on their Home until renewed. Sent keys are kept in `expiryNotified`
 * (documents) / `idNotified` (records).
 */
exports.companyDocReminders = onSchedule(
  { schedule: '0 8 * * *', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    const db = admin.firestore();
    const today = saudiDay(Date.now());
    const [docs, records, people, dueSoonDays] = await Promise.all([
      db.collection('company_docs').where('section', 'in', EXPIRING_SECTIONS).get(),
      db.collection('employee_records').get(),
      db.collection('users').where('active', '==', true).get(),
      appSetting('docRenewalDays', DOC_DUE_SOON_DAYS, 1, 120),
    ]);
    const recipients = people.docs.filter((u) => hasRole(u, 'hr', 'sales_manager', 'gm'));
    if (!recipients.length) return;
    const names = Object.fromEntries(people.docs.map((u) => [u.id, u.get('name') || '']));
    const notify = (batch, fields) => {
      for (const m of recipients) {
        batch.set(db.collection('notifications').doc(), {
          toId: m.id, fromId: m.id, ownerId: '', read: false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(), ...fields,
        });
      }
    };
    for (const d of docs.docs) {
      const notified = d.get('expiryNotified') || [];
      const alerts = docExpiryAlerts(d.data(), today, notified, dueSoonDays);
      if (!alerts.length) continue;
      const person = names[d.get('personId')] || '';
      const label = person ? `${d.get('name') || ''} – ${person}` : d.get('name') || '';
      const batch = db.batch();
      for (const a of alerts) notify(batch, { type: 'companyDocExpiry', date: a.expiry, count: a.days, ref: d.id, note: label });
      batch.update(d.ref, { expiryNotified: [...keptNotified(notified, today), ...alerts.map((a) => a.key)] });
      await batch.commit();
    }
    for (const r of records.docs) {
      if (!(r.id in names)) continue; // inactive or deleted
      const notified = r.get('idNotified') || [];
      const alerts = expiryAlerts(r.get('idExpiry'), today, notified, dueSoonDays);
      if (!alerts.length) continue;
      const batch = db.batch();
      for (const a of alerts) {
        notify(batch, { type: 'idExpiry', date: a.expiry, count: a.days, ref: r.id, issue: r.get('idType') || 'iqama', note: names[r.id] });
      }
      batch.update(r.ref, { idNotified: [...keptNotified(notified, today), ...alerts.map((a) => a.key)] });
      await batch.commit();
    }
  },
);

// --- Leave years (2026-10-24) ---------------------------------------------
const { leaveYearOf, leaveYearRange, closeYear, DEFAULT_TYPES: DEFAULT_LEAVE_TYPES, ANNUAL } = require('./leaveYears');

/** Only years ending from the day this was built are closed (no made-up history before it). */
const LEAVE_CLOSE_FROM = '2026-10-24';

/** Days after a year ends during which it is worked out again (late approvals). */
const LEAVE_RECLOSE_DAYS = 30;

/**
 * Every night: for each active person whose leave year ended in the last
 * 30 days, saves its numbers in `leave_history/{uid}_{year}` (days taken per
 * type) and moves the annual leave left into the new year's
 * `leave_balances/{uid}_{year+1}.carried.annual` — overdrawn days always,
 * days left only with `settings/leavePolicy.annualCarryOver`. Re-done each
 * night of those 30 days so requests approved late still count.
 */
exports.closeLeaveYears = onSchedule(
  { schedule: '15 1 * * *', timeZone: 'Asia/Riyadh', timeoutSeconds: 300, maxInstances: 1 },
  async () => {
    const db = admin.firestore();
    const today = saudiDay(Date.now());
    const [usersSnap, typesSnap, policySnap] = await Promise.all([
      db.collection('users').where('active', '==', true).get(),
      db.doc('settings/leaveTypes').get(),
      db.doc('settings/leavePolicy').get(),
    ]);
    const types = Array.isArray(typesSnap.get('types')) ? typesSnap.get('types') : DEFAULT_LEAVE_TYPES;
    const carryOver = policySnap.get('annualCarryOver') === true;
    const due = [];
    for (const u of usersSnap.docs) {
      if (!u.get('role')) continue;
      const joining = u.get('joiningDate') || null;
      const year = leaveYearOf(joining, today) - 1;
      const { from, to } = leaveYearRange(joining, year);
      const daysSince = (Date.parse(`${today}T00:00:00Z`) - Date.parse(`${to}T00:00:00Z`)) / 86400000;
      if (to < LEAVE_CLOSE_FROM || daysSince > LEAVE_RECLOSE_DAYS) continue;
      if (joining && from < joining) continue; // not employed yet then
      due.push({ uid: u.id, joining, year });
    }
    if (!due.length) return;
    const balances = await db.getAll(...due.map((d) => db.doc(`leave_balances/${d.uid}_${d.year}`)));
    for (const [i, d] of due.entries()) {
      const requests = (await db.collection('leave_requests').where('uid', '==', d.uid).get()).docs
        .map((r) => r.data())
        .filter((r) => r.isLeave !== false);
      const r = closeYear({ types, balance: balances[i].data() || {}, requests, joining: d.joining, year: d.year, carryOver });
      const batch = db.batch();
      batch.set(db.doc(`leave_history/${d.uid}_${d.year}`), {
        uid: d.uid, year: d.year, joiningDate: d.joining, ...r, carryOver,
        builtAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      batch.set(db.doc(`leave_balances/${d.uid}_${d.year + 1}`), {
        uid: d.uid, year: d.year + 1, carried: { [ANNUAL]: r.carriedOut },
      }, { merge: true });
      await batch.commit();
    }
  },
);

const { userLogEntry } = require('./userLog');

/** Adds a `user_log` entry; the actor's name is kept for deleted accounts. */
async function logUserEvent({ action, targetId, targetName, actorId, stamped = true, changes }) {
  const db = admin.firestore();
  const actorName = actorId ? (await db.doc(`users/${actorId}`).get()).get('name') || '' : '';
  await db.collection('user_log').add({
    at: admin.firestore.FieldValue.serverTimestamp(),
    action, targetId, targetName, actorId: actorId || null, actorName, stamped, changes,
  });
}

/**
 * Who adds users and what changes (2026-11-08, user request): one
 * `user_log` entry per `users/{uid}` write (logic `userLog.js`, node tested).
 * Read by GM / SM / HR (App: Users → History). Deletes and password changes
 * are logged by deleteUser / setUserPassword.
 */
exports.userChanged = onDocumentWritten({ document: 'users/{uid}', maxInstances: 5 }, async (event) => {
  const before = event.data?.before?.exists ? event.data.before.data() : null;
  const after = event.data?.after?.exists ? event.data.after.data() : null;
  const e = userLogEntry(before, after, event.params.uid);
  if (!e) return;
  await logUserEvent({ ...e, targetId: event.params.uid, targetName: after?.name || before?.name || '' });
});

// ---------------------------------------------------------------------------
// Team follow-ups (user request 2026-11-11, logic teamAlerts.js): the people
// an employee reports to must act on a late arrival, break request, request
// to leave early or absence report; not handled within `alertEscalateMin`
// (App setting, 30) → the people above them are told, up to the top.

const teamAlerts = require('./teamAlerts');

const alertDelayMin = () => appSetting('alertEscalateMin', 30, 5, 240);

/** Who is told when [person] is late: direct managers + their warehouse supervisor. */
function lateManagers(person, uid, users) {
  const ids = new Set(directManagers(person, uid, users));
  const sup = users.find((u) => u.id === person.supervisorId && u.active === true && u.id !== uid);
  if (sup) ids.add(sup.id);
  return [...ids];
}

/** Firestore form of the ms numbers in an alert (nextAt, steps[].at). */
function alertForStore(a) {
  const out = { ...a };
  if (typeof a.nextAt === 'number') out.nextAt = admin.firestore.Timestamp.fromMillis(a.nextAt);
  if (a.nextAt === null) out.nextAt = admin.firestore.FieldValue.delete();
  if (Array.isArray(a.steps)) {
    out.steps = a.steps.map((s) => (typeof s.at === 'number' ? { ...s, at: admin.firestore.Timestamp.fromMillis(s.at) } : s));
  }
  if (typeof a.createdAt === 'number') out.createdAt = admin.firestore.Timestamp.fromMillis(a.createdAt);
  return out;
}

/**
 * Opens the follow-up for one event (never twice: fixed id). With [notify]
 * the told people get a `teamAlert` (late: nothing else tells them; the
 * other kinds already sent their own request notice).
 */
async function openTeamAlert(spec, { notify = false } = {}) {
  const db = admin.firestore();
  const now = Date.now();
  const a = teamAlerts.newAlert(spec, now, await alertDelayMin());
  if (a.toIds.length === 0) return;
  const ref = db.doc(`team_alerts/${teamAlerts.alertId(spec.kind, spec.ref)}`);
  try {
    await ref.create(alertForStore(a));
  } catch (e) {
    if (e.code === 6 || /already exists/i.test(String(e.message))) return;
    throw e;
  }
  if (!notify) return;
  const batch = db.batch();
  for (const toId of a.toIds) {
    batch.set(db.collection('notifications').doc(), {
      toId, fromId: a.uid, ownerId: a.uid, type: 'teamAlert', issue: a.kind, date: a.date, count: 0,
      time: a.time || '', note: a.note || '', ref: ref.id, read: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
}

/** Closes an open follow-up with [action] (a decision on the request). */
async function closeTeamAlert(id, action) {
  const ref = admin.firestore().doc(`team_alerts/${id}`);
  await admin.firestore().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || snap.get('status') !== 'open') return;
    tx.update(ref, {
      status: 'done', nextAt: admin.firestore.FieldValue.delete(),
      action: { ...action, at: admin.firestore.FieldValue.serverTimestamp() },
    });
  });
}

// ---------------------------------------------------------------------------
// Poke (2026-12-20, logic poke.js): a manager's loud nudge to someone late.
// Rate limit + history in `pokes/{uid}_{saudiDay}` (functions only). The
// employee answers "I'm on my way" → `pokeReply` to everyone who poked.
const poke = require('./poke');

exports.pokeEmployee = onCall({ maxInstances: 5 }, async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const db = admin.firestore();
  const callerId = req.auth.uid;
  const targetId = String(req.data?.uid || '');
  const alertId = String(req.data?.alertId || '');
  const [usersSnap, alertSnap, attSnap] = await Promise.all([
    db.collection('users').get(),
    alertId ? db.doc(`team_alerts/${alertId}`).get() : null,
    db.doc(`attendance/${targetId}_${saudiDay(Date.now())}`).get(),
  ]);
  const users = usersSnap.docs.map((d) => ({ id: d.id, ...d.data() }));
  const caller = users.find((u) => u.id === callerId);
  const target = users.find((u) => u.id === targetId);
  if (!caller || caller.active !== true) throw new HttpsError('permission-denied', 'Your account is not active');
  if (!target || target.active !== true) throw new HttpsError('not-found', 'Person not found');
  const managerIds = [...new Set([
    ...directManagers(target, targetId, users), ...departmentHeads(target, targetId, users),
    ...(target.supervisorId ? [target.supervisorId] : []),
  ])];
  const alert = alertSnap?.exists ? alertSnap.data() : null;
  if (!poke.mayPoke({ callerId, callerRoles: rolesOf(caller), targetId, managerIds, alert })) {
    throw new HttpsError('permission-denied', 'You can poke only the people you manage');
  }
  // 2026-12-21 (user): SM / GM poke anyone, checked in or not. Someone
  // already checked in (or without attendance) gets "… is asking for you".
  const issue = poke.pokeIssue({ target, attendance: attSnap.exists ? attSnap.data() : null, alert });
  const delayMin = alert?.status === 'open' ? await alertDelayMin() : 0;
  const now = Date.now();
  const date = saudiDay(now);
  const ref = db.doc(`pokes/${targetId}_${date}`);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const wait = poke.pokeWait(snap.get('lastAt')?.toMillis?.() ?? null, now);
    if (wait > 0) {
      throw new HttpsError('resource-exhausted', 'wait', { waitSec: Math.ceil(wait / 1000) });
    }
    const at = admin.firestore.Timestamp.fromMillis(now);
    tx.set(ref, {
      uid: targetId, date, lastAt: at, lastById: callerId,
      pokes: admin.firestore.FieldValue.arrayUnion({ byId: callerId, at: now, alertId: alertId || null }),
    }, { merge: true });
    tx.set(db.collection('notifications').doc(), {
      toId: targetId, fromId: callerId, ownerId: targetId, type: 'poke', date, count: 0, issue,
      ref: alertId || '', read: false, createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    if (alert && alert.status === 'open') {
      // A poke is an action: the people above wait another round before being told.
      tx.update(alertSnap.ref, {
        pokes: admin.firestore.FieldValue.arrayUnion({ byId: callerId, at: at }),
        nextAt: admin.firestore.Timestamp.fromMillis(now + delayMin * 60 * 1000),
      });
    }
  });
  return { ok: true };
});

/** The poked employee: "I'm on my way" to everyone who poked them today. */
exports.pokeReply = onCall({ maxInstances: 5 }, async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const db = admin.firestore();
  const uid = req.auth.uid;
  const date = saudiDay(Date.now());
  const ref = db.doc(`pokes/${uid}_${date}`);
  const snap = await ref.get();
  if (!snap.exists) throw new HttpsError('not-found', 'Nobody poked you today');
  const pokers = poke.pokersOf(snap.get('pokes'));
  const alertOf = new Map((snap.get('pokes') || []).filter((p) => p.alertId).map((p) => [p.byId, p.alertId]));
  const batch = db.batch();
  for (const toId of pokers) {
    batch.set(db.collection('notifications').doc(), {
      toId, fromId: uid, ownerId: uid, type: 'pokeReply', date, count: 0, ref: alertOf.get(toId) || '',
      read: false, createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
  batch.set(ref, { repliedAt: admin.firestore.Timestamp.now() }, { merge: true });
  // The poke notices are answered: mark them read.
  const notes = await db.collection('notifications').where('toId', '==', uid).where('type', '==', 'poke').get();
  for (const d of notes.docs) if (d.get('date') === date && d.get('read') !== true) batch.update(d.ref, { read: true, replied: true });
  await batch.commit();
  return { told: pokers.length };
});

/** Break / leaving-early request written: opens its follow-up when sent, closes it when decided or taken back. */
async function followRequest(kind, event, specOf) {
  const before = event.data?.before?.exists ? event.data.before.data() : null;
  const after = event.data?.after?.exists ? event.data.after.data() : null;
  if (!before && after?.status === 'pending' && after.uid && after.date) {
    await openTeamAlert({ kind, uid: after.uid, date: after.date, ref: event.params.id, ...specOf(after) });
    return;
  }
  const action = teamAlerts.autoAction(kind, before, after);
  if (action) await closeTeamAlert(teamAlerts.alertId(kind, event.params.id), action);
}

exports.earlyCheckoutWritten = onDocumentWritten('checkout_requests/{id}', (event) =>
  followRequest('earlyCheckout', event, (r) => ({ toIds: r.approverIds || [], note: r.reason })));

/** Absence decided by a manager / HR, or taken back: its follow-up is closed. */
exports.absenceWritten = onDocumentWritten('absences/{id}', async (event) => {
  const before = event.data?.before?.exists ? event.data.before.data() : null;
  const after = event.data?.after?.exists ? event.data.after.data() : null;
  const action = teamAlerts.autoAction('absence', before, after);
  if (action) await closeTeamAlert(teamAlerts.alertId('absence', event.params.id), action);
});

/**
 * Every 5 minutes: follow-ups nobody acted on within the delay go one
 * level up (the managers of the people told now get a `teamAlert`, count =
 * minutes since the first notice, fromId = one who was told before). At
 * the top, or after the alert's day, they stay open without more notices.
 */
exports.escalateTeamAlerts = onSchedule(
  { schedule: 'every 5 minutes', timeZone: 'Asia/Riyadh', maxInstances: 1 },
  async () => {
    const db = admin.firestore();
    const now = Date.now();
    const today = saudiDay(now);
    const due = (await db.collection('team_alerts').where('nextAt', '<=', admin.firestore.Timestamp.fromMillis(now)).get()).docs;
    if (due.length === 0) return;
    const users = (await db.collection('users').where('active', '==', true).get()).docs
      .map((d) => ({ id: d.id, ...d.data() }));
    const delay = await alertDelayMin();
    for (const doc of due) {
      const a = { ...doc.data(), nextAt: doc.get('nextAt')?.toMillis?.() ?? null };
      const step = teamAlerts.escalationStep(a, now, today);
      if (step === 'wait') {
        if (a.status !== 'open') await doc.ref.update({ nextAt: admin.firestore.FieldValue.delete() });
        continue;
      }
      if (step === 'stop') {
        await doc.ref.update({ nextAt: admin.firestore.FieldValue.delete(), dayOver: true });
        continue;
      }
      // Late but checked in meanwhile: closed, not escalated (2026-11-11).
      if (a.kind === 'late' && teamAlerts.checkedIn((await db.doc(`attendance/${a.ref}`).get()).data())) {
        await closeTeamAlert(doc.id, teamAlerts.checkedInAction());
        continue;
      }
      const targets = teamAlerts.escalationTargets(a, users, directManagers);
      const change = teamAlerts.escalated(a, targets, now, delay);
      // Only if still open (someone may have acted meanwhile).
      const sent = await db.runTransaction(async (tx) => {
        const fresh = await tx.get(doc.ref);
        if (fresh.get('status') !== 'open') return false;
        tx.update(doc.ref, alertForStore(change));
        return true;
      });
      if (!sent || targets.length === 0) continue;
      const created = doc.get('createdAt')?.toMillis?.() ?? now;
      const batch = db.batch();
      for (const toId of targets) {
        batch.set(db.collection('notifications').doc(), {
          toId, fromId: (a.toIds || [])[0] || a.uid, ownerId: a.uid, type: 'teamAlert', issue: a.kind,
          date: a.date || '', count: Math.max(1, Math.round((now - created) / 60000)),
          time: a.time || '', note: a.note || '', ref: doc.id, read: false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
  },
);


// ---------------------------------------------------------------------------
// Odoo (2026-12-13, READ-ONLY): match Odoo contacts to CRM clients by
// Name → VAT → CR → phone (functions/odooMatch.js) and show the counts on the
// developer-only /odoo page. Nothing is written to Odoo or to clients yet.
const { defineSecret } = require('firebase-functions/params');
const { odooClient, ODOO_URL, IGNORED_COMPANY_IDS, ALLOWED_COMPANY_IDS } = require('./odoo');
const { matchReport, PARTNER_FIELDS } = require('./odooMatch');

const ODOO_LOGIN = defineSecret('ODOO_LOGIN');
const ODOO_API_KEY = defineSecret('ODOO_API_KEY');
// Same list as `isDeveloper` in app_user.dart / firestore.rules.
const ODOO_VIEWERS = ['wissam.b@woodpanelsco.com'];

/**
 * Who sees Odoo / ERP / WhatsApp while they're closed to everyone else: the
 * developer account (ODOO_VIEWERS) and, since 2026-12-21 (user: "the same
 * option and visible classes for GM as SM"), every active GM (main or extra
 * role). Same as `seesOdoo` in app_user.dart and `odooViewer()` in the rules.
 */
function odooViewerDoc(me, email) {
  if (!me || !me.exists || me.get('active') !== true) return false;
  const e = String(email || me.get('email') || '').toLowerCase();
  if (ODOO_VIEWERS.includes(e)) return true;
  return [me.get('role'), ...(me.get('extraRoles') || [])].includes('gm');
}

/**
 * ERP / Odoo for everyone (2026-12-20, user: "I don't want the Odoo part to be
 * available for anyone except my account for now"). While false, only
 * ODOO_VIEWERS reach any ERP callable or Odoo command, whatever erpAccess
 * says. Keep in step with `erpForEveryone` in lib/core/erp_access.dart.
 */
const ERP_FOR_EVERYONE = false;
const ODOO_ROWS_PER_DOC = 400;

exports.odooMatchReport = onCall(
  { timeoutSeconds: 300, memory: '512MiB', maxInstances: 1, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
    const db = admin.firestore();
    const email = String(req.auth.token.email || '').toLowerCase();
    const me = await db.doc(`users/${req.auth.uid}`).get();
    if (!odooViewerDoc(me, email)) {
      throw new HttpsError('permission-denied', 'Not allowed');
    }
    const reportRef = db.doc('odoo_sync/matchReport');

    if (req.data?.refresh !== true) {
      const snap = await reportRef.get();
      if (!snap.exists) return null;
      const parts = await reportRef.collection('parts').get();
      const rows = { matched: [], several: [], unmatchedOdoo: [], unmatchedCrm: [] };
      for (const d of parts.docs.sort((a, b) => a.get('i') - b.get('i'))) {
        (rows[d.get('kind')] ||= []).push(...(d.get('rows') || []));
      }
      const s = snap.data();
      return { ...s, at: s.at?.toMillis?.() ?? null, linksSavedAt: s.linksSavedAt?.toMillis?.() ?? null, rows };
    }

    const odoo = odooClient({ login: ODOO_LOGIN.value().trim(), apiKey: ODOO_API_KEY.value().trim() });
    const partners = await odoo.searchReadAll('res.partner', [], PARTNER_FIELDS, { context: { active_test: false } });
    const clientsSnap = await db.collection('clients')
      .select('name', 'aliases', 'vat', 'companyId', 'phone', 'mobile', 'contacts', 'source', 'assignedTo', 'hidden')
      .get();
    const clients = clientsSnap.docs.map((d) => ({ id: d.id, ...d.data() }));
    const report = matchReport(partners, clients);

    const old = await reportRef.collection('parts').get();
    let batch = db.batch();
    let n = 0;
    const flush = async () => { if (n) { await batch.commit(); batch = db.batch(); n = 0; } };
    for (const d of old.docs) { batch.delete(d.ref); if (++n >= 400) await flush(); }
    await flush();
    let i = 0;
    for (const [kind, rows] of Object.entries(report.rows)) {
      for (let s = 0; s < rows.length || s === 0; s += ODOO_ROWS_PER_DOC) {
        batch.set(reportRef.collection('parts').doc(`${kind}_${s / ODOO_ROWS_PER_DOC}`),
          { kind, i: i++, rows: rows.slice(s, s + ODOO_ROWS_PER_DOC) });
        if (++n >= 20) await flush();
        if (!rows.length) break;
      }
    }
    await flush();
    const at = admin.firestore.Timestamp.now();
    await reportRef.set({ at, byId: req.auth.uid, odoo: report.odoo, crm: report.crm }, { merge: true });
    return { at: at.toMillis(), byId: req.auth.uid, odoo: report.odoo, crm: report.crm, rows: report.rows };
  },
);

// Odoo per client (2026-12-13, developer only for now): Odoo ids saved per
// CRM client in `odoo_links/{clientId}` {odooIds, names, via, differs, at},
// and each client's quotations, orders and statement read from Odoo ONLY when
// that client is opened (or changed in Odoo), kept in `odoo_clients/{clientId}`
// {partnerIds, summary, syncedAt, stale} + `parts/{kind}_{i}`. Only these
// functions read / write them (no client rules).
const { onRequest } = require('firebase-functions/v2/https');
const { randomBytes } = require('node:crypto');
const { readClientData, webhookPartnerIds } = require('./odooClientData');

const ODOO_CACHE_MS = 6 * 3600 * 1000; // older than this = read again when opened
const ODOO_CACHE_VERSION = 2; // bump when the saved shape changes (2: orders.hasPdf)
const ODOO_PART_BYTES = 400 * 1024;
const odooApi = () => odooClient({ login: ODOO_LOGIN.value().trim(), apiKey: ODOO_API_KEY.value().trim() });

async function requireOdooViewer(req) {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const email = String(req.auth.token.email || '').toLowerCase();
  const me = await admin.firestore().doc(`users/${req.auth.uid}`).get();
  if (!odooViewerDoc(me, email)) {
    throw new HttpsError('permission-denied', 'Not allowed');
  }
}

// ERP access (step 8, 2026-12-15): `users/{uid}.erpAccess` {products, sales,
// stock, accounting, purchasing: 'none' | 'own' | 'team' | 'all', costs},
// set on Settings → ERP access; the developer account (ODOO_VIEWERS) is 'all'.
// Same as erpLevel() in firestore.rules and ErpAccess in erp_access.dart.
async function erpCaller(req) {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const email = String(req.auth.token.email || '').toLowerCase();
  const me = await admin.firestore().doc(`users/${req.auth.uid}`).get();
  if (!me.exists || me.get('active') !== true) throw new HttpsError('permission-denied', 'Not allowed');
  const developer = odooViewerDoc(me, email);
  if (!developer && !ERP_FOR_EVERYONE) throw new HttpsError('permission-denied', 'Not allowed');
  const access = me.get('erpAccess') || {};
  return {
    uid: req.auth.uid,
    developer,
    admin: [me.get('role'), ...(me.get('extraRoles') || [])].some((r) => r === 'sales_manager' || r === 'gm'),
    level: (area) => (developer ? 'all' : ['own', 'team', 'all'].includes(access[area]) ? access[area] : 'none'),
  };
}

/** The caller's level in [area], or throws when it's none (or below [min]). */
async function requireErp(req, area, min = 'own') {
  const c = await erpCaller(req);
  const rank = { none: 0, own: 1, team: 2, all: 3 };
  if (rank[c.level(area)] < rank[min]) throw new HttpsError('permission-denied', 'Not allowed');
  return c;
}

/** Whether mirror doc [data] is within the caller's level in [area]. */
function erpSeesDoc(c, area, data) {
  const level = c.level(area);
  if (level === 'all') return true;
  if (!data) return false;
  if (level === 'team') return (data.teamIds || []).includes(c.uid);
  if (level === 'own') return (data.ownerIds || []).includes(c.uid);
  return false;
}

/** Saves {kind: rows[]} as size-limited docs under `ref/parts`, replacing the old ones. */
async function saveOdooParts(ref, kinds) {
  const db = admin.firestore();
  const old = await ref.collection('parts').get();
  const docs = [];
  for (const [kind, rows] of Object.entries(kinds)) {
    let chunk = [];
    let size = 0;
    const push = () => { docs.push({ kind, rows: chunk }); chunk = []; size = 0; };
    for (const row of rows) {
      const b = Buffer.byteLength(JSON.stringify(row));
      if (chunk.length && size + b > ODOO_PART_BYTES) push();
      chunk.push(row);
      size += b;
    }
    if (chunk.length || !rows.length) push();
  }
  const keep = new Set(docs.map((d, i) => `${d.kind}_${i}`));
  let batch = db.batch();
  let n = 0;
  const flush = async () => { if (n) { await batch.commit(); batch = db.batch(); n = 0; } };
  for (const [i, d] of docs.entries()) {
    batch.set(ref.collection('parts').doc(`${d.kind}_${i}`), { kind: d.kind, i, rows: d.rows });
    if (++n >= 4) await flush(); // ~400 KB each: stay far under the 10 MB batch limit
  }
  for (const d of old.docs) if (!keep.has(d.id)) { batch.delete(d.ref); if (++n >= 400) await flush(); }
  await flush();
}

async function loadOdooParts(ref) {
  const out = {};
  const parts = await ref.collection('parts').get();
  for (const d of parts.docs.sort((a, b) => a.get('i') - b.get('i'))) {
    (out[d.get('kind')] ||= []).push(...(d.get('rows') || []));
  }
  return out;
}

async function refreshOdooClient(odoo, clientId, partnerIds) {
  const ref = admin.firestore().doc(`odoo_clients/${clientId}`);
  const data = await readClientData(odoo, partnerIds, saudiDay(Date.now()));
  await saveOdooParts(ref, { orders: data.orders, ledger: data.ledger });
  const syncedAt = admin.firestore.Timestamp.now();
  await ref.set({
    partnerIds, summary: data.summary, syncedAt, stale: false, v: ODOO_CACHE_VERSION,
    orderCount: data.orders.length, ledgerCount: data.ledger.length,
  });
  return { ...data, syncedAt: syncedAt.toMillis() };
}

/** Saves the Odoo ids of the matched clients of the last match report. */
exports.odooSaveLinks = onCall({ timeoutSeconds: 300, memory: '512MiB', maxInstances: 1 }, async (req) => {
  await requireOdooViewer(req);
  const db = admin.firestore();
  const reportRef = db.doc('odoo_sync/matchReport');
  if (!(await reportRef.get()).exists) throw new HttpsError('failed-precondition', 'Run the match first');
  const matched = (await loadOdooParts(reportRef)).matched || [];
  const byClient = new Map();
  for (const r of matched) {
    if (!byClient.has(r.clientId)) byClient.set(r.clientId, []);
    byClient.get(r.clientId).push(r);
  }
  const at = admin.firestore.Timestamp.now();
  let batch = db.batch();
  let n = 0;
  for (const [clientId, rows] of byClient) {
    batch.set(db.doc(`odoo_links/${clientId}`), {
      odooIds: rows.map((r) => r.odooId),
      names: rows.map((r) => r.name),
      via: rows.map((r) => (r.via || []).join('>')),
      differs: rows.some((r) => (r.differs || []).length),
      source: 'match', at, byId: req.auth.uid,
    });
    if (++n >= 400) { await batch.commit(); batch = db.batch(); n = 0; }
  }
  if (n) await batch.commit();
  await reportRef.update({ linksSavedAt: at, linksSaved: byClient.size });
  return { clients: byClient.size, contacts: matched.length };
});

/** One client's Odoo data: from the saved copy, or read from Odoo when missing, old or changed. */
exports.odooClientData = onCall(
  { timeoutSeconds: 120, memory: '512MiB', maxInstances: 1, concurrency: 1, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    await requireOdooViewer(req);
    const clientId = typeof req.data?.clientId === 'string' ? req.data.clientId : '';
    if (!clientId) throw new HttpsError('invalid-argument', 'clientId');
    const db = admin.firestore();
    const link = await db.doc(`odoo_links/${clientId}`).get();
    const partnerIds = link.exists ? (link.get('odooIds') || []).filter(Number.isInteger) : [];
    if (!partnerIds.length) return { linked: false };
    const base = { linked: true, odooNames: link.get('names') || [] };
    const ref = db.doc(`odoo_clients/${clientId}`);
    const cache = await ref.get();
    const syncedAt = cache.exists ? cache.get('syncedAt')?.toMillis?.() ?? 0 : 0;
    const samePartners = cache.exists && JSON.stringify(cache.get('partnerIds') || []) === JSON.stringify(partnerIds);
    const fresh = samePartners && cache.get('v') === ODOO_CACHE_VERSION && !cache.get('stale') && Date.now() - syncedAt < ODOO_CACHE_MS;
    if (req.data?.refresh !== true && fresh) {
      const parts = await loadOdooParts(ref);
      return { ...base, fromCache: true, syncedAt, summary: cache.get('summary'), orders: parts.orders || [], ledger: parts.ledger || [] };
    }
    return { ...base, fromCache: false, ...(await refreshOdooClient(odooApi(), clientId, partnerIds)) };
  },
);

/** The webhook address for Odoo's automation rules (token made on first ask). */
exports.odooWebhookInfo = onCall({ maxInstances: 1 }, async (req) => {
  await requireOdooViewer(req);
  const ref = admin.firestore().doc('odoo_sync/config');
  let token = (await ref.get()).get('webhookToken');
  if (!token) {
    token = randomBytes(24).toString('hex');
    await ref.set({ webhookToken: token, tokenAt: admin.firestore.Timestamp.now() }, { merge: true });
  }
  const hook = (await admin.firestore().doc('odoo_sync/webhook').get()).data() || {};
  return {
    url: `https://us-central1-wpc-crm-a9247.cloudfunctions.net/odooWebhook?token=${token}`,
    count: hook.count || 0,
    lastAt: hook.lastAt?.toMillis?.() ?? null,
    lastModel: hook.lastModel || '',
  };
});

// Which field of each model names the client (used when the payload doesn't).
const ODOO_WEBHOOK_PARTNER = {
  'res.partner': 'commercial_partner_id', 'sale.order': 'partner_id', 'sale.order.line': 'order_partner_id',
  'account.move': 'commercial_partner_id', 'account.move.line': 'partner_id', 'account.payment': 'partner_id',
};

/**
 * Odoo automation rule → "Send Webhook Notification" to this URL (with
 * ?token=…). Only marks the client's saved copy as changed; `odooRefreshStale`
 * reads it again (so a bulk edit in Odoo can't flood Odoo with calls). Clients
 * nobody opened yet have no copy and are skipped (read when first opened).
 */
exports.odooWebhook = onRequest(
  { maxInstances: 1, concurrency: 1, timeoutSeconds: 60, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req, res) => {
    const db = admin.firestore();
    const token = (await db.doc('odoo_sync/config').get()).get('webhookToken');
    if (req.method !== 'POST' || !token || req.query.token !== token) { res.status(403).send('Forbidden'); return; }
    const body = typeof req.body === 'object' && req.body ? req.body : {};
    const model = String(body._model || '');
    const id = Number(body._id ?? body.id);
    if (!ODOO_WEBHOOK_PARTNER[model] || !Number.isInteger(id)) { res.json({ ok: true, ignored: true }); return; }
    try {
      let partnerIds = webhookPartnerIds(body);
      const odoo = odooApi();
      if (!partnerIds.length) {
        const rows = await odoo.call(model, 'read', [[id], [ODOO_WEBHOOK_PARTNER[model]]], { context: { active_test: false } });
        partnerIds = webhookPartnerIds({ partner_id: rows[0]?.[ODOO_WEBHOOK_PARTNER[model]] });
      }
      const linked = async (ids) => {
        const out = new Set();
        for (let i = 0; i < ids.length; i += 30) {
          const snap = await db.collection('odoo_links').where('odooIds', 'array-contains-any', ids.slice(i, i + 30)).get();
          snap.docs.forEach((d) => out.add(d.id));
        }
        return out;
      };
      let clients = partnerIds.length ? await linked(partnerIds) : new Set();
      if (!clients.size && partnerIds.length) {
        // A delivery address / contact person: its company is the linked one.
        const rows = await odoo.call('res.partner', 'read', [partnerIds, ['commercial_partner_id']], { context: { active_test: false } });
        const parents = rows.map((r) => (Array.isArray(r.commercial_partner_id) ? r.commercial_partner_id[0] : null)).filter(Boolean);
        clients = await linked(parents);
      }
      let marked = 0;
      for (const clientId of clients) {
        const ref = db.doc(`odoo_clients/${clientId}`);
        if ((await ref.get()).exists) {
          await ref.update({ stale: true, staleAt: admin.firestore.Timestamp.now() });
          marked++;
        }
      }
      await db.doc('odoo_sync/webhook').set({
        count: admin.firestore.FieldValue.increment(1), lastAt: admin.firestore.Timestamp.now(),
        lastModel: model, lastId: id, lastClients: [...clients].slice(0, 10), lastMarked: marked,
      }, { merge: true });
      res.json({ ok: true, clients: clients.size, marked });
    } catch (e) {
      console.error('odooWebhook', model, id, e.message);
      res.status(500).json({ ok: false });
    }
  },
);

/** Every 10 minutes: read again the clients Odoo said changed (a few at a time). */
exports.odooRefreshStale = onSchedule(
  { schedule: 'every 10 minutes', timeZone: 'Asia/Riyadh', maxInstances: 1, timeoutSeconds: 300, memory: '512MiB', secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async () => {
    const db = admin.firestore();
    const snap = await db.collection('odoo_clients').where('stale', '==', true).limit(15).get();
    if (snap.empty) return;
    const odoo = odooApi();
    for (const d of snap.docs) {
      const link = await db.doc(`odoo_links/${d.id}`).get();
      const ids = link.exists ? (link.get('odooIds') || []).filter(Number.isInteger) : [];
      if (!ids.length) { await d.ref.update({ stale: false }); continue; }
      try { await refreshOdooClient(odoo, d.id, ids); } catch (e) { console.error('odooRefreshStale', d.id, e.message); }
    }
  },
);

/**
 * Odoo's own PDF of a quotation / sales order, fetched only when someone
 * shares it (no load when a client is opened). Uses the order's customer
 * portal link (read only: the PDF route logs nothing in Odoo); orders never
 * shared from Odoo have no link and return {missing: true}.
 */
exports.odooOrderPdf = onCall(
  { timeoutSeconds: 60, memory: '512MiB', maxInstances: 2, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    const clientId = typeof req.data?.clientId === 'string' ? req.data.clientId : '';
    const orderId = Number(req.data?.orderId);
    if (!Number.isInteger(orderId)) throw new HttpsError('invalid-argument', 'orderId');
    if (clientId) {
      await requireOdooViewer(req);
    } else {
      // Sales workspace: the order must be within the caller's Sales level.
      const c = await requireErp(req, 'sales');
      const doc = (await admin.firestore().doc(`erp_sale_orders/${orderId}`).get()).data();
      if (!erpSeesDoc(c, 'sales', doc)) throw new HttpsError('permission-denied', 'Not allowed');
    }
    // From a client page: only an order of that client's Odoo contacts. From
    // the Sales workspace (no clientId): any order of our companies — the
    // caller is an Odoo viewer, who reads every order in the mirror anyway.
    let partnerIds = null;
    if (clientId) {
      const link = await admin.firestore().doc(`odoo_links/${clientId}`).get();
      partnerIds = link.exists ? (link.get('odooIds') || []).filter(Number.isInteger) : [];
      if (!partnerIds.length) throw new HttpsError('failed-precondition', 'Not linked');
    }
    const odoo = odooApi();
    const [order] = await odoo.call('sale.order', 'search_read', [[
      ['id', '=', orderId], ...(partnerIds ? [['partner_id', 'child_of', partnerIds]] : []), ['company_id', 'not in', IGNORED_COMPANY_IDS],
    ]], { fields: ['name', 'access_token'], limit: 1, context: { allowed_company_ids: ALLOWED_COMPANY_IDS } });
    if (!order) throw new HttpsError('not-found', 'Order not found');
    if (!order.access_token) return { missing: true };
    const res = await fetch(`${ODOO_URL}/my/orders/${orderId}?access_token=${encodeURIComponent(order.access_token)}&report_type=pdf&download=true`);
    const buf = Buffer.from(await res.arrayBuffer());
    if (!res.ok || buf.subarray(0, 5).toString() !== '%PDF-') throw new HttpsError('unavailable', `Odoo PDF ${res.status}`);
    return { name: `${String(order.name).replace(/[^\w.-]+/g, '_')}.pdf`, base64: buf.toString('base64') };
  },
);

/** Odoo's PDF of a customer invoice / credit note (Accounting workspace), via
 *  its portal link; only moves that have an access token (shared / sent). */
exports.odooInvoicePdf = onCall(
  { timeoutSeconds: 60, memory: '512MiB', maxInstances: 2, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    const invoiceId = Number(req.data?.invoiceId);
    if (!Number.isInteger(invoiceId)) throw new HttpsError('invalid-argument', 'invoiceId');
    const c = await requireErp(req, 'accounting');
    const doc = (await admin.firestore().doc(`erp_invoices/${invoiceId}`).get()).data();
    if (!erpSeesDoc(c, 'accounting', doc)) throw new HttpsError('permission-denied', 'Not allowed');
    const [move] = await odooApi().call('account.move', 'search_read', [[
      ['id', '=', invoiceId], ['move_type', 'in', ['out_invoice', 'out_refund']], ['company_id', 'not in', IGNORED_COMPANY_IDS],
    ]], { fields: ['name', 'access_token', 'invoice_pdf_report_id'], limit: 1, context: { allowed_company_ids: ALLOWED_COMPANY_IDS } });
    if (!move) throw new HttpsError('not-found', 'Invoice not found');
    const fileName = `${String(move.name).replace(/[^\w.-]+/g, '_')}.pdf`;
    // Odoo's saved copy first (2026-12-19): the PDF Odoo made when the invoice
    // was printed / sent, read as an attachment (read only, no portal link).
    if (Array.isArray(move.invoice_pdf_report_id)) {
      const [att] = await odooApi().call('ir.attachment', 'read', [[move.invoice_pdf_report_id[0]], ['datas', 'mimetype']],
        { context: { allowed_company_ids: ALLOWED_COMPANY_IDS } });
      const buf = att && typeof att.datas === 'string' ? Buffer.from(att.datas, 'base64') : null;
      if (buf && buf.subarray(0, 5).toString() === '%PDF-') return { name: fileName, base64: att.datas, saved: true };
    }
    if (!move.access_token) return { missing: true };
    const res = await fetch(`${ODOO_URL}/my/invoices/${invoiceId}?access_token=${encodeURIComponent(move.access_token)}&report_type=pdf&download=true`);
    const buf = Buffer.from(await res.arrayBuffer());
    if (!res.ok || buf.subarray(0, 5).toString() !== '%PDF-') throw new HttpsError('unavailable', `Odoo PDF ${res.status}`);
    return { name: fileName, base64: buf.toString('base64') };
  },
);

/** Odoo's PDF of a purchase order (Purchasing workspace), via its portal
 *  link; only orders that have an access token (sent from Odoo). */
exports.odooPurchasePdf = onCall(
  { timeoutSeconds: 60, memory: '512MiB', maxInstances: 2, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    await requireErp(req, 'purchasing', 'all');
    const orderId = Number(req.data?.orderId);
    if (!Number.isInteger(orderId)) throw new HttpsError('invalid-argument', 'orderId');
    const [po] = await odooApi().call('purchase.order', 'search_read', [[
      ['id', '=', orderId], ['company_id', 'not in', IGNORED_COMPANY_IDS],
    ]], { fields: ['name', 'access_token'], limit: 1, context: { allowed_company_ids: ALLOWED_COMPANY_IDS } });
    if (!po) throw new HttpsError('not-found', 'Purchase order not found');
    if (!po.access_token) return { missing: true };
    const res = await fetch(`${ODOO_URL}/my/purchase/${orderId}?access_token=${encodeURIComponent(po.access_token)}&report_type=pdf&download=true`);
    const buf = Buffer.from(await res.arrayBuffer());
    if (!res.ok || buf.subarray(0, 5).toString() !== '%PDF-') throw new HttpsError('unavailable', `Odoo PDF ${res.status}`);
    return { name: `${String(po.name).replace(/[^\w.-]+/g, '_')}.pdf`, base64: buf.toString('base64') };
  },
);

/** A file attached in Odoo to a purchase order, vendor bill or landed cost
 *  (customs / import documents), fetched only when opened. ≤ 9 MB. */
exports.odooAttachment = onCall(
  { timeoutSeconds: 120, memory: '1GiB', maxInstances: 2, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    await requireErp(req, 'purchasing', 'all');
    const id = Number(req.data?.id);
    if (!Number.isInteger(id)) throw new HttpsError('invalid-argument', 'id');
    const r = await readAttachmentFile(odooApi(), id);
    if (r.error === 'not-allowed') throw new HttpsError('permission-denied', 'Not a Purchasing file');
    if (r.error === 'too-big') return { tooBig: true, name: r.name, size: r.size };
    return { name: r.name, type: r.type, base64: r.data };
  },
);

/** Statement of account of one Odoo partner (Accounting → Statements,
 *  Purchasing vendor page): kind 'customer' = receivable items, 'vendor' =
 *  payable items (sign turned: balance = what we owe). Read when opened. */
const { readPartnerStatement } = require('./odooStatement');
exports.odooPartnerStatement = onCall(
  { timeoutSeconds: 120, memory: '512MiB', maxInstances: 2, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    const partnerId = Number(req.data?.partnerId);
    const kind = req.data?.kind === 'vendor' ? 'vendor' : 'customer';
    if (!Number.isInteger(partnerId) || partnerId <= 0) throw new HttpsError('invalid-argument', 'partnerId');
    if (kind === 'vendor') {
      await requireErp(req, 'purchasing', 'all');
    } else {
      // Own / team: a customer with an invoice or open item of theirs.
      const c = await requireErp(req, 'accounting');
      const level = c.level('accounting');
      if (level !== 'all') {
        const field = level === 'team' ? 'teamIds' : 'ownerIds';
        const db = admin.firestore();
        let ok = false;
        for (const col of ['erp_invoices', 'erp_receivables']) {
          const q = await db.collection(col).where('customerId', '==', partnerId).where(field, 'array-contains', c.uid).limit(1).get();
          if (!q.empty) { ok = true; break; }
        }
        if (!ok) throw new HttpsError('permission-denied', 'Not allowed');
      }
    }
    const today = new Date(Date.now() + 3 * 3600 * 1000).toISOString().slice(0, 10);
    const r = await readPartnerStatement(odooApi(), partnerId, kind, today);
    if (!r) throw new HttpsError('not-found', 'Partner not found');
    return r;
  },
);

// Dashboard sales analytics (2026-12-13, developer only for now): orders +
// product × customer sums of the last 24 months read nightly (and on
// request), tied to CRM clients by `odoo_links`, kept in
// `odoo_sync/analytics` + `parts/*` (functions only). Logic in odooAnalytics.js.
const { readAnalytics } = require('./odooAnalytics');
const zlib = require('zlib');

async function refreshOdooAnalytics(byId) {
  const db = admin.firestore();
  const links = (await db.collection('odoo_links').select('odooIds').get()).docs
    .map((d) => ({ clientId: d.id, odooIds: (d.get('odooIds') || []).filter(Number.isInteger) }));
  const data = await readAnalytics(odooApi(), links, saudiDay(Date.now()));
  const ref = db.doc('odoo_sync/analytics');
  await saveOdooParts(ref, { orders: data.orders, lines: data.lines, products: data.products, partners: data.partners });
  const at = admin.firestore.Timestamp.now();
  await ref.set({ at, byId: byId || null, months: data.months, counts: data.counts });
  return { ...data, at: at.toMillis() };
}

exports.odooAnalytics = onCall(
  { timeoutSeconds: 300, memory: '1GiB', maxInstances: 1, concurrency: 1, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    // Company-wide numbers: Sales level "all" only.
    await requireErp(req, 'sales', 'all');
    const ref = admin.firestore().doc('odoo_sync/analytics');
    const snap = await ref.get();
    let out;
    if (req.data?.refresh === true || !snap.exists) {
      out = await refreshOdooAnalytics(req.auth.uid);
    } else {
      const s = snap.data();
      out = { ...(await loadOdooParts(ref)), months: s.months, counts: s.counts, at: s.at?.toMillis?.() ?? null };
    }
    // Newer apps ask for one gzip string (~2 MB of JSON → a few hundred KB, and
    // the browser parses one string instead of converting 23k objects).
    if (req.data?.gz === true) return { gz: zlib.gzipSync(JSON.stringify(out)).toString('base64') };
    return out;
  },
);

// --- Odoo mirror (ERP plan step 4, 2026-12-13) -------------------------------
// functions/odooSync/: engine.js (full / cursor modes, node tested) and one
// spec per model (products.js). READ-ONLY on Odoo; writes only erp_* docs.
const { syncModel } = require('./odooSync/engine');
const { productsSpec } = require('./odooSync/products');
const { saleOrdersSpec, deliveriesSpec } = require('./odooSync/sales');
const { invoicesSpec, paymentsSpec, receivablesSpec } = require('./odooSync/accounting');
const { odooUsersSpec } = require('./odooSync/users');
const { purchaseOrdersSpec, receiptsSpec, vendorBillsSpec, landedCostsSpec, readAttachmentFile } = require('./odooSync/purchase');
const { reorderSpec } = require('./odooSync/reorder');

// Odoo partner id → CRM client id (odoo_links), kept 30 min per instance.
let erpLinksCache = null;
async function erpLinks() {
  if (erpLinksCache && erpLinksCache.at > Date.now() - 30 * 60 * 1000) return erpLinksCache.map;
  const snap = await admin.firestore().collection('odoo_links').select('odooIds').get();
  const map = new Map();
  for (const d of snap.docs) for (const id of d.get('odooIds') || []) if (Number.isInteger(id)) map.set(id, d.id);
  erpLinksCache = { at: Date.now(), map };
  return map;
}
const withLinks = (spec) => ({ ...spec, read: async (odoo, opts) => spec.read(odoo, { ...opts, links: await erpLinks() }) });

// WPC owners of each doc (ERP access, step 8): see odooSync/owners.js.
const { withOwners, refreshOwners, loadOwnerContext } = require('./odooSync/owners');
let erpOwnersCache = null;
async function erpOwnerCtx() {
  if (erpOwnersCache && erpOwnersCache.at > Date.now() - 10 * 60 * 1000) return erpOwnersCache.ctx;
  const ctx = await loadOwnerContext(admin.firestore());
  erpOwnersCache = { at: Date.now(), ctx };
  return ctx;
}
const owned = (spec) => withOwners(withLinks(spec), erpOwnerCtx);
const ERP_SPECS = {
  products: productsSpec,
  sale_orders: owned(saleOrdersSpec),
  deliveries: owned(deliveriesSpec),
  invoices: owned(invoicesSpec),
  payments: owned(paymentsSpec),
  receivables: owned(receivablesSpec),
  odoo_users: odooUsersSpec,
  purchase_orders: purchaseOrdersSpec,
  receipts: receiptsSpec,
  vendor_bills: vendorBillsSpec,
  landed_costs: landedCostsSpec,
  reorder: reorderSpec,
};

function firestoreSyncStore() {
  const db = admin.firestore();
  const stateRef = (id) => db.doc(`odoo_sync/state_${id}`);
  const lockRef = (id) => db.doc(`odoo_sync/lock_${id}`);
  return {
    getState: async (id) => (await stateRef(id).get()).data() || null,
    setState: (id, s) => stateRef(id).set(s),
    async write(col, items) {
      for (let i = 0; i < items.length; i += 400) {
        const batch = db.batch();
        for (const { id, data } of items.slice(i, i + 400)) batch.set(db.collection(col).doc(String(id)), data, { merge: true });
        await batch.commit();
      }
    },
    lock: (id, ms) => db.runTransaction(async (t) => {
      const snap = await t.get(lockRef(id));
      if ((snap.get('until') || 0) > Date.now()) return false;
      t.set(lockRef(id), { until: Date.now() + ms });
      return true;
    }),
    unlock: (id) => lockRef(id).set({ until: 0 }),
  };
}

async function runErpSync(what, { sweep = false } = {}) {
  const spec = ERP_SPECS[what];
  if (!spec) throw new HttpsError('invalid-argument', `Unknown sync: ${what}`);
  const started = Date.now();
  const r = await syncModel({ odoo: odooApi(), store: firestoreSyncStore(), spec, sweep });
  console.log(`erp sync ${what}`, JSON.stringify(r), `${Date.now() - started} ms`);
  return r;
}

// Every 15 minutes in the day (06:00–21:45 Riyadh): products ~8 Odoo calls,
// orders / deliveries ~4 each when little changed (the first run reads all:
// ~8,400 orders + lines, ~8,400 deliveries + moves, a few minutes each).
exports.erpSyncScheduled = onSchedule(
  { schedule: '*/15 6-21 * * *', timeZone: 'Asia/Riyadh', maxInstances: 1, timeoutSeconds: 540, memory: '1GiB', secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async () => {
    for (const what of Object.keys(ERP_SPECS)) {
      try { await runErpSync(what); } catch (e) { console.error(`erp sync ${what} failed`, e); }
    }
  },
);

// Nightly (03:40 Riyadh): the same, plus marking orders / deliveries Odoo
// deleted as gone.
exports.erpSyncNightly = onSchedule(
  { schedule: '40 3 * * *', timeZone: 'Asia/Riyadh', maxInstances: 1, timeoutSeconds: 540, memory: '1GiB', secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async () => {
    for (const what of Object.keys(ERP_SPECS)) {
      try { await runErpSync(what, { sweep: true }); } catch (e) { console.error(`erp sweep ${what} failed`, e); }
    }
    // Safety net for the owner triggers: every doc's owners again (~33k reads).
    try {
      erpOwnersCache = null;
      console.log('erp owners', JSON.stringify(await refreshOwners(admin.firestore(), await erpOwnerCtx())));
    } catch (e) { console.error('erp owners failed', e); }
  },
);

// A client moved to another salesperson: its mirror docs get the new owners.
exports.erpOwnersOnClient = onDocumentUpdated({ document: 'clients/{id}', maxInstances: 5 }, async (event) => {
  const before = event.data.before.get('assignedTo') || null;
  const after = event.data.after.get('assignedTo') || null;
  if (before === after) return;
  const ctx = await loadOwnerContext(admin.firestore());
  erpOwnersCache = { at: Date.now(), ctx };
  console.log('erp owners client', event.params.id, JSON.stringify(await refreshOwners(admin.firestore(), ctx, { clientIds: [event.params.id] })));
});

// A person's Odoo user link or KAM changed: their docs get the new owners / team.
exports.erpOwnersOnUser = onDocumentUpdated({ document: 'users/{uid}', maxInstances: 5 }, async (event) => {
  const b = event.data.before;
  const a = event.data.after;
  const odooBefore = b.get('odooUserId') ?? null;
  const odooAfter = a.get('odooUserId') ?? null;
  const kamChanged = (b.get('kamId') || null) !== (a.get('kamId') || null);
  if (odooBefore === odooAfter && !kamChanged) return;
  const ctx = await loadOwnerContext(admin.firestore());
  erpOwnersCache = { at: Date.now(), ctx };
  const r = await refreshOwners(admin.firestore(), ctx, {
    odooUserIds: [odooBefore, odooAfter].filter(Number.isInteger),
    uids: kamChanged ? [event.params.uid] : [],
  });
  console.log('erp owners user', event.params.uid, JSON.stringify(r));
});

/** "Sync now" on the ERP pages (developer only for now). */
exports.erpSyncNow = onCall(
  { timeoutSeconds: 540, memory: '1GiB', maxInstances: 1, concurrency: 1, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    // The developer, sales manager or GM ("Read Odoo now" on the ERP pages).
    const c = await erpCaller(req);
    if (!c.developer && !c.admin) throw new HttpsError('permission-denied', 'Not allowed');
    const what = String(req.data?.what || 'products');
    if (what === 'owners') {
      erpOwnersCache = null;
      return refreshOwners(admin.firestore(), await erpOwnerCtx());
    }
    return runErpSync(what);
  },
);

// --- Odoo writes (ERP phase 2, Sales first, 2026-12-15) ---------------------
// Quotations from WPC, on the Odoo TEST copy only (odoo.js odooWriter refuses
// the live database). The app writes `odoo_commands/{id}` (rules: own byId,
// status queued, target test); this runs them one at a time, checks the
// person's ERP access again (Sales level + "Create quotations"), runs the
// Odoo calls and reads the order back into `erp_test_sale_orders` /
// `erp_test_sale_lines` (same shape as the mirror, + test, createdBy).
// Logic and checks: odooQuotes.js (node tested).
const ODOO_TEST_LOGIN = defineSecret('ODOO_TEST_LOGIN');
const ODOO_TEST_API_KEY = defineSecret('ODOO_TEST_API_KEY');
const { odooWriter, TEST_URL } = require('./odoo');
const quotes = require('./odooQuotes');
const { readOrders, toOrderDocs, readDeliveries, toDeliveryDocs } = require('./odooSync/sales');
const { readInvoices, toInvoiceDocs } = require('./odooSync/accounting');
const { ownersOf } = require('./odooSync/owners');
const WRITE_CTX = { allowed_company_ids: ALLOWED_COMPANY_IDS, disable_cancel_warning: true };

/**
 * Fetches Odoo's PDF of a test order (makes the portal link first when the
 * order has none: get_portal_url) and saves it in Storage
 * `erp_test_orders/{id}/{name}.pdf` (the latest only). Returns
 * {path, name, size} + the buffer. Call BEFORE readTestOrder: making the link
 * changes the order's write_date, and the saved PDF is tied to the write_date
 * readTestOrder then stores (2026-12-15, user: keep the PDF in WPC).
 */
async function fetchTestPdf(odoo, orderId) {
  const fields = ['name', 'access_token'];
  let [order] = await odoo.call('sale.order', 'read', [[orderId], fields], { context: WRITE_CTX });
  if (!order) throw new Error('Order not found in Odoo');
  let madeLink = false;
  if (!order.access_token) {
    madeLink = true;
    await odoo.action('sale.order', 'get_portal_url', [orderId], WRITE_CTX);
    [order] = await odoo.call('sale.order', 'read', [[orderId], fields], { context: WRITE_CTX });
  }
  if (!order.access_token) throw new Error('No PDF link');
  const res = await fetch(`${TEST_URL}/my/orders/${orderId}?access_token=${encodeURIComponent(order.access_token)}&report_type=pdf&download=true`);
  const buf = Buffer.from(await res.arrayBuffer());
  if (!res.ok || buf.subarray(0, 5).toString() !== '%PDF-') throw new Error(`Odoo PDF ${res.status}`);
  const name = `${String(order.name).replace(/[^\w.-]+/g, '_')}.pdf`;
  const path = `erp_test_orders/${orderId}/${name}`;
  await admin.storage().bucket().file(path).save(buf, { contentType: 'application/pdf', resumable: false });
  return { path, name, size: buf.length, buf, madeLink };
}

/** Makes the order's portal link when it has none (get_portal_url changes
 *  write_date, so new orders get it BEFORE readTestOrder). */
async function ensurePortalLink(odoo, orderId, model = 'sale.order') {
  const [order] = await odoo.call(model, 'read', [[orderId], ['access_token']], { context: WRITE_CTX });
  if (order && !order.access_token) await odoo.action(model, 'get_portal_url', [orderId], WRITE_CTX);
}

/**
 * Runs after the command is already reported done (2026-12-16, user: don't
 * make people wait for a PDF they may never open): fetches Odoo's PDF, saves
 * it, and clears `pdfBusy` on the test mirror. Share PDF waits for that while
 * `pdfBusy` is on. Tied to the mirror's writeDate (if making the link moved
 * Odoo's write_date, the mirror moves along, else the next Edit / Confirm
 * would be refused as a conflict).
 */
async function savePdfAfter(odoo, orderId, writeDate) {
  const ref = admin.firestore().doc(`erp_test_sale_orders/${orderId}`);
  try {
    const pdf = await fetchTestPdf(odoo, orderId);
    let wd = writeDate;
    let state = null;
    if (pdf.madeLink) {
      const [after] = await odoo.call('sale.order', 'read', [[orderId], ['write_date', 'state']], { context: WRITE_CTX });
      wd = after.write_date;
      state = after.state;
    }
    await admin.firestore().runTransaction(async (t) => {
      const cur = (await t.get(ref)).data() || {};
      // A later command read the order again meanwhile: leave its state alone.
      if (cur.writeDate !== writeDate) {
        t.update(ref, { pdfBusy: false });
        return;
      }
      t.update(ref, {
        writeDate: wd, hasPdf: true, pdfBusy: false, pdfError: null,
        pdf: { path: pdf.path, name: pdf.name, size: pdf.size, writeDate: wd, state: state || cur.state, at: Date.now() },
      });
    });
  } catch (e) {
    const msg = String(e && e.message ? e.message : e).slice(0, 300);
    console.warn('test order pdf', orderId, msg);
    await ref.update({ pdfBusy: false, pdfError: msg }).catch(() => {});
  }
}

/** Reads one order from the test DB into the test mirror; returns its header
 *  doc. `pdfBusy` = a fresh PDF follows (savePdfAfter); the saved one is kept. */
async function readTestOrder(odoo, orderId, createdBy, pdfBusy = false) {
  const { rows, extra } = await readOrders(odoo, { ids: [orderId], links: await erpLinks(), sections: true });
  if (!rows.length) throw new Error('Order not found in Odoo');
  const out = toOrderDocs(rows[0], extra);
  // The terms (from the quotation template unless typed) for the order page.
  const [more] = await odoo.call('sale.order', 'read', [[orderId], ['note', 'sale_order_template_id']], { context: WRITE_CTX });
  out.doc.terms = quotes.htmlToText(more && more.note);
  out.doc.templateId = Array.isArray(more && more.sale_order_template_id) ? more.sale_order_template_id[0] : null;
  out.doc.templateName = Array.isArray(more && more.sale_order_template_id) ? String(more.sale_order_template_id[1] || '') : '';
  const db = admin.firestore();
  const ref = db.doc(`erp_test_sale_orders/${orderId}`);
  const old = (await ref.get()).data() || {};
  const by = old.createdBy || createdBy;
  const o = ownersOf(out.doc, await erpOwnerCtx());
  // Whoever made it in WPC always sees it.
  const ownerIds = [...new Set([...o.ownerIds, by])].sort();
  const teamIds = [...new Set([...o.teamIds, by])].sort();
  const savedPdf = old.pdf || null;
  const doc = {
    ...out.doc, ownerIds, teamIds, test: true, createdBy: by, gone: false, syncedAt: Date.now(),
    pdf: savedPdf, hasPdf: out.doc.hasPdf || !!savedPdf,
    pdfBusy: !!pdfBusy, pdfBusyAt: pdfBusy ? Date.now() : (old.pdfBusyAt || null), pdfError: null,
    // Its deliveries / invoices (readTestOrderDocs) stay.
    deliveryIds: old.deliveryIds || [], invoiceIds: old.invoiceIds || [], docsAt: old.docsAt || null,
  };
  await ref.set(doc);
  await db.doc(`erp_test_sale_lines/${orderId}`).set({ ...out.detail, ownerIds, teamIds, syncedAt: Date.now() });
  return doc;
}

/**
 * Reads a test order's delivery orders and invoices from the TEST database
 * into `erp_test_deliveries` (+ `erp_test_delivery_moves`) and
 * `erp_test_invoices` (+ `erp_test_invoice_lines`), same shapes as the live
 * mirror, with the order's ownerIds / teamIds (2026-12-16, user: show the
 * invoice and delivery notes on the quotation). The order doc keeps their ids
 * (`deliveryIds`, `invoiceIds`, `docsAt`); ones Odoo no longer lists get
 * `gone: true`. Read only.
 */
async function readTestOrderDocs(odoo, orderId, so = null) {
  const db = admin.firestore();
  const ref = db.doc(`erp_test_sale_orders/${orderId}`);
  const order = (await ref.get()).data();
  if (!order) return null;
  if (!so) [so] = await odoo.call('sale.order', 'read', [[orderId], ['picking_ids', 'invoice_ids']], { context: WRITE_CTX });
  if (!so) throw new Error('Order not found in Odoo');
  const links = await erpLinks();
  const owners = { ownerIds: order.ownerIds || [], teamIds: order.teamIds || [] };
  const extra = { ...owners, test: true, testOrderId: orderId, gone: false, syncedAt: Date.now() };
  const batch = db.batch();
  const deliveryIds = [];
  const invoiceIds = [];
  if ((so.picking_ids || []).length) {
    const { rows, extra: x } = await readDeliveries(odoo, { ids: so.picking_ids, links });
    for (const r of rows) {
      const out = toDeliveryDocs(r, x);
      if (!out) continue;
      deliveryIds.push(out.id);
      batch.set(db.doc(`erp_test_deliveries/${out.id}`), { ...out.doc, ...extra });
      batch.set(db.doc(`erp_test_delivery_moves/${out.id}`), { ...out.detail, ...owners });
    }
  }
  if ((so.invoice_ids || []).length) {
    const { rows, extra: x } = await readInvoices(odoo, { ids: so.invoice_ids, links });
    for (const r of rows) {
      const out = toInvoiceDocs(r, x);
      if (!out) continue;
      invoiceIds.push(out.id);
      // The PDF link is made when asked (odooTestDocPdf), for posted ones.
      batch.set(db.doc(`erp_test_invoices/${out.id}`), { ...out.doc, ...extra, saleId: orderId, saleName: order.name || '', hasPdf: out.doc.state === 'posted' });
      batch.set(db.doc(`erp_test_invoice_lines/${out.id}`), { ...out.detail, ...owners });
    }
  }
  for (const id of order.deliveryIds || []) {
    if (!deliveryIds.includes(id)) batch.set(db.doc(`erp_test_deliveries/${id}`), { gone: true }, { merge: true });
  }
  for (const id of order.invoiceIds || []) {
    if (!invoiceIds.includes(id)) batch.set(db.doc(`erp_test_invoices/${id}`), { gone: true }, { merge: true });
  }
  batch.update(ref, { deliveryIds: deliveryIds.sort((a, b) => a - b), invoiceIds: invoiceIds.sort((a, b) => a - b), docsAt: Date.now() });
  await batch.commit();
  return { deliveryIds, invoiceIds };
}

async function runQuoteCommand(cmd) {
  const db = admin.firestore();
  if (purchases.PO_KINDS.includes(cmd.kind) || cmd.kind === purchases.MINMAX_KIND) return runPurchaseCommand(cmd);
  if (cmd.kind === receiving.RECEIPT_KIND) return runReceiptCommand(cmd);
  if (cmd.kind === receiving.RETURN_KIND) return runReturnCommand(cmd);
  if (cmd.kind === receiving.PHOTOS_KIND) return runPhotosCommand(cmd);
  if (vendors.VENDOR_KINDS.includes(cmd.kind)) return runVendorCommand(cmd);
  if (bills.BILL_KINDS.includes(cmd.kind)) return runBillCommand(cmd);
  if (landedCosts.LANDED_KINDS.includes(cmd.kind)) return runLandedCommand(cmd);
  if (vendorPay.PAYMENT_KINDS.includes(cmd.kind)) return runPaymentCommand(cmd);
  if (!quotes.KINDS.includes(cmd.kind)) throw new Error('Unknown command');
  if (cmd.target !== 'test') throw new Error('Only the test database can be written for now');
  const me = await db.doc(`users/${cmd.byId}`).get();
  if (!me.exists || me.get('active') !== true) throw new Error('Not allowed');
  const developer = odooViewerDoc(me);
  const access = me.get('erpAccess') || {};
  const level = developer ? 'all' : (['own', 'team', 'all'].includes(access.sales) ? access.sales : 'none');
  if (level === 'none' || !(developer || access.quotes === true)) throw new Error('You may not create quotations (ERP access)');
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });

  if (cmd.kind === 'quote.create') {
    let client = null;
    let ownerKam = null;
    let salespersonId = null;
    if (cmd.clientId) {
      const c = await db.doc(`clients/${cmd.clientId}`).get();
      if (!c.exists) throw new Error('Client not found');
      client = { assignedTo: c.get('assignedTo') || null };
      const link = await db.doc(`odoo_links/${cmd.clientId}`).get();
      // Live link (same ids on the copy) or a customer made / linked on the test copy.
      const testLink = await db.doc(`odoo_test_links/${cmd.clientId}`).get();
      if (!(link.get('odooIds') || []).includes(cmd.partnerId) && testLink.get('partnerId') !== cmd.partnerId) {
        throw new Error('This Odoo contact isn\'t linked to the client');
      }
      if (client.assignedTo) {
        const owner = await db.doc(`users/${client.assignedTo}`).get();
        ownerKam = owner.get('kamId') || null;
        salespersonId = owner.get('odooUserId') ?? null;
      }
    }
    if (!quotes.mayQuote({ uid: cmd.byId, level, client, ownerKam })) throw new Error('This customer isn\'t yours (ERP access)');
    if (!Number.isInteger(salespersonId)) salespersonId = me.get('odooUserId') ?? null;
    const id = await odoo.create('sale.order', quotes.createVals(cmd, { salespersonId }), WRITE_CTX);
    await ensurePortalLink(odoo, id).catch((e) => console.warn('portal link', id, e && e.message));
    const doc = await readTestOrder(odoo, id, cmd.byId, true);
    return {
      status: 'done', result: { orderId: id, name: doc.name, state: doc.state, total: doc.total },
      after: () => savePdfAfter(odoo, id, doc.writeDate),
    };
  }

  // Changes to an order made in WPC (only those are in the test mirror).
  const orderId = Number(cmd.orderId);
  const docSnap = await db.doc(`erp_test_sale_orders/${orderId}`).get();
  if (!Number.isInteger(orderId) || !docSnap.exists) throw new Error('Order not found');
  if (!quotes.mayQuote({ uid: cmd.byId, level, doc: docSnap.data() })) throw new Error('This order isn\'t yours (ERP access)');
  const [cur] = await odoo.call('sale.order', 'read', [[orderId], ['state', 'write_date']], { context: WRITE_CTX });
  if (!cur) throw new Error('Order not found in Odoo');
  if (cmd.baseWriteDate && cur.write_date !== cmd.baseWriteDate) {
    const doc = await readTestOrder(odoo, orderId, cmd.byId);
    return { status: 'conflict', result: { orderId, name: doc.name, state: doc.state, writeDate: cur.write_date } };
  }
  if (!quotes.stateAllows(cmd.kind, cur.state)) throw new Error(`Not possible while the order is "${cur.state}"`);
  if (cmd.kind === 'quote.update') {
    const lines = await odoo.call('sale.order.line', 'search_read',
      [[['order_id', '=', orderId]]], { fields: ['id', 'display_type'], context: WRITE_CTX });
    const existing = lines.map((l) => ({
      id: l.id, kind: l.display_type === 'line_section' ? 'section' : l.display_type === 'line_note' ? 'note' : null,
    }));
    await odoo.write('sale.order', [orderId], quotes.updateVals(cmd, existing), WRITE_CTX);
  } else {
    await odoo.action('sale.order', quotes.ACTION_OF[cmd.kind], [orderId], WRITE_CTX);
  }
  const doc = await readTestOrder(odoo, orderId, cmd.byId, true);
  return {
    status: 'done', result: { orderId, name: doc.name, state: doc.state, total: doc.total },
    after: async () => {
      await savePdfAfter(odoo, orderId, doc.writeDate);
      // Confirm makes delivery orders, cancel / back to quotation changes them.
      if (cmd.kind !== 'quote.update') {
        await readTestOrderDocs(odoo, orderId).catch((e) => console.warn('test order docs', orderId, e && e.message));
      }
    },
  };
}

// RFQs / purchase orders and min / max from WPC (ERP phase 2, Purchasing,
// 2026-12-17), on the TEST database only, through the same queue. Logic and
// checks: odooPurchases.js (node tested).
const purchases = require('./odooPurchases');
const { readPurchaseOrders, readReceipts, readVendorBills, toPurchaseOrderDocs, toReceiptDocs, toVendorBillDocs } = require('./odooSync/purchase');

/** Reads one RFQ / PO from the test DB into `erp_test_purchase_orders` +
 *  `erp_test_purchase_lines` (live mirror shape + test, createdBy, terms,
 *  `lineQty` [{productId, qty, received}] for the "already ordered" check). */
async function readTestPurchaseOrder(odoo, orderId, createdBy) {
  const { rows, extra } = await readPurchaseOrders(odoo, { ids: [orderId], sections: true });
  if (!rows.length) throw new Error('Purchase order not found in Odoo');
  const out = toPurchaseOrderDocs(rows[0], extra);
  const [more] = await odoo.call('purchase.order', 'read', [[orderId], ['notes']], { context: WRITE_CTX });
  const db = admin.firestore();
  const ref = db.doc(`erp_test_purchase_orders/${orderId}`);
  const old = (await ref.get()).data() || {};
  const doc = {
    ...out.doc,
    terms: quotes.htmlToText(more && more.notes),
    lineQty: out.detail.lines.filter((l) => !l.kind && l.productId).map((l) => ({ productId: l.productId, qty: l.qty, received: l.received })),
    test: true, createdBy: old.createdBy || createdBy, gone: false, syncedAt: Date.now(),
    // Its receipts / bills read so far (readTestPurchaseDocs) stay.
    readReceiptIds: old.readReceiptIds || [], readBillIds: old.readBillIds || [], docsAt: old.docsAt || null,
  };
  await ref.set(doc);
  await db.doc(`erp_test_purchase_lines/${orderId}`).set({ ...out.detail, syncedAt: Date.now() });
  return doc;
}

/**
 * Reads a test RFQ / PO's receipts and vendor bills from the TEST database
 * into `erp_test_receipts` (+ `erp_test_receipt_moves`) and
 * `erp_test_vendor_bills` (+ `erp_test_vendor_bill_lines`), live mirror
 * shapes + test, testOrderId (2026-12-17, user: follow a test PO through
 * receiving and billing). Ids read are kept on the order (`readReceiptIds`,
 * `readBillIds`, `docsAt`); ones Odoo no longer lists get `gone: true`. Read only.
 */
async function readTestPurchaseDocs(odoo, orderId) {
  const db = admin.firestore();
  const ref = db.doc(`erp_test_purchase_orders/${orderId}`);
  const order = (await ref.get()).data();
  if (!order) return null;
  const extra = { test: true, testOrderId: orderId, gone: false, syncedAt: Date.now() };
  const batch = db.batch();
  const receiptIds = [];
  const billIds = [];
  if ((order.receiptIds || []).length) {
    // Receipts and returns to the vendor (2026-12-17), with `returned` per move.
    const docs = await saveTestReceipts(odoo, order.receiptIds, new Map(order.receiptIds.map((id) => [id, { testOrderId: orderId }])));
    for (const d of docs) receiptIds.push(d.id);
  }
  if ((order.billIds || []).length) {
    const { rows, extra: x } = await readVendorBills(odoo, { ids: order.billIds });
    for (const r of rows) {
      const out = toVendorBillDocs(r, x);
      if (!out) continue;
      billIds.push(out.id);
      // Merge: createdBy of bills written from WPC stays.
      batch.set(db.doc(`erp_test_vendor_bills/${out.id}`), { ...out.doc, ...extra, files: [], fileCount: 0 }, { merge: true });
      batch.set(db.doc(`erp_test_vendor_bill_lines/${out.id}`), { ...out.detail });
    }
  }
  for (const id of order.readReceiptIds || []) {
    if (!receiptIds.includes(id)) batch.set(db.doc(`erp_test_receipts/${id}`), { gone: true }, { merge: true });
  }
  for (const id of order.readBillIds || []) {
    if (!billIds.includes(id)) batch.set(db.doc(`erp_test_vendor_bills/${id}`), { gone: true }, { merge: true });
  }
  batch.update(ref, { readReceiptIds: receiptIds.sort((a, b) => a - b), readBillIds: billIds.sort((a, b) => a - b), docsAt: Date.now() });
  await batch.commit();
  return { receiptIds, billIds };
}

const receiving = require('./odooReceipts');

/** How much of each received move went back already ({moveId → qty}). */
async function returnedBefore(odoo, moveIds) {
  const out = new Map();
  if (!moveIds.length) return out;
  const rows = await odoo.call('stock.move', 'search_read', [[['origin_returned_move_id', 'in', moveIds], ['state', '!=', 'cancel']]],
    { fields: ['origin_returned_move_id', 'product_uom_qty', 'quantity', 'state'], context: WRITE_CTX });
  for (const r of rows) {
    const id = Array.isArray(r.origin_returned_move_id) ? r.origin_returned_move_id[0] : null;
    if (!id) continue;
    const q = Number(r.state === 'done' ? r.quantity : r.product_uom_qty) || 0;
    out.set(id, (out.get(id) || 0) + q);
  }
  return out;
}

/** Reads test receipts (and returns to the vendor) [ids] into
 *  `erp_test_receipts` (+ moves; done receipts' moves carry `returned`);
 *  returns the docs. [extra] = more fields per id (e.g. the return reason). */
async function saveTestReceipts(odoo, ids, extraOf = new Map()) {
  if (!ids.length) return [];
  const db = admin.firestore();
  const { rows, extra: x } = await readReceipts(odoo, { ids, withReturns: true });
  const doneMoves = rows.filter((r) => r.state === 'done' && r.picking_type_code === 'incoming')
    .flatMap((r) => (x.moves.get(r.id) || []).map((m) => m.id));
  const back = await returnedBefore(odoo, doneMoves);
  const batch = db.batch();
  const docs = [];
  for (const r of rows) {
    const out = toReceiptDocs(r, x);
    if (!out) continue;
    const isReturn = r.picking_type_code === 'outgoing';
    const doc = {
      ...out.doc, test: true, testOrderId: out.doc.purchaseId || null, gone: false, syncedAt: Date.now(),
      isReturn, returnOf: isReturn && Array.isArray(r.return_id) ? r.return_id[1] : null,
      returnOfId: isReturn && Array.isArray(r.return_id) ? r.return_id[0] : null,
      ...(extraOf.get(out.id) || {}),
    };
    docs.push({ id: out.id, ...doc });
    batch.set(db.doc(`erp_test_receipts/${out.id}`), doc, { merge: true });
    const moves = out.detail.moves.map((m) => ({ ...m, returned: back.get(m.id) || 0 }));
    batch.set(db.doc(`erp_test_receipt_moves/${out.id}`), { ...out.detail, moves });
  }
  const found = new Set(docs.map((d) => d.id));
  for (const id of ids) if (!found.has(id)) batch.set(db.doc(`erp_test_receipts/${id}`), { gone: true }, { merge: true });
  await batch.commit();
  return docs;
}

/** The Odoo warehouse of a transfer: its operation type's warehouse. */
async function pickingWarehouse(odoo, pickingTypeId) {
  const typeId = Array.isArray(pickingTypeId) ? pickingTypeId[0] : pickingTypeId;
  if (!Number.isInteger(typeId)) return null;
  const [t] = await odoo.call('stock.picking.type', 'read', [[typeId], ['warehouse_id']], { context: WRITE_CTX });
  return t && Array.isArray(t.warehouse_id) ? t.warehouse_id[0] : null;
}

/** Throws unless the transfer is in one of the person's warehouses (own warehouse, 2026-12-17). */
async function requireOwnWarehouse(odoo, me, developer, pickingTypeId) {
  const access = me.get('erpAccess') || {};
  if (developer || !Array.isArray(access.warehouses) || !access.warehouses.length) return;
  const wh = await pickingWarehouse(odoo, pickingTypeId);
  if (!receiving.warehouseAllowed({ developer, access }, wh)) throw new Error('This receipt is not for one of your warehouses');
}

/**
 * Attaches uploaded photos / files to the Odoo transfer [pickingId] (chatter)
 * and lists them on its test mirror doc (`photos`). A file missing in Storage
 * is skipped; one Odoo refuses is still listed (odooId null).
 */
async function attachReceivePhotos(odoo, pickingId, photos, byId, stage) {
  return attachFiles(odoo, { model: 'stock.picking', resId: pickingId, docPath: `erp_test_receipts/${pickingId}` }, photos, byId, stage);
}

/** Files from Storage → Odoo attachments on [model] [resId], listed on the
 *  WPC doc [docPath] as `photos` (receipts, vendor bills). A failed file never
 *  fails the command. */
async function attachFiles(odoo, { model, resId, docPath, ctx = WRITE_CTX }, photos, byId, stage) {
  if (!photos.length) return { attached: 0, failed: 0 };
  const bucket = admin.storage().bucket();
  const listed = [];
  let failed = 0;
  for (const p of photos) {
    let meta;
    try {
      [meta] = await bucket.file(p.path).getMetadata();
    } catch (e) {
      failed++;
      console.warn('receipt photo missing', p.path, e && e.message);
      continue;
    }
    const contentType = String(meta.contentType || 'application/octet-stream');
    let odooId = null;
    try {
      if (Number(meta.size) > receiving.MAX_PHOTO_BYTES) throw new Error('too big');
      const [bytes] = await bucket.file(p.path).download();
      odooId = await odoo.create('ir.attachment', {
        name: p.name, datas: bytes.toString('base64'), res_model: model, res_id: resId, mimetype: contentType,
      }, ctx);
    } catch (e) {
      failed++;
      console.warn('file to Odoo', model, resId, p.path, e && e.message);
    }
    listed.push({ path: p.path, name: p.name, contentType, byId, stage, at: Date.now(), odooId: Number.isInteger(odooId) ? odooId : null });
  }
  if (listed.length) {
    await admin.firestore().doc(docPath)
      .set({ photos: admin.firestore.FieldValue.arrayUnion(...listed) }, { merge: true });
  }
  return { attached: listed.filter((x) => x.odooId).length, failed };
}

/** Photos / a delivery note added later to a test receipt or return (2026-12-17). */
async function runPhotosCommand(cmd) {
  const db = admin.firestore();
  if (cmd.target !== 'test') throw new Error('Only the test database can be written for now');
  const me = await db.doc(`users/${cmd.byId}`).get();
  if (!me.exists || me.get('active') !== true) throw new Error('Not allowed');
  const developer = odooViewerDoc(me);
  if (!receiving.mayReceive({ developer, access: me.get('erpAccess') || {} })) throw new Error('You may not add photos to receipts (ERP access)');
  const photos = receiving.checkPhotos(cmd.photos, cmd.byId, { required: true });
  const pickingId = Number(cmd.pickingId);
  if (!Number.isInteger(pickingId)) throw new Error('Receipt not found');
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
  // A receipt, or a return made of one.
  const [p] = await odoo.call('stock.picking', 'search_read', [[
    ['id', '=', pickingId], ['company_id', 'in', ALLOWED_COMPANY_IDS],
    '|', ['picking_type_code', '=', 'incoming'], ['return_id.picking_type_code', '=', 'incoming'],
  ]], { fields: ['name', 'picking_type_id'], limit: 1, context: WRITE_CTX });
  if (!p) throw new Error('Receipt not found in Odoo');
  await requireOwnWarehouse(odoo, me, developer, p.picking_type_id);
  const r = await attachReceivePhotos(odoo, pickingId, photos, cmd.byId, 'added');
  if (!r.attached) throw new Error('The files could not be attached in Odoo');
  return { status: 'done', result: { pickingId, name: p.name, attached: r.attached, failed: r.failed, receipt: true } };
}

/**
 * Validates a receipt on the TEST database (warehouse supervisors, 2026-12-17):
 * received quantity per move, then button_validate without Odoo's wizard —
 * the rest of a short receipt becomes a backorder or is dropped, as the
 * person chose. Conflict when Odoo changed it since the page was read.
 */
async function runReceiptCommand(cmd) {
  const db = admin.firestore();
  if (cmd.target !== 'test') throw new Error('Only the test database can be written for now');
  const me = await db.doc(`users/${cmd.byId}`).get();
  if (!me.exists || me.get('active') !== true) throw new Error('Not allowed');
  const developer = odooViewerDoc(me);
  if (!receiving.mayReceive({ developer, access: me.get('erpAccess') || {} })) throw new Error('You may not receive goods (ERP access)');
  const photos = receiving.checkPhotos(cmd.photos, cmd.byId);
  const pickingId = Number(cmd.pickingId);
  if (!Number.isInteger(pickingId)) throw new Error('Receipt not found');
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
  const [p] = await odoo.call('stock.picking', 'search_read', [[
    ['id', '=', pickingId], ['picking_type_code', '=', 'incoming'], ['company_id', 'in', ALLOWED_COMPANY_IDS],
  ]], { fields: ['name', 'state', 'write_date', 'move_ids', 'purchase_id', 'picking_type_id'], limit: 1, context: WRITE_CTX });
  if (!p) throw new Error('Receipt not found in Odoo');
  await requireOwnWarehouse(odoo, me, developer, p.picking_type_id);
  if (cmd.baseWriteDate && p.write_date !== cmd.baseWriteDate) {
    await saveTestReceipts(odoo, [pickingId]);
    return { status: 'conflict', result: { pickingId, name: p.name, state: p.state, receipt: true } };
  }
  if (!receiving.OPEN_STATES.includes(p.state)) throw new Error(`Not possible while the receipt is "${p.state}"`);
  const moves = await odoo.call('stock.move', 'read', [p.move_ids, ['product_uom_qty', 'state']], { context: WRITE_CTX });
  const open = moves.filter((m) => m.state !== 'cancel' && m.state !== 'done').map((m) => ({ id: m.id, demand: Number(m.product_uom_qty) || 0 }));
  const closed = moves.filter((m) => m.state === 'cancel' || m.state === 'done').map((m) => m.id);
  const { writes } = receiving.receiveWrites(cmd.lines, open, closed);
  for (const w of writes) await odoo.write('stock.move', [w.id], { quantity: w.quantity, picked: w.picked }, WRITE_CTX);
  const res = await odoo.action('stock.picking', 'button_validate', [pickingId], receiving.validateContext(WRITE_CTX, pickingId, cmd.backorder === true));
  const [after] = await odoo.call('stock.picking', 'read', [[pickingId], ['name', 'state']], { context: WRITE_CTX });
  if (!after || after.state !== 'done') {
    const asks = res && typeof res === 'object' && res.res_model ? ` (Odoo asks: ${res.res_model})` : '';
    throw new Error(`Odoo did not validate the receipt${asks}`);
  }
  const backorders = await odoo.call('stock.picking', 'search_read', [[['backorder_id', '=', pickingId]]], { fields: ['id', 'name'], context: WRITE_CTX });
  await saveTestReceipts(odoo, [pickingId, ...backorders.map((b) => b.id)]);
  // Never fails the receipt: the goods are in already.
  const pics = await attachReceivePhotos(odoo, pickingId, photos, cmd.byId, 'received')
    .catch((e) => (console.warn('receipt photos', pickingId, e && e.message), { attached: 0, failed: photos.length }));
  // A test PO from WPC: its stock / billing status and receipts list move on.
  const poId = Array.isArray(p.purchase_id) ? p.purchase_id[0] : null;
  if (poId) {
    const po = await db.doc(`erp_test_purchase_orders/${poId}`).get();
    if (po.exists) {
      await readTestPurchaseOrder(odoo, poId, po.get('createdBy'));
      await readTestPurchaseDocs(odoo, poId).catch((e) => console.warn('test po docs', poId, e && e.message));
    }
  }
  const b = backorders[0] || null;
  return { status: 'done', result: { pickingId, name: after.name, state: after.state, backorderId: b ? b.id : null, backorderName: b ? b.name : null, photosFailed: pics.failed, receipt: true } };
}

/**
 * Returns goods of a validated receipt to the vendor on the TEST database
 * (warehouse supervisors, 2026-12-17): Odoo's return wizard with the typed
 * quantities and `to_refund` (the PO's received quantity goes down, user),
 * the reason as the return's note, then the return is validated at once.
 */
async function runReturnCommand(cmd) {
  const db = admin.firestore();
  if (cmd.target !== 'test') throw new Error('Only the test database can be written for now');
  const me = await db.doc(`users/${cmd.byId}`).get();
  if (!me.exists || me.get('active') !== true) throw new Error('Not allowed');
  const developer = odooViewerDoc(me);
  if (!receiving.mayReceive({ developer, access: me.get('erpAccess') || {} })) throw new Error('You may not return goods (ERP access)');
  const photos = receiving.checkPhotos(cmd.photos, cmd.byId);
  const pickingId = Number(cmd.pickingId);
  if (!Number.isInteger(pickingId)) throw new Error('Receipt not found');
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
  const [p] = await odoo.call('stock.picking', 'search_read', [[
    ['id', '=', pickingId], ['picking_type_code', '=', 'incoming'], ['company_id', 'in', ALLOWED_COMPANY_IDS],
  ]], { fields: ['name', 'state', 'move_ids', 'purchase_id', 'picking_type_id'], limit: 1, context: WRITE_CTX });
  if (!p) throw new Error('Receipt not found in Odoo');
  await requireOwnWarehouse(odoo, me, developer, p.picking_type_id);
  if (p.state !== 'done') throw new Error('Only received goods can be returned');
  const moves = (await odoo.call('stock.move', 'read', [p.move_ids, ['quantity', 'state']], { context: WRITE_CTX }))
    .filter((m) => m.state === 'done');
  const left = receiving.returnable(moves.map((m) => ({ id: m.id, received: Number(m.quantity) || 0 })), await returnedBefore(odoo, moves.map((m) => m.id)));
  const want = receiving.checkReturn(cmd, left);
  const ctx = { ...WRITE_CTX, active_id: pickingId, active_ids: [pickingId], active_model: 'stock.picking' };
  const wizardId = await odoo.create('stock.return.picking', { picking_id: pickingId }, ctx);
  const wl = await odoo.call('stock.return.picking.line', 'search_read', [[['wizard_id', '=', wizardId]]], { fields: ['move_id'], context: WRITE_CTX });
  const qtyOf = new Map(want.lines.map((l) => [l.moveId, l.qty]));
  await odoo.write('stock.return.picking', [wizardId], {
    product_return_moves: wl.map((l) => [1, l.id, { quantity: qtyOf.get(Array.isArray(l.move_id) ? l.move_id[0] : null) || 0, to_refund: true }]),
  }, ctx);
  const res = await odoo.action('stock.return.picking', 'action_create_returns', [wizardId], ctx);
  let returnId = res && Number.isInteger(res.res_id) ? res.res_id : null;
  if (!returnId) {
    const [r] = await odoo.call('stock.picking', 'search_read', [[['return_id', '=', pickingId]]], { fields: ['id'], order: 'id desc', limit: 1, context: WRITE_CTX });
    returnId = r ? r.id : null;
  }
  if (!returnId) throw new Error('Odoo did not make the return');
  const byName = String(me.get('name') || '');
  await odoo.write('stock.picking', [returnId], { note: quotes.textToHtml(receiving.returnNoteText(want.reason, want.note, byName)) }, WRITE_CTX);
  // Send it now: reserve, every line as asked, validate (no backorder).
  await odoo.action('stock.picking', 'action_assign', [returnId], WRITE_CTX).catch((e) => console.warn('return assign', returnId, e && e.message));
  const [rp] = await odoo.call('stock.picking', 'read', [[returnId], ['move_ids']], { context: WRITE_CTX });
  const rmoves = await odoo.call('stock.move', 'read', [rp.move_ids, ['product_uom_qty', 'state']], { context: WRITE_CTX });
  for (const m of rmoves) {
    if (m.state === 'cancel') continue;
    await odoo.write('stock.move', [m.id], { quantity: Number(m.product_uom_qty) || 0, picked: true }, WRITE_CTX);
  }
  const vres = await odoo.action('stock.picking', 'button_validate', [returnId], receiving.validateContext(WRITE_CTX, returnId, false));
  const [after] = await odoo.call('stock.picking', 'read', [[returnId], ['name', 'state']], { context: WRITE_CTX });
  const reason = { returnReason: want.reason, returnNote: want.note, returnedBy: cmd.byId };
  await saveTestReceipts(odoo, [pickingId, returnId], new Map([[returnId, reason]]));
  await attachReceivePhotos(odoo, returnId, photos, cmd.byId, 'returned')
    .catch((e) => console.warn('return photos', returnId, e && e.message));
  const poId = Array.isArray(p.purchase_id) ? p.purchase_id[0] : null;
  if (poId) {
    const po = await db.doc(`erp_test_purchase_orders/${poId}`).get();
    if (po.exists) {
      await readTestPurchaseOrder(odoo, poId, po.get('createdBy'));
      await readTestPurchaseDocs(odoo, poId).catch((e) => console.warn('test po docs', poId, e && e.message));
    }
  }
  if (!after || after.state !== 'done') {
    const asks = vres && typeof vres === 'object' && vres.res_model ? ` (Odoo asks: ${vres.res_model})` : '';
    throw new Error(`The return ${after ? after.name : ''} was made but not sent – check it in Odoo${asks}`);
  }
  return { status: 'done', result: { pickingId, returnId, returnName: after.name, name: p.name, state: after.state, receipt: true } };
}

/** Open receipts (waiting / ready) of the TEST database for the "Receive
 *  goods" list, read when the list opens (≤ once a minute unless refresh);
 *  receipts saved before that aren't open any more are read again (done /
 *  cancelled in Odoo). Stock or Purchasing "all". Read only. */
exports.odooTestOpenReceipts = onCall(
  { timeoutSeconds: 120, memory: '512MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    const c = await erpCaller(req);
    if (c.level('stock') !== 'all' && c.level('purchasing') !== 'all') throw new HttpsError('permission-denied', 'Not allowed');
    const db = admin.firestore();
    const meta = db.doc('erp_meta/testReceipts');
    const at = Number((await meta.get()).get('at') || 0);
    if (req.data?.refresh !== true && Date.now() - at < 60 * 1000) return { fresh: true };
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    const open = await odoo.call('stock.picking', 'search_read', [[
      ['picking_type_code', '=', 'incoming'], ['company_id', 'in', ALLOWED_COMPANY_IDS], ['state', 'in', receiving.OPEN_STATES],
    ]], { fields: ['id'], context: WRITE_CTX });
    // Received in the last 30 days too (the "Received" view: return goods).
    const since = new Date(Date.now() - 30 * 24 * 3600 * 1000).toISOString().slice(0, 19).replace('T', ' ');
    const done = await odoo.call('stock.picking', 'search_read', [[
      ['picking_type_code', '=', 'incoming'], ['company_id', 'in', ALLOWED_COMPANY_IDS], ['state', '=', 'done'], ['date_done', '>=', since],
    ]], { fields: ['id'], context: WRITE_CTX });
    const ids = new Set([...open.map((r) => r.id), ...done.map((r) => r.id)]);
    const saved = await db.collection('erp_test_receipts').where('state', 'in', receiving.OPEN_STATES).get();
    for (const d of saved.docs) ids.add(Number(d.id));
    const docs = await saveTestReceipts(odoo, [...ids]);
    await meta.set({ at: Date.now() });
    return { open: docs.filter((d) => receiving.OPEN_STATES.includes(d.state)).length };
  },
);

/** Re-reads a test RFQ / PO (when it changed in Odoo) and its receipts / bills
 *  when its page opens: those are validated / made in Odoo, not from WPC. At
 *  most once a minute per order unless [refresh]. Purchasing "all". Read only. */
exports.odooTestPurchaseDocs = onCall(
  { timeoutSeconds: 120, memory: '512MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    const orderId = Number(req.data?.orderId);
    if (!Number.isInteger(orderId)) throw new HttpsError('invalid-argument', 'orderId');
    await requireErp(req, 'purchasing', 'all');
    const doc = (await admin.firestore().doc(`erp_test_purchase_orders/${orderId}`).get()).data();
    if (!doc) throw new HttpsError('not-found', 'Purchase order not found');
    if (req.data?.refresh !== true && Date.now() - Number(doc.docsAt || 0) < 60 * 1000) return { fresh: true };
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    const [po] = await odoo.call('purchase.order', 'read', [[orderId], ['write_date']], { context: WRITE_CTX });
    if (!po) throw new HttpsError('not-found', 'Purchase order not found in Odoo');
    if (po.write_date !== doc.writeDate) await readTestPurchaseOrder(odoo, orderId, doc.createdBy);
    const r = await readTestPurchaseDocs(odoo, orderId);
    return { receipts: r ? r.receiptIds.length : 0, bills: r ? r.billIds.length : 0 };
  },
);

async function runPurchaseCommand(cmd) {
  const db = admin.firestore();
  if (cmd.target !== 'test') throw new Error('Only the test database can be written for now');
  const me = await db.doc(`users/${cmd.byId}`).get();
  if (!me.exists || me.get('active') !== true) throw new Error('Not allowed');
  const developer = odooViewerDoc(me);
  if (!purchases.mayBuy({ developer, access: me.get('erpAccess') || {} })) throw new Error('You may not create purchase orders (ERP access)');
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });

  if (cmd.kind === purchases.MINMAX_KIND) {
    const items = purchases.checkMinMax(cmd.items);
    const settings = (await db.doc('settings/reorder').get()).data() || {};
    const warehouseId = Number.isInteger(settings.warehouseId) ? settings.warehouseId : 9;
    const [wh] = await odoo.call('stock.warehouse', 'read', [[warehouseId], ['name', 'lot_stock_id', 'company_id']], { context: WRITE_CTX });
    const companyId = wh && Array.isArray(wh.company_id) ? wh.company_id[0] : null;
    if (!wh || !ALLOWED_COMPANY_IDS.includes(companyId)) throw new Error('Replenishment warehouse not found');
    const found = await odoo.call('stock.warehouse.orderpoint', 'search_read', [[
      ['warehouse_id', '=', warehouseId], ['product_id', 'in', items.map((i) => i.productId)], ['active', '=', true],
    ]], { fields: ['product_id', 'product_min_qty', 'product_max_qty'], order: 'id', context: WRITE_CTX });
    const plan = purchases.planMinMax(items, found.map((r) => ({
      id: r.id, productId: r.product_id[0], min: Number(r.product_min_qty) || 0, max: Number(r.product_max_qty) || 0,
    })));
    for (const w of plan.writes) {
      await odoo.write('stock.warehouse.orderpoint', [w.id], { product_min_qty: w.min, product_max_qty: w.max }, WRITE_CTX);
    }
    const failed = [];
    for (const c of plan.creates) {
      try {
        await odoo.create('stock.warehouse.orderpoint', {
          product_id: c.productId, warehouse_id: warehouseId, location_id: wh.lot_stock_id[0], company_id: companyId,
          product_min_qty: c.min, product_max_qty: c.max, trigger: 'manual',
        }, WRITE_CTX);
      } catch (e) {
        failed.push(c.productId);
        console.warn('minmax create', c.productId, e && e.message);
      }
    }
    // What was applied on the test DB, shown next to the live values.
    const at = Date.now();
    const applied = {};
    for (const it of items) if (!failed.includes(it.productId)) applied[it.productId] = { min: it.min, max: it.max, at, byId: cmd.byId };
    await db.doc('erp_meta/reorderTest').set({ warehouseId, applied }, { merge: true });
    return {
      status: 'done',
      result: { updated: plan.writes.length, created: plan.creates.length - failed.length, unchanged: plan.unchanged, failed: failed.length, warehouseId },
    };
  }

  if (cmd.kind === 'po.create') {
    const buyerId = me.get('odooUserId') ?? null;
    const termId = await vendorTermFor(odoo, cmd.partnerId, cmd.companyId).catch(() => null);
    const id = await odoo.create('purchase.order', purchases.poCreateVals(cmd, { buyerId, termId }), WRITE_CTX);
    await ensurePortalLink(odoo, id, 'purchase.order').catch((e) => console.warn('po portal link', id, e && e.message));
    const doc = await readTestPurchaseOrder(odoo, id, cmd.byId);
    return { status: 'done', result: { orderId: id, name: doc.name, state: doc.state, total: doc.total, purchase: true } };
  }

  const orderId = Number(cmd.orderId);
  const snap = await db.doc(`erp_test_purchase_orders/${orderId}`).get();
  if (!Number.isInteger(orderId) || !snap.exists) throw new Error('Purchase order not found');
  const [cur] = await odoo.call('purchase.order', 'read', [[orderId], ['state', 'write_date']], { context: WRITE_CTX });
  if (!cur) throw new Error('Purchase order not found in Odoo');
  if (cmd.baseWriteDate && cur.write_date !== cmd.baseWriteDate) {
    const doc = await readTestPurchaseOrder(odoo, orderId, cmd.byId);
    return { status: 'conflict', result: { orderId, name: doc.name, state: doc.state, writeDate: cur.write_date, purchase: true } };
  }
  if (!purchases.poStateAllows(cmd.kind, cur.state)) throw new Error(`Not possible while the order is "${cur.state}"`);
  if (cmd.kind === 'po.update') {
    const lines = await odoo.call('purchase.order.line', 'search_read',
      [[['order_id', '=', orderId]]], { fields: ['id', 'display_type'], context: WRITE_CTX });
    const existing = lines.map((l) => ({
      id: l.id, kind: l.display_type === 'line_section' ? 'section' : l.display_type === 'line_note' ? 'note' : null,
    }));
    await odoo.write('purchase.order', [orderId], purchases.poUpdateVals(cmd, existing), WRITE_CTX);
  } else {
    await odoo.action('purchase.order', purchases.PO_ACTION_OF[cmd.kind], [orderId], WRITE_CTX);
  }
  const doc = await readTestPurchaseOrder(odoo, orderId, cmd.byId);
  // Confirm makes the receipt; cancel / draft change it.
  if (cmd.kind !== 'po.update') await readTestPurchaseDocs(odoo, orderId).catch((e) => console.warn('test po docs', orderId, e && e.message));
  return { status: 'done', result: { orderId, name: doc.name, state: doc.state, total: doc.total, purchase: true } };
}

// Vendors and vendor bills from WPC (2026-12-18), TEST database only, same
// queue. Pure parts: odooVendors.js / odooBills.js (node tested).
const vendors = require('./odooVendors');
/** Storage folder of files added to vendor bills (= storage.rules). */
const BILL_FILES_FOLDER = 'erp_bill_files';
const bills = require('./odooBills');

/** The command's author, checked like the other purchasing commands. */
async function purchaseCaller(cmd) {
  if (cmd.target !== 'test') throw new Error('Only the test database can be written for now');
  const me = await admin.firestore().doc(`users/${cmd.byId}`).get();
  if (!me.exists || me.get('active') !== true) throw new Error('Not allowed');
  return { me, developer: odooViewerDoc(me), access: me.get('erpAccess') || {} };
}

const VENDOR_READ = ['name', 'is_company', 'vat', 'company_registry', 'phone', 'mobile', 'email', 'street', 'city', 'country_id',
  'property_purchase_currency_id', 'comment', 'supplier_rank', 'active', 'write_date', 'bank_ids'];

/** Context with [companyId] first (company-dependent values: payment terms). */
const companyCtx = (companyId) => ({ ...WRITE_CTX, allowed_company_ids: [companyId, ...ALLOWED_COMPANY_IDS.filter((c) => c !== companyId)] });

/** A vendor's payment terms (id) for [companyId] on the test DB, or null. */
async function vendorTermFor(odoo, partnerId, companyId) {
  if (!Number.isInteger(Number(partnerId)) || !ALLOWED_COMPANY_IDS.includes(Number(companyId))) return null;
  const [p] = await odoo.call('res.partner', 'read', [[Number(partnerId)], ['property_supplier_payment_term_id']], { context: companyCtx(Number(companyId)) });
  return p && Array.isArray(p.property_supplier_payment_term_id) ? p.property_supplier_payment_term_id[0] : null;
}

/** Reads a vendor made in WPC from the test DB into `erp_test_vendors/{id}`. */
async function readTestVendor(odoo, id, createdBy) {
  const [p] = await odoo.call('res.partner', 'read', [[id], VENDOR_READ], { context: WRITE_CTX });
  if (!p) throw new Error('Vendor not found in Odoo');
  const countryId = Array.isArray(p.country_id) ? p.country_id[0] : null;
  let countryCode = '';
  if (countryId) {
    const [c] = await odoo.call('res.country', 'read', [[countryId], ['code']]);
    countryCode = c ? String(c.code || '') : '';
  }
  const ref = admin.firestore().doc(`erp_test_vendors/${id}`);
  const old = (await ref.get()).data() || {};
  const s = (v) => (typeof v === 'string' ? v : '');
  // Payment terms per company.
  const paymentTerms = {};
  for (const c of ALLOWED_COMPANY_IDS) {
    const [t] = await odoo.call('res.partner', 'read', [[id], ['property_supplier_payment_term_id']], { context: companyCtx(c) });
    const term = t && t.property_supplier_payment_term_id;
    paymentTerms[String(c)] = Array.isArray(term) ? { id: term[0], name: term[1] } : null;
  }
  // The bank account WPC added (else the first one).
  let bank = null;
  const bankIds = Array.isArray(p.bank_ids) ? p.bank_ids : [];
  const bankId = bankIds.includes(old.bank && old.bank.id) ? old.bank.id : bankIds[0];
  if (bankId) {
    const [b] = await odoo.call('res.partner.bank', 'read', [[bankId], ['acc_number', 'acc_holder_name', 'bank_id']], { context: WRITE_CTX });
    if (b) {
      let bic = '';
      if (Array.isArray(b.bank_id)) {
        const [rb] = await odoo.call('res.bank', 'read', [[b.bank_id[0]], ['name', 'bic']]);
        bic = rb ? s(rb.bic) : '';
      }
      bank = { id: b.id, account: s(b.acc_number), holder: s(b.acc_holder_name), bankName: Array.isArray(b.bank_id) ? String(b.bank_id[1]).replace(/ - [A-Z0-9]{8,11}$/, '') : '', bic };
    }
  }
  const doc = {
    id, name: s(p.name), isCompany: p.is_company === true, vat: s(p.vat), cr: s(p.company_registry), phone: s(p.phone),
    mobile: s(p.mobile), email: s(p.email), street: s(p.street), city: s(p.city),
    country: Array.isArray(p.country_id) ? p.country_id[1] : '', countryCode,
    currency: Array.isArray(p.property_purchase_currency_id) ? p.property_purchase_currency_id[1] : '',
    notes: quotes.htmlToText(p.comment), active: p.active !== false, writeDate: s(p.write_date) || null, bank, paymentTerms,
    bankCount: bankIds.length, test: true, createdBy: old.createdBy || createdBy, createdAt: old.createdAt || Date.now(), gone: false, syncedAt: Date.now(),
  };
  await ref.set(doc);
  return doc;
}

async function runVendorCommand(cmd) {
  const { me, developer, access } = await purchaseCaller(cmd);
  if (!purchases.mayBuy({ developer, access })) throw new Error('You may not add vendors (ERP access: Purchase orders)');
  const db = admin.firestore();
  const v = vendors.checkVendor(cmd.vendor);
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
  let selfId = null;
  if (cmd.kind === 'vendor.update') {
    selfId = Number(cmd.partnerId);
    const snap = await db.doc(`erp_test_vendors/${selfId}`).get();
    if (!Number.isInteger(selfId) || !snap.exists) throw new Error('Only vendors added in WPC can be changed here');
    const [cur] = await odoo.call('res.partner', 'read', [[selfId], ['write_date']], { context: WRITE_CTX });
    if (!cur) throw new Error('Vendor not found in Odoo');
    if (cmd.baseWriteDate && cur.write_date !== cmd.baseWriteDate) {
      const doc = await readTestVendor(odoo, selfId, cmd.byId);
      return { status: 'conflict', result: { vendorId: selfId, name: doc.name, writeDate: cur.write_date, vendor: true } };
    }
  }
  // Never a duplicate: same VAT / CR / name as any active contact.
  const or = [['name', 'ilike', vendors.searchWord(v.name)]];
  if (v.vat) or.push(['vat', 'ilike', v.vat]);
  if (v.cr) or.push(['company_registry', '=', v.cr]);
  const domain = [...Array(or.length - 1).fill('|'), ...or];
  const found = await odoo.call('res.partner', 'search_read', [domain], { fields: ['name', 'vat', 'company_registry'], limit: 300, context: WRITE_CTX });
  const dup = vendors.findDuplicate(v, found.map((r) => ({ id: r.id, name: r.name, vat: r.vat || '', cr: r.company_registry || '' })), { selfId });
  if (dup) {
    const why = { vat: 'the same VAT number', cr: 'the same CR number', name: 'the same name' }[dup.why];
    throw new Error(`"${dup.name}" (Odoo #${dup.id}) already has ${why} – use it instead`);
  }
  let countryId = null;
  if (v.country) {
    const [c] = await odoo.call('res.country', 'search_read', [[['code', '=', v.country]]], { fields: ['id'], limit: 1 });
    if (!c) throw new Error('Country not found in Odoo');
    countryId = c.id;
  }
  let currencyId = null;
  if (v.currency) {
    const [c] = await odoo.call('res.currency', 'search_read', [[['name', '=', v.currency]]], { fields: ['id'], limit: 1 });
    if (!c) throw new Error('Currency not found in Odoo');
    currencyId = c.id;
  }
  // Payment terms must be terms of that company.
  const termIds = Object.values(v.paymentTerms).filter((t) => t);
  if (termIds.length) {
    const terms = await odoo.call('account.payment.term', 'search_read', [[['id', 'in', termIds]]], { fields: ['company_id'], context: WRITE_CTX });
    for (const [c, t] of Object.entries(v.paymentTerms)) {
      if (!t) continue;
      const term = terms.find((x) => x.id === t);
      if (!term || (Array.isArray(term.company_id) && term.company_id[0] !== Number(c))) throw new Error('Those payment terms aren\'t terms of that company in Odoo');
    }
  }
  // Bank account: never one that belongs to another contact; the bank found by
  // SWIFT, else by name, else added to Odoo's banks.
  let bankVals = null;
  let bankId = null;
  if (v.bank) {
    const same = await odoo.call('res.partner.bank', 'search_read', [[['sanitized_acc_number', '=', v.bank.account]]],
      { fields: ['partner_id'], context: { ...WRITE_CTX, active_test: false } });
    const other = same.find((b) => !Array.isArray(b.partner_id) || b.partner_id[0] !== selfId);
    if (other) throw new Error(`This bank account already belongs to "${Array.isArray(other.partner_id) ? other.partner_id[1] : '?'}" in Odoo – check the number`);
    let resBank = null;
    if (v.bank.bic) [resBank] = await odoo.call('res.bank', 'search_read', [[['bic', '=ilike', v.bank.bic]]], { fields: ['id'], limit: 1 });
    if (!resBank && v.bank.bankName) [resBank] = await odoo.call('res.bank', 'search_read', [[['name', '=ilike', v.bank.bankName]]], { fields: ['id'], limit: 1 });
    let resBankId = resBank ? resBank.id : null;
    if (!resBankId && v.bank.bankName) {
      resBankId = await odoo.create('res.bank', { name: v.bank.bankName, bic: v.bank.bic || false, country: countryId || false }, WRITE_CTX);
    }
    bankVals = { acc_number: v.bank.account, acc_holder_name: v.bank.holder, bank_id: resBankId || false };
    if (selfId) {
      const old = (await db.doc(`erp_test_vendors/${selfId}`).get()).get('bank');
      const [cur] = await odoo.call('res.partner', 'read', [[selfId], ['bank_ids']], { context: WRITE_CTX });
      if (old && old.id && cur && (cur.bank_ids || []).includes(old.id)) bankId = old.id;
      else if (cur && (cur.bank_ids || []).length) bankId = cur.bank_ids[0];
    }
  }
  let id = selfId;
  if (cmd.kind === 'vendor.create') {
    id = await odoo.create('res.partner', vendors.vendorVals(v, { countryId, currencyId, bankVals }), WRITE_CTX);
  } else {
    await odoo.write('res.partner', [id], vendors.vendorVals(v, { countryId, currencyId, create: false, bankVals, bankId }), WRITE_CTX);
  }
  // Payment terms: one write per company (company-dependent in Odoo).
  for (const [c, termId] of Object.entries(v.paymentTerms)) {
    await odoo.write('res.partner', [id], { property_supplier_payment_term_id: termId || false }, companyCtx(Number(c)));
  }
  const doc = await readTestVendor(odoo, id, me.id);
  return { status: 'done', result: { vendorId: id, name: doc.name, vendor: true } };
}

/** Reads one test vendor bill into `erp_test_vendor_bills` (+ lines). */
async function readTestBill(odoo, billId, { createdBy = null, testOrderId = null } = {}) {
  const { rows, extra: x } = await readVendorBills(odoo, { ids: [billId] });
  const db = admin.firestore();
  const ref = db.doc(`erp_test_vendor_bills/${billId}`);
  if (!rows.length) {
    await ref.set({ gone: true }, { merge: true });
    throw new Error('Bill not found in Odoo');
  }
  const out = toVendorBillDocs(rows[0], x);
  const old = (await ref.get()).data() || {};
  const [mv] = await odoo.call('account.move', 'read', [[billId], ['reversed_entry_id', 'invoice_payment_term_id', 'invoice_payments_widget']],
    { context: WRITE_CTX });
  const m2 = (v) => (Array.isArray(v) ? v : null);
  const doc = {
    ...out.doc, test: true, gone: false, syncedAt: Date.now(), files: [], fileCount: 0,
    testOrderId: old.testOrderId || testOrderId || null, createdBy: old.createdBy || createdBy || null,
    // Files added from WPC (kept: the read above doesn't carry them).
    photos: Array.isArray(old.photos) ? old.photos : [],
    reversedId: mv && m2(mv.reversed_entry_id) ? mv.reversed_entry_id[0] : null,
    reversedName: mv && m2(mv.reversed_entry_id) ? String(mv.reversed_entry_id[1]).replace(/ \(.*\)$/, '') : null,
    paymentTerm: mv && m2(mv.invoice_payment_term_id) ? mv.invoice_payment_term_id[1] : null,
    // Payments and credit notes matched to it (2026-12-19).
    payments: vendorPay.billPayments(mv && mv.invoice_payments_widget),
  };
  await ref.set(doc);
  await db.doc(`erp_test_vendor_bill_lines/${billId}`).set({ ...out.detail });
  return doc;
}

async function runBillCommand(cmd) {
  const { me, developer, access } = await purchaseCaller(cmd);
  if (!bills.mayBill({ developer, access })) throw new Error('You may not enter vendor bills (ERP access: Vendor bills)');
  const db = admin.firestore();
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
  const billerId = me.get('odooUserId') ?? null;
  const files = receiving.checkPhotos(cmd.photos, cmd.byId, { folder: BILL_FILES_FOLDER, required: cmd.kind === 'bill.files' });

  if (cmd.kind === 'bill.create') {
    let order = null;
    const poLines = new Map();
    let source = null;
    const sourceLines = new Map();
    let vendorTermId = null;
    let testOrderId = null;
    let ctx = WRITE_CTX;
    if (cmd.orderId != null) {
      const orderId = Number(cmd.orderId);
      if (!Number.isInteger(orderId) || !(await db.doc(`erp_test_purchase_orders/${orderId}`).get()).exists) throw new Error('Purchase order not found');
      [order] = await odoo.call('purchase.order', 'read', [[orderId], ['name', 'state', 'partner_id', 'company_id', 'currency_id',
        'fiscal_position_id', 'payment_term_id']], { context: WRITE_CTX });
      if (!order) throw new Error('Purchase order not found in Odoo');
      const lines = await odoo.call('purchase.order.line', 'search_read', [[['order_id', '=', orderId]]],
        { fields: ['name', 'product_id', 'product_uom', 'taxes_id', 'discount', 'display_type'], context: WRITE_CTX });
      for (const l of lines) poLines.set(l.id, l);
      testOrderId = order.id;
    } else if (cmd.reversedId != null) {
      // Credit note of a bill (only bills WPC knows on the test DB).
      const sourceId = Number(cmd.reversedId);
      const snap = Number.isInteger(sourceId) ? await db.doc(`erp_test_vendor_bills/${sourceId}`).get() : null;
      if (!snap || !snap.exists) throw new Error('Bill not found');
      [source] = await odoo.call('account.move', 'read', [[sourceId], ['name', 'move_type', 'state', 'partner_id', 'company_id', 'currency_id',
        'fiscal_position_id', 'invoice_payment_term_id', 'invoice_origin']], { context: WRITE_CTX });
      if (!source) throw new Error('Bill not found in Odoo');
      const lines = await odoo.call('account.move.line', 'search_read', [[['move_id', '=', sourceId], ['display_type', '=', 'product']]],
        { fields: ['name', 'product_id', 'quantity', 'product_uom_id', 'tax_ids', 'discount', 'purchase_line_id'], context: WRITE_CTX });
      for (const l of lines) sourceLines.set(l.id, l);
      testOrderId = snap.get('testOrderId') || null;
    } else if (Number.isInteger(cmd.partnerId) && ALLOWED_COMPANY_IDS.includes(cmd.companyId)) {
      vendorTermId = await vendorTermFor(odoo, cmd.partnerId, cmd.companyId);
    }
    const vals = bills.billCreateVals(cmd, { order, poLines, source, sourceLines, billerId, vendorTermId });
    await flagLandedLines(odoo, vals);
    // The bill's company first, so Odoo picks its Vendor Bills journal.
    ctx = { ...companyCtx(vals.company_id), default_move_type: vals.move_type };
    const id = await odoo.create('account.move', vals, ctx);
    let postError = null;
    if (cmd.post === true) {
      // Saved as a draft whatever happens; a refused confirm is reported.
      try {
        await odoo.action('account.move', 'action_post', [id], ctx);
      } catch (e) {
        postError = bills.billRightsText(e && e.message ? e.message : e).slice(0, 300);
      }
    }
    // Files go on before reading it back (they're listed on the doc).
    const attached = await attachFiles(odoo, { model: 'account.move', resId: id, docPath: `erp_test_vendor_bills/${id}`, ctx }, files, cmd.byId, 'added');
    if (testOrderId) {
      await readTestPurchaseOrder(odoo, testOrderId, cmd.byId).catch((e) => console.warn('test po', testOrderId, e && e.message));
      await readTestPurchaseDocs(odoo, testOrderId).catch((e) => console.warn('test po docs', testOrderId, e && e.message));
    }
    const doc = await readTestBill(odoo, id, { createdBy: cmd.byId, testOrderId });
    return {
      status: 'done',
      result: {
        billId: id, name: doc.name, state: doc.state, total: doc.total, refund: doc.refund === true, bill: true,
        ...(postError ? { postError } : {}), ...(attached.failed ? { filesFailed: attached.failed } : {}),
      },
    };
  }

  const billId = Number(cmd.billId);
  const snap = await db.doc(`erp_test_vendor_bills/${billId}`).get();
  if (!Number.isInteger(billId) || !snap.exists) throw new Error('Bill not found');
  const [cur] = await odoo.call('account.move', 'read', [[billId], ['move_type', 'state', 'payment_state', 'write_date',
    'invoice_payment_term_id', 'company_id']], { context: WRITE_CTX });
  if (!cur) throw new Error('Bill not found in Odoo');
  if (!bills.MOVE_TYPES.includes(cur.move_type)) throw new Error('Only vendor bills and credit notes can be changed here');
  const testOrderId = snap.get('testOrderId') || null;
  if (cmd.baseWriteDate && cur.write_date !== cmd.baseWriteDate) {
    const doc = await readTestBill(odoo, billId, { createdBy: cmd.byId });
    return { status: 'conflict', result: { billId, name: doc.name, state: doc.state, writeDate: cur.write_date, bill: true } };
  }
  if (!bills.billStateAllows(cmd.kind, cur.state, cur.payment_state)) throw new Error(`Not possible while the bill is "${cur.state}" (${cur.payment_state})`);
  const companyId = Array.isArray(cur.company_id) ? cur.company_id[0] : 1;
  const ctx = companyCtx(companyId);
  if (cmd.kind === 'bill.files') {
    const r = await attachFiles(odoo, { model: 'account.move', resId: billId, docPath: `erp_test_vendor_bills/${billId}`, ctx }, files, cmd.byId, 'added');
    if (!r.attached) throw new Error('The files could not be attached in Odoo');
    const doc = await readTestBill(odoo, billId, { createdBy: cmd.byId });
    return { status: 'done', result: { billId, name: doc.name, state: doc.state, attached: r.attached, failed: r.failed, bill: true } };
  }
  if (cmd.kind === 'bill.update') {
    const lines = await odoo.call('account.move.line', 'search_read', [[['move_id', '=', billId], ['display_type', '=', 'product']]],
      { fields: ['id'], context: ctx });
    const vals = bills.billUpdateVals(cmd, lines.map((l) => l.id), { hasTerms: !!cur.invoice_payment_term_id });
    await flagLandedLines(odoo, vals);
    await odoo.write('account.move', [billId], vals, ctx);
    await attachFiles(odoo, { model: 'account.move', resId: billId, docPath: `erp_test_vendor_bills/${billId}`, ctx }, files, cmd.byId, 'added');
  } else {
    await odoo.action('account.move', bills.BILL_ACTION_OF[cmd.kind], [billId], ctx)
      .catch((e) => { throw new Error(bills.billRightsText(e && e.message ? e.message : e)); });
  }
  // Billed quantities on the order change too.
  if (testOrderId) {
    await readTestPurchaseOrder(odoo, testOrderId, cmd.byId).catch((e) => console.warn('test po', testOrderId, e && e.message));
    await readTestPurchaseDocs(odoo, testOrderId).catch((e) => console.warn('test po docs', testOrderId, e && e.message));
  }
  const doc = await readTestBill(odoo, billId, { createdBy: cmd.byId });
  return { status: 'done', result: { billId, name: doc.name, state: doc.state, total: doc.total, bill: true } };
}

/**
 * Ticks Odoo's "landed cost" flag on new bill lines whose product is a
 * landed-cost product (Customs, Freight, …), as Odoo's own bill form does
 * (2026-12-19): the bill can then make its landed cost.
 */
async function flagLandedLines(odoo, vals) {
  const cmds = (vals.invoice_line_ids || []).filter((c) => Array.isArray(c) && (c[0] === 0 || c[0] === 1) && c[2] && Number.isInteger(c[2].product_id));
  if (!cmds.length) return;
  const ids = [...new Set(cmds.map((c) => c[2].product_id))];
  const rows = await odoo.call('product.product', 'read', [ids, ['landed_cost_ok']], { context: WRITE_CTX });
  const landed = new Set(rows.filter((r) => r.landed_cost_ok).map((r) => r.id));
  for (const c of cmds) c[2].is_landed_costs_line = landed.has(c[2].product_id);
}

// Landed costs from WPC on the TEST database (2026-12-19, user: "we can build
// the landed cost now"; Odoo's own flow, see odooLanded.js). Read back into
// `erp_test_landed_costs/{id}` (live mirror shape + `adjustments` {product,
// qty, added} per product, test, createdBy) and the stock values before /
// after into `erp_test_landed_values/{id}` (product costs: costs switch).
const landedCosts = require('./odooLanded');
const { LC_FIELDS, LC_LINE_FIELDS, toLandedCostDocs } = require('./odooSync/purchase');

async function readTestLanded(odoo, id, { createdBy = null } = {}) {
  const db = admin.firestore();
  const ref = db.doc(`erp_test_landed_costs/${id}`);
  const [c] = await odoo.call('stock.landed.cost', 'read', [[id], LC_FIELDS], { context: WRITE_CTX });
  if (!c) {
    await ref.set({ gone: true }, { merge: true });
    throw new Error('Landed cost not found in Odoo');
  }
  const lines = c.cost_lines.length
    ? await odoo.call('stock.landed.cost.lines', 'read', [c.cost_lines, [...LC_LINE_FIELDS, 'account_id']], { context: WRITE_CTX })
    : [];
  const poIds = [...new Set([...(c.x_studio_purchase_orders || []), Array.isArray(c.x_studio_purchase_order) ? c.x_studio_purchase_order[0] : null].filter(Boolean))];
  const names = async (model, list) => new Map(list.length
    ? (await odoo.call(model, 'read', [list, ['name']], { context: WRITE_CTX })).map((r) => [r.id, String(r.name || '')])
    : []);
  const out = toLandedCostDocs(c, {
    lines: new Map([[id, lines]]), poNames: await names('purchase.order', poIds), receiptNames: await names('stock.picking', c.picking_ids || []),
  });
  const adj = await odoo.call('stock.valuation.adjustment.lines', 'search_read', [[['cost_id', '=', id]]],
    { fields: ['product_id', 'quantity', 'former_cost', 'additional_landed_cost', 'final_cost'], context: WRITE_CTX });
  const byProduct = new Map();
  for (const a of adj) {
    const pid = Array.isArray(a.product_id) ? a.product_id[0] : 0;
    const row = byProduct.get(pid) || { productId: pid, product: Array.isArray(a.product_id) ? String(a.product_id[1]) : '', qty: 0, added: 0, former: 0, final: 0, seen: new Set() };
    // One adjustment line per product AND cost line: quantity / former cost once.
    const key = `${a.quantity}|${a.former_cost}`;
    if (!row.seen.has(key)) { row.qty += Number(a.quantity) || 0; row.former += Number(a.former_cost) || 0; row.seen.add(key); }
    row.added += Number(a.additional_landed_cost) || 0;
    byProduct.set(pid, row);
  }
  const r2 = (x) => Math.round(x * 100) / 100;
  const rows = [...byProduct.values()].sort((a, b) => b.added - a.added);
  const old = (await ref.get()).data() || {};
  const doc = {
    ...out.doc,
    lines: out.doc.lines.map((l, i) => ({ ...l, productId: Array.isArray(lines[i] && lines[i].product_id) ? lines[i].product_id[0] : null })),
    adjustments: rows.map((r) => ({ productId: r.productId, product: r.product, qty: r2(r.qty), added: r2(r.added) })),
    computed: rows.length > 0,
    test: true, gone: false, syncedAt: Date.now(), createdBy: old.createdBy || createdBy || null,
  };
  await ref.set(doc);
  await db.doc(`erp_test_landed_values/${id}`).set({
    rows: rows.map((r) => ({ productId: r.productId, former: r2(r.former), final: r2(r.former + r.added) })), at: Date.now(),
  });
  return doc;
}

async function runLandedCommand(cmd) {
  const { developer, access } = await purchaseCaller(cmd);
  if (!landedCosts.mayLand({ developer, access })) throw new Error('You may not make landed costs (ERP access: Landed costs)');
  const db = admin.firestore();
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
  const fail = (e) => { throw new Error(landedCosts.landedErrorText(e && e.message ? e.message : e)); };
  // The transfers it goes on and their purchase orders.
  const receiptsOf = async (c, companyId) => {
    const pickings = await odoo.call('stock.picking', 'read', [c.receiptIds, ['name', 'state', 'picking_type_code', 'company_id', 'purchase_id']],
      { context: WRITE_CTX });
    return landedCosts.checkReceipts(c.receiptIds, pickings, companyId);
  };
  // Compute is Odoo's spread of the costs over the products; a refusal keeps the draft.
  const compute = async (id, ctx) => {
    try {
      await odoo.action('stock.landed.cost', 'compute_landed_cost', [id], ctx);
      return null;
    } catch (e) {
      return landedCosts.landedErrorText(e && e.message ? e.message : e).slice(0, 300);
    }
  };
  const rereadBill = async (billId) => {
    if (Number.isInteger(billId) && (await db.doc(`erp_test_vendor_bills/${billId}`).get()).exists) {
      await readTestBill(odoo, billId, {}).catch((e) => console.warn('test bill', billId, e && e.message));
    }
  };

  if (cmd.kind === 'landed.create') {
    const c = landedCosts.checkLanded(cmd);
    const billId = cmd.billId;
    if (!(await db.doc(`erp_test_vendor_bills/${billId}`).get()).exists) throw new Error('Bill not found');
    const [bill] = await odoo.call('account.move', 'read', [[billId], ['name', 'move_type', 'state', 'company_id', 'landed_costs_ids',
      'landed_costs_visible']], { context: WRITE_CTX });
    if (!bill) throw new Error('Bill not found in Odoo');
    if (bill.move_type !== 'in_invoice') throw new Error('Only vendor bills have landed costs');
    if (bill.state === 'cancel') throw new Error('The bill is cancelled');
    if (!bill.landed_costs_visible) {
      throw new Error((bill.landed_costs_ids || []).length ? 'This bill already has a landed cost' : 'This bill has no landed-cost lines (Customs, Freight, …)');
    }
    const companyId = Array.isArray(bill.company_id) ? bill.company_id[0] : 1;
    const poFromReceipts = await receiptsOf(c, companyId);
    const ctx = companyCtx(companyId);
    const action = await odoo.action('account.move', 'button_create_landed_costs', [billId], ctx).catch(fail);
    const id = action && action.res_id;
    if (!Number.isInteger(id)) throw new Error('Odoo made no landed cost');
    await odoo.write('stock.landed.cost', [id], landedCosts.landedWriteVals(c, { poIds: c.poIds.length ? c.poIds : poFromReceipts }), ctx).catch(fail);
    const computeError = await compute(id, ctx);
    const doc = await readTestLanded(odoo, id, { createdBy: cmd.byId });
    await rereadBill(billId);
    return { status: 'done', result: { landedId: id, name: doc.name, state: doc.state, landed: true, ...(computeError ? { computeError } : {}) } };
  }

  const landedId = Number(cmd.landedId);
  if (!Number.isInteger(landedId) || !(await db.doc(`erp_test_landed_costs/${landedId}`).get()).exists) throw new Error('Landed cost not found');
  const [cur] = await odoo.call('stock.landed.cost', 'read', [[landedId], ['state', 'write_date', 'company_id', 'cost_lines', 'vendor_bill_id']],
    { context: WRITE_CTX });
  if (!cur) throw new Error('Landed cost not found in Odoo');
  const billId = Array.isArray(cur.vendor_bill_id) ? cur.vendor_bill_id[0] : null;
  if (cmd.baseWriteDate && cur.write_date !== cmd.baseWriteDate) {
    const doc = await readTestLanded(odoo, landedId, {});
    return { status: 'conflict', result: { landedId, name: doc.name, state: doc.state, writeDate: cur.write_date, landed: true } };
  }
  if (!landedCosts.landedStateAllows(cmd.kind, cur.state)) throw new Error(`Not possible while the landed cost is "${cur.state}"`);
  const companyId = Array.isArray(cur.company_id) ? cur.company_id[0] : 1;
  const ctx = companyCtx(companyId);
  let computeError = null;
  if (cmd.kind === 'landed.update') {
    const c = landedCosts.checkLanded(cmd, { update: true });
    const poFromReceipts = await receiptsOf(c, companyId);
    await odoo.write('stock.landed.cost', [landedId], landedCosts.landedWriteVals(c, {
      poIds: c.poIds.length ? c.poIds : poFromReceipts, existingLines: cur.cost_lines,
    }), ctx).catch(fail);
    computeError = await compute(landedId, ctx);
  } else {
    await odoo.action('stock.landed.cost', landedCosts.LANDED_ACTION_OF[cmd.kind], [landedId], ctx).catch(fail);
  }
  const doc = await readTestLanded(odoo, landedId, {});
  await rereadBill(billId);
  return { status: 'done', result: { landedId, name: doc.name, state: doc.state, landed: true, ...(computeError ? { computeError } : {}) } };
}

// Vendor payments from WPC on the TEST database (2026-12-19, user: "follow
// the same process" as Odoo; see odooVendorPayments.js). Read back into
// `erp_test_vendor_payments/{id}`; the bills paid are read again.
const vendorPay = require('./odooVendorPayments');
const PAYMENT_READ = ['name', 'state', 'amount', 'currency_id', 'date', 'journal_id', 'payment_method_line_id', 'memo', 'partner_id',
  'company_id', 'reconciled_bill_ids', 'is_matched', 'is_reconciled', 'write_date'];

async function readTestPayment(odoo, id, { createdBy = null } = {}) {
  const db = admin.firestore();
  const ref = db.doc(`erp_test_vendor_payments/${id}`);
  const [p] = await odoo.call('account.payment', 'read', [[id], PAYMENT_READ], { context: WRITE_CTX });
  if (!p) {
    await ref.set({ gone: true }, { merge: true });
    throw new Error('Payment not found in Odoo');
  }
  const billIds = (p.reconciled_bill_ids || []).filter(Number.isInteger);
  const billNames = billIds.length ? (await odoo.call('account.move', 'read', [billIds, ['name']], { context: WRITE_CTX })).map((b) => String(b.name || '')) : [];
  const m2 = (v, i) => (Array.isArray(v) ? v[i] : null);
  const old = (await ref.get()).data() || {};
  const doc = {
    id, name: String(p.name || ''), state: String(p.state || ''), amount: Number(p.amount) || 0, currency: m2(p.currency_id, 1) || 'SAR',
    day: p.date || null, journal: m2(p.journal_id, 1) || '', journalId: m2(p.journal_id, 0), method: m2(p.payment_method_line_id, 1) || '',
    memo: String(p.memo || ''), vendor: m2(p.partner_id, 1) || '', vendorId: m2(p.partner_id, 0), company: m2(p.company_id, 1) || '',
    companyId: m2(p.company_id, 0), billIds, billNames, matched: p.is_matched === true, reconciled: p.is_reconciled === true,
    writeDate: p.write_date || null, test: true, gone: false, syncedAt: Date.now(), createdBy: old.createdBy || createdBy || null,
  };
  await ref.set(doc);
  return doc;
}

async function runPaymentCommand(cmd) {
  const { developer, access } = await purchaseCaller(cmd);
  if (!vendorPay.mayPay({ developer, access })) throw new Error('You may not pay vendors (ERP access: Pay vendors)');
  const db = admin.firestore();
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
  const c = vendorPay.checkPayment(cmd);
  const [journal] = await odoo.call('account.journal', 'read', [[c.journalId], ['name', 'type', 'company_id', 'currency_id', 'active']],
    { context: WRITE_CTX });
  let paymentId = null;
  if (c.billIds.length) {
    for (const id of c.billIds) if (!(await db.doc(`erp_test_vendor_bills/${id}`).get()).exists) throw new Error('Bill not found');
    const rows = await odoo.call('account.move', 'read', [c.billIds, ['name', 'move_type', 'state', 'payment_state', 'commercial_partner_id',
      'company_id', 'currency_id', 'amount_residual']], { context: WRITE_CTX });
    const { companyId } = vendorPay.checkBillsToPay(rows, journal, c.amount);
    const ctx = { ...companyCtx(companyId), active_model: 'account.move', active_ids: c.billIds };
    const wizard = await odoo.create('account.payment.register', vendorPay.registerVals(c), ctx);
    const r = await odoo.action('account.payment.register', 'action_create_payments', [wizard], ctx);
    paymentId = r && Number.isInteger(r.res_id) ? r.res_id : null;
    if (!paymentId) {
      // Several payments (not grouped): the newest on the first bill.
      const [b] = await odoo.call('account.move', 'read', [[c.billIds[0]], ['invoice_payments_widget']], { context: WRITE_CTX });
      paymentId = vendorPay.billPayments(b && b.invoice_payments_widget).map((x) => x.paymentId).filter(Number.isInteger).sort((x, y) => y - x)[0] || null;
    }
  } else {
    vendorPay.checkJournal(journal, c.companyId);
    const [partner] = await odoo.call('res.partner', 'read', [[c.partnerId], ['name']], { context: WRITE_CTX });
    if (!partner) throw new Error('Vendor not found on the test database');
    const ctx = companyCtx(c.companyId);
    paymentId = await odoo.create('account.payment', vendorPay.directVals(c), ctx);
    await odoo.action('account.payment', 'action_post', [paymentId], ctx);
  }
  if (!Number.isInteger(paymentId)) throw new Error('Odoo made no payment');
  const doc = await readTestPayment(odoo, paymentId, { createdBy: cmd.byId });
  for (const id of new Set([...c.billIds, ...doc.billIds])) {
    if ((await db.doc(`erp_test_vendor_bills/${id}`).get()).exists) {
      await readTestBill(odoo, id, {}).catch((e) => console.warn('test bill', id, e && e.message));
    }
  }
  return { status: 'done', result: { paymentId, name: doc.name, amount: doc.amount, state: doc.state, payment: true } };
}

/** Bank / cash journals vendors are paid from, on the TEST database
 *  (2026-12-19): read only; Purchasing "all". */
exports.odooTestPayJournals = onCall(
  { timeoutSeconds: 30, memory: '256MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    await requireErp(req, 'purchasing', 'all');
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    const rows = await odoo.call('account.journal', 'search_read',
      [[['type', 'in', vendorPay.PAY_JOURNAL_TYPES], ['company_id', 'in', ALLOWED_COMPANY_IDS], ['active', '=', true]]],
      { fields: ['name', 'code', 'type', 'company_id', 'currency_id', 'sequence'], order: 'sequence, name', context: WRITE_CTX });
    return {
      journals: rows.map((j) => ({
        id: j.id, name: String(j.name || ''), code: String(j.code || ''), type: j.type,
        companyId: Array.isArray(j.company_id) ? j.company_id[0] : null, currency: Array.isArray(j.currency_id) ? j.currency_id[1] : null,
      })),
    };
  },
);

/** Payment terms of the TEST database (vendor form, 2026-12-18): Odoo keeps
 *  them per company. Read only; Purchasing "all". */
exports.odooTestPaymentTerms = onCall(
  { timeoutSeconds: 30, memory: '256MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    await requireErp(req, 'purchasing', 'all');
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    const rows = await odoo.call('account.payment.term', 'search_read', [[['active', '=', true]]],
      { fields: ['name', 'company_id', 'sequence'], order: 'sequence, name', context: WRITE_CTX });
    return {
      terms: rows
        .filter((t) => !Array.isArray(t.company_id) || ALLOWED_COMPANY_IDS.includes(t.company_id[0]))
        .map((t) => ({ id: t.id, name: String(t.name || ''), companyId: Array.isArray(t.company_id) ? t.company_id[0] : null })),
    };
  },
);

// CRM clients → Odoo customers on the TEST database (2026-12-18, user:
// "proceed with that on the testing before we proceed to live"; plan
// docs/odoo_client_sync_plan.md). Link per client in `odoo_test_links/{clientId}`
// {partnerId, partnerName, via live|match|created|manual, state synced|several|error,
// candidates, taken, skipped, differs, sent, error, at, byId} — NOT odoo_links
// (those are live ids; a contact made on the test copy exists only there).
// Never a duplicate: the client's live link (same id on the copy), else
// Name → VAT → CR → Phone among the test contacts (odooClients.findPartner):
// one = link, several = a person picks, none = create. Edits send only the
// changed fields; deletes are never mirrored. Auto (switch
// `odoo_sync/config.testClientSync`, off by default): new clients added in
// the app (source manual) and edits of linked clients. Developer only.
const clientSync = require('./odooClients');
const TEST_PARTNER_FIELDS = [...new Set([...PARTNER_FIELDS, 'display_name', 'write_date', 'email', 'street', 'city', 'state_id',
  'country_id', 'partner_latitude', 'partner_longitude', 'x_studio_google_pin', 'x_studio_contact_person',
  'l10n_sa_additional_identification_scheme', 'l10n_sa_additional_identification_number'])];
let testCustomerCache = null; // {at, countryId, stateIds, partners}

async function testCustomerCtx(odoo, { fresh = false } = {}) {
  if (!fresh && testCustomerCache && Date.now() - testCustomerCache.at < 10 * 60 * 1000) return testCustomerCache;
  const [sa] = await odoo.call('res.country', 'search_read', [[['code', '=', 'SA']]], { fields: ['id'] });
  const states = await odoo.call('res.country.state', 'search_read', [[['country_id.code', '=', 'SA']]], { fields: ['code'] });
  const partners = await odoo.searchReadAll('res.partner', [['parent_id', '=', false]], TEST_PARTNER_FIELDS, { context: WRITE_CTX });
  testCustomerCache = {
    at: Date.now(),
    countryId: sa ? sa.id : null,
    stateIds: Object.fromEntries(states.map((s) => [s.code, s.id])),
    partners,
  };
  return testCustomerCache;
}

/** Odoo contact id → CRM client id, from both link stores. */
async function linkedPartners() {
  const db = admin.firestore();
  const map = new Map();
  for (const d of (await db.collection('odoo_links').select('odooIds').get()).docs) {
    for (const id of d.get('odooIds') || []) if (!map.has(id)) map.set(id, d.id);
  }
  for (const d of (await db.collection('odoo_test_links').select('partnerId').get()).docs) {
    const id = d.get('partnerId');
    if (Number.isInteger(id)) map.set(id, d.id);
  }
  return map;
}

async function readTestPartner(odoo, id) {
  const [p] = await odoo.call('res.partner', 'read', [[id], TEST_PARTNER_FIELDS], { context: WRITE_CTX });
  return p || null;
}

/**
 * Creates / links / updates the client's Odoo customer on the test copy.
 * mode: create (new client, auto) | update (edit, auto: [changed] CRM fields)
 * | push (button: link or create, then send the CRM values that differ)
 * | link (button: [partnerId] picked by a person).
 */
async function syncTestClient(odoo, clientId, { mode, changed = [], partnerId = null, byId = null }) {
  const db = admin.firestore();
  const linkRef = db.doc(`odoo_test_links/${clientId}`);
  const snap = await db.doc(`clients/${clientId}`).get();
  if (!snap.exists) throw new Error('Client not found');
  const client = { id: clientId, ...snap.data() };
  const link = (await linkRef.get()).data() || {};
  const ctx = await testCustomerCtx(odoo);
  let salespersonId = null;
  if (client.assignedTo) {
    const owner = await db.doc(`users/${client.assignedTo}`).get();
    salespersonId = Number.isInteger(owner.get('odooUserId')) ? owner.get('odooUserId') : null;
  }
  const opts = { stateIds: ctx.stateIds, countryId: ctx.countryId, salespersonId };
  const { vals, skipped } = clientSync.partnerVals(client, opts);
  const base = {
    clientName: client.name || '', clientCreatedBy: client.createdBy || null, skipped, at: Date.now(), byId, error: null,
    candidates: [], taken: [],
  };
  const done = async (partner, via, sent) => {
    const differs = Object.keys(clientSync.differingVals(vals, partner));
    const doc = {
      ...base, state: 'synced', partnerId: partner.id, partnerName: partner.display_name || partner.name || '',
      via, sent, differs, odooWriteDate: partner.write_date || null,
    };
    const newLink = !link.partnerId || link.partnerId !== partner.id;
    if (newLink) doc.linkedAt = Date.now();
    await linkRef.set(doc, { merge: true });
    // The client's change log (2026-12-19): linked / created / sent to Odoo.
    if (newLink || sent.length) {
      const by = byId ? await db.doc(`users/${byId}`).get() : null;
      await db.collection(`clients/${clientId}/log`).add({
        at: admin.firestore.FieldValue.serverTimestamp(), byId: byId || null, byName: (by && by.exists && by.get('name')) || '',
        action: via === 'created' && newLink ? 'odooCreated' : newLink ? 'odooLinked' : 'odooSent', status: 'done', error: null,
        note: changeLog.fmt(`#${partner.id} ${partner.display_name || partner.name || ''}`), target: 'test',
        changes: changeLog.odooSentChanges(sent, via === 'created' ? clientSync.partnerVals(client, { ...opts, create: true }).vals : vals),
      }).catch((e) => console.warn('client log odoo', clientId, e && e.message));
    }
    return doc;
  };

  // A contact picked by a person.
  if (mode === 'link') {
    const taken = (await linkedPartners()).get(partnerId);
    if (taken && taken !== clientId) throw new Error('That Odoo contact is already linked to another client');
    const p = await readTestPartner(odoo, partnerId);
    if (!p) throw new Error('That contact isn\'t on the test database');
    return done(p, 'manual', []);
  }

  // Linked already: send the edit (auto) or what differs (push).
  if (Number.isInteger(link.partnerId)) {
    const p = await readTestPartner(odoo, link.partnerId);
    if (!p) throw new Error(`Odoo contact #${link.partnerId} is gone from the test database`);
    const send = mode === 'update'
      ? clientSync.pick(vals, clientSync.odooFieldsOf(changed))
      : clientSync.differingVals(vals, p);
    if (Object.keys(send).length) await odoo.write('res.partner', [p.id], send, WRITE_CTX);
    const after = Object.keys(send).length ? await readTestPartner(odoo, p.id) : p;
    return done(after, link.via || 'manual', Object.keys(send));
  }
  if (mode === 'update') return null; // only new clients are added by themselves

  // Not linked: the client's live link (the same id on the copy) …
  const liveIds = ((await db.doc(`odoo_links/${clientId}`).get()).get('odooIds') || []).filter(Number.isInteger);
  if (liveIds.length) {
    const found = (await odoo.call('res.partner', 'read', [liveIds, TEST_PARTNER_FIELDS], { context: WRITE_CTX })) || [];
    if (found.length === 1) {
      return push(found[0], 'live');
    }
    if (found.length > 1) {
      const doc = { ...base, state: 'several', candidates: found.map((p) => ({ id: p.id, name: p.display_name || p.name })), via: 'live' };
      await linkRef.set(doc, { merge: true });
      return doc;
    }
  }
  // … else a match among the test contacts, else a new customer.
  const m = clientSync.findPartner(client, ctx.partners, await linkedPartners());
  if (m.status === 'matched') {
    const p = await readTestPartner(odoo, m.partnerId);
    if (p) return push(p, 'match');
  }
  if (m.status === 'several') {
    const doc = { ...base, state: 'several', candidates: m.candidates, taken: m.taken, matchedBy: m.via };
    await linkRef.set(doc, { merge: true });
    return doc;
  }
  const createVals = clientSync.partnerVals(client, { ...opts, create: true }).vals;
  const id = await odoo.create('res.partner', createVals, WRITE_CTX);
  const p = await readTestPartner(odoo, id);
  ctx.partners.push(p);
  return done(p, 'created', Object.keys(createVals));

  // Linked by itself (live id / match): a new client only links (the
  // other side keeps its data, differences listed); the button also sends.
  async function push(p, via) {
    if (mode !== 'push') return done(p, via, []);
    const send = clientSync.differingVals(vals, p);
    if (Object.keys(send).length) await odoo.write('res.partner', [p.id], send, WRITE_CTX);
    return done(Object.keys(send).length ? await readTestPartner(odoo, p.id) : p, via, Object.keys(send));
  }
}

async function testClientSyncFailed(clientId, e, byId) {
  const error = String(e && e.message ? e.message : e).replace(/^Odoo: /, '').slice(0, 500);
  await admin.firestore().doc(`odoo_test_links/${clientId}`).set({ state: 'error', error, at: Date.now(), byId }, { merge: true });
  return error;
}

// Client change log (2026-12-19, user): every write of a client → one
// entry in `clients/{id}/log` with who (the app's `changedBy` stamp, else what
// the write names) and the tracked fields before → after (changeLog.js).
let clientNamesCache = { at: 0, names: new Map() };
async function clientLogNames() {
  if (Date.now() - clientNamesCache.at < 10 * 60 * 1000) return clientNamesCache.names;
  const db = admin.firestore();
  const names = new Map();
  const [users, tags, types] = await Promise.all([
    db.collection('users').select('name').get(), db.doc('settings/clientTags').get(), db.doc('settings/locationTypes').get(),
  ]);
  users.forEach((u) => names.set(u.id, u.get('name') || u.id));
  for (const t of [...(tags.get('tags') || []), ...(types.get('tags') || types.get('types') || [])]) if (t && t.id) names.set(t.id, t.en || t.ar || t.id);
  clientNamesCache = { at: Date.now(), names };
  return names;
}

exports.clientLogged = onDocumentWritten({ document: 'clients/{id}', maxInstances: 5 }, async (event) => {
  const before = event.data.before.exists ? event.data.before.data() : null;
  const after = event.data.after.exists ? event.data.after.data() : null;
  if (!after) return; // a deleted client's log goes with it
  const names = new Map(await clientLogNames());
  const db = admin.firestore();
  for (const pid of [before && before.parentId, after.parentId]) {
    if (pid && !names.has(pid)) {
      const p = await db.doc(`clients/${pid}`).get();
      names.set(pid, p.exists ? p.get('name') || pid : pid);
    }
  }
  const changes = changeLog.clientChanges(before, after, names);
  if (!changes.length && before) return; // e.g. only lastVisitAt / updatedAt
  const byId = changeLog.clientActor(before, after);
  await db.collection(`clients/${event.params.id}/log`).add({
    at: admin.firestore.FieldValue.serverTimestamp(), byId, byName: byId ? names.get(byId) || '' : '',
    action: changeLog.clientAction(before, after), status: 'done', error: null,
    note: after.importBatchId && (!before || after.importBatchId !== before.importBatchId) ? 'import' : '', changes,
  });
});

exports.odooTestClientSync = onDocumentWritten(
  { document: 'clients/{id}', maxInstances: 1, concurrency: 1, timeoutSeconds: 120, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (event) => {
    const before = event.data.before.exists ? event.data.before.data() : null;
    const after = event.data.after.exists ? event.data.after.data() : null;
    if (!after) return; // deletes are never mirrored
    const changed = clientSync.changedClientFields(before, after);
    if (!changed.length) return;
    const db = admin.firestore();
    if ((await db.doc('odoo_sync/config').get()).get('testClientSync') !== true) return;
    const id = event.params.id;
    const created = !before;
    if (created && after.source !== 'manual') return; // imports stay out
    if (!created && !Number.isInteger((await db.doc(`odoo_test_links/${id}`).get()).get('partnerId'))) return;
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    try {
      const r = await syncTestClient(odoo, id, { mode: created ? 'create' : 'update', changed, byId: changeLog.clientActor(before, after) });
      console.log('test client sync', id, created ? 'create' : 'update', r && r.state, r && r.partnerId, (r && r.sent || []).join(','));
    } catch (e) {
      console.warn('test client sync failed', id, await testClientSyncFailed(id, e, null));
    }
  },
);

// Nightly check (2026-12-18, user: "once every 24 hours mainly at midnight,
// check which clients are on odoo and which are not; a client not on odoo
// will be added automatically"). TEST copy only, behind the same switch.
// From 00:00 Riyadh every 15 min until the day's pass is done (≈300
// creations a run, 1 call each): plan (odooClients.planClients) → links
// written in Firestore without Odoo calls (live id / one match), several =
// a person picks on the client page, the rest created. Report in
// `odoo_sync/testClients` {day, done, runs, counts, at} (shown on /odoo).
const NIGHT_BUDGET_MS = 450 * 1000;
const NIGHT_CLIENT_FIELDS = ['name', 'aliases', 'contacts', 'clientType', 'vat', 'companyId', 'phone', 'mobile', 'email', 'street',
  'address', 'city', 'lat', 'lng', 'googlePin', 'contactPerson', 'assignedTo', 'createdBy'];

async function testClientsPass({ budgetMs = NIGHT_BUDGET_MS, force = false } = {}) {
  const t0 = Date.now();
  const db = admin.firestore();
  const reportRef = db.doc('odoo_sync/testClients');
  const day = saudiDay(t0);
  const prev = (await reportRef.get()).data() || {};
  if (!force && prev.day === day && prev.done) return prev;
  const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
  const ctx = await testCustomerCtx(odoo, { fresh: true });
  const allIds = await odoo.searchReadAll('res.partner', [], ['id'], { context: { ...WRITE_CTX, active_test: false } });
  const testIds = new Set(allIds.map((p) => p.id));
  const byId = new Map(ctx.partners.map((p) => [p.id, p]));
  const clients = (await db.collection('clients').select(...NIGHT_CLIENT_FIELDS).get()).docs.map((d) => ({ id: d.id, ...d.data() }));
  const testLinks = new Map((await db.collection('odoo_test_links').get()).docs.map((d) => [d.id, d.data()]));
  const liveLinks = new Map((await db.collection('odoo_links').select('odooIds').get()).docs
    .map((d) => [d.id, (d.get('odooIds') || []).filter(Number.isInteger)]));
  const odooUserOf = new Map((await db.collection('users').select('odooUserId').get()).docs
    .filter((d) => Number.isInteger(d.get('odooUserId'))).map((d) => [d.id, d.get('odooUserId')]));
  const plan = clientSync.planClients({ clients, testLinks, liveLinks, testIds, index: clientSync.partnerIndex(ctx.partners) });
  const clientOf = new Map(clients.map((c) => [c.id, c]));
  const optsOf = (c) => ({ stateIds: ctx.stateIds, countryId: ctx.countryId, salespersonId: odooUserOf.get(c.assignedTo) ?? null });
  const now = Date.now();
  const base = (c) => ({ clientName: c.name || '', clientCreatedBy: c.createdBy || null, at: now, byId: null, error: null, night: day });

  // Links and waiting ones: Firestore only.
  const writes = [];
  for (const g of plan.gone) writes.push([g.clientId, { partnerId: admin.firestore.FieldValue.delete(), state: 'gone' }]);
  for (const [via, list] of [['live', plan.linkLive], ['match', plan.linkMatch]]) {
    for (const x of list) {
      const c = clientOf.get(x.clientId);
      const p = byId.get(x.partnerId);
      const { vals, skipped } = clientSync.partnerVals(c, optsOf(c));
      writes.push([x.clientId, {
        ...base(c), state: 'synced', partnerId: x.partnerId, partnerName: p ? p.display_name || p.name : '', via,
        matchedBy: x.via || [via], sent: [], skipped, differs: p ? Object.keys(clientSync.differingVals(vals, p)) : [],
        candidates: [], taken: [], linkedAt: now,
      }]);
    }
  }
  for (const x of plan.several) {
    const c = clientOf.get(x.clientId);
    const candidates = x.candidates.map((k) => ({ id: k.id, name: k.name || (byId.get(k.id) || {}).name || '' }));
    const old = testLinks.get(x.clientId) || {};
    if (old.state === 'several' && JSON.stringify(old.candidates) === JSON.stringify(candidates)) continue;
    writes.push([x.clientId, { ...base(c), state: 'several', candidates, taken: x.taken, matchedBy: x.via }]);
  }
  for (let i = 0; i < writes.length; i += 400) {
    const batch = db.batch();
    for (const [id, d] of writes.slice(i, i + 400)) batch.set(db.doc(`odoo_test_links/${id}`), d, { merge: true });
    await batch.commit();
  }

  // New customers, as many as the time allows (the next run goes on).
  let created = 0;
  let failed = 0;
  let left = 0;
  for (const x of plan.create) {
    if (Date.now() - t0 > budgetMs) { left++; continue; }
    const c = clientOf.get(x.clientId);
    const ref = db.doc(`odoo_test_links/${x.clientId}`);
    if (Number.isInteger((await ref.get()).get('partnerId'))) continue; // linked meanwhile (new client trigger)
    try {
      const { vals, skipped } = clientSync.partnerVals(c, { ...optsOf(c), create: true });
      const id = await odoo.create('res.partner', vals, WRITE_CTX);
      await ref.set({
        ...base(c), state: 'synced', partnerId: id, partnerName: vals.name, via: 'created', sent: Object.keys(vals), skipped,
        differs: [], candidates: [], taken: [], linkedAt: Date.now(),
      }, { merge: true });
      created++;
    } catch (e) {
      failed++;
      await testClientSyncFailed(x.clientId, e, null);
    }
  }
  const sameDay = prev.day === day;
  const report = {
    day, done: left === 0, runs: (sameDay ? prev.runs || 0 : 0) + 1, at: Date.now(), tookMs: Date.now() - t0,
    counts: {
      clients: clients.length,
      onOdoo: plan.onOdoo.length + plan.linkLive.length + plan.linkMatch.length + created,
      alreadyLinked: plan.onOdoo.length,
      linkedLive: plan.linkLive.length,
      linkedMatch: plan.linkMatch.length,
      created: (sameDay ? (prev.counts || {}).created || 0 : 0) + created,
      several: plan.several.length,
      failed,
      noName: plan.noName.length,
      waiting: left,
      gone: plan.gone.length,
    },
  };
  await reportRef.set(report);
  console.log('test clients pass', JSON.stringify(report));
  return report;
}

exports.odooTestClientsNightly = onSchedule(
  { schedule: '*/15 0-3 * * *', timeZone: 'Asia/Riyadh', maxInstances: 1, timeoutSeconds: 540, memory: '1GiB', secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async () => {
    if ((await admin.firestore().doc('odoo_sync/config').get()).get('testClientSync') !== true) return;
    await testClientsPass();
  },
);

/** Developer: status / switch / push (link or create + send) / link / unlink. */
exports.odooTestClient = onCall(
  { timeoutSeconds: 540, memory: '1GiB', maxInstances: 1, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    await requireOdooViewer(req);
    const db = admin.firestore();
    const cfg = db.doc('odoo_sync/config');
    const action = String(req.data?.action || '');
    const reportOf = async () => {
      const r = (await db.doc('odoo_sync/testClients').get()).data();
      return r ? { day: r.day, done: r.done, runs: r.runs, at: r.at, counts: r.counts } : null;
    };
    if (action === 'status') return { on: (await cfg.get()).get('testClientSync') === true, report: await reportOf() };
    if (action === 'runNow') {
      await testClientsPass({ force: true, budgetMs: 420 * 1000 });
      return { on: (await cfg.get()).get('testClientSync') === true, report: await reportOf() };
    }
    if (action === 'switch') {
      const on = req.data?.on === true;
      await cfg.set({ testClientSync: on, testClientSyncBy: req.auth.uid, testClientSyncAt: Date.now() }, { merge: true });
      return { on };
    }
    const clientId = String(req.data?.clientId || '');
    if (!clientId || clientId.includes('/')) throw new HttpsError('invalid-argument', 'clientId');
    if (action === 'unlink') {
      await db.doc(`odoo_test_links/${clientId}`).delete();
      return { ok: true };
    }
    if (!['push', 'link'].includes(action)) throw new HttpsError('invalid-argument', 'action');
    const partnerId = Number(req.data?.partnerId);
    if (action === 'link' && !Number.isInteger(partnerId)) throw new HttpsError('invalid-argument', 'partnerId');
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    try {
      const r = await syncTestClient(odoo, clientId, { mode: action, partnerId, byId: req.auth.uid });
      return { state: r.state, partnerId: r.partnerId || null, sent: r.sent || [] };
    } catch (e) {
      throw new HttpsError('failed-precondition', await testClientSyncFailed(clientId, e, req.auth.uid));
    }
  },
);

/** Odoo's PDF of an RFQ / PO written from WPC (TEST database), fetched when
 *  asked (portal link, made when missing). Purchasing "all". */
exports.odooTestPurchasePdf = onCall(
  { timeoutSeconds: 60, memory: '512MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    await requireErp(req, 'purchasing', 'all');
    const orderId = Number(req.data?.orderId);
    if (!Number.isInteger(orderId)) throw new HttpsError('invalid-argument', 'orderId');
    const snap = await admin.firestore().doc(`erp_test_purchase_orders/${orderId}`).get();
    if (!snap.exists) throw new HttpsError('not-found', 'Purchase order not found');
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    const fields = ['name', 'access_token', 'write_date'];
    let [po] = await odoo.call('purchase.order', 'read', [[orderId], fields], { context: WRITE_CTX });
    if (!po) throw new HttpsError('not-found', 'Purchase order not found in Odoo');
    if (!po.access_token) {
      await odoo.action('purchase.order', 'get_portal_url', [orderId], WRITE_CTX);
      [po] = await odoo.call('purchase.order', 'read', [[orderId], fields], { context: WRITE_CTX });
      // Making the link moves write_date: keep the mirror in step (else the next command conflicts).
      if (snap.get('writeDate') && snap.get('writeDate') !== po.write_date) await readTestPurchaseOrder(odoo, orderId, snap.get('createdBy'));
    }
    if (!po.access_token) return { missing: true };
    const res = await fetch(`${TEST_URL}/my/purchase/${orderId}?access_token=${encodeURIComponent(po.access_token)}&report_type=pdf&download=true`);
    const buf = Buffer.from(await res.arrayBuffer());
    if (!res.ok || buf.subarray(0, 5).toString() !== '%PDF-') throw new HttpsError('unavailable', `Odoo PDF ${res.status}`);
    return { name: `${String(po.name).replace(/[^\w.-]+/g, '_')}.pdf`, base64: buf.toString('base64') };
  },
);

/** Odoo's PDF of a quotation written from WPC (TEST database). Every command
 *  saves the PDF in Storage (fetchTestPdf); this returns that copy while the
 *  order hasn't changed since (`pdf.writeDate` = the order's writeDate), else
 *  fetches a fresh one from Odoo and saves it. Same Sales scope as the test
 *  mirror. */
/** The language Odoo prints a quotation in = its contact's language
 *  (`sale.report_saleorder_raw` t-lang="doc.partner_id.lang"; 2026-12-16,
 *  user: show it on the quotation; it's changed in Odoo on the contact).
 *  Read only, from the TEST database (where WPC's quotations print). */
exports.odooPartnerLang = onCall(
  { timeoutSeconds: 30, memory: '256MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    const partnerId = Number(req.data?.partnerId);
    if (!Number.isInteger(partnerId)) throw new HttpsError('invalid-argument', 'partnerId');
    await requireErp(req, 'sales');
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    const [p] = await odoo.call('res.partner', 'read', [[partnerId], ['lang']], { context: WRITE_CTX });
    return { lang: (p && p.lang) || null };
  },
);

/** Re-reads a test order's deliveries and invoices (and the order itself when
 *  it changed in Odoo) when its page opens: those are made / validated in
 *  Odoo, not from WPC. At most once a minute per order. Read only. */
exports.odooTestOrderDocs = onCall(
  { timeoutSeconds: 120, memory: '512MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    const orderId = Number(req.data?.orderId);
    if (!Number.isInteger(orderId)) throw new HttpsError('invalid-argument', 'orderId');
    const c = await requireErp(req, 'sales');
    const ref = admin.firestore().doc(`erp_test_sale_orders/${orderId}`);
    const doc = (await ref.get()).data();
    if (!doc || !erpSeesDoc(c, 'sales', doc)) throw new HttpsError('permission-denied', 'Not allowed');
    if (req.data?.refresh !== true && Date.now() - Number(doc.docsAt || 0) < 60 * 1000) return { fresh: true };
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    const [so] = await odoo.call('sale.order', 'read', [[orderId], ['write_date', 'picking_ids', 'invoice_ids']], { context: WRITE_CTX });
    if (!so) throw new HttpsError('not-found', 'Order not found in Odoo');
    // Changed in Odoo (delivered, invoiced, confirmed there): read it again,
    // unless a command is still busy with it.
    if (so.write_date !== doc.writeDate && !(doc.pdfBusy === true && Date.now() - Number(doc.pdfBusyAt || 0) < PDF_BUSY_MS)) {
      await readTestOrder(odoo, orderId, doc.createdBy);
    }
    const r = await readTestOrderDocs(odoo, orderId, so);
    return { deliveries: r ? r.deliveryIds.length : 0, invoices: r ? r.invoiceIds.length : 0 };
  },
);

/** Odoo's PDF of a test order's delivery (delivery slip, portal route of
 *  sale_stock with the ORDER's token) or invoice (its own portal token, made
 *  when missing). Same Sales scope as the test mirror. Nothing saved. */
exports.odooTestDocPdf = onCall(
  { timeoutSeconds: 60, memory: '512MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    const kind = req.data?.kind;
    const id = Number(req.data?.id);
    if (!['delivery', 'invoice'].includes(kind) || !Number.isInteger(id)) throw new HttpsError('invalid-argument', 'kind / id');
    const c = await requireErp(req, 'sales');
    const db = admin.firestore();
    const doc = (await db.doc(`${kind === 'delivery' ? 'erp_test_deliveries' : 'erp_test_invoices'}/${id}`).get()).data();
    if (!doc || !erpSeesDoc(c, 'sales', doc)) throw new HttpsError('permission-denied', 'Not allowed');
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    let url;
    if (kind === 'delivery') {
      const orderId = Number(doc.testOrderId);
      const [so] = await odoo.call('sale.order', 'read', [[orderId], ['access_token']], { context: WRITE_CTX });
      if (!so || !so.access_token) return { missing: true };
      url = `${TEST_URL}/my/picking/pdf/${id}?access_token=${encodeURIComponent(so.access_token)}`;
    } else {
      const read = async () => (await odoo.call('account.move', 'search_read', [[
        ['id', '=', id], ['move_type', 'in', ['out_invoice', 'out_refund']], ['company_id', 'in', ALLOWED_COMPANY_IDS],
      ]], { fields: ['access_token', 'state'], limit: 1, context: WRITE_CTX }))[0];
      let move = await read();
      if (!move) throw new HttpsError('not-found', 'Invoice not found');
      if (move.state !== 'posted') return { missing: true };
      if (!move.access_token) {
        await odoo.action('account.move', 'get_portal_url', [id], WRITE_CTX);
        move = await read();
      }
      if (!move.access_token) return { missing: true };
      url = `${TEST_URL}/my/invoices/${id}?access_token=${encodeURIComponent(move.access_token)}&report_type=pdf&download=true`;
    }
    const res = await fetch(url);
    const buf = Buffer.from(await res.arrayBuffer());
    if (!res.ok || buf.subarray(0, 5).toString() !== '%PDF-') throw new HttpsError('unavailable', `Odoo PDF ${res.status}`);
    return { name: `${String(doc.name || id).replace(/[^\w.-]+/g, '_')}.pdf`, base64: buf.toString('base64') };
  },
);

/** Who a product's reserved stock is for + open quotations asking for it
 *  (stock pop-up on the quotation form; LIVE Odoo, read only, when opened).
 *  Products or Sales access; names of orders outside the caller's Sales level
 *  are hidden. Kept 5 min per product in this instance. */
const demandCache = new Map();
exports.odooProductDemand = onCall(
  { timeoutSeconds: 60, memory: '256MiB', maxInstances: 2, secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async (req) => {
    const productId = Number(req.data?.productId);
    if (!Number.isInteger(productId)) throw new HttpsError('invalid-argument', 'productId');
    const c = await erpCaller(req);
    if (c.level('products') === 'none' && c.level('sales') === 'none') throw new HttpsError('permission-denied', 'Not allowed');
    const { readProductDemand, shapeDemand, maskDemand } = require('./odooProductDemand');
    let hit = demandCache.get(productId);
    if (!hit || req.data?.refresh === true || Date.now() - hit.at > 5 * 60 * 1000) {
      const raw = await readProductDemand(odooApi(), productId);
      const today = new Date(Date.now() + 3 * 3600 * 1000).toISOString().slice(0, 10);
      hit = { at: Date.now(), data: shapeDemand(raw, today) };
      demandCache.set(productId, hit);
    }
    let data = hit.data;
    if (c.level('sales') !== 'all') {
      const ids = [...new Set([...data.reserved.map((r) => r.saleId), ...data.quotations.map((q) => q.orderId)].filter(Boolean))];
      const seen = new Set();
      const db = admin.firestore();
      for (let i = 0; i < ids.length; i += 100) {
        const snaps = await db.getAll(...ids.slice(i, i + 100).map((id) => db.doc(`erp_sale_orders/${id}`)));
        for (const s of snaps) if (s.exists && erpSeesDoc(c, 'sales', s.data())) seen.add(Number(s.id));
      }
      data = maskDemand(data, (id) => seen.has(id));
    }
    return { ...data, at: hit.at };
  },
);

/** How long a `pdfBusy` flag is trusted (a crashed run leaves it on). */
const PDF_BUSY_MS = 3 * 60 * 1000;

exports.odooTestOrderPdf = onCall(
  { timeoutSeconds: 60, memory: '512MiB', maxInstances: 2, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (req) => {
    const orderId = Number(req.data?.orderId);
    if (!Number.isInteger(orderId)) throw new HttpsError('invalid-argument', 'orderId');
    const c = await requireErp(req, 'sales');
    const ref = admin.firestore().doc(`erp_test_sale_orders/${orderId}`);
    const doc = (await ref.get()).data();
    if (!doc || !erpSeesDoc(c, 'sales', doc)) throw new HttpsError('permission-denied', 'Not allowed');
    // A command is still making it (savePdfAfter): the app waits for the doc.
    if (doc.pdfBusy === true && Date.now() - Number(doc.pdfBusyAt || 0) < PDF_BUSY_MS) return { busy: true };
    const saved = doc.pdf;
    if (saved && saved.path && saved.writeDate === doc.writeDate) {
      try {
        const [buf] = await admin.storage().bucket().file(saved.path).download();
        return { name: saved.name, base64: buf.toString('base64'), saved: true };
      } catch (e) {
        console.warn('saved pdf missing', saved.path, e && e.message ? e.message : e);
      }
    }
    const odoo = odooWriter({ login: ODOO_TEST_LOGIN.value().trim(), apiKey: ODOO_TEST_API_KEY.value().trim() });
    const [before] = await odoo.call('sale.order', 'read', [[orderId], ['write_date']], { context: WRITE_CTX });
    if (!before) throw new HttpsError('not-found', 'Order not found');
    let pdf;
    try {
      pdf = await fetchTestPdf(odoo, orderId);
    } catch (e) {
      throw new HttpsError('unavailable', String(e && e.message ? e.message : e));
    }
    // Making the share link changes the order's write_date in Odoo. When our
    // copy was current before, move it along, or the next Edit / Confirm
    // would be refused as "changed by someone else" (2026-12-15, S12768).
    const [after] = await odoo.call('sale.order', 'read', [[orderId], ['write_date', 'state']], { context: WRITE_CTX });
    const writeDate = before.write_date === doc.writeDate ? after.write_date : doc.writeDate;
    await ref.update({
      writeDate,
      hasPdf: true,
      pdf: { path: pdf.path, name: pdf.name, size: pdf.size, writeDate: after.write_date, state: after.state, at: Date.now() },
    });
    return { name: pdf.name, base64: pdf.buf.toString('base64'), saved: false };
  },
);

// Change log (2026-12-19, user): who did what to which record, with the
// tracked fields before → after (changeLog.js). Read around every command.
const changeLog = require('./changeLog');

async function logSnapshot(type, id) {
  const place = changeLog.PLACES[type];
  if (!place || !Number.isInteger(id)) return null;
  const db = admin.firestore();
  const [d, l] = await Promise.all([
    db.doc(`${place.doc}/${id}`).get(),
    place.lines ? db.doc(`${place.lines}/${id}`).get() : Promise.resolve(null),
  ]);
  if (!d.exists) return null;
  const lineKey = (changeLog.SPECS[type] && changeLog.SPECS[type].lineKey) || 'lines';
  // Lines kept in the record's own doc (landed costs).
  if (place.linesInDoc) return { doc: d.data(), lines: d.get(lineKey) || [] };
  return { doc: d.data(), lines: (l && l.exists && l.get(lineKey)) || [] };
}

/** The WPC copies of the records a command will touch, before it runs. */
async function logBefore(cmd) {
  const first = changeLog.recordsOf(cmd, {});
  const main = first.find((r) => r.main);
  const snaps = new Map();
  if (main) snaps.set(`${main.type}:${main.id}`, await logSnapshot(main.type, main.id));
  const mainDoc = main && snaps.get(`${main.type}:${main.id}`);
  for (const r of changeLog.recordsOf(cmd, {}, mainDoc && mainDoc.doc)) {
    const key = `${r.type}:${r.id}`;
    if (!snaps.has(key)) snaps.set(key, await logSnapshot(r.type, r.id));
  }
  return snaps;
}

/** Writes the log entries of a finished (done / conflict / failed) command. */
async function logAfter(commandId, cmd, status, result, error, snaps) {
  const db = admin.firestore();
  const by = cmd.byId ? await db.doc(`users/${cmd.byId}`).get() : null;
  const base = {
    at: admin.firestore.FieldValue.serverTimestamp(), byId: cmd.byId || null, byName: (by && by.exists && by.get('name')) || '',
    kind: cmd.kind, action: changeLog.ACTIONS[cmd.kind] || cmd.kind, status, error: error || null,
    note: changeLog.noteOf(cmd, result), commandId, target: cmd.target || 'test',
  };
  if (cmd.kind === 'minmax.apply') {
    const ids = (cmd.items || []).map((it) => it.productId).filter(Number.isInteger).slice(0, changeLog.MAX_CHANGES);
    const names = new Map();
    for (let i = 0; i < ids.length; i += 100) {
      const refs = ids.slice(i, i + 100).map((id) => db.doc(`erp_products/${id}`));
      for (const d of (refs.length ? await db.getAll(...refs) : [])) if (d.exists) names.set(Number(d.id), d.get('name'));
    }
    await db.collection('erp_meta/reorderTest/log').add({ ...base, changes: changeLog.minmaxChanges(cmd.items, names) });
    return;
  }
  const first = changeLog.recordsOf(cmd, result || {});
  const main = first.find((r) => r.main);
  const mainAfter = main ? await logSnapshot(main.type, main.id) : null;
  const mainBefore = main ? snaps && snaps.get(`${main.type}:${main.id}`) : null;
  const via = (mainAfter && mainAfter.doc.name) || (mainBefore && mainBefore.doc.name) || '';
  for (const r of changeLog.recordsOf(cmd, result || {}, (mainAfter || mainBefore || {}).doc)) {
    const key = `${r.type}:${r.id}`;
    const before = snaps && snaps.has(key) ? snaps.get(key) : null;
    const after = r.main ? mainAfter : await logSnapshot(r.type, r.id);
    if (!after) continue; // not in WPC (e.g. a create Odoo refused)
    const changes = changeLog.diffRecord(changeLog.SPECS[r.type], before && before.doc, after.doc, before ? before.lines : [], after.lines);
    if (!r.main && !changes.length) continue;
    await db.collection(`${changeLog.PLACES[r.type].doc}/${r.id}/log`).add({
      ...base, changes, ...(r.main ? {} : { via }), ...(before ? {} : r.main ? {} : { action: 'created' }),
    });
  }
}

exports.odooCommandCreated = onDocumentCreated(
  { document: 'odoo_commands/{id}', maxInstances: 1, concurrency: 1, timeoutSeconds: 540, secrets: [ODOO_TEST_LOGIN, ODOO_TEST_API_KEY] },
  async (event) => {
    const ref = event.data.ref;
    const cmd = event.data.data();
    if (cmd.status !== 'queued') return;
    if (!ERP_FOR_EVERYONE) {
      // Developer only for now (ERP_FOR_EVERYONE).
      const who = cmd.byId ? await admin.auth().getUser(cmd.byId).catch(() => null) : null;
      const whoDoc = cmd.byId ? await admin.firestore().doc(`users/${cmd.byId}`).get() : null;
      if (!who || !odooViewerDoc(whoDoc, who.email)) {
        await ref.update({ status: 'failed', error: 'Not allowed', doneAt: admin.firestore.FieldValue.serverTimestamp() });
        return;
      }
    }
    await ref.update({ status: 'running', startedAt: admin.firestore.FieldValue.serverTimestamp() });
    const snaps = await logBefore(cmd).catch((e) => (console.warn('change log before', e && e.message), null));
    const writeLog = (status, result, error) => logAfter(event.params.id, cmd, status, result, error, snaps)
      .catch((e) => console.warn('change log', event.params.id, e && e.message));
    try {
      const { status, result, after } = await runQuoteCommand(cmd);
      await ref.update({ status, result, doneAt: admin.firestore.FieldValue.serverTimestamp() });
      console.log('odoo command', event.params.id, cmd.kind, status, JSON.stringify(result));
      await writeLog(status, result, null);
      // The PDF after "done" (the person isn't kept waiting for it).
      if (after) await after();
    } catch (e) {
      const error = String(e && e.message ? e.message : e).replace(/^Odoo: /, '').slice(0, 500);
      await ref.update({ status: 'failed', error, doneAt: admin.firestore.FieldValue.serverTimestamp() });
      console.warn('odoo command failed', event.params.id, cmd.kind, error);
      await writeLog('failed', {}, error);
    }
  },
);

exports.odooAnalyticsNightly = onSchedule(
  { schedule: '30 2 * * *', timeZone: 'Asia/Riyadh', maxInstances: 1, timeoutSeconds: 540, memory: '1GiB', secrets: [ODOO_LOGIN, ODOO_API_KEY] },
  async () => { await refreshOdooAnalytics(null); },
);

// ---------------------------------------------------------------------------
// WhatsApp Cloud API webhook (phase 3, 2026-12-20; developer only while built).
// Stores every message of every connected number — incoming, echoes of what the
// salesperson sent from the phone app, history shared at onboarding — plus the
// delivery / read status of what we sent. Logic + tests in whatsapp.js.
// Firestore (functions only, no client rules yet): wa_events (raw bodies),
// wa_numbers/{phoneNumberId}, wa_chats/{phoneNumberId}_{waId} + messages/{wamid}.
// Meta app → WhatsApp → Configuration: callback URL below, verify token =
// WA_VERIFY_TOKEN, subscribe messages (+ smb_message_echoes, history later).
const WA_APP_SECRET = defineSecret('WA_APP_SECRET');
const WA_VERIFY_TOKEN = defineSecret('WA_VERIFY_TOKEN');
const wa = require('./whatsapp');
const waT = require('./waTemplates');
const waA = require('./waAccess');

const waMsgId = (wamid) => String(wamid).replace(/\//g, '_');
const waTs = (msOrNull) => admin.firestore.Timestamp.fromMillis(msOrNull || Date.now());

async function storeWhatsapp(parsed) {
  const db = admin.firestore();
  const now = admin.firestore.Timestamp.now();
  for (const n of parsed.numbers) {
    await db.doc(`wa_numbers/${n.phoneNumberId}`).set({ display: n.display, wabaId: n.wabaId, lastEventAt: now }, { merge: true });
  }
  // Messages, chat by chat (the function runs one request at a time, so no races).
  const byChat = new Map();
  for (const m of parsed.messages) byChat.set(m.key, [...(byChat.get(m.key) || []), m]);
  const access = new Map(); // who sees the chats of each number (waAccess.js)
  for (const [key, list] of byChat) {
    const chatRef = db.doc(`wa_chats/${key}`);
    const numberId = list[0].phoneNumberId;
    if (!access.has(numberId)) access.set(numberId, waA.chatAccess((await db.doc(`wa_numbers/${numberId}`).get()).data()));
    const refs = list.map((m) => chatRef.collection('messages').doc(waMsgId(m.wamid)));
    const [chat, ...existing] = await db.getAll(chatRef, ...refs);
    const c = chat.exists ? chat.data() : {};
    let lastAtMs = c.lastAt?.toMillis?.() ?? 0;
    const upd = {
      phoneNumberId: numberId, waId: list[0].waId, updatedAt: now, ...access.get(numberId),
      ...(chat.exists ? {} : { firstAt: waTs(Math.min(...list.map((m) => m.at || Date.now()))), unread: 0, messageCount: 0 }),
    };
    let added = 0, unread = 0;
    // A reply or reaction from the phone app (or WPC) means the chat was read there
    // (2026-12-21, user; Meta sends no "read on the phone" event): unread =
    // only the customer's messages that came after our newest reply.
    const isNewMsg = existing.map((e) => !e.exists || e.get('stub') === true);
    const repliedAt = wa.readProofAt(list, isNewMsg);
    const batch = db.batch();
    list.forEach((m, i) => {
      const { key: _k, phoneNumberId: _p, waId: _w, at, ...rest } = m;
      const isNew = !existing[i].exists || existing[i].get('stub') === true;
      batch.set(refs[i], {
        ...rest, at: waTs(at), receivedAt: now,
        stub: admin.firestore.FieldValue.delete(), stubAt: admin.firestore.FieldValue.delete(),
      }, { merge: true });
      if (!isNew) return;
      added++;
      if (m.profileName) upd.profileName = m.profileName;
      if ((at || 0) >= lastAtMs && m.type !== 'reaction') {
        lastAtMs = at || 0;
        Object.assign(upd, { lastAt: waTs(at), lastText: wa.previewOf(m), lastDir: m.dir, lastVia: m.via });
        if (m.dir === 'in') upd.lastInAt = waTs(at); // opens the 24-hour reply window
      }
    });
    // "Stop updates" (marketing): no more news to this chat (2026-12-21).
    const stop = list.find((m) => waT.isStopReply(m));
    if (stop) Object.assign(upd, { optedOut: true, optedOutAt: waTs(stop.at) });
    if (added) upd.messageCount = admin.firestore.FieldValue.increment(added);
    unread = wa.unreadAfter(list, isNewMsg, repliedAt);
    if (repliedAt != null) upd.unread = unread;
    else if (unread) upd.unread = admin.firestore.FieldValue.increment(unread);
    batch.set(chatRef, upd, { merge: true });
    await batch.commit();
  }
  // Template approved / rejected by Meta.
  for (const t of parsed.templates || []) {
    if (!t.name.startsWith('wpc_') || !t.lang) continue;
    await db.doc('wa_settings/templates').set({
      byWaba: { [t.wabaId]: { [waT.statusKey(t.name, t.lang)]: { id: t.id, status: t.status, reason: t.reason, at: now } } },
    }, { merge: true });
  }
  // Statuses: a later "delivered" never undoes "read".
  for (const s of parsed.statuses) {
    const ref = db.doc(`wa_chats/${s.key}/messages/${waMsgId(s.wamid)}`);
    const snap = await ref.get();
    const cur = snap.get('status');
    const data = { statusAt: { [s.status]: waTs(s.at) } };
    if ((wa.STATUS_RANK[s.status] || 0) > (wa.STATUS_RANK[cur] || 0)) data.status = s.status;
    if (s.errors.length) data.errors = s.errors;
    if (s.category) data.category = s.category;
    if (s.billable !== null) data.billable = s.billable;
    // stubAt: lets the 90-day cleanup find a status whose message never came.
    if (!snap.exists) Object.assign(data, { stub: true, stubAt: waTs(s.at), wamid: s.wamid, dir: 'out', via: 'unknown' });
    await ref.set(data, { merge: true });
  }
}

exports.waWebhook = onRequest(
  { maxInstances: 1, concurrency: 1, timeoutSeconds: 120, secrets: [WA_APP_SECRET, WA_VERIFY_TOKEN] },
  async (req, res) => {
    if (req.method === 'GET') {
      // Meta's check when the callback URL is saved.
      const ok = req.query['hub.mode'] === 'subscribe' && req.query['hub.verify_token'] === WA_VERIFY_TOKEN.value();
      if (ok) res.status(200).send(String(req.query['hub.challenge'] ?? ''));
      else res.status(403).send('Forbidden');
      return;
    }
    if (req.method !== 'POST' || !wa.signatureOk(req.rawBody, req.get('x-hub-signature-256'), WA_APP_SECRET.value())) {
      res.status(403).send('Forbidden');
      return;
    }
    const db = admin.firestore();
    const body = typeof req.body === 'object' && req.body ? req.body : {};
    const parsed = wa.parseWebhook(body);
    const raw = req.rawBody.toString('utf8');
    const eventRef = await db.collection('wa_events').add({
      at: admin.firestore.Timestamp.now(),
      fields: [...new Set((body.entry || []).flatMap((e) => (e.changes || []).map((c) => c.field)))],
      messages: parsed.messages.length, statuses: parsed.statuses.length, ignored: parsed.ignored,
      body: raw.length < 900000 ? raw : null, size: raw.length,
    });
    try {
      await storeWhatsapp(parsed);
    } catch (e) {
      // Kept in wa_events for a re-run; answering 200 stops Meta re-sending a body we can't read.
      console.error('waWebhook', e);
      await eventRef.update({ error: String(e?.message || e) });
    }
    res.status(200).send('OK');
  },
);

// Sending from WPC (2026-12-20): free text inside the 24-hour window after the
// customer's last message (templates outside it come later). Developer only
// while built (same account as the Odoo pages).
const WA_TOKEN = defineSecret('WA_TOKEN');
const WA_GRAPH = 'https://graph.facebook.com/v27.0';
const WA_WINDOW_MS = 24 * 60 * 60 * 1000;

/**
 * Who calls: {uid, manager, sales}. Managers (the developer account, GMs) use
 * every number; since 2026-12-24 (user) sales executives and KAMs use WhatsApp
 * too: their own number, and a KAM reads their team's (waAccess.js).
 */
async function requireWaUser(req) {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const me = await admin.firestore().doc(`users/${req.auth.uid}`).get();
  const who = { uid: req.auth.uid, manager: odooViewerDoc(me, req.auth.token.email), sales: waA.isWaSales(me.data()) };
  if (!who.manager && !who.sales) throw new HttpsError('permission-denied', 'WhatsApp is not open to you');
  return who;
}

/** Connecting numbers, templates, news, deleting messages: managers only. */
async function requireWaManager(req) {
  const who = await requireWaUser(req);
  if (!who.manager) throw new HttpsError('permission-denied', 'Only the management can do this');
  return who;
}

const waNumberData = async (phoneNumberId) => (phoneNumberId
  ? (await admin.firestore().doc(`wa_numbers/${phoneNumberId}`).get()).data() : undefined);

async function requireWaWrite(who, phoneNumberId) {
  if (who.manager) return;
  if (!waA.mayWrite(who, await waNumberData(phoneNumberId))) {
    throw new HttpsError('permission-denied', 'Only the person who uses this WhatsApp number writes from it');
  }
}

/**
 * Writes ownerId / viewerIds on the numbers and their chats where they differ.
 * [onlyId] = one number; [allChats] = check the chats of unchanged numbers too.
 */
async function refreshWaAccess({ onlyId = null, allChats = false } = {}) {
  const db = admin.firestore();
  const [numbers, usersSnap] = await Promise.all([
    onlyId ? db.doc(`wa_numbers/${onlyId}`).get().then((d) => (d.exists ? [d] : [])) : db.collection('wa_numbers').get().then((s) => s.docs),
    db.collection('users').select('role', 'extraRoles', 'active', 'kamId').get(),
  ]);
  const users = Object.fromEntries(usersSnap.docs.map((d) => [d.id, d.data()]));
  let changed = 0;
  for (const n of numbers) {
    const want = waA.waAccess(n.get('ownerId') || null, users);
    const same = waA.sameAccess(n.data(), want);
    if (same && !allChats && !onlyId) continue;
    if (!same) await n.ref.set(want, { merge: true });
    const chats = await db.collection('wa_chats').where('phoneNumberId', '==', n.id).select('ownerId', 'viewerIds').get();
    const stale = chats.docs.filter((c) => !waA.sameAccess(c.data(), want));
    for (let i = 0; i < stale.length; i += 400) {
      const batch = db.batch();
      for (const c of stale.slice(i, i + 400)) batch.update(c.ref, want);
      await batch.commit();
    }
    changed += stale.length;
  }
  return changed;
}

/** A person's KAM, role or active switch changed (or they were deleted). */
exports.waAccessOnUser = onDocumentWritten({ document: 'users/{uid}', maxInstances: 1, timeoutSeconds: 300 }, async (event) => {
  const b = event.data?.before?.exists ? event.data.before.data() : null;
  const a = event.data?.after?.exists ? event.data.after.data() : null;
  if (!waA.userAffectsWa(b, a)) return;
  const n = await refreshWaAccess();
  if (n) console.log('wa access', event.params.uid, n);
});

async function waGraph(path, body, token) {
  const res = await fetch(`${WA_GRAPH}/${path}`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token || WA_TOKEN.value()}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || data.error) {
    const e = data.error || {};
    console.error('waGraph', path, res.status, JSON.stringify(e));
    throw new HttpsError('failed-precondition', e.error_user_msg || e.message || `WhatsApp refused (${res.status})`, { code: e.code ?? null });
  }
  return data;
}

exports.waSend = onCall({ maxInstances: 5, secrets: [WA_TOKEN] }, async (req) => {
  const who = await requireWaUser(req);
  const chatId = String(req.data?.chatId || '');
  const text = String(req.data?.text || '').trim();
  if (!text) throw new HttpsError('invalid-argument', 'Write a message first');
  if (text.length > 4096) throw new HttpsError('invalid-argument', 'The message is too long (4,096 characters at most)');
  const db = admin.firestore();
  const chatRef = db.doc(`wa_chats/${chatId}`);
  const chat = await chatRef.get();
  if (!chat.exists) throw new HttpsError('not-found', 'Chat not found');
  await requireWaWrite(who, chat.get('phoneNumberId'));
  const lastIn = chat.get('lastInAt')?.toMillis?.() ?? 0;
  if (Date.now() - lastIn > WA_WINDOW_MS) {
    throw new HttpsError('failed-precondition', 'window', { window: true });
  }
  // Reply (2026-12-21): quotes one of this chat's messages, as in WhatsApp.
  let replyTo = null;
  if (req.data?.replyTo) {
    const q = await chatRef.collection('messages').doc(String(req.data.replyTo)).get();
    if (!q.exists || !q.get('wamid') || q.get('deleted')) throw new HttpsError('not-found', 'The message to reply to is gone');
    replyTo = q.get('wamid');
  }
  const sent = await waGraph(`${chat.get('phoneNumberId')}/messages`, {
    messaging_product: 'whatsapp', recipient_type: 'individual', to: chat.get('waId'),
    type: 'text', text: { body: text, preview_url: true },
    ...(replyTo ? { context: { message_id: replyTo } } : {}),
  }, await waTokenFor(chat.get('phoneNumberId')));
  const wamid = sent.messages?.[0]?.id;
  if (!wamid) throw new HttpsError('internal', 'WhatsApp gave no message id');
  const now = admin.firestore.Timestamp.now();
  const msgRef = chatRef.collection('messages').doc(waMsgId(wamid));
  // A status from the webhook may already have arrived: never put it back to "accepted".
  const before = await msgRef.get();
  await msgRef.set({
    wamid, dir: 'out', via: 'crm', type: 'text', text, at: now, receivedAt: now, byId: req.auth.uid,
    ...(replyTo ? { replyTo } : {}),
    ...(before.get('status') ? {} : { status: 'accepted' }),
    stub: admin.firestore.FieldValue.delete(),
  }, { merge: true });
  await chatRef.set({
    lastAt: now, lastText: wa.previewOf({ type: 'text', text }), lastDir: 'out', lastVia: 'crm',
    messageCount: admin.firestore.FieldValue.increment(1), updatedAt: now,
  }, { merge: true });
  return { wamid };
});

/**
 * The token to use for a number: the business token saved when it was
 * connected through Embedded Signup (wa_tokens/{wabaId}), else null = the
 * system user's WA_TOKEN (the test number and numbers assigned by hand).
 */
async function waTokenFor(phoneNumberId) {
  const db = admin.firestore();
  const wabaId = (await db.doc(`wa_numbers/${phoneNumberId}`).get()).get('wabaId');
  if (!wabaId) return null;
  return (await db.doc(`wa_tokens/${wabaId}`).get()).get('token') || null;
}

// ---------------------------------------------------------------------------
// Connect WhatsApp (Embedded Signup, 2026-12-20; developer only while built).
// Logic + tests in waConnect.js. The pop-up runs in the browser (web/wa_signup.js);
// the configuration id lives in wa_settings/signup (not secret; set from the app).
const WA_APP_ID = defineSecret('WA_APP_ID');
const waConnect = require('./waConnect');

/** GET on the Graph API; throws an HttpsError with Meta's words. */
async function waGraphGet(path, query) {
  const url = new URL(`${WA_GRAPH}/${path}`);
  for (const [k, v] of Object.entries(query || {})) url.searchParams.set(k, String(v));
  const res = await fetch(url);
  const data = await res.json().catch(() => ({}));
  if (!res.ok || data.error) {
    console.error('waGraphGet', path, res.status, JSON.stringify(data.error || {}));
    throw new HttpsError('failed-precondition', waConnect.graphError(data, res.status));
  }
  return data;
}

/** {appId, configId} for the browser's pop-up; a developer may save a new configId. */
exports.waSignupConfig = onCall({ maxInstances: 2, secrets: [WA_APP_ID] }, async (req) => {
  await requireWaManager(req);
  const ref = admin.firestore().doc('wa_settings/signup');
  const configId = req.data?.configId == null ? null : String(req.data.configId).trim();
  if (configId !== null) {
    if (!/^\d{5,25}$/.test(configId)) throw new HttpsError('invalid-argument', 'The configuration ID is a number');
    await ref.set({ configId, updatedBy: req.auth.uid, updatedAt: admin.firestore.Timestamp.now() }, { merge: true });
  }
  const saved = (await ref.get()).get('configId') || '';
  return { appId: WA_APP_ID.value(), configId: saved, graphVersion: WA_GRAPH.split('/').pop() };
});

/** Finishes Embedded Signup: see waConnect.js for the steps. */
exports.waConnect = onCall(
  { maxInstances: 2, timeoutSeconds: 120, secrets: [WA_APP_ID, WA_APP_SECRET] },
  async (req) => {
    await requireWaManager(req);
    const d = req.data || {};
    const code = String(d.code || '');
    if (!code) throw new HttpsError('invalid-argument', 'The sign-up gave no code. Please try again.');
    const coexistence = d.coexistence !== false;
    const appId = WA_APP_ID.value();
    const appSecret = WA_APP_SECRET.value();
    const db = admin.firestore();

    // 1. Code → business token (the code works once and only for a few minutes).
    const tok = await waGraphGet('oauth/access_token', { client_id: appId, client_secret: appSecret, code });
    const token = tok.access_token;
    if (!token) throw new HttpsError('internal', 'Meta gave no token');

    // 2. Which accounts the token really covers.
    const dbg = await waGraphGet('debug_token', { input_token: token, access_token: `${appId}|${appSecret}` });
    const granted = waConnect.wabaIdsOf(dbg.data?.granular_scopes);
    const w = waConnect.pickWaba(d.wabaId, granted);
    if (w.error) throw new HttpsError('failed-precondition', w.error);
    const wabaId = w.wabaId;

    // 3. The number must be in that account.
    const nums = await waGraphGet(`${wabaId}/phone_numbers`, {
      fields: 'id,display_phone_number,verified_name,quality_rating,platform_type,code_verification_status',
      access_token: token,
    });
    const n = waConnect.pickNumber(d.phoneNumberId, nums.data);
    if (n.error) throw new HttpsError('failed-precondition', n.error);
    const phoneNumberId = n.phoneNumberId;
    const now = admin.firestore.Timestamp.now();

    // The token first: later steps may fail, and it's needed to try them again.
    await db.doc(`wa_tokens/${wabaId}`).set({
      token, wabaId, businessId: String(d.businessId || '') || null, at: now, byId: req.auth.uid,
      expiresIn: tok.expires_in ?? null,
    });

    // 4–5. Webhooks, then history / registration. A failed step is reported, not fatal.
    const steps = [];
    let pin = null;
    for (const step of waConnect.connectSteps(coexistence)) {
      try {
        if (step === 'subscribe') await waGraph(`${wabaId}/subscribed_apps`, {}, token);
        if (step === 'syncContacts') {
          await waGraph(`${phoneNumberId}/smb_app_data`, { messaging_product: 'whatsapp', sync_type: 'smb_app_state_sync' }, token);
        }
        if (step === 'syncHistory') {
          await waGraph(`${phoneNumberId}/smb_app_data`, { messaging_product: 'whatsapp', sync_type: 'history' }, token);
        }
        if (step === 'register') {
          pin = waConnect.newPin();
          await waGraph(`${phoneNumberId}/register`, { messaging_product: 'whatsapp', pin }, token);
        }
        steps.push({ step, ok: true });
      } catch (e) {
        steps.push({ step, ok: false, error: String(e?.message || e) });
        if (step === 'register') pin = null;
      }
    }
    if (pin) await db.doc(`wa_tokens/${wabaId}`).set({ pins: { [phoneNumberId]: pin } }, { merge: true });

    const info = (nums.data || []).find((x) => String(x.id) === phoneNumberId) || {};
    const ownerId = String(d.ownerId || req.auth.uid);
    const fields = waConnect.numberFields(info);
    await db.doc(`wa_numbers/${phoneNumberId}`).set({
      ...fields, wabaId, businessId: String(d.businessId || '') || null, coexistence,
      ownerId, connectedBy: req.auth.uid, connectedAt: now, connectSteps: steps,
      ...(coexistence ? { historyRequestedAt: now } : {}),
    }, { merge: true });
    await refreshWaAccess({ onlyId: phoneNumberId });
    return { phoneNumberId, wabaId, display: fields.displayText || fields.display || '', verifiedName: fields.verifiedName || '', steps };
  },
);

/** Who uses a connected number (their chats are theirs). */
exports.waSetNumberOwner = onCall({ maxInstances: 2 }, async (req) => {
  await requireWaManager(req);
  // Also the number's own name (`label`) and the ONE number that sends
  // news (`broadcast`), 2026-12-21 (user). Each key only when sent.
  const db = admin.firestore();
  const d = req.data || {};
  const id = String(d.phoneNumberId || '');
  const ref = db.doc(`wa_numbers/${id}`);
  if (!id || !(await ref.get()).exists) throw new HttpsError('not-found', 'Number not found');
  const now = admin.firestore.Timestamp.now();
  const batch = db.batch();
  const upd = {};
  if ('ownerId' in d) {
    const ownerId = String(d.ownerId || '');
    if (ownerId && !(await db.doc(`users/${ownerId}`).get()).exists) throw new HttpsError('not-found', 'Person not found');
    Object.assign(upd, { ownerId: ownerId || null, ownerSetBy: req.auth.uid, ownerSetAt: now });
  }
  if ('label' in d) upd.label = String(d.label || '').replace(/\s+/g, ' ').trim().slice(0, 40);
  if ('broadcast' in d) {
    upd.broadcast = d.broadcast === true;
    if (upd.broadcast) {
      const others = await db.collection('wa_numbers').where('broadcast', '==', true).get();
      for (const o of others.docs) if (o.id !== id) batch.update(o.ref, { broadcast: false });
    }
  }
  if (!Object.keys(upd).length) return { ok: true };
  batch.update(ref, upd);
  await batch.commit();
  if ('ownerId' in d) await refreshWaAccess({ onlyId: id });
  return { ok: true };
});

// ---------------------------------------------------------------------------
// WhatsApp media (2026-12-21, user decisions 2026-12-20): photos, voice notes,
// video, documents and stickers of messages that arrive from now on (live
// incoming + phone-app echoes) are downloaded from Meta into Storage
// wa_media/{chatId}/{msgId}.{ext}; voice notes (OGG / Opus) also as M4A for
// Safari / iPhones. Earlier messages and the onboarding history are never
// downloaded. Meta's media id lasts 30 days, its download link 5 minutes:
// fetched at once. Storage: developer read only (storage.rules).
const { execFile } = require('node:child_process');
const os = require('node:os');
const fsp = require('node:fs/promises');
const pathMod = require('node:path');

async function waMediaBytes(mediaId, phoneNumberId, token) {
  const auth = { Authorization: `Bearer ${token}` };
  const infoRes = await fetch(`${WA_GRAPH}/${mediaId}?phone_number_id=${phoneNumberId}`, { headers: auth });
  const info = await infoRes.json().catch(() => ({}));
  if (!infoRes.ok || info.error || !info.url) {
    throw new Error(info.error?.message || `Meta gave no file (${infoRes.status})`);
  }
  if (Number(info.file_size) > wa.MEDIA_MAX_BYTES) return { tooBig: true, size: Number(info.file_size), mime: info.mime_type };
  const fileRes = await fetch(info.url, { headers: auth });
  if (!fileRes.ok) throw new Error(`Download refused (${fileRes.status})`);
  const buf = Buffer.from(await fileRes.arrayBuffer());
  return { buf, mime: info.mime_type || fileRes.headers.get('content-type') || 'application/octet-stream' };
}

/** Runs [fn](inFile, dir) on [buf] written to a temporary folder. */
async function waWithTmp(buf, ext, fn) {
  const dir = await fsp.mkdtemp(pathMod.join(os.tmpdir(), 'wa-'));
  const inFile = pathMod.join(dir, `in.${ext}`);
  try {
    await fsp.writeFile(inFile, buf);
    return await fn(inFile, dir);
  } finally {
    await fsp.rm(dir, { recursive: true, force: true });
  }
}

const waFfmpeg = (args) => new Promise((resolve) => execFile(require('ffmpeg-static'), args, { timeout: 120000 },
  (e, _o, err) => resolve({ ok: !e, err: String(err || e?.message || '') })));

/** OGG / Opus → M4A (AAC) with the bundled ffmpeg. */
const waToM4a = (buf) => waWithTmp(buf, 'ogg', async (inFile, dir) => {
  const outFile = pathMod.join(dir, 'out.m4a');
  const r = await waFfmpeg(['-hide_banner', '-loglevel', 'error', '-y', '-i', inFile, '-vn', '-c:a', 'aac', '-b:a', '64k', '-movflags', '+faststart', outFile]);
  if (!r.ok) throw new Error(r.err.slice(0, 300));
  return fsp.readFile(outFile);
});

/** A still of a video (1 s in, else the first frame), 480 px wide JPEG. */
const waVideoThumb = (buf, ext) => waWithTmp(buf, ext, async (inFile, dir) => {
  const outFile = pathMod.join(dir, 'thumb.jpg');
  for (const at of ['1', '0']) {
    const r = await waFfmpeg(['-hide_banner', '-loglevel', 'error', '-y', '-ss', at, '-i', inFile, '-frames:v', '1', '-vf', 'scale=480:-2', '-q:v', '4', outFile]);
    if (r.ok && (await fsp.stat(outFile).catch(() => null))?.size) return fsp.readFile(outFile);
  }
  return null;
});

/** Length in seconds of a voice note / video (ffmpeg prints it, then stops: no output given). */
const waLength = (buf, ext) => waWithTmp(buf, ext, async (inFile) => wa.parseDuration((await waFfmpeg(['-hide_banner', '-i', inFile])).err));

exports.waMediaFetch = onDocumentWritten(
  { document: 'wa_chats/{chatId}/messages/{msgId}', maxInstances: 3, memory: '1GiB', timeoutSeconds: 300, secrets: [WA_TOKEN] },
  async (event) => {
    const before = event.data?.before?.exists ? event.data.before.data() : null;
    const after = event.data?.after?.exists ? event.data.after.data() : null;
    if (!wa.wantsMedia(before, after)) return;
    const { chatId, msgId } = event.params;
    const ref = event.data.after.ref;
    const phoneNumberId = chatId.split('_')[0];
    const now = admin.firestore.Timestamp.now();
    try {
      const token = (await waTokenFor(phoneNumberId)) || WA_TOKEN.value();
      const got = await waMediaBytes(after.media.id, phoneNumberId, token);
      if (got.tooBig) {
        await ref.update({ 'media.error': 'tooBig', 'media.size': got.size, 'media.errorAt': now });
        return;
      }
      const mime = wa.baseMime(got.mime) || 'application/octet-stream';
      const bucket = admin.storage().bucket();
      const path = wa.mediaPath(chatId, msgId, wa.mediaExt(mime, after.media.filename));
      await bucket.file(path).save(got.buf, { resumable: false, contentType: mime });
      const upd = { 'media.path': path, 'media.size': got.buf.length, 'media.savedMime': mime, 'media.savedAt': now };
      if (mime.startsWith('video/')) {
        const jpg = await waVideoThumb(got.buf, wa.mediaExt(mime, after.media.filename)).catch((e) => {
          console.error('waMediaFetch thumb', chatId, msgId, e);
          return null;
        });
        if (jpg) {
          const thumbPath = wa.mediaPath(chatId, `${msgId}_thumb`, 'jpg');
          await bucket.file(thumbPath).save(jpg, { resumable: false, contentType: 'image/jpeg' });
          upd['media.thumbPath'] = thumbPath;
        }
      }
      if (wa.hasLength(mime)) {
        const seconds = await waLength(got.buf, wa.mediaExt(mime, after.media.filename)).catch(() => null);
        if (seconds) upd['media.seconds'] = seconds;
      }
      if (wa.needsM4a(mime)) {
        try {
          const m4a = await waToM4a(got.buf);
          const m4aPath = wa.mediaPath(chatId, msgId, 'm4a');
          await bucket.file(m4aPath).save(m4a, { resumable: false, contentType: 'audio/mp4' });
          upd['media.m4aPath'] = m4aPath;
        } catch (e) {
          console.error('waMediaFetch m4a', chatId, msgId, e);
          upd['media.m4aError'] = String(e?.message || e).slice(0, 300);
        }
      }
      await ref.update(upd);
    } catch (e) {
      console.error('waMediaFetch', chatId, msgId, e);
      await ref.update({ 'media.error': String(e?.message || e).slice(0, 300), 'media.errorAt': now });
    }
  },
);

// 90 days (user decision 2026-12-20): every night messages older than that go,
// with their media files; a chat left with no messages goes too, and so do the
// raw webhook bodies (wa_events) older than that.
async function waDeleteMessages(chatRef, field, cutoff, bucket) {
  let n = 0;
  for (;;) {
    const snap = await chatRef.collection('messages').where(field, '<', cutoff).limit(300).get();
    if (snap.empty) return n;
    const files = snap.docs.flatMap((d) => [d.get('media.path'), d.get('media.m4aPath')]).filter(Boolean);
    await Promise.all(files.map((f) => bucket.file(f).delete({ ignoreNotFound: true }).catch((e) => console.error('waCleanup file', f, e))));
    const batch = admin.firestore().batch();
    snap.docs.forEach((d) => batch.delete(d.ref));
    await batch.commit();
    n += snap.docs.filter((d) => d.get('stub') !== true).length;
  }
}

exports.waCleanup = onSchedule(
  { schedule: '20 3 * * *', timeZone: 'Asia/Riyadh', timeoutSeconds: 540, memory: '512MiB' },
  async () => {
    const db = admin.firestore();
    const bucket = admin.storage().bucket();
    const cutoff = admin.firestore.Timestamp.fromMillis(wa.keepCutoff(Date.now()));
    let messages = 0, chats = 0, events = 0;
    for (const chat of (await db.collection('wa_chats').get()).docs) {
      const n = (await waDeleteMessages(chat.ref, 'at', cutoff, bucket)) + (await waDeleteMessages(chat.ref, 'stubAt', cutoff, bucket));
      messages += n;
      const left = await chat.ref.collection('messages').limit(1).get();
      if (left.empty) {
        await bucket.deleteFiles({ prefix: `wa_media/${chat.id}/` }).catch((e) => console.error('waCleanup files', chat.id, e));
        await chat.ref.delete();
        chats++;
      } else if (n) {
        await chat.ref.update({ messageCount: admin.firestore.FieldValue.increment(-n) });
      }
    }
    for (;;) {
      const snap = await db.collection('wa_events').where('at', '<', cutoff).limit(400).get();
      if (snap.empty) break;
      const batch = db.batch();
      snap.docs.forEach((d) => batch.delete(d.ref));
      await batch.commit();
      events += snap.size;
    }
    await refreshWaAccess({ allChats: true }); // puts right whatever a failed run left
    console.log('waCleanup', { messages, chats, events });
  },
);

// Forward (2026-12-21): a message to other chats, each only inside its
// 24-hour window. Files are uploaded again to the target number (a media id
// belongs to one number) and copied in Storage, so each chat keeps its own
// file for its own 90 days.
async function waUploadMedia(phoneNumberId, buf, mime, filename, token) {
  const fd = new FormData();
  fd.append('messaging_product', 'whatsapp');
  fd.append('type', mime);
  fd.append('file', new Blob([buf], { type: mime }), filename);
  const res = await fetch(`${WA_GRAPH}/${phoneNumberId}/media`, {
    method: 'POST', headers: { Authorization: `Bearer ${token || WA_TOKEN.value()}` }, body: fd,
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || !data.id) {
    console.error('waUploadMedia', res.status, JSON.stringify(data.error || {}));
    throw new HttpsError('failed-precondition', data.error?.error_user_msg || data.error?.message || `WhatsApp refused the file (${res.status})`);
  }
  return data.id;
}

exports.waForward = onCall({ maxInstances: 3, timeoutSeconds: 300, memory: '1GiB', secrets: [WA_TOKEN] }, async (req) => {
  const who = await requireWaUser(req);
  const db = admin.firestore();
  const bucket = admin.storage().bucket();
  const fromChatId = String(req.data?.chatId || '');
  const msgId = String(req.data?.msgId || '');
  const toIds = (Array.isArray(req.data?.toChatIds) ? req.data.toChatIds : []).map(String).slice(0, 20);
  const src = await db.doc(`wa_chats/${fromChatId}/messages/${msgId}`).get();
  if (!src.exists || src.get('deleted')) throw new HttpsError('not-found', 'Message not found');
  if (!who.manager && !waA.mayRead(who, await waNumberData(fromChatId.split('_')[0]))) {
    throw new HttpsError('permission-denied', 'This chat is not yours');
  }
  const m = src.data();
  const media = m.media || null;
  const as = media ? wa.sendAs(m.type, media.savedMime || media.mime) : 'text';
  if (media && (!media.path || !as)) throw new HttpsError('failed-precondition', 'This file was not kept, so it can\'t be forwarded');
  if (!media && !String(m.text || '').trim()) throw new HttpsError('failed-precondition', 'Only text, photos, videos, voice notes and documents can be forwarded');

  const snaps = toIds.length ? await db.getAll(...toIds.map((id) => db.doc(`wa_chats/${id}`))) : [];
  for (const id of new Set(snaps.filter((c) => c.exists).map((c) => c.get('phoneNumberId')))) await requireWaWrite(who, id);
  const chats = {};
  snaps.forEach((c) => { if (c.exists) chats[c.id] = { ...c.data(), lastInAtMs: c.get('lastInAt')?.toMillis?.() ?? 0 }; });
  const t = wa.forwardTargets(fromChatId, toIds, chats, Date.now(), WA_WINDOW_MS);
  const buf = media ? (await bucket.file(media.path).download())[0] : null;
  const mime = media ? wa.baseMime(media.savedMime || media.mime) : null;
  const sent = [], failed = [];
  for (const id of t.send) {
    const c = chats[id];
    try {
      const token = await waTokenFor(c.phoneNumberId);
      let body;
      if (media) {
        const filename = media.filename || `${m.type}.${wa.mediaExt(mime, null)}`;
        const mediaId = await waUploadMedia(c.phoneNumberId, buf, mime, filename, token);
        body = wa.mediaBody(c.waId, as, mediaId, { caption: m.text || '', filename, voice: media.voice === true });
      } else {
        body = { messaging_product: 'whatsapp', recipient_type: 'individual', to: c.waId, type: 'text', text: { body: m.text, preview_url: true } };
      }
      const res = await waGraph(`${c.phoneNumberId}/messages`, body, token);
      const wamid = res.messages?.[0]?.id;
      if (!wamid) throw new Error('WhatsApp gave no message id');
      const now = admin.firestore.Timestamp.now();
      const newId = waMsgId(wamid);
      let copy = null;
      if (media) {
        copy = { ...media, id: body[as].id, forwarded: true };
        for (const k of ['path', 'm4aPath', 'thumbPath']) {
          if (!media[k]) continue;
          const ext = media[k].split('.').pop();
          const dest = wa.mediaPath(id, k === 'thumbPath' ? `${newId}_thumb` : newId, ext);
          await bucket.file(media[k]).copy(bucket.file(dest));
          copy[k] = dest;
        }
        delete copy.error;
      }
      const ref = db.doc(`wa_chats/${id}/messages/${newId}`);
      const before = await ref.get();
      await ref.set({
        wamid, dir: 'out', via: 'crm', type: media ? (as === 'document' && m.type !== 'document' ? 'document' : m.type) : 'text',
        text: m.text || '', at: now, receivedAt: now, byId: req.auth.uid, forwardedFrom: { chatId: fromChatId, msgId },
        ...(copy ? { media: copy } : {}),
        ...(before.get('status') ? {} : { status: 'accepted' }),
        stub: admin.firestore.FieldValue.delete(), stubAt: admin.firestore.FieldValue.delete(),
      }, { merge: true });
      await db.doc(`wa_chats/${id}`).set({
        lastAt: now, lastText: wa.previewOf({ type: m.type, text: m.text || '' }), lastDir: 'out', lastVia: 'crm',
        messageCount: admin.firestore.FieldValue.increment(1), updatedAt: now,
      }, { merge: true });
      sent.push(id);
    } catch (e) {
      console.error('waForward', id, e);
      failed.push({ id, error: String(e?.message || e).slice(0, 200) });
    }
  }
  return { sent, closed: t.closed, failed };
});

// Delete (2026-12-21): removes a message's content and file FROM WPC only —
// the Cloud API can't take back a message on the customer's phone. A line
// "deleted by … at …" stays in the chat so management sees something was removed.
exports.waDeleteMessage = onCall({ maxInstances: 3 }, async (req) => {
  await requireWaManager(req);
  const db = admin.firestore();
  const chatId = String(req.data?.chatId || '');
  const ref = db.doc(`wa_chats/${chatId}/messages/${String(req.data?.msgId || '')}`);
  const snap = await ref.get();
  if (!snap.exists) throw new HttpsError('not-found', 'Message not found');
  if (snap.get('deleted')) return { ok: true };
  const media = snap.get('media') || {};
  const bucket = admin.storage().bucket();
  await Promise.all(['path', 'm4aPath', 'thumbPath'].filter((k) => media[k])
    .map((k) => bucket.file(media[k]).delete({ ignoreNotFound: true })));
  const now = admin.firestore.Timestamp.now();
  const del = admin.firestore.FieldValue.delete();
  await ref.update({ ...wa.deletedFields(req.auth.uid, now), media: del, location: del, contacts: del, reaction: del });
  const chatRef = db.doc(`wa_chats/${chatId}`);
  const chat = await chatRef.get();
  if (chat.get('lastAt')?.toMillis?.() === snap.get('at')?.toMillis?.()) await chatRef.update({ lastText: '🚫' });
  return { ok: true };
});

// ---------------------------------------------------------------------------
// Templates (2026-12-21, user: quotation, invoice, statement, marketing news;
// English + Arabic). Definitions in waTemplates.js; created in every connected
// WhatsApp account (WABA) and approved by Meta; statuses in
// wa_settings/templates {byWaba: {wabaId: {"wpc_quotation:en": {id, status, reason}}}}
// (also kept up to date by the webhook field message_template_status_update).

/** Connected accounts: {wabaId: token|null (= WA_TOKEN)} from wa_numbers + wa_tokens. */
async function waAccounts() {
  const db = admin.firestore();
  const numbers = (await db.collection('wa_numbers').get()).docs.map((d) => ({ id: d.id, ...d.data() }));
  const accounts = {};
  for (const n of numbers) {
    if (!n.wabaId || n.wabaId in accounts) continue;
    accounts[n.wabaId] = (await db.doc(`wa_tokens/${n.wabaId}`).get()).get('token') || null;
  }
  return { numbers, accounts };
}

/** Meta's example file for a template header: resumable upload → handle. */
async function waHeaderHandle(appId, token, buf, mime, name) {
  const start = await fetch(`${WA_GRAPH}/${appId}/uploads?file_name=${encodeURIComponent(name)}&file_length=${buf.length}&file_type=${encodeURIComponent(mime)}`, {
    method: 'POST', headers: { Authorization: `Bearer ${token}` },
  });
  const s = await start.json().catch(() => ({}));
  if (!start.ok || !s.id) throw new Error(s.error?.message || `Upload refused (${start.status})`);
  const up = await fetch(`${WA_GRAPH}/${s.id}`, {
    method: 'POST', headers: { Authorization: `OAuth ${token}`, file_offset: '0' }, body: buf,
  });
  const u = await up.json().catch(() => ({}));
  if (!up.ok || !u.h) throw new Error(u.error?.message || `Upload refused (${up.status})`);
  return u.h;
}

async function waTemplateStatuses(wabaId, token) {
  const url = new URL(`${WA_GRAPH}/${wabaId}/message_templates`);
  url.searchParams.set('fields', 'id,name,language,status,category,rejected_reason');
  url.searchParams.set('limit', '200');
  const res = await fetch(url, { headers: { Authorization: `Bearer ${token}` } });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || data.error) throw new Error(data.error?.message || `Meta refused (${res.status})`);
  return waT.statusesOf(data.data);
}

/**
 * {action: 'status' | 'create'}: reads every account's statuses (create:
 * first makes the missing ones). Answers definitions + statuses + numbers.
 */
exports.waTemplates = onCall({ maxInstances: 2, timeoutSeconds: 300, secrets: [WA_TOKEN, WA_APP_ID] }, async (req) => {
  const who = await requireWaUser(req);
  const db = admin.firestore();
  const { numbers: allNumbers, accounts } = await waAccounts();
  const create = req.data?.action === 'create';
  if (create && !who.manager) throw new HttpsError('permission-denied', 'Only the management can do this');
  // The sales team: only the numbers they send from, with the saved statuses
  // (kept fresh by the webhook) instead of asking Meta.
  const numbers = allNumbers.filter((n) => waA.mayWrite(who, n));
  const byWaba = {};
  const errors = [];
  let sampleImage = null;
  if (!who.manager) {
    const saved = (await db.doc('wa_settings/templates').get()).get('byWaba') || {};
    for (const { wabaId } of numbers) {
      byWaba[wabaId] = Object.fromEntries(Object.entries(saved[wabaId] || {})
        .map(([k, v]) => [k, { id: v.id ?? null, status: v.status ?? '', reason: v.reason ?? null }]));
    }
  }
  for (const [wabaId, own] of who.manager ? Object.entries(accounts) : []) {
    const token = own || WA_TOKEN.value();
    try {
      let st = await waTemplateStatuses(wabaId, token);
      if (create) {
        for (const { key, lang } of waT.missing(st)) {
          const def = waT.TEMPLATES[key];
          try {
            const isDoc = def.header === 'DOCUMENT';
            if (!isDoc && !sampleImage) sampleImage = await fsp.readFile(pathMod.join(__dirname, 'assets', 'wa_sample.png'));
            const handle = await waHeaderHandle(WA_APP_ID.value(), token, isDoc ? waT.samplePdf() : sampleImage,
              isDoc ? 'application/pdf' : 'image/png', isDoc ? 'sample.pdf' : 'sample.png');
            await waGraph(`${wabaId}/message_templates`, waT.createBody(def, lang, handle), token);
          } catch (e) {
            errors.push({ wabaId, name: def.name, lang, error: String(e?.message || e).slice(0, 300) });
          }
        }
        st = await waTemplateStatuses(wabaId, token);
      }
      byWaba[wabaId] = st;
    } catch (e) {
      errors.push({ wabaId, error: String(e?.message || e).slice(0, 300) });
    }
  }
  const now = admin.firestore.Timestamp.now();
  if (who.manager && Object.keys(byWaba).length) await db.doc('wa_settings/templates').set({ byWaba, at: now }, { merge: false });
  return {
    templates: Object.entries(waT.TEMPLATES).map(([key, d]) => ({
      key, name: d.name, category: d.category, header: d.header, params: d.params, text: d.text, footer: waT.FOOTER,
      stopButton: d.stopButton || null,
    })),
    byWaba,
    numbers: numbers.map((n) => ({
      phoneNumberId: n.id, display: n.display || '', verifiedName: n.verifiedName || '', wabaId: n.wabaId || '', ownerId: n.ownerId || null,
      label: n.label || '', broadcast: n.broadcast === true,
    })),
    errors,
  };
});

/** Is template [name]/[lang] approved in the account of [phoneNumberId]? */
async function waTemplateApproved(phoneNumberId, name, lang) {
  const db = admin.firestore();
  const wabaId = (await db.doc(`wa_numbers/${phoneNumberId}`).get()).get('wabaId');
  const st = (await db.doc('wa_settings/templates').get()).get(`byWaba.${wabaId}`) || {};
  return st[waT.statusKey(name, lang)]?.status === 'APPROVED';
}

/**
 * Sends one template message (or, inside the 24-hour window, the same text
 * and file as a normal free message) and stores it in the chat like any other.
 * [file] = {buf, mime, name, mediaId (already uploaded to that number)}.
 */
async function waDeliver({ phoneNumberId, token, to, key, lang, params, file, byId, clientId }) {
  const db = admin.firestore();
  const def = waT.TEMPLATES[key];
  const chatId = wa.chatKey(phoneNumberId, to);
  const chatRef = db.doc(`wa_chats/${chatId}`);
  const chat = await chatRef.get();
  if (key === 'news' && chat.get('optedOut')) return { skipped: 'optedOut', chatId };
  const lastIn = chat.get('lastInAt')?.toMillis?.() ?? 0;
  const open = Date.now() - lastIn <= WA_WINDOW_MS;
  if (!open && !(await waTemplateApproved(phoneNumberId, def.name, lang))) {
    throw new HttpsError('failed-precondition', 'notApproved', { notApproved: true });
  }
  const media = { id: file.mediaId, filename: file.name };
  const body = open ? waT.freeBody(def, lang, to, params, media) : waT.templateBody(def, lang, to, params, media);
  const res = await waGraph(`${phoneNumberId}/messages`, body, token);
  const wamid = res.messages?.[0]?.id;
  if (!wamid) throw new HttpsError('internal', 'WhatsApp gave no message id');
  const now = admin.firestore.Timestamp.now();
  const msgId = waMsgId(wamid);
  const ext = wa.mediaExt(file.mime, file.name);
  const path = wa.mediaPath(chatId, msgId, ext);
  await admin.storage().bucket().file(path).save(file.buf, { resumable: false, contentType: file.mime });
  const text = waT.fillText(def, lang, params);
  const type = def.header === 'DOCUMENT' ? 'document' : 'image';
  const ref = chatRef.collection('messages').doc(msgId);
  const before = await ref.get();
  await ref.set({
    wamid, dir: 'out', via: 'crm', type, text, at: now, receivedAt: now, byId,
    media: { id: file.mediaId, mime: file.mime, savedMime: file.mime, filename: def.header === 'DOCUMENT' ? file.name : null, path, size: file.buf.length, savedAt: now },
    template: open ? null : { name: def.name, lang, key },
    ...(clientId ? { clientId } : {}),
    ...(before.get('status') ? {} : { status: 'accepted' }),
    stub: admin.firestore.FieldValue.delete(), stubAt: admin.firestore.FieldValue.delete(),
  }, { merge: true });
  await chatRef.set({
    phoneNumberId, waId: to, updatedAt: now, ...waA.chatAccess(await waNumberData(phoneNumberId)), lastAt: now, lastText: wa.previewOf({ type, text }), lastDir: 'out', lastVia: 'crm',
    messageCount: admin.firestore.FieldValue.increment(1),
    ...(chat.exists ? {} : { firstAt: now, unread: 0 }),
  }, { merge: true });
  return { chatId, wamid, template: !open };
}

function waFileFrom(data, allowed) {
  const b64 = String(data?.base64 || '');
  if (!b64) throw new HttpsError('invalid-argument', 'No file');
  const buf = Buffer.from(b64, 'base64');
  if (buf.length > 9 * 1024 * 1024) throw new HttpsError('invalid-argument', 'The file is too big (9 MB at most)');
  const mime = wa.baseMime(data.mime);
  if (!allowed.includes(mime)) throw new HttpsError('invalid-argument', `Files of type ${mime || '?'} can't go in this message`);
  return { buf, mime, name: String(data.name || 'file').slice(0, 200) };
}

/**
 * Quotation / invoice / statement: {phoneNumberId, to (phone), key, lang,
 * params, file {base64, mime 'application/pdf', name}, clientId?}.
 */
exports.waSendTemplate = onCall({ maxInstances: 3, timeoutSeconds: 120, memory: '512MiB', secrets: [WA_TOKEN] }, async (req) => {
  const who = await requireWaUser(req);
  const d = req.data || {};
  const key = String(d.key || '');
  const def = waT.TEMPLATES[key];
  if (!def || def.header !== 'DOCUMENT') throw new HttpsError('invalid-argument', 'Unknown template');
  const lang = waT.LANGS.includes(d.lang) ? d.lang : 'en';
  const params = Array.isArray(d.params) ? d.params.map(String) : [];
  const problems = waT.paramProblems(def, params);
  if (problems.length) throw new HttpsError('invalid-argument', problems.join(', '));
  const to = waT.waIdFromPhone(d.to);
  if (!to) throw new HttpsError('invalid-argument', 'That phone number has no WhatsApp form (mobile numbers with the country code)');
  const phoneNumberId = String(d.phoneNumberId || '');
  if (!(await admin.firestore().doc(`wa_numbers/${phoneNumberId}`).get()).exists) throw new HttpsError('not-found', 'That WhatsApp number is not connected');
  await requireWaWrite(who, phoneNumberId);
  const file = waFileFrom(d.file, ['application/pdf']);
  const token = await waTokenFor(phoneNumberId);
  file.mediaId = await waUploadMedia(phoneNumberId, file.buf, file.mime, file.name, token);
  return waDeliver({ phoneNumberId, token, to, key, lang, params, file, byId: req.auth.uid, clientId: d.clientId ? String(d.clientId) : null });
});

/**
 * Marketing news to many: {phoneNumberId, image {base64, mime, name},
 * text {en, ar}, recipients [{to, name, lang}]} (≤ 50 a call; the app sends
 * in batches). Chats that pressed "Stop updates" are skipped.
 */
exports.waSendNews = onCall({ maxInstances: 2, timeoutSeconds: 540, memory: '512MiB', secrets: [WA_TOKEN] }, async (req) => {
  await requireWaManager(req);
  const d = req.data || {};
  const phoneNumberId = String(d.phoneNumberId || '');
  if (!(await admin.firestore().doc(`wa_numbers/${phoneNumberId}`).get()).exists) throw new HttpsError('not-found', 'That WhatsApp number is not connected');
  // One number sends news (2026-12-21, user): once chosen, no other.
  const bc = await admin.firestore().collection('wa_numbers').where('broadcast', '==', true).limit(1).get();
  if (!bc.empty && bc.docs[0].id !== phoneNumberId) throw new HttpsError('failed-precondition', 'notBroadcastNumber');
  const recipients = (Array.isArray(d.recipients) ? d.recipients : []).slice(0, 50);
  const text = { en: waT.cleanParam(d.text?.en), ar: waT.cleanParam(d.text?.ar) };
  if (!text.en && !text.ar) throw new HttpsError('invalid-argument', 'Write the news first');
  const file = waFileFrom(d.image, ['image/jpeg', 'image/png']);
  const token = await waTokenFor(phoneNumberId);
  file.mediaId = await waUploadMedia(phoneNumberId, file.buf, file.mime, file.name, token);
  const results = [];
  for (const r of recipients) {
    const to = waT.waIdFromPhone(r.to);
    // A language with no text falls back to the other one.
    const lang = (r.lang === 'ar' && text.ar) || !text.en ? 'ar' : 'en';
    if (!to) { results.push({ to: r.to, error: 'badNumber' }); continue; }
    try {
      const out = await waDeliver({
        phoneNumberId, token, to, key: 'news', lang, params: [waT.cleanParam(r.name, 60) || (lang === 'ar' ? 'عميلنا العزيز' : 'there'), text[lang]],
        file, byId: req.auth.uid, clientId: r.clientId ? String(r.clientId) : null,
      });
      results.push({ to, ...(out.skipped ? { skipped: out.skipped } : { ok: true, template: out.template }) });
    } catch (e) {
      results.push({ to, error: e?.message === 'notApproved' ? 'notApproved' : String(e?.message || e).slice(0, 200) });
    }
  }
  return { results };
});

/** Opening a chat in WPC clears its unread count (no read receipt to the customer yet). */
exports.waMarkRead = onCall({ maxInstances: 5 }, async (req) => {
  const who = await requireWaUser(req);
  // One chat, or several ("Mark all as read", 2026-12-22).
  const ids = [...new Set((Array.isArray(req.data?.chatIds) ? req.data.chatIds : [req.data?.chatId]).map((x) => String(x || '')))]
    .filter((id) => id && !id.includes('/')).slice(0, 300);
  if (!ids.length) throw new HttpsError('invalid-argument', 'chatId');
  const db = admin.firestore();
  const snaps = await db.getAll(...ids.map((id) => db.doc(`wa_chats/${id}`)));
  // A KAM looking at a team member's chat never clears that person's badge.
  const own = new Map();
  for (const id of new Set(snaps.filter((c) => c.exists).map((c) => c.get('phoneNumberId')))) {
    own.set(id, who.manager || waA.mayWrite(who, await waNumberData(id)));
  }
  const batch = db.batch();
  for (const d of snaps) if (d.get('unread') && own.get(d.get('phoneNumberId'))) batch.update(d.ref, { unread: 0 });
  await batch.commit();
  return { ok: true };
});
