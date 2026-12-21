import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/whatsapp/wa_actions.dart';
import 'package:wpc_crm/features/whatsapp/wa_bubble.dart';
import 'package:wpc_crm/features/whatsapp/wa_chat.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

void main() {
  testWidgets('bubbles: voice, video, reply, deleted, menu', (tester) async {
    tester.view.physicalSize = const Size(700, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final at = DateTime(2026, 12, 21, 6, 59);
    const chat = WaChat(id: 'p_9665', phoneNumberId: 'p', waId: '9665');
    final actions = WaMessageActions(chat: chat, onReply: (_) {}, chatTitle: (c) => 'Customer');
    final voice = WaMessage(
        id: 'v', dir: 'in', via: 'live', type: 'audio', at: at, mediaId: 'm', mediaPath: 'a.ogg', m4aPath: 'a.m4a',
        voice: true, seconds: 7.2, wamid: 'wamid.V');
    final messages = [
      voice,
      WaMessage(id: 'vid', dir: 'in', via: 'live', type: 'video', at: at, mediaId: 'm2', mediaPath: 'b.mp4', seconds: 22),
      WaMessage(id: 'r', dir: 'out', via: 'crm', type: 'text', text: 'Got it, thanks', at: at, replyTo: 'wamid.V', byId: 'u1'),
      WaMessage(id: 'd', dir: 'in', via: 'live', type: 'text', at: at, deleted: true, deletedBy: 'u1', deletedAt: at),
    ];
    await tester.pumpWidget(ProviderScope(
      overrides: [waMediaUrlProvider.overrideWith((ref, path) async => 'https://example.com/$path')],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          backgroundColor: const Color(0xFFEFEAE2),
          body: ListView(padding: const EdgeInsets.all(12), children: [
              for (final m in messages)
                WaBubble(
                  message: m,
                  locale: 'en',
                  actions: actions,
                  customer: 'Customer',
                  quoted: m.replyTo == 'wamid.V' ? voice : null,
                  nameOf: (_) => 'Wissam',
                ),
            ]),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('0:07'), findsOneWidget);
    expect(find.text('0:22'), findsOneWidget);
    expect(find.text('Got it, thanks'), findsOneWidget);
    expect(find.textContaining('Voice message'), findsOneWidget); // in the quote
    expect(find.textContaining('Deleted in WPC by Wissam'), findsOneWidget);
    // Right-click / long-press opens the menu.
    await tester.longPress(find.text('Got it, thanks'));
    await tester.pumpAndSettle();
    expect(find.text('Reply'), findsOneWidget);
    expect(find.text('Forward'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Download'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
  });
}
