import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers.dart';
import '../../core/save_file.dart';
import '../../core/saving.dart';
import '../../core/search_text.dart';
import '../../l10n/app_localizations.dart';
import 'wa_access.dart';
import 'wa_chat.dart';

/// Reply / forward / download / delete on a WhatsApp message (2026-12-21).

/// What the thread does with a message's menu.
class WaMessageActions {
  const WaMessageActions({
    required this.chat,
    required this.onReply,
    required this.chatTitle,
    this.canReply = true,
    this.canDelete = true,
  });

  /// False while a KAM reads a team member's chat.
  final bool canReply;

  /// Managers only: removing a message also takes it from what they review.
  final bool canDelete;

  final WaChat chat;
  final void Function(WaMessage) onReply;

  /// Name shown for the customer (client, profile name or number).
  final String Function(WaChat) chatTitle;
}

/// Result of [forwardWaMessage].
class WaForwardResult {
  const WaForwardResult({this.sent = 0, this.closed = 0, this.failed = const []});
  final int sent;
  final int closed;
  final List<String> failed;
}

Future<WaForwardResult> forwardWaMessage(String chatId, String msgId, List<String> toChatIds) => saving(() async {
      final r = await FirebaseFunctions.instance
          .httpsCallable('waForward', options: HttpsCallableOptions(timeout: const Duration(minutes: 5)))
          .call({'chatId': chatId, 'msgId': msgId, 'toChatIds': toChatIds});
      final d = Map<String, dynamic>.from(r.data as Map);
      return WaForwardResult(
        sent: (d['sent'] as List?)?.length ?? 0,
        closed: (d['closed'] as List?)?.length ?? 0,
        failed: [for (final f in (d['failed'] as List? ?? const [])) '${(f as Map)['error']}'],
      );
    });

Future<void> deleteWaMessage(String chatId, String msgId) => saving(() async {
      await FirebaseFunctions.instance.httpsCallable('waDeleteMessage').call({'chatId': chatId, 'msgId': msgId});
    });

/// Saves the message's file: a browser download on the web, the share sheet
/// on phones (save to Files / Photos from there).
Future<void> downloadWaMedia(WaMessage m) async {
  final Uint8List? bytes = await FirebaseStorage.instance.ref(m.mediaPath).getData(110 * 1024 * 1024);
  if (bytes == null) throw StateError('No file');
  final mime = m.mime.split(';').first.trim();
  if (kIsWeb) {
    saveBytes(bytes, m.downloadName, mime.isEmpty ? 'application/octet-stream' : mime);
  } else {
    await SharePlus.instance.share(ShareParams(files: [XFile.fromData(bytes, mimeType: mime, name: m.downloadName)]));
  }
}

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));

Future<void> runWaDownload(BuildContext context, WaMessage m) async {
  final l10n = AppLocalizations.of(context);
  try {
    await downloadWaMedia(m);
  } catch (e) {
    if (context.mounted) _snack(context, l10n.waActionFailed('$e'));
  }
}

/// Asks first; true when it was deleted.
Future<bool> confirmWaDelete(BuildContext context, WaChat chat, WaMessage m) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.waDeleteTitle),
      content: Text(l10n.waDeleteBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.waDelete),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  try {
    await deleteWaMessage(chat.id, m.id);
    return true;
  } on FirebaseFunctionsException catch (e) {
    if (context.mounted) _snack(context, l10n.waActionFailed(e.message ?? e.code));
    return false;
  }
}

void copyWaText(BuildContext context, WaMessage m) {
  Clipboard.setData(ClipboardData(text: m.text));
  _snack(context, AppLocalizations.of(context).waCopied);
}

/// Pick the chats to forward to (only those whose 24-hour window is open can
/// get it), then send.
Future<void> showWaForwardDialog(BuildContext context, WaMessageActions actions, WaMessage m) async {
  final l10n = AppLocalizations.of(context);
  final picked = await showDialog<List<String>>(
    context: context,
    builder: (_) => _ForwardDialog(actions: actions),
  );
  if (picked == null || picked.isEmpty || !context.mounted) return;
  try {
    final r = await forwardWaMessage(actions.chat.id, m.id, picked);
    if (!context.mounted) return;
    _snack(context, [
      if (r.sent > 0) l10n.waForwardSent(r.sent),
      if (r.closed > 0) l10n.waForwardClosed(r.closed),
      if (r.failed.isNotEmpty) l10n.waActionFailed(r.failed.first),
    ].join(' · '));
  } on FirebaseFunctionsException catch (e) {
    if (context.mounted) _snack(context, l10n.waActionFailed(e.message ?? e.code));
  }
}

class _ForwardDialog extends ConsumerStatefulWidget {
  const _ForwardDialog({required this.actions});

  final WaMessageActions actions;

  @override
  ConsumerState<_ForwardDialog> createState() => _ForwardDialogState();
}

class _ForwardDialogState extends ConsumerState<_ForwardDialog> {
  final _picked = <String>{};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final me = ref.watch(currentUserProvider).value;
    final title = widget.actions.chatTitle;
    final chats = [
      for (final c in ref.watch(waChatsProvider).value ?? const <WaChat>[])
        if (c.id != widget.actions.chat.id &&
            writesFromWa(me, c.ownerId) &&
            (_query.isEmpty || searchHas('${title(c)} ${c.profileName} ${c.waId}', _query)))
          c,
    ]..sort((a, b) {
        // Open windows first: only those can get it.
        final o = (b.windowOpen(now) ? 1 : 0) - (a.windowOpen(now) ? 1 : 0);
        return o != 0 ? o : (b.lastAt ?? DateTime(0)).compareTo(a.lastAt ?? DateTime(0));
      });
    return AlertDialog(
      title: Text(l10n.waForwardTitle),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: 440,
        height: 480,
        child: Column(children: [
          TextField(
            autofocus: true,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.waSearchChats, isDense: true),
            onChanged: (q) => setState(() => _query = q.trim()),
          ),
          const SizedBox(height: 6),
          Text(l10n.waForwardHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(children: [
              for (final c in chats)
                CheckboxListTile(
                  dense: true,
                  value: _picked.contains(c.id),
                  onChanged: !c.windowOpen(now) || (_picked.length >= 20 && !_picked.contains(c.id))
                      ? null
                      : (v) => setState(() => v == true ? _picked.add(c.id) : _picked.remove(c.id)),
                  title: Text(title(c), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    c.windowOpen(now)
                        ? c.phoneText
                        : '${c.phoneText} · ${l10n.waForwardWindowClosed}',
                    maxLines: 1,
                  ),
                ),
            ]),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton.icon(
          onPressed: _picked.isEmpty ? null : () => Navigator.pop(context, _picked.toList()),
          icon: const Icon(Icons.forward),
          label: Text(l10n.waForwardTo(_picked.length)),
        ),
      ],
    );
  }
}

/// "Deleted by Wissam · 21/12 08:15".
String waDeletedLine(AppLocalizations l10n, WaMessage m, String byName, String locale) =>
    l10n.waDeletedBy(byName, m.deletedAt == null ? '' : DateFormat('dd/MM HH:mm', locale).format(m.deletedAt!));
