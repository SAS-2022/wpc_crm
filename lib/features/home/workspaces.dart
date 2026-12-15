import 'package:flutter/widgets.dart';

import 'menu_order.dart';

// Workspaces (2026-12-13, docs/erp_expansion_plan.md step 2): the web side
// menu lists workspaces (Home, Field sales, People, Company, Sales, More)
// instead of ~20 single pages; the pages of the open workspace show as tabs
// above the page. A workspace with no page the person may open is left out.
// New pages go into a workspace here, not as their own side-menu entries.

/// One page of a workspace (a tab).
class MenuPage {
  const MenuPage({required this.path, required this.icon, required this.label, IconData? selected})
      : selected = selected ?? icon;

  final String path;
  final IconData icon;
  final IconData selected;
  final String label;
}

/// A side-menu entry and its pages.
class Workspace {
  const Workspace({
    required this.id,
    required this.icon,
    required this.selected,
    required this.label,
    required this.pages,
    this.extraPrefixes = const [],
  });

  final String id;
  final IconData icon;
  final IconData selected;
  final String label;
  final List<MenuPage> pages;

  /// Other paths that belong here without being a tab (Home: plans,
  /// notifications).
  final List<String> extraPrefixes;

  /// Key saved in `users.menuOrder`.
  String get key => 'ws:$id';

  Workspace withPages(List<MenuPage> p) =>
      Workspace(id: id, icon: icon, selected: selected, label: label, pages: p, extraPrefixes: extraPrefixes);
}

/// How well [path] (a page path) covers [location]: its length when
/// [location] is that page or below it, else -1. '/' covers only '/'.
int _cover(String path, String location) {
  if (path == '/') return location == '/' ? 1 : -1;
  return location == path || location.startsWith('$path/') ? path.length : -1;
}

/// The page of [pages] that [location] is on (longest match: '/attendance/map'
/// over '/attendance'), or null.
MenuPage? pageFor(String location, List<MenuPage> pages) {
  MenuPage? best;
  var bestLen = -1;
  for (final p in pages) {
    final c = _cover(p.path, location);
    if (c > bestLen) {
      best = p;
      bestLen = c;
    }
  }
  return best;
}

/// The workspace [location] belongs to: the one with the longest matching
/// page or extra prefix; pages in no workspace (settings, profile, leave …,
/// all opened from More) belong to `more` when it's there.
Workspace? workspaceFor(String location, List<Workspace> workspaces) {
  Workspace? best;
  var bestLen = -1;
  for (final w in workspaces) {
    for (final path in [for (final p in w.pages) p.path, ...w.extraPrefixes]) {
      final c = _cover(path, location);
      if (c > bestLen) {
        best = w;
        bestLen = c;
      }
    }
  }
  return best ?? workspaces.where((w) => w.id == 'more').firstOrNull;
}

/// Workspace keys in the person's saved order. [saved] may hold workspace
/// keys (since 2026-12-13) or page paths (the side menu before workspaces):
/// a page path stands for its workspace, first mention wins, so an old
/// custom order carries over.
List<String> orderWorkspaces(List<Workspace> workspaces, List<String>? saved) {
  final keys = [for (final w in workspaces) w.key];
  if (saved == null || saved.isEmpty) return keys;
  final mapped = <String>[];
  for (final s in saved) {
    final key = s.startsWith('ws:') ? s : _keyOfPath(s, workspaces);
    if (key != null && !mapped.contains(key)) mapped.add(key);
  }
  return orderMenu(keys, mapped);
}

String? _keyOfPath(String path, List<Workspace> workspaces) {
  for (final w in workspaces) {
    if (w.pages.any((p) => p.path == path)) return w.key;
  }
  return null;
}

/// The tabs of [w] in the person's saved page order (old saved page paths
/// still order the tabs), else the default.
List<MenuPage> orderedPages(Workspace w, List<String>? saved) {
  final byPath = {for (final p in w.pages) p.path: p};
  final pageSaved = saved?.where((s) => !s.startsWith('ws:')).toList();
  return [for (final p in orderMenu([for (final p in w.pages) p.path], pageSaved)) byPath[p]!];
}
