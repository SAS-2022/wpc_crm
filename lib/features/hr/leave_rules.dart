import 'package:intl/intl.dart';

import '../../core/app_user.dart';
import '../attendance/absence.dart' show smActsAsHr;
import '../notifications/notifications.dart' show directManagersOf, isDepartmentHead;

/// "My leave" (own balances and new requests). Greyed out 2026-10-20 until
/// the module was finished; open to every employee since 2026-10-30.
const myLeaveEnabled = true;

/// One kind of leave (or a non-leave request such as a salary certificate),
/// set by HR in Firestore `settings/leaveTypes` {types: [...]}. Until HR
/// saves the list, [LeaveType.defaults] apply.
/// The leave type for days someone couldn't come for reasons outside their
/// control (rain, closed roads); keeps no balance.
const excusedLeaveTypeId = 'excused';

/// [saved] (HR's list) with the built-in types the app relies on added at
/// the end when missing (lists saved before they existed).
List<LeaveType> withBuiltInTypes(List<LeaveType> saved) => [
      ...saved,
      if (!saved.any((t) => t.id == excusedLeaveTypeId)) LeaveType.defaults.firstWhere((t) => t.id == excusedLeaveTypeId),
    ];

class LeaveType {
  const LeaveType({
    required this.id,
    required this.en,
    required this.ar,
    this.isLeave = true,
    this.yearlyDays,
    this.calendarDays = false,
    this.paid = true,
    this.needsDocument = false,
    this.documentLater = false,
    this.documentEn = '',
    this.documentAr = '',
  });

  final String id;
  final String en;
  final String ar;

  /// Leave has dates and counts days; a request (letter, advance) has neither.
  final bool isLeave;

  /// Days per year everyone gets unless HR sets another number for a person;
  /// null = no balance kept (e.g. unpaid leave).
  final int? yearlyDays;

  /// Counts every day of the range (sick, maternity); otherwise only work
  /// days that are not public holidays.
  final bool calendarDays;
  final bool paid;

  /// The request asks for a file, e.g. a hospital report; it can't be sent
  /// without it unless [documentLater].
  final bool needsDocument;

  /// The file may come after sending, even after approval (e.g. the flight
  /// ticket for annual leave, user 2026-10-31).
  final bool documentLater;
  final String documentEn;
  final String documentAr;

  String name(String lang) => lang == 'ar' && ar.isNotEmpty ? ar : en;
  String document(String lang) => lang == 'ar' && documentAr.isNotEmpty ? documentAr : documentEn;

  /// Saudi labour law as a starting point; HR checks and edits the numbers.
  static const defaults = [
    LeaveType(
      id: 'annual',
      en: 'Annual leave',
      ar: 'إجازة سنوية',
      yearlyDays: 21,
      needsDocument: true,
      documentLater: true,
      documentEn: 'Flight ticket',
      documentAr: 'تذكرة الطيران',
    ),
    LeaveType(
      id: 'sick',
      en: 'Sick leave',
      ar: 'إجازة مرضية',
      yearlyDays: 120,
      calendarDays: true,
      needsDocument: true,
      documentEn: 'Hospital / medical report',
      documentAr: 'تقرير طبي من المستشفى',
    ),
    LeaveType(id: 'emergency', en: 'Emergency leave', ar: 'إجازة اضطرارية', yearlyDays: 5),
    LeaveType(
      id: 'marriage',
      en: 'Marriage leave',
      ar: 'إجازة زواج',
      yearlyDays: 5,
      needsDocument: true,
      documentEn: 'Marriage contract',
      documentAr: 'عقد الزواج',
    ),
    LeaveType(
      id: 'bereavement',
      en: 'Bereavement leave',
      ar: 'إجازة وفاة',
      yearlyDays: 5,
      needsDocument: true,
      documentEn: 'Death certificate',
      documentAr: 'شهادة الوفاة',
    ),
    LeaveType(
      id: 'paternity',
      en: 'Paternity leave',
      ar: 'إجازة مولود',
      yearlyDays: 3,
      needsDocument: true,
      documentEn: 'Birth certificate',
      documentAr: 'شهادة الميلاد',
    ),
    LeaveType(
      id: 'maternity',
      en: 'Maternity leave',
      ar: 'إجازة وضع',
      yearlyDays: 84,
      calendarDays: true,
      needsDocument: true,
      documentEn: 'Medical report',
      documentAr: 'تقرير طبي',
    ),
    LeaveType(
      id: 'hajj',
      en: 'Hajj leave',
      ar: 'إجازة حج',
      yearlyDays: 15,
      calendarDays: true,
      needsDocument: true,
      documentEn: 'Hajj permit',
      documentAr: 'تصريح الحج',
    ),
    LeaveType(
      id: 'exam',
      en: 'Exam leave',
      ar: 'إجازة امتحان',
      needsDocument: true,
      documentEn: 'Exam schedule',
      documentAr: 'جدول الامتحانات',
    ),
    LeaveType(id: 'unpaid', en: 'Unpaid leave', ar: 'إجازة بدون راتب', paid: false),
    // Couldn't come for reasons outside their control (2026-12-06, user: rain
    // and the like): paid, no balance, so nothing comes off annual leave.
    LeaveType(id: excusedLeaveTypeId, en: 'Excused absence (weather, roads)', ar: 'غياب بعذر (أمطار، طرق)'),
    LeaveType(id: 'salaryCertificate', en: 'Salary certificate', ar: 'تعريف بالراتب', isLeave: false),
    LeaveType(id: 'experienceLetter', en: 'Experience letter', ar: 'شهادة خبرة', isLeave: false),
    LeaveType(id: 'salaryAdvance', en: 'Salary advance', ar: 'سلفة على الراتب', isLeave: false),
  ];

  factory LeaveType.fromMap(Map<String, dynamic> m) {
    // Lists HR saved before the ticket existed (no `documentLater` key): annual
    // leave asks for the flight ticket as the defaults do.
    if (m['id'] == 'annual' && !m.containsKey('documentLater') && m['needsDocument'] != true) {
      final d = defaults.first;
      m = {...m, 'needsDocument': true, 'documentLater': true, 'documentEn': d.documentEn, 'documentAr': d.documentAr};
    }
    return LeaveType(
        id: m['id'] as String? ?? '',
        en: m['en'] as String? ?? '',
        ar: m['ar'] as String? ?? '',
        isLeave: m['isLeave'] as bool? ?? true,
        yearlyDays: (m['yearlyDays'] as num?)?.toInt(),
        calendarDays: m['calendarDays'] as bool? ?? false,
        paid: m['paid'] as bool? ?? true,
        needsDocument: m['needsDocument'] as bool? ?? false,
        documentLater: m['documentLater'] as bool? ?? false,
        documentEn: m['documentEn'] as String? ?? '',
        documentAr: m['documentAr'] as String? ?? '',
      );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'en': en,
        'ar': ar,
        'isLeave': isLeave,
        'yearlyDays': isLeave ? yearlyDays : null,
        'calendarDays': calendarDays,
        'paid': paid,
        'needsDocument': needsDocument,
        'documentLater': needsDocument && documentLater,
        'documentEn': needsDocument ? documentEn : '',
        'documentAr': needsDocument ? documentAr : '',
      };
}

/// "2026-10-17".
String leaveDayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Days a leave from [from] to [to] (both included) uses. Calendar-day types
/// count every day; others skip days off ([workDays], ISO weekdays) and
/// [holidays] ('yyyy-MM-dd'). [halfDay] (one-day leave only) counts 0.5.
double leaveDays({
  required DateTime from,
  required DateTime to,
  required bool calendarDays,
  required Set<int> workDays,
  required Set<String> holidays,
  bool halfDay = false,
}) {
  final start = DateTime(from.year, from.month, from.day);
  final end = DateTime(to.year, to.month, to.day);
  var days = 0;
  for (var d = start; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) {
    if (calendarDays || (workDays.contains(d.weekday) && !holidays.contains(leaveDayKey(d)))) days++;
  }
  return halfDay && start == end && days == 1 ? 0.5 : days.toDouble();
}

/// The first counted day when someone travels after work on [day] (user
/// 2026-10-31: Thursday evening → the leave starts on Saturday): the next
/// work day that isn't a public holiday.
DateTime nextWorkDay(DateTime day, Set<int> workDays, Set<String> holidays) {
  var d = DateTime(day.year, day.month, day.day + 1);
  for (var i = 0; i < 60 && !(workDays.contains(d.weekday) && !holidays.contains(leaveDayKey(d))); i++) {
    d = DateTime(d.year, d.month, d.day + 1);
  }
  return d;
}

/// The first day a leave counts: [first], unless they depart that day at
/// or after the end of their work day ([departureMinute] ≥ [workEndMinute],
/// minutes after midnight) — then the next work day (user 2026-10-31).
DateTime leaveCountStart({
  required DateTime first,
  int? departureMinute,
  required int workEndMinute,
  required Set<int> workDays,
  required Set<String> holidays,
}) =>
    departureMinute != null && departureMinute >= workEndMinute ? nextWorkDay(first, workDays, holidays) : first;

enum LeaveStatus { pending, approved, rejected, cancelled }

/// One approval in a request's chain. [uid] is set for the requester's
/// direct manager; other steps can be taken by any active user with [role].
class ApprovalStep {
  const ApprovalStep({
    required this.role,
    this.uid,
    this.status = LeaveStatus.pending,
    this.byId,
    this.at,
    this.comment = '',
  });

  final UserRole role;
  final String? uid;

  /// pending, approved or rejected.
  final LeaveStatus status;
  final String? byId;
  final DateTime? at;
  final String comment;

  /// `leave_requests.awaitingKey` while this step is the current one: who may
  /// act on it, in a form one equality / `in` query finds.
  String get awaitingKey => uid != null ? 'uid:$uid' : 'role:${role.value}';

  ApprovalStep decide({required bool approve, required String byId, required DateTime at, String comment = ''}) =>
      ApprovalStep(
        role: role,
        uid: uid,
        status: approve ? LeaveStatus.approved : LeaveStatus.rejected,
        byId: byId,
        at: at,
        comment: comment,
      );
}

/// Who approves [requester]'s requests (user decision 2026-10-30, replaces
/// the long role chain): their direct manager ([directManagersOf]: the one
/// chosen on the user form, else the automatic one), then HR. Both must
/// approve, in that order. No direct manager (the GM) → HR only. One
/// direct manager = a step for that person; several (e.g. two sales
/// managers) = any of them. While nobody has the HR role, the sales manager
/// stands in ([smActsAsHr]), else the GM. A manager who would also take
/// the HR step isn't asked twice. Empty = nobody can approve yet.
List<ApprovalStep> approvalChain(AppUser requester, List<AppUser> users) {
  bool anyone(UserRole role) => users.any((u) => u.active && u.role == role && u.id != requester.id);
  final hasHr = users.any((u) => u.active && u.hasRole(UserRole.hr));
  final hrRole = hasHr
      ? (anyone(UserRole.hr) ? UserRole.hr : null)
      : [if (smActsAsHr) UserRole.salesManager, UserRole.gm].where(anyone).firstOrNull;
  final managers = [
    for (final id in directManagersOf(requester, users)) ...users.where((u) => u.id == id),
  ];
  final manager = switch (managers) {
    [final m] => ApprovalStep(role: m.role, uid: m.id),
    [final m, ...] => ApprovalStep(role: m.role),
    _ => null,
  };
  return [
    if (manager != null && manager.role != hrRole) manager,
    if (hrRole != null) ApprovalStep(role: hrRole),
  ];
}

/// Who is only informed of [requester]'s request at every step (user
/// decision 2026-10-30): every GM, and for a sales executive also the sales
/// managers — never the requester or anyone who takes a step of [chain].
List<String> leaveWatchers(AppUser requester, List<ApprovalStep> chain, List<AppUser> users) {
  bool approves(AppUser u) => chain.any((s) => s.uid == u.id || (s.uid == null && s.role == u.role));
  return [
    for (final u in users)
      if (u.active &&
          u.id != requester.id &&
          (u.hasRole(UserRole.gm) || (requester.role == UserRole.salesExec && u.hasRole(UserRole.salesManager))) &&
          !approves(u))
        u.id,
  ];
}

/// Whether [me] is the one to act on a request now: it's pending, not their
/// own, and its current step is theirs (by uid, or by role).
bool canDecide({required AppUser me, required String requesterId, required String? awaitingKey}) =>
    awaitingKey != null &&
    me.id != requesterId &&
    (awaitingKey == 'uid:${me.id}' || awaitingKey == 'role:${me.role.value}');

/// Whether [me] may reject [requester]'s waiting leave out of turn: a sales
/// manager, for a sales executive, whoever's step it is (2026-12-22, user).
/// Only rejecting; approving keeps its order. = firestore.rules leave_requests.
bool canRejectOutOfTurn({
  required AppUser me,
  required AppUser? requester,
  required bool isLeave,
  required String? awaitingKey,
}) =>
    awaitingKey != null &&
    isLeave &&
    me.active &&
    me.hasRole(UserRole.salesManager) &&
    requester != null &&
    requester.id != me.id &&
    requester.role == UserRole.salesExec;

/// The type whose days left over (or overdrawn) move to the next leave year.
const annualLeaveTypeId = 'annual';

/// Leave years (user request 2026-10-24): each person's runs from their
/// joining date's anniversary (`users.joiningDate`) to the day before the
/// next one; without a joining date, the calendar year. A year is named by
/// the calendar year it starts in. Same as `leaveYearOf` in
/// functions/leaveYears.js.
int leaveYearOf(String? joiningDate, DateTime day) {
  final j = joiningDate == null ? null : DateTime.tryParse(joiningDate);
  if (j == null) return day.year;
  final start = _anniversary(j, day.year);
  final d = DateTime(day.year, day.month, day.day);
  return d.isBefore(start) ? day.year - 1 : day.year;
}

/// First and last day of leave year [year].
({DateTime start, DateTime end}) leaveYearRange(String? joiningDate, int year) {
  final j = joiningDate == null ? null : DateTime.tryParse(joiningDate);
  if (j == null) return (start: DateTime(year), end: DateTime(year, 12, 31));
  final next = _anniversary(j, year + 1);
  return (start: _anniversary(j, year), end: DateTime(next.year, next.month, next.day - 1));
}

/// The joining day and month in [year] (29 February → 28 February).
DateTime _anniversary(DateTime joining, int year) {
  final d = DateTime(year, joining.month, joining.day);
  return d.month == joining.month ? d : DateTime(year, joining.month + 1, 0);
}

/// What moves from a closed year's annual leave into the next one: days
/// overdrawn always (taken from the new year); days left only when HR lets
/// annual leave carry over (`settings/leavePolicy.annualCarryOver`).
double annualCarry(double remaining, {required bool carryOver}) =>
    remaining < 0 ? remaining : (carryOver ? remaining : 0);

/// Annual leave after this many years of service (user 2026-11-07, Saudi
/// labour law): [seniorAnnualDays] a year instead of the type's 21.
const seniorAfterYears = 5;
const seniorAnnualDays = 30;

/// Annual leave earned month by month (user 2026-11-07): from the joining
/// date each completed month adds a twelfth of the year's days — 1.75 of
/// 21, and 2.5 of 30 once 5 years of service are done. The leave year starts
/// on the joining anniversary, so a whole leave year has one rate.
typedef AnnualAccrual = ({double yearly, double monthly, int months, double earned, int? serviceYears});

/// [year]'s annual leave earned by [asOf] for someone who joined on
/// [joiningDate] ('yyyy-MM-dd'; null = calendar year, rate of [baseYearly]).
/// [override] = HR's yearly days for the person (still earned monthly).
/// Same as `annualAccrual` in functions/leaveYears.js.
AnnualAccrual annualAccrual({
  String? joiningDate,
  required int year,
  required DateTime asOf,
  num baseYearly = 21,
  num? override,
}) {
  final j = joiningDate == null ? null : DateTime.tryParse(joiningDate);
  final service = j == null ? null : year - j.year;
  final yearly = (override ?? (service != null && service >= seniorAfterYears ? seniorAnnualDays : baseYearly)).toDouble();
  final monthly = yearly / 12;
  final start = leaveYearRange(joiningDate, year).start;
  final day = DateTime(asOf.year, asOf.month, asOf.day);
  var months = 0;
  if (service == null || service >= 0) {
    while (months < 12 && !day.isBefore(_addMonths(start, months + 1, j?.day ?? start.day))) {
      months++;
    }
  }
  final earned = months == 12 ? yearly : (monthly * months * 100).roundToDouble() / 100;
  return (yearly: yearly, monthly: monthly, months: months, earned: earned, serviceYears: service);
}

/// [start] + [months] months on day [day] of the month (the last day when
/// the month is shorter).
DateTime _addMonths(DateTime start, int months, int day) {
  final last = DateTime(start.year, start.month + months + 1, 0).day;
  return DateTime(start.year, start.month + months, day > last ? last : day);
}

/// One person's numbers for one leave type and year.
class LeaveBalance {
  const LeaveBalance({required this.entitled, required this.used, required this.pending, this.carried = 0, this.accrual});

  /// Yearly days (HR's number for the person, else the type's) plus
  /// adjustments; annual leave: the days earned so far ([accrual]) plus adjustments.
  final double entitled;

  /// Annual leave: how it's earned month by month (null for other types).
  final AnnualAccrual? accrual;

  /// Moved from the year before (annual leave; negative = overdrawn then).
  final double carried;

  /// Approved requests, and requests still waiting for approval.
  final double used;
  final double pending;

  double get remaining => entitled + carried - used - pending;
}

/// A request as far as balances are concerned. [from] ('yyyy-MM-dd') places
/// it in the person's leave year; requests without dates use [year].
typedef LeaveUse = ({String typeId, int year, String? from, double days, LeaveStatus status});

/// A person's adjustment (carry-over, correction), + or − days.
typedef LeaveAdjustment = ({String typeId, double days});

/// Balances per type id for the types that keep one ([LeaveType.yearlyDays]).
Map<String, LeaveBalance> leaveBalances({
  required List<LeaveType> types,
  required int year,
  String? joiningDate,
  required Map<String, num> entitledOverride,
  required List<LeaveAdjustment> adjustments,
  Map<String, num> carried = const {},
  required List<LeaveUse> requests,
  DateTime? asOf,
}) {
  bool inYear(LeaveUse r) {
    final from = r.from == null ? null : DateTime.tryParse(r.from!);
    return from == null ? r.year == year : leaveYearOf(joiningDate, from) == year;
  }

  return {
    for (final t in types)
      if (t.isLeave && t.yearlyDays != null)
        t.id: () {
          double sum(LeaveStatus s) => requests
              .where((r) => r.typeId == t.id && r.status == s && inYear(r))
              .fold(0.0, (a, r) => a + r.days);
          final accrual = t.id == annualLeaveTypeId
              ? annualAccrual(
                  joiningDate: joiningDate,
                  year: year,
                  asOf: asOf ?? DateTime.now(),
                  baseYearly: t.yearlyDays!,
                  override: entitledOverride[t.id],
                )
              : null;
          final entitled = (accrual?.earned ?? (entitledOverride[t.id] ?? t.yearlyDays!).toDouble()) +
              adjustments.where((a) => a.typeId == t.id).fold(0.0, (a, b) => a + b.days);
          return LeaveBalance(
            accrual: accrual,
            entitled: entitled,
            carried: (carried[t.id] ?? 0).toDouble(),
            used: sum(LeaveStatus.approved),
            pending: sum(LeaveStatus.pending),
          );
        }(),
  };
}

/// "3" or "2.5".
String formatLeaveDays(double days) {
  final r = (days * 100).roundToDouble() / 100;
  return r == r.roundToDouble() ? '${r.round()}' : '$r';
}

// Working from home on annual leave (2026-11-21, user): department heads and
// the sales team may tick "Work from home" on an annual leave request. They
// must be on Teams 08:00–17:00 and online all day; every
// `settings/leavePolicy.wfhDaysPerLeaveDay` (default 2) work days from home
// use 1 day of annual leave. The request stores the work days (`wfhDays`) and
// the number used (`wfhRatio`), so a later change of the setting doesn't
// change requests already sent; `days` = what comes off the balance.

/// The leave type that can be taken as work from home.
const wfhLeaveTypeId = 'annual';

/// Work days from home per annual leave day, when not set.
const defaultWfhDaysPerLeaveDay = 2.0;

/// Accepted values of the setting (one decimal allowed, e.g. 1.5).
const minWfhDaysPerLeaveDay = 1.0;
const maxWfhDaysPerLeaveDay = 10.0;

/// The setting as stored, or the default when missing / out of range.
double wfhRatioOf(Object? v) =>
    v is num && v >= minWfhDaysPerLeaveDay && v <= maxWfhDaysPerLeaveDay ? v.toDouble() : defaultWfhDaysPerLeaveDay;

/// Annual leave days [workDays] from home use (2 days → 1 with ratio 2; 3 → 1.5).
double wfhLeaveDays(double workDays, double perLeaveDay) {
  if (perLeaveDay <= 1) return workDays;
  return (workDays / perLeaveDay * 100).roundToDouble() / 100;
}

/// Who may ask to work from home: managerial positions only (2026-12-21,
/// user; was the whole sales team + department heads): GM, sales manager,
/// KAM, logistics / factory manager, anyone marked "Is a manager", and
/// department heads. Sales executives and other staff can't.
bool mayWorkFromHome(AppUser me, List<AppUser> users) => me.isManager || isDepartmentHead(me, users);

