import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_user.dart';
import '../../../core/providers.dart';
import '../../../core/search_text.dart';
import '../erp_access_providers.dart';

// App user ↔ Odoo user link (2026-12-14). Odoo users are mirrored into
// erp_meta/odooUsers by the `odoo_users` sync spec; the link is
// users/{uid}.odooUserId, set on /odoo/users.

/// An internal Odoo user (res.users) from the mirror.
class OdooUser {
  OdooUser(Map<String, Object?> m)
      : id = (m['id'] as num?)?.toInt() ?? 0,
        name = m['name'] as String? ?? '',
        active = m['active'] != false,
        team = m['team'] as String? ?? '',
        orders = (m['orders'] as num?)?.toInt() ?? 0,
        invoices = (m['invoices'] as num?)?.toInt() ?? 0;

  final int id;
  final String name, team;
  final bool active;
  final int orders, invoices;

  /// "Sami Mansour @ Sales" → "Sami Mansour".
  String get personName {
    final at = name.indexOf(' @ ');
    return (at < 0 ? name : name.substring(0, at)).trim();
  }

  /// "Sami Mansour @ Sales" → "Sales" ('' = none).
  String get label {
    final at = name.indexOf(' @ ');
    return at < 0 ? '' : name.substring(at + 3).trim();
  }
}

List<String> _words(String s) => foldSearch(s).split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)).where((w) => w.isNotEmpty).toList();

/// How a suggested link was found.
enum OdooLinkReason { odooName, sameName, nameWords }

/// Suggested links for Odoo users and app people who aren't linked yet
/// (Odoo user id → (uid, reason)), active on both sides:
/// 1. the person's `odooName` is the Odoo user's name (ignoring case / spaces);
/// 2. the same person name ("Sami Mansour" in "Sami Mansour @ Sales");
/// 3. every word of the shorter name is in the other (two words at least).
/// A step with several candidates on either side suggests nothing for them.
Map<int, (String, OdooLinkReason)> suggestOdooLinks(List<OdooUser> odoo, List<AppUser> people) {
  final linkedOdoo = {for (final p in people) if (p.odooUserId != null) p.odooUserId!};
  final freeOdoo = [for (final o in odoo) if (o.active && !linkedOdoo.contains(o.id)) o];
  final freePeople = [for (final p in people) if (p.active && p.odooUserId == null) p];
  final out = <int, (String, OdooLinkReason)>{};
  final taken = <String>{};

  void step(OdooLinkReason reason, bool Function(OdooUser o, AppUser p) match) {
    final found = <int, List<AppUser>>{};
    for (final o in freeOdoo) {
      if (out.containsKey(o.id)) continue;
      found[o.id] = [for (final p in freePeople) if (!taken.contains(p.id) && match(o, p)) p];
    }
    // A person matching several Odoo users is ambiguous too.
    final perPerson = <String, int>{};
    for (final list in found.values) {
      for (final p in list) {
        perPerson[p.id] = (perPerson[p.id] ?? 0) + 1;
      }
    }
    for (final MapEntry(key: id, value: list) in found.entries) {
      if (list.length == 1 && perPerson[list.first.id] == 1) {
        out[id] = (list.first.id, reason);
        taken.add(list.first.id);
      }
    }
  }

  String key(String s) => _words(s).join(' ');
  step(OdooLinkReason.odooName, (o, p) => p.odooName.trim().isNotEmpty && key(p.odooName) == key(o.name));
  step(OdooLinkReason.sameName, (o, p) => key(p.name).isNotEmpty && key(p.name) == key(o.personName));
  step(OdooLinkReason.nameWords, (o, p) {
    final a = _words(o.personName).toSet();
    final b = _words(p.name).toSet();
    final (small, big) = a.length <= b.length ? (a, b) : (b, a);
    return small.length >= 2 && big.containsAll(small);
  });
  return out;
}

/// Odoo users from the mirror.
final odooUsersProvider = StreamProvider<List<OdooUser>>((ref) {
  // Any ERP access (rules), and the SM / GM who link people on ERP access.
  final me = ref.watch(currentUserProvider).value;
  if (!ref.watch(erpAccessProvider).any && !canSetErpAccess(me)) return Stream.value(const []);
  return FirebaseFirestore.instance.doc('erp_meta/odooUsers').snapshots().map((s) => [
        for (final u in (s.data()?['users'] as List? ?? const [])) if (u is Map) OdooUser(u.map((k, v) => MapEntry('$k', v))),
      ]);
});

/// The signed-in person's Odoo user id (null = not linked).
final myOdooUserIdProvider = Provider<int?>((ref) => ref.watch(currentUserProvider).value?.odooUserId);
