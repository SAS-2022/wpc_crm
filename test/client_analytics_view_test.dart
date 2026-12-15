import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/odoo/client_analytics_view.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/features/users/users_repository.dart';
import 'package:wpc_crm/features/visits/visit.dart';
import 'package:wpc_crm/features/visits/visits_repository.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

// Renders the Analytics tab (phone + wide, EN + AR) with recent data so
// layout overflows show up as test failures.
void main() {
  final now = DateTime.now();
  String day(int daysAgo) {
    final d = now.subtract(Duration(days: daysAgo));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  var id = 0;
  OdooOrder order(int daysAgo, String state, double untaxed, {String company = 'Wood Panels Co'}) => OdooOrder({
        'id': ++id,
        'name': 'S$id',
        'state': state,
        'date': '${day(daysAgo)} 07:00:00',
        'company': company,
        'untaxed': untaxed,
        'total': untaxed * 1.15,
        'lines': [
          {'productId': id % 4, 'product': 'SW 18${id % 4} Pusula MFC 280*210*18', 'decorCode': '18${id % 4}', 'color': 'Beige ${id % 3}', 'qty': 3, 'subtotal': untaxed, 'uom': 'Pnl'},
        ],
      });
  final orders = [
    for (var i = 0; i < 30; i++) order(i * 23 + 5, i % 5 == 0 ? 'cancel' : 'sale', 1000.0 + i * 370, company: i.isEven ? 'Wood Panels Co' : 'WPC Service Center'),
    order(3, 'draft', 12000),
  ];
  final visits = [
    for (var i = 0; i < 25; i++)
      Visit(
        id: 'v$i',
        clientId: 'c',
        clientName: 'C',
        salesExecId: i.isEven ? 'eddy' : 'sami',
        checkedInAt: now.subtract(Duration(days: i * 17 + 2)),
        notes: '',
        distanceMeters: null,
        accuracy: null,
        mocked: false,
        type: i % 6 == 0 ? VisitType.call : VisitType.visit,
      ),
  ];
  AppUser u(String id, String name) =>
      AppUser(id: id, name: name, email: '', phone: '', role: UserRole.salesExec, kamId: null, active: true);

  for (final (w, lang) in [(380.0, 'en'), (380.0, 'ar'), (1300.0, 'en'), (1300.0, 'ar')]) {
    testWidgets('renders at $w px in $lang', (tester) async {
      tester.view.physicalSize = Size(w, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          clientVisitsProvider('c').overrideWith((ref) => Stream.value(visits)),
          usersProvider.overrideWith((ref) => Stream.value([u('eddy', 'Eddy Khoury'), u('sami', 'Sami Mansour')])),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ClientAnalyticsTab(clientId: 'c', orders: orders)),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(ClientAnalyticsTab), findsOneWidget);
      // Scroll through every section.
      await tester.drag(find.byType(ListView).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      if (const String.fromEnvironment('SHOT').isNotEmpty) {
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('../build/an_${w.toInt()}_$lang.png'));
      }
    });
  }
}
