import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/announcements/announcement.dart';

// Announcements to every employee (2026-12-01).
void main() {
  AppUser u(String id, UserRole role, {bool active = true, String approval = ''}) => AppUser(
        id: id, name: id, email: '', phone: '', role: role, kamId: null, active: active, approval: approval,
      );

  Announcement a(String id, List<String> to, {Map<String, DateTime?> read = const {}, DateTime? at}) => Announcement(
        id: id, title: id, body: 'x', mustRead: true, sentBy: 'hr', recipientIds: to, readBy: read, createdAt: at,
      );

  test('recipients: every active person, the sender too', () {
    final users = [
      u('hr', UserRole.hr),
      u('w', UserRole.worker),
      u('x', UserRole.salesExec, active: false),
      u('p', UserRole.worker, approval: 'pending'),
      u('g', UserRole.gm),
    ];
    expect(announcementRecipients(users, 'hr'), ['hr', 'w', 'g']);
  });

  test('unread: own, not read yet, oldest first', () {
    final list = [
      a('new', ['w'], at: DateTime(2026, 12, 2)),
      a('old', ['w'], at: DateTime(2026, 12, 1)),
      a('read', ['w'], read: {'w': DateTime(2026, 12, 1)}, at: DateTime(2026, 11, 1)),
      a('other', ['g'], at: DateTime(2026, 11, 1)),
      a('pendingTime', ['w'], read: {'w': null}),
    ];
    expect(unreadAnnouncements(list, 'w').map((e) => e.id), ['old', 'new']);
    expect(list.first.readCount, 0);
    expect(list[2].readCount, 1);
  });

  test('senders: HR, sales manager, GM', () {
    expect(canSendAnnouncements(u('a', UserRole.hr)), isTrue);
    expect(canSendAnnouncements(u('a', UserRole.salesManager)), isTrue);
    expect(canSendAnnouncements(u('a', UserRole.gm)), isTrue);
    expect(canSendAnnouncements(u('a', UserRole.kam)), isFalse);
    expect(canSendAnnouncements(u('a', UserRole.worker)), isFalse);
    expect(canSendAnnouncements(u('a', UserRole.hr, active: false)), isFalse);
  });

  test('audience: departments and single people', () {
    final users = [
      u('hr', UserRole.hr),
      u('d', UserRole.driver), // logistics by default
      u('s', UserRole.salesExec), // sales
      u('k', UserRole.kam),
    ];
    expect(announcementRecipients(users, 'hr', audience: AnnouncementAudience.departments, departmentIds: {'sales'}),
        ['hr', 's', 'k']);
    expect(announcementRecipients(users, 'hr', audience: AnnouncementAudience.people, peopleIds: {'d'}), ['hr', 'd']);
  });

  test("text in the reader's language, else the other one", () {
    Announcement t(String en, String ar) => Announcement(
          id: '', title: en, body: en, titleAr: ar, bodyAr: ar, mustRead: true, sentBy: '', recipientIds: const [],
          readBy: const {},
        );
    expect(t('Hi', 'مرحبا').titleFor('ar'), 'مرحبا');
    expect(t('Hi', 'مرحبا').bodyFor('en'), 'Hi');
    expect(t('Hi', '').titleFor('ar'), 'Hi');
    expect(t('', 'مرحبا').bodyFor('en'), 'مرحبا');
  });
}
