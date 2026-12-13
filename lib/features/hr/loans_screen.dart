import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../../core/search_text.dart';
import '../../core/text_input_dialog.dart';
import '../../l10n/app_localizations.dart';
import '../users/users_repository.dart';
import 'hr_actions.dart' show formatAmount;
import 'loans.dart';
import 'loans_repository.dart';
import 'payroll.dart';
import 'payroll_repository.dart';

// HR area: salary advances, loans and other payments repaid from the salary
// (user request 2026-12-08). Recorded by payroll editors with a repayment
// schedule, approved by a GM before anything is deducted.

String loanKindLabel(AppLocalizations l10n, LoanKind k) => switch (k) {
      LoanKind.advance => l10n.loanKindAdvance,
      LoanKind.loan => l10n.loanKindLoan,
      LoanKind.other => l10n.loanKindOther,
    };

IconData loanKindIcon(LoanKind k) => switch (k) {
      LoanKind.advance => Icons.payments_outlined,
      LoanKind.loan => Icons.account_balance_outlined,
      LoanKind.other => Icons.request_quote_outlined,
    };

String _thisMonth() => DateFormat('yyyy-MM').format(DateTime.now());

String monthLabel(String locale, String month) {
  final d = DateTime.tryParse('$month-01');
  return d == null ? month : DateFormat.yMMMM(locale).format(d);
}

String _shortMonth(String locale, String month) {
  final d = DateTime.tryParse('$month-01');
  return d == null ? month : DateFormat.yMMM(locale).format(d);
}

/// The status line: waiting / being repaid / paid off / rejected / cancelled.
({String text, Color color}) loanState(BuildContext context, Loan l) {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final month = _thisMonth();
  return switch (l.status) {
    LoanStatus.pending => (text: l10n.loanStatusPending, color: Colors.orange.shade800),
    LoanStatus.rejected => (text: l10n.loanStatusRejected, color: theme.colorScheme.error),
    LoanStatus.cancelled => (text: l10n.loanStatusCancelled, color: theme.disabledColor),
    LoanStatus.approved when l.paidOffBy(month) => (text: l10n.loanPaidOff, color: Colors.green.shade700),
    LoanStatus.approved => (
        text: l10n.loanRemaining(formatAmount(l.remainingFrom(month))),
        color: theme.colorScheme.primary,
      ),
  };
}

class LoanTile extends ConsumerWidget {
  const LoanTile({super.key, required this.loan, this.showName = true});

  final Loan loan;
  final bool showName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final l = loan;
    final name = showName
        ? (ref.watch(usersProvider).value ?? const <AppUser>[]).where((u) => u.id == l.uid).firstOrNull?.name ??
            l10n.deletedUser
        : null;
    final state = loanState(context, l);
    final faded = l.status == LoanStatus.cancelled || l.status == LoanStatus.rejected;
    return ListTile(
      leading: Icon(loanKindIcon(l.kind), color: faded ? Theme.of(context).disabledColor : state.color),
      title: Text(
        [?name, loanKindLabel(l10n, l.kind), l10n.amountSar(formatAmount(l.amount))].join(' · '),
        style: l.status == LoanStatus.cancelled ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
      ),
      subtitle: Text([
        if (l.title.isNotEmpty) l.title,
        if (l.installments.isNotEmpty)
          l10n.loanPaymentsRange(l.installments.length, _shortMonth(locale, l.firstMonth), _shortMonth(locale, l.lastMonth)),
        state.text,
      ].join(' · ')),
      trailing: l.status == LoanStatus.pending
          ? Icon(Icons.hourglass_top, color: Colors.orange.shade800, semanticLabel: l10n.loanStatusPending)
          : null,
      onTap: () => context.push('/hr/loan/${l.id}'),
    );
  }
}

/// HR area tab label with the number waiting for a GM.
class LoansTabLabel extends ConsumerWidget {
  const LoansTabLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting =
        (ref.watch(allLoansProvider).value ?? const <Loan>[]).where((l) => l.status == LoanStatus.pending).length;
    return Badge(
      isLabelVisible: waiting > 0,
      label: Text('$waiting'),
      offset: const Offset(14, -6),
      child: Text(AppLocalizations.of(context).loansTab),
    );
  }
}

enum _LoanFilter { pending, active, paidOff, closed, all }

/// HR area tab: every advance / loan.
class LoansTab extends ConsumerStatefulWidget {
  const LoansTab({super.key});

  @override
  ConsumerState<LoansTab> createState() => _LoansTabState();
}

class _LoansTabState extends ConsumerState<LoansTab> {
  _LoanFilter? _filter;
  String _search = '';

  bool _matches(Loan l, _LoanFilter f, String month) => switch (f) {
        _LoanFilter.pending => l.status == LoanStatus.pending,
        _LoanFilter.active => l.status == LoanStatus.approved && !l.paidOffBy(month),
        _LoanFilter.paidOff => l.paidOffBy(month),
        _LoanFilter.closed => l.status == LoanStatus.rejected || l.status == LoanStatus.cancelled,
        _LoanFilter.all => true,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final me = ref.watch(currentUserProvider).value;
    final users = {for (final u in ref.watch(usersProvider).value ?? const <AppUser>[]) u.id: u};
    final all = ref.watch(allLoansProvider);
    final loans = all.value ?? const <Loan>[];
    final month = _thisMonth();
    // Opens on what waits for a GM when there is any, else on the ones being repaid.
    final filter = _filter ??
        (loans.any((l) => l.status == LoanStatus.pending) ? _LoanFilter.pending : _LoanFilter.active);
    final counts = {for (final f in _LoanFilter.values) f: loans.where((l) => _matches(l, f, month)).length};
    final list = [
      for (final l in loans)
        if (_matches(l, filter, month) &&
            (_search.isEmpty || searchHas(users[l.uid]?.name ?? '', _search) || searchHas(l.title, _search)))
          l,
    ];
    final dueThisMonth = loans.fold(0.0, (a, l) => a + l.dueIn(month));
    final outstanding = loans.fold(0.0, (a, l) => a + l.remainingFrom(month));
    final labels = {
      _LoanFilter.pending: l10n.loanStatusPending,
      _LoanFilter.active: l10n.loanFilterActive,
      _LoanFilter.paidOff: l10n.loanPaidOff,
      _LoanFilter.closed: l10n.loanFilterClosed,
      _LoanFilter.all: l10n.all,
    };
    // Anyone who may record one for at least one person (payroll editors).
    final canAdd = canSeePayroll(me);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.searchEmployeeOrTitle,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _search = v.trim()),
              ),
            ),
            if (canAdd) ...[
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => context.push('/hr/loan/new'),
                icon: const Icon(Icons.add),
                label: Text(l10n.add),
              ),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            [
              l10n.loanDueInMonth(monthLabel(locale, month), formatAmount(dueThisMonth)),
              l10n.loanOutstanding(formatAmount(outstanding)),
            ].join(' · '),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            for (final f in _LoanFilter.values)
              ChoiceChip(
                label: Text(f == _LoanFilter.all ? labels[f]! : '${labels[f]!} (${counts[f]})'),
                selected: filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
          ]),
        ),
        const SizedBox(height: 4),
        if (all.isLoading && !all.hasValue)
          const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
        if (all.hasValue && list.isEmpty) ListTile(title: Text(l10n.noLoans)),
        for (final l in list) LoanTile(loan: l),
      ],
    );
  }
}

/// Employee page section (payroll viewers): the person's advances / loans.
class PersonLoansSection extends ConsumerWidget {
  const PersonLoansSection({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).value;
    if (!canSeePayroll(me)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = [for (final l in ref.watch(allLoansProvider).value ?? const <Loan>[]) if (l.uid == uid) l];
    final remaining = list.fold(0.0, (a, l) => a + l.remainingFrom(_thisMonth()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
          child: Row(children: [
            Expanded(child: Text(l10n.loansTab, style: theme.textTheme.titleMedium)),
            if (canEditLoan(me, uid))
              TextButton.icon(
                onPressed: () => context.push('/hr/loan/new?uid=$uid'),
                icon: const Icon(Icons.add),
                label: Text(l10n.add),
              ),
          ]),
        ),
        if (remaining > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.loanOutstanding(formatAmount(remaining))),
          ),
        if (list.isEmpty) ListTile(title: Text(l10n.noLoans)),
        for (final l in list) LoanTile(loan: l, showName: false),
      ],
    );
  }
}

/// Home card for GMs: advances / loans waiting for their approval.
class LoanApprovalsCard extends ConsumerWidget {
  const LoanApprovalsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(loansAwaitingMeProvider);
    if (waiting.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(l10n.loansWaitingForYou(waiting.length), style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final l in waiting.take(5)) LoanTile(loan: l),
            if (waiting.length > 5)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(onPressed: () => context.push('/hr'), child: Text(l10n.viewAll)),
              ),
          ],
        ),
      ),
    );
  }
}

/// One advance / loan: details, schedule, GM decision, history.
class LoanScreen extends ConsumerWidget {
  const LoanScreen({super.key, required this.id});

  final String id;

  Future<void> _decide(BuildContext context, WidgetRef ref, Loan l, AppUser me, bool approve) async {
    final l10n = AppLocalizations.of(context);
    final comment = await showTextInputDialog(
      context,
      title: approve ? l10n.loanApproveTitle : l10n.loanRejectTitle,
      label: l10n.commentOptional,
      confirmLabel: approve ? l10n.approve : l10n.reject,
    );
    if (comment == null) return;
    final updatedBy = l.log.where((e) => e.action == 'created' || e.action == 'changed').lastOrNull?.byId ?? l.createdBy;
    await ref
        .read(loansRepositoryProvider)
        .decide(l, approve: approve, comment: comment.trim(), byId: me.id, updatedBy: updatedBy);
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, Loan l, AppUser me) async {
    final l10n = AppLocalizations.of(context);
    final note = await showTextInputDialog(
      context,
      title: l10n.loanCancelTitle,
      hint: l10n.loanCancelBody,
      label: l10n.reasonOptional,
      confirmLabel: l10n.loanCancel,
    );
    if (note == null) return;
    await ref.read(loansRepositoryProvider).cancel(l.id, note.trim(), me.id);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.loanDeleteTitle),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(d).colorScheme.error),
            onPressed: () => Navigator.pop(d, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await ref.read(loansRepositoryProvider).delete(id);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final me = ref.watch(currentUserProvider).value;
    if (!canSeePayroll(me)) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.noAccess)));
    final users = {for (final u in ref.watch(usersProvider).value ?? const <AppUser>[]) u.id: u};
    final async = ref.watch(loanProvider(id));
    final l = async.value;
    if (l == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: async.isLoading ? const CircularProgressIndicator() : Text(l10n.notFound)),
      );
    }
    final canEdit = canEditLoan(me, l.uid) && l.status != LoanStatus.cancelled;
    final canDelete = canEditLoan(me, l.uid) && l.status != LoanStatus.approved;
    final month = _thisMonth();
    final state = loanState(context, l);
    final fmt = DateFormat.yMMMd(locale).add_jm();
    String name(String uid) => users[uid]?.name ?? l10n.deletedUser;
    Widget row(String label, String value) => ListTile(
          dense: true,
          title: Text(label, style: theme.textTheme.labelMedium),
          subtitle: Text(value, style: theme.textTheme.bodyLarge),
        );
    final given = DateTime.tryParse(l.date);
    return Scaffold(
      appBar: AppBar(
        title: Text(loanKindLabel(l10n, l.kind)),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.edit,
              onPressed: () => context.push('/hr/loan/$id/edit'),
            ),
          if (canDelete)
            IconButton(icon: const Icon(Icons.delete_outline), tooltip: l10n.delete, onPressed: () => _delete(context, ref)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ListTile(
            leading: Icon(loanKindIcon(l.kind), color: state.color, size: 32),
            title: Text(l10n.amountSar(formatAmount(l.amount)), style: theme.textTheme.titleLarge),
            subtitle: Text(name(l.uid)),
            onTap: () => context.push('/hr/employee/${l.uid}'),
          ),
          Card(
            color: state.color.withValues(alpha: 0.12),
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(
                switch (l.status) {
                  LoanStatus.pending => Icons.hourglass_top,
                  LoanStatus.approved => Icons.verified_outlined,
                  LoanStatus.rejected => Icons.cancel_outlined,
                  LoanStatus.cancelled => Icons.block,
                },
                color: state.color,
              ),
              title: Text(state.text),
              subtitle: Text([
                if (l.decision != null && l.status != LoanStatus.pending)
                  [name(l.decision!.byId), if (l.decision!.at != null) fmt.format(l.decision!.at!)].join(' · '),
                if (l.decision?.comment.isNotEmpty == true && l.status != LoanStatus.pending) '“${l.decision!.comment}”',
                if (l.status == LoanStatus.pending) l10n.loanNothingDeducted,
                if (l.status == LoanStatus.cancelled && l.cancelNote.isNotEmpty) l.cancelNote,
              ].join('\n')),
            ),
          ),
          if (canApproveLoan(me, l))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _decide(context, ref, l, me!, true),
                    icon: const Icon(Icons.check),
                    label: Text(l10n.approve),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                    onPressed: () => _decide(context, ref, l, me!, false),
                    icon: const Icon(Icons.close),
                    label: Text(l10n.reject),
                  ),
                ),
              ]),
            )
          else if (l.status == LoanStatus.pending && me!.hasRole(UserRole.gm) && l.uid == me.id)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(l10n.loanNotOwnApproval, style: theme.textTheme.bodySmall),
            ),
          if (l.title.isNotEmpty) row(l10n.loanReason, l.title),
          if (given != null) row(l10n.loanDateGiven, DateFormat.yMMMMd(locale).format(given)),
          if (l.status == LoanStatus.approved)
            row(
              l10n.loanProgress,
              [
                l10n.loanRepaid(formatAmount(l.repaidBefore(month))),
                l10n.loanRemaining(formatAmount(l.remainingFrom(month))),
              ].join(' · '),
            ),
          if (l.notes.isNotEmpty) row(l10n.notes, l.notes),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(l10n.loanSchedule, style: theme.textTheme.titleMedium),
          ),
          for (final i in l.schedule)
            ListTile(
              dense: true,
              leading: Icon(
                l.status != LoanStatus.approved
                    ? Icons.radio_button_unchecked
                    : i.month.compareTo(month) < 0
                        ? Icons.check_circle
                        : i.month == month
                            ? Icons.today
                            : Icons.schedule,
                color: l.status == LoanStatus.approved && i.month.compareTo(month) < 0 ? Colors.green.shade700 : null,
              ),
              title: Text(monthLabel(locale, i.month)),
              subtitle: l.status == LoanStatus.approved
                  ? Text(i.month.compareTo(month) < 0
                      ? l10n.loanDeducted
                      : i.month == month
                          ? l10n.loanThisMonth
                          : l10n.loanUpcoming)
                  : null,
              trailing: Text(l10n.amountSar(formatAmount(i.amount)), style: theme.textTheme.bodyLarge),
            ),
          if (!l.balanced)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.loanScheduleTotal(formatAmount(l.scheduled), formatAmount(l.amount)),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (canEdit && l.status != LoanStatus.rejected)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: () => _cancel(context, ref, l, me!),
                  icon: const Icon(Icons.block),
                  label: Text(l10n.loanCancel),
                ),
              ),
            ),
          if (l.log.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(l10n.loanHistory, style: theme.textTheme.titleMedium),
            ),
            for (final e in l.log.reversed)
              ListTile(
                dense: true,
                title: Text(switch (e.action) {
                  'created' => l10n.loanLogCreated(name(e.byId)),
                  'changed' => l10n.loanLogChanged(name(e.byId)),
                  'approved' => l10n.loanLogApproved(name(e.byId)),
                  'rejected' => l10n.loanLogRejected(name(e.byId)),
                  'cancelled' => l10n.loanLogCancelled(name(e.byId)),
                  _ => e.action,
                }),
                subtitle: Text([
                  if (e.at != null) fmt.format(e.at!),
                  if (e.amount != null) l10n.amountSar(formatAmount(e.amount!)),
                  if (e.note.isNotEmpty) '“${e.note}”',
                ].join(' · ')),
              ),
          ],
        ],
      ),
    );
  }
}

class _Row {
  _Row(this.month, double amount) : amount = TextEditingController(text: amount == 0 ? '' : formatAmount(amount));

  String month;
  final TextEditingController amount;
}

/// New / edit form. [uid] preselects the employee for a new one.
class LoanForm extends ConsumerStatefulWidget {
  const LoanForm({super.key, this.id, this.uid});

  final String? id;
  final String? uid;

  @override
  ConsumerState<LoanForm> createState() => _LoanFormState();
}

class _LoanFormState extends ConsumerState<LoanForm> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _amount = TextEditingController();
  final _count = TextEditingController(text: '1');
  String? _uid;
  LoanKind _kind = LoanKind.advance;
  DateTime _date = DateTime.now();
  late String _start;
  final _rows = <_Row>[];

  /// The schedule was changed by hand: amount / start / count no longer redo it.
  bool _custom = false;
  bool _loaded = false;
  bool _busy = false;
  bool _wasApproved = false;

  @override
  void initState() {
    super.initState();
    _uid = widget.uid;
    // First deduction: next month's payroll by default.
    final now = DateTime.now();
    _start = DateFormat('yyyy-MM').format(DateTime(now.year, now.month + 1));
  }

  @override
  void dispose() {
    for (final c in [_title, _notes, _amount, _count, for (final r in _rows) r.amount]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(Loan l) {
    _loaded = true;
    _uid = l.uid;
    _kind = l.kind;
    _title.text = l.title;
    _notes.text = l.notes;
    _amount.text = formatAmount(l.amount);
    _date = DateTime.tryParse(l.date) ?? DateTime.now();
    _wasApproved = l.status == LoanStatus.approved;
    final s = l.schedule;
    if (s.isNotEmpty) _start = s.first.month;
    _count.text = '${s.length}';
    _rows.addAll([for (final i in s) _Row(i.month, i.amount)]);
    // Kept as it is unless "Split equally" is pressed.
    _custom = true;
  }

  double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '').replaceAll('٫', '.'));

  void _split() {
    final amount = _num(_amount.text) ?? 0;
    final count = int.tryParse(_count.text.trim()) ?? 0;
    for (final r in _rows) {
      r.amount.dispose();
    }
    _rows
      ..clear()
      ..addAll([for (final i in equalSchedule(amount, _start, count.clamp(0, 120))) _Row(i.month, i.amount)]);
    _custom = false;
  }

  /// Amount / first month / number of payments changed.
  void _inputsChanged() {
    if (!_custom) setState(_split);
  }

  Loan _current() => Loan(
        id: widget.id ?? '',
        uid: _uid ?? '',
        kind: _kind,
        title: _title.text.trim(),
        amount: _num(_amount.text) ?? 0,
        date: DateFormat('yyyy-MM-dd').format(_date),
        installments: [for (final r in _rows) Installment(month: r.month, amount: _num(r.amount.text) ?? 0)],
        notes: _notes.text.trim(),
      );

  String _problemText(AppLocalizations l10n, LoanProblem p) => switch (p) {
        LoanProblem.noEmployee => l10n.chooseEmployee,
        LoanProblem.noAmount => l10n.loanProblemNoAmount,
        LoanProblem.noInstallments => l10n.loanProblemNoInstallments,
        LoanProblem.zeroInstallment => l10n.loanProblemZero,
        LoanProblem.sameMonthTwice => l10n.loanProblemSameMonth,
        LoanProblem.totalMismatch => l10n.loanProblemTotal,
      };

  Future<void> _save(AppUser me) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final loan = _current();
    final problems = loanProblems(loan);
    if (problems.isNotEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(_problemText(l10n, problems.first))));
      return;
    }
    setState(() => _busy = true);
    try {
      final users = ref.read(usersProvider).value ?? const <AppUser>[];
      final id = await ref.read(loansRepositoryProvider).save(loan, me.id, users);
      if (!mounted) return;
      if (widget.id == null) {
        context.pushReplacement('/hr/loan/$id');
      } else {
        context.pop();
      }
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final me = ref.watch(currentUserProvider).value;
    if (!canSeePayroll(me)) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.noAccess)));
    if (widget.id != null && !_loaded) {
      final l = ref.watch(loanProvider(widget.id!)).value;
      if (l == null) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
      _load(l);
    }
    final people = [
      for (final u in ref.watch(usersProvider).value ?? const <AppUser>[])
        if ((u.active || u.id == _uid) && canEditLoan(me, u.id)) u,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final salary = _uid == null ? null : ref.watch(salariesProvider).value?[_uid];
    final month = _thisMonth();
    final otherOpen = _uid == null
        ? 0.0
        : (ref.watch(allLoansProvider).value ?? const <Loan>[])
            .where((l) => l.uid == _uid && l.id != widget.id)
            .fold(0.0, (a, l) => a + l.remainingFrom(month));
    final now = DateTime.now();
    final months = [for (var i = -3; i <= 36; i++) DateFormat('yyyy-MM').format(DateTime(now.year, now.month + i))];
    for (final m in [_start, for (final r in _rows) r.month]) {
      if (!months.contains(m)) months.add(m);
    }
    months.sort();
    final current = _current();
    final diff = current.amount - current.scheduled;

    return Scaffold(
      appBar: AppBar(title: Text(widget.id == null ? l10n.newLoan : l10n.editLoan)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownMenu<String>(
            initialSelection: _uid,
            expandedInsets: EdgeInsets.zero,
            enableFilter: true,
            requestFocusOnTap: true,
            label: Text(l10n.employee),
            enabled: widget.id == null,
            dropdownMenuEntries: [for (final u in people) DropdownMenuEntry(value: u.id, label: u.name)],
            onSelected: (v) => setState(() => _uid = v),
          ),
          if (salary != null && salary.isSet || otherOpen > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                [
                  if (salary != null && salary.isSet) l10n.loanMonthlySalary(formatAmount(salary.monthly)),
                  if (otherOpen > 0) l10n.loanOtherOpen(formatAmount(otherOpen)),
                ].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 16),
          SegmentedButton<LoanKind>(
            segments: [
              for (final k in LoanKind.values)
                ButtonSegment(value: k, icon: Icon(loanKindIcon(k)), label: Text(loanKindLabel(l10n, k))),
            ],
            selected: {_kind},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            decoration: InputDecoration(labelText: l10n.loanReason, hintText: l10n.loanReasonHint),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.loanAmountLabel),
                onChanged: (_) => _inputsChanged(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(now.year - 5),
                    lastDate: DateTime(now.year + 2),
                  );
                  if (d != null) setState(() => _date = d);
                },
                child: InputDecorator(
                  decoration: InputDecoration(labelText: l10n.loanDateGiven),
                  child: Text(DateFormat.yMMMd(locale).format(_date)),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 24),
          Text(l10n.loanSchedule, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                initialValue: _start,
                decoration: InputDecoration(labelText: l10n.loanStartMonth),
                items: [for (final m in months) DropdownMenuItem(value: m, child: Text(monthLabel(locale, m)))],
                onChanged: (v) {
                  if (v == null) return;
                  _start = v;
                  _inputsChanged();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TextField(
                controller: _count,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.loanPaymentsCount),
                onChanged: (_) => _inputsChanged(),
              ),
            ),
          ]),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(_split),
              icon: const Icon(Icons.calculate_outlined),
              label: Text(l10n.loanSplitEqually),
            ),
          ),
          for (final (i, r) in _rows.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                SizedBox(width: 28, child: Text('${i + 1}.', style: theme.textTheme.bodyMedium)),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('m$i${r.month}'),
                    initialValue: r.month,
                    isDense: true,
                    items: [for (final m in months) DropdownMenuItem(value: m, child: Text(monthLabel(locale, m)))],
                    onChanged: (v) => setState(() {
                      if (v != null) r.month = v;
                      _custom = true;
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: r.amount,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(isDense: true, suffixText: l10n.sar),
                    onChanged: (_) => setState(() => _custom = true),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: l10n.delete,
                  onPressed: () => setState(() {
                    _rows.removeAt(i).amount.dispose();
                    _custom = true;
                  }),
                ),
              ]),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() {
                final last = _rows.isEmpty ? addMonths(_start, -1) : _rows.map((r) => r.month).reduce((a, b) => a.compareTo(b) > 0 ? a : b);
                _rows.add(_Row(addMonths(last, 1), diff > 0 ? diff : 0));
                _custom = true;
              }),
              icon: const Icon(Icons.add),
              label: Text(l10n.loanAddPayment),
            ),
          ),
          if (_rows.isNotEmpty)
            Text(
              [
                l10n.loanScheduleTotal(formatAmount(current.scheduled), formatAmount(current.amount)),
                if (diff.abs() >= 0.005) l10n.loanScheduleOff(formatAmount(diff.abs())),
              ].join(' · '),
              style: TextStyle(
                color: diff.abs() >= 0.005 ? theme.colorScheme.error : Colors.green.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 6,
            decoration: InputDecoration(labelText: l10n.notes),
          ),
          const SizedBox(height: 12),
          Card(
            color: theme.colorScheme.secondaryContainer,
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: Text(_wasApproved ? l10n.loanChangeNeedsApproval : l10n.loanNeedsApproval),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy || me == null ? null : () => _save(me),
            icon: _busy
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.check),
            label: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
