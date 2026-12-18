import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/odoo/odoo_test_client.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

void main() {
  test('reads a link doc', () {
    final l = OdooTestLink({
      'partnerId': 10973,
      'partnerName': 'Al Noor',
      'via': 'created',
      'state': 'synced',
      'sent': ['name', 'vat', 'partner_latitude', 'partner_longitude'],
      'skipped': [
        {'field': 'email', 'reason': 'Not a valid email'},
      ],
      'at': 1766000000000,
    });
    expect(l.linked, isTrue);
    expect(l.several, isFalse);
    expect(l.skipped.single.field, 'email');
    expect(odooFieldList(l.sent), 'name, VAT, location');
    final s = OdooTestLink({
      'state': 'several',
      'candidates': [
        {'id': 1, 'name': 'A'},
        {'id': 2, 'name': 'B'},
      ],
      'taken': [
        {'id': 3, 'name': 'C', 'clientId': 'x'},
      ],
    });
    expect(s.several, isTrue);
    expect(s.candidates.map((c) => c.id), [1, 2]);
    expect(s.taken.single.id, 3);
  });

  for (final lang in ['en', 'ar']) {
    for (final width in [360.0, 1200.0]) {
      testWidgets('card renders ($lang, $width)', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final link = OdooTestLink({
          'state': 'several',
          'candidates': [
            {'id': 1, 'name': 'Al Noor Furniture Company for Trading and Contracting'},
            {'id': 2, 'name': 'Al-Noor furniture'},
          ],
          'taken': [
            {'id': 3, 'name': 'Noor', 'clientId': 'x'},
          ],
          'skipped': [
            {'field': 'vat', 'reason': 'VAT must be 15 digits starting and ending with 3'},
          ],
          'differs': ['phone', 'vat'],
          'at': DateTime.now().millisecondsSinceEpoch,
        });
        await tester.pumpWidget(ProviderScope(
          overrides: [odooTestLinkProvider('c1').overrideWith((ref) => Stream.value(link))],
          child: MaterialApp(
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: SingleChildScrollView(child: OdooTestClientCard(clientId: 'c1'))),
          ),
        ));
        await tester.pumpAndSettle();
        expect(find.byType(TextButton), findsNWidgets(3)); // 2 × Link + Unlink
        expect(tester.takeException(), isNull);
      });
    }
  }
}
