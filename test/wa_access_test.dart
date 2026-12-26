import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/whatsapp/wa_access.dart';

AppUser _u(String id, UserRole role, {bool active = true, List<UserRole> extra = const []}) => AppUser(
    id: id, name: id, email: '$id@x.com', phone: '', role: role, kamId: null, active: active, extraRoles: extra);

void main() {
  final sami = _u('sami', UserRole.salesExec);
  final eddy = _u('eddy', UserRole.kam);
  final gm = _u('gm', UserRole.gm);

  test('who opens WhatsApp', () {
    for (final u in [sami, eddy, gm, _u('x', UserRole.worker, extra: [UserRole.kam])]) {
      expect(seesWhatsapp(u), isTrue, reason: u.id);
    }
    for (final u in [null, _u('h', UserRole.hr), _u('s', UserRole.salesManager), _u('i', UserRole.salesExec, active: false)]) {
      expect(seesWhatsapp(u), isFalse);
    }
    expect(managesWhatsapp(gm), isTrue);
    expect(managesWhatsapp(eddy), isFalse);
  });

  test('the KAM reads a team chat, its owner answers', () {
    expect(writesFromWa(sami, 'sami'), isTrue);
    expect(writesFromWa(eddy, 'sami'), isFalse);
    expect(writesFromWa(eddy, 'eddy'), isTrue);
    expect(writesFromWa(sami, null), isFalse);
    expect(writesFromWa(gm, 'sami'), isTrue);
  });

  test("looking in does not clear the owner's badge", () {
    expect(readsOnOpen(sami, 'sami'), isTrue);
    expect(readsOnOpen(eddy, 'sami'), isFalse);
    expect(readsOnOpen(gm, 'sami'), isFalse);
    expect(readsOnOpen(gm, null), isTrue);
  });
}
