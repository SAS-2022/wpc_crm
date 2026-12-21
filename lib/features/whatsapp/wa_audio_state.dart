import 'package:flutter/foundation.dart';

/// What the one in-page voice player is doing (web; null = nothing loaded).
@immutable
class WaAudioState {
  const WaAudioState({required this.key, this.position = Duration.zero, this.duration, this.playing = false, this.speed = 1});

  /// The message being played.
  final String key;
  final Duration position;

  /// From the file once loaded; null until then.
  final Duration? duration;
  final bool playing;
  final double speed;

  /// 0–1 of the way through; 0 when the length isn't known.
  double fraction(Duration? fallback) {
    final total = duration ?? fallback;
    if (total == null || total.inMilliseconds <= 0) return 0;
    return (position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
  }
}

final waAudio = ValueNotifier<WaAudioState?>(null);

/// WhatsApp's speeds: tap the speed chip to go 1× → 1.5× → 2× → 1×.
double nextWaSpeed(double s) => s < 1.25 ? 1.5 : s < 1.75 ? 2 : 1;

/// "0:07", "1:05", "1:02:03".
String waClock(Duration d) {
  final s = d.inSeconds;
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = s % 60;
  final ss = sec.toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}
