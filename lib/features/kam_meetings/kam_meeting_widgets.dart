import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../users/users_repository.dart';
import 'kam_meeting.dart';
import 'kam_meetings_repository.dart';

/// Active KAMs (main or extra role), by name.
List<AppUser> activeKams(List<AppUser> users) =>
    [for (final u in users) if (u.active && u.hasRole(UserRole.kam)) u]..sort((a, b) => a.name.compareTo(b.name));

String meetingWhen(BuildContext context, DateTime? at) {
  if (at == null) return '';
  final locale = Localizations.localeOf(context).toString();
  return '${DateFormat.yMMMEd(locale).format(at)} · ${DateFormat.jm(locale).format(at)}';
}

/// The KAM's "Mark as done" dialog: the comment is required.
Future<void> showMarkDoneDialog(BuildContext context, WidgetRef ref, KamTask task) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final controller = TextEditingController();
  var tried = false;
  final comment = await showDialog<String>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (dialog, setState) => AlertDialog(
        title: Text(l10n.kamTaskMarkDone),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.text, style: Theme.of(dialog).textTheme.titleSmall),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: '${l10n.kamTaskComment} *',
                  helperText: l10n.kamTaskCommentHelp,
                  errorText: tried && !validDoneComment(controller.text) ? l10n.kamTaskCommentRequired : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              if (!validDoneComment(controller.text)) return setState(() => tried = true);
              Navigator.pop(dialog, controller.text);
            },
            child: Text(l10n.kamTaskMarkDone),
          ),
        ],
      ),
    ),
  );
  if (comment == null) return;
  final meeting = ref.read(kamMeetingProvider(task.meetingId));
  final users = ref.read(usersProvider).value ?? const <AppUser>[];
  final notify = kamMeetingWatchers(meeting, users);
  try {
    await markKamTaskDone(task, comment, notifyIds: notify);
    messenger.showSnackBar(SnackBar(content: Text(l10n.kamTaskDoneSaved)));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.errorWithMessage('$e'))));
  }
}

/// Opens a done task again (KAM or SM / GM); the KAM's reopen tells whoever
/// set the meeting.
Future<void> reopenTask(BuildContext context, WidgetRef ref, KamTask task) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final users = ref.read(usersProvider).value ?? const <AppUser>[];
  try {
    await reopenKamTask(task, notifyIds: kamMeetingWatchers(ref.read(kamMeetingProvider(task.meetingId)), users));
    messenger.showSnackBar(SnackBar(content: Text(l10n.kamTaskReopenedSaved)));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.errorWithMessage('$e'))));
  }
}

/// The KAM adds a task for themselves — to one of their meetings or to none
/// (default when [meeting] isn't given) — or, with [existing], changes the
/// text / due day of a task (the KAM: ones they added; SM / GM: any). No
/// approval needed.
Future<void> showAddKamTaskDialog(BuildContext context, WidgetRef ref, {KamMeeting? meeting, KamTask? existing}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final me = ref.read(currentUserProvider).value;
  if (me == null) return;
  final now = DateTime.now();
  final mine = sortKamMeetings(
    (ref.read(kamMeetingsProvider).value ?? const <KamMeeting>[]).where((m) => m.kamId == me.id),
    now,
  );
  // '' = no meeting.
  var pickedId = meeting?.id ?? '';
  final controller = TextEditingController(text: existing?.text ?? '');
  DateTime? due = existing?.due;
  var tried = false;
  final locale = Localizations.localeOf(context).toString();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (dialog, setState) => AlertDialog(
        title: Text(existing == null ? l10n.kamTaskNew : l10n.kamTaskEdit),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (existing == null && meeting == null && mine.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: pickedId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.kamTaskMeetingLabel, border: const OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: '', child: Text(l10n.kamTaskNoMeeting)),
                    for (final m in mine)
                      DropdownMenuItem(value: m.id, child: Text(meetingWhen(dialog, m.at), overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (id) => setState(() => pickedId = id ?? ''),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: controller,
                autofocus: true,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: '${l10n.kamTaskTextLabel} *',
                  errorText: tried && controller.text.trim().isEmpty ? l10n.required : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Text(due == null ? l10n.kamTaskAddDue : l10n.kamTaskDue(DateFormat.yMMMd(locale).format(due!))),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: dialog,
                          initialDate: due ?? now,
                          firstDate: DateTime(now.year - 1),
                          lastDate: DateTime(now.year + 2),
                        );
                        if (d != null) setState(() => due = d);
                      },
                    ),
                  ),
                  if (due != null)
                    IconButton(
                      tooltip: l10n.kamTaskNoDue,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => due = null),
                    ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return setState(() => tried = true);
              Navigator.pop(dialog, true);
            },
            child: Text(existing == null ? l10n.kamAddTask : l10n.save),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return;
  try {
    if (existing != null) {
      await updateKamTask(existing, text: controller.text, due: due);
      messenger.showSnackBar(SnackBar(content: Text(l10n.kamTaskSaved)));
      return;
    }
    final picked = meeting ?? mine.where((m) => m.id == pickedId).firstOrNull;
    final users = ref.read(usersProvider).value ?? const <AppUser>[];
    await addKamTaskByKam(
      kamId: me.id,
      meeting: picked,
      text: controller.text,
      due: due,
      notifyIds: picked == null ? const [] : kamMeetingWatchers(picked, users),
    );
    messenger.showSnackBar(SnackBar(content: Text(l10n.kamTaskAddedSaved)));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.errorWithMessage('$e'))));
  }
}

/// Tapping a task: the whole task (text, status, due, who added it, the
/// KAM's comment, its meeting) with what the person may do — mark done,
/// open again, delete, open the meeting ([meetingLink]).
Future<void> showKamTaskSheet(BuildContext context, KamTask task, {bool meetingLink = true}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _KamTaskSheet(taskId: task.id, initial: task, meetingLink: meetingLink),
    );

class _KamTaskSheet extends ConsumerWidget {
  const _KamTaskSheet({required this.taskId, required this.initial, required this.meetingLink});

  final String taskId;
  final KamTask initial;
  final bool meetingLink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final me = ref.watch(currentUserProvider).value;
    final users = ref.watch(usersProvider).value ?? const <AppUser>[];
    final tasks = ref.watch(kamTasksProvider).value;
    final task = tasks == null ? initial : tasks.where((t) => t.id == taskId).firstOrNull;
    if (task == null) {
      return Padding(padding: const EdgeInsets.all(24), child: Text(l10n.kamNoTasks));
    }
    final meeting = ref.watch(kamMeetingProvider(task.meetingId));
    String nameOf(String uid) => users.where((u) => u.id == uid).firstOrNull?.name ?? '';
    final overdue = task.overdue(DateTime.now());
    final isKam = me?.id == task.kamId;

    Future<void> delete() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l10n.kamTaskDeleteConfirm),
          content: Text(task.text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l10n.delete)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      Navigator.pop(context);
      await deleteKamTask(task);
    }

    Widget line(IconData icon, String text, {Color? color}) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: color ?? theme.colorScheme.outline),
              const SizedBox(width: 8),
              Expanded(child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: color))),
            ],
          ),
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Chip(
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(task.done ? Icons.check_circle : Icons.radio_button_unchecked,
                          size: 18, color: task.done ? Colors.green.shade600 : null),
                      label: Text(task.done ? l10n.kamTaskStatusDone : l10n.kamTaskStatusOpen),
                      backgroundColor: task.done ? Colors.green.withValues(alpha: 0.12) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SelectableText(task.text, style: theme.textTheme.titleMedium),
                if (task.kamId.isNotEmpty && !isKam) line(Icons.person_outline, nameOf(task.kamId)),
                if (task.due != null)
                  line(
                    Icons.event_outlined,
                    overdue
                        ? l10n.kamTaskOverdue(DateFormat.yMMMd(locale).format(task.due!))
                        : l10n.kamTaskDue(DateFormat.yMMMd(locale).format(task.due!)),
                    color: overdue ? theme.colorScheme.error : null,
                  ),
                if (task.done && task.doneAt != null)
                  line(Icons.task_alt, l10n.kamTaskDoneOn(DateFormat.yMMMd(locale).format(task.doneAt!))),
                if (task.createdBy.isNotEmpty && nameOf(task.createdBy).isNotEmpty)
                  line(Icons.edit_note, l10n.kamTaskAddedBy(nameOf(task.createdBy))),
                if (meeting != null)
                  line(Icons.handshake_outlined, '${l10n.kamTaskMeetingLabel}: ${meetingWhen(context, meeting.at)}')
                else if (task.meetingId.isEmpty)
                  line(Icons.handshake_outlined, l10n.kamTaskNoMeeting),
                if (task.comment.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText('${l10n.kamTaskComment}: ${task.comment}', style: theme.textTheme.bodyMedium),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (isKam && !task.done)
                      FilledButton.icon(
                        icon: const Icon(Icons.check),
                        label: Text(l10n.kamTaskMarkDone),
                        onPressed: () => showMarkDoneDialog(context, ref, task),
                      ),
                    if (mayReopenKamTask(me, task))
                      OutlinedButton.icon(
                        icon: const Icon(Icons.undo),
                        label: Text(l10n.kamTaskReopen),
                        onPressed: () => reopenTask(context, ref, task),
                      ),
                    if (mayEditKamTask(me, task))
                      OutlinedButton.icon(
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.edit),
                        onPressed: () => showAddKamTaskDialog(context, ref, existing: task),
                      ),
                    if (meetingLink && task.meetingId.isNotEmpty)
                      OutlinedButton.icon(
                        icon: const Icon(Icons.open_in_new),
                        label: Text(l10n.kamTaskOpenMeeting),
                        onPressed: () {
                          Navigator.pop(context);
                          context.push('/kam-meetings/${task.meetingId}');
                        },
                      ),
                    if (mayDeleteKamTask(me, task))
                      TextButton.icon(
                        icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                        label: Text(l10n.delete, style: TextStyle(color: theme.colorScheme.error)),
                        onPressed: delete,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One task: done tick, text, due day (red when overdue), the KAM's done
/// comment; KAM: "Mark as done" / open again; SM / GM: open again. Tap =
/// the task sheet.
class KamTaskTile extends ConsumerWidget {
  const KamTaskTile({super.key, required this.task, this.showKam = false, this.openMeeting = false});

  final KamTask task;
  final bool showKam;

  /// The task sheet offers "Open meeting" (not on the meeting page).
  final bool openMeeting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final me = ref.watch(currentUserProvider).value;
    final users = ref.watch(usersProvider).value ?? const <AppUser>[];
    final kamName = users.where((u) => u.id == task.kamId).firstOrNull?.name ?? '';
    final now = DateTime.now();
    final overdue = task.overdue(now);
    final isKam = me?.id == task.kamId;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showKamTaskSheet(context, task, meetingLink: openMeeting),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                task.done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: task.done ? Colors.green.shade600 : (overdue ? theme.colorScheme.error : theme.colorScheme.outline),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        decoration: task.done ? TextDecoration.lineThrough : null,
                        color: task.done ? theme.colorScheme.outline : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (showKam && kamName.isNotEmpty) kamName,
                        if (task.due != null)
                          overdue
                              ? l10n.kamTaskOverdue(DateFormat.MMMd(locale).format(task.due!))
                              : l10n.kamTaskDue(DateFormat.MMMd(locale).format(task.due!)),
                        if (task.done && task.doneAt != null) l10n.kamTaskDoneOn(DateFormat.yMMMd(locale).format(task.doneAt!)),
                        if (task.addedByKam) l10n.kamTaskAddedByKam,
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(color: overdue ? theme.colorScheme.error : null),
                    ),
                    if (task.comment.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${l10n.kamTaskComment}: ${task.comment}', style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ],
                ),
              ),
              if (isKam && !task.done)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: FilledButton.tonal(
                    onPressed: () => showMarkDoneDialog(context, ref, task),
                    child: Text(l10n.kamTaskMarkDone),
                  ),
                )
              else if (mayReopenKamTask(me, task))
                IconButton(
                  tooltip: l10n.kamTaskReopen,
                  icon: const Icon(Icons.undo),
                  onPressed: () => reopenTask(context, ref, task),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A meeting in a list: when, the KAM, tasks done / all, the conclusion's
/// first lines.
class KamMeetingCard extends ConsumerWidget {
  const KamMeetingCard({super.key, required this.meeting, this.showKam = true});

  final KamMeeting meeting;
  final bool showKam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final users = ref.watch(usersProvider).value ?? const <AppUser>[];
    final tasks = ref.watch(meetingTasksProvider(meeting.id));
    final done = tasks.where((t) => t.done).length;
    final upcoming = meeting.isUpcoming(DateTime.now());
    final kamName = users.where((u) => u.id == meeting.kamId).firstOrNull?.name ?? '';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/kam-meetings/${meeting.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(upcoming ? Icons.event : Icons.event_available,
                      size: 20, color: upcoming ? theme.colorScheme.primary : theme.colorScheme.outline),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      [if (showKam) kamName, meetingWhen(context, meeting.at)].where((s) => s.isNotEmpty).join(' · '),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  if (tasks.isNotEmpty)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(l10n.kamTasksDoneOf(done, tasks.length)),
                      backgroundColor: done == tasks.length ? Colors.green.withValues(alpha: 0.12) : null,
                    ),
                ],
              ),
              if (meeting.conclusion.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(meeting.conclusion, maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
              ] else if (upcoming)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(l10n.kamMeetingUpcoming, style: theme.textTheme.bodySmall),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Home (KAM, SM / GM): the KAM's open tasks and next meeting; SM / GM the
/// next meetings and open tasks across KAMs. Hidden with nothing to show.
class KamMeetingsCard extends ConsumerWidget {
  const KamMeetingsCard({super.key, required this.me});

  final AppUser me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!seesKamMeetings(me)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final manages = managesKamMeetings(me);
    final meetings = ref.watch(kamMeetingsProvider).value ?? const <KamMeeting>[];
    final tasks = ref.watch(kamTasksProvider).value ?? const <KamTask>[];
    final mine = manages ? tasks : tasks.where((t) => t.kamId == me.id);
    final open = sortKamTasks(mine.where((t) => !t.done), now);
    final upcoming = sortKamMeetings(
      (manages ? meetings : meetings.where((m) => m.kamId == me.id)).where((m) => m.isUpcoming(now)),
      now,
    );
    if (open.isEmpty && upcoming.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.handshake_outlined),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.kamMeetings, style: theme.textTheme.titleMedium)),
                TextButton(onPressed: () => context.push('/kam-meetings'), child: Text(l10n.viewAll)),
              ],
            ),
            for (final m in upcoming.take(manages ? 3 : 1)) KamMeetingCard(meeting: m, showKam: manages),
            if (open.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 2),
                child: Text(l10n.kamOpenTasks(open.length), style: theme.textTheme.labelLarge),
              ),
              for (final t in open.take(3)) KamTaskTile(task: t, showKam: manages, openMeeting: true),
            ],
          ],
        ),
      ),
    );
  }
}
