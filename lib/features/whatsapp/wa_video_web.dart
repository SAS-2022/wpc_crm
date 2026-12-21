import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

final _registered = <String>{};

/// The browser's video player (play / pause, seek bar, volume, full screen),
/// starting by itself.
Widget waVideoView(String url) {
  final type = 'wa-video-${url.hashCode}';
  if (_registered.add(type)) {
    ui_web.platformViewRegistry.registerViewFactory(type, (int _) {
      return web.HTMLVideoElement()
        ..src = url
        ..controls = true
        ..autoplay = true
        ..setAttribute('playsinline', 'true')
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = 'black'
        ..style.objectFit = 'contain';
    });
  }
  return HtmlElementView(viewType: type);
}
