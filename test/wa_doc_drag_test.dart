import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/erp/accounting/erp_accounting.dart';
import 'package:wpc_crm/features/whatsapp/wa_doc_drag.dart';
import 'package:wpc_crm/features/whatsapp/wa_send_doc.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

Client _client(String id) => Client(
      id: id, name: id, vat: '', nameKey: '', aliases: const [], phone: '', mobile: '', address: '', city: '',
      tags: '', odooSalesperson: '', googlePin: '', lat: null, lng: null, assignedTo: null, category: 'B', lastVisitAt: null,
    );

void main() {
  final mine = _client('c1');
  final other = _client('c2');
  final doc = WaDoc(
    clientId: 'c1',
    title: 'S01234',
    prepare: (_) async => WaSendDocRequest(key: 'quotation', customer: '', values: const [], fileName: '', loadPdf: () async => null),
  );

  test('one statement per Odoo customer', () {
    ErpInvoice inv(int id, int? customer, String name) => ErpInvoice({'id': id, 'customerId': customer, 'customer': name});
    expect(waStatementPartners([inv(1, 7, 'A'), inv(2, 7, 'A'), inv(3, 9, 'B'), inv(4, null, '')]), [(id: 7, name: 'A'), (id: 9, name: 'B')]);
  });

  testWidgets('only the document\'s own client takes the drop; a tap still opens the row', (tester) async {
    final drops = <String>[];
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Column(children: [
          WaDocDraggable(doc: doc, child: InkWell(onTap: () => taps++, child: const SizedBox(width: 200, height: 40, child: Text('row')))),
          WaDocDropZone(clients: [mine], onDrop: (d) => drops.add('mine ${d.title}'), child: const SizedBox(width: 400, height: 100, child: Text('mine'))),
          WaDocDropZone(clients: [other], onDrop: (d) => drops.add('other'), child: const SizedBox(width: 400, height: 100, child: Text('other'))),
          WaDocDropZone(clients: const [], onDrop: (d) => drops.add('nobody'), child: const SizedBox(width: 400, height: 100, child: Text('nobody'))),
        ]),
      ),
    ));
    await tester.tap(find.text('row'));
    expect(taps, 1);
    Future<void> dragTo(String target, {String? hover}) async {
      final g = await tester.startGesture(tester.getCenter(find.text('row')), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await g.moveBy(const Offset(0, 25));
      await g.moveTo(tester.getCenter(find.text(target)));
      await tester.pump();
      if (hover != null) expect(find.text(hover), findsOneWidget);
      await g.up();
      await tester.pumpAndSettle();
    }

    await dragTo('other');
    await dragTo('nobody');
    expect(drops, isEmpty);
    await dragTo('mine', hover: 'Drop to send S01234');
    expect(drops, ['mine S01234']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
