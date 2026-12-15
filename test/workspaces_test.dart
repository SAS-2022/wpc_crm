import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/clients/client.dart';
import 'package:wpc_crm/features/home/global_search.dart';
import 'package:wpc_crm/features/home/workspaces.dart';

MenuPage _p(String path, [String? label]) => MenuPage(path: path, icon: Icons.circle, label: label ?? path);

Workspace _w(String id, List<String> paths, {List<String> extra = const []}) => Workspace(
      id: id,
      icon: Icons.circle,
      selected: Icons.circle,
      label: id,
      extraPrefixes: extra,
      pages: [for (final p in paths) _p(p)],
    );

final _all = [
  _w('home', ['/'], extra: ['/plan', '/notifications']),
  _w('field', ['/clients', '/map', '/visits', '/reports']),
  _w('people', ['/attendance', '/attendance/map', '/live', '/users']),
  _w('sales', ['/odoo/analytics', '/odoo']),
  _w('more', ['/more']),
];

Client _client(String id, String name, {String city = '', String phone = '', String? owner}) => Client(
      id: id, vat: '', nameKey: '', name: name, aliases: const [], phone: phone, mobile: '', address: '',
      city: city, tags: '', odooSalesperson: '', googlePin: '', lat: null, lng: null, assignedTo: owner,
      category: 'B', lastVisitAt: null,
    );

void main() {
  group('workspaceFor', () {
    String? ws(String location) => workspaceFor(location, _all)?.id;

    test('pages and the pages below them', () {
      expect(ws('/'), 'home');
      expect(ws('/clients'), 'field');
      expect(ws('/clients/abc/odoo'), 'field');
      expect(ws('/users/chart'), 'people');
      expect(ws('/odoo'), 'sales');
      expect(ws('/odoo/analytics'), 'sales');
    });

    test('extra prefixes: plans and notifications are Home', () {
      expect(ws('/plan/u1/map'), 'home');
      expect(ws('/notifications'), 'home');
    });

    test('pages in no workspace belong to More', () {
      expect(ws('/settings'), 'more');
      expect(ws('/profile'), 'more');
      expect(ws('/leave/1'), 'more');
      expect(workspaceFor('/settings', _all.where((w) => w.id != 'more').toList()), isNull);
    });

    test('"/" covers only the Home page itself', () {
      expect(ws('/mapping'), 'more'); // not '/map', not '/'
    });
  });

  test('pageFor takes the longest match', () {
    final people = _all[2].pages;
    expect(pageFor('/attendance/map', people)!.path, '/attendance/map');
    expect(pageFor('/attendance/report/u1', people)!.path, '/attendance');
    expect(pageFor('/clients', people), isNull);
  });

  group('orderWorkspaces', () {
    const defaults = ['ws:home', 'ws:field', 'ws:people', 'ws:sales', 'ws:more'];

    test('nothing saved = default', () {
      expect(orderWorkspaces(_all, null), defaults);
    });

    test('saved workspace keys', () {
      expect(orderWorkspaces(_all, const ['ws:people', 'ws:home', 'ws:field', 'ws:sales', 'ws:more']),
          ['ws:people', 'ws:home', 'ws:field', 'ws:sales', 'ws:more']);
    });

    test('an old saved page order carries over (first page of a workspace decides)', () {
      // Before workspaces: Live, Home, Clients, Attendance, More … — Sales
      // wasn't in it, so it goes after People, its default predecessor.
      expect(orderWorkspaces(_all, const ['/live', '/', '/clients', '/attendance', '/more']),
          ['ws:people', 'ws:sales', 'ws:home', 'ws:field', 'ws:more']);
    });

    test('unknown entries are ignored, new workspaces go after their default predecessor', () {
      expect(orderWorkspaces(_all, const ['ws:more', '/gone', 'ws:field', 'ws:home']),
          ['ws:more', 'ws:field', 'ws:people', 'ws:sales', 'ws:home']);
    });
  });

  test('orderedPages follows old saved page paths and ignores workspace keys', () {
    final field = _all[1];
    expect([for (final p in orderedPages(field, null)) p.path], ['/clients', '/map', '/visits', '/reports']);
    expect([for (final p in orderedPages(field, const ['ws:field', '/visits', '/clients'])) p.path],
        ['/visits', '/reports', '/clients', '/map']);
  });

  group('global search', () {
    test('pages by name, Arabic letter forms folded', () {
      final pages = [_p('/clients', 'Clients'), _p('/map', 'Client Map'), _p('/hr', 'الإجازات')];
      expect([for (final r in searchPages(pages, 'client')) r.path], ['/clients', '/map']);
      expect([for (final r in searchPages(pages, 'اجازات')) r.path], ['/hr']);
      expect(searchPages(pages, 'zzz'), isEmpty);
    });

    test('clients: name matches first, others show where they matched', () {
      final clients = [
        _client('a', 'Zed Trading', city: 'Noor City'),
        _client('b', 'Noor Showroom', city: 'Riyadh', owner: 'u1'),
      ];
      final r = searchClients(clients, const {'u1': 'Sami'}, 'noor');
      expect([for (final x in r) x.path], ['/clients/b', '/clients/a']);
      expect(r.first.subtitle, 'Riyadh · Sami');
      expect(r.last.subtitle, startsWith('Noor City'));
    });

    test('clients by phone digits', () {
      final r = searchClients([_client('a', 'X', phone: '+966 55 123 4567')], const {}, '0551234');
      expect(r.single.path, '/clients/a');
    });
  });
}
