import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../../core/saving.dart';
import '../notifications/notifications.dart';
import 'loans.dart';
import 'payroll.dart';

final _loans = FirebaseFirestore.instance.collection('hr_loans');

/// Every advance / loan, newest first — payroll viewers only (rules too).
final allLoansProvider = StreamProvider<List<Loan>>((ref) {
  final me = ref.watch(currentUserProvider).value;
  if (!canSeePayroll(me)) return Stream.value(const []);
  return _loans.snapshots().map((s) {
    final list = [for (final d in s.docs) Loan.fromDoc(d)];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  });
});

final loanProvider = Provider.family<AsyncValue<Loan?>, String>(
    (ref, id) => ref.watch(allLoansProvider).whenData((l) => l.where((x) => x.id == id).firstOrNull));

/// Waiting for the signed-in GM (not their own).
final loansAwaitingMeProvider = Provider<List<Loan>>((ref) {
  final me = ref.watch(currentUserProvider).value;
  return [for (final l in ref.watch(allLoansProvider).value ?? const <Loan>[]) if (canApproveLoan(me, l)) l];
});

final loansRepositoryProvider = Provider((ref) => LoansRepository());

String _today() => DateFormat('yyyy-MM-dd').format(DateTime.now());

class LoansRepository {
  /// Saves [l] (new when its id is empty) — always waiting for a GM again,
  /// also a change to an approved one — and tells the GMs. Returns the id.
  Future<String> save(Loan l, String byId, List<AppUser> users) => saving(() async {
        final isNew = l.id.isEmpty;
        final doc = isNew ? _loans.doc() : _loans.doc(l.id);
        final data = {
          ...l.toMap(),
          'status': LoanStatus.pending.name,
          'decision': null,
          'updatedBy': byId,
          'updatedAt': FieldValue.serverTimestamp(),
          'log': FieldValue.arrayUnion([
            LoanLogEntry(action: isNew ? 'created' : 'changed', byId: byId, at: DateTime.now(), amount: l.amount).toMap(),
          ]),
        };
        if (isNew) {
          await doc.set({...data, 'createdBy': byId, 'createdAt': FieldValue.serverTimestamp()});
        } else {
          await doc.update(data);
        }
        await sendNotifications(
          toIds: [for (final u in users) if (u.active && u.hasRole(UserRole.gm) && u.id != l.uid) u.id],
          type: NotificationType.loanRequested,
          fromId: byId,
          ownerId: l.uid,
          date: _today(),
          count: l.amount.round(),
          ref: doc.id,
          issue: l.kind.name,
          note: l.title,
        );
        return doc.id;
      });

  /// A GM approves / rejects [l]; whoever recorded or last changed it is told.
  Future<void> decide(Loan l, {required bool approve, required String comment, required String byId, required String updatedBy}) =>
      saving(() async {
        final status = approve ? LoanStatus.approved : LoanStatus.rejected;
        await _loans.doc(l.id).update({
          'status': status.name,
          'decision': {'byId': byId, 'at': FieldValue.serverTimestamp(), 'comment': comment},
          'updatedAt': FieldValue.serverTimestamp(),
          'log': FieldValue.arrayUnion([
            LoanLogEntry(action: status.name, byId: byId, at: DateTime.now(), note: comment).toMap(),
          ]),
        });
        await sendNotifications(
          toIds: {l.createdBy, updatedBy}.where((id) => id.isNotEmpty).toList(),
          type: approve ? NotificationType.loanApproved : NotificationType.loanRejected,
          fromId: byId,
          ownerId: l.uid,
          date: _today(),
          count: l.amount.round(),
          ref: l.id,
          issue: l.kind.name,
          note: comment,
        );
      });

  /// Stops it (nothing more is deducted); kept on record.
  Future<void> cancel(String id, String note, String byId) => saving(() => _loans.doc(id).update({
        'status': LoanStatus.cancelled.name,
        'cancelNote': note,
        'cancelledBy': byId,
        'cancelledAt': FieldValue.serverTimestamp(),
        'updatedBy': byId,
        'updatedAt': FieldValue.serverTimestamp(),
        'log': FieldValue.arrayUnion([
          LoanLogEntry(action: 'cancelled', byId: byId, at: DateTime.now(), note: note).toMap(),
        ]),
      }));

  /// Only ones that were never approved (rules too).
  Future<void> delete(String id) => saving(() => _loans.doc(id).delete());
}
