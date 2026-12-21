import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Links in WhatsApp messages (2026-12-21, user: links couldn't be clicked).
/// Map links open the phone's maps app (web: Google Maps in a new tab);
/// any other link opens in a new tab on the web, in the in-app browser on
/// phones.

/// One piece of a message: plain text, or a link with the address to open.
typedef WaTextPart = ({String text, Uri? url});

final _linkRe = RegExp(r'''(?:https?://|www\.)[^\s<>"']+''', caseSensitive: false);

/// Characters that end a sentence rather than the link ("see https://x.com.").
const _trailing = '.,;:!?)]}\'"،؛…';

/// Splits [text] into plain text and links.
List<WaTextPart> waLinkParts(String text) {
  final out = <WaTextPart>[];
  var at = 0;
  for (final m in _linkRe.allMatches(text)) {
    var raw = m.group(0)!;
    // Leave closing punctuation outside, but keep a ")" that closes a "(" in the link.
    while (raw.isNotEmpty && _trailing.contains(raw[raw.length - 1])) {
      final last = raw[raw.length - 1];
      if (last == ')' && '('.allMatches(raw).length >= ')'.allMatches(raw).length) break;
      raw = raw.substring(0, raw.length - 1);
    }
    if (raw.length < 5) continue;
    final uri = Uri.tryParse(raw.toLowerCase().startsWith('www.') ? 'https://$raw' : raw);
    if (uri == null || uri.host.isEmpty) continue;
    if (m.start > at) out.add((text: text.substring(at, m.start), url: null));
    out.add((text: raw, url: uri));
    at = m.start + raw.length;
  }
  if (at < text.length) out.add((text: text.substring(at), url: null));
  return out;
}

/// Google Maps, Apple Maps, Waze and their short links.
bool isMapLink(Uri u) {
  final host = u.host.toLowerCase();
  final path = u.path.toLowerCase();
  if (u.scheme == 'geo') return true;
  if (host == 'maps.app.goo.gl' || host.startsWith('maps.google.')) return true;
  if (host == 'goo.gl' && path.startsWith('/maps')) return true;
  if (RegExp(r'(^|\.)google\.[a-z.]+$').hasMatch(host) && path.startsWith('/maps')) return true;
  if (host == 'maps.apple.com' || host == 'waze.com' || host.endsWith('.waze.com')) return true;
  return false;
}

/// Google Maps at a point (shared WhatsApp locations).
Uri waMapsUri(double lat, double lng) =>
    Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');

/// Opens [u]: maps outside the app, other pages in a new tab / in-app browser.
Future<void> openWaLink(Uri u) async {
  final map = isMapLink(u);
  final mode = kIsWeb
      ? LaunchMode.platformDefault
      : map
      ? LaunchMode.externalApplication
      : LaunchMode.inAppBrowserView;
  final ok = await launchUrl(u, mode: mode, webOnlyWindowName: '_blank');
  if (!ok && !kIsWeb && !map) await launchUrl(u, mode: LaunchMode.externalApplication);
}

/// Message text with clickable links.
class WaLinkText extends StatefulWidget {
  const WaLinkText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<WaLinkText> createState() => _WaLinkTextState();
}

class _WaLinkTextState extends State<WaLinkText> {
  final _taps = <TapGestureRecognizer>[];

  void _clear() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = waLinkParts(widget.text);
    if (parts.every((p) => p.url == null)) return Text(widget.text, style: widget.style);
    _clear();
    final link = (widget.style ?? const TextStyle()).copyWith(
      color: const Color(0xFF027EB5),
      decoration: TextDecoration.underline,
      decorationColor: const Color(0xFF027EB5),
    );
    return Text.rich(TextSpan(style: widget.style, children: [
      for (final p in parts)
        if (p.url case final url?)
          TextSpan(
            text: p.text,
            style: link,
            mouseCursor: SystemMouseCursors.click,
            recognizer: (TapGestureRecognizer()..onTap = () => openWaLink(url)).also(_taps.add),
          )
        else
          TextSpan(text: p.text),
    ]));
  }
}

extension<T> on T {
  T also(void Function(T) f) {
    f(this);
    return this;
  }
}
