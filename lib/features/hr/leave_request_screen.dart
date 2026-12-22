import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../attachments/attachments.dart';
import '../attachments/attachments_section.dart';
import '../users/users_repository.dart';
import 'package:go_router/go_router.dart';

import 'leave_record_dialog.dart';
import 'leave_repository.dart';
import 'leave_rules.dart';
import 'leave_widgets.dart';
import '../../core/saving.dart';

/// One request: what, when, the approval steps in order (who decided, when,
/// comment), its documents, and the buttons for whoever acts now: Approve /
/// Reject for the current step's approver, Cancel for the owner while pending.
class LeaveRequestScreen extends ConsumerStatefulWidget {
  const LeaveRequestScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends ConsumerState<LeaveRequestScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } on StateError {
      messenger.showSnackBar(SnackBar(content: Text(l10n.leaveAlreadyDecided)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorWithMessage('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decide(AppUser me, {required bool approve}) async {
    final l10n = AppLocalizations.of(context);
    final comment = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(approve ? l10n.approveRequest : l10n.rejectRequest),
        content: TextField(
          controller: comment,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: approve ? l10n.leaveNotesLabel : l10n.rejectReason,
            helperText: l10n.leaveNotesHelp,
            helperMaxLines: 3,
            border: const OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.cancel)),
          FilledButton(
            style: approve ? null : FilledButton.styleFrom(backgroundColor: Theme.of(dialog).colorScheme.error),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(approve ? l10n.approve : l10n.reject),
          ),
        ],
      ),
    );
    final text = comment.text.trim();
    comment.dispose();
    if (ok != true || !mounted) return;
    final users = ref.read(usersProvider).value ?? const <AppUser>[];
    await _run(() => ref
        .read(leaveRepositoryProvider)
        .decide(id: widget.id, me: me, approve: approve, comment: text, users: users));
  }

  /// HR / GM / SM cancel an approved leave (2026-12-06): reason required.
  Future<void> _cancelApproved(AppUser me, LeaveRequest r) async {
    final l10n = AppLocalizations.of(context);
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setInner) => AlertDialog(
          title: Text(l10n.cancelApprovedLeave),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.cancelApprovedLeaveHelp),
              const SizedBox(height: 12),
              TextField(
                controller: note,
                autofocus: true,
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(labelText: l10n.changeLeaveReason, border: const OutlineInputBorder()),
                onChanged: (_) => setInner(() {}),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Theme.of(dialog).colorScheme.error),
              onPressed: note.text.trim().isEmpty ? null : () => Navigator.pop(dialog, true),
              child: Text(l10n.cancelApprovedLeave),
            ),
          ],
        ),
      ),
    );
    final text = note.text.trim();
    note.dispose();
    if (ok != true || !mounted) return;
    await _run(() => ref.read(leaveRepositoryProvider).cancelApproved(me: me, r: r, note: text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final lang = Localizations.localeOf(context).languageCode;
    final me = ref.watch(currentUserProvider).value;
    final async = ref.watch(leaveRequestProvider(widget.id));
    final r = async.value;
    if (me == null || r == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: async.isLoading ? const CircularProgressIndicator() : Text(l10n.noAccessTitle)),
      );
    }
    final users = {for (final u in ref.watch(usersProvider).value ?? const <AppUser>[]) u.id: u};
    final mine = r.uid == me.id;
    // HR / GM / SM correct an approved leave (2026-12-06, user); never their
    // own (the developer may, for testing). Absence leave: on the absence page.
    final canFix = r.status == LeaveStatus.approved && r.isLeave && me.can.canManageHr && (!mine || isDeveloper(me));
    final canAct = canDecide(me: me, requesterId: r.uid, awaitingKey: r.awaitingKey);
    // The sales manager rejects a sales executive's leave at any step (2026-12-22, user).
    final canReject = !canAct &&
        canRejectOutOfTurn(me: me, requester: users[r.uid], isLeave: r.isLeave, awaitingKey: r.awaitingKey);
    final fmt = DateFormat.yMMMd(locale).add_jm();
    final dates = leaveDatesText(r, locale, l10n);
    // A type that needs a document (sick leave: medical report) can't be
    // approved until one is attached; sick days reported from the attendance
    // card are sent without it (2026-10-22).
    final type = (ref.watch(leaveTypesProvider).value ?? LeaveType.defaults).where((t) => t.id == r.typeId).firstOrNull;
    final files = ref.watch(attachmentsProvider((parent: AttachmentParent.leaveRequests, id: r.id))).value;
    final documentMissing = r.status == LeaveStatus.pending &&
        (type?.needsDocument ?? false) &&
        !(type?.documentLater ?? false) &&
        files != null &&
        files.isEmpty;
    // A document that may come later (flight ticket): a reminder, never a block.
    final documentLater = (r.status == LeaveStatus.pending || r.status == LeaveStatus.approved) &&
        (type?.needsDocument ?? false) &&
        (type?.documentLater ?? false) &&
        files != null &&
        files.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(r.typeName(lang)), actions: [
        // A past record HR entered (2026-11-08) can be removed again.
        if (r.pastRecord && me.can.canManageHr)
          IconButton(
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: Text(l10n.deletePastLeave),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l10n.cancel)),
                    FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l10n.delete)),
                  ],
                ),
              );
              if (ok != true || !context.mounted) return;
              await ref.read(leaveRepositoryProvider).deletePastLeave(r.id);
              if (context.mounted) Navigator.of(context).maybePop();
            },
          ),
      ]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ListTile(
            leading: CircleAvatar(child: Text((users[r.uid]?.name ?? '?').characters.firstOrNull ?? '?')),
            title: Text(users[r.uid]?.name ?? ''),
            subtitle: Text([users[r.uid]?.role.label(l10n) ?? '', if (r.createdAt != null) fmt.format(r.createdAt!)]
                .where((s) => s.isNotEmpty)
                .join(' · ')),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(alignment: AlignmentDirectional.centerStart, child: LeaveStatusChip(request: r)),
          ),
          if (r.pastRecord)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(l10n.pastLeaveRecorded, style: theme.textTheme.bodySmall),
            ),
          if (dates.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.event),
              title: Text(dates),
              subtitle: r.halfDay
                  ? Text(l10n.halfDay)
                  : r.travelDay == null
                      ? null
                      : Text(l10n.travelAfterWorkOn(
                          DateFormat.MMMEd(locale).format(DateTime.parse(r.travelDay!)), r.departureTime ?? '')),
            ),
          // Work from home (2026-11-21): the days at home and what they use.
          if (r.workFromHome) ...[
            ListTile(
              leading: Icon(Icons.home_work_outlined, color: theme.colorScheme.tertiary),
              title: Text(l10n.workFromHome),
              subtitle: Text(r.wfhDays == null
                  ? l10n.leaveDaysCount(formatLeaveDays(r.days))
                  : l10n.wfhDaysCount(formatLeaveDays(r.wfhDays!), formatLeaveDays(r.days))),
            ),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: WfhNote()),
          ],
          if (r.reason.isNotEmpty)
            ListTile(leading: const Icon(Icons.notes), title: SelectableText(r.reason)),
          // HR area: the person's balance for the request's year.
          if (r.isLeave && me.can.canSeeHr)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: LeaveBalanceTable(uid: r.uid, day: r.from, highlightTypeId: r.typeId),
            ),
          if (documentMissing)
            ListTile(
              leading: Icon(Icons.attach_file, color: theme.colorScheme.error),
              title: Text(
                mine ? l10n.leaveDocumentMissingMine(type!.document(lang)) : l10n.leaveDocumentMissing(type!.document(lang)),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (documentLater)
            ListTile(
              leading: Icon(Icons.flight_takeoff, color: Colors.orange.shade800),
              title: Text(
                mine ? l10n.leaveTicketMissingMine(type!.document(lang)) : l10n.leaveTicketMissing(type!.document(lang)),
                style: TextStyle(color: Colors.orange.shade800),
              ),
            ),
          AttachmentsSection(
            owner: (parent: AttachmentParent.leaveRequests, id: r.id),
            // A later document (ticket) can still be added after approval.
            canAdd: (mine &&
                    (r.status == LeaveStatus.pending ||
                        (r.status == LeaveStatus.approved && (type?.documentLater ?? false)))) ||
                me.can.canManageHr,
            canDelete: me.can.canManageHr,
            canDeleteOwn: mine && r.status == LeaveStatus.pending,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(l10n.approvalOrder, style: theme.textTheme.titleMedium),
          ),
          for (final (i, s) in r.steps.indexed)
            ListTile(
              leading: Icon(
                switch (s.status) {
                  LeaveStatus.approved => Icons.check_circle,
                  LeaveStatus.rejected => Icons.cancel,
                  _ => i == r.stepIndex && r.status == LeaveStatus.pending ? Icons.hourglass_top : Icons.radio_button_unchecked,
                },
                color: switch (s.status) {
                  LeaveStatus.approved => Colors.green.shade700,
                  LeaveStatus.rejected => theme.colorScheme.error,
                  _ => i == r.stepIndex && r.status == LeaveStatus.pending ? Colors.orange.shade800 : theme.colorScheme.outline,
                },
              ),
              title: Text('${i + 1}. ${stepLabel(s, users, l10n)}'),
              subtitle: s.byId == null
                  ? null
                  : Text([
                      users[s.byId]?.name ?? '',
                      if (s.at != null) fmt.format(s.at!),
                      if (s.comment.isNotEmpty) '“${s.comment}”',
                    ].where((x) => x.isNotEmpty).join(' · ')),
            ),
          // Changes after approval (2026-12-06).
          if (r.hrChanges.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(l10n.leaveChangesTitle, style: theme.textTheme.titleMedium),
            ),
            for (final c in r.hrChanges.reversed)
              ListTile(
                leading: Icon(c.cancelled ? Icons.event_busy : Icons.edit_calendar,
                    color: c.cancelled ? theme.colorScheme.error : Colors.orange.shade800),
                title: Text(c.cancelled
                    ? l10n.leaveCancelledBy(users[c.byId]?.name ?? l10n.deletedUser)
                    : l10n.leaveChangedBy(users[c.byId]?.name ?? l10n.deletedUser)),
                subtitle: Text([
                  if (c.at != null) fmt.format(c.at!),
                  if (!c.cancelled) l10n.leaveWasBefore(_beforeText(c.before, lang, locale, l10n)),
                  if (c.note.isNotEmpty) '“${c.note}”',
                ].join('\n')),
              ),
          ],
          // Notes left by earlier approvers, right above the buttons of the
          // one deciding now (2026-11-21, user: HR sees the manager's note).
          if (canAct && r.steps.any((s) => s.comment.isNotEmpty))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                color: theme.colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.sticky_note_2_outlined, size: 18),
                        const SizedBox(width: 6),
                        Text(l10n.leaveEarlierNotes, style: theme.textTheme.titleSmall),
                      ]),
                      for (final s in r.steps)
                        if (s.comment.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: SelectableText(l10n.leaveNoteFrom(users[s.byId]?.name ?? '?', s.comment)),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          if (canAct)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                    onPressed: _busy ? null : () => _decide(me, approve: false),
                    icon: busyIcon(_busy, const Icon(Icons.close)),
                    label: Text(l10n.reject),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy || documentMissing ? null : () => _decide(me, approve: true),
                    icon: busyIcon(_busy, const Icon(Icons.check)),
                    label: Text(l10n.approve),
                  ),
                ),
              ]),
            ),
          if (canReject)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                onPressed: _busy ? null : () => _decide(me, approve: false),
                icon: busyIcon(_busy, const Icon(Icons.close)),
                label: Text(l10n.rejectRequest),
              ),
            ),
          if (canFix && r.absenceId != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.absenceLeaveChangeThere, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/absence/${r.absenceId}'),
                    icon: const Icon(Icons.open_in_new),
                    label: Text(l10n.openAbsence),
                  ),
                ],
              ),
            )
          else if (canFix && users[r.uid] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                FilledButton.tonalIcon(
                  onPressed: _busy
                      ? null
                      : () => showDialog<void>(
                            context: context,
                            builder: (_) => LeaveRecordDialog(me: me, person: users[r.uid]!, existing: r),
                          ),
                  icon: const Icon(Icons.edit_calendar),
                  label: Text(l10n.changeLeave),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                  onPressed: _busy ? null : () => _cancelApproved(me, r),
                  icon: busyIcon(_busy, const Icon(Icons.event_busy)),
                  label: Text(l10n.cancelApprovedLeave),
                ),
              ]),
            ),
          if (mine && r.status == LeaveStatus.pending)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _run(() => ref.read(leaveRepositoryProvider).cancel(r)),
                icon: const Icon(Icons.block),
                label: Text(l10n.cancelRequest),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Annual leave · Nov 3 – Nov 5 · 3 days" from an `hrChanges[].before`.
String _beforeText(Map<String, dynamic> b, String lang, String locale, AppLocalizations l10n) {
  final type = (lang == 'ar' ? b['typeAr'] as String? : null) ?? b['typeEn'] as String? ?? '';
  final f = DateFormat.MMMd(locale);
  final from = b['from'] as String?;
  final to = b['to'] as String?;
  final dates = from == null ? '' : (to == null || to == from ? f.format(DateTime.parse(from)) : '${f.format(DateTime.parse(from))} – ${f.format(DateTime.parse(to))}');
  final days = (b['days'] as num?)?.toDouble();
  return [
    type,
    dates,
    if (days != null) l10n.leaveDaysCount(formatLeaveDays(days)),
    if (b['halfDay'] == true) l10n.halfDay,
    if (b['workFromHome'] == true) l10n.workFromHome,
  ].where((x) => x.isNotEmpty).join(' · ');
}
