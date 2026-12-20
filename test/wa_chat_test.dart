import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/whatsapp/wa_chat.dart';

Client _client(String id, {String phone = '', String mobile = '', List<ClientContact> contacts = const []}) =>
    Client(
      id: id,
      vat: '',
      nameKey: id,
      name: id,
      aliases: const [],
      phone: phone,
      mobile: mobile,
      contacts: contacts,
      address: '',
      city: '',
      tags: '',
      odooSalesperson: '',
      googlePin: '',
      lat: null,
      lng: null,
      assignedTo: 'a',
      category: 'B',
      lastVisitAt: null,
    );

void main() {
  test('phoneKey compares Saudi numbers however they are written', () {
    expect(phoneKey('966501234567'), '501234567');
    expect(phoneKey('+966 50 123 4567'), '501234567');
    expect(phoneKey('0501234567'), '501234567');
    expect(phoneKey('123'), '123');
  });

  test('clients matched by phone, mobile or contact; short numbers never match', () {
    final clients = [
      _client('a', phone: '0501234567'),
      _client('b', mobile: '+966 55 000 1111'),
      _client('c', contacts: const [ClientContact(name: 'Ali', phone: '', mobile: '00966501234567')]),
      _client('d', phone: '011 222 3333'),
    ];
    expect(clientsForWaId('966501234567', clients).map((c) => c.id), ['a', 'c']);
    expect(clientsForWaId('966550001111', clients).map((c) => c.id), ['b']);
    expect(clientsForWaId('15556332498', clients), isEmpty);
    expect(clientsForWaId('1234', clients), isEmpty);
  });

  test('reply window: 24 hours after the customer last wrote', () {
    final now = DateTime(2026, 12, 20, 12);
    WaChat chat(DateTime? lastIn) => WaChat(id: 'x', phoneNumberId: 'p', waId: '966', lastInAt: lastIn);
    expect(chat(now.subtract(const Duration(hours: 23))).windowOpen(now), isTrue);
    expect(chat(now.subtract(const Duration(hours: 25))).windowOpen(now), isFalse);
    expect(chat(null).windowOpen(now), isFalse);
  });

  test('chat search by name, client name or digits', () {
    const chats = [
      WaChat(id: '1', phoneNumberId: 'p', waId: '966501234567', profileName: 'Ahmed'),
      WaChat(id: '2', phoneNumberId: 'p', waId: '966559999999', profileName: 'Sara'),
    ];
    String client(WaChat c) => c.id == '2' ? 'Kitchen Sheikh' : '';
    expect(filterChats(chats, 'ahm', client).map((c) => c.id), ['1']);
    expect(filterChats(chats, 'kitchen', client).map((c) => c.id), ['2']);
    expect(filterChats(chats, '1234', client).map((c) => c.id), ['1']);
    expect(filterChats(chats, '', client).length, 2);
  });

  test('status values', () {
    expect(waStatusOf('read'), WaStatus.read);
    expect(waStatusOf(null), WaStatus.none);
  });
}
