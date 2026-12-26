import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../clients/clients_repository.dart';
import '../clients/person_style.dart';
import '../users/users_repository.dart';
import 'wa_access.dart';
import 'wa_actions.dart';
import 'wa_audio.dart';
import 'wa_bubble.dart';
import 'wa_chat.dart';
import 'wa_client_panel.dart';
import 'wa_doc_drag.dart';
import 'wa_numbers.dart';


/// /whatsapp: chats of the connected WhatsApp numbers (phase 3, 2026-12-20;
/// since 2026-12-24 also the sales team, see wa_access.dart). Chat list left, the conversation right (on
/// narrow screens one at a time); replies go out through `waSend`.
class WhatsappScreen extends ConsumerStatefulWidget {
  const WhatsappScreen({super.key, this.chatId});

  final String? chatId;

  @override
  ConsumerState<WhatsappScreen> createState() => _WhatsappScreenState();
}

class _WhatsappScreenState extends ConsumerState<WhatsappScreen> with WidgetsBindingObserver {
  String? _open;
  String _query = '';

  /// The client panel on the right (wide screens); closed with its ×.
  bool _panel = true;

  /// Which connected number's chats are listed (null = all); kept per browser.
  String? _number;
  static const _numberPref = 'waNumber';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open = widget.chatId;
    SharedPreferences.getInstance().then((p) {
      final v = p.getString(_numberPref);
      if (mounted && v != null && v.isNotEmpty) setState(() => _number = v);
    });
  }

  void _pickNumber(String? id) {
    setState(() {
      _number = id;
      // The open chat belongs to another number: close it.
      final open = (ref.read(waChatsProvider).value ?? const <WaChat>[]).where((c) => c.id == _open).firstOrNull;
      if (id != null && open != null && open.phoneNumberId != id) _open = null;
    });
    SharedPreferences.getInstance().then((p) => id == null ? p.remove(_numberPref) : p.setString(_numberPref, id));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    waStop(); // a voice note doesn't go on playing on another page
    super.dispose();
  }

  void _select(WaChat c) => setState(() => _open = c.id);

  /// Back in front: messages that came meanwhile in the open chat are read now.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  /// The chat a "read" is on its way for.
  String? _marking;

  /// The open chat is read, also when a message arrives while it's on screen
  /// (2026-12-22) — but only while the page is really in front.
  void _readOpen(WaChat? open) {
    if (open == null || open.unread == 0 || _marking == open.id) return;
    if (!readsOnOpen(ref.read(currentUserProvider).value, open.ownerId)) return;
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    _marking = open.id;
    markWaRead(open.id).then((_) {
      _marking = null;
      if (mounted) setState(() {}); // one that came in meanwhile
    }, onError: (_) {
      _marking = null; // tried again with the next message
    });
  }

  Future<void> _markRead(List<WaChat> chats) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await markWaAllRead([for (final c in chats) c.id]);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.waActionFailed('$e'))));
    }
  }

  /// A document dropped on a chat: open the chat, then check and send.
  void _drop(WaDoc doc, WaChat c) {
    setState(() => _open = c.id);
    sendWaDoc(context, doc, c);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chatsV = ref.watch(waChatsProvider);
    final me = ref.watch(currentUserProvider).value;
    final manager = managesWhatsapp(me);
    final clients = ref.watch(allClientsProvider).value ?? const <Client>[];
    final matches = <String, List<Client>>{};
    List<Client> clientsOf(WaChat c) => matches.putIfAbsent(c.id, () => clientsForWaId(c.waId, clients));
    String clientName(WaChat c) => clientsOf(c).firstOrNull?.name ?? '';
    String chatTitle(WaChat c) {
      final n = clientName(c);
      return n.isNotEmpty ? n : (c.profileName.isNotEmpty ? c.profileName : c.phoneText);
    }

    final chats = chatsV.value ?? const <WaChat>[];
    // Number switcher (2026-12-21, user: two numbers connected).
    final numbersV = ref.watch(waNumbersProvider);
    final numbers = numbersV.value ?? const <WaNumber>[];
    final users = ref.watch(usersProvider).value ?? const [];
    String nameOf(String uid) => users.where((u) => u.id == uid).firstOrNull?.name ?? '';
    final number = numbers.any((n) => n.id == _number) ? _number : null;
    final unread = waUnreadByNumber([for (final c in chats) (phoneNumberId: c.phoneNumberId, unread: c.unread)]);
    final labels = {for (final n in numbers) n.id: waNumberLabel(n, nameOf)};
    final shown = filterChats([for (final c in chats) if (number == null || c.phoneNumberId == number) c], _query, clientName);
    final open = chats.where((c) => c.id == _open).firstOrNull;
    // Not while another page or tab covers this one.
    if ((ModalRoute.isCurrentOf(context) ?? true) && TickerMode.valuesOf(context).enabled) _readOpen(open);

    // Beside the page title (2026-12-23, user); phones: over the chat list.
    final switcher = numbers.length < 2
        ? null
        : _NumberSwitcher(numbers: numbers, selected: number, labels: labels, unread: unread, onPick: _pickNumber);
    final onTop = switcher != null && MediaQuery.sizeOf(context).width >= 700;

    return Scaffold(
      appBar: AppBar(
        title: onTop
            ? Row(children: [Text(l10n.waTitle), const SizedBox(width: 16), Expanded(child: switcher)])
            : Text(l10n.waTitle),
        // Connecting numbers, templates and news: managers only.
        actions: !manager ? null : [
        IconButton(
          tooltip: l10n.waNewsTitle,
          icon: const Icon(Icons.campaign_outlined),
          onPressed: () => context.push('/whatsapp/news'),
        ),
        IconButton(
          tooltip: l10n.waTemplatesTitle,
          icon: const Icon(Icons.description_outlined),
          onPressed: () => context.push('/whatsapp/templates'),
        ),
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
            emptyText: !manager && numbersV.hasValue && numbers.isEmpty ? l10n.waNoNumberForYou : l10n.waNoChats,
            canWrite: (c) => writesFromWa(me, c.ownerId),
            switcher: onTop ? null : switcher,
            numberLabel: numbers.length < 2 || number != null ? null : (c) => labels[c.phoneNumberId] ?? '',
            selectedId: _open,
            clientName: clientName,
            onQuery: (q) => setState(() => _query = q),
            onTap: _select,
            onRead: _markRead,
            clientsOf: clientsOf,
            onDrop: _drop,
          );
          // Client panel (2026-12-21): a third pane from 1200 px, else a sheet.
          final openClients = open == null ? const <Client>[] : clientsOf(open);
          final roomy = box.maxWidth >= 1200;
          final showPanel = roomy && _panel && openClients.isNotEmpty;
          final canWrite = open != null && writesFromWa(me, open.ownerId);
          final panelChat = canWrite ? open : null; // documents only where one may write
          final thread = open == null
              ? Center(child: Text(chats.isEmpty ? '' : l10n.waPickChat))
              : WaDocDropZone(
                  key: ValueKey(open.id),
                  clients: canWrite ? openClients : const [],
                  onDrop: (d) => _drop(d, open),
                  child: _Thread(
                  chat: open,
                  canWrite: canWrite,
                  clients: openClients,
                  chatTitle: chatTitle,
                  onBack: wide ? null : () => setState(() => _open = null),
                  panelOpen: showPanel,
                  onPanel: openClients.isEmpty
                      ? null
                      : roomy
                      ? () => setState(() => _panel = !_panel)
                      : () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (sheet) => SizedBox(
                              height: MediaQuery.sizeOf(sheet).height * 0.8,
                              child: WaClientPanel(clients: openClients, chat: panelChat),
                            ),
                          ),
                ));
          if (!wide) return open == null ? list : thread;
          return Row(children: [
            SizedBox(width: 360, child: list),
            const VerticalDivider(width: 1),
            Expanded(child: thread),
            if (showPanel) ...[
              const VerticalDivider(width: 1),
              SizedBox(
                width: 360,
                child: WaClientPanel(
                  key: ValueKey('panel${open!.id}'),
                  clients: openClients,
                  chat: panelChat,
                  onClose: () => setState(() => _panel = false),
                ),
              ),
            ],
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
    required this.emptyText,
    required this.canWrite,
    required this.selectedId,
    required this.clientName,
    required this.onQuery,
    required this.onTap,
    required this.onRead,
    required this.clientsOf,
    required this.onDrop,
    this.switcher,
    this.numberLabel,
  });

  /// Choice of number above the search (two or more numbers connected).
  final Widget? switcher;

  /// "All numbers": which number each chat is on.
  final String Function(WaChat)? numberLabel;
  final List<WaChat> chats;
  final bool empty;
  final String emptyText;

  /// Chats the person answers (a KAM only reads their team's).
  final bool Function(WaChat) canWrite;
  final String? selectedId;
  final String Function(WaChat) clientName;
  final ValueChanged<String> onQuery;
  final ValueChanged<WaChat> onTap;

  /// Clears the unread badges of these chats.
  final ValueChanged<List<WaChat>> onRead;
  final List<Client> Function(WaChat) clientsOf;
  final void Function(WaDoc, WaChat) onDrop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final unread = [for (final c in chats) if (c.unread > 0 && canWrite(c)) c];
    if (empty) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(emptyText, textAlign: TextAlign.center)),
      );
    }
    return Column(children: [
      if (switcher != null) Padding(padding: const EdgeInsets.fromLTRB(8, 8, 8, 0), child: switcher),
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
      if (unread.isNotEmpty)
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => onRead(unread),
            icon: const Icon(Icons.done_all, size: 18),
            label: Text(l10n.waMarkAllRead(unread.length)),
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
            final via = numberLabel?.call(c) ?? '';
            final matched = clientsOf(c).firstOrNull;
            final person = matched == null ? '' : waPersonOf(c.waId, matched);
            final sub = [
              if (person.isNotEmpty) person else if (client.isNotEmpty && c.profileName.isNotEmpty) c.profileName,
              c.phoneText,
              if (via.isNotEmpty) '→ $via',
            ].join(' · ');
            return WaDocDropZone(clients: canWrite(c) ? clientsOf(c) : const [], onDrop: (d) => onDrop(d, c), child: ListTile(
              selected: c.id == selectedId,
              selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
              leading: WaAvatar(chat: c, title: title),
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
                  if (c.unread > 0 && !canWrite(c))
                    Badge(label: Text('${c.unread}'), backgroundColor: const Color(0xFF25D366))
                  else if (c.unread > 0)
                    Tooltip(
                      message: l10n.waMarkRead,
                      child: InkWell(
                        onTap: () => onRead([c]),
                        child: Badge(label: Text('${c.unread}'), backgroundColor: const Color(0xFF25D366)),
                      ),
                    ),
                ],
              ),
              onTap: () => onTap(c),
            ));
          },
        ),
      ),
    ]);
  }
}

/// Number switcher: "All" + one chip per connected number with its unread count.
class _NumberSwitcher extends StatelessWidget {
  const _NumberSwitcher({
    required this.numbers,
    required this.selected,
    required this.labels,
    required this.unread,
    required this.onPick,
  });

  final List<WaNumber> numbers;
  final String? selected;
  final Map<String, String> labels;
  final Map<String, int> unread;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = unread.values.fold(0, (a, b) => a + b);
    Widget chip(String? id, String label, int n, {String? tooltip}) {
      final c = ChoiceChip(
        selected: selected == id,
        onSelected: (_) => onPick(id),
        label: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label),
          if (n > 0) ...[
            const SizedBox(width: 6),
            Badge(label: Text('$n'), backgroundColor: const Color(0xFF25D366)),
          ],
        ]),
      );
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 6),
        child: tooltip == null ? c : Tooltip(message: tooltip, child: c),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        chip(null, l10n.waAllNumbers, total),
        for (final n in numbers) chip(n.id, labels[n.id] ?? n.id, unread[n.id] ?? 0, tooltip: waNumberPhone(n)),
      ]),
    );
  }
}

class _Thread extends ConsumerStatefulWidget {
  const _Thread({
    required this.chat,
    required this.clients,
    required this.chatTitle,
    this.canWrite = true,
    this.onBack,
    this.onPanel,
    this.panelOpen = false,
  });

  final WaChat chat;
  final List<Client> clients;
  final String Function(WaChat) chatTitle;

  /// False: a KAM reading a team member's chat.
  final bool canWrite;
  final VoidCallback? onBack;

  /// Shows / hides the client panel (null = not a client's number).
  final VoidCallback? onPanel;
  final bool panelOpen;

  @override
  ConsumerState<_Thread> createState() => _ThreadState();
}

class _ThreadState extends ConsumerState<_Thread> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;

  /// The message being replied to (bar above the box; Esc / × drops it).
  WaMessage? _replyTo;

  /// Bubbles by message id, to jump to a quoted message; [_flash] = the one
  /// lit up for a moment after the jump.
  final _keys = <String, GlobalKey>{};
  String? _flash;

  void _reply(WaMessage m) {
    setState(() => _replyTo = m);
    _focus.requestFocus();
  }

  void _jumpTo(WaMessage m) {
    final ctx = _keys[m.id]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx, alignment: 0.5, duration: const Duration(milliseconds: 300));
    setState(() => _flash = m.id);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted && _flash == m.id) setState(() => _flash = null);
    });
  }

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
      await sendWaText(widget.chat.id, text, replyTo: _replyTo?.id);
      _text.clear();
      if (mounted) setState(() => _replyTo = null);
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
    final users = ref.watch(usersProvider).value ?? const [];
    String nameOf(String uid) => users.where((u) => u.id == uid).firstOrNull?.name ?? l10n.waSomeone;
    final customer = widget.chatTitle(chat);
    // Which of our numbers this chat is on (several connected, 2026-12-21).
    final numbers = ref.watch(waNumbersProvider).value ?? const <WaNumber>[];
    final ourNumber = numbers.length < 2 ? null : numbers.where((n) => n.id == chat.phoneNumberId).firstOrNull;
    final byWamid = {for (final m in messages) if (m.wamid.isNotEmpty) m.wamid: m};
    final me = ref.watch(currentUserProvider).value;
    final actions = WaMessageActions(
      chat: chat,
      onReply: _reply,
      chatTitle: widget.chatTitle,
      canReply: widget.canWrite,
      canDelete: managesWhatsapp(me),
    );

    final header = Material(
      color: theme.colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(children: [
          if (widget.onBack != null) IconButton(icon: const BackButtonIcon(), onPressed: widget.onBack),
          WaAvatar(chat: chat, title: widget.chatTitle(chat)),
          const SizedBox(width: 10),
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
                  if (client != null && waPersonOf(chat.waId, client).isNotEmpty)
                    waPersonOf(chat.waId, client)
                  else if (chat.profileName.isNotEmpty && client != null)
                    chat.profileName,
                  chat.phoneText,
                  if (widget.clients.length > 1)
                    l10n.waSeveralClients(widget.clients.length)
                  // A sales executive only reads their own clients: can't tell.
                  else if (client == null && (me?.can.isSupervisor ?? false))
                    l10n.waNotAClient,
                  if (ourNumber != null) l10n.waOnNumber(waNumberLabel(ourNumber, nameOf), waNumberPhone(ourNumber)),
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
          if (widget.onPanel != null)
            IconButton(
              tooltip: l10n.waPanelTitle,
              isSelected: widget.panelOpen,
              icon: const Icon(Icons.view_sidebar_outlined),
              selectedIcon: const Icon(Icons.view_sidebar),
              onPressed: widget.onPanel,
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
      final quoted = m.replyTo.isEmpty ? null : byWamid[m.replyTo];
      items.add(AnimatedContainer(
        key: _keys.putIfAbsent(m.id, GlobalKey.new),
        duration: const Duration(milliseconds: 300),
        color: _flash == m.id ? const Color(0x3325D366) : Colors.transparent,
        child: WaBubble(
          message: m,
          locale: locale,
          actions: actions,
          customer: customer,
          quoted: quoted,
          nameOf: nameOf,
          onQuoteTap: quoted == null ? null : () => _jumpTo(quoted),
        ),
      ));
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
      if (!widget.canWrite)
        Container(
          width: double.infinity,
          color: theme.colorScheme.surfaceContainerHigh,
          padding: const EdgeInsets.all(12),
          child: Text(l10n.waViewOnly(nameOf(chat.ownerId ?? ''))),
        )
      else if (!open)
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
        if (_replyTo != null)
          _ReplyBar(
            message: _replyTo!,
            sender: waSenderOf(l10n, _replyTo!, customer),
            onClose: () => setState(() => _replyTo = null),
          ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Focus(
                // Enter sends, Shift+Enter starts a new line.
                onKeyEvent: (_, e) {
                  if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape && _replyTo != null) {
                    setState(() => _replyTo = null);
                    return KeyEventResult.handled;
                  }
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

/// Above the message box while replying, like WhatsApp: who and what is
/// being answered, × to stop.
class _ReplyBar extends StatelessWidget {
  const _ReplyBar({required this.message, required this.sender, required this.onClose});

  final WaMessage message;
  final String sender;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = message.outgoing ? const Color(0xFF53BDEB) : const Color(0xFF06CF9C);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: BorderDirectional(start: BorderSide(color: color, width: 4)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 4, 6),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.waReplyingTo(sender), style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            Text(waPreviewText(l10n, message), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
          ]),
        ),
        IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip, icon: const Icon(Icons.close), onPressed: onClose),
      ]),
    );
  }
}

/// A chat's picture: the customer's initials on a colour of their own.
/// WhatsApp's Cloud API gives businesses no profile photos of customers.
class WaAvatar extends StatelessWidget {
  const WaAvatar({super.key, required this.chat, required this.title});

  final WaChat chat;
  final String title;

  @override
  Widget build(BuildContext context) {
    final hasName = title != chat.phoneText;
    return CircleAvatar(
      backgroundColor: waAvatarColor(chat.waId),
      foregroundColor: Colors.white,
      child: hasName
          ? Text(initialsOf(title), style: const TextStyle(fontWeight: FontWeight.w600))
          : const Icon(Icons.person),
    );
  }
}
