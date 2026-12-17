import '../../../l10n/app_localizations.dart';
import '../../odoo/sales_analytics.dart';
import '../../products/product.dart';
import '../../products/product_widgets.dart' show productTypeLabel;
import '../kit/erp_spec.dart';

// Products workspace (ERP plan step 4, 2026-12-13): the Odoo product mirror
// `erp_products/{odooId}` (functions/odooSync/products.js), cost in
// `erp_product_costs`, warehouses + pricelists in `erp_meta/products`.
// Pure (tested in test/erp_products_test.dart).

double _num(Object? v) => v is num ? v.toDouble() : 0;
int? _int(Object? v) => v is num ? v.toInt() : null;
String _str(Object? v) => v is String ? v : '';
Map<String, Object?> _map(Object? v) => v is Map ? v.map((k, v) => MapEntry('$k', v)) : const {};
List<Map<String, Object?>> _list(Object? v) => [for (final r in (v is List ? v : const [])) if (r is Map) _map(r)];

class ErpStock {
  const ErpStock({this.onHand = 0, this.free = 0, this.incoming = 0, this.outgoing = 0, this.forecast = 0});
  ErpStock.fromMap(Map<String, Object?> m)
      : onHand = _num(m['onHand']),
        free = _num(m['free']),
        incoming = _num(m['incoming']),
        outgoing = _num(m['outgoing']),
        forecast = _num(m['forecast']);

  final double onHand, free, incoming, outgoing, forecast;

  /// Booked for orders (on hand − free to use).
  double get reserved => onHand - free > 0.0005 ? onHand - free : 0;
}

class ErpProduct {
  ErpProduct.fromMap(String id, Map<String, Object?> m)
      : id = _int(m['odooId']) ?? int.tryParse(id) ?? 0,
        tmplId = _int(m['tmplId']),
        name = _str(m['name']),
        displayName = _str(m['displayName']),
        ref = _str(m['ref']),
        barcode = _str(m['barcode']),
        decorCode = _str(m['decorCode']).trim(),
        color = _str(m['color']),
        brand = _str(m['brand']),
        category = _str(m['category']),
        uom = _str(m['uom']),
        price = _num(m['price']),
        service = m['service'] == true,
        storable = m['storable'] == true,
        saleOk = m['saleOk'] == true,
        purchaseOk = m['purchaseOk'] == true,
        active = m['active'] != false,
        gone = m['gone'] == true,
        company = _int(m['company']),
        total = ErpStock.fromMap(m),
        dims = productDims(_str(m['name'])),
        brandName = brandOf(_str(m['brand']), _str(m['name'])),
        stock = {
          // null = no stock there (kept so merged writes clear old numbers).
          for (final e in _map(m['stock']).entries)
            if (e.value != null) ?int.tryParse(e.key): ErpStock.fromMap(_map(e.value)),
        };

  final int id;
  final int? tmplId, company;
  final String name, displayName, ref, barcode, decorCode, color, brand, category, uom;
  final double price;
  final bool service, storable, saleOk, purchaseOk, active, gone;
  final ErpStock total;

  /// Sizes read from the name (sheets: thickness; edge bands: thickness and width).
  final ProductDims dims;

  /// Odoo's brand, else from the name's prefix (SW → Starwood …); '' if none.
  final String brandName;

  /// Panels also when the name has no known prefix but a sheet size ("MFC … 280*210*18").
  ProductType get erpType {
    final t = classifyProduct(name);
    return t == ProductType.accessory && dims.sheet && uom.toLowerCase().startsWith('pnl') ? ProductType.panel : t;
  }

  /// Warehouse id → stock (non-zero warehouses only).
  final Map<int, ErpStock> stock;

  /// Decor key as on the Products page ("139"), empty for accessories.
  String get decor => decorKeyOf(decorCode);
  ProductType get type => erpType;

  /// Sold but nothing free to use.
  bool get outOfStock => storable && saleOk && total.free <= 0;

  /// "Category" without the "All / " root.
  String get categoryShort => category.startsWith('All / ') ? category.substring(6) : category;
}

/// Sizes in a product name, from its last "a*b" or "a*b*c" group: three
/// numbers = a sheet (length × width × thickness, e.g. 280*210*18 or HPL
/// 244*122*0.6); two = an edge band (thickness × width, 1.0*22).
class ProductDims {
  const ProductDims({this.thickness, this.edgeWidth, this.sheet = false});
  final double? thickness, edgeWidth;
  final bool sheet;
}

ProductDims productDims(String name) {
  final groups = RegExp(r'\d+(?:\.\d+)?(?:\s*[*xX×]\s*\d+(?:\.\d+)?)+').allMatches(name).toList();
  if (groups.isEmpty) return const ProductDims();
  final nums = [for (final n in groups.last.group(0)!.split(RegExp(r'\s*[*xX×]\s*'))) double.tryParse(n)];
  if (nums.any((n) => n == null)) return const ProductDims();
  if (nums.length >= 3) return ProductDims(thickness: nums.last, sheet: true);
  return ProductDims(thickness: nums[0], edgeWidth: nums[1]);
}

const _brandPrefixes = {'SW': 'Starwood', 'GZ': 'Gizir', 'ZH': 'Zhihua', 'CL': 'Cleaf', 'RS': 'Rheinspan'};

/// The brand: Odoo's, else the first brand prefix among the name's words
/// ("PVC 327 SW Afrika …" → Starwood).
String brandOf(String odooBrand, String name) {
  if (odooBrand.trim().isNotEmpty) return odooBrand.trim();
  for (final w in name.toUpperCase().split(RegExp(r'\s+'))) {
    final b = _brandPrefixes[w];
    if (b != null) return b;
  }
  return '';
}

/// "18" / "0.6" (a facet value and the number in a label).
String sizeKey(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

int _numOrder(String a, String b) => (double.tryParse(a) ?? 0).compareTo(double.tryParse(b) ?? 0);

/// Does a search word match the product? "18mm" = thickness or edge band
/// width 18; other words: null (plain text match).
bool? erpProductToken(ErpProduct p, String token) {
  final mm = erpMmToken(token);
  if (mm == null) return null;
  return p.dims.thickness == mm || p.dims.edgeWidth == mm;
}

class ErpWarehouse {
  ErpWarehouse(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        code = _str(m['code']),
        company = _int(m['company']);
  final int id;
  final String name, code;
  final int? company;
}

class ErpPriceItem {
  ErpPriceItem(Map<String, Object?> m)
      : tmplId = _int(m['t']),
        productId = _int(m['p']),
        price = _num(m['price']),
        minQty = _num(m['min']),
        from = DateTime.tryParse(_str(m['from'])),
        to = DateTime.tryParse(_str(m['to']));
  final int? tmplId, productId;
  final double price, minQty;
  final DateTime? from, to;
}

class ErpPricelist {
  ErpPricelist(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = _str(m['name']),
        currency = _str(m['currency']).isEmpty ? 'SAR' : _str(m['currency']),
        items = [for (final i in _list(m['items'])) ErpPriceItem(i)];
  final int id;
  final String name, currency;
  final List<ErpPriceItem> items;

  /// The list's price for one unit on [day]: a variant price first, else the
  /// product's; null when the list has none.
  double? priceFor(ErpProduct p, DateTime day) {
    bool valid(ErpPriceItem i) =>
        i.minQty <= 1 && (i.from == null || !day.isBefore(i.from!)) && (i.to == null || !day.isAfter(i.to!));
    for (final i in items) {
      if (i.productId == p.id && valid(i)) return i.price;
    }
    for (final i in items) {
      if (i.productId == null && i.tmplId != null && i.tmplId == p.tmplId && valid(i)) return i.price;
    }
    return null;
  }
}

class ErpProductsMeta {
  ErpProductsMeta(Map<String, Object?> m)
      : warehouses = [for (final w in _list(m['warehouses'])) ErpWarehouse(w)],
        pricelists = [for (final p in _list(m['pricelists'])) ErpPricelist(p)],
        quoteTemplates = [for (final t in _list(_map(m['quoteTemplates'] ?? const {})['templates'])) ErpQuoteTemplate(t)],
        defaultTemplates = {
          for (final e in _map(_map(m['quoteTemplates'] ?? const {})['defaults'] ?? const {}).entries)
            if (int.tryParse(e.key) != null && e.value is num) int.parse(e.key): (e.value as num).toInt(),
        },
        syncedAt = _int(m['syncedAt']) == null ? null : DateTime.fromMillisecondsSinceEpoch(_int(m['syncedAt'])!);
  static final empty = ErpProductsMeta(const {});
  final List<ErpWarehouse> warehouses;
  final List<ErpPricelist> pricelists;

  /// Odoo quotation templates (their terms) and each company's default one.
  final List<ErpQuoteTemplate> quoteTemplates;
  final Map<int, int> defaultTemplates;
  final DateTime? syncedAt;
}

/// An Odoo quotation template: its note is the quotation's terms.
class ErpQuoteTemplate {
  ErpQuoteTemplate(Map<String, Object?> m)
      : id = _int(m['id']) ?? 0,
        name = '${m['name'] ?? ''}',
        companyId = _int(m['companyId']),
        terms = '${m['terms'] ?? ''}';
  final int id;
  final String name, terms;

  /// null = every company.
  final int? companyId;
}

class ErpProductCost {
  ErpProductCost(Map<String, Object?> m)
      : cost = _num(m['cost']),
        vendorPrice = _num(m['vendorPrice']),
        vendor = _str(m['vendor']);
  final double cost, vendorPrice;
  final String vendor;
}

/// One decor of the collection (same colour code), from the mirror.
class ErpDecor {
  ErpDecor(this.key);
  final String key;
  String code = '', color = '';
  final List<ErpProduct> products = [];

  int get inStock => products.where((p) => p.total.free > 0).length;
  int get incoming => products.where((p) => p.total.incoming > 0).length;

  /// Free to use per unit of measure ("LM" → 4,659).
  Map<String, double> get freeByUom {
    final out = <String, double>{};
    for (final p in products) {
      if (p.total.free != 0) out[p.uom] = (out[p.uom] ?? 0) + p.total.free;
    }
    return out;
  }

  double get minPrice => products.map((p) => p.price).fold(double.infinity, (a, b) => b > 0 && b < a ? b : a);
  double get maxPrice => products.map((p) => p.price).fold(0, (a, b) => b > a ? b : a);
}

/// Active products by decor (products without one left out), most products first.
List<ErpDecor> erpDecorsOf(Iterable<ErpProduct> products) {
  final out = <String, ErpDecor>{};
  for (final p in products) {
    if (p.decor.isEmpty || !p.active || p.gone) continue;
    final d = out.putIfAbsent(p.decor, () => ErpDecor(p.decor));
    d.products.add(p);
    if (d.code.isEmpty) d.code = p.decorCode;
    if (d.color.isEmpty) d.color = p.color;
  }
  return out.values.toList()
    ..sort((a, b) {
      final c = b.products.length.compareTo(a.products.length);
      return c != 0 ? c : a.key.compareTo(b.key);
    });
}

/// The catalogue list. Per-warehouse columns ("On hand · WHR") are off until
/// picked in the column menu.
ErpListSpec<ErpProduct> erpProductSpec(
  AppLocalizations l10n,
  List<ErpWarehouse> warehouses, {
  Set<String> decorKeys = const {},
  Set<String> brands = const {},
}) =>
    ErpListSpec<ErpProduct>(
      id: 'products',
      tokenMatch: erpProductToken,
      explain: (t) {
        if (erpMmToken(t) case final mm?) return l10n.erpUnderstoodSize(sizeKey(mm));
        if (decorKeys.contains(decorKeyOf(t))) return l10n.erpUnderstoodDecor(t.toUpperCase());
        for (final b in brands) {
          if (t.length >= 2 && b.toLowerCase().startsWith(t)) return l10n.erpUnderstoodBrand(b);
        }
        return null;
      },
      facets: [
        ErpFacet(
          id: 'type',
          label: l10n.erpCatType,
          values: (p) => [p.erpType.name],
          valueLabel: (v) => productTypeLabel(l10n, productTypeOf(v)),
        ),
        ErpFacet(id: 'brand', label: l10n.erpColBrand, values: (p) => [if (p.brandName.isNotEmpty) p.brandName]),
        ErpFacet(
          id: 'thickness',
          label: l10n.erpCatThickness,
          values: (p) => [if (p.dims.sheet && p.dims.thickness != null) sizeKey(p.dims.thickness!)],
          valueLabel: (v) => '$v mm',
          order: _numOrder,
        ),
        ErpFacet(
          id: 'edgeWidth',
          label: l10n.erpCatEdgeWidth,
          values: (p) => [if (p.dims.edgeWidth != null) sizeKey(p.dims.edgeWidth!)],
          valueLabel: (v) => '$v mm',
          order: _numOrder,
        ),
      ],
      model: 'product.product',
      collection: 'erp_products',
      searchHint: l10n.erpSearchProducts,
      search: (p) => [p.ref, p.name, p.displayName, p.decorCode, p.color, p.brandName, p.category, p.barcode].join(' '),
      defaultSort: const ErpSort('name', descending: false),
      emptyText: l10n.erpNoProducts,
      title: (p) => p.ref.isEmpty ? p.name : '[${p.ref}] ${p.name}',
      cardLines: (p) => [
        [p.categoryShort, if (p.decorCode.isNotEmpty) [p.decorCode, p.color].where((x) => x.isNotEmpty).join(' · ')]
            .where((x) => x.isNotEmpty)
            .join(' — '),
        if (p.storable) l10n.erpFreeOf(_q(p.total.free), p.uom),
      ],
      statuses: (p) => [
        if (!p.active || p.gone) ErpStatus(l10n.erpArchived, ErpTone.neutral),
        if (p.service) ErpStatus(l10n.erpService, ErpTone.info),
        if (!p.saleOk) ErpStatus(l10n.erpNotForSale, ErpTone.neutral),
        if (p.outOfStock) ErpStatus(l10n.erpOutOfStock, ErpTone.danger),
        if (p.total.incoming > 0) ErpStatus(l10n.erpIncomingQty(_q(p.total.incoming)), ErpTone.info),
      ],
      columns: [
        ErpColumn(id: 'ref', label: l10n.erpColRef, value: (p) => p.ref, width: 110, bold: true),
        ErpColumn(id: 'name', label: l10n.erpColProduct, value: (p) => p.name, secondary: (p) => p.categoryShort),
        ErpColumn(id: 'decor', label: l10n.odooDecor, value: (p) => p.decorCode, width: 120, secondary: (p) => p.color),
        ErpColumn(id: 'brand', label: l10n.erpColBrand, value: (p) => p.brandName, width: 110),
        ErpColumn(
          id: 'thickness',
          label: l10n.erpCatThickness,
          value: (p) => p.dims.thickness,
          kind: ErpKind.qty,
          width: 90,
          secondary: (p) => p.dims.edgeWidth == null ? '' : '× ${sizeKey(p.dims.edgeWidth!)}',
        ),
        ErpColumn(id: 'uom', label: l10n.erpColUom, value: (p) => p.uom, width: 70),
        ErpColumn(id: 'price', label: l10n.odooColPrice, value: (p) => p.price, kind: ErpKind.money, width: 100),
        ErpColumn(id: 'onHand', label: l10n.erpOnHand, value: (p) => p.total.onHand, kind: ErpKind.qty, width: 100),
        ErpColumn(
          id: 'free',
          label: l10n.erpFree,
          value: (p) => p.total.free,
          kind: ErpKind.qty,
          width: 100,
          bold: true,
          tone: (p) => p.outOfStock ? ErpTone.danger : null,
        ),
        ErpColumn(id: 'incoming', label: l10n.erpIncoming, value: (p) => p.total.incoming, kind: ErpKind.qty, width: 100),
        ErpColumn(id: 'outgoing', label: l10n.erpOutgoing, value: (p) => p.total.outgoing, kind: ErpKind.qty, width: 100, hidden: true),
        ErpColumn(id: 'forecast', label: l10n.erpForecast, value: (p) => p.total.forecast, kind: ErpKind.qty, width: 100, hidden: true),
        for (final w in warehouses)
          ErpColumn(
            id: 'wh${w.id}',
            label: '${l10n.erpFree} · ${w.code}',
            value: (p) => p.stock[w.id]?.free ?? 0,
            kind: ErpKind.qty,
            width: 100,
            hidden: true,
          ),
        ErpColumn(id: 'status', label: l10n.erpColStatus, value: (p) => '', kind: ErpKind.status, width: 170),
      ],
      filters: [
        ErpFilter(id: 'inStock', label: l10n.erpInStockCount, test: (p) => p.storable && p.total.free > 0),
        ErpFilter(id: 'out', label: l10n.erpOutOfStockCount, test: (p) => p.outOfStock),
        ErpFilter(id: 'incoming', label: l10n.erpIncomingCount, test: (p) => p.total.incoming > 0),
        ErpFilter(id: 'services', label: l10n.erpServicesCount, test: (p) => p.service, kind: ErpFilterKind.include),
        ErpFilter(id: 'notForSale', label: l10n.erpNotForSaleCount, test: (p) => !p.saleOk && !p.service, kind: ErpFilterKind.include),
        ErpFilter(id: 'archived', label: l10n.erpArchivedCount, test: (p) => !p.active || p.gone, kind: ErpFilterKind.include),
      ],
    );

String _q(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// Decors list.
ErpListSpec<ErpDecor> erpDecorSpec(AppLocalizations l10n, {required String Function(double) qty}) => ErpListSpec<ErpDecor>(
      id: 'decors',
      searchHint: l10n.erpSearchProducts,
      search: (d) => [d.code, d.color, for (final p in d.products) '${p.ref} ${p.name}'].join(' '),
      emptyText: l10n.erpNoProducts,
      title: (d) => [d.code, d.color].where((x) => x.isNotEmpty).join(' · '),
      cardLines: (d) => [
        l10n.erpDecorLine(d.products.length, d.inStock),
        [for (final e in d.freeByUom.entries) '${qty(e.value)} ${e.key}'].join(' · '),
      ],
      columns: [
        ErpColumn(id: 'code', label: l10n.odooDecor, value: (d) => d.code, width: 110, bold: true),
        ErpColumn(id: 'color', label: l10n.erpColColor, value: (d) => d.color),
        ErpColumn(id: 'products', label: l10n.erpColProducts, value: (d) => d.products.length, kind: ErpKind.qty, width: 100),
        ErpColumn(id: 'inStock', label: l10n.erpColInStock, value: (d) => d.inStock, kind: ErpKind.qty, width: 100),
        ErpColumn(id: 'incoming', label: l10n.erpIncoming, value: (d) => d.incoming, kind: ErpKind.qty, width: 100),
        ErpColumn(
          id: 'free',
          label: l10n.erpFree,
          value: (d) => [for (final e in d.freeByUom.entries) '${qty(e.value)} ${e.key}'].join(' · '),
          sortable: false,
        ),
      ],
      filters: [
        ErpFilter(id: 'inStock', label: l10n.erpInStockCount, test: (d) => d.inStock > 0),
      ],
    );

// --- sales of one product (from the Sales analytics sums) ----------------------

class ProductMonth {
  ProductMonth(this.month);
  final DateTime month;
  double amount = 0, qty = 0;
}

class ProductCustomer {
  ProductCustomer(this.clientId, this.partnerId);
  final String? clientId;
  final int? partnerId;
  double amount = 0, qty = 0;
  final Set<DateTime> months = {};
  DateTime? last;
}

class ProductSales {
  ProductSales(this.months, this.customers);

  /// Every month of the sums (oldest first), zero months included.
  final List<ProductMonth> months;

  /// Biggest buyers first.
  final List<ProductCustomer> customers;
  double get amount => months.fold(0, (s, m) => s + m.amount);
  double get qty => months.fold(0, (s, m) => s + m.qty);
}

/// The product's monthly sales and buyers over the analytics months (last
/// 24, confirmed order lines excl. VAT), optionally for one company.
ProductSales productSales(SalesData data, int productId, {int? company}) {
  final months = <DateTime, ProductMonth>{};
  final first = data.firstLineMonth;
  if (first != null) {
    final now = DateTime.now();
    for (var m = DateTime(first.year, first.month); !m.isAfter(DateTime(now.year, now.month)); m = DateTime(m.year, m.month + 1)) {
      months[m] = ProductMonth(m);
    }
  }
  final customers = <String, ProductCustomer>{};
  for (final l in data.lines) {
    if (l.productId != productId || (company != null && l.companyId != company)) continue;
    final m = months.putIfAbsent(DateTime(l.month.year, l.month.month), () => ProductMonth(DateTime(l.month.year, l.month.month)));
    m.amount += l.amount;
    m.qty += l.qty;
    final key = l.clientId ?? 'p${l.partnerId}';
    final c = customers.putIfAbsent(key, () => ProductCustomer(l.clientId, l.partnerId));
    c.amount += l.amount;
    c.qty += l.qty;
    c.months.add(m.month);
    if (c.last == null || m.month.isAfter(c.last!)) c.last = m.month;
  }
  return ProductSales(
    months.values.toList()..sort((a, b) => a.month.compareTo(b.month)),
    customers.values.toList()..sort((a, b) => b.amount.compareTo(a.amount)),
  );
}

/// Rows for the Products import ("Update from Odoo"): the same columns as
/// Odoo's "Product Variant" export, from the mirror (for sale, active, goods).
List<List<String>> productImportTable(Iterable<ErpProduct> products) => [
      const ['Name', 'Internal Reference', 'Color', 'Color Code', 'Sales Price', 'Unit of Measure'],
      for (final p in products)
        if (p.active && !p.gone && p.saleOk && !p.service)
          [p.name, p.ref, p.color, p.decorCode, p.price.toString(), p.uom],
    ];
