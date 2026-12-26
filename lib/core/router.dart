import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_user.dart';
import 'erp_access.dart';
import '../features/tracking/people_map_access.dart';
import '../features/erp/erp_access_providers.dart';
import '../features/erp/people/erp_access_screen.dart';
import '../features/erp/sales/erp_quote_screens.dart';
import '../features/announcements/announcement.dart';
import '../features/announcements/announcements_screen.dart';
import '../features/devices/phone_status_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/status_screens.dart';
import '../features/clients/given_items_widgets.dart';
import '../features/clients/client_tags.dart';
import '../features/clients/client_tags_screen.dart';
import '../features/clients/client_detail_screen.dart';
import '../features/clients/client_edit_screen.dart';
import '../features/clients/clients_map_screen.dart';
import '../features/clients/clients_screen.dart';
import '../features/clients/visit_rules_screen.dart';
import '../features/home/bottom_tabs_screen.dart';
import '../features/home/app_shell.dart';
import '../features/home/home_screen.dart';
import '../features/home/more_screen.dart';
import '../features/erp/products/erp_product_page.dart';
import '../features/erp/products/erp_products_screen.dart';
import '../features/erp/sales/erp_sales_screens.dart';
import '../features/erp/sales/sales_analysis_screen.dart';
import '../features/erp/accounting/erp_accounting_screens.dart';
import '../features/erp/accounting/erp_statements.dart' show StatementKind;
import '../features/erp/accounting/erp_statements_screens.dart';
import '../features/erp/purchase/erp_at_sea_screen.dart';
import '../features/erp/purchase/erp_landed_screens.dart';
import '../features/erp/purchase/erp_vendor_pay_screens.dart';
import '../features/erp/purchase/erp_bill_screens.dart';
import '../features/erp/purchase/erp_po_screens.dart';
import '../features/erp/purchase/erp_purchase_screens.dart';
import '../features/erp/purchase/erp_receive_screens.dart';
import '../features/erp/purchase/erp_reorder_screen.dart';
import '../features/erp/people/odoo_users_screen.dart';
import '../features/whatsapp/wa_news_screen.dart';
import '../features/whatsapp/wa_numbers_screen.dart';
import '../features/whatsapp/wa_templates_screen.dart';
import '../features/whatsapp/wa_access.dart';
import '../features/whatsapp/whatsapp_screen.dart';
import '../features/odoo/odoo_client_screen.dart';
import '../features/odoo/odoo_screen.dart';
import '../features/odoo/sales_analytics_screen.dart';
import '../features/import/import_hub_screen.dart';
import '../features/import/import_screen.dart';
import '../features/import/location_import_screen.dart';
import '../features/hr/employee_leave_screen.dart';
import '../features/hr/hr_actions_screen.dart';
import '../features/hr/hr_screen.dart';
import '../features/hr/loans_screen.dart';
import '../features/attendance/absence_screen.dart';
import '../features/hr/leave_request_form.dart';
import '../features/hr/leave_request_screen.dart';
import '../features/hr/leave_rules.dart' show myLeaveEnabled;
import '../features/hr/my_leave_screen.dart';
import '../features/users/profile_screen.dart';
import '../features/users/user_form_screen.dart';
import '../features/users/user_log_screen.dart';
import '../features/users/org_chart_screen.dart';
import '../features/attendance/team_alerts_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/plan/plan_map_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/plan/team_plans_screen.dart';
import '../features/home/stats.dart' show StatsRange;
import '../features/reports/report_sales_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/reports/score_settings_screen.dart';
import '../features/tracking/people_map_screen.dart';
import '../features/tracking/work_hours_screen.dart';
import '../features/visits/add_visit_screen.dart';
import '../features/visits/visit_detail_screen.dart';
import '../features/visits/visits_calendar_screen.dart';
import '../features/visits/visits_screen.dart';
import '../features/users/users_screen.dart';
import '../features/plan/plan_task.dart';
import 'providers.dart';
import '../features/clients/transfers_screen.dart';
import '../features/clients/catalogs_screen.dart';
import '../features/plan/team_plan_map_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/attendance/attendance_person_month_screen.dart';
import '../features/attendance/attendance_report_screen.dart';
import '../features/attendance/attendance_screen.dart';
import '../features/attendance/overtime_permission_screen.dart';
import '../features/attendance/work_sites_screen.dart';
import '../features/users/companies_screen.dart';
import '../features/settings/app_settings_screen.dart';
import '../features/settings/page_access.dart';
import '../features/settings/page_access_screen.dart';
import '../features/settings/tracking_schedules_screen.dart';
import '../features/vehicles/vehicles_screen.dart';
import '../features/documents/company_docs.dart' show DocSection;
import '../features/documents/company_docs_screen.dart';
import '../features/projects/project.dart' show canUseProjects;
import '../features/projects/projects_screen.dart';
import '../features/kam_meetings/kam_meeting.dart' show seesKamMeetings, managesKamMeetings;
import '../features/kam_meetings/kam_meeting_form.dart';
import '../features/kam_meetings/kam_meeting_screen.dart';
import '../features/kam_meetings/kam_meetings_screen.dart';
import '../features/products/product_import_screen.dart';
import '../features/products/products_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(currentUserProvider, (_, _) => refresh.value++);
  ref.listen(pageAccessProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final profile = ref.read(currentUserProvider);
      final loc = state.matchedLocation;
      String? goTo(String path) => loc == path ? null : path;

      if (auth.isLoading) return goTo('/splash');
      if (auth.value == null) return loc == '/register' ? null : goTo('/login');
      if (profile.isLoading) return loc == '/register' ? null : goTo('/splash');

      final me = profile.value;
      // Just registered: the profile is being written.
      if (me == null && loc == '/register') return null;
      // Unknown role: a newer app version is needed (see UserRole.unknown).
      if (me == null || !me.active || me.role == UserRole.unknown) return goTo('/no-access');
      if (const ['/splash', '/login', '/register', '/no-access'].contains(loc)) return '/';
      // HR, accounting, procurement: no sales pages (clients, visits, plans, maps).
      if (me.can.isBackOffice &&
          !const ['/', '/more', '/profile', '/notifications', '/bottom-tabs'].contains(loc) &&
          !loc.startsWith('/leave') &&
          !loc.startsWith('/absence/') &&
          !loc.startsWith('/team-alerts') &&
          !loc.startsWith('/hr') &&
          !loc.startsWith('/attendance') &&
          !(me.can.canManageHr && loc == '/departments') &&
          !(canSendAnnouncements(me) && loc == '/announcements') &&
          // Logistics manager: the drivers' live map and route history; logistics
          // and factory managers: the Users page for their people.
          !(me.can.seesDrivers && loc == '/drivers') &&
          // Department heads: Live tracking / Route history of their people (2026-11-14).
          !(me.seesLiveTracking && loc == '/live') &&
          !(me.seesRouteHistory && loc == '/history') &&
          !((me.seesLiveTracking || me.seesRouteHistory || me.seesEmployeesMap) && loc == '/people') &&
          !(me.can.managesVehicles && loc.startsWith('/vehicles')) &&
          !(me.seesPhoneStatus && loc == '/phone-status') &&
          !(me.can.seesCompanyDocs && loc.startsWith('/documents')) &&
          !(me.can.managesUsers && loc.startsWith('/users')) &&
          // ERP pages their ERP access opens (e.g. warehouse supervisors receiving, 2026-12-17).
          !(loc.startsWith('/erp') && erpAllowsLocation(me, erpAccessOf(me), loc) == true)) {
        return '/';
      }
      if (loc == '/drivers' && !me.can.seesDrivers) return '/';
      if (loc == '/phone-status' && !me.seesPhoneStatus) return '/';
      if (loc == '/live' && !me.seesLiveTracking) return '/';
      if (loc == '/history' && !me.seesRouteHistory) return '/';
      if (loc == '/people' && !(me.seesLiveTracking || me.seesRouteHistory || me.seesEmployeesMap)) return '/';
      if (loc.startsWith('/vehicles') && !me.can.managesVehicles) return '/';
      if (loc.startsWith('/documents') && !me.can.seesCompanyDocs) return '/';
      // Projects (2026-11-17): the sales team, SM and GM.
      if ((loc.startsWith('/projects') || loc == '/products') && !canUseProjects(me)) return '/';
      // KAM meetings (2026-11-22): SM / GM, and KAMs (their own).
      if (loc.startsWith('/kam-meetings') && !seesKamMeetings(me)) return '/';
      if ((loc == '/kam-meetings/new' || loc.endsWith('/edit') && loc.startsWith('/kam-meetings')) && !managesKamMeetings(me)) {
        return '/kam-meetings';
      }
      if (loc == '/announcements' && !canSendAnnouncements(me)) return '/';
      // Odoo (2026-12-13): read-only matching report, developer account only.
      if ((loc == '/odoo' || (loc.startsWith('/clients/') && loc.endsWith('/odoo'))) && !seesOdoo(me)) return '/';
      // WhatsApp: chats for the sales team too (2026-12-24); numbers,
      // templates and news for managers.
      if (loc.startsWith('/whatsapp') && !seesWhatsapp(me)) return '/';
      if (loc.startsWith('/whatsapp/') && !managesWhatsapp(me)) return '/whatsapp';
      // ERP workspaces + Analytics (step 8, 2026-12-15): by the person's ERP
      // access (Settings → ERP access); the developer account sees everything.
      if (erpAllowsLocation(me, erpAccessOf(me), loc) == false) return '/';
      if (loc.startsWith('/hr') && !me.can.canSeeHr) return '/';
      // Departments: HR edits them too (HR area → Leave types tab).
      if (loc == '/departments' && !me.can.canManageHr) return '/';
      // Managers and warehouse supervisors: the attendance of the people under them.
      if (loc.startsWith('/attendance') && !me.seesTeamAttendance) return '/';
      if (loc == '/attendance/map' && !me.seesEmployeesMap) return '/';
      // "My leave" is greyed out until finished; requests to approve still open.
      if (!myLeaveEnabled && (loc == '/leave' || loc == '/leave/new')) return '/';
      if (loc.startsWith('/users') && !me.can.managesUsers) return '/';
      if ((loc.startsWith('/import') || loc == '/visit-rules' || loc == '/given-items' || loc == '/client-tags' || loc == '/location-types' || loc == '/work-hours' || loc == '/work-sites' || loc == '/companies' || loc.startsWith('/settings')) && !me.can.isAdmin) return '/';
      if (const ['/reports', '/reports/sales', '/team-plans', '/team-plans/map', '/transfers', '/catalogs'].contains(loc) &&
          !me.can.isSupervisor) {
        return '/';
      }
      if (loc.startsWith('/plan/') && !me.can.isSupervisor && !loc.startsWith('/plan/${me.id}')) return '/';
      // Pages turned off for the role (App settings → Page access).
      if (!(ref.read(pageAccessProvider).value ?? PageAccess.defaults).allowsLocation(me, loc)) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/no-access', builder: (_, _) => const NoAccessScreen()),
      StatefulShellRoute(
        builder: (_, state, shell) => AppShell(shell: shell, location: state.uri.path),
        navigatorContainerBuilder: (_, shell, children) => BranchPager(shell: shell, children: children),
        branches: [
          StatefulShellBranch(preload: true, routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'plan/:uid',
                  builder: (_, state) => PlanScreen(
                    userId: state.pathParameters['uid']!,
                    initialDate: state.uri.queryParameters['date'],
                  ),
                  routes: [
                    GoRoute(
                      path: 'map',
                      builder: (_, state) => PlanMapScreen(
                        userId: state.pathParameters['uid']!,
                        date: state.uri.queryParameters['date'] ?? dayKey(DateTime.now()),
                      ),
                    ),
                  ],
                ),
                GoRoute(path: 'notifications', builder: (_, _) => const NotificationsScreen()),
              ],
            ),
          ]),
          StatefulShellBranch(preload: true, routes: [
            GoRoute(
              path: '/clients',
              builder: (_, _) => const ClientsScreen(),
              routes: [
                // Before ':id' so "new" isn't read as a client id.
                GoRoute(path: 'new', builder: (_, _) => const ClientEditScreen(clientId: null)),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => ClientDetailScreen(clientId: state.pathParameters['id']!),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (_, state) => ClientEditScreen(clientId: state.pathParameters['id']!),
                    ),
                    GoRoute(
                      path: 'visit',
                      builder: (_, state) => AddVisitScreen(clientId: state.pathParameters['id']!),
                    ),
                    GoRoute(
                      path: 'call',
                      builder: (_, state) => AddVisitScreen(clientId: state.pathParameters['id']!, call: true),
                    ),
                    // Odoo quotations / orders / statement / sales history (developer only).
                    GoRoute(path: 'odoo', builder: (_, state) => OdooClientScreen(clientId: state.pathParameters['id']!)),
                  ],
                ),
              ],
            ),
            GoRoute(path: '/map', builder: (_, _) => const ClientsMapScreen()),
          ]),
          StatefulShellBranch(preload: true, routes: [
            GoRoute(
              path: '/visits',
              builder: (_, _) => const VisitsScreen(),
              routes: [
                // Before ':id' so "new" isn't read as a visit id.
                GoRoute(
                  path: 'calendar',
                  builder: (_, state) => VisitsCalendarScreen(
                    uid: state.uri.queryParameters['uid'],
                    month: state.uri.queryParameters['month'],
                  ),
                ),
                GoRoute(
                  path: 'new/:clientId',
                  builder: (_, state) => AddVisitScreen(clientId: state.pathParameters['clientId']!),
                ),
                GoRoute(
                  path: 'call/:clientId',
                  builder: (_, state) => AddVisitScreen(clientId: state.pathParameters['clientId']!, call: true),
                ),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => VisitDetailScreen(visitId: state.pathParameters['id']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(preload: true, routes: [
            GoRoute(path: '/more', builder: (_, _) => const MoreScreen()),
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
            GoRoute(path: '/bottom-tabs', builder: (_, _) => const BottomTabsScreen()),
            GoRoute(
              path: '/leave',
              builder: (_, _) => const MyLeaveScreen(),
              routes: [
                // Before ':id' so "new" isn't read as a request id.
                GoRoute(path: 'new', builder: (_, _) => const LeaveRequestForm()),
                GoRoute(path: ':id', builder: (_, state) => LeaveRequestScreen(id: state.pathParameters['id']!)),
              ],
            ),
            // Team follow-ups (2026-11-11): whoever was told (the data rules decide).
            GoRoute(
              path: '/team-alerts',
              builder: (_, _) => const TeamAlertsScreen(),
              routes: [
                GoRoute(path: ':id', builder: (_, state) => TeamAlertScreen(id: state.pathParameters['id']!)),
              ],
            ),
            GoRoute(path: '/absence/:id', builder: (_, state) => AbsenceScreen(id: state.pathParameters['id']!)),
            GoRoute(
              path: '/hr',
              builder: (_, _) => const HrScreen(),
              routes: [
                GoRoute(
                  path: 'employee/:uid',
                  builder: (_, state) => EmployeeLeaveScreen(
                    uid: state.pathParameters['uid']!,
                    year: int.tryParse(state.uri.queryParameters['year'] ?? ''),
                  ),
                ),
                // Warnings / deductions / rewards / notes (2026-11-07); 'new' before ':id'.
                GoRoute(path: 'action/new', builder: (_, state) => HrActionForm(uid: state.uri.queryParameters['uid'])),
                GoRoute(path: 'action/:id', builder: (_, state) => HrActionScreen(id: state.pathParameters['id']!)),
                GoRoute(path: 'action/:id/edit', builder: (_, state) => HrActionForm(id: state.pathParameters['id']!)),
                // Salary advances / loans (2026-12-08); 'new' before ':id'.
                GoRoute(path: 'loan/new', builder: (_, state) => LoanForm(uid: state.uri.queryParameters['uid'])),
                GoRoute(path: 'loan/:id', builder: (_, state) => LoanScreen(id: state.pathParameters['id']!)),
                GoRoute(path: 'loan/:id/edit', builder: (_, state) => LoanForm(id: state.pathParameters['id']!)),
              ],
            ),
            // People map (2026-12-22): Live tracking, Route history and the
            // Employee Map in one page; their old addresses lead here.
            GoRoute(
              path: '/people',
              builder: (_, state) => PeopleMapScreen(
                mode: PeopleMapMode.people,
                onlyIds: state.uri.queryParameters['ids']?.split(',').where((id) => id.isNotEmpty).toSet(),
                personId: state.uri.queryParameters['uid'],
                date: state.uri.queryParameters['route'],
              ),
            ),
            GoRoute(path: '/live', redirect: (_, state) => peopleMapRedirect(state.uri, today: DateTime.now())),
            // Phones' GPS, internet and permissions (2026-11-01).
            GoRoute(path: '/phone-status', builder: (_, _) => const PhoneStatusScreen()),
            // Drivers only (sales manager, GM, logistics manager).
            GoRoute(
              path: '/drivers',
              builder: (_, state) => PeopleMapScreen(
                mode: PeopleMapMode.drivers,
                onlyIds: state.uri.queryParameters['ids']?.split(',').where((id) => id.isNotEmpty).toSet(),
                personId: state.uri.queryParameters['uid'],
                date: state.uri.queryParameters['route'],
              ),
            ),
            // Vehicles: sales manager, GM, logistics manager (2026-10-24).
            GoRoute(
              path: '/vehicles',
              builder: (_, _) => const VehiclesScreen(),
              routes: [
                // Before ':id' so "new" isn't read as a vehicle id.
                GoRoute(path: 'new', builder: (_, _) => const VehicleEditScreen()),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => VehicleScreen(id: state.pathParameters['id']!),
                  routes: [
                    GoRoute(path: 'edit', builder: (_, state) => VehicleEditScreen(id: state.pathParameters['id']!)),
                  ],
                ),
              ],
            ),
            // Company documents (2026-11-01): the tree, one page per folder
            // (?s=section&c=company&f=folder), and a file's page.
            GoRoute(
              path: '/documents',
              builder: (_, state) => CompanyDocsScreen(
                section: DocSection.values.asNameMap()[state.uri.queryParameters['s']],
                companyId: state.uri.queryParameters['c'] ?? '',
                folderId: state.uri.queryParameters['f'] ?? '',
              ),
              routes: [
                GoRoute(path: 'file/:id', builder: (_, state) => CompanyDocScreen(id: state.pathParameters['id']!)),
              ],
            ),
            // Projects (2026-11-17); 'new' before ':id'.
            GoRoute(
              path: '/projects',
              builder: (_, _) => const ProjectsScreen(),
              routes: [
                GoRoute(path: 'new', builder: (_, state) => ProjectEditScreen(clientId: state.uri.queryParameters['client'])),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => ProjectScreen(id: state.pathParameters['id']!),
                  routes: [
                    GoRoute(path: 'edit', builder: (_, state) => ProjectEditScreen(id: state.pathParameters['id']!)),
                  ],
                ),
              ],
            ),
            // Announcements to every employee (2026-12-01).
            GoRoute(path: '/announcements', builder: (_, _) => const AnnouncementsScreen()),
            // KAM meetings (2026-11-22); 'new' before ':id'.
            GoRoute(
              path: '/kam-meetings',
              builder: (_, _) => const KamMeetingsScreen(),
              routes: [
                GoRoute(path: 'new', builder: (_, state) => KamMeetingForm(kamId: state.uri.queryParameters['kam'])),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => KamMeetingScreen(id: state.pathParameters['id']!),
                  routes: [
                    GoRoute(path: 'edit', builder: (_, state) => KamMeetingForm(id: state.pathParameters['id']!)),
                  ],
                ),
              ],
            ),
            GoRoute(
              path: '/reports',
              builder: (_, _) => const ReportsScreen(),
              routes: [
                GoRoute(path: 'sales', builder: (_, state) {
                  final q = state.uri.queryParameters;
                  final from = DateTime.tryParse(q['from'] ?? ''), to = DateTime.tryParse(q['to'] ?? '');
                  return ReportSalesScreen(
                    key: ValueKey('${state.uri}'),
                    range: from == null || to == null ? StatsRange.month(DateTime.now()) : StatsRange(from, to),
                    who: q['who'],
                  );
                }),
              ],
            ),
            GoRoute(path: '/transfers', builder: (_, _) => const TransfersScreen()),
            GoRoute(path: '/catalogs', builder: (_, _) => const CatalogsScreen()),
            GoRoute(
              path: '/team-plans',
              builder: (_, state) => TeamPlansScreen(initialDate: state.uri.queryParameters['date']),
              routes: [
                GoRoute(
                  path: 'map',
                  builder: (_, state) => TeamPlanMapScreen(
                    date: state.uri.queryParameters['date'] ?? dayKey(DateTime.now()),
                  ),
                ),
              ],
            ),
            GoRoute(path: '/history', redirect: (_, state) => peopleMapRedirect(state.uri, today: DateTime.now())),
            GoRoute(path: '/visit-rules', builder: (_, _) => const VisitRulesScreen()),
            GoRoute(path: '/given-items', builder: (_, _) => const GivenItemRulesScreen()),
            GoRoute(path: '/client-tags', builder: (_, _) => const ClientTagsScreen()),
            GoRoute(
              path: '/location-types',
              builder: (_, _) => const ClientTagsScreen(kind: TagList.locationTypes),
            ),
            // Products (2026-11-17): the collection by decor, with prices.
            GoRoute(path: '/products', builder: (_, _) => const ProductsScreen()),
            GoRoute(path: '/work-hours', builder: (_, _) => const WorkHoursScreen()),
            GoRoute(path: '/departments', builder: (_, _) => const ClientTagsScreen(kind: TagList.departments)),
            GoRoute(
              path: '/settings',
              builder: (_, _) => const AppSettingsScreen(),
              routes: [
                GoRoute(path: 'tracking-schedules', builder: (_, _) => const TrackingSchedulesScreen()),
                GoRoute(path: 'score', builder: (_, _) => const ScoreSettingsScreen()),
                GoRoute(path: 'page-access', builder: (_, _) => const PageAccessScreen()),
              ],
            ),
            GoRoute(path: '/work-sites', builder: (_, _) => const WorkSitesScreen()),
            GoRoute(path: '/odoo', builder: (_, _) => const OdooScreen()),
            GoRoute(path: '/whatsapp', builder: (_, s) => WhatsappScreen(chatId: s.uri.queryParameters['chat'])),
            GoRoute(path: '/whatsapp/numbers', builder: (_, _) => const WaNumbersScreen()),
            GoRoute(path: '/whatsapp/templates', builder: (_, _) => const WaTemplatesScreen()),
            GoRoute(path: '/whatsapp/news', builder: (_, _) => const WaNewsScreen()),
            GoRoute(path: '/odoo/analytics', builder: (_, _) => const SalesAnalyticsScreen()),
            GoRoute(path: '/erp/accounting', builder: (_, _) => const ErpAccountingOverviewScreen()),
            GoRoute(
              path: '/erp/accounting/statements',
              builder: (_, state) => ErpStatementsScreen(
                key: ValueKey('${state.uri}'),
                kind: StatementKind.of(state.uri.queryParameters['k']),
                filter: state.uri.queryParameters['f'],
                query: state.uri.queryParameters['q'] ?? '',
              ),
              routes: [
                GoRoute(
                  path: ':kind/:id',
                  builder: (_, state) => ErpPartnerStatementScreen(
                    kind: StatementKind.of(state.pathParameters['kind']),
                    partnerId: int.tryParse(state.pathParameters['id']!) ?? 0,
                  ),
                ),
              ],
            ),
            for (final (path, kind) in [
              ('/erp/accounting/invoices', ErpAccountingListKind.invoices),
              ('/erp/accounting/payments', ErpAccountingListKind.payments),
              ('/erp/accounting/aging', ErpAccountingListKind.aging),
              ('/erp/accounting/collections', ErpAccountingListKind.collections),
              ('/erp/accounting/to-invoice', ErpAccountingListKind.toInvoice),
            ])
              GoRoute(
                path: path,
                builder: (_, state) => ErpAccountingListScreen(
                  key: ValueKey('${state.uri}'),
                  kind: kind,
                  filter: state.uri.queryParameters['f'],
                  query: state.uri.queryParameters['q'] ?? '',
                  salesperson: state.uri.queryParameters['sp'],
                ),
                routes: [
                  if (kind == ErpAccountingListKind.invoices)
                    GoRoute(path: ':id', builder: (_, state) => ErpInvoiceScreen(invoiceId: int.tryParse(state.pathParameters['id']!) ?? 0)),
                  if (kind == ErpAccountingListKind.payments)
                    GoRoute(path: ':id', builder: (_, state) => ErpPaymentScreen(paymentId: int.tryParse(state.pathParameters['id']!) ?? 0)),
                  if (kind == ErpAccountingListKind.aging)
                    GoRoute(path: ':key', builder: (_, state) => ErpCustomerAgingScreen(customerKey: state.pathParameters['key']!)),
                ],
              ),
            GoRoute(path: '/erp/purchase', builder: (_, _) => const ErpPurchaseOverviewScreen()),
            // RFQs / POs from WPC on the Odoo test copy + Min / max (ERP phase 2, 2026-12-17).
            GoRoute(path: '/erp/purchase/reorder', builder: (_, _) => const ErpReorderScreen()),
            // Receiving (2026-12-17): warehouse supervisors, phones and web.
            GoRoute(path: '/erp/purchase/receive', builder: (_, _) => const ReceiveListScreen()),
            // Stock at sea (2026-12-19).
            GoRoute(path: '/erp/purchase/at-sea', builder: (_, _) => const ErpAtSeaScreen()),
            GoRoute(
              path: '/erp/purchase/receive/:id',
              builder: (_, s) => ReceiveScreen(receiptId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            // Returns to the vendor (2026-12-17).
            GoRoute(
              path: '/erp/purchase/receive/:id/return',
              builder: (_, s) => ReturnScreen(receiptId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            GoRoute(path: '/erp/purchase/test', builder: (_, _) => const ErpTestPurchaseOrdersScreen()),
            GoRoute(path: '/erp/purchase/test/new', builder: (_, _) => const PurchaseFormScreen()),
            // Receipts / bills of those (test copy, 2026-12-17).
            GoRoute(
              path: '/erp/purchase/test/receipts/:id',
              builder: (_, s) => ErpReceiptScreen(receiptId: int.tryParse(s.pathParameters['id']!) ?? 0, test: true),
            ),
            // Vendors and vendor bills written from WPC (test copy, 2026-12-18).
            GoRoute(path: '/erp/purchase/test/vendors', builder: (_, _) => const TestVendorsScreen()),
            GoRoute(
              path: '/erp/purchase/test/vendors/new',
              builder: (_, s) => VendorFormScreen(pick: s.uri.queryParameters['pick'] == '1'),
            ),
            GoRoute(
              path: '/erp/purchase/test/vendors/:id/edit',
              builder: (_, s) => VendorFormScreen(vendorId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            GoRoute(path: '/erp/purchase/test/bills', builder: (_, _) => const TestBillsScreen()),
            GoRoute(
              path: '/erp/purchase/test/bills/new',
              builder: (_, s) => BillFormScreen(
                orderId: int.tryParse(s.uri.queryParameters['order'] ?? ''),
                reverseId: int.tryParse(s.uri.queryParameters['reverse'] ?? ''),
                refund: s.uri.queryParameters['refund'] == '1',
              ),
            ),
            GoRoute(
              path: '/erp/purchase/test/bills/:id',
              builder: (_, s) => ErpVendorBillScreen(billId: int.tryParse(s.pathParameters['id']!) ?? 0, test: true),
            ),
            GoRoute(
              path: '/erp/purchase/test/bills/:id/edit',
              builder: (_, s) => BillFormScreen(billId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            // Landed costs and vendor payments written from WPC (test copy, 2026-12-19).
            GoRoute(path: '/erp/purchase/test/landed', builder: (_, _) => const TestLandedListScreen()),
            GoRoute(
              path: '/erp/purchase/test/landed/new',
              builder: (_, s) => LandedFormScreen(billId: int.tryParse(s.uri.queryParameters['bill'] ?? '')),
            ),
            GoRoute(
              path: '/erp/purchase/test/landed/:id',
              builder: (_, s) => TestLandedScreen(landedId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            GoRoute(
              path: '/erp/purchase/test/landed/:id/edit',
              builder: (_, s) => LandedFormScreen(landedId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            GoRoute(path: '/erp/purchase/test/payments', builder: (_, _) => const TestPaymentsScreen()),
            GoRoute(path: '/erp/purchase/test/payments/new', builder: (_, _) => const PaymentFormScreen()),
            GoRoute(
              path: '/erp/purchase/test/payments/:id',
              builder: (_, s) => TestPaymentScreen(paymentId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            GoRoute(
              path: '/erp/purchase/test/:id',
              builder: (_, s) => ErpTestPurchaseOrderScreen(orderId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            GoRoute(
              path: '/erp/purchase/test/:id/edit',
              builder: (_, s) => PurchaseFormScreen(orderId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            for (final (path, kind) in [
              ('/erp/purchase/orders', ErpPurchaseListKind.orders),
              ('/erp/purchase/receipts', ErpPurchaseListKind.receipts),
              ('/erp/purchase/bills', ErpPurchaseListKind.bills),
              ('/erp/purchase/landed', ErpPurchaseListKind.landed),
              ('/erp/purchase/vendors', ErpPurchaseListKind.vendors),
            ])
              GoRoute(
                path: path,
                builder: (_, state) => ErpPurchaseListScreen(
                  key: ValueKey('${state.uri}'),
                  kind: kind,
                  filter: state.uri.queryParameters['f'],
                  query: state.uri.queryParameters['q'] ?? '',
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) {
                      final raw = state.pathParameters['id']!;
                      final id = int.tryParse(raw) ?? 0;
                      return switch (kind) {
                        ErpPurchaseListKind.orders => ErpPurchaseOrderScreen(orderId: id),
                        ErpPurchaseListKind.receipts => ErpReceiptScreen(receiptId: id),
                        ErpPurchaseListKind.bills => ErpVendorBillScreen(billId: id),
                        ErpPurchaseListKind.landed => ErpLandedCostScreen(costId: id),
                        ErpPurchaseListKind.vendors => ErpVendorScreen(vendorKey: raw),
                      };
                    },
                  ),
                ],
              ),
            GoRoute(path: '/erp/odoo-users', builder: (_, _) => const OdooUsersScreen()),
            GoRoute(path: '/erp/access', builder: (_, _) => const ErpAccessScreen()),
            // Quotations from WPC on the Odoo test copy (ERP phase 2, 2026-12-15).
            GoRoute(path: '/erp/sales/test', builder: (_, _) => const ErpTestQuotesScreen()),
            GoRoute(
              path: '/erp/sales/test/new',
              builder: (_, s) => QuoteFormScreen(clientId: s.uri.queryParameters['client']),
            ),
            // Deliveries / invoices of those orders (test copy, 2026-12-16).
            GoRoute(
              path: '/erp/sales/test/deliveries/:id',
              builder: (_, s) => ErpDeliveryScreen(deliveryId: int.tryParse(s.pathParameters['id']!) ?? 0, test: true),
            ),
            GoRoute(
              path: '/erp/sales/test/invoices/:id',
              builder: (_, s) => ErpInvoiceScreen(invoiceId: int.tryParse(s.pathParameters['id']!) ?? 0, test: true),
            ),
            GoRoute(
              path: '/erp/sales/test/:id',
              builder: (_, s) => ErpTestOrderScreen(orderId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            GoRoute(
              path: '/erp/sales/test/:id/edit',
              builder: (_, s) => QuoteFormScreen(orderId: int.tryParse(s.pathParameters['id']!) ?? 0),
            ),
            GoRoute(path: '/erp/sales', builder: (_, _) => const ErpSalesOverviewScreen()),
            GoRoute(path: '/erp/sales/analysis', builder: (_, _) => const SalesAnalysisScreen()),
            for (final (path, kind) in [
              ('/erp/sales/quotations', ErpSalesListKind.quotations),
              ('/erp/sales/orders', ErpSalesListKind.orders),
              ('/erp/sales/deliveries', ErpSalesListKind.deliveries),
            ])
              GoRoute(
                path: path,
                builder: (_, state) => ErpSalesListScreen(
                  key: ValueKey('${state.uri}'),
                  kind: kind,
                  filter: state.uri.queryParameters['f'],
                  query: state.uri.queryParameters['q'] ?? '',
                ),
                routes: [
                  if (kind == ErpSalesListKind.deliveries)
                    GoRoute(
                      path: ':id',
                      builder: (_, state) => ErpDeliveryScreen(deliveryId: int.tryParse(state.pathParameters['id']!) ?? 0),
                    )
                  else
                    GoRoute(
                      path: ':id',
                      builder: (_, state) => ErpSaleOrderScreen(orderId: int.tryParse(state.pathParameters['id']!) ?? 0),
                    ),
                ],
              ),
            GoRoute(path: '/erp/decors', builder: (_, _) => const ErpProductsScreen(key: ValueKey('decors'), decors: true)),
            GoRoute(
              path: '/erp/products',
              builder: (_, state) => ErpProductsScreen(
                key: ValueKey('products${state.uri.queryParameters['q'] ?? ''}'),
                query: state.uri.queryParameters['q'] ?? '',
              ),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) => ErpProductPage(productId: int.tryParse(state.pathParameters['id']!) ?? 0),
                ),
              ],
            ),
            GoRoute(path: '/companies', builder: (_, _) => const CompaniesScreen()),
            GoRoute(
              path: '/attendance',
              builder: (_, state) => AttendanceScreen(initialDate: DateTime.tryParse(state.uri.queryParameters['date'] ?? '')),
            ),
            GoRoute(path: '/attendance/map', redirect: (_, state) => peopleMapRedirect(state.uri, today: DateTime.now())),
            GoRoute(path: '/attendance/overtime', builder: (_, _) => const OvertimePermissionScreen()),
            GoRoute(path: '/attendance/report', builder: (_, _) => const AttendanceReportScreen()),
            GoRoute(
              path: '/attendance/report/:uid',
              builder: (_, state) =>
                  AttendancePersonMonthScreen(uid: state.pathParameters['uid']!, month: state.uri.queryParameters['month']),
            ),
            GoRoute(
              path: '/import',
              // Import page (2026-11-17): clients, locations, later products.
              builder: (_, _) => const ImportHubScreen(),
              routes: [
                GoRoute(path: 'clients', builder: (_, _) => const ImportScreen()),
                GoRoute(path: 'products', builder: (_, _) => const ProductImportScreen()),
                GoRoute(path: 'locations', builder: (_, _) => const LocationImportScreen()),
              ],
            ),
            GoRoute(
              path: '/users',
              builder: (_, _) => const UsersScreen(),
              routes: [
                GoRoute(path: 'new', builder: (_, _) => const UserFormScreen(userId: null)),
                GoRoute(path: 'log', builder: (_, state) => UserLogScreen(userId: state.uri.queryParameters['uid'])),
                GoRoute(path: 'chart', builder: (_, _) => const OrgChartScreen()),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => UserFormScreen(userId: state.pathParameters['id']),
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
});
