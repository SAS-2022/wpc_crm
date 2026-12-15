import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_user.dart';
import '../../../core/erp_access.dart';
import '../erp_access_providers.dart';
import '../../clients/clients_repository.dart';
import '../../users/users_repository.dart';
import 'erp_accounting.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;


Map<String, Object?> _withId(DocumentSnapshot<Map<String, dynamic>> d) => {...?d.data(), 'id': int.tryParse(d.id) ?? 0};

/// Every mirrored customer invoice / credit note header (~7,800; no lines).
final erpInvoicesProvider = StreamProvider<List<ErpInvoice>>((ref) {
  final q = erpQuery(ref, 'erp_invoices');
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => [for (final d in s.docs) ErpInvoice(_withId(d))]);
});

/// One invoice with its lines.
final erpInvoiceProvider = StreamProvider.family<ErpInvoice?, int>((ref, id) {
  if (!erpCanRead(ref, 'erp_invoices')) return Stream.value(null);
  return _db.doc('erp_invoices/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final lines = await _db.doc('erp_invoice_lines/$id').get();
    return ErpInvoice(_withId(s)).withLines(lines.data()?['lines'] as List? ?? const []);
  });
});

/// Every mirrored customer payment (~6,500).
final erpPaymentsProvider = StreamProvider<List<ErpPayment>>((ref) {
  final q = erpQuery(ref, 'erp_payments');
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => [for (final d in s.docs) ErpPayment(_withId(d))]);
});

final erpPaymentProvider = StreamProvider.family<ErpPayment?, int>((ref, id) {
  if (!erpCanRead(ref, 'erp_payments')) return Stream.value(null);
  return _db.doc('erp_payments/$id').snapshots().map((s) => s.exists ? ErpPayment(_withId(s)) : null);
});

/// Payments matched to one invoice (invoice page tab).
final erpInvoicePaymentsProvider = StreamProvider.family<List<ErpPayment>, int>((ref, invoiceId) {
  int byDay(ErpPayment a, ErpPayment b) => (a.day ?? DateTime(0)).compareTo(b.day ?? DateTime(0));
  // Own / team: a query can't have two array-contains, so filter the person's payments.
  if (erpLevelFor(ref.watch(erpAccessProvider), 'erp_payments') != ErpLevel.all) {
    return Stream.value([
      for (final p in ref.watch(erpPaymentsProvider).value ?? const <ErpPayment>[])
        if (p.invoices.any((i) => i.id == invoiceId)) p,
    ]..sort(byDay));
  }
  return _db.collection('erp_payments').where('invoiceIds', arrayContains: invoiceId).snapshots().map(
        (s) => [for (final d in s.docs) ErpPayment(_withId(d))]..sort(byDay),
      );
});

/// Open receivable items (~1,400; paid ones are `gone`).
final erpReceivablesProvider = StreamProvider<List<ErpReceivable>>((ref) {
  final q = erpQuery(ref, 'erp_receivables', (q) => q.where('gone', isEqualTo: false));
  if (q == null) return Stream.value(const []);
  return q.snapshots().map(
        (s) => [for (final d in s.docs) ErpReceivable(_withId(d))],
      );
});

/// The order an invoice came from (by its number), for "Open order".
final erpOrderIdByNameProvider = FutureProvider.family<int?, String>((ref, name) async {
  final q = name.isEmpty ? null : erpQuery(ref, 'erp_sale_orders', (q) => q.where('name', isEqualTo: name));
  if (q == null) return null;
  final s = await q.limit(1).get();
  return s.docs.isEmpty ? null : int.tryParse(s.docs.first.id);
});

/// CRM salesperson name of a client id (null when not readable / none).
final clientOwnerNameProvider = Provider<String? Function(String clientId)>((ref) {
  final clients = ref.watch(allClientsProvider).value ?? const [];
  final names = {for (final u in ref.watch(usersProvider).value ?? const <AppUser>[]) u.id: u.name};
  final owner = {for (final c in clients) if (c.assignedTo != null) c.id: names[c.assignedTo]};
  return (id) => owner[id];
});

/// When invoices / payments / open items last changed in the mirror.
final erpAccountingMetaProvider = StreamProvider<({DateTime? invoices, DateTime? payments, DateTime? receivables})>((ref) {
  if (!erpCanRead(ref, 'erp_meta')) return Stream.value((invoices: null, payments: null, receivables: null));
  DateTime? at(Object? v) => v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;
  return _db.doc('erp_meta/accounting').snapshots().map((s) {
    final d = s.data();
    return (invoices: at(d?['invoicesAt']), payments: at(d?['paymentsAt']), receivables: at(d?['receivablesAt']));
  });
});

/// Odoo's PDF of an invoice: (file name, bytes), or null when it has no
/// portal link yet.
Future<(String, Uint8List)?> fetchOdooInvoicePdf(int invoiceId) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooInvoicePdf', options: HttpsCallableOptions(timeout: const Duration(minutes: 1)))
      .call<Object?>({'invoiceId': invoiceId});
  final d = res.data is Map ? (res.data as Map).map((k, v) => MapEntry('$k', v)) : const <String, Object?>{};
  if (d['missing'] == true || d['base64'] is! String) return null;
  return ('${d['name'] ?? 'invoice.pdf'}', base64Decode(d['base64'] as String));
}
