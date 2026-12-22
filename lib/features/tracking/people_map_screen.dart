import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_user.dart';
import '../../core/city_areas.dart';
import '../../core/map_controls.dart';
import '../../core/providers.dart';
import '../../core/search_text.dart';
import '../../core/time_ago.dart';
import '../../l10n/app_localizations.dart';
import '../attendance/attendance_day.dart' show DayStatus;
import '../attendance/employee_map_data.dart';
import '../attendance/poke.dart' show PokeButton;
import '../attendance/site_markers.dart';
import '../settings/app_settings.dart';
import '../settings/page_access.dart';
import '../attendance/site_now.dart';
import '../attendance/work_sites.dart';
import '../clients/client_tags.dart';
import '../clients/clients_map_screen.dart' show gmPinColor, managerPinColor, showsAsManager, stripedPin;
import '../clients/person_style.dart';
import '../devices/device_status.dart';
import '../devices/quiet_reason_text.dart';
import '../home/app_shell.dart' show wideLayoutWidth;
import '../hr/hr_people.dart' show departmentsProvider;
import '../notifications/notifications.dart' show peopleUnder, seesGmLocation;
import '../reports/route_day.dart';
import '../users/companies.dart';
import '../users/company_filter.dart';
import '../users/people_filter.dart';
import '../users/users_repository.dart';
import 'live_data.dart';
import 'people_map_access.dart';
import 'motion.dart';
import 'tracking_schedule.dart';
import 'work_hours.dart';

// The People map (2026-12-22, user: Live tracking, the Employee Map and Route
// history "are all the same and don't need three tabs"): one page at /people
// (the old addresses lead here) and the logistics manager's Drivers page.
// - The map, the filter card (regions, companies, sites), the list / details
//   pane on the right (web) or the sheet (phones).
// - The list: group chips (All / Sales / Drivers / Other employees, a
//   department menu), attendance chips (on site, left, not checked in …) and
//   live chips (live now, not live, phone problem); within a row any of the
//   ticked, across rows both. Each row: attendance and live state.
// - A person: ← back, then Route history · Phone status · Google Maps · Call,
//   then attendance today, position, phone (folded unless something's wrong).
// - Route history opens in the pane (today), drawn on the map; ← steps back
//   route → person → list. The address follows (?uid=&route=) on the web, so
//   the browser's Back works; phones' back button steps back the same way.
// What shows follows the old pages' rights + Page access (people_map_access.dart).

enum PeopleMapMode { people, drivers }

/// Live chips (2026-12-22).
enum _LiveFilter { live, notLive, problem }

/// Live tracking's groups (drivers apart 2026-10-20, other employees
/// 2026-11-01); everyone together is the default (user 2026-11-16).
enum _Group { all, sales, drivers, staff }

/// A person as the map and the list show them, whatever the mode.
/// GPS switched off: last position as a grey circle with darker stripes.
final gpsOffFill = Colors.grey.shade400;
final gpsOffStripes = Colors.grey.shade700.withValues(alpha: 0.6);
final gpsOffText = Colors.grey.shade900;

class _Pin {
  const _Pin({
    required this.user,
    required this.loc,
    required this.color,
    required this.line,
    this.fill = Colors.white,
    this.textColor,
    this.faded = false,
    this.mocked = false,
    this.trailing,
    this.siteNow,
    this.order = 0,
    this.status,
    this.gap = false,
    this.striped = false,
    this.stripeColor,
    this.live,
    this.problem = false,
    this.hasRoute = false,
  });

  /// Live chips: live now / not live (null = neither is known).
  final _LiveFilter? live;

  /// A phone problem (live chip "Phone problem").
  final bool problem;

  /// GPS is kept for them (Route history).
  final bool hasRoute;

  /// Managers: a thin white circle between the blue and the ring.
  final bool gap;

  /// Key account managers: diagonal white stripes over the blue; GPS off:
  /// dark grey stripes on grey ([stripeColor]).
  final bool striped;
  final Color? stripeColor;

  final AppUser user;
  final LiveLocation? loc;

  /// State colour: ring and initials.
  final Color color;
  final String line;
  final Color fill;
  final Color? textColor;

  /// An older position (or none): grey, as on the map.
  final bool faded;
  final bool mocked;
  final Widget? trailing;

  /// The work site they're at now (for the site filter).
  final String? siteNow;

  /// Sort key before the name.
  final int order;

  /// Employee Map: the status chip they count under.
  final EmployeeFilter? status;
}

class PeopleMapScreen extends ConsumerStatefulWidget {
  const PeopleMapScreen({super.key, required this.mode, this.onlyIds, this.personId, this.date});

  final PeopleMapMode mode;

  /// Opened from Phone status with a search or "Problems only" on: just the
  /// people that page showed (`/people?ids=a,b`; user 2026-11-02).
  final Set<String>? onlyIds;

  /// The person to open (`?uid=`) and, with [date] ('yyyy-MM-dd', `?route=`),
  /// their route of that day.
  final String? personId;
  final String? date;

  @override
  ConsumerState<PeopleMapScreen> createState() => _PeopleMapScreenState();
}

class _PeopleMapScreenState extends ConsumerState<PeopleMapScreen> {
  GoogleMapController? _map;
  late final _icons = MarkerIcons(() {
    if (mounted) setState(() {});
  }, zoom: 6);
  Timer? _tick;
  final _sheet = DraggableScrollableController();
  final _search = TextEditingController();
  final _route = RouteDay();

  /// What the map was last fitted to.
  String? _fitKey;

  SaudiRegion? _region;
  String? _siteId;

  /// The site was picked by tapping its circle / icon: the people there now,
  /// then (separator "Outside the site") the site's people elsewhere
  /// (2026-11-16, user; 2026-11-15 it was only the people there now).
  bool _siteNowOnly = false;

  /// Zoom when a person or a site is clicked — the same for both, set in
  /// App settings (2026-11-15, user).
  double get _focusZoom =>
      (ref.read(appSettingsProvider).value ?? AppSettings.defaults)[AppSetting.mapFocusZoom].toDouble();

  /// Map zoom, for the site circles' smallest size.
  double _zoom = 6;
  String _query = '';
  _Group _group = _Group.all;
  late Set<String>? _onlyIds = widget.onlyIds;

  /// Department id, '' = no department, null = all.
  String? _department;

  /// Attendance chips and live chips.
  final _statuses = <EmployeeFilter>{};
  final _live = <_LiveFilter>{};

  /// The person whose details are open (pane / sheet) and the day of their
  /// route when it's open.
  late String? _selected = widget.personId;
  late DateTime? _routeDay = _parseDay(widget.personId, widget.date);

  /// The phone section opened by hand (folded when all is well).
  bool _phoneOpen = false;
  final _phoneKey = GlobalKey();

  static DateTime? _parseDay(String? uid, String? s) => uid == null ? null : DateTime.tryParse(s ?? '');

  static DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    // Keeps "5 min ago", live / old positions and "late" current.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void didUpdateWidget(PeopleMapScreen old) {
    super.didUpdateWidget(old);
    // Opened again with another person or day (e.g. from the Visits list),
    // or the browser's Back / Forward.
    if (widget.personId != old.personId || widget.date != old.date) {
      _selected = widget.personId;
      _routeDay = _parseDay(widget.personId, widget.date);
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _map?.dispose();
    _sheet.dispose();
    _search.dispose();
    super.dispose();
  }

  /// A filter changed: back to the list (the person may not be in it).
  void _filtered(VoidCallback change) {
    setState(change);
    if (_selected != null) _show(null);
  }

  /// Opens [uid] (null = the list) and, with [route], their route of that day.
  /// On the web the address follows, so the browser's Back steps back too
  /// (not when the page was pushed: going would drop the pages under it).
  void _show(String? uid, {DateTime? route}) {
    setState(() {
      if (uid != _selected) _phoneOpen = false;
      _selected = uid;
      _routeDay = uid == null ? null : route;
      if (uid == null) _fitKey = null; // back to everyone shown
    });
    if (!kIsWeb || context.canPop()) return;
    final q = {
      if (_onlyIds != null) 'ids': _onlyIds!.join(','),
      'uid': ?uid,
      if (uid != null && route != null) 'route': dayKeyOf(route),
    };
    final target = Uri(path: widget.mode == PeopleMapMode.drivers ? '/drivers' : '/people', queryParameters: q.isEmpty ? null : q);
    if (GoRouterState.of(context).uri.toString() != target.toString()) context.go(target.toString());
  }

  /// One step back: route → person → list.
  void _back() => _routeDay != null ? _show(_selected) : _show(null);

  void _select(_Pin p, bool wide) {
    _show(p.user.id);
    if (p.loc != null) {
      _map?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(p.loc!.lat, p.loc!.lng), _focusZoom));
    }
    if (!wide && _sheet.isAttached) {
      _sheet.animateTo(0.5, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _tapSite(WorkSite s, bool wide) {
    _filtered(() {
      _siteId = s.id;
      _siteNowOnly = true;
    });
    if (!wide && _sheet.isAttached) {
      _sheet.animateTo(0.5, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  /// "Driving", "Walking", "Idle for 23 min" (from 5 min on) or "Stopped".
  String? _motion(AppLocalizations l10n, LiveLocation? loc, DateTime now) {
    if (loc?.motion == null) return null;
    final idle = idleFor(
      motion: loc!.motion,
      stillSince: loc.stillSince,
      fixAt: loc.fixAt,
      updatedAt: loc.updatedAt,
      now: now,
    );
    String duration(Duration d) =>
        d.inMinutes < 60 ? l10n.durationMinutes(d.inMinutes) : l10n.durationHoursMinutes(d.inHours, d.inMinutes % 60);
    return switch (loc.motion!) {
      Motion.driving => l10n.motionDriving,
      Motion.walking => l10n.motionWalking,
      Motion.still => idle != null && idle >= idleShownAfter ? l10n.motionIdleFor(duration(idle)) : l10n.motionStopped,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final me = ref.watch(currentUserProvider).value;
    final users = ref.watch(usersProvider).value ?? const <AppUser>[];
    final byId = {for (final u in users) u.id: u};
    final now = DateTime.now();
    final wide = MediaQuery.sizeOf(context).width >= wideLayoutWidth;
    final companyId = ref.watch(peopleCompanyProvider);
    final activeSites = [
      for (final s in ref.watch(workSitesProvider).value ?? const <WorkSite>[])
        if (s.active) s,
    ];
    final territory = ref.watch(territoryRegionsProvider);
    bool ofCompany(AppUser u) => companyId == null || u.companyId == companyId;

    // ---- What this person may see (the old pages' rights + Page access) ----
    final access = ref.watch(pageAccessProvider).value ?? PageAccess.defaults;
    final driversOnly = widget.mode == PeopleMapMode.drivers;
    final views = me == null ? (live: false, history: false, attendance: false) : peopleMapViews(me, access);
    // Positions + live chips (Live tracking or Route history), attendance
    // chips and details (Employee Map).
    final positions = driversOnly || views.live || views.history;
    final attendanceOn = !driversOnly && views.attendance;

    // Today's attendance of the people [me] may see: the same colours on
    // every people map (user 2026-11-16).
    final everyone = employeePeople(ref, now);
    final attendanceOf = {for (final p in everyone) p.user.id: p};
    String? at(EmployeeOnMap p) => siteNow(
      sites: activeSites,
      lat: p.loc?.lat,
      lng: p.loc?.lng,
      accuracy: p.loc?.accuracy,
      at: p.loc?.updatedAt,
      now: now,
      inside: p.result != null && p.result!.checkInAt != null && !p.result!.closed && p.result!.inside,
      events: p.record?.events ?? const [],
    );

    /// The one colour rule: attendance status (on site green, out yellow,
    /// not checked in red, checked out burgundy, …, no attendance blue-grey);
    /// managers / department heads blue (2026-11-14) with the ring green at
    /// a site, yellow elsewhere (2026-11-16); grey fill = older position.
    ({Color color, Color fill, Color? textColor}) look(
      AppUser u,
      EmployeeOnMap? e, {
      required bool live,
      String? siteHere,
    }) {
      if (showsAsManager(u)) {
        final here =
            (e != null ? at(e) : siteHere) != null || (e != null && e.loc == null && e.day?.status == DayStatus.onSite);
        return (
          color: here ? onSiteColor(u) : awayColor(u),
          // The GM burgundy (user 2026-11-17), other managers blue.
          fill: (u.role == UserRole.gm ? gmPinColor : managerPinColor).withValues(alpha: live ? 1 : 0.45),
          textColor: Colors.white,
        );
      }
      return (
        color: e != null ? employeeStatusColor(context, e) : Colors.blueGrey,
        fill: live ? Colors.white : Colors.grey.shade300,
        textColor: null,
      );
    }

    // ---- Live positions of the people [me] may follow ----
    final onlyIds = _onlyIds;
    var liveUsers = <AppUser>[];
    var staffIds = <String>{};
    LiveLocation? Function(String id) liveLoc = (_) => null;
    LiveState Function(String id) liveStateOf = (_) => LiveState.offline;
    String Function(String id) liveStatus = (_) => '';
    String? Function(String id) liveReason = (_) => null;
    Presence? Function(String id) presenceOf = (_) => null;
    bool Function(String id) gpsOffOf = (_) => false;
    if (positions) {
      final presence = ref.watch(presenceProvider).value ?? const <String, Presence>{};
      // Department heads, logistics / factory managers, warehouse supervisors
      // (2026-11-14): only the people under them (the logistics manager also
      // every driver); KAM: their team; SM / GM: everyone.
      final teamScoped = me?.teamScopedMaps ?? true;
      final team = me == null ? const <String>{} : {for (final u in peopleUnder(me, users)) u.id};
      final gmVisible = me != null && seesGmLocation(me, users);
      bool inTeam(AppUser u) => team.contains(u.id) || (u.role.isDriver && (me?.can.managesDrivers ?? false));
      final tracked = users.where((u) {
        if (!u.active || !u.locationTracked) return false;
        if (driversOnly && !u.role.isDriver) return false;
        // The GM (tracked since 2026-11-17): only department heads and GMs.
        if (u.role == UserRole.gm) return me != null && (u.id == me.id || gmVisible);
        if (me?.kamOnly == true) return u.id == me!.id || u.kamId == me.id;
        if (teamScoped) return inTeam(u);
        return true;
      }).toList();
      // Everyone else whose GPS is recorded for attendance (sales manager /
      // GM: all of them; department heads: their own people).
      final staffGroup = !driversOnly && ((me?.seesAllPeople ?? false) || teamScoped);
      final staffAll = !staffGroup
          ? const <AppUser>[]
          : users.where((u) => u.recordsGps && !u.locationTracked && (!teamScoped || team.contains(u.id))).toList();
      staffIds = {for (final u in staffAll) u.id};
      liveUsers = [...tracked, ...staffAll];
      bool isRecorded(String id) => staffIds.contains(id);
      final staffKey = (DateFormat('yyyy-MM-dd').format(now), (staffIds.toList()..sort()).join(','));
      final liveLocs = ref.watch(liveLocationsProvider).value ?? const <String, LiveLocation>{};
      final recordedLocs = staffIds.isEmpty
          ? const <String, LiveLocation>{}
          : ref.watch(recordedLocationsProvider(staffKey)).value ?? const <String, LiveLocation>{};
      LiveLocation? locationOf(String id) => isRecorded(id) ? recordedLocs[id] : liveLocs[id];
      LiveState stateOf(String id) =>
          isRecorded(id) ? recordedState(recordedLocs[id], now) : liveState(liveLocs[id], presence[id], now);
      // Why someone who should share sends nothing (2026-11-04).
      final devices = ref.watch(deviceStatusesProvider).value ?? const <String, DeviceStatus>{};
      final hours = ref.watch(workHoursProvider).value ?? WorkHours.defaults;
      final schedules = ref.watch(trackingSchedulesProvider).value ?? const <String, TrackingSchedule>{};
      String? reasonOf(String id) {
        final u = byId[id];
        if (u == null) return null;
        final recorded = isRecorded(id);
        final shares = (schedules[id] ?? const TrackingSchedule.standard()).isOn(
          now,
          hours,
          driver: u.role.isDriver,
          recordOnly: u.recordsGps,
          officeHours: u.role.tracksOfficeHours,
          days: u.workSchedule?.days,
        );
        if (!shares) return null;
        final loc = locationOf(id);
        final why = quietReason(
          device: devices[id],
          presence: recorded ? null : presence[id],
          lastPosition: loc?.updatedAt,
          now: now,
        );
        return why == null
            ? null
            : quietLine(
                context,
                why,
                loc?.updatedAt,
                now,
                reportAt: quietReportAt(device: devices[id], presence: recorded ? null : presence[id]),
              );
      }

      String status(String id) {
        final loc = locationOf(id);
        final state = stateOf(id);
        final recorded = isRecorded(id);
        if (state == LiveState.offline || (recorded && state != LiveState.live)) {
          final why = reasonOf(id);
          if (why != null) return why;
        }
        if (recorded) {
          if (loc == null) return l10n.noPositionRecordedToday;
          return state == LiveState.live
              ? l10n.liveUpdated(timeAgo(context, loc.updatedAt, now))
              : l10n.lastPositionRecorded(timeAgo(context, loc.updatedAt, now));
        }
        final p = presence[id];
        if (loc == null && p == null) return l10n.noLocationYet;
        return switch (state) {
          LiveState.live => [
            l10n.liveUpdated(timeAgo(context, loc?.updatedAt, now)),
            ?_motion(l10n, loc, now),
          ].join(' · '),
          LiveState.stale =>
            p != null && !p.gpsOn
                ? [l10n.liveGpsOff, if (loc != null) l10n.lastPositionRecorded(timeAgo(context, loc.updatedAt, now))].join(' · ')
                : l10n.liveNoFix(timeAgo(context, loc?.updatedAt, now)),
          LiveState.offDuty => l10n.liveOffDuty,
          LiveState.offline => l10n.liveOffline(timeAgo(context, p?.lastSeen ?? loc?.updatedAt, now)),
        };
      }

      liveLoc = locationOf;
      liveStateOf = stateOf;
      liveStatus = status;
      liveReason = reasonOf;
      presenceOf = (id) => isRecorded(id) ? null : presence[id];
      gpsOffOf = (id) => gpsSetting(device: devices[id], presence: isRecorded(id) ? null : presence[id]) == false;
    }
    final liveIds = {for (final u in liveUsers) u.id};

    // ---- One pin per person: live and / or attendance ----
    const stateOrder = {LiveState.live: 0, LiveState.stale: 1, LiveState.offDuty: 2, LiveState.offline: 3};
    _Pin pin(AppUser u) {
      final e = attendanceOn ? attendanceOf[u.id] : null;
      final inLive = liveIds.contains(u.id);
      final loc = inLive ? liveLoc(u.id) : e?.loc;
      final isLive = inLive ? liveStateOf(u.id) == LiveState.live : (e?.live ?? false);
      final here = e != null
          ? at(e)
          : siteNow(sites: activeSites, lat: loc?.lat, lng: loc?.lng, accuracy: loc?.accuracy, at: loc?.updatedAt, now: now);
      // Same colours everywhere (user 2026-11-16).
      final c = look(u, attendanceOf[u.id], live: isLive, siteHere: here);
      final phoneTrouble = (e?.report.problemCount ?? 0) > 0 || (inLive && liveReason(u.id) != null);
      // GPS switched off: the last position stays on the map as a grey
      // striped circle (user 2026-12-22); the ring keeps the attendance colour.
      final gpsOff = loc != null &&
          !isLive &&
          (inLive
              ? gpsOffOf(u.id)
              : e != null && (e.report.quiet == QuietReason.gpsOff || gpsSetting(device: e.report.status, presence: null) == false));
      return _Pin(
        user: u,
        loc: loc,
        color: c.color,
        gap: showsAsManager(u),
        striped: gpsOff || stripedPin(u),
        stripeColor: gpsOff ? gpsOffStripes : null,
        fill: gpsOff ? gpsOffFill : c.fill,
        textColor: gpsOff ? gpsOffText : c.textColor,
        faded: !isLive,
        mocked: loc?.mocked ?? false,
        line: [
          if (e != null) [employeeRowLine(context, l10n, e), e.siteName].where((s) => s.isNotEmpty).join(' · '),
          if (inLive) e == null && staffIds.contains(u.id) ? '${u.role.label(l10n)} · ${liveStatus(u.id)}' : liveStatus(u.id),
        ].join('\n'),
        trailing: phoneTrouble
            ? Tooltip(
                message: e != null && e.report.quiet != null
                    ? quietLine(context, e.report.quiet!, e.report.lastPosition, now, reportAt: e.report.quietAt)
                    : e != null && e.report.problemCount > 0
                    ? l10n.phoneStatusProblems(e.report.problemCount)
                    : liveReason(u.id) ?? l10n.pmPhoneProblem,
                child: Icon(Icons.phonelink_erase, color: theme.colorScheme.error, size: 20),
              )
            : null,
        siteNow: here,
        // Located first, then live state, then attendance status.
        order: (loc == null ? 1000 : 0) + (inLive ? stateOrder[liveStateOf(u.id)]! * 10 : 40) + (e?.filter.index ?? 9),
        status: e?.filter,
        live: inLive || e != null ? (isLive ? _LiveFilter.live : _LiveFilter.notLive) : null,
        problem: phoneTrouble,
        hasRoute: inLive || u.locationTracked || u.recordsGps,
      );
    }

    final candidates = <_Pin>[
      for (final u in {
        ...liveUsers,
        if (attendanceOn) ...[for (final e in everyone) e.user],
      })
        if (onlyIds == null || onlyIds.contains(u.id)) pin(u),
    ];
    final pins = [
      for (final p in candidates)
        if (ofCompany(p.user)) p,
    ];
    final locOf = {for (final p in candidates) p.user.id: p.loc};

    // ---- Shared filters: region, company (above), site, search ----
    final region = _region;
    bool inRegion(SaudiRegion? r, _Pin p) => personInRegion(
      r,
      lat: p.loc?.lat,
      lng: p.loc?.lng,
      siteIds: p.user.workSiteIds,
      sites: activeSites,
      territory: territory[p.user.id],
    );
    final sites = sitesOfCompany([
      for (final s in activeSites)
        if (region == null || region.contains(s.lat, s.lng)) s,
    ], companyId);
    final site = sites.where((s) => s.id == _siteId).firstOrNull;
    final q = foldSearch(_query);
    final scoped = [
      for (final p in pins)
        if (inRegion(region, p) &&
            (site == null ||
                (_siteNowOnly
                    // Tapped site: everyone there now or assigned to it,
                    // listed apart by presence (user 2026-11-16).
                    ? p.siteNow == site.id || p.user.workSiteIds.contains(site.id)
                    : showsUnderSite(site.id, now: p.siteNow, assigned: p.user.workSiteIds))) &&
            searchHas(p.user.name, q))
          p,
    ];

    // ---- Groups (All / Sales / Drivers / Other employees) + department ----
    // By main role, not by live tracking (2026-12-22, user: an operator with
    // live tracking switched on showed under Sales team).
    _Group personGroup(AppUser u) => u.role.isDriver
        ? _Group.drivers
        : u.role.isSales
        ? _Group.sales
        : _Group.staff;
    final groupCounts = <_Group, int>{_Group.all: scoped.length};
    for (final p in scoped) {
      groupCounts[personGroup(p.user)] = (groupCounts[personGroup(p.user)] ?? 0) + 1;
    }
    final groupsPresent = {for (final p in pins) personGroup(p.user)};
    final showGroups = !driversOnly && groupsPresent.length > 1;
    final group = driversOnly
        ? _Group.drivers
        : showGroups && (_group == _Group.all || groupsPresent.contains(_group))
        ? _group
        : _Group.all;
    final inGroup = group == _Group.all
        ? scoped
        : [
            for (final p in scoped)
              if (personGroup(p.user) == group) p,
          ];
    final departments = ref.watch(departmentsProvider).value ?? defaultDepartments;
    final deptCounts = <String, int>{};
    for (final p in inGroup) {
      deptCounts[p.user.departmentId ?? ''] = (deptCounts[p.user.departmentId ?? ''] ?? 0) + 1;
    }
    // A department with nobody left counts as not picked.
    final dept = deptCounts.containsKey(_department) ? _department : null;
    final deptOptions = [
      for (final d in departments)
        if ((deptCounts[d.id] ?? 0) > 0) (d.id, d.label(lang)),
      if ((deptCounts[''] ?? 0) > 0) ('', l10n.noDepartment),
    ];
    final base = [
      for (final p in inGroup)
        if (dept == null || (p.user.departmentId ?? '') == dept) p,
    ];
    int n(_Group g) => groupCounts[g] ?? 0;
    final groupChips = !showGroups && onlyIds == null && deptOptions.length < 2
        ? null
        : Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showGroups)
                for (final (g, icon, label) in [
                  (_Group.all, Icons.groups_outlined, '${l10n.all} (${n(_Group.all)})'),
                  (_Group.sales, Icons.storefront_outlined, l10n.salesTeamCount(n(_Group.sales))),
                  (_Group.drivers, Icons.local_shipping_outlined, l10n.driversCount(n(_Group.drivers))),
                  (_Group.staff, Icons.badge_outlined, l10n.otherEmployeesCount(n(_Group.staff))),
                ])
                  // Groups with nobody under the other filters are left out.
                  if (g == _Group.all || g == group || n(g) > 0)
                    ChoiceChip(
                      avatar: Icon(icon, size: 18),
                      label: Text(label),
                      selected: group == g,
                      showCheckmark: false,
                      // A department of the old group means nothing here (user 2026-11-11).
                      onSelected: (_) => _filtered(() {
                        _group = g;
                        _department = null;
                      }),
                    ),
              if (deptOptions.length > 1)
                PopupMenuButton<String>(
                  tooltip: l10n.department,
                  onSelected: (id) => _filtered(() => _department = id == '*' ? null : id),
                  itemBuilder: (_) => [
                    CheckedPopupMenuItem(value: '*', checked: dept == null, child: Text(l10n.pmAllDepartments)),
                    for (final (id, label) in deptOptions)
                      CheckedPopupMenuItem(value: id, checked: dept == id, child: Text('$label (${deptCounts[id]})')),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.apartment, size: 18),
                    backgroundColor: dept == null ? null : theme.colorScheme.secondaryContainer,
                    label: Text(
                      dept == null
                          ? l10n.pmAllDepartments
                          : deptOptions.where((o) => o.$1 == dept).firstOrNull?.$2 ?? l10n.department,
                    ),
                    deleteIcon: const Icon(Icons.arrow_drop_down),
                    onDeleted: null,
                  ),
                ),
              if (onlyIds != null)
                InputChip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.phone_android, size: 16),
                  label: Text(l10n.fromPhoneStatus(onlyIds.length)),
                  onDeleted: () => _filtered(() => _onlyIds = null),
                ),
            ],
          );

    // ---- Attendance chips and live chips ----
    final statusCounts = {for (final f in EmployeeFilter.values) f: base.where((p) => p.status == f).length};
    final pickedStatus = {
      for (final f in _statuses)
        if (statusCounts[f]! > 0) f,
    };
    bool liveMatch(_Pin p, _LiveFilter f) => f == _LiveFilter.problem ? p.problem : p.live == f;
    final liveCounts = {for (final f in _LiveFilter.values) f: base.where((p) => liveMatch(p, f)).length};
    final pickedLive = {
      for (final f in _live)
        if (liveCounts[f]! > 0) f,
    };
    var shown = [
      for (final p in base)
        if ((pickedStatus.isEmpty || pickedStatus.contains(p.status)) &&
            (pickedLive.isEmpty || pickedLive.any((f) => liveMatch(p, f))))
          p,
    ];
    List<Color> chipColors(EmployeeFilter f, Color Function(AppUser) of) => [
      ...{
        for (final p in base)
          if (p.status == f && !showsAsManager(p.user)) of(p.user),
      },
    ].ifEmpty(Colors.green.shade700);
    Widget dots(List<Color> colors) => Row(
      mainAxisSize: MainAxisSize.min,
      // The chip's avatar box is 20 px: two dots of 12 overflowed.
      children: [for (final c in colors) Icon(Icons.circle, size: colors.length > 1 ? 10 : 12, color: c)],
    );
    final statusChips = !attendanceOn
        ? null
        : Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final (f, colors, label) in [
                // On site / out: the colours differ by job (2026-11-14), so a
                // dot per colour of the people counted.
                (EmployeeFilter.onSite, chipColors(EmployeeFilter.onSite, onSiteColor), l10n.onSite),
                (EmployeeFilter.away, chipColors(EmployeeFilter.away, awayColor), l10n.leftTheSite),
                (EmployeeFilter.notIn, [theme.colorScheme.error], l10n.notCheckedIn),
                (EmployeeFilter.checkedOut, [checkedOutColor], l10n.checkedOutTitle),
                (EmployeeFilter.noAttendance, [Colors.blueGrey], l10n.notOnAttendance),
              ])
                if (statusCounts[f]! > 0)
                  FilterChip(
                    visualDensity: VisualDensity.compact,
                    avatar: dots(colors),
                    label: Text('$label (${statusCounts[f]})'),
                    selected: pickedStatus.contains(f),
                    showCheckmark: false,
                    onSelected: (on) => _filtered(() => on ? _statuses.add(f) : _statuses.remove(f)),
                  ),
            ],
          );
    final liveChips = Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final (f, icon, color, label) in [
          (_LiveFilter.live, Icons.wifi_tethering, Colors.green.shade700, l10n.pmLiveNow),
          (_LiveFilter.notLive, Icons.portable_wifi_off, Colors.grey.shade600, l10n.pmNotLive),
          (_LiveFilter.problem, Icons.phonelink_erase, theme.colorScheme.error, l10n.pmPhoneProblem),
        ])
          if (liveCounts[f]! > 0)
            FilterChip(
              visualDensity: VisualDensity.compact,
              avatar: Icon(icon, size: 16, color: color),
              label: Text('$label (${liveCounts[f]})'),
              selected: pickedLive.contains(f),
              showCheckmark: false,
              onSelected: (on) => _filtered(() => on ? _live.add(f) : _live.remove(f)),
            ),
      ],
    );
    final note = [
      l10n.employeesCount(shown.length),
      if (group == _Group.staff) l10n.productionLogisticsNote,
    ].join(' · ');
    final noneText = switch (group) {
      _Group.all => l10n.noOneMatches,
      _Group.sales => l10n.noTrackedStaff,
      _Group.drivers => l10n.noDriversYet,
      _Group.staff => l10n.noOtherEmployees,
    };
    shown = [...shown]
      ..sort((a, b) => a.order != b.order ? a.order.compareTo(b.order) : a.user.name.compareTo(b.user.name));

    // ---- The selected person ----
    final selected = _selected == null ? null : byId[_selected];
    final selectedPin = selected == null
        ? null
        : candidates.where((p) => p.user.id == selected.id).firstOrNull ??
              pins.where((p) => p.user.id == selected.id).firstOrNull;
    final route = selected != null && _routeDay != null
        ? _route.build(
            context,
            ref,
            person: selected,
            day: _routeDay!,
            onDay: (d) => _show(selected.id, route: d),
            map: _map,
            icons: _icons,
          )
        : null;

    // ---- Map ----
    final located = [
      for (final p in shown)
        if (p.loc != null) p,
    ];
    final points = route?.focus ?? [for (final p in located) LatLng(p.loc!.lat, p.loc!.lng)];
    final fitKey = route != null
        ? 'route|${route.fitKey}'
        : 'list|${widget.mode}|$_group|$region|$companyId|${site?.id}|$_query|$_department|$_statuses|$_live|${_onlyIds?.length}|${points.isNotEmpty}';
    // Not while one person's live details are open (the map zoomed to them).
    if (_map != null && _fitKey != fitKey && (route != null || _selected == null)) {
      _fitKey = fitKey;
      final map = _map!;
      final size = MediaQuery.sizeOf(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route == null && site != null) {
          map.animateCamera(CameraUpdate.newLatLngZoom(LatLng(site.lat, site.lng), _focusZoom));
        } else if (points.isNotEmpty) {
          fitPoints(map, points, padding: 48);
        } else if (route == null && region != null) {
          region.zoomTo(map, size);
        }
      });
    }

    final googleMap = GoogleMap(
      initialCameraPosition: const CameraPosition(target: defaultMapCenter, zoom: 6),
      mapType: ref.watch(mapTypeProvider),
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      myLocationButtonEnabled: false,
      onMapCreated: (c) => setState(() => _map = c),
      onCameraMove: (pos) {
        _icons.zoomChanged(pos);
        // Rebuild the circles only per half zoom step (onCameraIdle didn't
        // come on the web, leaving them at the first, country-wide size).
        if ((pos.zoom - _zoom).abs() >= 0.5) setState(() => _zoom = pos.zoom);
      },
      polylines: route?.polylines ?? const {},
      circles: route != null
          ? const {}
          : {
              for (final s in sites)
                Circle(
                  circleId: CircleId('site_${s.id}'),
                  center: LatLng(s.lat, s.lng),
                  // Never smaller than ~26 px on screen, so zoomed out the
                  // site still shows (2026-11-15, user).
                  radius: siteCircleRadius(s.radius, s.lat, _zoom),
                  zIndex: 1,
                  consumeTapEvents: true,
                  // Tap = the people at this site now, in the pane / sheet.
                  onTap: () => _tapSite(s, wide),
                  strokeWidth: s.id == _siteId ? 3 : 1,
                  strokeColor: Colors.blue.shade700,
                  fillColor: Colors.blue.withValues(alpha: s.id == _siteId ? 0.15 : 0.06),
                ),
              if (positions)
                for (final p in located)
                  if (p.loc!.accuracy case final accuracy?)
                    Circle(
                      circleId: CircleId(p.user.id),
                      center: LatLng(p.loc!.lat, p.loc!.lng),
                      radius: accuracy,
                      strokeWidth: 0,
                      fillColor: p.color.withValues(alpha: 0.12),
                    ),
            },
      markers: route != null
          ? {...siteMarkers(context, _icons, sites), ...route.markers}
          : {
              // Work sites as icons by kind (2026-11-12).
              ...siteMarkers(context, _icons, sites, selectedId: _siteId, onTap: (s) => _tapSite(s, wide)),
              for (final p in located)
                Marker(
                  markerId: MarkerId(p.user.id),
                  position: LatLng(p.loc!.lat, p.loc!.lng),
                  anchor: const Offset(0.5, 0.5),
                  zIndexInt: p.user.id == _selected ? 3 : 2,
                  icon: _icons.circle(
                    context: context,
                    fill: p.fill,
                    text: initialsOf(p.user.name),
                    textColor: p.textColor ?? p.color,
                    ring: p.user.id == _selected
                        ? Colors.black
                        : p.mocked
                        ? theme.colorScheme.error
                        : p.color,
                    ringWidth: 4,
                    size: p.user.id == _selected ? 46 : 40,
                    gap: p.gap,
                    striped: p.striped,
                    stripeColor: p.stripeColor,
                  ),
                  onTap: () => _select(p, wide),
                ),
            },
    );

    // ---- Filter card (regions, companies, sites) ----
    final allCompanies = ref.watch(companiesProvider).value ?? const <Company>[];
    final regionCompanyIds = {
      for (final p in candidates)
        if (inRegion(region, p)) p.user.companyId,
    };
    final filterCard = PositionedDirectional(
      top: 8,
      start: 8,
      end: 8,
      child: PeopleFilterCard(
        region: region,
        onRegion: (r) => _filtered(() {
          // A site outside the new region would leave the map empty.
          final picked = activeSites.where((s) => s.id == _siteId).firstOrNull;
          if (r != null && picked != null && !r.contains(picked.lat, picked.lng)) _siteId = null;
          _region = r;
        }),
        hasCompanies: allCompanies.length > 1,
        companies: [
          for (final c in allCompanies)
            if (region == null || regionCompanyIds.contains(c.id) || c.id == companyId) c,
        ],
        companyId: companyId,
        onCompany: (id) {
          // A site of another company is dropped (the company narrows the sites).
          final picked = activeSites.where((s) => s.id == _siteId).firstOrNull;
          ref.read(peopleCompanyProvider.notifier).set(id);
          _filtered(() {
            if (id != null && picked != null && picked.companyId != id) _siteId = null;
          });
        },
        sites: sites,
        siteId: _siteId,
        onSite: (s) => _filtered(() {
          _siteId = s?.id;
          _siteNowOnly = false;
        }),
      ),
    );
    Widget mapButtons(double bottom) => PositionedDirectional(
      end: 12,
      bottom: bottom,
      child: PointerInterceptor(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MapTypeButton(),
            const SizedBox(height: 8),
            FloatingActionButton.small(
              heroTag: 'peopleFit',
              tooltip: l10n.showEveryone,
              onPressed: points.isEmpty || _map == null ? null : () => fitPoints(_map!, points, padding: 48),
              child: const Icon(Icons.zoom_out_map),
            ),
          ],
        ),
      ),
    );

    // ---- Pane / sheet content ----
    // A tapped site: the people there now first, then a separator and those
    // of the site who are elsewhere.
    final bySite = _siteNowOnly && site != null;
    final atSite = [for (final p in shown) if (!bySite || p.siteNow == site.id) p];
    final outside = [for (final p in shown) if (bySite && p.siteNow != site.id) p];
    Widget sectionLabel(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Text(text, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(width: 8),
          const Expanded(child: Divider()),
        ],
      ),
    );
    List<Widget> listItems() => [
      if (groupChips != null) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: groupChips),
      if (statusChips != null) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: statusChips),
      if (positions) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: liveChips),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: TextField(
          controller: _search,
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search),
            hintText: l10n.searchByName,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      if (note.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(note, style: theme.textTheme.bodySmall),
        ),
      if (shown.isEmpty)
        ListTile(
          title: Text(
            _query.isNotEmpty || region != null || site != null || pins.isNotEmpty ? l10n.noOneMatches : noneText,
          ),
        ),
      for (final p in [...atSite, ...outside]) ...[
        if (outside.isNotEmpty && identical(p, atSite.firstOrNull)) sectionLabel(l10n.atTheSiteCount(atSite.length)),
        if (identical(p, outside.firstOrNull)) sectionLabel(l10n.outsideTheSiteCount(outside.length)),
        ListTile(
          selected: p.user.id == _selected,
          leading: _Avatar(
            name: p.user.name,
            color: p.color,
            faded: p.faded,
            mocked: p.mocked,
            fill: p.fill,
            textColor: p.textColor,
            gap: p.gap,
            striped: p.striped,
            stripeColor: p.stripeColor,
          ),
          title: Text(p.user.name),
          subtitle: Text(p.line, maxLines: 3, overflow: TextOverflow.ellipsis),
          // Poke shortcut beside each employee (2026-12-21, user); the
          // Employee Map lists only people the viewer may poke (their own
          // people, everyone for HR / SM / GM), the server checks again.
          trailing: attendanceOn && me != null && p.user.id != me.id
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  ?p.trailing,
                  PokeButton(uid: p.user.id, name: p.user.name, compact: true),
                ])
              : p.trailing,
          onTap: () => _select(p, wide),
        ),
      ],
    ];

    List<Widget> detailItems(AppUser u) {
      final company = ref.watch(companyNamesProvider)[u.companyId];
      final e = attendanceOn ? attendanceOf[u.id] : null;
      final inLive = liveIds.contains(u.id);
      final loc = locOf[u.id];
      return [
        // ← before the name: one step back, route → person → list (2026-12-22).
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 16, 0),
          child: Row(
            children: [
              IconButton(tooltip: MaterialLocalizations.of(context).backButtonTooltip, icon: const BackButtonIcon(), onPressed: _back),
              const SizedBox(width: 4),
              _Avatar(
                name: u.name,
                color: selectedPin?.color ?? theme.colorScheme.outline,
                faded: selectedPin?.faded ?? true,
                mocked: selectedPin?.mocked ?? false,
                fill: selectedPin?.fill,
                textColor: selectedPin?.textColor,
                gap: selectedPin?.gap ?? false,
                striped: selectedPin?.striped ?? false,
                stripeColor: selectedPin?.stripeColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.name, style: theme.textTheme.titleLarge),
                    Text([u.role.label(l10n), ?company].join(' · '), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (attendanceOn && me != null && u.id != me.id) PokeButton(uid: u.id, name: u.name, compact: true),
            ],
          ),
        ),
        if (route != null)
          Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: route.details)
        else ...[
          // The actions first (user 2026-12-22: "keep the buttons on top").
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (views.history && (selectedPin?.hasRoute ?? inLive))
                  FilledButton.tonalIcon(
                    onPressed: () => _show(u.id, route: _today),
                    icon: const Icon(Icons.route),
                    label: Text(l10n.routeHistory),
                  ),
                if (e != null)
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _phoneOpen = true);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        final c = _phoneKey.currentContext;
                        if (c != null && c.mounted) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 250));
                      });
                    },
                    icon: const Icon(Icons.phone_android),
                    label: Text(l10n.phoneStatus),
                  ),
                if (loc != null)
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(
                      Uri.parse('https://www.google.com/maps/search/?api=1&query=${loc.lat},${loc.lng}'),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.directions),
                    label: Text(l10n.pmOpenGoogleMaps),
                  ),
                // The person's user form (2026-12-22, user); pushed so Back
                // returns to the map.
                if (me != null && me.can.managesUsers)
                  OutlinedButton.icon(
                    onPressed: () => context.push('/users/${u.id}'),
                    icon: const Icon(Icons.badge_outlined),
                    label: Text(l10n.openUser),
                  ),
                if (u.phone.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(Uri.parse('tel:${u.phone}')),
                    icon: const Icon(Icons.phone),
                    label: Text(l10n.callPhone),
                  ),
              ],
            ),
          ),
          if (e != null)
            EmployeeDetails(
              key: ValueKey(u.id),
              uid: u.id,
              actions: false,
              liveLine: inLive ? liveStatus(u.id) : null,
              phoneOpen: _phoneOpen,
              onTogglePhone: () => setState(() => _phoneOpen = true),
              phoneKey: _phoneKey,
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _LiveDetails(
                loc: loc,
                presence: presenceOf(u.id),
                status: inLive ? liveStatus(u.id) : '',
                color: selectedPin?.color,
              ),
            ),
        ],
      ];
    }

    final paneItems = selected != null ? detailItems(selected) : listItems();
    final title = switch (widget.mode) {
      PeopleMapMode.people => l10n.peopleMap,
      PeopleMapMode.drivers => l10n.driversPage,
    };

    // Phones' back button (and a pushed page's): one step back first.
    return PopScope(
      canPop: _selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
      appBar: AppBar(title: Text(title)),
      body: LayoutBuilder(
        builder: (context, c) {
          if (wide) {
            return Row(
              children: [
                Expanded(child: Stack(children: [googleMap, filterCard, mapButtons(16)])),
                const VerticalDivider(width: 1),
                SizedBox(
                  width: c.maxWidth >= 1300 ? 420 : 360,
                  child: ListView(
                    padding: EdgeInsets.only(top: selected != null ? 4 : 12, bottom: 24),
                    children: paneItems,
                  ),
                ),
              ],
            );
          }
          // Phones: the same content in a sheet over the bottom of the map.
          final minSize = (84 / c.maxHeight).clamp(0.08, 0.4);
          final initial = 0.28.clamp(minSize, 0.7);
          final sheetTop = c.maxHeight * initial;
          return Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: sheetTop - 16),
                child: googleMap,
              ),
              filterCard,
              mapButtons(sheetTop + 8),
              DraggableScrollableSheet(
                controller: _sheet,
                initialChildSize: initial,
                minChildSize: minSize,
                maxChildSize: 0.85,
                snap: true,
                snapSizes: [if (initial > minSize) initial, if (0.5 > initial) 0.5],
                builder: (context, scroll) => PointerInterceptor(
                  child: Material(
                    elevation: 8,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    clipBehavior: Clip.antiAlias,
                    child: ListView(
                      controller: scroll,
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        ...paneItems,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
    );
  }
}

/// A person without attendance details: live state, accuracy, warnings
/// (the action buttons are above). [presence] null: recorded GPS.
class _LiveDetails extends StatelessWidget {
  const _LiveDetails({required this.loc, required this.presence, required this.status, this.color});

  final LiveLocation? loc;
  final Presence? presence;
  final String status;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    final loc = this.loc;
    final p = presence;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (status.isNotEmpty)
          Row(
            children: [
              Icon(Icons.circle, size: 12, color: color),
              const SizedBox(width: 8),
              Expanded(child: Text(status)),
            ],
          ),
        if (loc?.accuracy != null) Text(l10n.locationAccuracy(loc!.accuracy!.round())),
        if (loc?.mocked ?? false) Text(l10n.mockedLocationWarning, style: TextStyle(color: error)),
        if (p != null && p.permission.isNotEmpty && p.permission != 'always')
          Text(l10n.liveNotAlways, style: TextStyle(color: error)),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.name,
    required this.color,
    required this.faded,
    required this.mocked,
    this.fill,
    this.textColor,
    this.gap = false,
    this.striped = false,
    this.stripeColor,
  });

  final String name;
  final Color? stripeColor;
  final Color color;
  final bool gap;
  final bool striped;

  /// The map pin's fill and initials colour (managers: blue / white); only
  /// used when not plain white, so faded people stay grey.
  final Color? fill;
  final Color? textColor;

  /// An older position (or none): grey fill, as on the map.
  final bool faded;
  final bool mocked;

  @override
  Widget build(BuildContext context) {
    final inner = fill != null && fill != Colors.white && fill != Colors.grey.shade300
        ? fill!
        : faded
        ? Colors.grey.shade300
        : Colors.white;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: gap ? Colors.white : inner,
        shape: BoxShape.circle,
        border: Border.all(color: mocked ? Theme.of(context).colorScheme.error : color, width: 4),
        boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black26)],
      ),
      padding: EdgeInsets.all(gap ? 2 : 0),
      child: DecoratedBox(
        decoration: BoxDecoration(color: inner, shape: BoxShape.circle),
        child: CustomPaint(
          painter: striped ? StripesPainter(color: stripeColor) : null,
          child: Center(
            child: Text(
              initialsOf(name),
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor ?? color, fontSize: 13),
            ),
          ),
        ),
      ),
    );
  }
}

extension on List<Color> {
  List<Color> ifEmpty(Color fallback) => isEmpty ? [fallback] : this;
}
