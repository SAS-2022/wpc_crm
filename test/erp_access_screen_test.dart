import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/core/providers.dart';
import 'package:wpc_crm/features/erp/people/erp_access_screen.dart';
import 'package:wpc_crm/features/erp/people/odoo_users.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/products/erp_products_repository.dart';
import 'package:wpc_crm/features/users/users_repository.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

// The ERP access page (2026-12-19, user): the header row stays at the top
// while the people scroll under it.
void main() {
  AppUser person(int i, UserRole role) => AppUser(
        id: 'u$i', name: 'Person $i',
        // The page is the developer's only for now (erpForEveryone false).
        email: i == 0 ? 'wissam.b@woodpanelsco.com' : 'p$i@x.com',
        phone: '', role: role, kamId: null, active: true);
  final people = [for (var i = 0; i < 30; i++) person(i, i == 0 ? UserRole.gm : UserRole.salesExec)];

  for (final (w, lang) in [(1400.0, 'en'), (420.0, 'ar')]) {
    testWidgets('header stays on top at $w $lang', (tester) async {
      tester.view.physicalSize = Size(w, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) => Stream.value(people.first)),
          usersProvider.overrideWith((ref) => Stream.value(people)),
          odooUsersProvider.overrideWith((ref) => Stream.value(const <OdooUser>[])),
          erpProductsMetaProvider.overrideWith((ref) => Stream.value(ErpProductsMeta.empty)),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ErpAccessScreen(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      final header = find.text(l10n.erpAccessPerson);
      expect(header, findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Scrolled past the first people, the header is still on screen at the top.
      expect(header, findsOneWidget);
      final y = tester.getTopLeft(header).dy;
      expect(y, lessThan(56 + 52 + 4)); // right under the app bar
      expect(tester.getTopLeft(find.text('Person 0')).dy, lessThan(y)); // the first rows went up past it
    });
  }
}
