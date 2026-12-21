import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/erp/accounting/erp_accounting.dart';
import 'package:wpc_crm/features/odoo/odoo_client_data.dart';
import 'package:wpc_crm/features/visits/visit.dart';
import 'package:wpc_crm/features/whatsapp/wa_client_panel.dart';
import 'package:wpc_crm/features/whatsapp/wa_links.dart';

void main() {
  test('links are found, trailing punctuation left outside', () {
    final p = waLinkParts('See https://wpc.sa/x. and www.google.com, ok');
    expect([for (final x in p) x.text], ['See ', 'https://wpc.sa/x', '. and ', 'www.google.com', ', ok']);
    expect(p[1].url.toString(), 'https://wpc.sa/x');
    expect(p[3].url.toString(), 'https://www.google.com');
    expect(p[0].url, isNull);
  });

  test('a bracket that belongs to the link stays, Arabic comma does not', () {
    final p = waLinkParts('(https://en.wikipedia.org/wiki/A_(b))، شكرا');
    expect(p[1].text, 'https://en.wikipedia.org/wiki/A_(b)');
    expect(p.last.text, ')، شكرا');
  });

  test('text without links is one plain part', () {
    expect(waLinkParts('hello'), [(text: 'hello', url: null)]);
  });

  test('map links', () {
    bool m(String s) => isMapLink(Uri.parse(s));
    expect(m('https://maps.app.goo.gl/AbC123'), isTrue);
    expect(m('https://goo.gl/maps/xyz'), isTrue);
    expect(m('https://www.google.com/maps/place/Riyadh/@24.7,46.6,12z'), isTrue);
    expect(m('https://www.google.com.sa/maps?q=24.7,46.6'), isTrue);
    expect(m('https://maps.google.com/?q=1,2'), isTrue);
    expect(m('https://waze.com/ul?ll=1,2'), isTrue);
    expect(m('https://maps.apple.com/?ll=1,2'), isTrue);
    expect(m('https://www.google.com/search?q=maps'), isFalse);
    expect(m('https://goo.gl/abc'), isFalse);
    expect(m('https://wpc.sa/maps'), isFalse);
  });

  test('client panel: newest first, empty quotations / cancelled / drafts left out', () {
    OdooOrder o(int id, String state, String date, {int lines = 1}) =>
        OdooOrder({'id': id, 'name': 'S$id', 'state': state, 'date': date, 'lineCount': lines, 'total': lines == 0 ? 0.0 : 100.0});
    ErpInvoice inv(int id, String state, String day) => ErpInvoice({'id': id, 'name': 'INV$id', 'state': state, 'day': day});
    Visit v(String id, DateTime at) => Visit(
          id: id, clientId: 'c', clientName: '', salesExecId: 'u', checkedInAt: at, notes: '',
          distanceMeters: null, accuracy: null, mocked: false);
    final r = waClientRecords(
      orders: [
        o(1, 'draft', '2026-12-01'),
        o(2, 'sent', '2026-12-10'),
        o(3, 'draft', '2026-12-12', lines: 0),
        o(4, 'sale', '2026-11-01'),
        o(5, 'cancel', '2026-12-15'),
        o(6, 'sale', '2026-12-05'),
      ],
      invoices: [inv(1, 'posted', '2026-11-02'), inv(2, 'draft', '2026-12-01'), inv(3, 'posted', '2026-12-03'), inv(4, 'cancel', '2026-12-04')],
      visits: [v('a', DateTime(2026, 12, 1)), v('b', DateTime(2026, 12, 9))],
    );
    expect([for (final x in r.quotations) x.id], [2, 1]);
    expect([for (final x in r.orders) x.id], [6, 4]);
    expect([for (final x in r.invoices) x.id], [3, 1]);
    expect([for (final x in r.visits) x.id], ['b', 'a']);
  });
}
