import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../core/ltr_phone.dart';
import '../../core/saving.dart';
import '../clients/client.dart';

/// WhatsApp templates of WPC (2026-12-21): quotation, invoice, statement
/// (PDF on top, utility) and news (photo on top, marketing), each in English
/// and Arabic. Definitions live in functions/waTemplates.js and come with the
/// `waTemplates` answer, so the text shown here is the text Meta has.

class WaTemplateDef {
  const WaTemplateDef({
    required this.key,
    required this.name,
    required this.category,
    required this.header,
    required this.params,
    required this.text,
    this.footer = '',
    this.stopButton = const {},
  });

  factory WaTemplateDef.fromMap(Map<dynamic, dynamic> m) => WaTemplateDef(
        key: '${m['key']}',
        name: '${m['name']}',
        category: '${m['category']}',
        header: '${m['header']}',
        params: [for (final p in (m['params'] as List? ?? const [])) '$p'],
        text: {for (final e in (m['text'] as Map? ?? const {}).entries) '${e.key}': '${e.value}'},
        footer: '${m['footer'] ?? ''}',
        stopButton: {for (final e in (m['stopButton'] as Map? ?? const {}).entries) '${e.key}': '${e.value}'},
      );

  final String key;
  final String name;

  /// UTILITY | MARKETING (Meta's price group).
  final String category;

  /// DOCUMENT (a PDF) | IMAGE (a photo).
  final String header;
  final List<String> params;
  final Map<String, String> text;
  final String footer;
  final Map<String, String> stopButton;

  bool get marketing => category == 'MARKETING';

  /// The message as the customer reads it.
  String fill(String lang, List<String> values) => (text[lang] ?? '').replaceAllMapped(
        RegExp(r'\{\{(\d+)\}\}'),
        (m) {
          final i = int.parse(m[1]!) - 1;
          return i < values.length ? waCleanParam(values[i]) : m[0]!;
        },
      );
}

/// What WhatsApp allows inside a template value (= cleanParam in waTemplates.js).
String waCleanParam(String v, {int max = 900}) {
  final s = v.replaceAll(RegExp(r'[\r\n\t]+'), ' ').replaceAll(RegExp(r' {4,}'), '   ').trim();
  return s.length > max ? s.substring(0, max) : s;
}

/// Meta's state of one template in one account.
class WaTemplateState {
  const WaTemplateState({this.status = '', this.reason});

  final String status;
  final String? reason;

  bool get approved => status == 'APPROVED';
  bool get pending => status == 'PENDING' || status == 'IN_APPEAL';
  bool get rejected => status == 'REJECTED' || status == 'DISABLED' || status == 'PAUSED';
}

class WaNumberInfo {
  const WaNumberInfo({
    required this.phoneNumberId,
    required this.display,
    required this.verifiedName,
    required this.wabaId,
    this.ownerId,
    this.name = '',
    this.broadcast = false,
  });

  final String phoneNumberId;
  final String display;
  final String verifiedName;
  final String wabaId;
  final String? ownerId;

  /// Our own name for the number (WhatsApp numbers page).
  final String name;

  /// The one number that sends news.
  final bool broadcast;

  String get label => [
        if (name.isNotEmpty) name else if (verifiedName.isNotEmpty) verifiedName,
        ltrPhone('+$display'),
      ].join(' · ');
}

class WaTemplatesInfo {
  const WaTemplatesInfo({required this.templates, required this.byWaba, required this.numbers, this.errors = const []});

  factory WaTemplatesInfo.fromMap(Map<dynamic, dynamic> m) => WaTemplatesInfo(
        templates: [for (final t in (m['templates'] as List? ?? const [])) WaTemplateDef.fromMap(t as Map)],
        byWaba: {
          for (final w in (m['byWaba'] as Map? ?? const {}).entries)
            '${w.key}': {
              for (final t in (w.value as Map).entries)
                '${t.key}': WaTemplateState(status: '${(t.value as Map)['status'] ?? ''}', reason: (t.value as Map)['reason'] as String?),
            },
        },
        numbers: [
          for (final n in (m['numbers'] as List? ?? const []))
            WaNumberInfo(
              phoneNumberId: '${(n as Map)['phoneNumberId']}',
              display: '${n['display'] ?? ''}',
              verifiedName: '${n['verifiedName'] ?? ''}',
              wabaId: '${n['wabaId'] ?? ''}',
              ownerId: n['ownerId'] as String?,
              name: '${n['label'] ?? ''}',
              broadcast: n['broadcast'] == true,
            ),
        ],
        errors: [
          for (final e in (m['errors'] as List? ?? const []))
            [(e as Map)['name'], e['lang'], e['error']].where((x) => x != null).join(' · '),
        ],
      );

  final List<WaTemplateDef> templates;

  /// wabaId → "wpc_quotation:en" → state.
  final Map<String, Map<String, WaTemplateState>> byWaba;
  final List<WaNumberInfo> numbers;
  final List<String> errors;

  WaTemplateDef? def(String key) => templates.where((t) => t.key == key).firstOrNull;

  WaTemplateState stateFor(String wabaId, String name, String lang) =>
      byWaba[wabaId]?['$name:$lang'] ?? const WaTemplateState();

  /// Accounts = distinct WABAs of the numbers, with a number to name them.
  List<WaNumberInfo> get accounts {
    final seen = <String>{};
    return [for (final n in numbers) if (n.wabaId.isNotEmpty && seen.add(n.wabaId)) n];
  }
}

Future<WaTemplatesInfo> _call(String action) async {
  final r = await FirebaseFunctions.instance
      .httpsCallable('waTemplates', options: HttpsCallableOptions(timeout: const Duration(minutes: 5)))
      .call({'action': action});
  return WaTemplatesInfo.fromMap(r.data as Map);
}

/// Definitions + Meta's statuses (read fresh when watched; invalidate to refresh).
final waTemplatesProvider = FutureProvider<WaTemplatesInfo>((ref) => _call('status'));

/// Makes the templates missing in any account (Meta then reviews them).
Future<WaTemplatesInfo> createWaTemplates() => saving(() => _call('create'));

/// A phone number as WhatsApp wants it (= waIdFromPhone in waTemplates.js):
/// Saudi 05… / 5… / +966… / 00966… → 9665…, other countries need + or 00.
String waIdFromPhone(String s) {
  var d = s.trim().replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}');
  final plus = d.startsWith('+');
  d = d.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('00')) return d.length >= 10 ? d.substring(2) : '';
  if (RegExp(r'^05\d{8}$').hasMatch(d)) return '966${d.substring(1)}';
  if (RegExp(r'^5\d{8}$').hasMatch(d)) return '966$d';
  if (RegExp(r'^9665\d{8}$').hasMatch(d)) return d;
  if (plus && d.length >= 8 && d.length <= 15) return d;
  if (RegExp(r'^0\d{8}$').hasMatch(d)) return '';
  return d.length >= 11 && d.length <= 15 ? d : '';
}

/// A client's WhatsApp-able numbers: mobile, phone, then contacts' (no repeats).
List<({String waId, String label})> clientWaNumbers(Client c) {
  final out = <({String waId, String label})>[];
  final seen = <String>{};
  void add(String raw, String who) {
    final id = waIdFromPhone(raw);
    if (id.isNotEmpty && seen.add(id)) out.add((waId: id, label: who.isEmpty ? ltrPhone('+$id') : '$who · ${ltrPhone('+$id')}'));
  }

  add(c.mobile, c.contactPerson);
  add(c.phone, c.contactPerson);
  for (final k in c.contacts) {
    add(k.mobile, k.name);
    add(k.phone, k.name);
  }
  return out;
}

/// Arabic when the name is written in Arabic, else English (changeable).
String guessWaLang(String name) => RegExp('[\u0600-\u06FF]').hasMatch(name) ? 'ar' : 'en';

/// Thrown when the 24-hour window is closed and the template isn't approved yet.
class WaTemplateNotApproved implements Exception {}

/// Sends a quotation / invoice / statement (PDF). Answers whether it went as
/// a template (window closed) or a normal message.
Future<({String chatId, bool template})> sendWaTemplate({
  required String phoneNumberId,
  required String to,
  required String key,
  required String lang,
  required List<String> params,
  required Uint8List pdf,
  required String fileName,
  String? clientId,
}) =>
    saving(() async {
      try {
        final r = await FirebaseFunctions.instance
            .httpsCallable('waSendTemplate', options: HttpsCallableOptions(timeout: const Duration(minutes: 2)))
            .call({
          'phoneNumberId': phoneNumberId,
          'to': to,
          'key': key,
          'lang': lang,
          'params': params,
          'file': {'base64': base64Encode(pdf), 'mime': 'application/pdf', 'name': fileName},
          'clientId': ?clientId,
        });
        final d = r.data as Map;
        return (chatId: '${d['chatId']}', template: d['template'] == true);
      } on FirebaseFunctionsException catch (e) {
        if (e.message == 'notApproved') throw WaTemplateNotApproved();
        rethrow;
      }
    });

/// One recipient of the news.
class WaNewsRecipient {
  const WaNewsRecipient({required this.waId, required this.name, required this.lang, this.clientId, this.optedOut = false});

  final String waId;
  final String name;
  final String lang;
  final String? clientId;
  final bool optedOut;
}

/// Per-recipient outcome of [sendWaNews].
class WaNewsResult {
  int sent = 0, asTemplate = 0, optedOut = 0, notApproved = 0, failed = 0;
  final errors = <String>[];
}

/// The photo for the news: JPEG at most 1600 px (WhatsApp takes JPEG / PNG ≤5 MB).
Uint8List? waNewsImage(Uint8List bytes) {
  final d = img.decodeImage(bytes);
  if (d == null) return null;
  var im = img.bakeOrientation(d);
  if (im.width > 1600 || im.height > 1600) {
    im = im.width >= im.height ? img.copyResize(im, width: 1600) : img.copyResize(im, height: 1600);
  }
  return img.encodeJpg(im, quality: 80);
}

/// Sends the news in batches of 50; [onProgress] after each batch.
Future<WaNewsResult> sendWaNews({
  required String phoneNumberId,
  required Uint8List jpeg,
  required String textEn,
  required String textAr,
  required List<WaNewsRecipient> recipients,
  void Function(int done)? onProgress,
}) async {
  final out = WaNewsResult();
  final image = {'base64': base64Encode(jpeg), 'mime': 'image/jpeg', 'name': 'news.jpg'};
  for (var i = 0; i < recipients.length; i += 50) {
    final batch = recipients.sublist(i, i + 50 > recipients.length ? recipients.length : i + 50);
    final r = await saving(() => FirebaseFunctions.instance
        .httpsCallable('waSendNews', options: HttpsCallableOptions(timeout: const Duration(minutes: 9)))
        .call({
      'phoneNumberId': phoneNumberId,
      'image': image,
      'text': {'en': textEn, 'ar': textAr},
      'recipients': [
        for (final x in batch) {'to': x.waId, 'name': x.name, 'lang': x.lang, 'clientId': ?x.clientId},
      ],
    }));
    for (final res in ((r.data as Map)['results'] as List? ?? const [])) {
      final m = res as Map;
      if (m['ok'] == true) {
        out.sent++;
        if (m['template'] == true) out.asTemplate++;
      } else if (m['skipped'] == 'optedOut') {
        out.optedOut++;
      } else if (m['error'] == 'notApproved') {
        out.notApproved++;
      } else {
        out.failed++;
        out.errors.add('${ltrPhone('+${m['to']}')}: ${m['error']}');
      }
    }
    onProgress?.call(i + batch.length);
  }
  return out;
}
