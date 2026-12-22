import 'dart:math' as math;

import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart' show odooDate;
import '../kit/erp_spec.dart';
import '../products/erp_product.dart';

// Min / max and purchase planning (ERP phase 2, Purchasing, 2026-12-17; user
// decisions the same day): from the sold quantity, keep 3 months of stock.
//   average a month = confirmed sales of the last [salesMonths] FULL months ÷ salesMonths
//   Min = average × [coverMonths]          (stock never below 3 months)
//   Max = Min + average × lead time ÷ 30   (what arrives while the order travels)
// both rounded UP to the Odoo rule's order multiple. ONE company-wide number
// per product, written to the replenishment warehouse's Odoo rule
// ([warehouseId], default Saudi Warehouse) — test database first. Every number
// is a setting (Firestore settings/reorder). Odoo's vendor lead times are all
// 0 / 1 day (never filled in), so the lead time is a WPC setting: a default +
// optional days per vendor.
// Data: erp_reorder/{productId} (functions/odooSync/reorder.js). Pure, tested
// in test/erp_reorder_test.dart.

String _str(Object? v) => v is String ? v : '';
double _num(Object? v) => v is num ? v.toDouble() : 0;
int? _int(Object? v) => (v as num?)?.toInt();
Map<String, Object?> _map(Object? v) => v is Map ? v.map((k, v) => MapEntry('$k', v)) : const {};
List<Map<String, Object?>> _list(Object? v) => [for (final x in (v as List? ?? const [])) _map(x)];

/// The settings (Firestore settings/reorder), all editable on the Min / max page.
class ReorderSettings {
  const ReorderSettings({
    this.salesMonths = 12,
    this.coverMonths = 3,
    this.leadDays = 60,
    this.warehouseId = 9,
    this.vendorLeadDays = const {},
  });

  factory ReorderSettings.fromMap(Map<String, Object?>? m) {
    if (m == null) return const ReorderSettings();
    int clampInt(Object? v, int def, int lo, int hi) {
      final n = _int(v);
      return n == null || n < lo || n > hi ? def : n;
    }

    final cover = _num(m['coverMonths']);
    return ReorderSettings(
      salesMonths: clampInt(m['salesMonths'], 12, 1, 24),
      coverMonths: cover > 0 && cover <= 24 ? cover : 3,
      leadDays: clampInt(m['leadDays'], 60, 0, 365),
      warehouseId: _int(m['warehouseId']) ?? 9,
      vendorLeadDays: {
        for (final e in _map(m['vendorLeadDays']).entries)
          if (int.tryParse(e.key) case final id? when _int(e.value) != null && _int(e.value)! >= 0) id: _int(e.value)!,
      },
    );
  }

  /// Months of sales the average is taken over (1–24).
  final int salesMonths;

  /// Months of stock to keep at least = Min (user: 3).
  final double coverMonths;

  /// Default lead time in days (order → stock arrives), when the vendor has none.
  final int leadDays;

  /// The Odoo warehouse whose reordering rule gets the company-wide min / max.
  final int warehouseId;

  /// Lead time per vendor (Odoo partner id → days).
  final Map<int, int> vendorLeadDays;

  int leadDaysFor(int? vendorId) => (vendorId == null ? null : vendorLeadDays[vendorId]) ?? leadDays;

  Map<String, Object?> toMap() => {
        'salesMonths': salesMonths,
        'coverMonths': coverMonths,
        'leadDays': leadDays,
        'warehouseId': warehouseId,
        'vendorLeadDays': {for (final e in vendorLeadDays.entries) '${e.key}': e.value},
      };

  ReorderSettings copyWith({int? salesMonths, double? coverMonths, int? leadDays, int? warehouseId, Map<int, int>? vendorLeadDays}) =>
      ReorderSettings(
        salesMonths: salesMonths ?? this.salesMonths,
        coverMonths: coverMonths ?? this.coverMonths,
        leadDays: leadDays ?? this.leadDays,
        warehouseId: warehouseId ?? this.warehouseId,
        vendorLeadDays: vendorLeadDays ?? this.vendorLeadDays,
      );
}

class ReorderRule {
  ReorderRule(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        warehouseId = _int(m['warehouseId']) ?? 0,
        warehouse = _str(m['warehouse']),
        min = _num(m['min']),
        max = _num(m['max']),
        multiple = _num(m['multiple']),
        trigger = _str(m['trigger']);
  final int id, warehouseId;
  final String warehouse, trigger;
  final double min, max, multiple;
}

/// An open RFQ / PO line of the product (live Odoo).
class OnOrderLine {
  OnOrderLine(Map<String, Object?> m)
      : orderId = _int(m['orderId']) ?? 0,
        name = _str(m['name']),
        state = _str(m['state']),
        vendor = _str(m['vendor']),
        qty = _num(m['qty']),
        received = _num(m['received']),
        planned = odooDate(_str(m['planned'])),
        test = m['test'] == true;
  OnOrderLine.of({
    required this.orderId,
    required this.name,
    required this.state,
    required this.vendor,
    required this.qty,
    this.received = 0,
    this.planned,
    this.test = false,
  });

  final int orderId;
  final String name, state, vendor;
  final double qty, received;
  final DateTime? planned;

  /// From an RFQ written from WPC on the TEST database.
  final bool test;

  double get open => math.max(0, qty - received);

  /// RFQ (not confirmed yet): counted apart from confirmed orders.
  bool get isRfq => state == 'draft' || state == 'sent' || state == 'to approve';
}

class VendorPrice {
  VendorPrice(Map<String, Object?> m)
      : id = _int(m['id']),
        name = _str(m['name']),
        price = _num(m['price']),
        currency = _str(m['currency']),
        minQty = _num(m['minQty']);
  final int? id;
  final String name, currency;
  final double price, minQty;
}

/// A price actually paid: newest line of a confirmed purchase order per vendor.
class LastBuy {
  LastBuy(Map<String, Object?> m)
      : vendorId = _int(m['vendorId']),
        vendor = _str(m['vendor']),
        price = _num(m['price']),
        currency = _str(m['currency']),
        orderId = _int(m['orderId']),
        order = _str(m['order']).split(' (').first,
        day = DateTime.tryParse(_str(m['day'])),
        qty = _num(m['qty']),
        uom = _str(m['uom']);
  final int? vendorId, orderId;
  final String vendor, currency, order, uom;
  final double price, qty;
  final DateTime? day;
}

/// The price a new RFQ line starts with: the last price paid to [vendorId],
/// else their price list entry, else the newest price paid to anyone (only in
/// the vendor's currency when it is known — Odoo makes the RFQ in it); null =
/// leave it to Odoo. The user can always type another price.
({double price, String currency, LastBuy? last})? suggestedPoPrice(ErpReorder? data, int? vendorId, {String? vendorCurrency}) {
  if (data == null) return null;
  if (vendorId != null) {
    final last = data.lastBuys.where((b) => b.vendorId == vendorId && b.price > 0).firstOrNull;
    if (last != null) return (price: last.price, currency: last.currency, last: last);
    final listed = data.vendors.where((v) => v.id == vendorId).firstOrNull;
    if (listed != null && listed.price > 0) return (price: listed.price, currency: listed.currency, last: null);
  }
  final cur = (vendorCurrency ?? '').trim();
  final any = data.lastBuys.where((b) => b.price > 0 && (cur.isEmpty || b.currency == cur)).firstOrNull;
  if (any != null) return (price: any.price, currency: any.currency, last: any);
  return null;
}

/// One transfer between our own locations holding stock (erp_reorder.inTransfer.moves).
class InTransferMove {
  InTransferMove(Map<String, Object?> m)
      : ref = '${m['ref'] ?? ''}',
        from = '${m['from'] ?? ''}',
        to = '${m['to'] ?? ''}',
        qty = _num(m['qty']);
  final String ref, from, to;
  final double qty;
}

/// erp_reorder/{productId}.
class ErpReorder {
  ErpReorder(Map<String, Object?> m)
      : productId = _int(m['productId']) ?? 0,
        sold = {for (final e in _map(m['sold']).entries) e.key: _num(e.value)},
        rules = [for (final r in _list(m['rules'])) ReorderRule(r)],
        onOrder = [for (final r in _list(m['onOrder'])) OnOrderLine(r)],
        quoteOrders = _int(_map(m['quotes'])['orders']) ?? 0,
        quoteCustomers = _int(_map(m['quotes'])['customers']) ?? 0,
        quoteQty = _num(_map(m['quotes'])['qty']),
        vendors = [for (final r in _list(m['vendors'])) VendorPrice(r)],
        lastBuys = [for (final r in _list(m['lastBuys'])) LastBuy(r)],
        inTransferQty = _num(_map(m['inTransfer'])['qty']),
        inTransfer = [for (final r in _list(m['inTransfer'] is Map ? (m['inTransfer'] as Map)['moves'] : null)) InTransferMove(r)],
        gone = m['gone'] == true;

  ErpReorder.empty(this.productId)
      : sold = const {},
        rules = const [],
        onOrder = const [],
        quoteOrders = 0,
        quoteCustomers = 0,
        quoteQty = 0,
        vendors = const [],
        lastBuys = const [],
        inTransferQty = 0,
        inTransfer = const [],
        gone = false;

  final int productId;
  final Map<String, double> sold;
  final List<ReorderRule> rules;
  final List<OnOrderLine> onOrder;
  final int quoteOrders, quoteCustomers;
  final double quoteQty;
  final List<VendorPrice> vendors;

  /// Held by Odoo for transfers between our own locations (e.g. the Saudi
  /// Warehouse's KSA/Input → KSA/Stock step): Odoo calls it reserved, but it
  /// is ours and promised to no customer (2026-12-21).
  final double inTransferQty;
  final List<InTransferMove> inTransfer;

  /// Newest first, one per vendor.
  final List<LastBuy> lastBuys;
  final bool gone;

  ReorderRule? ruleAt(int warehouseId) => rules.where((r) => r.warehouseId == warehouseId).firstOrNull;
  VendorPrice? get mainVendor => vendors.firstOrNull;
}

String _monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

/// Average sold a month over the [months] full months before [today]'s month.
double averageMonthly(Map<String, double> sold, DateTime today, int months) {
  if (months <= 0) return 0;
  var sum = 0.0;
  for (var i = 1; i <= months; i++) {
    sum += sold[_monthKey(DateTime(today.year, today.month - i))] ?? 0;
  }
  return sum / months;
}

/// [v] rounded up to a multiple of [multiple] (whole units when none).
double roundUpTo(double v, double multiple) {
  if (v <= 0) return 0;
  final m = multiple > 0 ? multiple : 1;
  return (v / m - 1e-9).ceil() * m.toDouble();
}

/// Calculated min / max of a product.
class MinMax {
  const MinMax(this.min, this.max);
  final double min, max;
  @override
  bool operator ==(Object other) => other is MinMax && other.min == min && other.max == max;
  @override
  int get hashCode => Object.hash(min, max);
  @override
  String toString() => 'MinMax($min, $max)';
}

MinMax suggestMinMax({required double average, required ReorderSettings settings, required int leadDays, double multiple = 0}) {
  if (average <= 0) return const MinMax(0, 0);
  final min = roundUpTo(average * settings.coverMonths, multiple);
  final max = roundUpTo(min + average * leadDays / 30, multiple);
  return MinMax(min, math.max(min, max));
}

/// One product on the Min / max page and on the RFQ form.
class ReorderRow {
  ReorderRow({required this.product, required this.data, required this.settings, required this.today, this.testApplied}) {
    average = averageMonthly(data.sold, today, settings.salesMonths);
    final rule = data.ruleAt(settings.warehouseId);
    odoo = rule == null ? null : MinMax(rule.min, rule.max);
    multiple = rule?.multiple ?? 0;
    leadDays = settings.leadDaysFor(data.mainVendor?.id);
    suggested = suggestMinMax(average: average, settings: settings, leadDays: leadDays, multiple: multiple);
  }

  final ErpProduct product;
  final ErpReorder data;
  final ReorderSettings settings;
  final DateTime today;

  /// Min / max last written to the TEST database from WPC.
  final MinMax? testApplied;


  late final double average;
  late final MinMax? odoo;
  late final double multiple;
  late final int leadDays;
  late final MinMax suggested;

  /// Free stock in every warehouse, company-wide: Odoo's free (on hand −
  /// reserved) + what Odoo holds only for transfers between our own
  /// locations (not promised to customers), never above on hand.
  double get free {
    final t = product.total;
    final f = t.free + data.inTransferQty;
    return t.onHand > 0 && f > t.onHand ? t.onHand : f;
  }

  /// Open RFQ / PO lines in the LIVE Odoo only: test-database orders never
  /// enter these figures (2026-12-21, user: "keep the live figure separate
  /// from the test figures, testing is only for write calls").
  List<OnOrderLine> get openLines => data.onOrder;

  /// Still to arrive on confirmed purchase orders.
  double get onOrder => openLines.where((l) => !l.isRfq).fold(0.0, (s, l) => s + l.open);

  /// On RFQs not confirmed yet.
  double get onRfq => openLines.where((l) => l.isRfq).fold(0.0, (s, l) => s + l.open);

  /// Free + confirmed on order: what replenishment counts on.
  double get position => free + onOrder;

  /// Months the free stock lasts at the average (null = no sales).
  double? get monthsOfStock => average <= 0 ? null : free / average;

  /// Below the calculated min: order up to max.
  bool get belowMin => average > 0 && position < suggested.min;

  /// What to order now (up to max), rounded to the multiple.
  double get toOrder => belowMin ? roundUpTo(suggested.max - position, multiple) : 0;

  bool get differsFromOdoo => average > 0 && (odoo == null || odoo != suggested);
  bool get hasSales => average > 0;
}

/// The rows of the Min / max page: products with any planning data, goods
/// that can be bought, not archived.
List<ReorderRow> reorderRows({
  required List<ErpProduct> products,
  required Map<int, ErpReorder> data,
  required ReorderSettings settings,
  required DateTime today,
  Map<int, MinMax> testApplied = const {},
}) => [
      for (final p in products)
        if (!p.gone && p.active && !p.service && data.containsKey(p.id))
          ReorderRow(
            product: p,
            data: data[p.id] ?? ErpReorder.empty(p.id),
            settings: settings,
            today: today,
            testApplied: testApplied[p.id],
          ),
    ];


/// Min / max page list (kit spec).
ErpListSpec<ReorderRow> reorderSpec(AppLocalizations l10n, {required String Function(double v) qty}) {
  String mm(MinMax? m) => m == null ? '' : '${qty(m.min)} / ${qty(m.max)}';
  return ErpListSpec<ReorderRow>(
    id: 'erp_reorder',
    searchHint: l10n.erpSearchProducts,
    search: (r) => [r.product.displayName, r.product.ref, r.product.decorCode, r.product.color, r.data.mainVendor?.name ?? ''].join(' '),
    defaultSort: const ErpSort('toOrder'),
    emptyText: l10n.reorderEmpty,
    title: (r) => r.product.displayName,
    amount: (r) => r.toOrder > 0 ? l10n.reorderToOrderShort(qty(r.toOrder), r.product.uom) : '',
    cardLines: (r) => [
      l10n.reorderCardSold(qty(r.average), r.product.uom, qty(r.free)),
      l10n.reorderCardMinMax(mm(r.suggested), r.odoo == null ? '—' : mm(r.odoo)),
    ],
    facets: [
      ErpFacet<ReorderRow>(id: 'brand', label: l10n.erpColBrand, values: (r) => [if (r.product.brandName.isNotEmpty) r.product.brandName]),
      ErpFacet<ReorderRow>(id: 'vendor', label: l10n.erpColVendor, values: (r) => [r.data.mainVendor?.name ?? '—']),
      ErpFacet<ReorderRow>(id: 'uom', label: l10n.erpColUom, values: (r) => [if (r.product.uom.isNotEmpty) r.product.uom]),
    ],
    columns: [
      ErpColumn(id: 'product', label: l10n.quoteProduct, value: (r) => r.product.displayName, bold: true, secondary: (r) => r.data.mainVendor?.name ?? ''),
      ErpColumn(id: 'uom', label: l10n.erpColUom, value: (r) => r.product.uom, width: 70),
      ErpColumn(id: 'average', label: l10n.reorderColAverage, value: (r) => r.average, kind: ErpKind.qty, width: 105),
      ErpColumn(
        id: 'free',
        label: l10n.erpFree,
        value: (r) => r.free,
        kind: ErpKind.qty,
        width: 95,
        secondary: (r) => r.monthsOfStock == null ? '' : l10n.reorderMonthsShort(r.monthsOfStock!.toStringAsFixed(1)),
        tone: (r) => r.belowMin ? ErpTone.danger : null,
      ),
      ErpColumn(
        id: 'onOrder',
        label: l10n.reorderColOnOrder,
        value: (r) => r.onOrder > 0 ? r.onOrder : null,
        kind: ErpKind.qty,
        width: 100,
        secondary: (r) => r.onRfq > 0 ? l10n.reorderRfqShort(qty(r.onRfq)) : '',
      ),
      ErpColumn(
        id: 'quoted',
        label: l10n.reorderColQuoted,
        value: (r) => r.data.quoteQty > 0 ? r.data.quoteQty : null,
        kind: ErpKind.qty,
        width: 105,
        secondary: (r) => r.data.quoteCustomers > 0 ? l10n.reorderCustomers(r.data.quoteCustomers) : '',
      ),
      ErpColumn(id: 'lead', label: l10n.reorderColLead, value: (r) => r.leadDays, kind: ErpKind.qty, width: 80, hidden: true),
      ErpColumn(
        id: 'suggested',
        label: l10n.reorderColSuggested,
        value: (r) => r.suggested.min,
        kind: ErpKind.text,
        width: 130,
        secondary: (r) => r.hasSales ? mm(r.suggested) : l10n.reorderNoSales,
        sortable: false,
      ),
      ErpColumn(
        id: 'odoo',
        label: l10n.reorderColOdoo,
        value: (r) => r.odoo == null ? null : mm(r.odoo),
        width: 120,
        secondary: (r) => r.testApplied == null ? '' : l10n.reorderTestApplied(mm(r.testApplied)),
        tone: (r) => r.differsFromOdoo ? ErpTone.waiting : null,
        sortable: false,
      ),
      ErpColumn(id: 'toOrder', label: l10n.reorderColToOrder, value: (r) => r.toOrder > 0 ? r.toOrder : null, kind: ErpKind.qty, width: 100, bold: true),
    ],
    filters: [
      ErpFilter(id: 'below', label: l10n.reorderBelowCount, test: (r) => r.belowMin),
      ErpFilter(id: 'differs', label: l10n.reorderDiffersCount, test: (r) => r.differsFromOdoo),
      ErpFilter(id: 'noRule', label: l10n.reorderNoRuleCount, test: (r) => r.hasSales && r.odoo == null),
      ErpFilter(id: 'onOrder', label: l10n.reorderOnOrderCount, test: (r) => r.onOrder > 0 || r.onRfq > 0),
      ErpFilter(id: 'quoted', label: l10n.reorderQuotedCount, test: (r) => r.data.quoteOrders > 0),
      ErpFilter(id: 'noSales', label: l10n.reorderNoSalesCount, test: (r) => !r.hasSales, kind: ErpFilterKind.include),
    ],
  );
}
