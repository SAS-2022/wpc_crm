import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../home/stats.dart';
import '../plan/plan_task.dart' show monthKey;

// The Reports score (2026-12-26, user: fair, and made of visits, time with
// clients, new clients and sales orders; every number editable in App
// settings → Score). Each part = its points × min(1, done ÷ target), against
// fixed monthly targets instead of the team's best (one person adding 61
// clients had left nothing for the others). Targets follow the working days:
// shorter periods, holidays, leave and days before joining lower them.

enum ScorePart { visits, time, newClients, salesValue, orders }

/// Parts read from Odoo's sales orders (needs Sales access).
const salesParts = {ScorePart.salesValue, ScorePart.orders};

/// Firestore `settings/score` {weights: {part: points}, exec: {part: target},
/// kam: {part: target}, personSales: {uid: SAR a month}}; anything missing
/// or not valid = the default. Written by GM / sales manager.
class ScoreSettings {
  const ScoreSettings({
    this.weights = defaultWeights,
    this.exec = defaultExec,
    this.kam = defaultKam,
    this.personSales = const {},
  });

  /// Points per part, 100 in all; 0 switches a part off.
  final Map<ScorePart, int> weights;

  /// Monthly targets: visits + calls, hours at clients, new clients, SAR
  /// before VAT, orders. A person's own visit target (user form) wins.
  final Map<ScorePart, int> exec, kam;

  /// Own monthly sales target (SAR), instead of the group's.
  final Map<String, int> personSales;

  static const defaultWeights = {
    ScorePart.visits: 30,
    ScorePart.time: 20,
    ScorePart.newClients: 15,
    ScorePart.salesValue: 25,
    ScorePart.orders: 10,
  };
  static const defaultExec = {
    ScorePart.visits: 240,
    ScorePart.time: 60,
    ScorePart.newClients: 10,
    ScorePart.salesValue: 200000,
    ScorePart.orders: 60,
  };
  static const defaultKam = {
    ScorePart.visits: 40,
    ScorePart.time: 20,
    ScorePart.newClients: 5,
    ScorePart.salesValue: 300000,
    ScorePart.orders: 60,
  };
  static const defaults = ScoreSettings();

  factory ScoreSettings.fromMap(Map<String, dynamic>? d) {
    Map<ScorePart, int> parts(Object? v, Map<ScorePart, int> fallback, int min) => {
          for (final p in ScorePart.values)
            p: switch (v is Map ? v[p.name] : null) {
              final num n when n >= min => n.toInt(),
              _ => fallback[p]!,
            },
        };
    final weights = parts(d?['weights'], defaultWeights, 0);
    final person = d?['personSales'];
    return ScoreSettings(
      weights: weights.values.fold(0, (s, n) => s + n) == 100 ? weights : defaultWeights,
      exec: parts(d?['exec'], defaultExec, 1),
      kam: parts(d?['kam'], defaultKam, 1),
      personSales: {
        if (person is Map)
          for (final e in person.entries)
            if (e.value is num && (e.value as num) > 0) '${e.key}': (e.value as num).toInt(),
      },
    );
  }

  Map<String, Object> toMap() {
    Map<String, int> names(Map<ScorePart, int> m) => {for (final e in m.entries) e.key.name: e.value};
    return {'weights': names(weights), 'exec': names(exec), 'kam': names(kam), 'personSales': personSales};
  }

  /// The full-month target of [u] for [part].
  int monthlyTarget(AppUser u, ScorePart part) {
    if (part == ScorePart.visits && u.monthlyTarget > 0) return u.monthlyTarget;
    if (part == ScorePart.salesValue && personSales[u.id] != null) return personSales[u.id]!;
    return (u.role == UserRole.kam ? kam : exec)[part]!;
  }
}

/// One part of a person's score.
class ScoreLine {
  const ScoreLine({required this.done, required this.target, required this.max});

  final double done;

  /// For the period, after days off.
  final double target;

  /// Points at 100%.
  final int max;

  double get points => target <= 0 ? 0 : max * math.min(1.0, math.max(0.0, done / target));
}

/// How many monthly targets [range] holds: per month, the working days in the
/// range that weren't off ÷ the month's scheduled days. A full month without
/// days off = 1. [scheduled]: the weekday is one of theirs; [isOff]: holiday,
/// leave, not joined yet (or not scheduled).
double monthsWorked(StatsRange range, {required bool Function(DateTime) scheduled, required bool Function(DateTime) isOff}) {
  final full = <String, int>{}, worked = <String, int>{};
  for (final d in range.dayList) {
    final key = monthKey(d);
    full[key] ??= [
      for (var i = 1; i <= DateTime(d.year, d.month + 1, 0).day; i++)
        if (scheduled(DateTime(d.year, d.month, i))) i,
    ].length;
    if (scheduled(d) && !isOff(d)) worked[key] = (worked[key] ?? 0) + 1;
  }
  return worked.entries.fold(0.0, (s, e) => s + e.value / full[e.key]!);
}

DocumentReference<Map<String, dynamic>> get _doc => FirebaseFirestore.instance.doc('settings/score');

final scoreSettingsProvider = StreamProvider<ScoreSettings>((ref) {
  if (ref.watch(currentUserProvider.select((u) => u.value?.active != true))) return Stream.value(ScoreSettings.defaults);
  return _doc.snapshots().map((s) => ScoreSettings.fromMap(s.data()));
});

Future<void> saveScoreSettings(ScoreSettings s) => _doc.set(s.toMap());
