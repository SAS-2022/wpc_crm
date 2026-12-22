import '../../core/app_user.dart';
import '../settings/page_access.dart';

// The People map (2026-12-22, user: Live tracking, the Employee Map and Route
// history "are all the same and don't need three tabs"): one page at /people.
// What it shows follows the three old pages' rights, each with its Page access
// switch: positions + live filters (Live tracking or Route history), the
// attendance filters and details (Employee Map), the Route history button.

typedef PeopleMapViews = ({bool live, bool history, bool attendance});

PeopleMapViews peopleMapViews(AppUser me, PageAccess access) => (
  live: me.seesLiveTracking && access.allowsUser(me, AppPage.liveTracking),
  history: me.seesRouteHistory && access.allowsUser(me, AppPage.routeHistory),
  attendance: me.seesEmployeesMap && access.allowsUser(me, AppPage.employeesMap),
);

/// [me] gets the People map tab.
bool seesPeopleMap(AppUser me, PageAccess access) {
  final v = peopleMapViews(me, access);
  return v.live || v.history || v.attendance;
}

/// The People map address for an old page's one (bookmarks, notifications,
/// links from Visits / Reports / Phone status): `/live?ids=` keeps the ids,
/// `/history?uid=&date=` opens that person's route (today without a date),
/// `/attendance/map` the map. Null: not an old address.
String? peopleMapRedirect(Uri old, {required DateTime today}) {
  final q = old.queryParameters;
  switch (old.path) {
    case '/live':
      return Uri(path: '/people', queryParameters: {if ((q['ids'] ?? '').isNotEmpty) 'ids': q['ids']!}.nullIfEmpty).toString();
    case '/attendance/map':
      return '/people';
    case '/history':
      final uid = q['uid'] ?? '';
      if (uid.isEmpty) return '/people';
      return Uri(path: '/people', queryParameters: {'uid': uid, 'route': q['date'] ?? dayKeyOf(today)}).toString();
  }
  return null;
}

String dayKeyOf(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

extension on Map<String, String> {
  Map<String, String>? get nullIfEmpty => isEmpty ? null : this;
}
