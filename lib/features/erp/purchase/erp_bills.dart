import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/erp_access.dart';
import '../../../core/latin_digits.dart';
import '../erp_access_providers.dart';
import '../../odoo/odoo_client_data.dart' show OdooLine;
import 'erp_purchase.dart';

// Vendors and vendor bills written from WPC on the Odoo TEST copy (ERP
// phase 2, Purchasing, 2026-12-18, user: "build vendors and vendor bills on
// the test database"). Same queue as RFQs (`odoo_commands`, kinds vendor.*
// and bill.*), run by `odooCommandCreated`; read back into `erp_test_vendors`
// and `erp_test_vendor_bills` (+ `erp_test_vendor_bill_lines`). Server checks:
// functions/odooVendors.js, functions/odooBills.js — the checks here repeat
// them so the form can say what's missing. Tested in test/erp_bills_test.dart.

FirebaseFirestore get _db => FirebaseFirestore.instance;

String _str(Object? v) => v is String ? v : '';
int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');

// --- Vendors --------------------------------------------------------------------------

/// A vendor added from WPC (erp_test_vendors).
class TestVendor {
  TestVendor(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        isCompany = m['isCompany'] != false,
        vat = _str(m['vat']),
        cr = _str(m['cr']),
        phone = _str(m['phone']),
        mobile = _str(m['mobile']),
        email = _str(m['email']),
        street = _str(m['street']),
        city = _str(m['city']),
        country = _str(m['country']),
        countryCode = _str(m['countryCode']),
        currency = _str(m['currency']),
        notes = _str(m['notes']),
        bank = m['bank'] is Map ? VendorBank.fromMap((m['bank'] as Map).cast<String, Object?>()) : const VendorBank(),
        paymentTerms = {
          for (final e in (m['paymentTerms'] is Map ? m['paymentTerms'] as Map : const {}).entries)
            if (e.value is Map && (e.value as Map)['id'] is num)
              '${e.key}': (id: ((e.value as Map)['id'] as num).toInt(), name: '${(e.value as Map)['name'] ?? ''}'),
        },
        writeDate = _str(m['writeDate']).isEmpty ? null : _str(m['writeDate']),
        createdBy = _str(m['createdBy']),
        createdAt = _int(m['createdAt']),
        gone = m['gone'] == true;

  final int id;
  final String name, vat, cr, phone, mobile, email, street, city, country, countryCode, currency, notes, createdBy;
  final bool isCompany, gone;
  final String? writeDate;
  final int? createdAt;
  final VendorBank bank;

  /// Payment terms per company ('1' / '4'), as Odoo has them.
  final Map<String, ({int id, String name})> paymentTerms;

  VendorDraft get draft => VendorDraft(
        name: name,
        isCompany: isCompany,
        vat: vat,
        cr: cr,
        phone: phone,
        mobile: mobile,
        email: email,
        street: street,
        city: city,
        country: countryCode,
        currency: currency,
        notes: notes,
        bank: bank,
        paymentTerms: {for (final c in const ['1', '4']) c: paymentTerms[c]?.id},
      );
}

/// A vendor's bank account (Odoo res.partner.bank; the one WPC added).
class VendorBank {
  const VendorBank({this.account = '', this.bankName = '', this.bic = '', this.holder = ''});
  VendorBank.fromMap(Map<String, Object?> m)
      : account = _str(m['account']),
        bankName = _str(m['bankName']),
        bic = _str(m['bic']),
        holder = _str(m['holder']);

  final String account, bankName, bic, holder;

  bool get isEmpty => account.trim().isEmpty && bankName.trim().isEmpty && bic.trim().isEmpty && holder.trim().isEmpty;

  Map<String, Object> toMap() => {'account': account.trim(), 'bankName': bankName.trim(), 'bic': bic.trim(), 'holder': holder.trim()};
}

/// The vendor form's values (the `vendor` map of the command).
class VendorDraft {
  const VendorDraft({
    this.name = '',
    this.isCompany = true,
    this.vat = '',
    this.cr = '',
    this.phone = '',
    this.mobile = '',
    this.email = '',
    this.street = '',
    this.city = '',
    this.country = 'SA',
    this.currency = '',
    this.notes = '',
    this.bank = const VendorBank(),
    this.paymentTerms,
  });

  /// Payment terms per company ('1' / '4' → term id, null = none); null =
  /// leave them as they are.
  final Map<String, int?>? paymentTerms;

  final String name, vat, cr, phone, mobile, email, street, city, country, currency, notes;
  final bool isCompany;
  final VendorBank bank;

  Map<String, Object> toMap() => {
        'name': name.trim(),
        'isCompany': isCompany,
        'vat': vat.trim(),
        'cr': cr.trim(),
        'phone': phone.trim(),
        'mobile': mobile.trim(),
        'email': email.trim(),
        'street': street.trim(),
        'city': city.trim(),
        'country': country,
        'currency': currency,
        'notes': notes.trim(),
        if (!bank.isEmpty) 'bank': bank.toMap(),
        'paymentTerms': ?paymentTerms,
      };
}

/// Countries offered on the vendor form (ISO codes; Odoo resolves them).
const vendorCountries = ['SA', 'AE', 'CN', 'TR', 'IT', 'DE', 'ES', 'MY', 'IN', 'EG', 'US', 'GB'];

/// Purchase currencies offered (= functions VENDOR_CURRENCIES).
const vendorCurrencies = ['SAR', 'EUR', 'USD', 'AED'];

enum VendorProblem { noName, badVat, badCr, phoneNeedsCode, badPhone, mobileNeedsCode, badMobile, badEmail, noAccount, badIban, badAccount, badBic }

// The checks below = functions/odooVendors.js (2026-12-18, user: limit VAT / CR
// digits, validate email and phone, bank details) — keep them in sync.

String _digits(String s) => latinDigits(s).replaceAll(RegExp(r'\D'), '');

/// Letters and digits only, upper case ("de 123-456" → "DE123456").
String vendorId(String s) => latinDigits(s).toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

/// Longest VAT / CR number for the vendor's country (Saudi: 15 / 10 digits).
int vendorVatMax(String country) => country == 'SA' ? 15 : 20;
int vendorCrMax(String country) => country == 'SA' ? 10 : 20;

/// Why a phone number can't be used, or null. [mobileOnly] = the Mobile box.
VendorProblem? vendorPhoneProblem(String raw, String country, {bool mobileOnly = false}) {
  try {
    vendorPhone(raw, country, mobileOnly: mobileOnly);
    return null;
  } on FormatException catch (e) {
    if (e.message == 'code') return mobileOnly ? VendorProblem.mobileNeedsCode : VendorProblem.phoneNeedsCode;
    return mobileOnly ? VendorProblem.badMobile : VendorProblem.badPhone;
  }
}

/// The number as saved in Odoo: Saudi → +966…, 800 / 92 numbers as dialled,
/// foreign → + and its digits. Throws [FormatException] when it isn't a number.
String vendorPhone(String raw, String country, {bool mobileOnly = false}) {
  final text = latinDigits(raw).trim();
  if (text.isEmpty) return '';
  final intl = RegExp(r'^(\+|00)').hasMatch(text);
  var d = _digits(text);
  if (!intl || d.replaceFirst(RegExp(r'^00'), '').startsWith('966')) {
    if (!intl && country.isNotEmpty && country != 'SA') throw const FormatException('code');
    var n = d;
    if (intl) {
      n = d.replaceFirst(RegExp(r'^00'), '').substring(3);
    } else if (d.startsWith('966') && d.length >= 12) {
      n = d.substring(3);
    }
    n = n.replaceFirst(RegExp(r'^0'), '');
    if (RegExp(r'^5\d{8}$').hasMatch(n)) return '+966$n';
    if (!mobileOnly && RegExp(r'^1[1-7]\d{7}$').hasMatch(n)) return '+966$n';
    if (!mobileOnly && !intl && (RegExp(r'^800\d{7}$').hasMatch(d) || RegExp(r'^92\d{7}$').hasMatch(d))) return d;
    throw const FormatException('bad');
  }
  d = d.replaceFirst(RegExp(r'^00'), '');
  if (d.length < 7 || d.length > 15) throw const FormatException('bad');
  return '+$d';
}

final _emailRe = RegExp(r"^[a-z0-9!#$%&'*+/=?^_`{|}~-]+(\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*\.[a-z]{2,}$");

bool vendorEmailValid(String s) => _emailRe.hasMatch(s.trim().toLowerCase());

const _ibanLength = {'SA': 24, 'AE': 23, 'TR': 26, 'IT': 27, 'DE': 22, 'ES': 24, 'EG': 29, 'GB': 22, 'BH': 22, 'KW': 30, 'QA': 29, 'JO': 30, 'LB': 28, 'FR': 27, 'NL': 18, 'BE': 16, 'PT': 25, 'PL': 28, 'CH': 21, 'AT': 20};

/// True when [iban] (letters and digits, upper case) passes the IBAN check.
bool ibanValid(String iban) {
  if (!RegExp(r'^[A-Z]{2}\d{2}[A-Z0-9]{10,30}$').hasMatch(iban)) return false;
  final len = _ibanLength[iban.substring(0, 2)];
  if (len != null && iban.length != len) return false;
  if (iban.startsWith('SA') && !RegExp(r'^SA\d{4}[A-Z0-9]{18}$').hasMatch(iban)) return false;
  final moved = iban.substring(4) + iban.substring(0, 4);
  var rest = 0;
  for (final ch in moved.split('')) {
    final n = RegExp(r'\d').hasMatch(ch) ? ch : '${ch.codeUnitAt(0) - 55}';
    for (final c in n.split('')) {
      rest = (rest * 10 + int.parse(c)) % 97;
    }
  }
  return rest == 1;
}

/// Saudi banks by the code in the IBAN (SAkk BB…): name, SWIFT.
const _saudiBanks = {
  '10': ('Saudi National Bank', 'NCBKSAJE'),
  '15': ('Bank AlBilad', 'ALBISARI'),
  '20': ('Riyad Bank', 'RIBLSARI'),
  '30': ('Arab National Bank', 'ARNBSARI'),
  '45': ('Saudi Awwal Bank', 'SABBSARI'),
  '55': ('Banque Saudi Fransi', 'BSFRSARI'),
  '60': ('Bank AlJazira', 'BJAZSAJE'),
  '65': ('Saudi Investment Bank', 'SIBCSARI'),
  '80': ('Al Rajhi Bank', 'RJHISARI'),
  '05': ('Alinma Bank', 'INMASARI'),
};

/// The Saudi bank (name, SWIFT) of a Saudi IBAN, or null.
(String, String)? saudiBankOf(String iban) {
  final i = vendorId(iban);
  if (!RegExp(r'^SA\d{4}').hasMatch(i)) return null;
  return _saudiBanks[i.substring(4, 6)];
}

/// What's wrong with the bank details, empty when fine or not given.
List<VendorProblem> vendorBankProblems(VendorBank b, String country) {
  if (b.isEmpty) return const [];
  final account = vendorId(b.account);
  final bic = vendorId(b.bic);
  final iban = country == 'SA' || account.startsWith('SA') || RegExp(r'^[A-Z]{2}\d{2}').hasMatch(account);
  return [
    if (account.isEmpty)
      VendorProblem.noAccount
    else if (iban && !ibanValid(account))
      VendorProblem.badIban
    else if (!iban && !RegExp(r'^[A-Z0-9]{5,34}$').hasMatch(account))
      VendorProblem.badAccount,
    if (bic.isNotEmpty && !RegExp(r'^[A-Z]{4}[A-Z]{2}[A-Z0-9]{2}([A-Z0-9]{3})?$').hasMatch(bic)) VendorProblem.badBic,
  ];
}

/// Same rules as odooVendors.js `checkVendor`.
List<VendorProblem> vendorProblems(VendorDraft v) {
  final saudi = v.country == 'SA';
  final vat = saudi ? _digits(v.vat) : vendorId(v.vat);
  final cr = saudi ? _digits(v.cr) : vendorId(v.cr);
  return [
    if (v.name.trim().length < 2) VendorProblem.noName,
    if (vat.isNotEmpty && (saudi ? !RegExp(r'^3\d{13}3$').hasMatch(vat) : !RegExp(r'^[A-Z0-9]{5,20}$').hasMatch(vat))) VendorProblem.badVat,
    if (cr.isNotEmpty && (saudi ? !RegExp(r'^\d{10}$').hasMatch(cr) : !RegExp(r'^[A-Z0-9]{3,20}$').hasMatch(cr))) VendorProblem.badCr,
    ?vendorPhoneProblem(v.phone, v.country),
    ?vendorPhoneProblem(v.mobile, v.country, mobileOnly: true),
    if (v.email.trim().isNotEmpty && !vendorEmailValid(v.email)) VendorProblem.badEmail,
    ...vendorBankProblems(v.bank, v.country),
  ];
}

final _buyerProvider = Provider<bool>((ref) => ref.watch(erpAccessProvider).of(ErpArea.purchasing) == ErpLevel.all);

/// Vendors added from WPC, newest first.
final testVendorsProvider = StreamProvider<List<TestVendor>>((ref) {
  if (!ref.watch(_buyerProvider)) return Stream.value(const []);
  return _db.collection('erp_test_vendors').snapshots().map((s) {
    final list = [for (final d in s.docs) if (d.data()['gone'] != true) TestVendor({...d.data(), 'id': int.tryParse(d.id) ?? 0})];
    return list..sort((a, b) => b.id.compareTo(a.id));
  });
});

// --- Vendor bills ---------------------------------------------------------------------

/// Storage folder of files added to vendor bills (= storage.rules, functions BILL_FILES_FOLDER).
const billFilesFolder = 'erp_bill_files';

/// One line of the bill form. [poLineId] = a line of the bill's purchase
/// order; [lineId] = a saved line (editing a draft).
class BillLineDraft {
  const BillLineDraft({this.poLineId, this.fromLineId, this.lineId, this.productId, this.description = '', required this.qty, required this.price});

  /// [fromLineId] = a line of the bill a credit note reverses.
  final int? poLineId, fromLineId, lineId, productId;
  final String description;
  final double qty;
  final double? price;

  Map<String, Object?> toMap() => {
        if (poLineId != null) 'poLineId': poLineId,
        if (fromLineId != null) 'fromLineId': fromLineId,
        if (lineId != null) 'lineId': lineId,
        if (productId != null) 'productId': productId,
        if (description.trim().isNotEmpty) 'description': description.trim(),
        'qty': qty,
        'price': price,
      };
}

enum BillProblem { noVendor, noCompany, noDate, dueBeforeBill, noLines, badQty, badPrice, noProduct }

/// Same rules as odooBills.js `checkBill` / `billCreateVals`. [lines] are the
/// lines that will be sent (order lines left at 0 are dropped before).
List<BillProblem> billProblems({
  required bool fromOrder,
  required int? vendorId,
  required int? companyId,
  required DateTime? billDate,
  DateTime? dueDate,
  required List<BillLineDraft> lines,
}) =>
    [
      if (!fromOrder && (vendorId == null || vendorId <= 0)) BillProblem.noVendor,
      if (!fromOrder && companyId != 1 && companyId != 4) BillProblem.noCompany,
      if (billDate == null) BillProblem.noDate,
      if (billDate != null && dueDate != null && dueDate.isBefore(billDate)) BillProblem.dueBeforeBill,
      if (lines.isEmpty) BillProblem.noLines,
      if (lines.any((l) => !(l.qty > 0))) BillProblem.badQty,
      if (lines.any((l) => l.price == null || l.price! < 0)) BillProblem.badPrice,
      if (lines.any((l) => l.poLineId == null && l.fromLineId == null && l.lineId == null && l.productId == null && l.description.trim().isEmpty))
        BillProblem.noProduct,
    ];

/// The order's product lines with what Odoo still expects to bill
/// (`toBill`), at the order price: where a new bill from a PO starts.
List<({ErpPurchaseLine line, double qty})> billStartLines(ErpPurchaseOrder o) => [
      for (final l in o.lines)
        if (l.isProduct && l.lineId != null) (line: l, qty: l.toBill > 0 ? l.toBill : 0),
    ];

/// Where a credit note from a PO starts: lines billed more than received
/// (Odoo's qty to bill below 0, e.g. after a return to the supplier), at that
/// quantity; the others at 0.
List<({ErpPurchaseLine line, double qty})> refundStartLines(ErpPurchaseOrder o) => [
      for (final l in o.lines)
        if (l.isProduct && l.lineId != null) (line: l, qty: l.toBill < 0 ? -l.toBill : 0),
    ];

/// Whether the order has something to credit (billed more than received).
bool orderNeedsCreditNote(ErpPurchaseOrder o) => o.lines.any((l) => l.isProduct && l.lineId != null && l.toBill < -1e-9);

/// Whether [qty] bills more of [l] than Odoo expects (received / ordered −
/// billed): allowed, but the form asks first.
bool billsTooMuch(ErpPurchaseLine l, double qty) => qty > l.toBill + 1e-9;

/// What may be done with a test bill now (= odooBills.js `billStateAllows`).
/// [creditNote] = a confirmed bill (not a credit note) can get one.
({bool edit, bool post, bool cancel, bool toDraft, bool creditNote}) billActions(String state, String paymentState, {bool refund = false}) => (
      edit: state == 'draft',
      post: state == 'draft',
      cancel: state == 'draft',
      toDraft: (state == 'posted' && (paymentState.isEmpty || paymentState == 'not_paid' || paymentState == 'invoicing_legacy')) ||
          state == 'cancel',
      creditNote: state == 'posted' && !refund,
    );

/// Credit notes of [billId] among [all] test bills.
List<ErpVendorBill> creditNotesOf(int billId, List<ErpVendorBill> all) =>
    [for (final b in all) if (b.refund && b.reversedId == billId && !b.isCancelled) b];

/// What of each line of a bill is still free to credit: its qty minus what
/// its (not cancelled) credit notes already took — matched by the line text,
/// which a credit note from WPC copies. [billLines] = the bill's lines,
/// [noteLines] = the lines of every credit note of it.
Map<int, double> creditLeft(List<OdooLine> billLines, List<OdooLine> noteLines) {
  String key(OdooLine l) => l.description.isNotEmpty ? l.description : l.name;
  final taken = <String, double>{};
  for (final l in noteLines) {
    taken[key(l)] = (taken[key(l)] ?? 0) + l.qty;
  }
  final out = <int, double>{};
  for (final l in billLines) {
    if (l.lineId == null || !l.isProduct) continue;
    final t = taken[key(l)] ?? 0;
    final use = t < l.qty ? t : l.qty;
    taken[key(l)] = t - use;
    out[l.lineId!] = l.qty - use;
  }
  return out;
}

/// The lines of every (not cancelled) credit note of test bill [billId].
final creditNoteLinesProvider = FutureProvider.autoDispose.family<List<OdooLine>, int>((ref, billId) async {
  final notes = creditNotesOf(billId, await ref.watch(testBillsProvider.future));
  final out = <OdooLine>[];
  for (final n in notes) {
    final d = await _db.doc('erp_test_vendor_bill_lines/${n.id}').get();
    for (final l in d.data()?['lines'] as List? ?? const []) {
      if (l is Map) out.add(OdooLine(Map<String, Object?>.from(l)));
    }
  }
  return out;
});

// --- Payment terms ------------------------------------------------------------------

/// A payment term of the test database (per company in Odoo).
class PaymentTerm {
  const PaymentTerm(this.id, this.name, this.companyId);
  final int id;
  final String name;

  /// null = shared by every company.
  final int? companyId;
}

/// Odoo's payment terms (test DB), read once a session.
final testPaymentTermsProvider = FutureProvider<List<PaymentTerm>>((ref) async {
  final res = await FirebaseFunctions.instance.httpsCallable('odooTestPaymentTerms').call<Map<String, dynamic>>();
  return [
    for (final t in (res.data['terms'] as List? ?? const []))
      if (t is Map) PaymentTerm((t['id'] as num).toInt(), '${t['name'] ?? ''}', (t['companyId'] as num?)?.toInt()),
  ];
});

/// The terms a vendor can get for [companyId].
List<PaymentTerm> termsOfCompany(List<PaymentTerm> all, int companyId) =>
    [for (final t in all) if (t.companyId == null || t.companyId == companyId) t];

/// Every test vendor bill (WPC-made, and those of test POs read from Odoo), newest first.
final testBillsProvider = StreamProvider<List<ErpVendorBill>>((ref) {
  if (!ref.watch(_buyerProvider)) return Stream.value(const []);
  return _db.collection('erp_test_vendor_bills').snapshots().map((s) {
    final list = [
      for (final d in s.docs)
        if (d.data()['gone'] != true) ErpVendorBill({...d.data(), 'id': int.tryParse(d.id) ?? 0}),
    ];
    return list..sort((a, b) => b.id.compareTo(a.id));
  });
});

String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
