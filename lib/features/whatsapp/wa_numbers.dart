import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ltr_phone.dart';
import '../../core/saving.dart';
import 'wa_chat.dart' show waQuery;
import 'wa_signup.dart';

/// WhatsApp numbers connected to WPC (2026-12-20): `wa_numbers/{phoneNumberId}`,
/// written by the `waWebhook` / `waConnect` functions only. A number connected
/// through Embedded Signup carries its owner (the salesperson who uses it),
/// whether it stays on the WhatsApp Business app (coexistence) and how each
/// connect step went.
class WaNumber {
  const WaNumber({
    required this.id,
    this.display = '',
    this.displayText = '',
    this.verifiedName = '',
    this.wabaId = '',
    this.quality = '',
    this.platformType = '',
    this.coexistence,
    this.ownerId,
    this.connectedAt,
    this.lastEventAt,
    this.steps = const [],
    this.label = '',
    this.broadcast = false,
  });

  /// Our own name for the number (2026-12-21, user), e.g. "Showroom Riyadh".
  final String label;

  /// The one number that sends news (broadcasts).
  final bool broadcast;

  final String id;
  final String display;
  final String displayText;
  final String verifiedName;
  final String wabaId;
  final String quality;
  final String platformType;

  /// null = not connected through WPC (e.g. the test number).
  final bool? coexistence;
  final String? ownerId;
  final DateTime? connectedAt;
  final DateTime? lastEventAt;
  final List<WaConnectStep> steps;

  factory WaNumber.fromMap(String id, Map<String, dynamic> d) => WaNumber(
        id: id,
        display: (d['display'] ?? '').toString(),
        displayText: (d['displayText'] ?? '').toString(),
        verifiedName: (d['verifiedName'] ?? '').toString(),
        label: (d['label'] ?? '').toString(),
        broadcast: d['broadcast'] == true,
        wabaId: (d['wabaId'] ?? '').toString(),
        quality: (d['quality'] ?? '').toString(),
        platformType: (d['platformType'] ?? '').toString(),
        coexistence: d['coexistence'] is bool ? d['coexistence'] as bool : null,
        ownerId: d['ownerId'] is String && (d['ownerId'] as String).isNotEmpty ? d['ownerId'] as String : null,
        connectedAt: d['connectedAt'] is Timestamp ? (d['connectedAt'] as Timestamp).toDate() : null,
        lastEventAt: d['lastEventAt'] is Timestamp ? (d['lastEventAt'] as Timestamp).toDate() : null,
        steps: [
          for (final s in (d['connectSteps'] as List? ?? const []))
            if (s is Map) WaConnectStep.fromMap(Map<String, dynamic>.from(s)),
        ],
      );

  /// "+966 50 123 4567" as Meta writes it, else the digits with a +.
  String get shownNumber => displayText.isNotEmpty ? displayText : (display.isNotEmpty ? '+$display' : id);

  bool get connectedHere => connectedAt != null;

  /// Steps that went wrong when it was connected (shown to try again).
  List<WaConnectStep> get failedSteps => [for (final s in steps) if (!s.ok) s];
}

/// One step of `waConnect`: subscribe | syncContacts | syncHistory | register.
class WaConnectStep {
  const WaConnectStep({required this.step, required this.ok, this.error = ''});

  final String step;
  final bool ok;
  final String error;

  factory WaConnectStep.fromMap(Map<String, dynamic> d) =>
      WaConnectStep(step: (d['step'] ?? '').toString(), ok: d['ok'] == true, error: (d['error'] ?? '').toString());
}

/// Numbers with a number first sorted by what's shown.
final waNumbersProvider = StreamProvider<List<WaNumber>>((ref) {
  final q = waQuery(ref, 'wa_numbers');
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) {
    final list = [for (final d in s.docs) WaNumber.fromMap(d.id, d.data())];
    list.sort((a, b) => a.shownNumber.compareTo(b.shownNumber));
    return list;
  });
});

/// What the browser's pop-up needs.
class WaSignupConfig {
  const WaSignupConfig({required this.appId, required this.configId, required this.graphVersion});

  final String appId;
  final String configId;
  final String graphVersion;

  bool get ready => appId.isNotEmpty && configId.isNotEmpty;
}

/// Reads the pop-up settings; with [configId] also saves a new configuration ID.
Future<WaSignupConfig> fetchWaSignupConfig({String? configId}) async {
  final r = await FirebaseFunctions.instance
      .httpsCallable('waSignupConfig')
      .call({'configId': ?configId});
  final d = Map<String, dynamic>.from(r.data as Map);
  return WaSignupConfig(
    appId: (d['appId'] ?? '').toString(),
    configId: (d['configId'] ?? '').toString(),
    graphVersion: (d['graphVersion'] ?? 'v27.0').toString(),
  );
}

/// What Meta's pop-up gave back (see web/wa_signup.js).
class WaSignupResult {
  const WaSignupResult({
    this.code = '',
    this.wabaId = '',
    this.phoneNumberId = '',
    this.businessId = '',
    this.cancelled = false,
    this.step = '',
    this.error = '',
  });

  final String code;
  final String wabaId;
  final String phoneNumberId;
  final String businessId;
  final bool cancelled;
  final String step;
  final String error;

  bool get finished => code.isNotEmpty;

  factory WaSignupResult.fromJson(String json) {
    Map<String, dynamic> d;
    try {
      d = Map<String, dynamic>.from(jsonDecode(json) as Map);
    } catch (_) {
      return const WaSignupResult(error: 'Unreadable answer from Meta');
    }
    String s(String k) => (d[k] ?? '').toString();
    return WaSignupResult(
      code: s('code'),
      wabaId: s('wabaId'),
      phoneNumberId: s('phoneNumberId'),
      businessId: s('businessId'),
      cancelled: d['cancelled'] == true,
      step: s('step'),
      error: s('error'),
    );
  }
}

/// Opens Meta's pop-up. Call it straight from the button press (no await
/// before it), or the browser blocks the pop-up.
Future<WaSignupResult> runWaSignup(WaSignupConfig config, {required bool coexistence}) async =>
    WaSignupResult.fromJson(await startWaSignup(config.configId, coexistence));

/// What `waConnect` answered.
class WaConnectResult {
  const WaConnectResult({required this.phoneNumberId, required this.display, required this.verifiedName, required this.steps});

  final String phoneNumberId;
  final String display;
  final String verifiedName;
  final List<WaConnectStep> steps;

  List<WaConnectStep> get failed => [for (final s in steps) if (!s.ok) s];
}

Future<WaConnectResult> connectWaNumber(WaSignupResult r, {required bool coexistence, String? ownerId}) =>
    saving(() async {
      final res = await FirebaseFunctions.instance
          .httpsCallable('waConnect', options: HttpsCallableOptions(timeout: const Duration(seconds: 130)))
          .call({
        'code': r.code,
        'wabaId': r.wabaId,
        'phoneNumberId': r.phoneNumberId,
        'businessId': r.businessId,
        'coexistence': coexistence,
        'ownerId': ?ownerId,
      });
      final d = Map<String, dynamic>.from(res.data as Map);
      return WaConnectResult(
        phoneNumberId: (d['phoneNumberId'] ?? '').toString(),
        display: (d['display'] ?? '').toString(),
        verifiedName: (d['verifiedName'] ?? '').toString(),
        steps: [
          for (final s in (d['steps'] as List? ?? const []))
            if (s is Map) WaConnectStep.fromMap(Map<String, dynamic>.from(s)),
        ],
      );
    });

/// The number's own name ('' = none).
Future<void> setWaNumberLabel(String phoneNumberId, String label) => saving(() => FirebaseFunctions.instance
    .httpsCallable('waSetNumberOwner')
    .call({'phoneNumberId': phoneNumberId, 'label': label}));

/// Makes this the one number that sends news (or stops it).
Future<void> setWaBroadcastNumber(String phoneNumberId, bool on) => saving(() => FirebaseFunctions.instance
    .httpsCallable('waSetNumberOwner')
    .call({'phoneNumberId': phoneNumberId, 'broadcast': on}));

Future<void> setWaNumberOwner(String phoneNumberId, String? ownerId) => saving(() => FirebaseFunctions.instance
    .httpsCallable('waSetNumberOwner')
    .call({'phoneNumberId': phoneNumberId, 'ownerId': ownerId ?? ''}));


/// Short name of a number for the chat-list switcher (2026-12-21): its own
/// name, else the person using it, else WhatsApp's business name, else the number.
String waNumberLabel(WaNumber n, String Function(String uid) nameOf) {
  if (n.label.isNotEmpty) return n.label;
  final owner = n.ownerId == null ? '' : nameOf(n.ownerId!);
  if (owner.isNotEmpty) return owner;
  if (n.verifiedName.isNotEmpty) return n.verifiedName;
  return waNumberPhone(n);
}

/// The number as written (+966 50 …), else '+' and the digits.
String waNumberPhone(WaNumber n) =>
    ltrPhone(n.shownNumber);

/// Unread messages per number (chat list switcher badges).
Map<String, int> waUnreadByNumber(Iterable<({String phoneNumberId, int unread})> chats) {
  final out = <String, int>{};
  for (final c in chats) {
    out[c.phoneNumberId] = (out[c.phoneNumberId] ?? 0) + c.unread;
  }
  return out;
}
