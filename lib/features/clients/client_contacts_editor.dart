import 'package:flutter/material.dart';

import '../../core/latin_digits.dart';
import '../../l10n/app_localizations.dart';
import 'add_phone_prompt.dart' show cleanPhoneNumber, isPhoneNumber;
import 'client.dart';

/// More contact people of a client besides the main one (2026-12-22, user):
/// each with a name and a mobile and / or phone. WhatsApp chats from any of
/// these numbers belong to the client (`clientsForWaId`).
class ContactDraft {
  ContactDraft([ClientContact? c])
      : name = TextEditingController(text: c?.name),
        mobile = TextEditingController(text: c?.mobile),
        phone = TextEditingController(text: c?.phone);

  final TextEditingController name, mobile, phone;
  final nameKey = GlobalKey<FormFieldState<String>>();
  final mobileKey = GlobalKey<FormFieldState<String>>();
  final phoneKey = GlobalKey<FormFieldState<String>>();

  List<GlobalKey<FormFieldState<String>>> get keys => [nameKey, mobileKey, phoneKey];

  ClientContact get value => ClientContact(name: name.text.trim(), phone: phone.text.trim(), mobile: mobile.text.trim());

  void dispose() {
    name.dispose();
    mobile.dispose();
    phone.dispose();
  }
}

/// Whether two contact lists are the same (saved only when they differ).
bool sameContacts(List<ClientContact> a, List<ClientContact> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) a[i].name == b[i].name && a[i].phone == b[i].phone && a[i].mobile == b[i].mobile]
        .every((x) => x);

/// [saved] plus the contacts of the Odoo file that aren't there yet (same
/// name or same number = there): an import never removes or changes people
/// added or corrected in the app.
List<Map<String, dynamic>> mergeContacts(List<ClientContact> saved, List<Map<String, dynamic>> fromOdoo) {
  final out = [...saved];
  String key(String s) {
    final d = cleanPhoneNumber(s).replaceAll('+', '');
    return d.length <= 9 ? d : d.substring(d.length - 9);
  }

  for (final m in fromOdoo) {
    final c = ClientContact.fromMap(m);
    final numbers = {for (final p in [c.phone, c.mobile]) if (key(p).isNotEmpty) key(p)};
    final known = out.any((s) =>
        Client.normalizeName(s.name) == Client.normalizeName(c.name) ||
        numbers.contains(key(s.phone)) ||
        numbers.contains(key(s.mobile)));
    if (!known) out.add(c);
  }
  return [for (final c in out) c.toMap()];
}

class ClientContactsEditor extends StatelessWidget {
  const ClientContactsEditor({super.key, required this.drafts, required this.onAdd, required this.onRemove});

  final List<ContactDraft> drafts;
  final VoidCallback onAdd;
  final ValueChanged<ContactDraft> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String? number(String? v) => v == null || v.trim().isEmpty || isPhoneNumber(v) ? null : l10n.invalidNumber;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, d) in drafts.indexed)
        Card(
          key: ObjectKey(d),
          margin: const EdgeInsets.only(top: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(l10n.contactNumbered(i + 2), style: theme.textTheme.labelLarge)),
                IconButton(tooltip: l10n.remove, icon: const Icon(Icons.close, size: 20), onPressed: () => onRemove(d)),
              ]),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Column(children: [
                  TextFormField(
                    key: d.nameKey,
                    controller: d.name,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: '${l10n.contactName} *'),
                    validator: (v) => (v ?? '').trim().isEmpty ? l10n.required : null,
                  ),
                  TextFormField(
                    key: d.mobileKey,
                    controller: d.mobile,
                    keyboardType: TextInputType.phone,
                    inputFormatters: const [LatinDigitsFormatter()],
                    decoration: InputDecoration(labelText: '${l10n.mobile} (WhatsApp) *'),
                    validator: (v) => d.mobile.text.trim().isEmpty && d.phone.text.trim().isEmpty
                        ? l10n.phoneOrMobileRequired
                        : number(v),
                  ),
                  TextFormField(
                    key: d.phoneKey,
                    controller: d.phone,
                    keyboardType: TextInputType.phone,
                    inputFormatters: const [LatinDigitsFormatter()],
                    decoration: InputDecoration(labelText: l10n.phone),
                    validator: number,
                  ),
                ]),
              ),
            ]),
          ),
        ),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.person_add_alt),
          label: Text(l10n.addAnotherContact),
        ),
      ),
    ]);
  }
}
