import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/clients/client_contacts_editor.dart';
import 'package:wpc_crm/features/whatsapp/wa_chat.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';

void main() {
  const ali = ClientContact(name: 'Ali', phone: '', mobile: '0501234567');
  const sara = ClientContact(name: 'Sara', phone: '0509999999', mobile: '');

  test('an import adds new people, never removes or changes saved ones', () {
    expect(mergeContacts(const [ali], const []), [ali.toMap()]);
    expect(
      mergeContacts(const [ali], [
        {'name': 'ALI', 'phone': '', 'mobile': '0555555555'}, // same name
        {'name': 'Mr Ali', 'phone': '+966 50 123 4567', 'mobile': ''}, // same number
        sara.toMap(),
      ]),
      [ali.toMap(), sara.toMap()],
    );
    expect(sameContacts(const [ali], const [ali]), isTrue);
    expect(sameContacts(const [ali], const [ali, sara]), isFalse);
  });

  test('every contact number is the client on WhatsApp, with the person\'s name', () {
    const c = Client(
      id: 'c', name: 'Factory', vat: '', nameKey: '', aliases: [], phone: '', mobile: '0531111111', address: '', city: '',
      tags: '', odooSalesperson: '', googlePin: '', lat: null, lng: null, assignedTo: null, category: 'B', lastVisitAt: null,
      contactPerson: 'Omar', contacts: [ali, sara],
    );
    for (final (id, who) in [('966531111111', 'Omar'), ('966501234567', 'Ali'), ('966509999999', 'Sara')]) {
      expect(clientsForWaId(id, const [c]), [c]);
      expect(waPersonOf(id, c), who);
    }
    expect(clientsForWaId('966500000000', const [c]), isEmpty);
    expect(waPersonOf('966500000000', c), '');
  });

  test('a hidden client takes a chat only when no visible one has the number', () {
    Client c(String id, {bool hidden = false}) => Client(
          id: id, name: id, vat: '', nameKey: '', aliases: const [], phone: '', mobile: '', address: '', city: '', tags: '',
          odooSalesperson: '', googlePin: '', lat: null, lng: null, assignedTo: null, category: 'B', lastVisitAt: null,
          contacts: const [ali], hidden: hidden,
        );
    expect([for (final x in clientsForWaId('966501234567', [c('old', hidden: true), c('new')])) x.id], ['new']);
    expect([for (final x in clientsForWaId('966501234567', [c('old', hidden: true)])) x.id], ['old']);
  });

  testWidgets('add two contacts, name and number required, remove one', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final drafts = <ContactDraft>[];
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Form(
            key: form,
            child: StatefulBuilder(
              builder: (_, set) => ClientContactsEditor(
                drafts: drafts,
                onAdd: () => set(() => drafts.add(ContactDraft())),
                onRemove: (d) => set(() => drafts.remove(d)),
              ),
            ),
          ),
        ),
      ),
    ));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Add another contact'));
      await tester.pump();
    }
    expect(find.text('Contact 3'), findsOneWidget);
    expect(form.currentState!.validate(), isFalse);
    await tester.enterText(find.byType(TextFormField).at(0), 'Ali');
    await tester.enterText(find.byType(TextFormField).at(1), '٠٥٠١٢٣٤٥٦٧');
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pump();
    expect(form.currentState!.validate(), isTrue);
    expect(sameContacts([for (final d in drafts) d.value], const [ali]), isTrue);
  });
}
