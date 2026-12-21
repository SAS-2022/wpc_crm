import 'package:url_launcher/url_launcher.dart';

/// Phones: the system opens / plays the file (no in-page player).
const waInlineAudio = false;

Future<void> waPlay(String key, String url, {double? at}) => launchUrl(Uri.parse(url));

void waPause() {}

void waSeek(double fraction) {}

void waSetSpeed(double speed) {}

void waStop() {}
