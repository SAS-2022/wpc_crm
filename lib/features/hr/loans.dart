import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/app_user.dart';
import 'payroll.dart';

// Salary advances and loans (user request 2026-12-08): recorded per employee
// by whoever edits payroll ([canEditPayroll]: the payroll account, GM, HR —
// never their own), each with its repayment schedule (monthly installments
// taken off the salary), and approved by a GM before anything is deducted.
// Firestore `hr_loans/{id}`; rules = payroll viewers read, editors write, only
// a GM moves a waiting one to approved / rejected (never their own).

enum LoanKind {
  advance,
  loan,
  other;

  static LoanKind fromKey(Object? key) => values.asNameMap()[key] ?? other;
}

enum LoanStatus {
  /// Waiting for a GM (also after any change to an approved one).
  pending,
  approved,
  rejected,
  cancelled;

  static LoanStatus fromKey(Object? key) => values.asNameMap()[key] ?? pending;
}

/// A GM approves (main or extra role), never on their own advance / loan.
bool canApproveLoan(AppUser? me, Loan loan) =>
    me != null && me.active && me.hasRole(UserRole.gm) && loan.uid != me.id && loan.status == LoanStatus.pending;

/// Who records / changes them: same as salaries.
bool canEditLoan(AppUser? me, String uid) => canEditPayroll(me, uid);

/// One payment taken off the salary of payroll month [month] ('yyyy-MM').
class Installment {
  const Installment({required this.month, required this.amount});

  final String month;
  final double amount;

  Map<String, dynamic> toMap() => {'month': month, 'amount': amount};

  static Installment? fromMap(Object? m) => m is Map && m['month'] is String
      ? Installment(month: m['month'] as String, amount: (m['amount'] as num?)?.toDouble() ?? 0)
      : null;

  @override
  bool operator ==(Object other) => other is Installment && other.month == month && other.amount == amount;

  @override
  int get hashCode => Object.hash(month, amount);

  @override
  String toString() => '$month: $amount';
}

/// The GM's decision.
class LoanDecision {
  const LoanDecision({required this.byId, this.at, this.comment = ''});

  final String byId;
  final DateTime? at;
  final String comment;

  static LoanDecision? fromMap(Object? m) => m is Map && m['byId'] is String
      ? LoanDecision(
          byId: m['byId'] as String,
          at: (m['at'] as Timestamp?)?.toDate(),
          comment: m['comment'] as String? ?? '',
        )
      : null;
}

/// One line of the history on the loan page.
class LoanLogEntry {
  const LoanLogEntry({required this.action, required this.byId, this.at, this.note = '', this.amount});

  /// created | changed | approved | rejected | cancelled
  final String action;
  final String byId;
  final DateTime? at;
  final String note;
  final double? amount;

  Map<String, dynamic> toMap() => {
        'action': action,
        'byId': byId,
        'at': at == null ? Timestamp.now() : Timestamp.fromDate(at!),
        if (note.isNotEmpty) 'note': note,
        'amount': ?amount,
      };

  static LoanLogEntry? fromMap(Object? m) => m is Map && m['action'] is String
      ? LoanLogEntry(
          action: m['action'] as String,
          byId: m['byId'] as String? ?? '',
          at: (m['at'] as Timestamp?)?.toDate(),
          note: m['note'] as String? ?? '',
          amount: (m['amount'] as num?)?.toDouble(),
        )
      : null;
}

class Loan {
  const Loan({
    this.id = '',
    required this.uid,
    required this.kind,
    this.title = '',
    required this.amount,
    required this.date,
    required this.installments,
    this.notes = '',
    this.status = LoanStatus.pending,
    this.decision,
    this.cancelNote = '',
    this.createdBy = '',
    this.createdAt,
    this.log = const [],
  });

  final String id;
  final String uid;
  final LoanKind kind;

  /// Short reason ("Rent", "Car repair"); optional.
  final String title;

  /// SAR given to the employee.
  final double amount;

  /// 'yyyy-MM-dd': when the money is / was given.
  final String date;

  /// The repayment schedule, by month.
  final List<Installment> installments;
  final String notes;
  final LoanStatus status;

  /// The GM's approval / rejection (null while waiting).
  final LoanDecision? decision;
  final String cancelNote;
  final String createdBy;
  final DateTime? createdAt;
  final List<LoanLogEntry> log;

  double get scheduled => _round(installments.fold(0.0, (a, i) => a + i.amount));

  /// The schedule adds up to the amount.
  bool get balanced => (scheduled - amount).abs() < 0.005;

  /// Sorted by month.
  List<Installment> get schedule => [...installments]..sort((a, b) => a.month.compareTo(b.month));

  String get firstMonth => schedule.isEmpty ? '' : schedule.first.month;
  String get lastMonth => schedule.isEmpty ? '' : schedule.last.month;

  /// Deducted already = installments of payroll months before [month]
  /// (the current month's payroll isn't paid yet). Only when approved.
  double repaidBefore(String month) => status != LoanStatus.approved
      ? 0
      : _round(installments.where((i) => i.month.compareTo(month) < 0).fold(0.0, (a, i) => a + i.amount));

  /// Still to be deducted from [month] on (approved only).
  double remainingFrom(String month) => status != LoanStatus.approved ? 0 : _round(amount - repaidBefore(month));

  /// Approved and every installment is in a month before [month].
  bool paidOffBy(String month) => status == LoanStatus.approved && lastMonth.isNotEmpty && lastMonth.compareTo(month) < 0;

  /// What's deducted in payroll month [month] (approved only).
  double dueIn(String month) => status != LoanStatus.approved
      ? 0
      : _round(installments.where((i) => i.month == month).fold(0.0, (a, i) => a + i.amount));

  factory Loan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) => Loan.fromMap(doc.data() ?? const {}, id: doc.id);

  factory Loan.fromMap(Map<String, dynamic> d, {String id = ''}) => Loan(
        id: id,
        uid: d['uid'] as String? ?? '',
        kind: LoanKind.fromKey(d['kind']),
        title: d['title'] as String? ?? '',
        amount: (d['amount'] as num?)?.toDouble() ?? 0,
        date: d['date'] as String? ?? '',
        installments: [for (final i in d['installments'] as List? ?? const []) ?Installment.fromMap(i)],
        notes: d['notes'] as String? ?? '',
        status: LoanStatus.fromKey(d['status']),
        decision: LoanDecision.fromMap(d['decision']),
        cancelNote: d['cancelNote'] as String? ?? '',
        createdBy: d['createdBy'] as String? ?? '',
        createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
        log: [for (final e in d['log'] as List? ?? const []) ?LoanLogEntry.fromMap(e)],
      );

  /// The fields the form edits (the repository adds status / who / when).
  Map<String, dynamic> toMap() => {
        'uid': uid,
        'kind': kind.name,
        'title': title,
        'amount': amount,
        'date': date,
        'installments': [for (final i in schedule) i.toMap()],
        'notes': notes,
      };
}

double _round(double v) => (v * 100).roundToDouble() / 100;

/// 'yyyy-MM' [n] months after [month].
String addMonths(String month, int n) {
  final d = DateTime.tryParse('$month-01') ?? DateTime.now();
  final m = DateTime(d.year, d.month + n);
  return '${m.year.toString().padLeft(4, '0')}-${m.month.toString().padLeft(2, '0')}';
}

/// [count] monthly payments of [amount] from [startMonth]: equal whole riyals
/// (whole halalas when the amount has them), the last one takes the rest —
/// 5,000 in 3 = 1,666 + 1,666 + 1,668.
List<Installment> equalSchedule(double amount, String startMonth, int count) {
  if (count <= 0 || amount <= 0) return const [];
  final whole = amount == amount.roundToDouble();
  final step = whole ? (amount / count).floorToDouble() : _round((amount / count * 100).floorToDouble() / 100);
  return [
    for (var i = 0; i < count; i++)
      Installment(month: addMonths(startMonth, i), amount: i == count - 1 ? _round(amount - step * (count - 1)) : step),
  ];
}

/// Problems that stop a loan from being saved.
enum LoanProblem { noEmployee, noAmount, noInstallments, zeroInstallment, sameMonthTwice, totalMismatch }

List<LoanProblem> loanProblems(Loan l) => [
      if (l.uid.isEmpty) LoanProblem.noEmployee,
      if (l.amount <= 0) LoanProblem.noAmount,
      if (l.installments.isEmpty) LoanProblem.noInstallments,
      if (l.installments.any((i) => i.amount <= 0)) LoanProblem.zeroInstallment,
      if (l.installments.map((i) => i.month).toSet().length != l.installments.length) LoanProblem.sameMonthTwice,
      if (l.amount > 0 && l.installments.isNotEmpty && !l.balanced) LoanProblem.totalMismatch,
    ];

/// Taken off [uid]'s pay in payroll month [month]: installments of approved
/// advances / loans.
double loanDeductionFor(List<Loan> loans, String uid, String month) =>
    _round(loans.where((l) => l.uid == uid).fold(0.0, (a, l) => a + l.dueIn(month)));
