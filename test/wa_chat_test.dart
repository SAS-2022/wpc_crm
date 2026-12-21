import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/whatsapp/wa_audio_state.dart';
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

  test('media state: saved, saving, failed, not kept', () {
    final now = DateTime(2026, 12, 21, 10);
    WaMessage msg({String via = 'live', String path = '', String error = '', String id = 'm1', DateTime? at}) => WaMessage(
          id: 'x', dir: 'in', via: via, type: 'image', mediaId: id, mediaPath: path, mediaError: error, at: at ?? now,
        );
    expect(msg(id: '').mediaState(now), WaMediaState.none);
    expect(msg(path: 'wa_media/a/b.jpg').mediaState(now), WaMediaState.saved);
    expect(msg().mediaState(now), WaMediaState.saving);
    expect(msg(via: 'phone').mediaState(now), WaMediaState.saving);
    expect(msg(at: now.subtract(const Duration(hours: 1))).mediaState(now), WaMediaState.notKept);
    expect(msg(via: 'history').mediaState(now), WaMediaState.notKept);
    expect(msg(error: 'tooBig').mediaState(now), WaMediaState.tooBig);
    expect(msg(error: 'gone').mediaState(now), WaMediaState.failed);
  });

  test('voice notes play the M4A copy when there is one', () {
    const ogg = WaMessage(id: 'x', dir: 'in', via: 'live', type: 'audio', mediaId: 'm', mediaPath: 'a.ogg');
    expect(ogg.playPath, 'a.ogg');
    const both = WaMessage(id: 'x', dir: 'in', via: 'live', type: 'audio', mediaId: 'm', mediaPath: 'a.ogg', m4aPath: 'a.m4a');
    expect(both.playPath, 'a.m4a');
  });

  test('voice player: clock, speed, progress', () {
    expect(waClock(const Duration(seconds: 7)), '0:07');
    expect(waClock(const Duration(seconds: 65)), '1:05');
    expect(waClock(const Duration(seconds: 3723)), '1:02:03');
    expect(nextWaSpeed(1), 1.5);
    expect(nextWaSpeed(1.5), 2);
    expect(nextWaSpeed(2), 1);
    const st = WaAudioState(key: 'm', position: Duration(seconds: 2));
    expect(st.fraction(null), 0);
    expect(st.fraction(const Duration(seconds: 8)), 0.25);
    const loaded = WaAudioState(key: 'm', position: Duration(seconds: 3), duration: Duration(seconds: 6));
    expect(loaded.fraction(const Duration(seconds: 100)), 0.5);
    const msg = WaMessage(id: 'x', dir: 'in', via: 'live', type: 'audio', seconds: 2.8);
    expect(msg.length, const Duration(milliseconds: 2800));
  });
}
