import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wpc_crm/features/history/change_log.dart';
import 'package:wpc_crm/features/history/change_log_pane.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

void main() {
  final entry = ChangeLogEntry.fromDoc('e1', {
    'at': Timestamp.fromDate(DateTime(2026, 12, 19, 7, 42)),
    'byId': 'u1',
    'byName': 'Wissam Bou Ghannam',
    'action': 'confirmed',
    'status': 'done',
    'target': 'test',
    'note': 'backorder WH/IN/2',
    'changes': [
      {'f': 'state', 'from': 'draft', 'to': 'sale'},
      {'f': 'line.qty', 'line': 'SW 066', 'from': '4', 'to': '6'},
      for (var i = 0; i < 7; i++) {'f': 'lineAdded', 'line': 'P$i', 'to': 'qty 1'},
    ],
  });

  test('entries and labels', () {
    expect(entry.changes.length, 9);
    expect(entry.onTestDatabase, isTrue);
    expect(changeActionLabel('received', 'en'), 'Goods received');
    expect(changeActionLabel('received', 'ar'), 'تم استلام البضاعة');
    expect(changeFieldLabel('client.assignedTo', 'en'), 'Salesperson');
    expect(changeFieldLabel('odoo.phone', 'en'), 'Odoo: phone');
    expect(changeFieldLabel('newKey', 'en'), 'newKey');
    final failed = ChangeLogEntry.fromDoc('e2', {'status': 'failed', 'error': 'no rights'});
    expect(failed.failed, isTrue);
    expect(failed.byId, isNull);
  });

  Future<void> pump(WidgetTester t, Size size) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      overrides: [changeLogProvider('clients/c1').overrideWith((ref) => Stream.value([entry]))],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WithChangeLog(
          path: 'clients/c1',
          child: Scaffold(appBar: AppBar(actions: const [ChangeLogButton(path: 'clients/c1')]), body: const Text('page')),
        ),
      ),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('wide: the pane sits on the right and closes', (t) async {
    await pump(t, const Size(1400, 900));
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Wissam Bou Ghannam'), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Show 3 more'), findsOneWidget);
    await t.tap(find.text('Show 3 more'));
    await t.pump();
    expect(find.text('Show less'), findsOneWidget);
    await t.tap(find.byTooltip('Hide history').first);
    await t.pumpAndSettle();
    expect(find.text('History'), findsNothing);
    expect(find.text('page'), findsOneWidget);
    await t.tap(find.byTooltip('Show history'));
    await t.pumpAndSettle();
    expect(find.text('History'), findsOneWidget);
  });

  testWidgets('narrow: the button opens the log in a sheet', (t) async {
    await pump(t, const Size(500, 900));
    expect(find.text('History'), findsNothing);
    await t.tap(find.byTooltip('Show history'));
    await t.pumpAndSettle();
    expect(find.text('History'), findsOneWidget);
    expect(find.textContaining('SW 066'), findsOneWidget);
  });
}
