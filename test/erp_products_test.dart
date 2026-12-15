import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/kit/erp_list_view.dart';
import 'package:wpc_crm/features/erp/kit/erp_spec.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/products/erp_product_page.dart';
import 'package:wpc_crm/features/erp/products/erp_products_repository.dart';
import 'package:wpc_crm/features/home/global_search.dart';
import 'package:wpc_crm/features/odoo/sales_analytics.dart';
import 'package:wpc_crm/features/products/product.dart';
import 'package:wpc_crm/l10n/app_localizations.dart';
import 'package:wpc_crm/l10n/app_localizations_en.dart';

// Products workspace (ERP step 4): the mirror docs, decors, prices, sales per
// product, the import table, search, and renders of the list and the page.

ErpProduct product(int id, {
  String ref = '',
  String name = 'SW 139 Pusula MFC 280*210*18',
  String code = '139',
  double free = 10,
  double incoming = 0,
  bool active = true,
  bool service = false,
  bool saleOk = true,
  String uom = 'Pnl',
  int? tmpl,
}) =>
    ErpProduct.fromMap('$id', {
      'odooId': id,
      'tmplId': tmpl ?? id + 1000,
      'name': name,
      'displayName': ref.isEmpty ? name : '[$ref] $name',
      'ref': ref,
      'decorCode': code,
      'color': 'Beige',
      'category': 'All / WH / SW / MFC / 18',
      'uom': uom,
      'price': 120.5,
      'service': service,
      'storable': !service,
      'saleOk': saleOk,
      'active': active,
      'onHand': free + 2,
      'free': free,
      'incoming': incoming,
      'outgoing': 2,
      'forecast': free + incoming,
      'stock': {
        '1': {'onHand': free + 2, 'free': free, 'incoming': incoming, 'outgoing': 2, 'forecast': free + incoming},
      },
    });

void main() {
  final l10n = AppLocalizationsEn();
  final today = DateTime(2026, 12, 13);

  test('a mirror doc reads back: totals, warehouses, reserved, decor key, short category', () {
    final p = product(909, ref: '002', free: 4659);
    expect(p.total.onHand, 4661);
    expect(p.total.reserved, 2);
    expect(p.stock.keys, [1]);
    expect(p.decor, '139');
    expect(p.categoryShort, 'WH / SW / MFC / 18');
    expect(p.type, ProductType.panel);
    expect(product(1, free: 0).outOfStock, isTrue);
    expect(product(2, free: 0, saleOk: false).outOfStock, isFalse);
  });

  test('decors: active products with a decor, most products first', () {
    final decors = erpDecorsOf([
      product(1, code: '139'),
      product(2, code: '139', free: 0),
      product(3, code: '0145', uom: 'LM'),
      product(4, code: 'Accessories'),
      product(5, code: '139', active: false),
    ]);
    expect([for (final d in decors) d.key], ['139', '0145']);
    expect(decors.first.products.length, 2);
    expect(decors.first.inStock, 1);
    expect(decors[1].freeByUom, {'LM': 10});
  });

  test('pricelist: variant price first, else the template; dates and min quantity respected', () {
    final list = ErpPricelist({
      'id': 633,
      'name': 'Service Center',
      'items': [
        {'t': 1001, 'p': null, 'price': 100.0, 'min': 0},
        {'t': null, 'p': 1, 'price': 90.0, 'min': 0, 'to': '2026-12-01'},
        {'t': 1002, 'p': null, 'price': 80.0, 'min': 10},
      ],
    });
    expect(list.priceFor(product(1), DateTime(2026, 11, 30)), 90);
    expect(list.priceFor(product(1), today), 100); // variant price ended
    expect(list.priceFor(product(2), today), isNull); // only from 10 up
  });

  test('sales of one product by month and customer (other products and companies left out)', () {
    final data = SalesData({
      'months': ['2026-10', '2026-11'],
      'partners': [{'id': 77, 'n': 'Walk-in'}],
      'lines': [
        {'m': '2026-10', 'pr': 909, 'c': 'c1', 'co': 1, 'a': 100.0, 'q': 2},
        {'m': '2026-11', 'pr': 909, 'c': 'c1', 'co': 1, 'a': 50.0, 'q': 1},
        {'m': '2026-11', 'pr': 909, 'p': 77, 'co': 4, 'a': 500.0, 'q': 10},
        {'m': '2026-11', 'pr': 1, 'c': 'c1', 'co': 1, 'a': 999.0, 'q': 9},
      ],
    });
    final s = productSales(data, 909);
    expect(s.amount, 650);
    expect(s.qty, 13);
    expect([for (final c in s.customers) c.clientId ?? 'p${c.partnerId}'], ['p77', 'c1']);
    expect(s.customers[1].months.length, 2);
    expect(s.months.first.month, DateTime(2026, 10));
    expect(productSales(data, 909, company: 1).amount, 150);
  });

  test('import table: goods for sale only, same columns as the Odoo export', () {
    final table = productImportTable([
      product(1, ref: 'A1'),
      product(2, service: true),
      product(3, saleOk: false),
      product(4, active: false),
    ]);
    expect(table.first, ['Name', 'Internal Reference', 'Color', 'Color Code', 'Sales Price', 'Unit of Measure']);
    expect(table.length, 2);
    final rows = parseProductTable(table);
    expect(rows.single.product.ref, 'A1');
    expect(rows.single.product.decor, '139');
    expect(rows.single.product.price, 120.5);
  });

  test('catalogue filters: services / not for sale / archived hidden until ticked, then only them; in stock, out, incoming', () {
    final spec = erpProductSpec(l10n, [ErpWarehouse({'id': 1, 'name': 'WH Riyadh', 'code': 'WHR'})]);
    final items = [
      product(1),
      product(2, free: 0),
      product(3, incoming: 5),
      product(4, service: true),
      product(5, saleOk: false),
      product(6, active: false),
    ];
    expect(applyErpView(spec, items, const ErpView(), today).rows.length, 3);
    // Ticked hidden-row chips show only those rows (any of the ticked ones).
    expect([for (final p in applyErpView(spec, items, const ErpView(filters: {'services', 'notForSale', 'archived'}), today).rows) p.id]..sort(), [4, 5, 6]);
    expect([for (final p in applyErpView(spec, items, const ErpView(filters: {'archived'}), today).rows) p.id], [6]);
    expect([for (final p in applyErpView(spec, items, const ErpView(filters: {'out'}), today).rows) p.id], [2]);
    expect([for (final p in applyErpView(spec, items, const ErpView(filters: {'incoming'}), today).rows) p.id], [3]);
    expect(spec.column('wh1')!.hidden, isTrue);
  });

  test('global search: reference hits first, archived left out', () {
    final r = searchErpProducts([
      product(1, ref: 'X9', name: 'Hinge 139'),
      product(2, ref: '139', name: 'Panel'),
      product(3, ref: '1390', active: false),
    ], '139');
    expect([for (final x in r) x.path], ['/erp/products/2', '/erp/products/1']);
  });

  group('renders', () {
    final items = [for (var i = 0; i < 70; i++) product(i, ref: 'R$i', free: i % 5 == 0 ? 0 : i * 10.0, incoming: i % 7 == 0 ? 50 : 0)];
    final meta = ErpProductsMeta({
      'warehouses': [
        {'id': 1, 'name': 'WH Riyadh', 'code': 'WHR'},
        {'id': 7, 'name': 'WH Jeddah', 'code': 'WHJ'},
      ],
      'pricelists': [
        {'id': 633, 'name': 'Service Center', 'items': [{'t': 1004, 'price': 99.0}]},
      ],
      'syncedAt': DateTime(2026, 12, 13, 12).millisecondsSinceEpoch,
    });
    Widget app(String lang, Widget child) => ProviderScope(
          overrides: [
            erpProductsProvider.overrideWith((ref) => Stream.value(items)),
            erpProductsMetaProvider.overrideWith((ref) => Stream.value(meta)),
            erpProductCostProvider.overrideWith((ref, id) async => ErpProductCost({'cost': 80.25, 'vendor': 'Starwood'})),
          ],
          child: MaterialApp(
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          ),
        );

    for (final (w, lang) in [(380.0, 'en'), (380.0, 'ar'), (1300.0, 'en'), (1300.0, 'ar')]) {
      testWidgets('catalogue at $w px in $lang', (tester) async {
        tester.view.physicalSize = Size(w, 2000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(
          lang,
          Builder(
            builder: (context) => Scaffold(
              body: ErpListView<ErpProduct>(spec: erpProductSpec(AppLocalizations.of(context), meta.warehouses), items: items, onOpen: (_) {}),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.textContaining('R1'), findsWidgets);
      });

      testWidgets('product page at $w px in $lang', (tester) async {
        tester.view.physicalSize = Size(w, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(lang, const ErpProductPage(productId: 4)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('R4'), findsWidgets);
        expect(find.text('WH Riyadh'), findsOneWidget);
      });
    }
  });

  test('sizes from the name: sheets take the last number, edge bands thickness × width', () {
    expect(productDims('SW 139 Pusula MFC 280*210*18').thickness, 18);
    expect(productDims('SW 139 Pusula MFC 280*210*18').sheet, isTrue);
    final edge = productDims('PVC Edge Band 291 1*22');
    expect(edge.thickness, 1);
    expect(edge.edgeWidth, 22);
    expect(productDims('Minifix').thickness, isNull);
    expect(brandOf('', 'SW 291 Oak MFC 280*210*18'), 'Starwood');
    expect(brandOf('Cleaf', 'anything'), 'Cleaf');
  });

  test('search tokens: "18mm", "18 mm" and "18 ملم" are one size word', () {
    expect(erpQueryTokens('291 18mm'), ['291', '18mm']);
    expect(erpQueryTokens('291 18 mm'), ['291', '18mm']);
    expect(erpQueryTokens('291 18 ملم'), ['291', '18mm']);
  });

  test('"291 18mm" finds decor 291 sheets 18 mm thick, not 8 mm or other decors; facets count', () {
    final spec = erpProductSpec(l10n, const [], decorKeys: {'291', '139'}, brands: {'Starwood'});
    final items = [
      product(1, name: 'SW 291 Oak MFC 280*210*18', code: '291'),
      product(2, name: 'SW 291 Oak MFC 280*210*8', code: '291'),
      product(3, name: 'SW 139 Pusula MFC 280*210*18', code: '139'),
      product(4, name: 'PVC Edge Band 291 1*18', code: '291', uom: 'm'),
    ];
    final hits = applyErpView(spec, items, const ErpView(query: '291 18mm'), today);
    expect([for (final p in hits.rows) p.id]..sort(), [1, 4]);
    expect(spec.explain!('18mm'), contains('18'));
    expect(spec.explain!('291'), contains('291'));
    expect(spec.explain!('starwood'), contains('Starwood'));
    final all = applyErpView(spec, items, const ErpView(), today);
    expect(all.facetCounts['thickness']!['18'], 2);
    final picked = applyErpView(spec, items, const ErpView(facets: {'thickness': {'8'}}), today);
    expect([for (final p in picked.rows) p.id], [2]);
  });
}
