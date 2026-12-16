import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/core/erp_access.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/erp/accounting/erp_accounting.dart';
import 'package:wpc_crm/features/erp/products/erp_product.dart';
import 'package:wpc_crm/features/erp/sales/erp_sales.dart';
import 'package:wpc_crm/features/erp/sales/erp_quotes.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';

// Quotations from WPC (ERP phase 2, 2026-12-15).
Client _client(String id, String? owner) => Client(
      id: id, vat: '', nameKey: id, name: id, aliases: const [], phone: '', mobile: '', address: '', city: '',
      tags: '', odooSalesperson: '', googlePin: '', lat: null, lng: null, assignedTo: owner, category: 'B', lastVisitAt: null,
    );

AppUser _user(String id, {String? kamId}) =>
    AppUser(id: id, name: id, email: '', phone: '', role: UserRole.salesExec, kamId: kamId, active: true);

void main() {
  test('form problems: customer, company, lines, quantity, price, discount', () {
    expect(quoteProblems(partnerId: 5, companyId: 1, lines: const [QuoteLine(productId: 9, qty: 2)]), isEmpty);
    expect(quoteProblems(partnerId: null, companyId: 2, lines: const []),
        [QuoteProblem.noCustomer, QuoteProblem.noCompany, QuoteProblem.noLines]);
    expect(
      quoteProblems(partnerId: 5, companyId: 4, lines: const [
        QuoteLine(productId: 9, qty: 0),
        QuoteLine(productId: 9, qty: 1, price: -1, discount: 101),
      ]),
      [QuoteProblem.badQty, QuoteProblem.badPrice, QuoteProblem.badDiscount],
    );
  });

  test('a line sends price / discount only when typed; estimate uses the list price otherwise', () {
    const l = QuoteLine(productId: 9, qty: 2);
    expect(l.toMap(), {'productId': 9, 'qty': 2.0});
    expect(l.estimate(100), 200);
    const m = QuoteLine(productId: 9, qty: 2, price: 50, discount: 10, lineId: 7);
    expect(m.toMap(), {'productId': 9, 'qty': 2.0, 'price': 50.0, 'discount': 10.0, 'lineId': 7});
    expect(m.estimate(100), 90);
  });

  test('sections, notes and product descriptions', () {
    expect(const QuoteLine.section(' Kitchen ', lineId: 4).toMap(), {'kind': 'section', 'text': 'Kitchen', 'lineId': 4});
    expect(const QuoteLine.note('After 4 pm').toMap(), {'kind': 'note', 'text': 'After 4 pm'});
    expect(const QuoteLine.section('x').estimate(100), 0);
    expect(const QuoteLine(productId: 9, qty: 1, description: 'P\nCut').toMap()['description'], 'P\nCut');
    // Only sections: still no product; an empty section is a problem.
    expect(quoteProblems(partnerId: 5, companyId: 1, lines: const [QuoteLine.section('A')]), [QuoteProblem.noLines]);
    expect(quoteProblems(partnerId: 5, companyId: 1, lines: const [QuoteLine(productId: 9, qty: 1), QuoteLine.note(' ')]),
        [QuoteProblem.emptyText]);
    expect(quoteLineText('[066] Panel', '  Cut to 60 cm '), '[066] Panel\nCut to 60 cm');
    expect(quoteLineText('[066] Panel', ''), '[066] Panel');
    expect(quoteLineDetails('[066] Panel\nCut to 60 cm', '[066] Panel'), 'Cut to 60 cm');
    expect(quoteLineDetails('[066] Panel', '[066] Panel'), '');
    expect(quoteLineDetails('Custom text', '[066] Panel'), 'Custom text');
  });

  test('quotation templates of a company and its default', () {
    final meta = ErpProductsMeta({
      'quoteTemplates': {
        'templates': [
          {'id': 5, 'name': 'Standard Panels Terms', 'companyId': 1, 'terms': 'Payment Terms'},
          {'id': 2, 'name': 'Standard Panels Sales', 'companyId': 4, 'terms': 'x'},
          {'id': 9, 'name': 'Shared', 'companyId': null, 'terms': ''},
        ],
        'defaults': {'1': 5, '4': 2},
      },
    });
    expect(meta.defaultTemplates, {1: 5, 4: 2});
    expect(quoteTemplatesFor(meta.quoteTemplates, 1).map((t) => t.id), [5, 9]);
    expect(quoteTemplatesFor(meta.quoteTemplates, 4).map((t) => t.id), [2, 9]);
    expect(ErpProductsMeta(const {}).quoteTemplates, isEmpty);
  });

  test('clients to quote for: own = theirs, team = also their execs\', all = every client', () {
    final clients = [_client('a', 'me'), _client('b', 'exec'), _client('c', 'other'), _client('d', null)];
    final users = [_user('me'), _user('exec', kamId: 'me'), _user('other')];
    final me = users.first;
    expect(quotableClients(clients, me, ErpLevel.own, users).map((c) => c.id), ['a']);
    expect(quotableClients(clients, me, ErpLevel.team, users).map((c) => c.id), ['a', 'b']);
    expect(quotableClients(clients, me, ErpLevel.all, users).length, 4);
    expect(quotableClients(clients, me, ErpLevel.none, users), isEmpty);
  });

  test('actions by Odoo state', () {
    expect(quoteActions('draft'), (edit: true, confirm: true, cancel: true, toDraft: false));
    expect(quoteActions('sale'), (edit: false, confirm: false, cancel: true, toDraft: false));
    expect(quoteActions('cancel'), (edit: false, confirm: false, cancel: false, toDraft: true));
  });

  test('ERP access "Quotations": stored, needs a Sales level, in the sales role defaults', () {
    final a = ErpAccess.fromMap({'sales': 'own', 'quotes': true});
    expect(a.canQuote, isTrue);
    expect(ErpAccess.fromMap(a.toMap()), a);
    expect(ErpAccess.fromMap({'quotes': true}).canQuote, isFalse);
    expect(ErpAccess.roleDefault(UserRole.salesExec).quotes, isTrue);
    expect(ErpAccess.roleDefault(UserRole.accounting).quotes, isFalse);
  });

  test('saved PDF counts only while the order is unchanged', () {
    final base = {'id': 1, 'name': 'S1', 'writeDate': '2026-12-15 14:07:33'};
    final at = DateTime(2026, 12, 15, 17, 7).millisecondsSinceEpoch;
    final saved = OdooOrder({...base, 'pdf': {'writeDate': '2026-12-15 14:07:33', 'at': at}});
    expect(saved.pdfSavedAt, DateTime.fromMillisecondsSinceEpoch(at));
    expect(saved.withLines(const []).pdfSavedAt, saved.pdfSavedAt);
    expect(OdooOrder({...base, 'pdf': {'writeDate': '2026-12-15 14:05:03', 'at': at}}).pdfSavedAt, isNull);
    expect(OdooOrder(base).pdfSavedAt, isNull);
  });

  test('saved PDF path only while current; preparing flag expires', () {
    final base = {'id': 1, 'name': 'S1', 'writeDate': '2026-12-15 14:07:33'};
    final at = DateTime(2026, 12, 15, 17, 7).millisecondsSinceEpoch;
    final pdf = {'writeDate': '2026-12-15 14:07:33', 'at': at, 'path': 'erp_test_orders/1/S1.pdf', 'name': 'S1.pdf'};
    final saved = OdooOrder({...base, 'pdf': pdf});
    expect(saved.pdfPath, 'erp_test_orders/1/S1.pdf');
    expect(saved.withLines(const []).pdfPath, saved.pdfPath);
    expect(OdooOrder({...base, 'pdf': {...pdf, 'writeDate': 'older'}}).pdfPath, isNull);
    final now = DateTime.now().millisecondsSinceEpoch;
    final busy = OdooOrder({...base, 'pdfBusy': true, 'pdfBusyAt': now});
    expect(busy.pdfPreparing, isTrue);
    expect(busy.withLines(const []).pdfPreparing, isTrue);
    expect(OdooOrder({...base, 'pdfBusy': true, 'pdfBusyAt': now - OdooOrder.pdfBusyMs - 1}).pdfPreparing, isFalse);
    expect(OdooOrder({...base, 'pdfBusy': false, 'pdfBusyAt': now}).pdfPreparing, isFalse);
  });

  test('the warehouse serving a client', () {
    expect(quoteWarehouseFor(companyId: 4, city: 'Jeddah'), whServiceCenter);
    expect(quoteWarehouseFor(companyId: 1, lat: 24.7, lng: 46.7), whRiyadh);
    expect(quoteWarehouseFor(companyId: 1, lat: 26.4, lng: 50.1), whDammam);
    expect(quoteWarehouseFor(companyId: 1, lat: 21.5, lng: 39.2), whJeddah);
    expect(quoteWarehouseFor(companyId: 1, city: 'جدة'), whJeddah);
    expect(quoteWarehouseFor(companyId: 1, city: 'Al Khobar'), whDammam);
    expect(quoteWarehouseFor(companyId: 1, city: 'Riyadh'), whRiyadh);
    expect(quoteWarehouseFor(companyId: 1), whRiyadh);
  });

  test('stock short only for stocked products asking more than is free', () {
    final whs = [
      ErpWarehouse({'id': 1, 'name': 'WH Riyadh', 'company': 1}),
      ErpWarehouse({'id': 7, 'name': 'WH Jeddah', 'company': 1}),
      ErpWarehouse({'id': 10, 'name': 'WH Dammam', 'company': 1}),
      ErpWarehouse({'id': 8, 'name': 'Service Center', 'company': 4}),
    ];
    final p = ErpProduct.fromMap('1', {
      'name': 'SW 002', 'storable': true, 'saleOk': true,
      'stock': {
        '1': {'onHand': 30, 'free': 20},
        '7': {'onHand': 100, 'free': 100},
        '10': {'onHand': 50, 'free': 50},
        '8': {'onHand': 500, 'free': 500},
      },
    });
    QuoteStockShort? check(double asked, {int wh = 1, ErpProduct? product}) =>
        quoteStockShort(product: product ?? p, asked: asked, warehouseId: wh, warehouses: whs, companyId: 1);
    expect(check(20), isNull);
    final short = check(60)!;
    expect(short.free, 20);
    expect(short.asked, 60);
    expect(short.elsewhere, [(7, 100.0)]); // Dammam 50 not enough; Service Center is another company
    expect(check(200)!.elsewhere, isEmpty);
    expect(check(5, wh: 99)!.free, 0); // nothing in that warehouse
    final service = ErpProduct.fromMap('2', {'name': 'Cutting', 'storable': false});
    expect(check(5, product: service), isNull);
  });

  test('a test order keeps its deliveries / invoices; they point back to it', () {
    final o = OdooOrder({'id': 12768, 'name': 'S12768', 'state': 'sale', 'writeDate': 'w', 'deliveryIds': [14240, 14239], 'invoiceIds': [82730], 'docsAt': 5});
    expect(o.deliveryIds, [14240, 14239]);
    expect(o.invoiceIds, [82730]);
    expect(o.docsAt, 5);
    final withLines = o.withLines(const []);
    expect(withLines.deliveryIds, [14240, 14239]);
    expect(withLines.invoiceIds, [82730]);
    expect(OdooOrder({'id': 1}).deliveryIds, isEmpty);
    expect(ErpDelivery({'id': 14240, 'testOrderId': 12768}).withMoves(const []).testOrderId, 12768);
    expect(ErpInvoice({'id': 82730, 'testOrderId': 12768}).withLines(const []).testOrderId, 12768);
    expect(ErpInvoice({'id': 1}).testOrderId, isNull);
  });
}
