import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/attendance/attendance_rules.dart';
import 'package:wpc_crm/features/attendance/overtime_days.dart';

// Overtime on a chosen day (2026-11-08) — same cases as functions/attendance.test.js.
void main() {
  DateTime t(int d, int h, [int m = 0]) => DateTime(2026, 11, d, h, m);
  AttendanceEvent e(AttendanceEventType type, DateTime at) => AttendanceEvent(type, at, siteId: 's');

  test('day off: the whole stay is overtime, time out and back not counted', () {
    final events = [
      e(AttendanceEventType.in_, t(13, 8)),
      e(AttendanceEventType.out, t(13, 12)),
      e(AttendanceEventType.in_, t(13, 13)),
      e(AttendanceEventType.out, t(13, 19)),
    ];
    DayResult run(bool? off) => deriveDay(events,
        end: t(13, 17),
        closeAll: t(13, 23, 55),
        now: t(13, 23, 59),
        leavesSite: false,
        overtimeAllowed: false,
        overtimeDayOff: off);
    final d = run(true);
    expect(d.checkOutAt, t(13, 19));
    expect(d.workedMin, 600);
    expect(d.overtimeMin, 600);
    expect(d.countedMin, 600);
    expect(run(null).overtimeMin, 0);
  });

  test('work day: after the end counts without confirmation, up to the cap', () {
    final d = deriveDay([e(AttendanceEventType.in_, t(12, 8)), e(AttendanceEventType.out, t(12, 22))],
        start: t(12, 8),
        end: t(12, 17),
        closeAll: t(12, 23, 55),
        now: t(12, 23, 59),
        leavesSite: false,
        overtimeAllowed: false,
        overtimeMaxMin: 180,
        overtimeDayOff: false);
    expect(d.overtimeOn, isTrue);
    expect(d.overtimeMin, 180);
  });

  // Assigned overtime hours for drivers (2026-11-25), same as attendance.test.js.
  test('assigned: staying late records nothing, the hours are the overtime', () {
    final d = deriveDay([e(AttendanceEventType.in_, t(26, 8)), e(AttendanceEventType.out, t(26, 20))],
        start: t(26, 8),
        end: t(26, 17),
        closeAll: t(26, 23, 55),
        now: t(26, 23, 59),
        leavesSite: true,
        overtimeAllowed: true,
        overtimeMaxMin: 180,
        overtimeDayOff: false,
        overtimeAssignedMin: 120,
        drive: DriveOvertime(startAt: t(26, 17), endAt: t(26, 21), place: 'home'));
    expect(d.overtimeMin, 120);
    expect(d.afterHoursMin, 180);
    expect(d.countedMin, 9 * 60 + 120);
  });

  test('assigned: counts without a check-in; on a day off only the hours count', () {
    DayResult run(List<AttendanceEvent> ev) => deriveDay(ev,
        end: t(27, 17),
        closeAll: t(27, 23, 55),
        now: t(27, 23, 59),
        leavesSite: true,
        overtimeAllowed: false,
        overtimeDayOff: true,
        overtimeAssignedMin: 300);
    expect(run(const []).overtimeMin, 300);
    final came = run([e(AttendanceEventType.in_, t(27, 9)), e(AttendanceEventType.out, t(27, 15))]);
    expect(came.overtimeMin, 300);
    expect(came.countedMin, 300);
  });

  // Same as attendance.test.js (2026-12-22): Alaa's real 20 Dec evening.
  test('allowed overtime day: a driver back at the site goes on until leaving', () {
    DateTime a(int h, int m, [int s = 0]) => DateTime(2026, 12, 20, h, m, s);
    AttendanceEvent ev(AttendanceEventType type, DateTime at, [String site = 'SC']) => AttendanceEvent(type, at, siteId: site);
    final events = [
      ev(AttendanceEventType.in_, a(7, 54, 48)),
      ev(AttendanceEventType.out, a(16, 0, 40)),
      ev(AttendanceEventType.in_, a(16, 8, 37), 'WP'),
      ev(AttendanceEventType.out, a(16, 39, 22), 'WP'),
      ev(AttendanceEventType.in_, a(17, 1, 10)),
      ev(AttendanceEventType.out, a(17, 1, 11)),
      ev(AttendanceEventType.in_, a(17, 10, 29)),
      ev(AttendanceEventType.checkIn, a(17, 11, 18)),
      ev(AttendanceEventType.out, a(17, 39, 12)),
      ev(AttendanceEventType.in_, a(18, 1, 39)),
      ev(AttendanceEventType.checkIn, a(19, 55, 33)),
      ev(AttendanceEventType.out, a(20, 18, 45)),
      ev(AttendanceEventType.out, a(22, 42, 56), 'WP'),
    ];
    DayResult run(bool? off) => deriveDay(events,
        start: a(8, 0),
        end: a(17, 0),
        closeAll: a(23, 55),
        now: a(23, 59),
        leavesSite: true,
        overtimeAllowed: true,
        overtimeMaxMin: 180,
        overtimeDayOff: off,
        drive: DriveOvertime(startAt: a(17, 0), endAt: a(17, 10, 8), place: 'site'));
    expect(run(false).checkOutAt, a(20, 18, 45));
    expect(run(false).overtimeMin, 176);
    expect(run(null).overtimeMin, 0);
  });

  test('the list keeps yesterday on; earlier days are archived', () {
    expect(overtimeDaysFrom(DateTime(2026, 12, 22, 0, 5)), '2026-12-21');
    expect(overtimeDaysFrom(DateTime(2027, 1, 1, 12)), '2026-12-31');
  });
}
