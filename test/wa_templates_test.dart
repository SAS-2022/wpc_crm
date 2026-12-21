import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/whatsapp/wa_chat.dart';
import 'package:wpc_crm/features/whatsapp/wa_news_screen.dart';
import 'package:wpc_crm/features/whatsapp/wa_send_doc.dart';
import 'package:wpc_crm/features/whatsapp/wa_templates.dart';

Client _client(String id, String name, {String mobile = '', String phone = '', List<ClientContact> contacts = const []}) => Client(
      id: id, vat: '', nameKey: name, name: name, aliases: const [], phone: phone, mobile: mobile, address: '',
      city: 'Riyadh', tags: '', odooSalesperson: '', googlePin: '', lat: null, lng: null, assignedTo: 'u1',
      category: 'B', lastVisitAt: null, contacts: contacts,
    );

void main() {
  test('phone numbers become WhatsApp ids (same as waTemplates.js)', () {
    expect(waIdFromPhone('0501234567'), '966501234567');
    expect(waIdFromPhone('+966 50 123 4567'), '966501234567');
    expect(waIdFromPhone('00966501234567'), '966501234567');
    expect(waIdFromPhone('501234567'), '966501234567');
    expect(waIdFromPhone('٠٥٠١٢٣٤٥٦٧'), '966501234567');
    expect(waIdFromPhone('011 456 7890'), '');
    expect(waIdFromPhone('+971 50 123 4567'), '971501234567');
    expect(waIdFromPhone(''), '');
  });

  test('a client\'s numbers: mobile, phone, contacts, no repeats, landlines left out', () {
    final c = _client('c', 'X', mobile: '0501234567', phone: '0112345678', contacts: const [
      ClientContact(name: 'Ali', phone: '', mobile: '+966501234567'),
      ClientContact(name: 'Sara', phone: '', mobile: '0559876543'),
    ]);
    expect(clientWaNumbers(c).map((n) => n.waId), ['966501234567', '966559876543']);
  });

  test('template text is filled, values cleaned like WhatsApp wants', () {
    const def = WaTemplateDef(
      key: 'quotation', name: 'wpc_quotation', category: 'UTILITY', header: 'DOCUMENT',
      params: ['customer', 'number', 'validUntil'],
      text: {'en': 'Hello {{1}}, quotation {{2}} until {{3}}.'},
    );
    expect(def.fill('en', ['Ahmed\nAli', 'S1', '31/12/2026']), 'Hello Ahmed Ali, quotation S1 until 31/12/2026.');
    expect(def.fill('en', ['A']), 'Hello A, quotation {{2}} until {{3}}.');
    expect(waCleanParam('a     b'), 'a   b');
    expect(def.marketing, isFalse);
  });

  test('language guess and value formats', () {
    expect(guessWaLang('شركة الخشب'), 'ar');
    expect(guessWaLang('Wood Co'), 'en');
    expect(waMoney(12345.5, 'SAR'), '12,345.50 SAR');
    expect(waDay(DateTime(2026, 1, 5)), '05/01/2026');
  });

  test('news recipients: clients first number, chats without a client, opt-outs marked', () {
    final people = waNewsPeople(
      clients: [
        _client('c1', 'Beta', mobile: '0501234567'),
        _client('c2', 'Alpha', phone: '0112345678'), // landline only: left out
      ],
      chats: const [
        WaChat(id: 'p_966501234567', phoneNumberId: 'p', waId: '966501234567', optedOut: true),
        WaChat(id: 'p_966551111111', phoneNumberId: 'p', waId: '966551111111', profileName: 'محمد'),
      ],
    );
    expect(people.map((p) => p.name), ['Beta', 'محمد']);
    expect(people.first.clientId, 'c1');
    expect(people.first.optedOut, isTrue);
    expect(people.last.clientId, isNull);
    expect(people.last.lang, 'ar');
  });
}
