import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/erp_access.dart';
import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../../odoo/statement_view.dart';
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../kit/erp_spec.dart';
import '../purchase/erp_purchase_repository.dart';
import 'erp_accounting.dart';
import 'erp_accounting_repository.dart';
import 'erp_statements.dart';

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// Accounting → Statements: customers | suppliers, open balances from the
/// mirror; tap = the partner's statement read from Odoo.
class ErpStatementsScreen extends ConsumerWidget {
  const ErpStatementsScreen({super.key, this.kind = StatementKind.customer, this.filter, this.query = ''});
  final StatementKind kind;
  final String? filter;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Customers need Accounting, suppliers Purchasing (ERP access).
    final access = ref.watch(erpAccessProvider);
    final kinds = [
      if (access.can(ErpArea.accounting)) StatementKind.customer,
      if (access.can(ErpArea.purchasing)) StatementKind.vendor,
    ];
    final kind = kinds.contains(this.kind) || kinds.isEmpty ? this.kind : kinds.first;
    final vendor = kind == StatementKind.vendor;
    final AsyncValue<Object> source = vendor ? ref.watch(erpVendorBillsProvider) : ref.watch(erpInvoicesProvider);
    final rows = vendor
        ? vendorStatementPartners(
            ref.watch(erpVendorBillsProvider).value ?? const [], ref.watch(erpPurchaseOrdersProvider).value ?? const [], _today())
        : customerStatementPartners(
            ref.watch(erpInvoicesProvider).value ?? const [],
            customerAging(ref.watch(erpReceivablesProvider).value ?? const [], _today(), ownerOf: ref.watch(clientOwnerNameProvider)),
          );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.erpStatements)),
      body: Column(children: [
        if (kinds.length > 1)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: SegmentedButton<StatementKind>(
            segments: [
              ButtonSegment(value: StatementKind.customer, icon: const Icon(Icons.store_outlined), label: Text(l10n.erpCustomers)),
              ButtonSegment(value: StatementKind.vendor, icon: const Icon(Icons.local_shipping_outlined), label: Text(l10n.erpSuppliers)),
            ],
            selected: {kind},
            onSelectionChanged: (s) => context.go('/erp/accounting/statements?k=${s.first.short}'),
          ),
        ),
        Expanded(
          child: source.isLoading && !source.hasValue
              ? const Center(child: CircularProgressIndicator())
              : ErpListView<StatementPartner>(
                  key: ValueKey('$kind$filter$query'),
                  spec: statementPartnerSpec(l10n, kind, money: (v) => erpMoney(context, v, 'SAR'), day: (d) => erpDay(context, d)),
                  items: rows,
                  initialView: ErpView(query: query, filters: {?filter}),
                  onOpen: (p) => context.push('/erp/accounting/statements/${kind.short}/${p.id}'),
                ),
        ),
      ]),
    );
  }
}

/// One partner's statement as a page.
class ErpPartnerStatementScreen extends ConsumerWidget {
  const ErpPartnerStatementScreen({super.key, required this.kind, required this.partnerId});
  final StatementKind kind;
  final int partnerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(erpStatementProvider((kind, partnerId))).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(s?.name.isNotEmpty == true ? '${l10n.erpStatement} · ${s!.name}' : l10n.erpStatement),
        actions: [
          IconButton(
            tooltip: l10n.erpReadOdooNow,
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(erpStatementProvider((kind, partnerId))),
          ),
          if (kind == StatementKind.vendor)
            IconButton(
              tooltip: l10n.erpOpenVendor,
              icon: const Icon(Icons.storefront_outlined),
              onPressed: () => context.push('/erp/purchase/vendors/$partnerId'),
            ),
        ],
      ),
      body: PartnerStatementBody(kind: kind, partnerId: partnerId),
    );
  }
}

/// Loads and shows a statement (also the Statement tab of the Purchasing
/// vendor page).
class PartnerStatementBody extends ConsumerWidget {
  const PartnerStatementBody({super.key, required this.kind, required this.partnerId});
  final StatementKind kind;
  final int partnerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = ref.watch(erpStatementProvider((kind, partnerId)));
    final s = v.value;
    if (s == null) {
      if (v.hasError) {
        return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(padding: const EdgeInsets.all(16), child: Text(l10n.odooFailed('${v.error}'), textAlign: TextAlign.center)),
            OutlinedButton(onPressed: () => ref.invalidate(erpStatementProvider((kind, partnerId))), child: Text(l10n.erpReadOdooNow)),
          ]),
        );
      }
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(l10n.erpReadingStatement, style: theme.textTheme.bodySmall),
        ]),
      );
    }
    final vendor = kind == StatementKind.vendor;
    String money(double x) => erpMoney(context, x, 'SAR');
    void open(OdooLedgerRow r) {
      final id = r.moveId;
      if (id == null) return;
      if (r.type == 'out_invoice' || r.type == 'out_refund') context.push('/erp/accounting/invoices/$id');
      if (r.type == 'in_invoice' || r.type == 'in_refund') context.push('/erp/purchase/bills/$id');
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        child: Wrap(spacing: 10, runSpacing: 10, children: [
          ErpTile(vendor ? l10n.erpWeOweThem : l10n.erpTheyOweUs, money(s.due)),
          ErpTile(l10n.odooOverdue, money(s.overdue), tone: s.overdue > 0.005 ? ErpTone.danger : null),
          if (s.paymentTerm.isNotEmpty) ErpTile(l10n.odooPaymentTerms, s.paymentTerm),
          if (s.vat.isNotEmpty) ErpTile(l10n.erpVatNumber, s.vat),
        ]),
      ),
      if (v.isLoading) const LinearProgressIndicator(minHeight: 2),
      Expanded(
        child: OdooStatementView(
          ledger: s.ledger,
          name: s.name,
          due: s.due,
          overdue: s.overdue,
          onOpen: open,
          whatsapp: !vendor,
        ),
      ),
    ]);
  }
}
