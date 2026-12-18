import 'package:flutter/material.dart';

/// The app's ScaffoldMessenger, for snackbars that arrive after the screen
/// that started the work has closed (e.g. "added to Odoo").
final appMessengerKey = GlobalKey<ScaffoldMessengerState>();
