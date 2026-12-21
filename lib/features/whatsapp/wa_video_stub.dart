import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Phones: no in-page player yet; a button opens the file.
Widget waVideoView(String url) => Center(
      child: IconButton.filled(
        iconSize: 56,
        icon: const Icon(Icons.play_arrow),
        onPressed: () => launchUrl(Uri.parse(url)),
      ),
    );
