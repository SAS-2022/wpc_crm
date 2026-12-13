import '../../core/app_user.dart';
import '../../core/search_text.dart';

/// Users page status chips (user request 2026-10-19).
/// [archived] (2026-12-11): people who left; every other chip leaves them out.
enum UserStatusFilter { all, active, pending, inactive, olderApp, archived }

/// Search and filters of the Users page. [search] matches name, email,
/// phone and position (by its label); empty sets / null = no filter.
class UserFilter {
  const UserFilter({
    this.search = '',
    this.status = UserStatusFilter.all,
    this.roles = const {},
    this.companyId,
    this.siteId,
    this.departments = const {},
  });

  final String search;
  final UserStatusFilter status;
  final Set<UserRole> roles;
  final String? companyId;
  final String? siteId;

  /// Department ids (`AppUser.departmentId`, '' = none), 2026-10-24.
  final Set<String> departments;

  /// Role, company and site (the status chips and search are shown apart).
  int get sheetCount => roles.length + departments.length + (companyId == null ? 0 : 1) + (siteId == null ? 0 : 1);

  UserFilter copyWith({
    String? search,
    UserStatusFilter? status,
    Set<UserRole>? roles,
    String? Function()? companyId,
    String? Function()? siteId,
    Set<String>? departments,
  }) =>
      UserFilter(
        search: search ?? this.search,
        status: status ?? this.status,
        roles: roles ?? this.roles,
        companyId: companyId == null ? this.companyId : companyId(),
        siteId: siteId == null ? this.siteId : siteId(),
        departments: departments ?? this.departments,
      );

  /// [roleLabel]: the role's name in the reader's language (the role is
  /// the job; the Positions list is gone, 2026-10-21);
  /// [outdated]: on an older app build than the newest.
  bool matches(AppUser u, {required String Function(UserRole) roleLabel, required bool Function(AppUser) outdated}) {
    if (u.archived != (status == UserStatusFilter.archived)) return false;
    final ok = switch (status) {
      UserStatusFilter.all => true,
      UserStatusFilter.active => u.active,
      UserStatusFilter.pending => u.isPendingApproval,
      UserStatusFilter.inactive => !u.active && !u.isPendingApproval,
      UserStatusFilter.olderApp => u.active && outdated(u),
      UserStatusFilter.archived => true,
    };
    if (!ok) return false;
    if (roles.isNotEmpty && !u.roles.any(roles.contains)) return false;
    if (companyId != null && u.companyId != companyId) return false;
    if (siteId != null && !u.workSiteIds.contains(siteId)) return false;
    if (departments.isNotEmpty && !departments.contains(u.departmentId ?? '')) return false;
    final q = foldSearch(search);
    if (q.isEmpty) return true;
    final digits = searchDigits(search);
    return searchHas(u.name, q) ||
        searchHas(u.email, q) ||
        searchHas(roleLabel(u.role), q) ||
        (digits.length >= 3 && searchDigits(u.phone).contains(digits));
  }
}
