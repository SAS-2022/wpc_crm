import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../clients/clients_repository.dart';
import 'wa_chat.dart';

const _outBubble = Color(0xFFD9FDD3);
const _readBlue = Color(0xFF53BDEB);

/// /whatsapp: chats of the connected WhatsApp numbers (phase 3, 2026-12-20;
/// developer only while built). Chat list left, the conversation right (on
/// narrow screens one at a time); replies go out through `waSend`.
class WhatsappScreen extends ConsumerStatefulWidget {
  const WhatsappScreen({super.key, this.chatId});

  final String? chatId;

  @override
  ConsumerState<WhatsappScreen> createState() => _WhatsappScreenState();
}

class _WhatsappScreenState extends ConsumerState<WhatsappScreen> {
  String? _open;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _open = widget.chatId;
  }

  void _select(WaChat c) {
    setState(() => _open = c.id);
    if (c.unread > 0) markWaRead(c.id).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chatsV = ref.watch(waChatsProvider);
    final clients = ref.watch(allClientsProvider).value ?? const <Client>[];
    final matches = <String, List<Client>>{};
    List<Client> clientsOf(WaChat c) => matches.putIfAbsent(c.id, () => clientsForWaId(c.waId, clients));
    String clientName(WaChat c) => clientsOf(c).firstOrNull?.name ?? '';

    final chats = chatsV.value ?? const <WaChat>[];
    final shown = filterChats(chats, _query, clientName);
    final open = chats.where((c) => c.id == _open).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.waTitle), actions: [
        IconButton(
          tooltip: l10n.waNumbersTitle,
          icon: const Icon(Icons.phone_android_outlined),
          onPressed: () => context.push('/whatsapp/numbers'),
        ),
      ]),
      body: chatsV.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (_) => LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 900;
          final list = _ChatList(
            chats: shown,
            empty: chats.isEmpty,
            selectedId: _open,
            clientName: clientName,
            onQuery: (q) => setState(() => _query = q),
            onTap: _select,
          );
          final thread = open == null
              ? Center(child: Text(chats.isEmpty ? '' : l10n.waPickChat))
              : _Thread(
                  key: ValueKey(open.id),
                  chat: open,
                  clients: clientsOf(open),
                  onBack: wide ? null : () => setState(() => _open = null),
                );
          if (!wide) return open == null ? list : thread;
          return Row(children: [
            SizedBox(width: 360, child: list),
            const VerticalDivider(width: 1),
            Expanded(child: thread),
          ]);
        }),
      ),
    );
  }
}

String _listTime(BuildContext context, DateTime? t, DateTime now) {
  if (t == null) return '';
  final locale = Localizations.localeOf(context).toString();
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  if (day == today) return DateFormat.Hm(locale).format(t);
  if (today.difference(day).inDays == 1) return AppLocalizations.of(context).waYesterday;
  return DateFormat('dd/MM/yyyy').format(t);
}

class _ChatList extends StatelessWidget {
  const _ChatList({
    required this.chats,
    required this.empty,
    required this.selectedId,
    required this.clientName,
    required this.onQuery,
    required this.onTap,
  });

  final List<WaChat> chats;
  final bool empty;
  final String? selectedId;
  final String Function(WaChat) clientName;
  final ValueChanged<String> onQuery;
  final ValueChanged<WaChat> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    if (empty) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.waNoChats, textAlign: TextAlign.center)),
      );
    }
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: TextField(
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search),
            hintText: l10n.waSearch,
            border: const OutlineInputBorder(),
          ),
          onChanged: onQuery,
        ),
      ),
      Expanded(
        child: ListView.separated(
          itemCount: chats.length,
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, i) {
            final c = chats[i];
            final client = clientName(c);
            final title = client.isNotEmpty ? client : (c.profileName.isNotEmpty ? c.profileName : c.phoneText);
            final sub = [if (client.isNotEmpty && c.profileName.isNotEmpty) c.profileName, c.phoneText].join(' · ');
            return ListTile(
              selected: c.id == selectedId,
              selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
              leading: CircleAvatar(child: Text(title.characters.first.toUpperCase())),
              title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                Row(children: [
                  if (c.lastDir == 'out') ...[
                    Icon(Icons.reply, size: 14, color: theme.colorScheme.outline),
                    const SizedBox(width: 2),
                  ],
                  Expanded(child: Text(c.lastText, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
              ]),
              isThreeLine: true,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_listTime(context, c.lastAt, now), style: theme.textTheme.labelSmall),
                  const SizedBox(height: 4),
                  if (c.unread > 0)
                    Badge(label: Text('${c.unread}'), backgroundColor: const Color(0xFF25D366)),
                ],
              ),
              onTap: () => onTap(c),
            );
          },
        ),
      ),
    ]);
  }
}

class _Thread extends ConsumerStatefulWidget {
  const _Thread({super.key, required this.chat, required this.clients, this.onBack});

  final WaChat chat;
  final List<Client> clients;
  final VoidCallback? onBack;

  @override
  ConsumerState<_Thread> createState() => _ThreadState();
}

class _ThreadState extends ConsumerState<_Thread> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await sendWaText(widget.chat.id, text);
      _text.clear();
    } on WaWindowClosed {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.waWindowClosed)));
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.waSendFailed(e.message ?? e.code))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final chat = widget.chat;
    final now = DateTime.now();
    final open = chat.windowOpen(now);
    final client = widget.clients.firstOrNull;
    final messages = [
      for (final m in ref.watch(waMessagesProvider(chat.id)).value ?? const <WaMessage>[])
        if (!m.isReaction) m,
    ];
    final locale = Localizations.localeOf(context).toString();

    final header = Material(
      color: theme.colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(children: [
          if (widget.onBack != null) IconButton(icon: const BackButtonIcon(), onPressed: widget.onBack),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                client?.name ?? (chat.profileName.isNotEmpty ? chat.profileName : chat.phoneText),
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [
                  if (chat.profileName.isNotEmpty && client != null) chat.profileName,
                  chat.phoneText,
                  if (widget.clients.length > 1)
                    l10n.waSeveralClients(widget.clients.length)
                  else if (client == null)
                    l10n.waNotAClient,
                ].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
            ]),
          ),
          if (client != null)
            TextButton.icon(
              icon: const Icon(Icons.storefront_outlined),
              label: Text(l10n.waOpenClient),
              onPressed: () => context.push('/clients/${client.id}'),
            ),
        ]),
      ),
    );

    // Newest at the bottom; a date line whenever the day changes.
    final items = <Widget>[];
    DateTime? lastDay;
    for (final m in messages) {
      final t = m.at;
      if (t != null) {
        final day = DateTime(t.year, t.month, t.day);
        if (day != lastDay) {
          lastDay = day;
          items.add(_DayLine(day: day, now: now));
        }
      }
      items.add(_Bubble(message: m, locale: locale));
    }

    return Column(children: [
      header,
      const Divider(height: 1),
      Expanded(
        child: Container(
          color: theme.colorScheme.surfaceContainerLowest,
          child: ListView(
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: items.reversed.toList(),
          ),
        ),
      ),
      const Divider(height: 1),
      if (!open)
        Container(
          width: double.infinity,
          color: theme.colorScheme.tertiaryContainer,
          padding: const EdgeInsets.all(12),
          child: Text(l10n.waWindowClosed, style: TextStyle(color: theme.colorScheme.onTertiaryContainer)),
        )
      else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.waWindowOpen(DateFormat('dd/MM HH:mm', locale).format(chat.windowEndsAt!)),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Focus(
                // Enter sends, Shift+Enter starts a new line.
                onKeyEvent: (_, e) {
                  if (e is KeyDownEvent &&
                      e.logicalKey == LogicalKeyboardKey.enter &&
                      !HardwareKeyboard.instance.isShiftPressed) {
                    _send();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: TextField(
                  controller: _text,
                  focusNode: _focus,
                  autofocus: true,
                  minLines: 1,
                  maxLines: 6,
                  maxLength: 4096,
                  buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                  decoration: InputDecoration(
                    hintText: l10n.waTypeMessage,
                    border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
                    isDense: true,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: l10n.waSend,
              style: IconButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
            ),
          ]),
        ),
      ],
    ]);
  }
}

class _DayLine extends StatelessWidget {
  const _DayLine({required this.day, required this.now});

  final DateTime day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    final text = diff == 0
        ? l10n.waToday
        : diff == 1
            ? l10n.waYesterday
            : DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(day);
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: Theme.of(context).textTheme.labelSmall),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.locale});

  final WaMessage message;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final m = message;
    final out = m.outgoing;
    final body = m.text.isNotEmpty
        ? m.text
        : m.type == 'text'
            ? ''
            : l10n.waAttachment(m.fileName.isNotEmpty ? m.fileName : m.type);
    final note = switch (m.via) {
      'phone' => l10n.waFromPhone,
      'history' => l10n.waFromHistory,
      _ => '',
    };
    final meta = theme.textTheme.labelSmall?.copyWith(color: Colors.black54);
    return Align(
      alignment: out ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
          decoration: BoxDecoration(
            color: out ? _outBubble : Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 1, offset: Offset(0, 1))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (m.text.isEmpty && m.type != 'text')
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.attach_file, size: 16, color: Colors.black54),
                const SizedBox(width: 4),
                Flexible(child: Text(body, style: const TextStyle(color: Colors.black87, fontStyle: FontStyle.italic))),
              ])
            else
              SelectableText(body, style: const TextStyle(color: Colors.black87)),
            const SizedBox(height: 2),
            Row(mainAxisSize: MainAxisSize.min, children: [
              if (note.isNotEmpty) Text('$note · ', style: meta),
              if (m.at != null) Text(DateFormat.Hm(locale).format(m.at!), style: meta),
              if (out) ...[const SizedBox(width: 4), _StatusIcon(status: m.status, error: m.error)],
            ]),
          ]),
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status, required this.error});

  final WaStatus status;
  final String error;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (status) {
      WaStatus.none => (null, Colors.black45),
      WaStatus.accepted => (Icons.schedule, Colors.black45),
      WaStatus.sent => (Icons.done, Colors.black45),
      WaStatus.delivered => (Icons.done_all, Colors.black45),
      WaStatus.read => (Icons.done_all, _readBlue),
      WaStatus.failed => (Icons.error_outline, Colors.red),
    };
    if (icon == null) return const SizedBox.shrink();
    final i = Icon(icon, size: 15, color: color);
    return error.isEmpty ? i : Tooltip(message: error, child: i);
  }
}
