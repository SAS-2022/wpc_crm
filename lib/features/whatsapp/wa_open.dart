import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_user.dart' show seesOdoo;
import '../../core/providers.dart';
import '../clients/client_detail_screen.dart' show whatsAppNumber;
import 'wa_chat.dart';
import 'wa_templates.dart' show waIdFromPhone;

/// WhatsApp for one phone number (2026-12-22): its newest chat in WPC (web,
/// people who may open WhatsApp there), else WhatsApp itself.
Future<void> openWhatsappFor(BuildContext context, WidgetRef ref, String phone) async {
  final waId = waIdFromPhone(phone);
  if (kIsWeb && waId.isNotEmpty && seesOdoo(ref.read(currentUserProvider).value)) {
    try {
      final q = await FirebaseFirestore.instance.collection('wa_chats').where('waId', isEqualTo: waId).get();
      final chats = q.docs.map(WaChat.fromDoc).toList()
        ..sort((a, b) => (b.lastAt ?? DateTime(1900)).compareTo(a.lastAt ?? DateTime(1900)));
      if (chats.isNotEmpty) {
        if (context.mounted) context.push('/whatsapp?chat=${chats.first.id}');
        return;
      }
    } catch (_) {
      // Not readable: WhatsApp itself below.
    }
  }
  await launchUrl(Uri.parse('https://wa.me/${whatsAppNumber(phone)}'), mode: LaunchMode.externalApplication);
}
