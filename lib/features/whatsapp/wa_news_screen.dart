import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ltr_phone.dart';
import '../../core/search_text.dart';
import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../clients/client_status.dart';
import '../clients/clients_repository.dart';
import 'wa_chat.dart';
import 'wa_send_doc.dart';
import 'wa_templates.dart';

/// One person the news can go to: a CRM client's first WhatsApp number, or a
/// WhatsApp chat that belongs to no client.
class WaNewsPick {
  const WaNewsPick({required this.waId, required this.name, required this.lang, this.clientId, this.city = '', this.optedOut = false});

  final String waId;
  final String name;
  final String lang;
  final String? clientId;
  final String city;
  final bool optedOut;
}

/// Everyone the news can reach from one number: clients (active, first number)
/// + chats of that number without a client. A number that opted out (any chat
/// of [chats] with it) is marked and never sent to.
List<WaNewsPick> waNewsPeople({required List<Client> clients, required List<WaChat> chats}) {
  final optedOut = {for (final c in chats) if (c.optedOut) c.waId};
  final out = <WaNewsPick>[];
  final seen = <String>{};
  for (final c in clients) {
    final n = clientWaNumbers(c).firstOrNull;
    if (n == null || !seen.add(n.waId)) continue;
    out.add(WaNewsPick(
      waId: n.waId,
      name: c.name,
      lang: guessWaLang(c.name),
      clientId: c.id,
      city: c.city,
      optedOut: optedOut.contains(n.waId),
    ));
  }
  for (final c in chats) {
    if (!seen.add(c.waId)) continue;
    final name = c.profileName.isNotEmpty ? c.profileName : '+${c.waId}'; // goes out in the message
    out.add(WaNewsPick(waId: c.waId, name: name, lang: guessWaLang(name), optedOut: c.optedOut));
  }
  out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return out;
}

/// /whatsapp/news: a photo + English and Arabic text sent to customers with
/// the marketing template "wpc_news" (each in their language; "Stop updates"
/// button). Developer only while built.
class WaNewsScreen extends ConsumerStatefulWidget {
  const WaNewsScreen({super.key});

  @override
  ConsumerState<WaNewsScreen> createState() => _WaNewsScreenState();
}

class _WaNewsScreenState extends ConsumerState<WaNewsScreen> {
  final _en = TextEditingController();
  final _ar = TextEditingController();
  final _search = TextEditingController();
  String? _from;
  Uint8List? _photo;
  final _picked = <String>{};
  final _lang = <String, String>{};
  bool _sending = false;
  int _done = 0;
  WaNewsResult? _result;

  @override
  void dispose() {
    _en.dispose();
    _ar.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final l10n = AppLocalizations.of(context);
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final jpeg = waNewsImage(await files.first.readAsBytes());
    if (!mounted) return;
    if (jpeg == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.waNewsBadPhoto)));
      return;
    }
    setState(() => _photo = jpeg);
  }

  Future<void> _send(List<WaNewsPick> people, String fromId) async {
    final l10n = AppLocalizations.of(context);
    final targets = [for (final p in people) if (_picked.contains(p.waId) && !p.optedOut) p];
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.waNewsConfirmTitle(targets.length)),
        content: Text(l10n.waNewsConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(MaterialLocalizations.of(c).cancelButtonLabel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.waSend)),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      _sending = true;
      _done = 0;
      _result = null;
    });
    try {
      final r = await sendWaNews(
        phoneNumberId: fromId,
        jpeg: _photo!,
        textEn: _en.text,
        textAr: _ar.text,
        recipients: [
          for (final p in targets)
            WaNewsRecipient(waId: p.waId, name: p.name, lang: _lang[p.waId] ?? p.lang, clientId: p.clientId),
        ],
        onProgress: (n) {
          if (mounted) setState(() => _done = n);
        },
      );
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.waActionFailed('$e'))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final infoV = ref.watch(waTemplatesProvider);
    final info = infoV.value;
    final clients = (ref.watch(clientsProvider).value ?? const <Client>[]).where((c) => c.status == ClientStatus.active).toList();
    final allChats = ref.watch(waChatsProvider).value ?? const <WaChat>[];

    if (info == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.waNewsTitle)),
        body: Center(child: infoV.hasError ? Text(l10n.waActionFailed('${infoV.error}')) : const CircularProgressIndicator()),
      );
    }
    final def = info.def('news');
    if (info.numbers.isEmpty || def == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.waNewsTitle)), body: Center(child: Text(l10n.waNoNumbersYet)));
    }
    // One number sends news (2026-12-21, user): once chosen, only that one.
    final locked = info.numbers.where((n) => n.broadcast).firstOrNull;
    final fromId = locked?.phoneNumberId ?? _from ?? info.numbers.first.phoneNumberId;
    final from = info.numbers.firstWhere((n) => n.phoneNumberId == fromId, orElse: () => info.numbers.first);
    final chats = allChats.where((c) => c.phoneNumberId == from.phoneNumberId).toList();
    final people = waNewsPeople(clients: clients, chats: [
      ...chats,
      // Opt-outs from any of our numbers count.
      for (final c in allChats) if (c.optedOut && c.phoneNumberId != from.phoneNumberId) c,
    ]);
    final q = _search.text.trim();
    final shown = q.isEmpty
        ? people
        : people.where((p) => searchHas(p.name, q) || searchHas(p.city, q) || (searchDigits(q).length >= 3 && p.waId.contains(searchDigits(q)))).toList();
    final enState = info.stateFor(from.wabaId, def.name, 'en');
    final arState = info.stateFor(from.wabaId, def.name, 'ar');
    final count = people.where((p) => _picked.contains(p.waId) && !p.optedOut).length;
    final canSend = !_sending &&
        _photo != null &&
        _en.text.trim().isNotEmpty &&
        _ar.text.trim().isNotEmpty &&
        count > 0 &&
        enState.approved &&
        arState.approved;

    final form = ListView(padding: const EdgeInsets.all(16), children: [
      Text(l10n.waNewsIntro),
      const SizedBox(height: 12),
      if (locked != null)
        InputDecorator(
          decoration: InputDecoration(isDense: true, labelText: l10n.waSendFrom, helperText: l10n.waBroadcastLocked, helperMaxLines: 2),
          child: Text(locked.label),
        )
      else
        DropdownButtonFormField<String>(
          initialValue: from.phoneNumberId,
          isExpanded: true,
          decoration: InputDecoration(isDense: true, labelText: l10n.waSendFrom, helperText: l10n.waBroadcastPickHint, helperMaxLines: 2),
          items: [
            for (final n in info.numbers) DropdownMenuItem(value: n.phoneNumberId, child: Text(n.label, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => _from = v),
        ),
      const SizedBox(height: 8),
      Wrap(spacing: 12, children: [
        Text('English: ${waStatusLabel(l10n, enState)}', style: TextStyle(color: enState.approved ? Colors.green.shade700 : Colors.red.shade700)),
        Text('عربي: ${waStatusLabel(l10n, arState)}', style: TextStyle(color: arState.approved ? Colors.green.shade700 : Colors.red.shade700)),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        OutlinedButton.icon(
          onPressed: _sending ? null : _pickPhoto,
          icon: const Icon(Icons.image_outlined),
          label: Text(_photo == null ? l10n.waNewsPickPhoto : l10n.waNewsChangePhoto),
        ),
      ]),
      if (_photo != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 240), child: Image.memory(_photo!, fit: BoxFit.contain)),
          ),
        ),
      const SizedBox(height: 12),
      TextField(
        controller: _en,
        minLines: 3,
        maxLines: 8,
        maxLength: 900,
        decoration: InputDecoration(labelText: l10n.waNewsTextEn, border: const OutlineInputBorder()),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _ar,
        minLines: 3,
        maxLines: 8,
        maxLength: 900,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(labelText: l10n.waNewsTextAr, border: const OutlineInputBorder()),
        onChanged: (_) => setState(() {}),
      ),
      Text(l10n.waNewsOneLine, style: theme.textTheme.bodySmall),
      const SizedBox(height: 12),
      Text(l10n.waNewsPreview, style: theme.textTheme.titleSmall),
      const SizedBox(height: 6),
      for (final lang in ['en', 'ar'])
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFD9FDD3), borderRadius: BorderRadius.circular(8)),
          child: Directionality(
            textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (_photo != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 120), child: Image.memory(_photo!)),
                ),
              Text(def.fill(lang, [lang == 'ar' ? 'محمد' : 'Mohammed', lang == 'ar' ? _ar.text : _en.text]),
                  style: const TextStyle(color: Colors.black87)),
              if (def.footer.isNotEmpty) Text(def.footer, style: const TextStyle(color: Colors.black45, fontSize: 12)),
              const Divider(),
              Center(child: Text(def.stopButton[lang] ?? '', style: TextStyle(color: Colors.blue.shade700))),
            ]),
          ),
        ),
      const SizedBox(height: 8),
      if (_sending) ...[
        LinearProgressIndicator(value: count == 0 ? null : _done / count),
        const SizedBox(height: 4),
        Text(l10n.waNewsProgress(_done, count)),
      ],
      if (_result != null) _ResultBox(result: _result!),
      const SizedBox(height: 8),
      FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1DA851)),
        onPressed: canSend ? () => _send(people, from.phoneNumberId) : null,
        icon: const Icon(Icons.campaign),
        label: Text(l10n.waNewsSendTo(count)),
      ),
    ]);

    final list = Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: TextField(
          controller: _search,
          decoration: InputDecoration(isDense: true, prefixIcon: const Icon(Icons.search), hintText: l10n.search, border: const OutlineInputBorder()),
          onChanged: (_) => setState(() {}),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(children: [
          Checkbox(
            tristate: true,
            value: shown.isEmpty || shown.every((p) => p.optedOut || !_picked.contains(p.waId))
                ? false
                : shown.every((p) => p.optedOut || _picked.contains(p.waId))
                    ? true
                    : null,
            onChanged: _sending
                ? null
                : (v) => setState(() {
                      final all = shown.where((p) => !p.optedOut).map((p) => p.waId);
                      if (v == true) {
                        _picked.addAll(all);
                      } else {
                        _picked.removeAll(all);
                      }
                    }),
          ),
          Expanded(child: Text(l10n.waNewsSelectShown(shown.length))),
          Text(l10n.waNewsPicked(count), style: theme.textTheme.bodySmall),
          const SizedBox(width: 12),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: ListView.builder(
          itemCount: shown.length,
          itemBuilder: (_, i) {
            final p = shown[i];
            final lang = _lang[p.waId] ?? p.lang;
            return CheckboxListTile(
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: !p.optedOut && _picked.contains(p.waId),
              onChanged: p.optedOut || _sending
                  ? null
                  : (v) => setState(() => v == true ? _picked.add(p.waId) : _picked.remove(p.waId)),
              title: Text(p.name.startsWith('+') ? ltrPhone(p.name) : p.name, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                [
                  ltrPhone('+${p.waId}'),
                  if (p.city.isNotEmpty) p.city,
                  if (p.clientId == null) l10n.waNewsChatOnly,
                  if (p.optedOut) l10n.waNewsOptedOut,
                ].join(' · '),
              ),
              secondary: p.optedOut
                  ? null
                  : TextButton(
                      onPressed: _sending ? null : () => setState(() => _lang[p.waId] = lang == 'ar' ? 'en' : 'ar'),
                      child: Text(lang == 'ar' ? 'عربي' : 'EN'),
                    ),
            );
          },
        ),
      ),
    ]);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.waNewsTitle)),
      body: LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 900
            ? Row(children: [
                Expanded(child: form),
                const VerticalDivider(width: 1),
                SizedBox(width: 420, child: list),
              ])
            : DefaultTabController(
                length: 2,
                child: Column(children: [
                  TabBar(tabs: [Tab(text: l10n.waNewsMessageTab), Tab(text: l10n.waNewsPicked(count))]),
                  Expanded(child: TabBarView(children: [form, list])),
                ]),
              ),
      ),
    );
  }
}

class _ResultBox extends StatelessWidget {
  const _ResultBox({required this.result});

  final WaNewsResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.waNewsSent(result.sent), style: const TextStyle(fontWeight: FontWeight.bold)),
        if (result.optedOut > 0) Text(l10n.waNewsSkippedOptOut(result.optedOut)),
        if (result.notApproved > 0) Text(l10n.waNewsNotApproved(result.notApproved)),
        if (result.failed > 0) Text(l10n.waNewsFailed(result.failed), style: TextStyle(color: Colors.red.shade700)),
        for (final e in result.errors.take(10)) Text(e, style: const TextStyle(fontSize: 12)),
      ]),
    );
  }
}
