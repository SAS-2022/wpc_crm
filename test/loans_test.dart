import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/features/hr/loans.dart';

void main() {
  Loan loan(List<Installment> s, {LoanStatus status = LoanStatus.approved, double amount = 3000, String uid = 'a'}) =>
      Loan(uid: uid, kind: LoanKind.advance, amount: amount, date: '2026-12-01', installments: s, status: status);

  test('equal schedule: whole riyals, the last payment takes the rest', () {
    expect(equalSchedule(5000, '2026-12', 3), const [
      Installment(month: '2026-12', amount: 1666),
      Installment(month: '2027-01', amount: 1666),
      Installment(month: '2027-02', amount: 1668),
    ]);
    expect(equalSchedule(3000, '2027-01', 1), const [Installment(month: '2027-01', amount: 3000)]);
    // Halalas stay when the amount has them.
    final h = equalSchedule(100.5, '2026-12', 2);
    expect(h.map((i) => i.amount), [50.25, 50.25]);
    expect(equalSchedule(0, '2026-12', 3), isEmpty);
    expect(equalSchedule(100, '2026-12', 0), isEmpty);
  });

  test('addMonths crosses years', () {
    expect(addMonths('2026-11', 3), '2027-02');
    expect(addMonths('2027-01', -1), '2026-12');
  });

  test('problems: amount, payments, duplicate months, total must match', () {
    expect(loanProblems(loan(equalSchedule(3000, '2026-12', 3))), isEmpty);
    expect(loanProblems(loan(const [], amount: 0)), containsAll([LoanProblem.noAmount, LoanProblem.noInstallments]));
    expect(
      loanProblems(loan(const [Installment(month: '2026-12', amount: 1000), Installment(month: '2026-12', amount: 2000)])),
      [LoanProblem.sameMonthTwice],
    );
    expect(loanProblems(loan(const [Installment(month: '2026-12', amount: 2000)])), [LoanProblem.totalMismatch]);
    expect(
      loanProblems(loan(const [Installment(month: '2026-12', amount: 3000), Installment(month: '2027-01', amount: 0)])),
      [LoanProblem.zeroInstallment],
    );
    expect(loanProblems(const Loan(uid: '', kind: LoanKind.loan, amount: 1, date: '', installments: [Installment(month: '2026-12', amount: 1)])),
        [LoanProblem.noEmployee]);
  });

  test('only approved ones are deducted; repaid / remaining / paid off by month', () {
    final s = equalSchedule(3000, '2026-11', 3); // Nov, Dec, Jan
    final approved = loan(s);
    expect(approved.dueIn('2026-12'), 1000);
    expect(approved.repaidBefore('2026-12'), 1000);
    expect(approved.remainingFrom('2026-12'), 2000);
    expect(approved.paidOffBy('2027-01'), isFalse);
    expect(approved.paidOffBy('2027-02'), isTrue);
    for (final st in [LoanStatus.pending, LoanStatus.rejected, LoanStatus.cancelled]) {
      final l = loan(s, status: st);
      expect((l.dueIn('2026-12'), l.remainingFrom('2026-12'), l.paidOffBy('2027-06')), (0.0, 0.0, false));
    }
  });

  test('payroll month deduction sums the person\'s approved installments', () {
    final loans = [
      loan(equalSchedule(3000, '2026-12', 3)),
      loan(const [Installment(month: '2026-12', amount: 500)], amount: 500),
      loan(equalSchedule(9000, '2026-12', 3), status: LoanStatus.pending, amount: 9000),
      loan(equalSchedule(3000, '2026-12', 3), uid: 'b'),
    ];
    expect(loanDeductionFor(loans, 'a', '2026-12'), 1500);
    expect(loanDeductionFor(loans, 'a', '2027-01'), 1000);
    expect(loanDeductionFor(loans, 'a', '2027-04'), 0);
  });

  test('map round trip keeps the schedule sorted by month', () {
    final l = loan(const [Installment(month: '2027-01', amount: 1000), Installment(month: '2026-12', amount: 2000)]);
    final back = Loan.fromMap(l.toMap());
    expect(back.installments, const [Installment(month: '2026-12', amount: 2000), Installment(month: '2027-01', amount: 1000)]);
    expect((back.kind, back.amount, back.status), (LoanKind.advance, 3000.0, LoanStatus.pending));
  });
}
