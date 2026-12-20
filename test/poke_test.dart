import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/attendance/poke.dart';
import 'package:wpc_crm/features/notifications/notifications.dart';

AppNotification _n(String id, NotificationType type, {String date = '2026-12-21', bool read = false}) => AppNotification(
      id: id,
      type: type,
      fromId: 'm1',
      ownerId: 'w1',
      date: date,
      count: 0,
      read: read,
      createdAt: DateTime(2026, 12, 21, 8, 20),
    );

void main() {
  test("the banner shows only today's unanswered pokes", () {
    final notes = [
      _n('a', NotificationType.poke),
      _n('b', NotificationType.poke, read: true),
      _n('c', NotificationType.poke, date: '2026-12-20'),
      _n('d', NotificationType.attendanceLate),
    ];
    expect(openPokes(notes, '2026-12-21').map((n) => n.id), ['a']);
    expect(openPokes(notes, '2026-12-22'), isEmpty);
  });

  test('a check-in before the poke does not hide it; one after does', () {
    final poke = _n('a', NotificationType.poke); // 08:20
    expect(pokesAfterCheckIn([poke], null).length, 1);
    expect(pokesAfterCheckIn([poke], DateTime(2026, 12, 21, 7, 50)).length, 1);
    expect(pokesAfterCheckIn([poke], DateTime(2026, 12, 21, 8, 25)), isEmpty);
  });
}
