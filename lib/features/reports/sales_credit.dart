import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_user.dart';
import '../clients/client.dart';
import '../erp/erp_access_providers.dart';
import '../home/stats.dart';
import '../odoo/odoo_client_data.dart';

// Whose sale an Odoo order is (2026-12-26, user): the WPC CRM salesperson of
// its client, whatever name the order has in Odoo.

enum CreditIssue {
  /// Odoo has another salesperson (or none, or one not linked to the app).
  otherInOdoo,

  /// The client has no salesperson in WPC.
  noOwner,

  /// The order's customer isn't linked to a WPC client.
  noClient,
}

class SaleCredit {
  const SaleCredit({required this.order, this.client, this.ownerId, this.odooUserId, this.issue});

  final OdooOrder order;
  final Client? client;

  /// WPC salesperson the sale counts for; null = nobody.
  final String? ownerId;

  /// The app user behind the order's Odoo salesperson, when linked.
  final String? odooUserId;
  final CreditIssue? issue;
}

/// The client's salesperson at [at]: a later move to someone else doesn't
/// take earlier orders along. A client that had nobody then counts for the
/// first person it was given to.
String? ownerAt(Client c, DateTime? at) {
  if (at == null) return c.assignedTo;
  final moves = [for (final t in c.transfers) if (t.at != null) t]..sort((a, b) => a.at!.compareTo(b.at!));
  for (final t in moves) {
    if (t.at!.isAfter(at) && t.fromId != null) return t.fromId;
  }
  return c.assignedTo;
}

/// Confirmed orders of [range] with who they count for. [clients]: every
/// client (also hidden); an order linked to a merged client follows the one
/// that was kept.
List<SaleCredit> creditSales({
  required Iterable<OdooOrder> orders,
  required Iterable<Client> clients,
  required Iterable<AppUser> users,
  required StatsRange range,
}) {
  final byId = <String, Client>{
    for (final c in clients)
      for (final m in c.mergedFrom) m.id: c,
  };
  for (final c in clients) {
    byId[c.id] = c;
  }
  final byOdoo = {for (final u in users) if (u.odooUserId != null) u.odooUserId!: u.id};
  return [
    for (final o in orders)
      if (!o.gone && (o.state == 'sale' || o.state == 'done') && o.date != null && range.contains(o.date!))
        () {
          final client = byId[o.clientId];
          final owner = client == null ? null : ownerAt(client, o.date);
          final seller = byOdoo[o.salespersonId];
          return SaleCredit(
            order: o,
            client: client,
            ownerId: owner,
            odooUserId: seller,
            issue: client == null
                ? CreditIssue.noClient
                : owner == null
                    ? CreditIssue.noOwner
                    : seller != owner
                        ? CreditIssue.otherInOdoo
                        : null,
          );
        }(),
  ];
}

/// A person's sales in the period.
class PersonSales {
  const PersonSales({this.orders = 0, this.value = 0, this.otherOrders = 0, this.otherValue = 0});

  final int orders;

  /// SAR before VAT.
  final double value;

  /// Of which under another name in Odoo.
  final int otherOrders;
  final double otherValue;
}

PersonSales salesOf(Iterable<SaleCredit> credits, String? uid) {
  final mine = credits.where((c) => c.ownerId == uid);
  final other = mine.where((c) => c.issue != null);
  double sum(Iterable<SaleCredit> l) => l.fold(0.0, (s, c) => s + c.order.untaxed);
  return PersonSales(orders: mine.length, value: sum(mine), otherOrders: other.length, otherValue: sum(other));
}

/// Whether the signed-in person may see sales orders at all.
final reportSalesVisibleProvider = Provider<bool>((ref) => erpCanRead(ref, 'erp_sale_orders'));

/// Orders of the months ('yyyy-MM', comma-separated) within the person's
/// Sales level.
final reportOrdersProvider = StreamProvider.autoDispose.family<List<OdooOrder>, String>((ref, months) {
  final list = months.split(',');
  // Firestore takes 30 values; a longer period reads all.
  final q = erpQuery(ref, 'erp_sale_orders', list.length > 30 ? null : (q) => q.where('month', whereIn: list));
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => [for (final d in s.docs) OdooOrder(d.data())]);
});
