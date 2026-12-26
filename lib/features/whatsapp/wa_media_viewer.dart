import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import 'wa_actions.dart';
import 'wa_chat.dart';
import 'wa_video.dart';

/// Photos and videos open over the page, like WhatsApp Web (2026-12-21):
/// top bar = close, who sent it + when, Reply · Forward · Download · Delete;
/// photos zoom (pinch / wheel / drag), videos play with the browser's controls.
Future<void> showWaMediaViewer(
  BuildContext context, {
  required WaMessageActions actions,
  required WaMessage message,
  required String sender,
}) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black,
      pageBuilder: (_, _, _) => _Viewer(actions: actions, message: message, sender: sender),
    );

class _Viewer extends ConsumerStatefulWidget {
  const _Viewer({required this.actions, required this.message, required this.sender});

  final WaMessageActions actions;
  final WaMessage message;
  final String sender;

  @override
  ConsumerState<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends ConsumerState<_Viewer> {
  final zoom = WaZoomController();

  @override
  void dispose() {
    zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actions = widget.actions;
    final message = widget.message;
    final sender = widget.sender;
    final l10n = AppLocalizations.of(context);
    final m = message;
    final locale = Localizations.localeOf(context).toString();
    final url = ref.watch(waMediaUrlProvider(m.mediaPath));
    const white = Colors.white;
    void close() => Navigator.of(context).pop();

    final bar = Material(
      color: const Color(0xFF202C33),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(children: [
            IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip, color: white, icon: const Icon(Icons.close), onPressed: close),
            const SizedBox(width: 4),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(sender, style: const TextStyle(color: white, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (m.at != null)
                  Text(DateFormat('dd/MM/yyyy HH:mm', locale).format(m.at!), style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
            if (m.type != 'video') ...[
              IconButton(tooltip: l10n.waZoomOut, color: white, icon: const Icon(Icons.zoom_out), onPressed: () => zoom.step(1 / 1.5)),
              IconButton(tooltip: l10n.waZoomIn, color: white, icon: const Icon(Icons.zoom_in), onPressed: () => zoom.step(1.5)),
              const SizedBox(width: 8),
            ],
            if (actions.canReply) IconButton(
              tooltip: l10n.waReply,
              color: white,
              icon: const Icon(Icons.reply),
              onPressed: () {
                close();
                actions.onReply(m);
              },
            ),
            if (m.forwardable)
              IconButton(
                tooltip: l10n.waForward,
                color: white,
                icon: const Icon(Icons.forward),
                onPressed: () => showWaForwardDialog(context, actions, m),
              ),
            IconButton(
              tooltip: l10n.waDownload,
              color: white,
              icon: const Icon(Icons.download),
              onPressed: () => runWaDownload(context, m),
            ),
            if (actions.canDelete) IconButton(
              tooltip: l10n.waDelete,
              color: white,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                if (await confirmWaDelete(context, actions.chat, m) && context.mounted) close();
              },
            ),
          ]),
        ),
      ),
    );

    final body = url.when(
      loading: () => const Center(child: CircularProgressIndicator(color: white)),
      error: (e, _) => Center(child: Text(l10n.waActionFailed('$e'), style: const TextStyle(color: white))),
      data: (u) => m.type == 'video'
          ? Padding(padding: const EdgeInsets.all(16), child: waVideoView(u))
          : WaZoomImage(url: u, controller: zoom),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): close,
        const SingleActivator(LogicalKeyboardKey.equal): () => zoom.step(1.5),
        const SingleActivator(LogicalKeyboardKey.add): () => zoom.step(1.5),
        const SingleActivator(LogicalKeyboardKey.minus): () => zoom.step(1 / 1.5),
        const SingleActivator(LogicalKeyboardKey.digit0): zoom.reset,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: const Color(0xFF0B141A),
          body: Column(children: [
            bar,
            Expanded(child: body),
            if (m.text.isNotEmpty)
              Container(
                width: double.infinity,
                color: const Color(0xFF202C33),
                padding: const EdgeInsets.all(12),
                child: SelectableText(m.text, textAlign: TextAlign.center, style: const TextStyle(color: white)),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Zoom state of the photo viewer: scale + offset as a matrix, changed by
/// the wheel / trackpad, double-click, + / − buttons and keys, pinch and drag.
class WaZoomController extends ValueNotifier<Matrix4> {
  WaZoomController() : super(Matrix4.identity());

  static const maxScale = 8.0;

  /// Viewport size, set by [WaZoomImage]: zoom buttons zoom on its centre and
  /// the photo is kept from sliding out of view.
  Size viewport = Size.zero;

  double get scale => value.getMaxScaleOnAxis();

  void _set(double s, double tx, double ty) {
    // Keep the scaled photo covering the viewport (no empty edges).
    final w = viewport.width, h = viewport.height;
    value = Matrix4.identity()
      ..translateByDouble(tx.clamp(w - w * s, 0.0), ty.clamp(h - h * s, 0.0), 0, 1)
      ..scaleByDouble(s, s, 1, 1);
  }

  Offset get _offset => Offset(value.storage[12], value.storage[13]);

  /// Multiplies the scale by [factor] keeping [focal] (viewport point) still.
  void zoomAt(Offset focal, double factor) {
    final s0 = scale;
    final s = (s0 * factor).clamp(1.0, maxScale);
    if (s <= 1.0001) return reset();
    final f = s / s0;
    final o = _offset;
    _set(s, focal.dx - (focal.dx - o.dx) * f, focal.dy - (focal.dy - o.dy) * f);
  }

  void panBy(Offset delta) {
    if (scale <= 1.0001) return;
    final o = _offset + delta;
    _set(scale, o.dx, o.dy);
  }

  void step(double factor) => zoomAt(viewport.center(Offset.zero), factor);

  void reset() => value = Matrix4.identity();
}

/// The photo: the mouse wheel and a trackpad (two-finger scroll or pinch) zoom
/// where the pointer is, double-click zooms in there / back out, drag moves it
/// once zoomed, pinch on touch screens. Own handling instead of
/// InteractiveViewer, which takes a Mac trackpad's scroll as panning (nothing
/// zoomed, 2026-12-21).
class WaZoomImage extends StatefulWidget {
  const WaZoomImage({super.key, required this.url, required this.controller});

  final String url;
  final WaZoomController controller;

  @override
  State<WaZoomImage> createState() => _WaZoomImageState();
}

class _WaZoomImageState extends State<WaZoomImage> {
  Offset _tapAt = Offset.zero;
  double _startScale = 1;
  Offset _lastFocal = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final z = widget.controller;
    return LayoutBuilder(builder: (context, box) {
      z.viewport = box.biggest;
      return Listener(
        onPointerSignal: (e) {
          if (e is PointerScrollEvent && e.scrollDelta.dy != 0) {
            GestureBinding.instance.pointerSignalResolver.register(e, (ev) {
              final s = ev as PointerScrollEvent;
              z.zoomAt(s.localPosition, math.exp(-s.scrollDelta.dy / 300));
            });
          } else if (e is PointerScaleEvent) {
            GestureBinding.instance.pointerSignalResolver.register(e, (ev) {
              z.zoomAt(ev.localPosition, (ev as PointerScaleEvent).scale);
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTapDown: (d) => _tapAt = d.localPosition,
          onDoubleTap: () => z.scale > 1.05 ? z.reset() : z.zoomAt(_tapAt, 2.5),
          onScaleStart: (d) {
            _startScale = z.scale;
            _lastFocal = d.localFocalPoint;
          },
          onScaleUpdate: (d) {
            if (d.pointerCount > 1) z.zoomAt(d.localFocalPoint, _startScale * d.scale / z.scale);
            z.panBy(d.localFocalPoint - _lastFocal);
            _lastFocal = d.localFocalPoint;
          },
          child: ClipRect(
            child: ValueListenableBuilder<Matrix4>(
              valueListenable: z,
              builder: (_, m, child) => Transform(transform: m, child: child),
              child: SizedBox.fromSize(
                size: box.biggest,
                child: Image.network(
                  widget.url,
                  fit: BoxFit.contain,
                  loadingBuilder: (_, child, p) =>
                      p == null ? child : const Center(child: CircularProgressIndicator(color: Colors.white)),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
