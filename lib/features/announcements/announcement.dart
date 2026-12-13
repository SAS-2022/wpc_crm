import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/app_user.dart';

/// A message to every employee (2026-12-01, user request), sent from the
/// Announcements page by HR / the sales manager / the GM. Firestore
/// `announcements/{id}`; the `announcementCreated` Cloud Function pushes it
/// to the recipients' phones and the app covers the screen with it
/// (`AnnouncementGate`) until it's read. Who read it when: `readBy` {uid: time}.
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    this.titleAr = '',
    this.bodyAr = '',
    this.audience = AnnouncementAudience.all,
    this.departmentIds = const [],
    required this.mustRead,
    required this.sentBy,
    required this.recipientIds,
    required this.readBy,
    this.createdAt,
    this.delivery,
    this.reminders = const [],
    this.remindAt,
  });

  final String id;

  /// English text (may be empty when only Arabic was written).
  final String title;
  final String body;

  /// Arabic text (2026-12-01, user: each person reads it in their language);
  /// empty = the English one is shown.
  final String titleAr;
  final String bodyAr;

  /// Who it was sent to (the actual people are [recipientIds]).
  final AnnouncementAudience audience;

  /// For [AnnouncementAudience.departments].
  final List<String> departmentIds;

  bool get _hasEn => title.isNotEmpty && body.isNotEmpty;
  bool get _hasAr => titleAr.isNotEmpty && bodyAr.isNotEmpty;

  /// The text in [languageCode], else the other language.
  String titleFor(String languageCode) => (languageCode == 'ar' ? _hasAr || !_hasEn : !_hasEn) ? titleAr : title;
  String bodyFor(String languageCode) => (languageCode == 'ar' ? _hasAr || !_hasEn : !_hasEn) ? bodyAr : body;

  /// On: the pop-up has no Close; "I have read this" works only after
  /// scrolling to the end. Off: shown once, the person may just close it.
  final bool mustRead;
  final String sentBy;
  final List<String> recipientIds;

  /// uid → when they read it (null while the server time is pending).
  final Map<String, DateTime?> readBy;
  final DateTime? createdAt;

  /// The first push, written by `announcementCreated` (2026-12-02); null
  /// while it's going out (and on announcements sent before).
  final AnnouncementDelivery? delivery;

  /// "Remind the ones who haven't read" pushes, oldest first.
  final List<AnnouncementReminder> reminders;

  /// The last reminder asked for (its push is in [reminders] once sent).
  final DateTime? remindAt;

  /// Recipients who haven't read it yet.
  List<String> get unreadIds => [for (final id in recipientIds) if (!readBy.containsKey(id)) id];

  bool readByUser(String uid) => readBy.containsKey(uid);

  int get readCount => recipientIds.where(readBy.containsKey).length;

  factory Announcement.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final read = d['readBy'];
    return Announcement(
      id: doc.id,
      title: d['title'] as String? ?? '',
      body: d['body'] as String? ?? '',
      titleAr: d['titleAr'] as String? ?? '',
      bodyAr: d['bodyAr'] as String? ?? '',
      audience: AnnouncementAudience.values.asNameMap()[d['audience']] ?? AnnouncementAudience.all,
      departmentIds: [for (final v in (d['departmentIds'] as List? ?? const [])) if (v is String) v],
      mustRead: d['mustRead'] as bool? ?? true,
      sentBy: d['sentBy'] as String? ?? '',
      recipientIds: [for (final v in (d['recipientIds'] as List? ?? const [])) if (v is String) v],
      readBy: {
        if (read is Map)
          for (final e in read.entries)
            if (e.key is String) e.key as String: (e.value is Timestamp) ? (e.value as Timestamp).toDate() : null,
      },
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      delivery: d['delivery'] is Map ? AnnouncementDelivery.fromMap(d['delivery'] as Map) : null,
      reminders: [
        for (final r in (d['reminders'] as List? ?? const []))
          if (r is Map) AnnouncementReminder.fromMap(r),
      ]..sort((x, y) => (x.at ?? DateTime(2100)).compareTo(y.at ?? DateTime(2100))),
      remindAt: (d['remindAt'] as Timestamp?)?.toDate(),
    );
  }
}

int _int(Object? v) => v is num ? v.toInt() : 0;

/// How the push went out (`announcements.delivery`).
class AnnouncementDelivery {
  const AnnouncementDelivery({this.at, this.people = 0, this.phones = 0, this.sent = 0, this.failed = 0, this.noPhone = const []});

  factory AnnouncementDelivery.fromMap(Map m) => AnnouncementDelivery(
        at: (m['at'] as Timestamp?)?.toDate(),
        people: _int(m['people']),
        phones: _int(m['phones']),
        sent: _int(m['sent']),
        failed: _int(m['failed']),
        noPhone: [for (final v in (m['noPhone'] as List? ?? const [])) if (v is String) v],
      );

  final DateTime? at;
  final int people;

  /// Phones registered for those people / pushes accepted / refused.
  final int phones;
  final int sent;
  final int failed;

  /// People no push reached (no phone with the app signed in, or every
  /// phone refused): they see it only when they open the app / dashboard.
  final List<String> noPhone;
}

/// One reminder push (`announcements.reminders[]`).
class AnnouncementReminder {
  const AnnouncementReminder({this.at, this.byId, this.people = 0, this.sent = 0});

  factory AnnouncementReminder.fromMap(Map m) => AnnouncementReminder(
        at: (m['at'] as Timestamp?)?.toDate(),
        byId: m['byId'] as String?,
        people: _int(m['people']),
        sent: _int(m['sent']),
      );

  final DateTime? at;
  final String? byId;
  final int people;
  final int sent;
}

/// Who an announcement goes to (2026-12-01, user: everyone, a department,
/// or single people).
enum AnnouncementAudience { all, departments, people }

/// The people an announcement goes to: active, approved, ALWAYS the sender
/// too (2026-12-02, user: to see it arrive like everyone else);
/// for [AnnouncementAudience.departments] those whose department
/// ([AppUser.departmentId]) is one of [departmentIds], for
/// [AnnouncementAudience.people] those in [peopleIds].
List<String> announcementRecipients(
  List<AppUser> users,
  String senderId, {
  AnnouncementAudience audience = AnnouncementAudience.all,
  Set<String> departmentIds = const {},
  Set<String> peopleIds = const {},
}) =>
    [
      for (final u in users)
        if (u.active &&
            !u.isPendingApproval &&
            (u.id == senderId ||
                switch (audience) {
              AnnouncementAudience.all => true,
              AnnouncementAudience.departments => departmentIds.contains(u.departmentId),
              AnnouncementAudience.people => peopleIds.contains(u.id),
            }))
          u.id,
    ];

/// [uid]'s announcements still to read, oldest first (shown in that order).
List<Announcement> unreadAnnouncements(List<Announcement> all, String uid) {
  final list = [for (final a in all) if (a.recipientIds.contains(uid) && !a.readByUser(uid)) a];
  list.sort((a, b) => (a.createdAt ?? DateTime(2100)).compareTo(b.createdAt ?? DateTime(2100)));
  return list;
}

/// Sends announcements (HR, sales manager, GM — same as firestore.rules
/// `managesHr()`).
bool canSendAnnouncements(AppUser me) => me.active && me.can.canManageHr;
