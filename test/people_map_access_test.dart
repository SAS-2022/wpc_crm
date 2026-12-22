import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/app_user.dart';
import 'package:wpc_crm/features/settings/page_access.dart';
import 'package:wpc_crm/features/tracking/people_map_access.dart';

// People map (2026-12-22): Live tracking, Route history and the Employee Map
// in one page; old addresses lead there; Page access per part.
void main() {
  AppUser user(UserRole role) => AppUser.fromMap('u1', {'name': 'A', 'email': 'a@x', 'role': role.value, 'active': true});
  final today = DateTime(2026, 12, 22);

  test('old addresses lead to the People map', () {
    String? go(String s) => peopleMapRedirect(Uri.parse(s), today: today);
    expect(go('/live'), '/people');
    expect(go('/live?ids=a,b'), '/people?ids=a%2Cb');
    expect(go('/attendance/map'), '/people');
    expect(go('/history'), '/people');
    expect(go('/history?uid=x'), '/people?uid=x&route=2026-12-22'); // today's route
    expect(go('/history?uid=x&date=2026-12-01'), '/people?uid=x&route=2026-12-01');
    expect(go('/reports'), isNull);
  });

  test('views follow the rights and Page access; the tab while any part is on', () {
    final sm = user(UserRole.salesManager);
    var v = peopleMapViews(sm, PageAccess.defaults);
    expect([v.live, v.history, v.attendance], [true, true, true]);
    expect(PageAccess.defaults.allowsLocation(sm, '/people'), isTrue);

    var access = PageAccess.defaults.turned(AppPage.liveTracking, UserRole.salesManager, false);
    v = peopleMapViews(sm, access);
    expect([v.live, v.history, v.attendance], [false, true, true]);
    access = access
        .turned(AppPage.routeHistory, UserRole.salesManager, false)
        .turned(AppPage.employeesMap, UserRole.salesManager, false);
    expect(seesPeopleMap(sm, access), isFalse);
    expect(access.allowsLocation(sm, '/people'), isFalse);

    final exec = user(UserRole.salesExec);
    expect(seesPeopleMap(exec, PageAccess.defaults), isFalse);
  });
}
