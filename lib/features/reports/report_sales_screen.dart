import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_user.dart';
import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../clients/clients_repository.dart';
import '../erp/kit/erp_format.dart';
import '../erp/kit/erp_list_view.dart';
import '../erp/kit/erp_spec.dart';
import '../home/stats.dart';
import '../users/users_repository.dart';
import 'report_ranking.dart' show dayKey;
import 'sales_credit.dart';

/// Facet value of sales that count for nobody.
const noOneSales = 'none';

String reportSalesPath(StatsRange r, {String? who}) =>
    '/reports/sales?from=${dayKey(r.start)}&to=${dayKey(r.end)}${who == null ? '' : '&who=$who'}';

ErpListSpec<SaleCredit> saleCreditSpec(
  AppLocalizations l10n, {
  required String Function(String uid) nameOf,
  required String Function(double) money,
  required String Function(DateTime?) day,
}) {
  String owner(SaleCredit c) => c.ownerId == null ? l10n.rsNobody : nameOf(c.ownerId!);
  String odoo(SaleCredit c) => c.order.salesperson.isEmpty ? l10n.rsNobody : c.order.salesperson;
  String client(SaleCredit c) => c.client?.name ?? c.order.customer;
  ErpStatus status(SaleCredit c) => switch (c.issue) {
        null => ErpStatus(l10n.rsSame, ErpTone.done),
        CreditIssue.otherInOdoo => ErpStatus(l10n.rsDifferent, ErpTone.waiting),
        CreditIssue.noOwner => ErpStatus(l10n.rsNoOwner, ErpTone.danger),
        CreditIssue.noClient => ErpStatus(l10n.rsNoClient, ErpTone.danger),
      };
  return ErpListSpec<SaleCredit>(
    id: 'report_sales',
    searchHint: l10n.erpSearchSales,
    search: (c) => [c.order.name, client(c), c.order.customer, odoo(c), owner(c)].join(' '),
    title: (c) => c.order.name,
    amount: (c) => money(c.order.untaxed),
    cardLines: (c) => [
      '${client(c)} · ${day(c.order.date)}',
      '${l10n.rsCrmSalesperson}: ${owner(c)}',
      '${l10n.rsOdooSalesperson}: ${odoo(c)}',
    ],
    statuses: (c) => [status(c)],
    defaultSort: const ErpSort('date'),
    emptyText: l10n.odooNoOrders,
    facets: [
      ErpFacet(
        id: 'crm',
        label: l10n.rsCrmSalesperson,
        values: (c) => [c.ownerId ?? noOneSales],
        valueLabel: (v) => v == noOneSales ? l10n.rsNobody : nameOf(v),
      ),
      ErpFacet(id: 'odoo', label: l10n.rsOdooSalesperson, values: (c) => [odoo(c)]),
    ],
    filters: [ErpFilter(id: 'issues', label: l10n.rsIssuesCount, test: (c) => c.issue != null)],
    columns: [
      ErpColumn(id: 'number', label: l10n.erpColNumber, value: (c) => c.order.name, width: 100, bold: true),
      ErpColumn(id: 'date', label: l10n.odooColDate, value: (c) => c.order.date, kind: ErpKind.date, width: 105),
      ErpColumn(
        id: 'client',
        label: l10n.erpColCustomer,
        value: client,
        secondary: (c) => client(c) == c.order.customer ? '' : c.order.customer,
      ),
      ErpColumn(id: 'crm', label: l10n.rsCrmSalesperson, value: owner, width: 170),
      ErpColumn(id: 'odoo', label: l10n.rsOdooSalesperson, value: odoo, width: 170),
      ErpColumn(id: 'status', label: l10n.erpColStatus, value: (c) => c.issue?.index ?? -1, kind: ErpKind.status, width: 190),
      ErpColumn(
        id: 'untaxed',
        label: l10n.odooUntaxed,
        value: (c) => c.order.untaxed,
        kind: ErpKind.money,
        width: 130,
        total: true,
        bold: true,
      ),
    ],
  );
}

/// Reports → the warning beside a person: the period's sales orders with the
/// salesperson in WPC and in Odoo (`/reports/sales?from=&to=&who=`).
class ReportSalesScreen extends ConsumerWidget {
  const ReportSalesScreen({super.key, required this.range, this.who});

  final StatsRange range;

  /// A salesperson's uid, [noOneSales], or null = everyone.
  final String? who;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(reportOrdersProvider(range.months.join(',')));
    final clients = ref.watch(allClientsProvider);
    final users = ref.watch(usersProvider).value ?? const <AppUser>[];
    final names = {for (final u in users) u.id: u.name};
    Widget body() {
      if (!ref.watch(reportSalesVisibleProvider)) return Center(child: Text(l10n.rsNoAccess));
      final error = orders.error ?? clients.error;
      if (error != null) return Center(child: Text(l10n.errorWithMessage('$error')));
      if (!orders.hasValue || !clients.hasValue || users.isEmpty) return const Center(child: CircularProgressIndicator());
      return ErpListView<SaleCredit>(
        spec: saleCreditSpec(
          l10n,
          nameOf: (id) => names[id] ?? l10n.deletedUser,
          money: (v) => erpMoney(context, v),
          day: (d) => erpDay(context, d),
        ),
        items: creditSales(orders: orders.value!, clients: clients.value ?? const <Client>[], users: users, range: range),
        initialView: ErpView(
          filters: const {'issues'},
          facets: {
            if (who != null) 'crm': {who!},
          },
        ),
        onOpen: (c) => context.push('/erp/sales/orders/${c.order.id}'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.rsTitle} · ${erpDay(context, range.start)} – ${erpDay(context, range.end)}'),
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: Text(l10n.rsHelp)),
        Expanded(child: body()),
      ]),
    );
  }
}
