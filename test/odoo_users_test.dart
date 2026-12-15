import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/erp/people/odoo_users.dart';

OdooUser ou(int id, String name, {bool active = true}) => OdooUser({'id': id, 'name': name, 'active': active});
AppUser person(String id, String name, {String odooName = '', int? linked, bool active = true}) => AppUser(
      id: id, name: name, email: '$id@x', phone: '', role: UserRole.salesExec, kamId: null, active: active,
      odooName: odooName, odooUserId: linked,
    );

void main() {
  test('person name and label from "Name @ Label"', () {
    expect(ou(1, 'Sami Mansour @ Sales').personName, 'Sami Mansour');
    expect(ou(1, 'Sami Mansour @ Sales').label, 'Sales');
    expect(ou(1, 'Fadi Asmar').personName, 'Fadi Asmar');
    expect(ou(1, 'Fadi Asmar').label, '');
  });

  test('suggestions: odooName, then same person name, then name words; linked / inactive / ambiguous left out', () {
    final odoo = [
      ou(22, 'Sami Mansour @ Sales'),
      ou(20, 'Fadi Asmar'),
      ou(7, 'Eddy Abi Khalil @ Sales'),
      ou(15, 'Mohamad Hassan @ Supply Chain'),
      ou(18, 'Mohamad Hassan @ Procurement', active: false),
      ou(24, 'Wissam Bou Ghannam @ Sales'),
      ou(30, 'Ali Ahmad @ A'),
      ou(31, 'Ali Ahmad @ B'),
      ou(40, 'Maram Mohamad @ Finance'),
    ];
    final people = [
      person('sami', 'Sami M.', odooName: 'sami mansour @ sales'),
      person('fadi', 'Fadi  Asmar'),
      person('eddy', 'Eddy Khalil'),
      person('moh', 'Mohamad Hassan'),
      person('wiss', 'Wissam', linked: 24),
      person('ali', 'Ali Ahmad'),
      person('maram', 'Maram Mohamad', active: false),
    ];
    final s = suggestOdooLinks(odoo, people);
    expect(s[22], ('sami', OdooLinkReason.odooName));
    expect(s[20], ('fadi', OdooLinkReason.sameName));
    expect(s[7], ('eddy', OdooLinkReason.nameWords));
    expect(s[15], ('moh', OdooLinkReason.sameName)); // the archived namesake isn't a candidate
    expect(s.containsKey(24), isFalse); // already linked
    expect(s.containsKey(30), isFalse); // two Odoo users fit one person
    expect(s.containsKey(31), isFalse);
    expect(s.containsKey(40), isFalse); // inactive person
  });
}

// "Mine" in the lists (see erp_sales / erp_accounting specs).
