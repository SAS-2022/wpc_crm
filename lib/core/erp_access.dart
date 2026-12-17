import 'app_user.dart';

// ERP access per person (ERP plan step 8, 2026-12-15, user: "a place where I
// can set the role for each sales person and each user, controlled from WPC,
// as Odoo doesn't give me much control over each user"). Like Odoo's access
// rights per app, but set in WPC: `users/{uid}.erpAccess`
// {products, sales, stock, accounting, purchasing: 'none'|'own'|'team'|'all',
// costs: bool}, edited by the sales manager / GM on Settings → ERP access
// (`UsersRepository.setErpAccess`). Missing = none. The developer account sees
// everything. Same rules as `erpLevel()` in firestore.rules and `erpCaller` in
// functions/index.js.
//
// Own = documents whose client is the person's in WPC (clients.assignedTo) or
// whose Odoo salesperson is linked to them (users.odooUserId); team = also
// those of the sales execs whose KAM they are (`ownerIds` / `teamIds` on the
// mirror docs, functions/odooSync/owners.js).

enum ErpArea {
  /// Products + stock levels (the Products workspace).
  products('products', {ErpLevel.none, ErpLevel.all}),

  /// Quotations, orders, deliveries of those orders, Sales Report; Analytics needs all.
  sales('sales', {ErpLevel.none, ErpLevel.own, ErpLevel.team, ErpLevel.all}),

  /// Every delivery and receipt (warehouse people), without the orders.
  stock('stock', {ErpLevel.none, ErpLevel.all}),

  /// Customer invoices, payments, aging, statements, collections.
  accounting('accounting', {ErpLevel.none, ErpLevel.own, ErpLevel.team, ErpLevel.all}),

  /// Purchase orders, receipts, vendor bills, landed costs, vendors (vendor prices).
  purchasing('purchasing', {ErpLevel.none, ErpLevel.all});

  const ErpArea(this.key, this.levels);
  final String key;
  final Set<ErpLevel> levels;
}

enum ErpLevel {
  none('none'),
  own('own'),
  team('team'),
  all('all');

  const ErpLevel(this.value);
  final String value;

  static ErpLevel from(Object? v) => values.firstWhere((l) => l.value == v, orElse: () => none);

  bool operator >=(ErpLevel o) => index >= o.index;
}

class ErpAccess {
  const ErpAccess(this.levels, {this.costs = false, this.quotes = false, this.purchases = false, this.receives = false});

  static const none = ErpAccess({});
  static final full = ErpAccess({for (final a in ErpArea.values) a: ErpLevel.all}, costs: true, quotes: true, purchases: true, receives: true);

  final Map<ErpArea, ErpLevel> levels;

  /// Product costs and vendor prices on the product pages (sensitive).
  final bool costs;

  /// Create / edit / confirm / cancel quotations from WPC (ERP phase 2,
  /// 2026-12-15; Odoo test copy only for now), for the customers their Sales
  /// level covers. Needs a Sales level.
  final bool quotes;

  bool get canQuote => quotes && can(ErpArea.sales);

  /// Create / edit / confirm / cancel RFQs and purchase orders, and write
  /// the calculated min / max to Odoo (ERP phase 2, Purchasing, 2026-12-17;
  /// test copy only for now). Needs Purchasing "all".
  final bool purchases;

  bool get canPurchase => purchases && of(ErpArea.purchasing) == ErpLevel.all;

  /// Receive goods: enter received quantities and validate receipts (2026-12-17,
  /// user: warehouse supervisors, phones and web; test copy only for now).
  /// Needs Stock "all".
  final bool receives;

  bool get canReceive => receives && of(ErpArea.stock) == ErpLevel.all;

  ErpLevel of(ErpArea a) => levels[a] ?? ErpLevel.none;
  bool can(ErpArea a) => of(a) != ErpLevel.none;
  bool get any => ErpArea.values.any(can);

  /// Deliveries: any Sales level (their orders' deliveries) or Stock.
  bool get deliveries => can(ErpArea.sales) || can(ErpArea.stock);

  /// Receipts: Purchasing or Stock.
  bool get receipts => can(ErpArea.purchasing) || can(ErpArea.stock);

  /// Company-wide sales numbers (Analytics, product sales history).
  bool get salesAll => of(ErpArea.sales) == ErpLevel.all;

  ErpAccess withLevel(ErpArea a, ErpLevel l) =>
      ErpAccess({...levels, a: a.levels.contains(l) ? l : ErpLevel.none}, costs: costs, quotes: quotes, purchases: purchases, receives: receives);
  ErpAccess withCosts(bool on) => ErpAccess(levels, costs: on, quotes: quotes, purchases: purchases, receives: receives);
  ErpAccess withQuotes(bool on) => ErpAccess(levels, costs: costs, quotes: on, purchases: purchases, receives: receives);
  ErpAccess withPurchases(bool on) => ErpAccess(levels, costs: costs, quotes: quotes, purchases: on, receives: receives);
  ErpAccess withReceives(bool on) => ErpAccess(levels, costs: costs, quotes: quotes, purchases: purchases, receives: on);

  static ErpAccess fromMap(Object? data) {
    if (data is! Map) return none;
    return ErpAccess({
      for (final a in ErpArea.values)
        if (ErpLevel.from(data[a.key]) case final l when l != ErpLevel.none && a.levels.contains(l)) a: l,
    }, costs: data['costs'] == true, quotes: data['quotes'] == true, purchases: data['purchases'] == true,
        receives: data['receives'] == true);
  }

  Map<String, Object> toMap() => {
        for (final a in ErpArea.values) a.key: of(a).value,
        'costs': costs,
        'quotes': quotes,
        'purchases': purchases,
        'receives': receives,
      };

  @override
  bool operator ==(Object other) =>
      other is ErpAccess &&
      other.costs == costs &&
      other.quotes == quotes &&
      other.purchases == purchases &&
      other.receives == receives &&
      ErpArea.values.every((a) => other.of(a) == of(a));

  @override
  int get hashCode => Object.hash(costs, quotes, purchases, receives, Object.hashAll(ErpArea.values.map(of)));

  /// The best of both, area by area (a person with several roles).
  ErpAccess merge(ErpAccess o) => ErpAccess({
        for (final a in ErpArea.values) a: of(a) >= o.of(a) ? of(a) : o.of(a),
      }, costs: costs || o.costs, quotes: quotes || o.quotes, purchases: purchases || o.purchases, receives: receives || o.receives);

  /// Starting point per role (ERP plan section 5, decision 3: costs only for
  /// procurement, the GM and the sales manager). "Fill from role defaults"
  /// on the ERP access page; nobody gets anything until it's saved.
  static ErpAccess roleDefault(UserRole role) {
    const n = ErpLevel.none, own = ErpLevel.own, team = ErpLevel.team, all = ErpLevel.all;
    ErpAccess a(ErpLevel products, ErpLevel sales, ErpLevel stock, ErpLevel accounting, ErpLevel purchasing,
            {bool costs = false, bool quotes = false, bool purchases = false, bool receives = false}) =>
        ErpAccess({
          ErpArea.products: products,
          ErpArea.sales: sales,
          ErpArea.stock: stock,
          ErpArea.accounting: accounting,
          ErpArea.purchasing: purchasing,
        }..removeWhere((_, l) => l == n), costs: costs, quotes: quotes, purchases: purchases, receives: receives);
    return switch (role) {
      UserRole.salesExec => a(all, own, n, own, n, quotes: true),
      UserRole.kam => a(all, team, n, team, n, quotes: true),
      UserRole.salesManager || UserRole.gm => a(all, all, all, all, all, costs: true, quotes: true, purchases: true, receives: true),
      UserRole.accounting => a(all, all, n, all, all),
      UserRole.procurement => a(all, n, all, n, all, costs: true, purchases: true),
      UserRole.logisticsManager => a(all, n, all, n, n),
      // Warehouse supervisors receive goods (2026-12-17).
      UserRole.warehouseSupervisor => a(all, n, all, n, n, receives: true),
      _ => none,
    };
  }

  /// Role defaults of every role the person has (main + extra).
  static ErpAccess defaultsFor(AppUser u) => u.roles.map(roleDefault).fold(none, (s, x) => s.merge(x));
}

/// What [me] may see: the developer account everything, inactive nothing.
ErpAccess erpAccessOf(AppUser? me) {
  if (me == null || !me.active) return ErpAccess.none;
  if (isDeveloper(me)) return ErpAccess.full;
  return me.erpAccess;
}
