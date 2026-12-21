import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'wa_audio_state.dart';

const waInlineAudio = true;

web.HTMLAudioElement? _audio;
Timer? _tick;
double _speed = 1;

Duration? _lengthOf(web.HTMLAudioElement a) {
  final d = a.duration;
  return d.isFinite && d > 0 ? Duration(milliseconds: (d * 1000).round()) : null;
}

void _publish() {
  final a = _audio;
  final cur = waAudio.value;
  if (a == null || cur == null) return;
  waAudio.value = WaAudioState(
    key: cur.key,
    position: Duration(milliseconds: (a.currentTime * 1000).round()),
    duration: _lengthOf(a) ?? cur.duration,
    playing: !a.paused && !a.ended,
    speed: _speed,
  );
}

/// Plays message [key] from [url]; the same message again resumes it.
/// [at] (0–1) starts from that point (dragging the bar before playing).
Future<void> waPlay(String key, String url, {double? at}) async {
  var a = _audio;
  if (a == null || waAudio.value?.key != key) {
    waStop();
    a = web.HTMLAudioElement()
      ..src = url
      ..preload = 'auto';
    _audio = a;
    waAudio.value = WaAudioState(key: key, speed: _speed);
    a.onloadedmetadata = ((web.Event _) {
      final len = _lengthOf(a!);
      if (at != null && len != null) a.currentTime = at * len.inMilliseconds / 1000;
      _publish();
    }).toJS;
    a.onended = ((web.Event _) {
      _tick?.cancel();
      // Back to the start, like WhatsApp: shows the full length again.
      waAudio.value = WaAudioState(key: key, duration: waAudio.value?.duration, speed: _speed);
    }).toJS;
  } else if (at != null) {
    waSeek(at);
  }
  a.playbackRate = _speed;
  _tick?.cancel();
  // A smooth bar: the page's own timeupdate comes only ~4 times a second.
  _tick = Timer.periodic(const Duration(milliseconds: 100), (_) => _publish());
  await a.play().toDart;
  _publish();
}

void waPause() {
  _audio?.pause();
  _tick?.cancel();
  _publish();
}

/// Jumps to [fraction] (0–1) of the message playing / paused.
void waSeek(double fraction) {
  final a = _audio;
  final len = a == null ? null : _lengthOf(a);
  if (a == null || len == null) return;
  a.currentTime = fraction.clamp(0.0, 1.0) * len.inMilliseconds / 1000;
  _publish();
}

void waSetSpeed(double speed) {
  _speed = speed;
  _audio?.playbackRate = speed;
  _publish();
}

void waStop() {
  _tick?.cancel();
  _audio?.pause();
  _audio = null;
  waAudio.value = null;
}
