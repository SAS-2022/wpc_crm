import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ltr_phone.dart';
import '../../core/providers.dart';
import '../../core/saving.dart';
import '../clients/client.dart';
import '../clients/person_style.dart';
import 'wa_access.dart';

/// WhatsApp chats stored by the `waWebhook` / `waSend` functions (phase 3,
/// 2026-12-20). One chat = one business number × one customer:
/// `wa_chats/{phoneNumberId}_{waId}` + `messages/{wamid}`.

/// WhatsApp lets a business write freely for 24 hours after the customer's
/// last message; outside it only approved templates go out.
const waReplyWindow = Duration(hours: 24);

DateTime? _ts(Object? v) => v is Timestamp ? v.toDate() : null;

class WaChat {
  const WaChat({
    required this.id,
    required this.phoneNumberId,
    required this.waId,
    this.profileName = '',
    this.lastAt,
    this.lastText = '',
    this.lastDir = '',
    this.lastVia = '',
    this.lastInAt,
    this.unread = 0,
    this.messageCount = 0,
    this.optedOut = false,
    this.ownerId,
  });

  factory WaChat.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const {};
    return WaChat(
      id: d.id,
      phoneNumberId: m['phoneNumberId'] as String? ?? '',
      waId: m['waId'] as String? ?? '',
      profileName: m['profileName'] as String? ?? '',
      lastAt: _ts(m['lastAt']),
      lastText: m['lastText'] as String? ?? '',
      lastDir: m['lastDir'] as String? ?? '',
      lastVia: m['lastVia'] as String? ?? '',
      lastInAt: _ts(m['lastInAt']),
      unread: (m['unread'] as num?)?.toInt() ?? 0,
      messageCount: (m['messageCount'] as num?)?.toInt() ?? 0,
      optedOut: m['optedOut'] == true,
      ownerId: m['ownerId'] as String?,
    );
  }

  final String id;
  final String phoneNumberId;

  /// Who uses the number this chat is on (the one who answers).
  final String? ownerId;

  /// The customer's WhatsApp number, digits only (e.g. 966501234567).
  final String waId;
  final String profileName;
  final DateTime? lastAt;
  final String lastText;
  final String lastDir;
  final String lastVia;

  /// The customer's last message: starts the 24-hour reply window.
  final DateTime? lastInAt;
  final int unread;
  final int messageCount;

  /// Pressed "Stop updates" (or wrote STOP): no more marketing news.
  final bool optedOut;

  String get phoneText => ltrPhone('+$waId');

  /// When free replies stop; null = the customer never wrote.
  DateTime? get windowEndsAt => lastInAt?.add(waReplyWindow);
  bool windowOpen(DateTime now) => windowEndsAt != null && now.isBefore(windowEndsAt!);
}

/// Colour of a chat's avatar (WhatsApp gives no customer photos): one per
/// number, the same every time.
Color waAvatarColor(String waId) {
  var h = 0;
  for (final c in waId.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return personPalette[h % personPalette.length];
}

/// Delivery state of a message we sent, from Meta's status webhooks.
enum WaStatus { none, accepted, sent, delivered, read, failed }

WaStatus waStatusOf(String? s) => switch (s) {
      'accepted' => WaStatus.accepted,
      'sent' => WaStatus.sent,
      'delivered' => WaStatus.delivered,
      'read' => WaStatus.read,
      'failed' => WaStatus.failed,
      _ => WaStatus.none,
    };

class WaMessage {
  const WaMessage({
    required this.id,
    required this.dir,
    required this.via,
    required this.type,
    this.text = '',
    this.at,
    this.status = WaStatus.none,
    this.error = '',
    this.fileName = '',
    this.mediaId = '',
    this.mime = '',
    this.mediaPath = '',
    this.m4aPath = '',
    this.mediaError = '',
    this.voice = false,
    this.seconds,
    this.wamid = '',
    this.replyTo = '',
    this.thumbPath = '',
    this.byId = '',
    this.deleted = false,
    this.deletedBy = '',
    this.deletedAt,
    this.forwarded = false,
    this.templateName = '',
    this.lat,
    this.lng,
    this.placeName = '',
    this.placeAddress = '',
  });

  factory WaMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const {};
    final errors = m['errors'];
    final media = m['media'];
    final loc = m['location'];
    return WaMessage(
      id: d.id,
      dir: m['dir'] as String? ?? 'in',
      via: m['via'] as String? ?? '',
      type: m['type'] as String? ?? 'text',
      text: m['text'] as String? ?? '',
      at: _ts(m['at']),
      status: waStatusOf(m['status'] as String?),
      error: errors is List && errors.isNotEmpty && errors.first is Map ? '${(errors.first as Map)['title'] ?? ''}' : '',
      fileName: media is Map ? media['filename'] as String? ?? '' : '',
      mediaId: media is Map ? media['id'] as String? ?? '' : '',
      mime: media is Map ? (media['savedMime'] ?? media['mime']) as String? ?? '' : '',
      mediaPath: media is Map ? media['path'] as String? ?? '' : '',
      m4aPath: media is Map ? media['m4aPath'] as String? ?? '' : '',
      mediaError: media is Map ? media['error'] as String? ?? '' : '',
      voice: media is Map && media['voice'] == true,
      seconds: media is Map ? (media['seconds'] as num?)?.toDouble() : null,
      wamid: m['wamid'] as String? ?? '',
      replyTo: m['replyTo'] as String? ?? '',
      thumbPath: media is Map ? media['thumbPath'] as String? ?? '' : '',
      byId: m['byId'] as String? ?? '',
      deleted: m['deleted'] == true,
      deletedBy: m['deletedBy'] as String? ?? '',
      deletedAt: _ts(m['deletedAt']),
      forwarded: m['forwardedFrom'] is Map,
      templateName: m['template'] is Map ? '${(m['template'] as Map)['name'] ?? ''}' : '',
      lat: loc is Map ? (loc['lat'] as num?)?.toDouble() : null,
      lng: loc is Map ? (loc['lng'] as num?)?.toDouble() : null,
      placeName: loc is Map ? loc['name'] as String? ?? '' : '',
      placeAddress: loc is Map ? loc['address'] as String? ?? '' : '',
    );
  }

  final String id;

  /// 'in' (from the customer) or 'out' (from us).
  final String dir;

  /// live | phone (sent from the WhatsApp Business app) | history | crm | unknown.
  final String via;
  final String type;
  final String text;
  final DateTime? at;
  final WaStatus status;
  final String error;
  final String fileName;

  /// Meta's media id; the file itself is in Storage at [mediaPath] once the
  /// `waMediaFetch` function saved it (messages from 2026-12-21 on, not the
  /// onboarding history), deleted with the message after 90 days.
  final String mediaId;
  final String mime;
  final String mediaPath;

  /// Voice notes: an M4A copy that Safari / iPhones play.
  final String m4aPath;
  final String mediaError;
  final bool voice;

  /// Length of a voice note / video, read by the server when it saved the file.
  final double? seconds;

  /// Meta's message id (the doc id is the same with '/' → '_').
  final String wamid;

  /// The wamid of the message this one replies to (quotes).
  final String replyTo;

  /// Video still saved next to the file.
  final String thumbPath;

  /// Who sent it from WPC.
  final String byId;

  /// Removed in WPC (content and file gone; the customer still has it).
  final bool deleted;
  final String deletedBy;
  final DateTime? deletedAt;
  final bool forwarded;

  /// Sent as an approved template (the 24-hour window was closed).
  final String templateName;

  /// A shared location (WhatsApp's pin).
  final double? lat, lng;
  final String placeName, placeAddress;

  bool get isLocation => type == 'location' && lat != null && lng != null && !deleted;

  Duration? get length => seconds == null ? null : Duration(milliseconds: (seconds! * 1000).round());

  bool get outgoing => dir == 'out';

  /// Reactions are shown in the chat list only, not as a bubble.
  bool get isReaction => type == 'reaction';

  bool get hasMedia => mediaId.isNotEmpty && !deleted;

  /// Photos and videos open in the viewer.
  bool get viewable => mediaPath.isNotEmpty && !deleted && (type == 'image' || type == 'video' || type == 'sticker');

  /// Text, or a file that was kept and that WhatsApp takes again.
  bool get forwardable {
    if (deleted) return false;
    if (!hasMedia) return type == 'text' && text.trim().isNotEmpty;
    if (mediaPath.isEmpty) return false;
    return type != 'sticker' || mime.contains('webp');
  }

  /// File name for a download: the document's own, else type + extension.
  String get downloadName {
    if (fileName.isNotEmpty) return fileName;
    final ext = mediaPath.contains('.') ? mediaPath.split('.').last : 'bin';
    final when = at == null ? '' : '_${at!.year}${_two(at!.month)}${_two(at!.day)}_${_two(at!.hour)}${_two(at!.minute)}';
    return 'WhatsApp_$type$when.$ext';
  }

  /// What the bubble can show of the file.
  WaMediaState mediaState(DateTime now) {
    if (!hasMedia) return WaMediaState.none;
    if (mediaPath.isNotEmpty) return WaMediaState.saved;
    if (mediaError == 'tooBig') return WaMediaState.tooBig;
    if (mediaError.isNotEmpty) return WaMediaState.failed;
    // Only new live / phone messages are downloaded, within a minute or two.
    final fresh = at != null && now.difference(at!) < const Duration(minutes: 10);
    if ((via == 'live' || via == 'phone') && fresh) return WaMediaState.saving;
    return WaMediaState.notKept;
  }

  /// The file to play: the M4A copy when there is one (plays in every browser).
  String get playPath => m4aPath.isNotEmpty ? m4aPath : mediaPath;
}

String _two(int n) => n.toString().padLeft(2, '0');

enum WaMediaState { none, saving, saved, failed, tooBig, notKept }

/// Storage download link of a WhatsApp file (developer read only).
final waMediaUrlProvider = FutureProvider.family<String, String>(
  (ref, path) => FirebaseStorage.instance.ref(path).getDownloadURL(),
);

/// The last 9 digits of a phone number: the same number written as 05…,
/// 9665… or +966 5… compares equal (as the client search does).
String phoneKey(String s) {
  final d = s.replaceAll(RegExp(r'\D'), '');
  return d.length <= 9 ? d : d.substring(d.length - 9);
}

/// Clients having [waId] as a phone, mobile or contact number. Hidden clients
/// count only when no visible one has it (2026-12-22: a hidden duplicate took
/// the chat, and its records were empty).
List<Client> clientsForWaId(String waId, List<Client> clients) {
  final key = phoneKey(waId);
  if (key.length < 9) return const [];
  bool has(String s) => s.trim().isNotEmpty && phoneKey(s) == key;
  final all = [
    for (final c in clients)
      if (has(c.phone) || has(c.mobile) || c.contacts.any((k) => has(k.phone) || has(k.mobile))) c,
  ];
  final visible = [for (final c in all) if (!c.hidden) c];
  return visible.isEmpty ? all : visible;
}

/// Whose number [waId] is at [client]: the extra contact with it, else the
/// main contact person when it's the client's own number; '' = unknown.
String waPersonOf(String waId, Client client) {
  final key = phoneKey(waId);
  if (key.length < 9) return '';
  for (final k in client.contacts) {
    if (phoneKey(k.mobile) == key || phoneKey(k.phone) == key) return k.name.trim();
  }
  return phoneKey(client.mobile) == key || phoneKey(client.phone) == key ? client.contactPerson.trim() : '';
}

/// Chats matching [query] by customer name, number or matched client name.
List<WaChat> filterChats(List<WaChat> chats, String query, String Function(WaChat) clientName) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return chats;
  final digits = q.replaceAll(RegExp(r'\D'), '');
  return [
    for (final c in chats)
      if (c.profileName.toLowerCase().contains(q) ||
          clientName(c).toLowerCase().contains(q) ||
          (digits.length >= 3 && c.waId.contains(digits)))
        c,
  ];
}

/// `wa_chats` / `wa_numbers` as far as the person may see them (null = not at
/// all): managers everything, the sales team what lists them in `viewerIds`.
Query<Map<String, dynamic>>? waQuery(Ref ref, String collection) {
  final (uid, all, sees) = ref.watch(currentUserProvider.select((v) {
    final me = v.value;
    return (me?.id, managesWhatsapp(me), seesWhatsapp(me));
  }));
  if (uid == null || !sees) return null;
  final col = FirebaseFirestore.instance.collection(collection);
  return all ? col : col.where('viewerIds', arrayContains: uid);
}

final waChatsProvider = StreamProvider<List<WaChat>>((ref) {
  final q = waQuery(ref, 'wa_chats');
  if (q == null) return Stream.value(const []);
  return q
      .orderBy('lastAt', descending: true)
      .limit(300)
      .snapshots()
      .map((s) => s.docs.map(WaChat.fromDoc).toList());
});

/// The newest 300 messages of a chat, oldest first.
final waMessagesProvider = StreamProvider.family<List<WaMessage>, String>((ref, chatId) {
  return FirebaseFirestore.instance
      .collection('wa_chats/$chatId/messages')
      .orderBy('at', descending: true)
      .limit(300)
      .snapshots()
      .map((s) => s.docs.map(WaMessage.fromDoc).toList().reversed.toList());
});

/// Thrown by [sendWaText] when the 24-hour window has closed.
class WaWindowClosed implements Exception {}

Future<void> sendWaText(String chatId, String text, {String? replyTo}) => saving(() async {
      try {
        await FirebaseFunctions.instance
            .httpsCallable('waSend')
            .call({'chatId': chatId, 'text': text, 'replyTo': ?replyTo});
      } on FirebaseFunctionsException catch (e) {
        if (e.message == 'window') throw WaWindowClosed();
        rethrow;
      }
    });

Future<void> markWaRead(String chatId) =>
    FirebaseFunctions.instance.httpsCallable('waMarkRead').call({'chatId': chatId});

/// "Mark all as read": the phone's own read state never reaches us (Meta
/// sends no event for it), so badges can be cleared by hand.
Future<void> markWaAllRead(List<String> chatIds) =>
    saving(() => FirebaseFunctions.instance.httpsCallable('waMarkRead').call({'chatIds': chatIds}));
