import 'package:cloud_firestore/cloud_firestore.dart';

import '../features/auth/registration_source.dart';
import '../l10n/app_localizations.dart';
import '../features/attendance/attendance_rules.dart' show defaultOvertimeMaxMin;
import '../features/tracking/work_hours.dart';
import 'app_version.dart';
import 'erp_access.dart';

enum UserRole {
  salesExec('sales_exec'),
  kam('kam'),
  salesManager('sales_manager'),
  gm('gm'),
  hr('hr'),
  accounting('accounting'),
  procurement('procurement'),

  /// Attendance only (user request 2026-10-19). Drivers go out and come back
  /// during the day, like the sales team.
  worker('worker'),
  engineer('engineer'),
  driver('driver'),

  /// Manages the drivers: Drivers live map, their route history and
  /// tracking alerts; attendance like other staff (user decision 2026-10-20).
  logisticsManager('logistics_manager'),

  /// Attendance only for now (user decision 2026-10-20).
  warehouseSupervisor('warehouse_supervisor'),

  /// Production (user decision 2026-10-30): the factory manager approves
  /// the production staff's leave first (engineers, operators, workers of
  /// the Production department), then HR. Operators: attendance only.
  factoryManager('factory_manager'),
  operator('operator'),

  /// Warehouse forklift driver (user request 2026-11-13; they were added as
  /// drivers): works on site like a worker — attendance, breaks, GPS only
  /// recorded, a warehouse supervisor, Logistics department. Not a company-car
  /// [driver] (no all-day live tracking, not on the Drivers map).
  forkliftDriver('forklift_driver'),

  /// A role this app version doesn't know (added in a later version): no
  /// access until the app is updated. Never stored.
  unknown('');

  const UserRole(this.value);

  /// Value stored in Firestore `users/{uid}.role` and RTDB `roles/{uid}`.
  final String value;

  /// Roles that can be given to a user (the user form's list).
  static const assignable = [
    salesExec, kam, salesManager, gm, hr, accounting, procurement, worker, engineer, driver,
    logisticsManager, warehouseSupervisor, factoryManager, operator, forkliftDriver,
  ];

  /// What a person may ask for when registering (2026-10-21: the role is
  /// the job; the old Positions list repeated it). Managers are made by an admin.
  static const registrable = [
    salesExec, kam, hr, accounting, procurement, worker, engineer, driver, forkliftDriver, logisticsManager,
    warehouseSupervisor, factoryManager, operator,
  ];

  /// Unknown or missing values become [unknown], never a sales role: an old
  /// app must not treat a newer role as a sales executive (tracked, sees
  /// clients).
  static UserRole fromValue(String? value) =>
      assignable.firstWhere((r) => r.value == value, orElse: () => unknown);

  /// Sales manager and GM: manage users, import and edit clients.
  bool get isAdmin => this == salesManager || this == gm;

  /// KAM, sales manager and GM: see all clients, visits and live locations.
  bool get isSupervisor => isAdmin || this == kam;

  /// The sales field staff (clients, plans, visits, targets).
  bool get isTracked => this == salesExec || this == kam;

  /// Location shared during work hours (live map, route history): the sales
  /// field staff and drivers (user request 2026-10-20; drivers are shown
  /// apart, see [isDriver]).
  /// The GM since 2026-11-17 (user: show Fadi on the live map; only
  /// department heads see the GM, `seesGmLocation`).
  bool get isLocationTracked => isTracked || this == driver || this == salesManager || this == gm;

  /// Shared 08:00–18:00 on work days instead of the company work hours
  /// (user 2026-11-07: the sales manager is tracked but works no overtime).
  bool get tracksOfficeHours => this == salesManager || this == gm;

  /// Office staff whose GPS is recorded (not shared live) during the
  /// recording hours when they check attendance (2026-10-28, see
  /// [AppUser.recordsGps]): the back office except drivers.
  bool get recordsGps => isBackOffice && !isLocationTracked;

  /// The live map's "Production & logistics" section (user request
  /// 2026-11-01; drivers have their own): shown from their recorded GPS.
  bool get isProductionOrLogistics =>
      this == factoryManager ||
      this == engineer ||
      this == operator ||
      this == worker ||
      this == forkliftDriver ||
      this == logisticsManager ||
      this == warehouseSupervisor;
  bool get isDriver => this == driver;

  /// Sees the drivers' live locations and route history: sales manager, GM
  /// and the logistics manager.
  bool get managesDrivers => isAdmin || this == logisticsManager;

  /// Vehicles page (details, drivers, renewals, readings): [managesDrivers]
  /// and HR (user request 2026-11-02).
  bool get managesVehicles => managesDrivers || this == hr;

  /// Drivers page and their route history: [managesDrivers] for every
  /// driver, the warehouse supervisor for their own drivers
  /// ([AppUser.supervisorId], user decision 2026-10-23).
  bool get seesDrivers => managesDrivers || this == warehouseSupervisor;

  /// Phone status page (2026-11-01): GPS, internet and permissions of the
  /// phones of the people they oversee (sales manager / GM everyone).
  /// The employee map (`/attendance/map`, user request 2026-11-04): KAM,
  /// SM, GM and logistics manager (read everyone's positions), the
  /// warehouse supervisor and the factory manager (the people under them);
  /// "Is a manager" people too ([AppUser.seesEmployeesMap]).
  /// HR sees everyone there too (2026-11-25, user).
  bool get seesEmployeesMap =>
      isSupervisor || this == logisticsManager || this == warehouseSupervisor || this == factoryManager || this == hr;

  /// Can have a warehouse supervisor (`users.supervisorId`; drivers since
  /// 2026-10-23, workers since 2026-11-04).
  bool get supervisedByWarehouse => this == driver || this == worker || this == forkliftDriver;

  bool get seesPhoneStatus => isSupervisor || this == logisticsManager || this == factoryManager || this == hr;

  /// Manager roles: always a manager, can be someone's direct manager
  /// (2026-10-23). Anyone else becomes one with [AppUser.markedManager].
  bool get isManagerRole =>
      this == gm || this == salesManager || this == kam || this == logisticsManager || this == factoryManager;

  /// Opens the Users page: sales manager and GM for everyone; the logistics
  /// manager for workers, drivers and warehouse supervisors, the factory
  /// manager for workers, engineers and operators (user decisions 2026-10-23,
  /// 2026-10-31) — the people under them only; HR for every non-sales,
  /// non-admin role, everyone with those roles (user request 2026-11-02).
  bool get managesUsers => isAdmin || this == logisticsManager || this == factoryManager || this == hr;

  /// The roles this person may give to and edit on the user form.
  List<UserRole> get editableRoles => isAdmin
      ? assignable
      : this == logisticsManager
      ? const [worker, driver, forkliftDriver, warehouseSupervisor]
      : this == factoryManager
      ? const [worker, engineer, operator]
      : this == hr
      ? hrManagedRoles
      : const [];

  /// The roles HR adds and edits: the back office (incl. HR, logistics and
  /// factory managers). Sales roles need Odoo names, KAMs and clients — the
  /// sales manager / GM keep those (same list as `hrRoles()` in the rules).
  static const hrManagedRoles = [
    hr, accounting, procurement, worker, engineer, driver,
    logisticsManager, warehouseSupervisor, factoryManager, operator, forkliftDriver,
  ];

  /// The sales team: uses clients, visits and plans.
  bool get isSales => isSupervisor || this == salesExec;

  /// HR, accounting, procurement, workers, engineers and drivers: no sales
  /// features; Home (attendance, leave), Profile.
  bool get isBackOffice =>
      this == hr ||
      this == accounting ||
      this == procurement ||
      this == worker ||
      this == engineer ||
      this == driver ||
      this == logisticsManager ||
      this == warehouseSupervisor ||
      this == factoryManager ||
      this == operator ||
      this == forkliftDriver;

  /// Attendance: people who leave the work site during the day (sales team,
  /// drivers) aren't checked out when they leave before the end of the day;
  /// office staff are (at the time they left).
  bool get leavesSiteForWork => this == salesExec || this == kam || this == driver;

  /// Ask for a break before leaving the site (user request 2026-11-05):
  /// their warehouse supervisor / department head approves it; leaving
  /// without one shows as "Left without permission".
  bool get asksForBreaks => this == worker || this == operator || this == warehouseSupervisor || this == forkliftDriver;

  /// HR or GM: run the HR area (attendance, payroll, leave, warnings).
  bool get isHr => this == hr || this == gm;

  /// Sees the HR area. The sales manager too, for now (user decision
  /// 2026-10-17, so they can test it).
  bool get canSeeHr => isHr || this == salesManager;

  /// Edits leave types, holidays, balances and request details in the HR
  /// area. HR and GM; the sales manager too for now (user asked 2026-10-17
  /// to edit while testing — narrow to [isHr] later).
  bool get canManageHr => isHr || this == salesManager;

  /// Company documents (2026-11-01): the sales team views Official and
  /// Product, the GM / sales manager / HR everything (`company_docs.dart`).
  bool get seesCompanyDocs => isSales || this == hr;
  bool get seesAllCompanyDocs => isAdmin || this == hr;

  String label(AppLocalizations l10n) => switch (this) {
        salesExec => l10n.roleSalesExec,
        kam => l10n.roleKam,
        salesManager => l10n.roleSalesManager,
        gm => l10n.roleGm,
        hr => l10n.roleHr,
        accounting => l10n.roleAccounting,
        procurement => l10n.roleProcurement,
        worker => l10n.roleWorker,
        engineer => l10n.roleEngineer,
        driver => l10n.roleDriver,
        logisticsManager => l10n.roleLogisticsManager,
        warehouseSupervisor => l10n.roleWarehouseSupervisor,
        factoryManager => l10n.roleFactoryManager,
        operator => l10n.roleOperator,
        forkliftDriver => l10n.roleForkliftDriver,
        unknown => l10n.roleUnknown,
      };
}

/// The capabilities of a set of roles (main + extra, [AppUser.can]): each
/// is on when any of the roles has it — except [isBackOffice], which is a
/// restriction and holds only when every role is back office.
class RoleAccess {
  const RoleAccess(this.roles);

  final Set<UserRole> roles;

  bool _any(bool Function(UserRole) test) => roles.any(test);

  bool has(UserRole r) => roles.contains(r);
  bool get isAdmin => _any((r) => r.isAdmin);
  bool get isSupervisor => _any((r) => r.isSupervisor);
  bool get isSales => _any((r) => r.isSales);

  /// Owns clients, plans and targets (sales exec / KAM as any role).
  bool get isTracked => _any((r) => r.isTracked);
  bool get isHr => _any((r) => r.isHr);
  bool get canSeeHr => _any((r) => r.canSeeHr);
  bool get canManageHr => _any((r) => r.canManageHr);
  bool get managesDrivers => _any((r) => r.managesDrivers);
  bool get managesVehicles => _any((r) => r.managesVehicles);
  bool get seesDrivers => _any((r) => r.seesDrivers);
  bool get seesEmployeesMap => _any((r) => r.seesEmployeesMap);
  bool get seesPhoneStatus => _any((r) => r.seesPhoneStatus);
  bool get isManagerRole => _any((r) => r.isManagerRole);
  bool get managesUsers => _any((r) => r.managesUsers);
  bool get seesCompanyDocs => _any((r) => r.seesCompanyDocs);
  bool get seesAllCompanyDocs => _any((r) => r.seesAllCompanyDocs);

  /// Only back-office roles: no sales pages.
  bool get isBackOffice => roles.every((r) => r.isBackOffice);

  /// Every role any of them may give on the user form, in the usual order.
  List<UserRole> get editableRoles {
    final all = {for (final r in roles) ...r.editableRoles};
    return [for (final r in UserRole.assignable) if (all.contains(r)) r];
  }
}

/// Accounts that may delete users and set passwords, besides the GM (user
/// decisions 2026-10-23: a deletion by mistake does great harm; 2026-11-16:
/// passwords too, and the GM added). Same list as USER_DELETERS in
/// functions/index.js, which enforces it.
const userDeleterEmails = {'wissam.b@woodpanelsco.com'};

/// Deletes users and sets their passwords: [userDeleterEmails] or a GM
/// (2026-11-16, = `mayManageAccounts` in functions/index.js).
bool mayManageAccounts(AppUser? u) =>
    u != null && u.active && (userDeleterEmails.contains(u.email.trim().toLowerCase()) || u.hasRole(UserRole.gm));

/// The fields HR may change on ANY user, sales people and managers too
/// (2026-11-16, user); = `hrUserFields()` in firestore.rules. The roles HR
/// manages ([UserRole.hrManagedRoles]) stay fully editable by HR.
const hrUserFields = [
  'name', 'joiningDate', 'department', 'attendanceRequired', 'workSiteIds',
  'overtimeAllowed', 'overtimeMaxMin', 'workSchedule',
];

/// The SM who also develops the app (2026-11-08, user): may test HR
/// features on their own record (e.g. past leave), which others can't.
/// Same list as `isDeveloper()` in firestore.rules.
const developerEmails = {'wissam.b@woodpanelsco.com'};
bool isDeveloper(AppUser? u) => u != null && u.active && developerEmails.contains(u.email.toLowerCase());

/// Odoo / ERP / WhatsApp while they're closed to everyone else: the developer
/// account and, since 2026-12-21 (user: "the same option and visible classes
/// for GM as SM"), every active GM (main or extra role). Same as
/// `odooViewer()` in firestore.rules and `odooViewerDoc` in functions/index.js.
bool seesOdoo(AppUser? u) => isDeveloper(u) || (u != null && u.active && u.hasRole(UserRole.gm));

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.kamId,
    required this.active,
    this.extraRoles = const [],
    this.odooName = '',
    this.odooUserId,
    this.erpAccess = ErpAccess.none,
    this.monthlyTarget = 0,
    this.appVersions = const {},
    this.updateRemindedAt,
    this.companyId = '',
    this.position = '',
    this.approval = '',
    this.registeredAt,
    this.registeredFrom,
    this.workSiteIds = const [],
    this.overtimeAllowed = false,
    this.overtimeMaxMin,
    this.attendanceRequired,
    this.leaveSiteAllowed,
    this.liveTracking,
    this.workSchedule,
    this.managerId,
    this.markedManager = false,
    this.supervisorId,
    this.joiningDate,
    this.department,
    this.archived = false,
    this.archivedAt,
    this.archivedBy,
    this.homeLocation,
    this.menuOrder,
    this.bottomTabs,
  });

  final String id;
  final String name;
  final String email;
  final String phone;

  /// The main role: decides Home, location tracking / GPS recording,
  /// attendance and who the person reports to.
  final UserRole role;

  /// Extra roles (user request 2026-11-11, `users.extraRoles`): each adds its
  /// pages, permissions and notices on top of [role] ([can]); never
  /// [role] itself. Set by the sales manager / GM on the user form.
  final List<UserRole> extraRoles;

  /// The main role and the extra ones.
  Set<UserRole> get roles => {role, ...extraRoles};

  /// Has [r] as main or extra role.
  bool hasRole(UserRole r) => role == r || extraRoles.contains(r);

  /// A KAM who sees only their own team (not a KAM who is also a sales
  /// manager / GM, who sees everyone).
  bool get kamOnly => hasRole(UserRole.kam) && !can.isAdmin;

  /// What the person may do: every capability of any of their roles.
  RoleAccess get can => RoleAccess(roles);

  /// The KAM supervising this sales executive.
  final String? kamId;
  final bool active;

  /// Salesperson name as written in Odoo exports, used to assign imported clients.
  final String odooName;

  /// The person's Odoo user (res.users id), set on /odoo/users (2026-12-14):
  /// "Mine" in the ERP lists = orders / invoices with this salesperson.
  /// Not in [toMap]: only `UsersRepository.setOdooUser` writes it.
  final int? odooUserId;

  /// ERP workspaces this person may see (Settings → ERP access, 2026-12-15).
  /// Not in [toMap]: only `UsersRepository.setErpAccess` writes it. Use
  /// [erpAccessOf] (developer = everything), not this field directly.
  final ErpAccess erpAccess;

  /// Visits per month expected from this person; 0 = no target.
  final int monthlyTarget;

  /// Installed app per phone platform ('android' / 'ios'), reported by the app.
  final Map<String, InstalledVersion> appVersions;

  /// Last "please update" reminder (one a minute at most).
  final DateTime? updateRemindedAt;

  /// The company they work for (`companies/{id}`).
  final String companyId;

  /// Registration's job choice (2026-10-21: a role value, see
  /// [requestedRole]); earlier a position id from the old Positions list.
  /// No longer edited: the role is the job. Kept as stored.
  final String position;

  /// The role a self-registered person asked for, preselected on approval.
  UserRole? get requestedRole => requestedRoleOf(position);

  /// Role values, plus the ids of the old Positions list that match a role.
  static UserRole? requestedRoleOf(String position) {
    final role = UserRole.fromValue(position);
    if (role != UserRole.unknown) return role;
    return switch (position) {
      'sales_executive' => UserRole.salesExec,
      'key_account_manager' => UserRole.kam,
      'accountant' => UserRole.accounting,
      'procurement_officer' => UserRole.procurement,
      'hr_officer' => UserRole.hr,
      _ => null,
    };
  }

  /// Self-registration (2026-10-19): 'pending' until the sales manager / GM
  /// approves, 'rejected', or '' (approved / created by an admin).
  final String approval;
  final DateTime? registeredAt;

  /// The phone / browser and IP a self-registration came from (2026-11-12).
  final RegistrationSource? registeredFrom;
  bool get isPendingApproval => approval == 'pending';

  /// Attendance: the work sites they check in at, and whether time after
  /// the end of the work day counts (overtime).
  final List<String> workSiteIds;
  final bool overtimeAllowed;

  /// Most overtime counted a day (user form, 2026-10-24); null = 3 hours.
  final int? overtimeMaxMin;
  int get overtimeCapMin {
    final v = overtimeMaxMin;
    return v != null && v > 0 && v <= 1440 ? v : defaultOvertimeMaxMin;
  }

  /// Set on the user form (2026-10-20). Not set yet: everyone outside the
  /// sales team, plus sales people already given a work site.
  final bool? attendanceRequired;
  bool get needsAttendance => attendanceRequired ?? defaultAttendance(role, workSiteIds);

  /// User form "Allowed to leave the site" (2026-10-22): leaving during the
  /// work day doesn't check them out. Not set = the sales team and drivers.
  final bool? leaveSiteAllowed;
  bool get leavesSite => leaveSiteAllowed ?? role.leavesSiteForWork;

  /// Live location tracking for this person (2026-11-18, user: any user can
  /// be tracked): null = as their role ([UserRole.isLocationTracked]), true =
  /// tracked live like the sales team, false = not tracked live. Set by the
  /// SM / GM (user form, App settings → Tracking schedules); functions
  /// `tracksLive` follows it for alerts and wake pings.
  final bool? liveTracking;

  /// Whether this person's location is shared live (use this, not
  /// `role.isLocationTracked`, for a person).
  bool get locationTracked => liveTracking ?? role.isLocationTracked;

  /// Requests breaks ([UserRole.asksForBreaks]), only with attendance — also
  /// when allowed to leave the site (user 2026-11-24).
  bool get requestsBreaks => role.asksForBreaks && checksAttendance;

  /// Time out of the site counts as break time (daily allowance, the rest
  /// deducted) and exits are checked for permission — not for people allowed
  /// to leave the site, whose time out is work (server `BREAK_ROLES` +
  /// `!leavesSite`).
  bool get breakTimeCounted => requestsBreaks && !leavesSite;

  /// Checks in and out: attendance required and at least one work site.
  bool get checksAttendance => needsAttendance && workSiteIds.isNotEmpty;

  /// Overtime away from the work sites (2026-11-21, server `fieldOvertime`):
  /// overtime allowed and allowed to leave the site; drivers have their own.
  bool get fieldOvertime => active && overtimeAllowed && leavesSite && role != UserRole.driver && checksAttendance;

  /// GPS recorded 08:00–18:00 on their work days, only into the route
  /// history (no live map, no presence or alerts) — user request
  /// 2026-10-28 after a missed geofence arrival: the server then sees when
  /// they really arrived (`gpsArrival`) and whether they're at the site.
  /// Not when tracked live; a back-office person switched off live tracking
  /// (e.g. a driver) is still recorded for attendance.
  bool get recordsGps => active && !locationTracked && role.isBackOffice && checksAttendance;

  /// Their own attendance days and hours (2026-10-20, user form); null =
  /// the company work hours (More → Work hours).
  final WorkHours? workSchedule;
  WorkHours scheduleOr(WorkHours company) => workSchedule ?? company;

  /// Their direct manager, chosen on the user form (2026-10-23); null =
  /// automatic ([directManagersOf] in notifications.dart).
  final String? managerId;

  /// User form "Is a manager" (`users.isManager`): e.g. the accounting
  /// manager, who has the Accounting role.
  final bool markedManager;

  /// Can be chosen as someone's direct manager.
  bool get isManager => roles.any((r) => r.isManagerRole) || markedManager;

  /// A driver's or worker's warehouse supervisor (`users.supervisorId`,
  /// drivers 2026-10-23, workers 2026-11-04): sees their tracking,
  /// attendance and place on the employee map. Their direct manager stays the
  /// logistics manager.
  final String? supervisorId;

  /// A driver's home (`users.homeLocation` {lat, lng}, 2026-10-25): their
  /// overtime after the work day ends when they arrive here or at a work
  /// site (they take the company car home).
  final ({double lat, double lng})? homeLocation;

  /// Their own side menu order on the web (paths, 2026-11-04; null = the
  /// default). Set by the person only, from the menu's "Edit menu".
  final List<String>? menuOrder;

  /// Their own bottom tabs on phones (paths, More not included, at most 4;
  /// 2026-11-08; null = the default). Set by the person in More → Bottom tabs.
  final List<String>? bottomTabs;

  /// Attendance page for the people under them (2026-10-23): managers and
  /// warehouse supervisors; the HR area ([UserRole.canSeeHr]) sees everyone.
  /// The employee map with the people under them (department heads,
  /// warehouse supervisors) or everyone (SM / GM).
  bool get seesEmployeesMap => can.seesEmployeesMap || isManager;

  bool get seesTeamAttendance => role.canSeeHr || isManager || role == UserRole.warehouseSupervisor;

  /// Department heads and other managers (factory / logistics manager, "Is a
  /// manager" people; user request 2026-11-14) also get Live tracking, Route
  /// history and Phone status, each with only the people under them
  /// ([peopleUnder]); KAM / SM / GM as before.
  bool get seesLiveTracking => can.isSupervisor || isManager || hasRole(UserRole.hr);
  bool get seesRouteHistory => can.isSupervisor || can.seesDrivers || isManager || hasRole(UserRole.hr);
  bool get seesPhoneStatus => can.seesPhoneStatus || isManager;

  /// Sees every employee on the people maps and Phone status like the SM /
  /// GM: HR (2026-11-25, user: HR must see all employees).
  bool get seesAllPeople => can.isAdmin || hasRole(UserRole.hr);

  /// Sees only the people under them on the people maps (not KAM / SM / GM / HR).
  bool get teamScopedMaps => !can.isSupervisor && !hasRole(UserRole.hr);

  /// Joining date 'yyyy-MM-dd' (HR, 2026-10-24): their leave year starts
  /// on its anniversary (`leaveYearOf` in leave_rules.dart); null = the
  /// calendar year.
  final String? joiningDate;

  /// Department id (`settings/departments`, 2026-10-24) as set on the user
  /// form / by HR; null = [defaultDepartmentOf] their role.
  final String? department;

  /// Archived (2026-12-11, user: someone who left the company): inactive and
  /// hidden even on the Users page (only its "Archived" chip shows them);
  /// their records stay and names still resolve. Set by the sales manager /
  /// GM on the user form (`archived`, `archivedAt`, `archivedBy`).
  final bool archived;
  final DateTime? archivedAt;
  final String? archivedBy;
  String? get departmentId => department ?? defaultDepartmentOf(role);

  /// The department a role belongs to until one is chosen (ids of
  /// `defaultDepartments`); workers: none (logistics or production, chosen
  /// per person — it decides who approves their leave).
  static String? defaultDepartmentOf(UserRole role) => switch (role) {
        UserRole.salesExec || UserRole.kam || UserRole.salesManager => 'sales',
        UserRole.driver || UserRole.logisticsManager || UserRole.forkliftDriver => 'logistics',
        UserRole.warehouseSupervisor => 'warehouse',
        UserRole.factoryManager || UserRole.operator || UserRole.engineer => 'production',
        UserRole.gm => 'admin',
        UserRole.hr => 'hr',
        UserRole.accounting => 'accounting',
        UserRole.procurement => 'procurement',
        _ => null,
      };

  /// Stored extra roles: known roles only, without the main one, no repeats.
  static List<UserRole> extraRolesFrom(Object? v, UserRole main) => [
        if (v is List)
          for (final r in {for (final x in v) UserRole.fromValue('$x')})
            if (r != UserRole.unknown && r != main) r,
      ];

  static bool defaultAttendance(UserRole role, List<String> workSiteIds) => !role.isSales || workSiteIds.isNotEmpty;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) => AppUser.fromMap(doc.id, doc.data() ?? const {});

  factory AppUser.fromMap(String id, Map<String, dynamic> d) {
    return AppUser(
      id: id,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      role: UserRole.fromValue(d['role'] as String?),
      extraRoles: extraRolesFrom(d['extraRoles'], UserRole.fromValue(d['role'] as String?)),
      kamId: d['kamId'] as String?,
      active: d['active'] as bool? ?? false,
      odooName: d['odooName'] as String? ?? '',
      odooUserId: (d['odooUserId'] as num?)?.toInt(),
      erpAccess: ErpAccess.fromMap(d['erpAccess']),
      monthlyTarget: (d['monthlyTarget'] as num?)?.toInt() ?? 0,
      appVersions: InstalledVersion.parseAll(d['appVersions']),
      updateRemindedAt: (d['updateRemindedAt'] as Timestamp?)?.toDate(),
      companyId: d['companyId'] as String? ?? '',
      position: d['position'] as String? ?? '',
      approval: d['approval'] as String? ?? '',
      registeredAt: (d['registeredAt'] as Timestamp?)?.toDate(),
      registeredFrom: RegistrationSource.fromMap(d['registeredFrom']),
      workSiteIds: List<String>.from(d['workSiteIds'] as List? ?? const []),
      overtimeAllowed: d['overtimeAllowed'] == true,
      overtimeMaxMin: (d['overtimeMaxMin'] as num?)?.toInt(),
      attendanceRequired: d['attendanceRequired'] as bool?,
      leaveSiteAllowed: d['leaveSiteAllowed'] as bool?,
      liveTracking: d['liveTracking'] as bool?,
      workSchedule: WorkHours.tryParse(d['workSchedule']),
      managerId: d['managerId'] as String?,
      markedManager: d['isManager'] == true,
      supervisorId: d['supervisorId'] as String?,
      homeLocation: switch (d['homeLocation']) {
        {'lat': final num lat, 'lng': final num lng} => (lat: lat.toDouble(), lng: lng.toDouble()),
        _ => null,
      },
      menuOrder: switch (d['menuOrder']) {
        final List l when l.isNotEmpty => [for (final p in l) if (p is String) p],
        _ => null,
      },
      bottomTabs: switch (d['bottomTabs']) {
        final List l when l.isNotEmpty => [for (final p in l) if (p is String) p],
        _ => null,
      },
      joiningDate: switch (d['joiningDate']) {
        final String s when DateTime.tryParse(s) != null => s,
        _ => null,
      },
      department: switch (d['department']) {
        final String s when s.isNotEmpty => s,
        _ => null,
      },
      archived: d['archived'] == true,
      archivedAt: (d['archivedAt'] as Timestamp?)?.toDate(),
      archivedBy: d['archivedBy'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.value,
        'extraRoles': [for (final r in extraRoles) if (r != role && r != UserRole.unknown) r.value],
        'kamId': role == UserRole.salesExec ? kamId : null,
        'active': active,
        'odooName': roles.any((r) => r.isTracked) ? odooName : '',
        'monthlyTarget': role.isTracked ? monthlyTarget : 0,
        'companyId': companyId,
        'position': position,
        'workSiteIds': workSiteIds,
        'overtimeAllowed': overtimeAllowed,
        'overtimeMaxMin': overtimeAllowed ? overtimeMaxMin : null,
        'attendanceRequired': ?attendanceRequired,
        'leaveSiteAllowed': ?leaveSiteAllowed,
        // Written as null too, so "as the role" clears an earlier choice.
        'liveTracking': liveTracking,
        'workSchedule': workSchedule?.toMap(),
        'managerId': managerId,
        'isManager': roles.any((r) => r.isManagerRole) ? false : markedManager,
        'supervisorId': role.supervisedByWarehouse ? supervisorId : null,
        'homeLocation': role == UserRole.driver && homeLocation != null
            ? {'lat': homeLocation!.lat, 'lng': homeLocation!.lng}
            : null,
        'joiningDate': joiningDate,
        'department': department,
      };
}
