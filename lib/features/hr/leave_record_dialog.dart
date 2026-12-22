import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/app_user.dart';
import '../../l10n/app_localizations.dart';
import '../tracking/work_hours.dart';
import '../users/users_repository.dart' show usersProvider;
import 'hr_people.dart';
import 'leave_repository.dart';
import 'leave_rules.dart';

/// HR enters leave by date ([LeaveRepository.recordPastLeave]) or, with
/// [existing], corrects an approved leave ([LeaveRepository.changeApproved],
/// 2026-12-06: a reason is then required).
class LeaveRecordDialog extends ConsumerStatefulWidget {
  const LeaveRecordDialog({super.key, required this.me, required this.person, this.existing});

  final AppUser me;
  final AppUser person;
  final LeaveRequest? existing;

  @override
  ConsumerState<LeaveRecordDialog> createState() => _LeaveRecordDialogState();
}

class _LeaveRecordDialogState extends ConsumerState<LeaveRecordDialog> {
  String? _typeId;
  DateTimeRange? _dates;
  bool _halfDay = false;

  /// Worked from home (annual leave, 2026-11-21): uses fewer days.
  bool _wfh = false;
  final _days = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  /// The day count the dialog last filled in; HR may type another.
  double? _counted;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    if (r != null) {
      _typeId = r.typeId;
      if (r.from != null) _dates = DateTimeRange(start: DateTime.parse(r.from!), end: DateTime.parse(r.to ?? r.from!));
      _halfDay = r.halfDay;
      _wfh = r.workFromHome;
      _days.text = formatLeaveDays(r.days);
    }
  }

  @override
  void dispose() {
    _days.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toString();
    final editing = widget.existing != null;
    final types = (ref.watch(leaveTypesProvider).value ?? LeaveType.defaults).where((t) => t.isLeave).toList();
    final type = types.where((t) => t.id == _typeId).firstOrNull ?? types.first;
    final workDays = widget.person.scheduleOr(ref.watch(workHoursProvider).value ?? WorkHours.defaults).days;
    final holidays = ref.watch(holidaysProvider).value ?? const <String>{};
    final oneDay = _dates != null && _dates!.start == _dates!.end;
    final workDaysCount = _dates == null
        ? null
        : leaveDays(
            from: _dates!.start,
            to: _dates!.end,
            calendarDays: type.calendarDays,
            workDays: workDays,
            holidays: holidays,
            halfDay: _halfDay && oneDay,
          );
    // Editing keeps the ratio the request was sent with.
    final ratio = widget.existing?.wfhRatio ?? ref.watch(wfhRatioProvider).value ?? defaultWfhDaysPerLeaveDay;
    final wfh = _wfh && type.id == wfhLeaveTypeId;
    final counted = workDaysCount == null ? null : (wfh ? wfhLeaveDays(workDaysCount, ratio) : workDaysCount);
    // Refresh the days field when the count changes, unless HR typed their
    // own (editing: the stored days stay until something changes).
    if (counted != _counted) {
      final first = _counted == null && editing;
      if (!first && (_days.text.isEmpty || double.tryParse(_days.text) == _counted)) {
        _days.text = counted == null ? '' : formatLeaveDays(counted);
      }
      _counted = counted;
    }
    final crossesYear = _dates != null &&
        leaveYearOf(widget.person.joiningDate, _dates!.start) != leaveYearOf(widget.person.joiningDate, _dates!.end);
    final days = double.tryParse(_days.text.trim().replaceAll(',', '.'));
    final note = _note.text.trim();
    final f = DateFormat.yMMMEd(locale);
    final now = DateTime.now();
    final canSave = !_saving && _dates != null && !crossesYear && days != null && days >= 0 && (!editing || note.isNotEmpty);
    return AlertDialog(
      title: Text(editing ? l10n.changeLeave : l10n.addPastLeave),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(editing ? l10n.changeLeaveHelp : l10n.pastLeaveHelp, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: type.id,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.pastLeaveType),
                items: [for (final t in types) DropdownMenuItem(value: t.id, child: Text(t.name(lang)))],
                onChanged: (v) => setState(() => _typeId = v),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.date_range),
                label: Text(_dates == null
                    ? l10n.pastLeavePickDates
                    : oneDay
                        ? f.format(_dates!.start)
                        : '${f.format(_dates!.start)} – ${f.format(_dates!.end)}'),
                onPressed: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    initialDateRange: _dates,
                    firstDate: DateTime(now.year - 10),
                    // Also leave going on now or booked ahead without a request (2026-11-25, user).
                    lastDate: DateTime(now.year + 1, 12, 31),
                  );
                  if (picked != null) setState(() => _dates = picked);
                },
              ),
              if (crossesYear)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(l10n.pastLeaveOneYear, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
              if (oneDay)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.halfDay),
                  value: _halfDay,
                  onChanged: (v) => setState(() => _halfDay = v),
                ),
              // Managers only (mayWorkFromHome); a saved WFH leave stays editable.
              if (type.id == wfhLeaveTypeId &&
                  (widget.existing?.workFromHome == true || mayWorkFromHome(widget.person, ref.watch(usersProvider).value ?? const [])))
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.workFromHome),
                  subtitle: Text(l10n.wfhCounts(formatLeaveDays(ratio))),
                  value: _wfh,
                  onChanged: (v) => setState(() => _wfh = v),
                ),
              TextField(
                controller: _days,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.pastLeaveDaysUsed, helperText: l10n.pastLeaveDaysHint, helperMaxLines: 2),
                onChanged: (_) => setState(() {}),
              ),
              TextField(
                controller: _note,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(labelText: editing ? l10n.changeLeaveReason : l10n.adjustNote),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: !canSave
              ? null
              : () async {
                  setState(() => _saving = true);
                  final messenger = ScaffoldMessenger.of(context);
                  final repo = ref.read(leaveRepositoryProvider);
                  final from = leaveDayKey(_dates!.start);
                  final to = leaveDayKey(_dates!.end);
                  final home = wfh && workDaysCount != null ? (workDays: workDaysCount, ratio: ratio) : null;
                  try {
                    if (editing) {
                      await repo.changeApproved(
                        me: widget.me,
                        person: widget.person,
                        r: widget.existing!,
                        type: type,
                        from: from,
                        to: to,
                        halfDay: _halfDay && oneDay,
                        days: days,
                        workFromHome: home,
                        note: note,
                      );
                    } else {
                      await repo.recordPastLeave(
                        me: widget.me,
                        person: widget.person,
                        type: type,
                        from: from,
                        to: to,
                        halfDay: _halfDay && oneDay,
                        days: days,
                        workFromHome: home,
                        note: note,
                      );
                    }
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    messenger.showSnackBar(SnackBar(content: Text(l10n.errorWithMessage('$e'))));
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
