import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../vehicles/vehicle.dart';
import '../vehicles/vehicle_widgets.dart';
import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../attendance/attendance_rules.dart' show formatMinutes;
import '../users/users_repository.dart';
import 'notifications.dart';
import '../hr/hr_actions.dart';
import '../hr/loans.dart';
import '../hr/loans_screen.dart' show loanKindLabel;
import '../hr/hr_actions_screen.dart' show hrKindLabel;
import '../attendance/absence.dart';
import '../attendance/absence_sheet.dart' show absenceLeaveLabel, absenceReasonIcon, absenceReasonLabel;
import '../clients/client_status.dart';
import '../clients/client_status_widgets.dart';
import '../../core/app_version.dart';
import '../hr/employee_record.dart' show IdType;
import '../hr/employee_record_widgets.dart' show idTypeLabel;
import '../attendance/team_alerts.dart' show TeamAlertKind;

/// Bell with the unread count; opens the notifications list.
class NotificationsBell extends ConsumerWidget {
  const NotificationsBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);
    return IconButton(
      tooltip: AppLocalizations.of(context).notifications,
      onPressed: () => context.push('/notifications'),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  /// '08:15' → '8:15 AM' in the reader's language.
  static String _clock(BuildContext context, String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts.first), m = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (h == null || m == null) return hhmm;
    return DateFormat.jm(Localizations.localeOf(context).toString()).format(DateTime(2026, 1, 1, h, m));
  }

  /// 'yyyy-MM-dd' – 'yyyy-MM-dd' as "Wed, Oct 22" or "Wed, Oct 22 – Thu, Oct 23".
  static String _range(BuildContext context, String from, String to) {
    final f = DateFormat.MMMEd(Localizations.localeOf(context).toString());
    final a = DateTime.tryParse(from), b = DateTime.tryParse(to);
    if (a == null) return from;
    return b == null || b == a ? f.format(a) : '${f.format(a)} – ${f.format(b)}';
  }

  static String _renewal(AppLocalizations l10n, String item) =>
      switch (Renewal.values.asNameMap()[item]) {
        final r? => renewalLabel(l10n, r),
        null => item,
      };

  String _hrKind(AppLocalizations l10n, String issue) => hrKindLabel(l10n, HrActionKind.fromKey(issue));

  String _loanKind(AppLocalizations l10n, String issue) => loanKindLabel(l10n, LoanKind.fromKey(issue)).toLowerCase();

  String _checkIn(BuildContext context, AppLocalizations l10n, AppNotification n, String from, String meId) {
    final time = _clock(context, n.time);
    return [
      n.fromId == meId ? l10n.notifCheckedInSelf(time) : l10n.notifCheckedIn(from, time),
      if (n.siteName.isNotEmpty) n.siteName,
      if (n.count > 0) l10n.notifMinutesLate(n.count),
    ].join(' · ');
  }

  String _teamAlert(BuildContext context, AppLocalizations l10n, AppNotification n, String from, String owner) {
    if (n.fromId == n.ownerId) return l10n.notifTeamAlertFirst(owner, _clock(context, n.time));
    final what = switch (TeamAlertKind.fromKey(n.issue)) {
      TeamAlertKind.late => l10n.alertLate(_clock(context, n.time)),
      TeamAlertKind.breakRequest => l10n.alertBreakAsked,
      TeamAlertKind.earlyCheckout => l10n.alertEarlyCheckout,
      TeamAlertKind.absence => l10n.alertAbsence,
    };
    return l10n.notifTeamAlertEscalated(n.count, owner, what, from);
  }

  String _text(BuildContext context, AppLocalizations l10n, AppNotification n, String from, String owner, String day, String meId) =>
      switch (n.type) {
        NotificationType.attendanceCheckedIn => _checkIn(context, l10n, n, from, meId),
        NotificationType.attendanceLate => l10n.notifAttendanceLate(_clock(context, n.time)),
        NotificationType.teamAlert => _teamAlert(context, l10n, n, from, owner),
        NotificationType.poke => n.issue == 'general' ? l10n.notifPokeGeneral(from) : l10n.notifPoke(from),
        NotificationType.pokeReply => l10n.notifPokeReply(from),
        NotificationType.attendanceAtSite => l10n.notifAtSite(n.siteName, _clock(context, n.time)),
        NotificationType.overtimeStarted => switch (n.issue) {
            'driving' => n.ownerId == meId
                ? l10n.notifDriveOvertimeSelf(_clock(context, n.time))
                : l10n.notifDriveOvertime(owner, _clock(context, n.time)),
            'site' => l10n.notifOvertimeConfirmed(owner, n.siteName.isEmpty ? '' : ' · ${n.siteName}', _clock(context, n.time)),
            'field' => l10n.notifFieldOvertime(owner, _clock(context, n.time)),
            _ => n.ownerId == meId
                ? l10n.notifOvertimeStartedSelf(n.siteName, _clock(context, n.time))
                : l10n.notifOvertimeStarted(owner, n.siteName, _clock(context, n.time)),
          },
        NotificationType.overtimeAsk => n.issue == 'field'
            ? l10n.notifFieldOvertimeAsk(_clock(context, n.time))
            : n.issue == 'fieldAsk'
            ? l10n.notifFieldOvertimeStartAsk(_clock(context, n.time))
            : n.count > 0
            ? l10n.notifOvertimeAskReminder(_clock(context, n.time))
            : l10n.notifOvertimeAsk(_clock(context, n.time), n.siteName),
        NotificationType.absenceReported => [
            l10n.notifAbsenceReported(owner, day, absenceReasonLabel(l10n, AbsenceReason.fromKey(n.issue))),
            if (n.note.isNotEmpty) '“${n.note}”',
          ].join(' '),
        NotificationType.absenceAccepted => l10n.notifAbsenceAccepted(from, day, absenceLeaveLabel(l10n, AbsenceLeave.fromKey(n.issue))),
        NotificationType.absenceRejected => l10n.notifAbsenceRejected(from, day),
        NotificationType.teamOnLeave => l10n.notifTeamOnLeave(owner, _range(context, n.date, n.note)),
        NotificationType.earlyCheckoutRequested => [
            l10n.notifEarlyCheckoutRequested(owner),
            if (n.note.isNotEmpty) '“${n.note}”',
          ].join(' '),
        NotificationType.earlyCheckoutApproved => l10n.notifEarlyCheckoutApproved(from),
        NotificationType.breakRequested => [
            l10n.notifBreakRequested(owner, n.count),
            if (n.note.isNotEmpty) '“${n.note}”',
          ].join(' '),
        NotificationType.breakApproved => l10n.notifBreakApproved(from, n.count),
        NotificationType.breakRejected => [
            l10n.notifBreakRejected(from),
            if (n.note.isNotEmpty) '“${n.note}”',
          ].join(' '),
        NotificationType.overtimeDayAllowed => [
            n.count > 0
                ? l10n.notifOvertimeAssigned(from, day, formatMinutes(n.count))
                : l10n.notifOvertimeDayAllowed(from, day),
            if (n.note.isNotEmpty) '“${n.note}”',
          ].join(' '),
        NotificationType.earlyCheckoutRejected => [
            l10n.notifEarlyCheckoutRejected(from),
            if (n.note.isNotEmpty) '“${n.note}”',
          ].join(' '),
        NotificationType.vehicleRenewalDue => n.count > 0
            ? l10n.notifVehicleRenewalDue(n.vehicleName, _renewal(l10n, n.issue), n.count, day)
            : l10n.notifVehicleRenewalExpired(n.vehicleName, _renewal(l10n, n.issue), day),
        NotificationType.companyDocExpiry => n.count > 0
            ? l10n.notifCompanyDocDue(n.note, n.count, day)
            : l10n.notifCompanyDocExpired(n.note, day),
        NotificationType.idExpiry => n.count > 0
            ? l10n.notifIdDue(n.note, idTypeLabel(l10n, IdType.fromValue(n.issue)), n.count, day)
            : l10n.notifIdExpired(n.note, idTypeLabel(l10n, IdType.fromValue(n.issue)), day),
        NotificationType.vehicleOilDue => n.count > 0
            ? l10n.notifVehicleOilDueSoon(n.vehicleName, n.count, formatKm(context, int.tryParse(n.note) ?? 0))
            : l10n.notifVehicleOilDue(n.vehicleName, formatKm(context, int.tryParse(n.note) ?? 0)),
        NotificationType.planSubmitted => l10n.notifPlanSubmitted(from, n.count, day),
        NotificationType.planApproved => l10n.notifPlanApproved(from, day),
        NotificationType.planRejected => l10n.notifPlanRejected(from, day),
        NotificationType.planChanged => l10n.notifPlanChanged(from, day),
        NotificationType.planItemsAdded => l10n.notifPlanItemsAdded(from, n.count, day),
        NotificationType.kamMeeting => n.issue == 'tasks'
            ? l10n.notifKamTasksAdded(from, n.count, day)
            : l10n.notifKamMeeting(from, day, n.count),
        NotificationType.kamTaskDone => l10n.notifKamTaskDone(from, n.clientName, n.note),
        NotificationType.kamTaskByKam => n.issue == 'reopened'
            ? l10n.notifKamTaskReopened(from, n.clientName)
            : l10n.notifKamTaskAdded(from, n.clientName),
        NotificationType.hrActionIssued => l10n.notifHrActionIssued(_hrKind(l10n, n.issue), n.note),
        NotificationType.hrActionAccepted => l10n.notifHrActionAccepted(owner, _hrKind(l10n, n.issue), n.note),
        NotificationType.loanRequested => l10n.notifLoanRequested(from, _loanKind(l10n, n.issue), '${n.count}', owner),
        NotificationType.loanApproved => [
            l10n.notifLoanApproved(from, _loanKind(l10n, n.issue), '${n.count}', owner),
            if (n.note.isNotEmpty) '“${n.note}”',
          ].join(' – '),
        NotificationType.loanRejected => [
            l10n.notifLoanRejected(from, _loanKind(l10n, n.issue), '${n.count}', owner),
            if (n.note.isNotEmpty) '“${n.note}”',
          ].join(' – '),
        NotificationType.visitComment => n.issue == 'reply'
            ? l10n.notifVisitReply(from, n.clientName, n.note)
            : l10n.notifVisitComment(from, n.clientName, n.note),
        NotificationType.clientVisitAssigned => n.count > 0
            ? l10n.notifClientVisitAssigned(from, n.clientName, n.count)
            : l10n.notifClientVisitAssignedAll(from, n.clientName),
        NotificationType.clientVisitedByOther => [
            n.issue == 'call' ? l10n.notifClientCalledByOther(from, n.clientName) : l10n.notifClientVisitedByOther(from, n.clientName),
            if (n.note.isNotEmpty) n.note,
          ].join(' · '),
        NotificationType.clientsTransferredIn => l10n.notifClientsTransferredIn(from, n.count),
        NotificationType.clientsTransferredOut =>
          l10n.notifClientsTransferredOut(from, n.count, n.ownerId.isEmpty ? l10n.unassigned : owner),
        // A note from the approver (2026-11-21); the next step's people see
        // whose note it is.
        NotificationType.leaveRequested => [
            l10n.notifLeaveRequested(owner),
            if (n.note.isNotEmpty) l10n.leaveNoteFrom(from, n.note),
          ].join(' – '),
        NotificationType.leaveApproved => [l10n.notifLeaveApproved(from), if (n.note.isNotEmpty) '“${n.note}”'].join(' '),
        NotificationType.leaveRejected => [l10n.notifLeaveRejected(from), if (n.note.isNotEmpty) '“${n.note}”'].join(' '),
        NotificationType.leaveStepApproved =>
          [l10n.notifLeaveStepApproved(from), if (n.note.isNotEmpty) '“${n.note}”'].join(' '),
        NotificationType.leaveReminder => l10n.notifLeaveReminder(owner, n.count),
        NotificationType.leaveUpdate => switch (LeaveUpdate.values.asNameMap()[n.issue]) {
            LeaveUpdate.stepApproved => l10n.notifLeaveUpdateStepApproved(from, owner),
            LeaveUpdate.approved => l10n.notifLeaveUpdateApproved(from, owner),
            LeaveUpdate.rejected => l10n.notifLeaveUpdateRejected(from, owner),
            LeaveUpdate.cancelled => l10n.notifLeaveUpdateCancelled(owner),
            _ => l10n.notifLeaveUpdateSent(owner),
          } +
            (n.note.isEmpty ? '' : ' “${n.note}”'),
        NotificationType.leaveChanged =>
          [n.issue == 'cancelled' ? l10n.notifLeaveCancelledByHr(from) : l10n.notifLeaveChangedByHr(from), if (n.note.isNotEmpty) '“${n.note}”']
              .join(' '),
        NotificationType.clientStatusRequested =>
          l10n.notifClientStatusRequested(from, n.clientName, clientStatusLabel(l10n, ClientStatus.fromKey(n.issue))),
        NotificationType.clientStatusApproved =>
          l10n.notifClientStatusApproved(from, n.clientName, clientStatusLabel(l10n, ClientStatus.fromKey(n.issue))),
        NotificationType.updateReminder => l10n.notifUpdateReminder(from),
        NotificationType.registrationRequested => l10n.notifRegistrationRequested(owner),
        NotificationType.clientStatusRejected =>
          l10n.notifClientStatusRejected(from, n.clientName, clientStatusLabel(l10n, ClientStatus.fromKey(n.issue))),
        NotificationType.trackingIssue => switch (n.issue) {
            'gpsOff' => l10n.notifGpsOff(from),
            'locationDenied' => l10n.notifLocationDenied(from),
            'notAlways' => l10n.notifLocationNotAlways(from),
            'offline' => l10n.notifTrackingOffline(from),
            'noAnswer' => l10n.notifPhoneNoAnswer(from, _clock(context, n.time), n.count),
            'notificationsOff' => l10n.notifNotificationsOff(from),
            _ => l10n.notifBatteryOptimized(from),
          },
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(notificationsProvider).value ?? const <AppNotification>[];
    final users = {for (final u in ref.watch(usersProvider).value ?? const <AppUser>[]) u.id: u};
    final meId = ref.watch(currentUserProvider).value?.id ?? '';
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        actions: [
          if (list.any((n) => !n.read))
            TextButton(onPressed: () => markAllRead(list), child: Text(l10n.markAllRead)),
        ],
      ),
      body: list.isEmpty
          ? Center(child: Text(l10n.noNotifications))
          : ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final n = list[i];
                final day = n.date.isEmpty ? '' : DateFormat.MMMEd(locale).format(DateTime.parse(n.date));
                return ListTile(
                  tileColor: n.read ? null : Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35),
                  leading: Icon(switch (n.type) {
                    NotificationType.planSubmitted => Icons.assignment,
                    NotificationType.planApproved => Icons.check_circle,
                    NotificationType.planRejected => Icons.cancel,
                    NotificationType.planChanged => Icons.edit_calendar,
                    NotificationType.planItemsAdded => Icons.playlist_add,
                    NotificationType.visitComment => Icons.comment_outlined,
                    NotificationType.clientVisitAssigned => Icons.add_location_alt_outlined,
                    NotificationType.clientVisitedByOther => Icons.storefront,
                    NotificationType.kamMeeting => Icons.handshake_outlined,
                    NotificationType.kamTaskDone => Icons.task_alt,
                    NotificationType.kamTaskByKam => n.issue == 'reopened' ? Icons.undo : Icons.add_task,
                    NotificationType.hrActionIssued => Icons.gavel,
                    NotificationType.hrActionAccepted => Icons.verified_outlined,
                    NotificationType.loanRequested => Icons.request_quote_outlined,
                    NotificationType.loanApproved => Icons.price_check,
                    NotificationType.loanRejected => Icons.money_off,
                    NotificationType.clientsTransferredIn || NotificationType.clientsTransferredOut => Icons.swap_horiz,
                    NotificationType.leaveRequested => Icons.beach_access,
                    NotificationType.leaveApproved => Icons.event_available,
                    NotificationType.leaveRejected => Icons.event_busy,
                    NotificationType.leaveStepApproved => Icons.task_alt,
                    NotificationType.leaveChanged => Icons.edit_calendar,
                    NotificationType.leaveReminder => Icons.alarm,
                    NotificationType.leaveUpdate => Icons.info_outline,
                    NotificationType.clientStatusRequested => Icons.store_mall_directory_outlined,
                    NotificationType.clientStatusApproved => Icons.check_circle,
                    NotificationType.clientStatusRejected => Icons.cancel,
                    NotificationType.updateReminder => Icons.system_update,
                    NotificationType.registrationRequested => Icons.person_add_alt,
                    NotificationType.attendanceCheckedIn => Icons.how_to_reg,
                    NotificationType.attendanceLate => Icons.alarm,
                    NotificationType.teamAlert => Icons.assignment_late_outlined,
                    NotificationType.poke => Icons.notifications_active,
                    NotificationType.pokeReply => Icons.directions_run,
                    NotificationType.attendanceAtSite => Icons.warning_amber_rounded,
                    NotificationType.overtimeStarted || NotificationType.overtimeAsk => Icons.more_time,
                    NotificationType.absenceReported => absenceReasonIcon(AbsenceReason.fromKey(n.issue)),
                    NotificationType.absenceAccepted => Icons.event_available,
                    NotificationType.absenceRejected => Icons.event_busy,
                    NotificationType.teamOnLeave => Icons.beach_access,
                    NotificationType.earlyCheckoutRequested => Icons.directions_walk,
                    NotificationType.earlyCheckoutApproved => Icons.check_circle,
                    NotificationType.earlyCheckoutRejected => Icons.cancel,
                    NotificationType.breakRequested => Icons.free_breakfast_outlined,
                    NotificationType.breakApproved => Icons.check_circle,
                    NotificationType.breakRejected => Icons.cancel,
                    NotificationType.overtimeDayAllowed => Icons.more_time,
                    NotificationType.vehicleRenewalDue => Icons.directions_car_outlined,
                    NotificationType.vehicleOilDue => Icons.oil_barrel_outlined,
                    NotificationType.companyDocExpiry => Icons.event_busy_outlined,
                    NotificationType.idExpiry => Icons.badge_outlined,
                    NotificationType.trackingIssue => switch (n.issue) {
                        'battery' => Icons.battery_alert,
                        'offline' => Icons.signal_wifi_off,
                        'noAnswer' => Icons.phonelink_off,
                        'notificationsOff' => Icons.notifications_off,
                        _ => Icons.location_off,
                      },
                  }, color: n.type == NotificationType.trackingIssue || n.type == NotificationType.teamAlert ? Theme.of(context).colorScheme.error : null),
                  title: Text(_text(context, l10n, n, users[n.fromId]?.name ?? '', users[n.ownerId]?.name ?? '', day, meId)),
                  subtitle: n.createdAt == null ? null : Text(DateFormat.MMMd(locale).add_jm().format(n.createdAt!)),
                  onTap: () {
                    if (!n.read) markRead(n.id);
                    switch (n.type) {
                      case NotificationType.clientsTransferredIn || NotificationType.clientsTransferredOut:
                        context.go('/clients');
                      case NotificationType.trackingIssue:
                        context.push('/people');
                      case NotificationType.leaveRequested ||
                            NotificationType.leaveApproved ||
                            NotificationType.leaveRejected ||
                            NotificationType.leaveStepApproved ||
                            NotificationType.leaveReminder ||
                            NotificationType.leaveUpdate ||
                            NotificationType.leaveChanged:
                        context.push('/leave/${n.ref}');
                      case NotificationType.clientStatusRequested ||
                            NotificationType.clientStatusApproved ||
                            NotificationType.clientStatusRejected:
                        context.push('/clients/${n.ref}');
                      case NotificationType.updateReminder:
                        openAppStore();
                      case NotificationType.attendanceCheckedIn when n.fromId != meId:
                        context.push('/attendance');
                      // Home: the manager's requests card / the person's attendance card.
                      case NotificationType.attendanceCheckedIn ||
                            NotificationType.attendanceLate ||
                            NotificationType.attendanceAtSite ||
                            NotificationType.overtimeStarted ||
                            NotificationType.overtimeAsk ||
                            NotificationType.earlyCheckoutRequested ||
                            NotificationType.earlyCheckoutApproved ||
                            NotificationType.earlyCheckoutRejected ||
                            NotificationType.breakRequested ||
                            NotificationType.breakApproved ||
                            NotificationType.breakRejected ||
                            NotificationType.overtimeDayAllowed:
                        context.go('/');
                      case NotificationType.absenceReported ||
                            NotificationType.absenceAccepted ||
                            NotificationType.absenceRejected:
                        if (n.ref.isNotEmpty) context.push('/absence/${n.ref}');
                      case NotificationType.teamOnLeave:
                        if (n.ref.isNotEmpty) context.push('/leave/${n.ref}');
                      case NotificationType.vehicleRenewalDue || NotificationType.vehicleOilDue:
                        if (n.ref.isNotEmpty) context.push('/vehicles/${n.ref}');
                      case NotificationType.companyDocExpiry:
                        if (n.ref.isNotEmpty) context.push('/documents/file/${n.ref}');
                      case NotificationType.idExpiry:
                        if (n.ref.isNotEmpty) context.push('/hr/employee/${n.ref}');
                      case NotificationType.visitComment:
                        if (n.ref.isNotEmpty) context.push('/visits/${n.ref}');
                      case NotificationType.clientVisitedByOther:
                        if (n.ref.isNotEmpty) context.push('/visits/${n.ref}');
                      case NotificationType.clientVisitAssigned:
                        if (n.ref.isNotEmpty) context.push('/clients/${n.ref}');
                      // The gate shows it until accepted.
                      case NotificationType.hrActionIssued:
                        context.go('/');
                      case NotificationType.kamMeeting || NotificationType.kamTaskDone || NotificationType.kamTaskByKam:
                        context.push(n.ref.isEmpty ? '/kam-meetings' : '/kam-meetings/${n.ref}');
                      case NotificationType.hrActionAccepted:
                        if (n.ref.isNotEmpty) context.push('/hr/action/${n.ref}');
                      case NotificationType.loanRequested || NotificationType.loanApproved || NotificationType.loanRejected:
                        context.push(n.ref.isEmpty ? '/hr' : '/hr/loan/${n.ref}');
                      case NotificationType.teamAlert:
                        context.push(n.ref.isEmpty ? '/team-alerts' : '/team-alerts/${n.ref}');
                      case NotificationType.poke:
                        context.go('/');
                      case NotificationType.pokeReply:
                        if (n.ref.isNotEmpty) context.push('/team-alerts/${n.ref}');
                      case NotificationType.registrationRequested:
                        context.push('/users/${n.ownerId}');
                      default:
                        context.push('/plan/${n.ownerId}?date=${n.date}');
                    }
                  },
                );
              },
            ),
    );
  }
}
