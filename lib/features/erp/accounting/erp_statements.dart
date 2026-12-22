import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../kit/erp_spec.dart';
import '../purchase/erp_purchase.dart';
import 'erp_accounting.dart';

// Statements of account for customers and suppliers (2026-12-14, user;
// developer only like all Odoo): Accounting → Statements lists every partner
// with invoices / bills in the mirror; a statement is read from Odoo when
// opened (callable `odooPartnerStatement`, functions/odooStatement.js).

enum StatementKind {
  customer('customer'),
  vendor('vendor');

  const StatementKind(this.value);
  final String value;

  static StatementKind of(String? v) => v == 'vendor' || v == 'v' ? vendor : customer;
  String get short => this == vendor ? 'v' : 'c';
}

/// One customer / supplier on the Statements list.
class StatementPartner {
  StatementPartner({
    required this.kind,
    required this.id,
    required this.name,
    this.due = 0,
    this.overdue = 0,
    this.documents = 0,
    this.last,
  });

  final StatementKind kind;
  final int id;
  final String name;

  /// Open balance: customers owe us / we owe the supplier (SAR).
  final double due, overdue;

  /// Invoices / credit notes (customers) or bills / refunds (suppliers).
  final int documents;
  final DateTime? last;
}

class _Acc {
  _Acc(this.name);
  String name;
  double due = 0, overdue = 0;
  int documents = 0;
  DateTime? last;
  void seen(DateTime? d) {
    if (d != null && (last == null || d.isAfter(last!))) last = d;
  }
}

/// Customers with posted invoices / credit notes or open receivable items.
List<StatementPartner> customerStatementPartners(List<ErpInvoice> invoices, List<CustomerAging> aging) {
  final acc = <int, _Acc>{};
  for (final i in invoices) {
    if (i.gone || i.customerId == null || i.state != 'posted') continue;
    final a = acc.putIfAbsent(i.customerId!, () => _Acc(i.customer.isEmpty ? i.contact : i.customer));
    a.documents++;
    a.seen(i.day);
  }
  for (final r in aging) {
    if (r.customerId == null) continue;
    final a = acc.putIfAbsent(r.customerId!, () => _Acc(r.customer));
    if (a.name.isEmpty) a.name = r.customer;
    a.due += r.total;
    a.overdue += r.overdue;
  }
  return _rows(StatementKind.customer, acc);
}

/// Suppliers with posted vendor bills / refunds or confirmed purchase orders.
List<StatementPartner> vendorStatementPartners(List<ErpVendorBill> bills, List<ErpPurchaseOrder> orders, DateTime today) {
  final acc = <int, _Acc>{};
  for (final b in bills) {
    if (b.gone || b.vendorId == null || !b.isPosted) continue;
    final a = acc.putIfAbsent(b.vendorId!, () => _Acc(b.vendor.isEmpty ? b.contact : b.vendor));
    a.documents++;
    a.seen(b.day);
    a.due += b.owedSar;
    if (b.overdueOn(today)) a.overdue += b.residualSar;
  }
  for (final o in orders) {
    if (o.gone || o.vendorId == null || !o.isConfirmed) continue;
    final a = acc.putIfAbsent(o.vendorId!, () => _Acc(o.vendor.isEmpty ? o.contact : o.vendor));
    a.seen(o.day);
  }
  return _rows(StatementKind.vendor, acc);
}

List<StatementPartner> _rows(StatementKind kind, Map<int, _Acc> acc) {
  double r2(double v) => (v * 100).roundToDouble() / 100;
  return [
    for (final MapEntry(key: id, value: a) in acc.entries)
      StatementPartner(kind: kind, id: id, name: a.name, due: r2(a.due), overdue: r2(a.overdue), documents: a.documents, last: a.last),
  ]..sort((x, y) => x.name.toLowerCase().compareTo(y.name.toLowerCase()));
}

ErpListSpec<StatementPartner> statementPartnerSpec(
  AppLocalizations l10n,
  StatementKind kind, {
  required String Function(double v) money,
  required String Function(DateTime? d) day,
}) =>
    ErpListSpec<StatementPartner>(
      id: 'erp_statements_${kind.value}',
      model: 'res.partner',
      searchHint: kind == StatementKind.vendor ? l10n.erpSearchVendors : l10n.erpSearchCustomers,
      search: (p) => p.name,
      defaultSort: const ErpSort('due'),
      emptyText: l10n.erpNothingHere,
      title: (p) => p.name,
      amount: (p) => money(p.due),
      cardLines: (p) => [
        [if (p.last != null) l10n.erpLastActivity(day(p.last)), if (p.overdue > 0.005) '${l10n.odooOverdue} ${money(p.overdue)}'].join(' · '),
      ],
      statuses: (p) => [if (p.overdue > 0.005) ErpStatus(l10n.odooOverdue, ErpTone.danger)],
      columns: [
        ErpColumn(id: 'name', label: kind == StatementKind.vendor ? l10n.erpColVendor : l10n.erpColCustomer, value: (p) => p.name, bold: true),
        ErpColumn(id: 'last', label: l10n.erpColLastActivity, value: (p) => p.last, kind: ErpKind.date, width: 130),
        ErpColumn(
          id: 'documents',
          label: kind == StatementKind.vendor ? l10n.erpVendorBills : l10n.erpInvoices,
          value: (p) => p.documents,
          kind: ErpKind.qty,
          width: 110,
        ),
        ErpColumn(
          id: 'overdue',
          label: l10n.odooOverdue,
          value: (p) => p.overdue > 0.005 ? p.overdue : null,
          kind: ErpKind.money,
          width: 140,
          total: true,
          tone: (p) => p.overdue > 0.005 ? ErpTone.danger : null,
        ),
        ErpColumn(
          id: 'due',
          label: kind == StatementKind.vendor ? l10n.erpColOwedSar : l10n.erpColOpenBalance,
          value: (p) => p.due.abs() > 0.005 ? p.due : null,
          kind: ErpKind.money,
          width: 150,
          total: true,
          bold: true,
        ),
      ],
      filters: [
        ErpFilter(id: 'open', label: l10n.erpOpenBalanceCount, test: (p) => p.due.abs() > 0.005),
        ErpFilter(id: 'overdue', label: l10n.erpOverdueCount, test: (p) => p.overdue > 0.005),
      ],
    );

/// A statement read from Odoo (server shape of functions/odooStatement.js).
class ErpStatement {
  ErpStatement(Map<String, Object?> m)
      : kind = StatementKind.of('${m['kind']}'),
        partnerId = _int(_map(m['partner'])['id']),
        name = '${_map(m['partner'])['name'] ?? ''}',
        vat = '${_map(m['partner'])['vat'] ?? ''}',
        paymentTerm = '${_map(m['partner'])['paymentTerm'] ?? ''}',
        balance = _num(_map(m['summary'])['balance']),
        due = _num(_map(m['summary'])['due']),
        overdue = _num(_map(m['summary'])['overdue']),
        ledger = [for (final l in (m['ledger'] as List? ?? const [])) if (l is Map) OdooLedgerRow(_map(l))];

  final StatementKind kind;
  final int? partnerId;
  final String name, vat, paymentTerm;
  final double balance, due, overdue;
  final List<OdooLedgerRow> ledger;
}

Map<String, Object?> _map(Object? v) => v is Map ? v.map((k, x) => MapEntry('$k', x)) : const {};
double _num(Object? v) => v is num ? v.toDouble() : 0;
int? _int(Object? v) => v is num ? v.toInt() : null;

/// Read from Odoo when a statement opens; kept for the session (refresh
/// re-reads: `ref.invalidate`).
final erpStatementProvider = FutureProvider.family<ErpStatement, (StatementKind, int)>((ref, key) => fetchErpStatement(key.$1, key.$2));

/// Reads the statement from Odoo now.
Future<ErpStatement> fetchErpStatement(StatementKind kind, int partnerId) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooPartnerStatement', options: HttpsCallableOptions(timeout: const Duration(minutes: 2)))
      .call<Object?>({'partnerId': partnerId, 'kind': kind.value});
  // Round-trip through JSON: the callable hands back nested maps of Object?.
  return ErpStatement(_map(jsonDecode(jsonEncode(res.data))));
}
