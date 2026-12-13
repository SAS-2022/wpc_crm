import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/saving.dart';
import 'announcement.dart';

CollectionReference<Map<String, dynamic>> get _announcements =>
    FirebaseFirestore.instance.collection('announcements');

/// Every announcement, newest first (senders only: the rules let HR / SM / GM read all).
final allAnnouncementsProvider = StreamProvider<List<Announcement>>((ref) {
  final me = ref.watch(currentUserProvider).value;
  if (me == null || !canSendAnnouncements(me)) return Stream.value(const []);
  return _announcements.orderBy('createdAt', descending: true).limit(200).snapshots().map(
        (s) => [for (final d in s.docs) Announcement.fromDoc(d)],
      );
});

/// The signed-in person's announcements still to read, oldest first.
final myUnreadAnnouncementsProvider = StreamProvider<List<Announcement>>((ref) {
  final uid = ref.watch(currentUserProvider.select((u) => u.value?.active == true ? u.value?.id : null));
  if (uid == null) return Stream.value(const []);
  return _announcements
      .where('recipientIds', arrayContains: uid)
      .snapshots()
      .map((s) => unreadAnnouncements([for (final d in s.docs) Announcement.fromDoc(d)], uid));
});

final announcementsRepositoryProvider = Provider((ref) => AnnouncementsRepository());

class AnnouncementsRepository {
  Future<void> send({
    required String title,
    required String body,
    required String titleAr,
    required String bodyAr,
    required AnnouncementAudience audience,
    required List<String> departmentIds,
    required bool mustRead,
    required String sentBy,
    required List<String> recipientIds,
  }) =>
      saving(() => _announcements.add({
            'title': title,
            'body': body,
            'titleAr': titleAr,
            'bodyAr': bodyAr,
            'audience': audience.name,
            'departmentIds': departmentIds,
            'mustRead': mustRead,
            'sentBy': sentBy,
            'recipientIds': recipientIds,
            'readBy': <String, Object>{},
            'createdAt': FieldValue.serverTimestamp(),
          }));

  Future<void> markRead(String id, String uid) =>
      saving(() => _announcements.doc(id).update({'readBy.$uid': FieldValue.serverTimestamp()}));

  /// Push it again to the recipients who haven't read it (the
  /// `announcementRemind` function does the sending).
  Future<void> remind(String id, String byId) => saving(
      () => _announcements.doc(id).update({'remindAt': FieldValue.serverTimestamp(), 'remindBy': byId}));

  Future<void> delete(String id) => saving(() => _announcements.doc(id).delete());
}
