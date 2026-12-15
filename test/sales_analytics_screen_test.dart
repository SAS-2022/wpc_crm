import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/clients/clients_repository.dart';
import 'package:wpc_crm/features/odoo/sales_analytics.dart';
import 'package:wpc_crm/features/odoo/sales_analytics_screen.dart';
import 'package:wpc_crm/features/users/users_repository.dart';
import 'package:wpc_crm/features/visits/visit.dart';
import 'package:wpc_crm/features/visits/visits_repository.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

// Renders the dashboard analytics page (phone + wide, EN + AR) with made-up
// data so layout overflows show up as failures.
void main() {
  final now = DateTime.now();
  final fmt = DateFormat('yyyy-MM-dd');
  String day(int ago) => fmt.format(now.subtract(Duration(days: ago)));
  final owners = ['eddy', 'sami', 'ali', null];
  final points = [(24.7, 46.7), (26.4, 50.1), (21.5, 39.2), (null, null)];
  final clients = [
    for (var i = 0; i < 40; i++)
      Client(
        id: 'c$i', vat: '', nameKey: 'client $i', name: 'Client number $i with a long trading name', aliases: const [],
        phone: '', mobile: '', address: '', city: '', tags: '', odooSalesperson: '', googlePin: '',
        lat: points[i % 4].$1, lng: points[i % 4].$2, assignedTo: owners[i % 4], category: 'B',
        lastVisitAt: i % 3 == 0 ? null : now.subtract(Duration(days: i * 7)),
      ),
  ];
  var id = 0;
  final data = SalesData({
    'at': now.millisecondsSinceEpoch,
    'months': [for (var m = 23; m >= 0; m--) DateFormat('yyyy-MM').format(DateTime(now.year, now.month - m))],
    'orders': [
      for (var i = 0; i < 300; i++)
        {'id': ++id, 'c': i % 9 == 0 ? null : 'c${i % 40}', 'p': 7, 's': i % 7 == 0 ? 'draft' : (i % 11 == 0 ? 'cancel' : 'sale'),
         'd': day(i * 2 + 1), 'u': 1000.0 + i * 37, 'co': i.isEven ? 1 : 4, 'sp': ''},
    ],
    'lines': [
      for (var i = 0; i < 200; i++)
        {'m': DateFormat('yyyy-MM').format(DateTime(now.year, now.month - i % 20)), 'pr': i % 15, 'c': 'c${i % 40}',
         'co': 1, 'a': 500.0 + i, 'q': 3.0},
    ],
    'products': [
      for (var p = 0; p < 15; p++) {'id': p, 'n': 'SW 18$p Pusula MFC 280*210*18 panel', 'dc': '18$p', 'cl': 'Colour ${p % 5}', 'uom': 'Pnl'},
    ],
    'partners': [{'id': 7, 'n': 'Old customer'}],
  });
  final visits = [
    for (var i = 0; i < 120; i++)
      Visit(
        id: 'v$i', clientId: 'c${i % 40}', clientName: '', salesExecId: owners[i % 3]!,
        checkedInAt: now.subtract(Duration(days: i * 3)), notes: '', distanceMeters: null, accuracy: null,
        mocked: false, type: i % 5 == 0 ? VisitType.call : VisitType.visit,
      ),
  ];
  AppUser u(String id, String name) =>
      AppUser(id: id, name: name, email: '', phone: '', role: UserRole.salesExec, kamId: null, active: true);

  for (final (w, lang) in [(380.0, 'en'), (380.0, 'ar'), (1400.0, 'en'), (1400.0, 'ar')]) {
    testWidgets('renders at $w px in $lang', (tester) async {
      tester.view.physicalSize = Size(w, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          visitsBetweenProvider.overrideWith((ref, range) => Stream.value(visits)),
          allClientsProvider.overrideWith((ref) => Stream.value(clients)),
          usersProvider.overrideWith((ref) => Stream.value([u('eddy', 'Eddy Khoury'), u('sami', 'Sami Mansour'), u('ali', 'Ali El Ghaeb')])),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SalesAnalyticsScreen(loader: ({bool refresh = false}) async => data),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text(lang == 'en' ? 'By salesperson' : 'حسب المندوب'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
      await tester.pumpAndSettle();
      if (const String.fromEnvironment('SHOT').isNotEmpty) {
        await tester.drag(find.byType(ListView).first, const Offset(0, 4000));
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('../build/dash_${w.toInt()}_$lang.png'));
      }
    });
  }
}
