import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/erp_access.dart';
import '../erp_access_providers.dart';
import 'erp_purchase.dart';

// Vendor payments written from WPC on the Odoo TEST copy (ERP phase 2,
// Purchasing, 2026-12-19, user: "paying vendors we are already doing that on
// odoo, try to follow the same process"). Like Odoo: "Pay" on confirmed bills
// (register-payment: journal, date, amount, memo; a smaller amount keeps the
// rest open) or a payment without a bill ("on account"). Odoo keeps payments
// in its audit trail, so a payment can't be taken back from WPC. Queue
// `odoo_commands` kind payment.create, run by `odooCommandCreated`; read back
// into `erp_test_vendor_payments`. Server checks:
// functions/odooVendorPayments.js. Tested in test/erp_landed_test.dart.

FirebaseFirestore get _db => FirebaseFirestore.instance;

String _str(Object? v) => v is String ? v : '';
int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
double _num(Object? v) => v is num ? v.toDouble() : 0;
DateTime? _day(Object? v) => v is String && v.length >= 10 ? DateTime.tryParse(v.substring(0, 10)) : null;

/// A payment to a vendor made from WPC (test copy).
class ErpVendorPayment {
  ErpVendorPayment(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        state = _str(m['state']),
        amount = _num(m['amount']),
        currency = _str(m['currency']).isEmpty ? 'SAR' : _str(m['currency']),
        day = _day(m['day']),
        journal = _str(m['journal']),
        method = _str(m['method']),
        memo = _str(m['memo']),
        vendor = _str(m['vendor']),
        vendorId = _int(m['vendorId']),
        company = _str(m['company']),
        companyId = _int(m['companyId']),
        billIds = [for (final x in (m['billIds'] as List? ?? const [])) if (x is num) x.toInt()],
        billNames = [for (final x in (m['billNames'] as List? ?? const [])) if (x is String) x],
        createdBy = _str(m['createdBy']),
        gone = m['gone'] == true;

  final int id;
  final String name, state, currency, journal, method, memo, vendor, company, createdBy;
  final double amount;
  final DateTime? day;
  final int? vendorId, companyId;
  final List<int> billIds;
  final List<String> billNames;
  final bool gone;

  /// Not matched to a bill (yet): paid "on account".
  bool get onAccount => billIds.isEmpty;
}

/// A bank / cash journal of the test copy that vendors are paid from.
class PayJournal {
  const PayJournal(this.id, this.name, this.type, this.companyId, {this.currency});
  final int id;
  final String name, type;
  final int? companyId;

  /// null = the company's currency (pays any bill currency at Odoo's rate).
  final String? currency;
}

/// The journals [companyId] pays from in [currency] (a journal with its own
/// currency only pays bills in that currency).
List<PayJournal> journalsFor(List<PayJournal> all, int? companyId, {String? currency}) => [
      for (final j in all)
        if (j.companyId == companyId && (j.currency == null || currency == null || j.currency == currency)) j,
    ];

/// What stops a payment from being sent.
enum PayProblem { noJournal, noAmount, overDue, noVendor }

List<PayProblem> payProblems({required int? journalId, required double? amount, double? due, bool needsVendor = false, int? vendorId}) => [
      if (needsVendor && vendorId == null) PayProblem.noVendor,
      if (journalId == null) PayProblem.noJournal,
      if (amount == null || amount <= 0) PayProblem.noAmount,
      if (amount != null && due != null && amount > due + 0.005) PayProblem.overDue,
    ];

/// Whether a test bill gets the "Pay" button.
bool billPayable(ErpVendorBill b) => !b.gone && !b.refund && b.isPosted && b.residual >= 0.005 && !['paid', 'in_payment', 'reversed'].contains(b.paymentState);

// --- Data -------------------------------------------------------------------------------

final _buyerProvider = Provider<bool>((ref) => ref.watch(erpAccessProvider).of(ErpArea.purchasing) == ErpLevel.all);

/// Bank / cash journals of the test copy, read once a session.
final payJournalsProvider = FutureProvider<List<PayJournal>>((ref) async {
  final res = await FirebaseFunctions.instance.httpsCallable('odooTestPayJournals').call<Map<String, dynamic>>();
  return [
    for (final j in (res.data['journals'] as List? ?? const []))
      if (j is Map)
        PayJournal((j['id'] as num).toInt(), '${j['name'] ?? ''}', '${j['type'] ?? ''}', (j['companyId'] as num?)?.toInt(),
            currency: j['currency'] is String ? j['currency'] as String : null),
  ];
});

/// Payments made from WPC on the test copy, newest first.
final testVendorPaymentsProvider = StreamProvider<List<ErpVendorPayment>>((ref) {
  if (!ref.watch(_buyerProvider)) return Stream.value(const []);
  return _db.collection('erp_test_vendor_payments').snapshots().map((s) => [
        for (final d in s.docs)
          if (d.data()['gone'] != true) ErpVendorPayment({...d.data(), 'id': int.tryParse(d.id) ?? 0}),
      ]..sort((a, b) => b.id.compareTo(a.id)));
});

final testVendorPaymentProvider = StreamProvider.family<ErpVendorPayment?, int>((ref, id) {
  if (!ref.watch(_buyerProvider)) return Stream.value(null);
  return _db
      .doc('erp_test_vendor_payments/$id')
      .snapshots()
      .map((s) => s.exists ? ErpVendorPayment({...?s.data(), 'id': int.tryParse(s.id) ?? 0}) : null);
});
