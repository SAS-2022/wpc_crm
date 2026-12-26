import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import 'wa_actions.dart';
import 'wa_audio.dart';
import 'wa_chat.dart';
import 'wa_links.dart';
import 'wa_media_viewer.dart';

const waOutBubble = Color(0xFFD9FDD3);
const _readBlue = Color(0xFF53BDEB);
const _quoteIn = Color(0xFF06CF9C);
const _quoteOut = Color(0xFF53BDEB);

/// Who a message is from, for quotes and the viewer: "You" for ours, else the
/// customer's name.
String waSenderOf(AppLocalizations l10n, WaMessage m, String customer) => m.outgoing ? l10n.waYou : customer;

/// One chat bubble (2026-12-21): hover (or right-click / long-press) opens the
/// menu Reply · Forward · Copy · Download · Delete; a reply shows the message
/// it quotes; deleted messages leave "Deleted by …".
class WaBubble extends StatefulWidget {
  const WaBubble({
    super.key,
    required this.message,
    required this.locale,
    required this.actions,
    required this.customer,
    required this.quoted,
    required this.nameOf,
    this.onQuoteTap,
  });

  final WaMessage message;
  final String locale;
  final WaMessageActions actions;

  /// The customer's name (incoming senders).
  final String customer;

  /// The message this one replies to, when it's loaded; null = not found.
  final WaMessage? quoted;
  final String Function(String uid) nameOf;
  final VoidCallback? onQuoteTap;

  @override
  State<WaBubble> createState() => _WaBubbleState();
}

class _WaBubbleState extends State<WaBubble> {
  bool _hover = false;
  final _menuKey = GlobalKey();

  Future<void> _menu([Offset? at]) async {
    final l10n = AppLocalizations.of(context);
    final m = widget.message;
    if (m.deleted) return;
    final box = (_menuKey.currentContext ?? context).findRenderObject() as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final p = at ?? box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay);
    PopupMenuItem<String> item(String v, IconData i, String t) => PopupMenuItem(
      value: v,
      child: ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(i), title: Text(t)),
    );
    final items = [
      if (widget.actions.canReply) item('reply', Icons.reply, l10n.waReply),
      if (m.forwardable) item('forward', Icons.forward, l10n.waForward),
      if (m.text.isNotEmpty) item('copy', Icons.copy, l10n.waCopy),
      if (m.mediaPath.isNotEmpty) item('download', Icons.download, l10n.waDownload),
      if (widget.actions.canDelete) item('delete', Icons.delete_outline, l10n.waDelete),
    ];
    if (items.isEmpty) return; // showMenu needs at least one
    final pick = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(p.dx, p.dy, overlay.size.width - p.dx, overlay.size.height - p.dy),
      items: items,
    );
    if (!mounted) return;
    switch (pick) {
      case 'reply':
        widget.actions.onReply(m);
      case 'forward':
        await showWaForwardDialog(context, widget.actions, m);
      case 'copy':
        copyWaText(context, m);
      case 'download':
        await runWaDownload(context, m);
      case 'delete':
        await confirmWaDelete(context, widget.actions.chat, m);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final m = widget.message;
    final out = m.outgoing;
    final meta = theme.textTheme.labelSmall?.copyWith(color: Colors.black54);
    final note = switch (m.via) {
      'phone' => l10n.waFromPhone,
      'history' => l10n.waFromHistory,
      _ => '',
    };

    final Widget content;
    if (m.deleted) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.block, size: 16, color: Colors.black45),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              waDeletedLine(l10n, m, widget.nameOf(m.deletedBy), widget.locale),
              style: const TextStyle(color: Colors.black54, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      );
    } else {
      final body = m.text.isNotEmpty
          ? m.text
          : m.type == 'text'
          ? ''
          : l10n.waAttachment(m.fileName.isNotEmpty ? m.fileName : m.type);
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (m.forwarded)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.forward, size: 14, color: Colors.black45),
                  const SizedBox(width: 3),
                  Text(l10n.waForwarded, style: meta?.copyWith(fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          if (m.replyTo.isNotEmpty)
            _Quote(
              quoted: widget.quoted,
              sender: widget.quoted == null ? '' : waSenderOf(l10n, widget.quoted!, widget.customer),
              onTap: widget.onQuoteTap,
            ),
          if (m.hasMedia) ...[
            _MediaPart(message: m, actions: widget.actions, sender: waSenderOf(l10n, m, widget.customer)),
            if (m.text.isNotEmpty) ...[
              const SizedBox(height: 4),
              WaLinkText(m.text, style: const TextStyle(color: Colors.black87)),
            ],
          ] else if (m.isLocation)
            _LocationPart(message: m)
          else if (m.text.isEmpty && m.type != 'text')
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.attach_file, size: 16, color: Colors.black54),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    body,
                    style: const TextStyle(color: Colors.black87, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            )
          else
            WaLinkText(body, style: const TextStyle(color: Colors.black87)),
        ],
      );
    }

    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
      decoration: BoxDecoration(
        color: out ? waOutBubble : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 1, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          content,
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (out && m.via == 'crm' && m.byId.isNotEmpty) Text('${widget.nameOf(m.byId)} · ', style: meta),
              if (note.isNotEmpty) Text('$note · ', style: meta),
          if (m.templateName.isNotEmpty) Text('${l10n.waTemplateLabel} · ', style: meta),
              if (m.at != null) Text(DateFormat.Hm(widget.locale).format(m.at!), style: meta),
              if (out) ...[const SizedBox(width: 4), _StatusIcon(status: m.status, error: m.error)],
            ],
          ),
        ],
      ),
    );

    // WhatsApp Web's round forward button beside the bubble: always next to
    // files (photo, video, voice, document), on hover next to text.
    final showForward = m.forwardable && (m.hasMedia || _hover);
    final forward = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Visibility(
        visible: showForward,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: Material(
          color: Colors.black.withValues(alpha: 0.08),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: l10n.waForward,
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            color: Colors.black54,
            icon: const Icon(Icons.shortcut),
            onPressed: () => showWaForwardDialog(context, widget.actions, m),
          ),
        ),
      ),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Row(
        mainAxisAlignment: out ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (out && m.forwardable) forward,
          Flexible(child: _bubbleWithMenu(bubble, out, m)),
          if (!out && m.forwardable) forward,
        ],
      ),
    );
  }

  Widget _bubbleWithMenu(Widget bubble, bool out, WaMessage m) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: GestureDetector(
        onSecondaryTapUp: (d) => _menu(d.globalPosition),
        onLongPress: _menu,
        child: Stack(
          children: [
            bubble,
            // WhatsApp Web's chevron, top corner, on hover.
            if (_hover && !m.deleted)
              PositionedDirectional(
                top: 5,
                end: 2,
                child: Material(
                  key: _menuKey,
                  color: (out ? waOutBubble : Colors.white).withValues(alpha: 0.9),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _menu,
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(Icons.keyboard_arrow_down, size: 20, color: Colors.black54),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The quoted message on top of a reply (coloured bar, sender, preview).
class _Quote extends StatelessWidget {
  const _Quote({required this.quoted, required this.sender, this.onTap});

  final WaMessage? quoted;
  final String sender;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = quoted;
    final color = q == null ? Colors.grey : (q.outgoing ? _quoteOut : _quoteIn);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: q == null ? null : onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(6),
            border: BorderDirectional(start: BorderSide(color: color, width: 4)),
          ),
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          child: q == null
              ? Text(
                  l10n.waQuoteMissing,
                  style: const TextStyle(color: Colors.black54, fontStyle: FontStyle.italic, fontSize: 13),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      sender,
                      style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    Text(
                      waPreviewText(l10n, q),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Short text for a quote / the reply bar ("🎤 Voice message 0:07").
String waPreviewText(AppLocalizations l10n, WaMessage m) {
  if (m.deleted) return l10n.waDeletedShort;
  final kind = switch (m.type) {
    'image' => '📷 ${l10n.waTypeImage}',
    'video' => '🎥 ${l10n.waTypeVideo}',
    'audio' =>
      '🎤 ${m.voice ? l10n.waVoiceMessage : l10n.waTypeAudio}${m.length == null ? '' : ' ${waClock(m.length!)}'}',
    'sticker' => l10n.waTypeSticker,
    'document' => '📄 ${m.fileName.isNotEmpty ? m.fileName : l10n.waTypeDocument}',
    _ => '',
  };
  if (m.text.isNotEmpty) return kind.isEmpty || m.type == 'text' ? m.text : '$kind · ${m.text}';
  return kind.isEmpty ? m.type : kind;
}

/// A message's photo / voice note / video / document (saved by waMediaFetch).
class _MediaPart extends ConsumerWidget {
  const _MediaPart({required this.message, required this.actions, required this.sender});

  final WaMessage message;
  final WaMessageActions actions;
  final String sender;

  String _typeLabel(AppLocalizations l10n, WaMessage m) => switch (m.type) {
    'image' => l10n.waTypeImage,
    'video' => l10n.waTypeVideo,
    'audio' => m.voice ? l10n.waVoiceMessage : l10n.waTypeAudio,
    'sticker' => l10n.waTypeSticker,
    _ => m.fileName.isNotEmpty ? m.fileName : l10n.waTypeDocument,
  };

  IconData get _icon => switch (message.type) {
    'image' => Icons.photo_outlined,
    'video' => Icons.videocam_outlined,
    'audio' => Icons.mic_none,
    'sticker' => Icons.emoji_emotions_outlined,
    _ => Icons.description_outlined,
  };

  Widget _line(IconData icon, String text, {Color color = Colors.black54, Widget? lead}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      lead ?? Icon(icon, size: 16, color: color),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          style: TextStyle(color: color, fontStyle: FontStyle.italic),
        ),
      ),
    ],
  );

  static const _spinner = SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final m = message;
    final label = _typeLabel(l10n, m);
    switch (m.mediaState(DateTime.now())) {
      case WaMediaState.none:
        return const SizedBox.shrink();
      case WaMediaState.saving:
        return _line(_icon, l10n.waMediaSaving(label), lead: _spinner);
      case WaMediaState.notKept:
        return _line(_icon, l10n.waMediaNotKept(label));
      case WaMediaState.tooBig:
        return _line(Icons.error_outline, l10n.waMediaTooBig(label), color: Colors.red.shade700);
      case WaMediaState.failed:
        return Tooltip(
          message: m.mediaError,
          child: _line(Icons.error_outline, l10n.waMediaFailed(label), color: Colors.red.shade700),
        );
      case WaMediaState.saved:
        break;
    }
    void view() => showWaMediaViewer(context, actions: actions, message: m, sender: sender);

    if (m.type == 'video') return _VideoThumb(message: m, onTap: view);
    final path = m.type == 'audio' ? m.playPath : m.mediaPath;
    final url = ref.watch(waMediaUrlProvider(path));
    return url.when(
      loading: () => _line(_icon, label, lead: _spinner),
      error: (e, _) => Tooltip(
        message: '$e',
        child: _line(Icons.error_outline, l10n.waMediaFailed(label), color: Colors.red.shade700),
      ),
      data: (u) {
        void open() => launchUrl(Uri.parse(u), webOnlyWindowName: '_blank');
        if (m.type == 'image' || m.type == 'sticker') {
          final size = m.type == 'sticker' ? 140.0 : 260.0;
          return InkWell(
            onTap: view,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: size, maxHeight: size),
                child: Image.network(
                  u,
                  fit: BoxFit.contain,
                  loadingBuilder: (_, child, p) => p == null
                      ? child
                      : SizedBox(
                          width: size,
                          height: size * 0.6,
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                  errorBuilder: (_, _, _) => _line(Icons.broken_image_outlined, label),
                ),
              ),
            ),
          );
        }
        if (m.type == 'audio') return _VoicePlayer(message: m, url: u, onOpen: open);
        return OutlinedButton.icon(
          onPressed: () => runWaDownload(context, m),
          icon: Icon(_icon, size: 18),
          label: Text(label, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}

/// A video in the chat: its still (made by the server) with a play button and
/// the length; tap = the viewer. Videos saved before the stills existed show a
/// dark box.
class _VideoThumb extends ConsumerWidget {
  const _VideoThumb({required this.message, required this.onTap});

  final WaMessage message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = message;
    final thumb = m.thumbPath.isEmpty ? null : ref.watch(waMediaUrlProvider(m.thumbPath)).value;
    final len = m.length;
    return InkWell(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 260,
          height: 180,
          color: const Color(0xFF1F2C34),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (thumb != null)
                Image.network(thumb, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
              Center(
                child: Container(
                  decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
                ),
              ),
              PositionedDirectional(
                start: 8,
                bottom: 6,
                child: Row(
                  children: [
                    const Icon(Icons.videocam, color: Colors.white, size: 16),
                    if (len != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        waClock(len),
                        style: const TextStyle(color: Colors.white, fontSize: 12, shadows: [Shadow(blurRadius: 3)]),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// WhatsApp-like voice note: play / pause and the bar on one line (the bar
/// moves while it plays; drag or tap to jump), under it the length (the time
/// played while playing) and the speed (1× / 1.5× / 2×). One plays at a time
/// (web; phones open the file).
class _VoicePlayer extends StatelessWidget {
  const _VoicePlayer({required this.message, required this.url, required this.onOpen});

  final WaMessage message;
  final String url;
  final VoidCallback onOpen;

  static const _playSize = 40.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = message;
    final accent = m.outgoing ? const Color(0xFF1DA851) : const Color(0xFF34B7F1);
    return ValueListenableBuilder<WaAudioState?>(
      valueListenable: waAudio,
      builder: (context, st, _) {
        final mine = st != null && st.key == m.id ? st : null;
        final playing = mine?.playing ?? false;
        final total = mine?.duration ?? m.length;
        final started = mine != null && (playing || mine.position > Duration.zero);
        final clock = started ? mine.position : total;
        return SizedBox(
          width: 300,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: accent.withValues(alpha: 0.18),
                child: Icon(m.voice ? Icons.mic : Icons.audiotrack, color: accent, size: 24),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Play button and bar on one line, centred on each other.
                    SizedBox(
                      height: _playSize,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: _playSize,
                            height: _playSize,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              tooltip: playing ? l10n.waPause : l10n.waPlay,
                              iconSize: 32,
                              color: Colors.black54,
                              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                              onPressed: () async {
                                if (!waInlineAudio) return onOpen();
                                if (playing) return waPause();
                                try {
                                  await waPlay(m.id, url);
                                } catch (_) {
                                  onOpen();
                                }
                              },
                            ),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                                activeTrackColor: accent,
                                thumbColor: accent,
                                inactiveTrackColor: Colors.black12,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              child: Slider(
                                value: mine?.fraction(m.length) ?? 0,
                                onChanged: !waInlineAudio
                                    ? null
                                    : (v) {
                                        if (mine != null) {
                                          waSeek(v);
                                        } else {
                                          waPlay(m.id, url, at: v);
                                        }
                                      },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: _playSize + 8),
                      child: Row(
                        children: [
                          Text(
                            clock == null ? '–:––' : waClock(clock),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const Spacer(),
                          if (mine != null)
                            InkWell(
                              onTap: () => waSetSpeed(nextWaSpeed(mine.speed)),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.black12,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${mine.speed == mine.speed.roundToDouble() ? mine.speed.toInt() : mine.speed}×',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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


/// A location the customer shared (2026-12-21): name / address and the
/// point; tap opens the maps app (web: Google Maps in a new tab).
class _LocationPart extends StatelessWidget {
  const _LocationPart({required this.message});

  final WaMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = message;
    final title = m.placeName.isNotEmpty ? m.placeName : l10n.waLocation;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => openWaLink(waMapsUri(m.lat!, m.lng!)),
      child: Container(
        constraints: const BoxConstraints(minWidth: 220, maxWidth: 300),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(8)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.location_on, color: Color(0xFFD32F2F), size: 28),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
                  if (m.placeAddress.isNotEmpty)
                    Text(m.placeAddress, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(l10n.waOpenInMaps,
                      style: const TextStyle(color: Color(0xFF027EB5), fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
