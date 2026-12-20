import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/saving.dart';
import '../clients/client.dart';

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
    );
  }

  final String id;
  final String phoneNumberId;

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

  String get phoneText => '+$waId';

  /// When free replies stop; null = the customer never wrote.
  DateTime? get windowEndsAt => lastInAt?.add(waReplyWindow);
  bool windowOpen(DateTime now) => windowEndsAt != null && now.isBefore(windowEndsAt!);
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
  });

  factory WaMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const {};
    final errors = m['errors'];
    final media = m['media'];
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

  bool get outgoing => dir == 'out';

  /// Reactions are shown in the chat list only, not as a bubble.
  bool get isReaction => type == 'reaction';
}

/// The last 9 digits of a phone number: the same number written as 05…,
/// 9665… or +966 5… compares equal (as the client search does).
String phoneKey(String s) {
  final d = s.replaceAll(RegExp(r'\D'), '');
  return d.length <= 9 ? d : d.substring(d.length - 9);
}

/// Clients having [waId] as a phone, mobile or contact number.
List<Client> clientsForWaId(String waId, List<Client> clients) {
  final key = phoneKey(waId);
  if (key.length < 9) return const [];
  bool has(String s) => s.trim().isNotEmpty && phoneKey(s) == key;
  return [
    for (final c in clients)
      if (has(c.phone) || has(c.mobile) || c.contacts.any((k) => has(k.phone) || has(k.mobile))) c,
  ];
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

final waChatsProvider = StreamProvider<List<WaChat>>((ref) {
  return FirebaseFirestore.instance
      .collection('wa_chats')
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

Future<void> sendWaText(String chatId, String text) => saving(() async {
      try {
        await FirebaseFunctions.instance.httpsCallable('waSend').call({'chatId': chatId, 'text': text});
      } on FirebaseFunctionsException catch (e) {
        if (e.message == 'window') throw WaWindowClosed();
        rethrow;
      }
    });

Future<void> markWaRead(String chatId) =>
    FirebaseFunctions.instance.httpsCallable('waMarkRead').call({'chatId': chatId});
