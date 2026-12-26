import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/whatsapp/wa_numbers.dart';

void main() {
  group('WaSignupResult', () {
    test('finished sign-up carries the code and ids', () {
      final r = WaSignupResult.fromJson(
          '{"code":"abc","event":"FINISH_WHATSAPP_BUSINESS_APP_ONBOARDING","wabaId":"11","phoneNumberId":"22","businessId":"33"}');
      expect(r.finished, isTrue);
      expect([r.wabaId, r.phoneNumberId, r.businessId], ['11', '22', '33']);
    });

    test('cancelled and error answers are not finished', () {
      final c = WaSignupResult.fromJson('{"cancelled":true,"step":"PHONE_NUMBER_SETUP"}');
      expect(c.finished, isFalse);
      expect(c.cancelled, isTrue);
      expect(c.step, 'PHONE_NUMBER_SETUP');
      final e = WaSignupResult.fromJson('{"error":"Number already in use"}');
      expect(e.finished, isFalse);
      expect(e.error, 'Number already in use');
      expect(WaSignupResult.fromJson('not json').error, isNotEmpty);
    });
  });

  group('WaNumber', () {
    test('a number connected in WPC', () {
      final n = WaNumber.fromMap('5001', {
        'display': '966501234567',
        'displayText': '+966 50 123 4567',
        'verifiedName': 'Wood Panels Co',
        'coexistence': true,
        'ownerId': 'u1',
        'connectedAt': Timestamp.fromMillisecondsSinceEpoch(1000),
        'connectSteps': [
          {'step': 'subscribe', 'ok': true},
          {'step': 'syncHistory', 'ok': false, 'error': 'Too late'},
        ],
      });
      expect(n.shownNumber, '+966 50 123 4567');
      expect(n.connectedHere, isTrue);
      expect(n.coexistence, isTrue);
      expect(n.failedSteps.map((s) => s.step), ['syncHistory']);
      expect(n.failedSteps.single.error, 'Too late');
    });

    test('the test number seen only by the webhook', () {
      final n = WaNumber.fromMap('1538882242637240', {'display': '15556332498', 'ownerId': ''});
      expect(n.shownNumber, '+15556332498');
      expect(n.coexistence, isNull);
      expect(n.ownerId, isNull);
      expect(n.connectedHere, isFalse);
    });
  });

  test('number switcher: label = person, else business name, else number; unread per number', () {
    String nameOf(String uid) => uid == 'u1' ? 'Wissam' : '';
    expect(waNumberLabel(const WaNumber(id: 'a', ownerId: 'u1', verifiedName: 'X', displayText: '+966 50'), nameOf), 'Wissam');
    expect(waNumberLabel(const WaNumber(id: 'a', ownerId: 'u1', label: 'Showroom'), nameOf), 'Showroom');
    expect(waNumberLabel(const WaNumber(id: 'a', verifiedName: 'Wood Panels', displayText: '+966 50'), nameOf), 'Wood Panels');
    expect(waNumberLabel(const WaNumber(id: 'b', display: '15556332498'), nameOf), '\u200E+15556332498\u200E');
    expect(waUnreadByNumber([(phoneNumberId: 'a', unread: 2), (phoneNumberId: 'b', unread: 0), (phoneNumberId: 'a', unread: 3)]),
        {'a': 5, 'b': 0});
  });
}
