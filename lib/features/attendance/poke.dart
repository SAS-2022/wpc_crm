import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_messenger.dart';
import '../../core/providers.dart';
import '../../core/saving.dart';
import '../../l10n/app_localizations.dart';
import '../notifications/notifications.dart';
import '../users/users_repository.dart';
import 'attendance_repository.dart';

/// Poke (2026-12-20, user): a manager's loud nudge to someone late. The
/// `pokeEmployee` function checks who may poke (functions/poke.js) and allows
/// one poke every 5 minutes per person; the push rings on the ALARM volume on
/// Android (channel 'poke') and as a time-sensitive alert on iPhone. The
/// employee answers "I'm on my way" (`pokeReply`) from the Home banner.

/// Thrown by [pokeEmployee] when the person was poked less than 5 minutes ago.
class PokeTooSoon implements Exception {
  const PokeTooSoon(this.waitSec);
  final int waitSec;
}

Future<void> pokeEmployee(String uid, {String? alertId}) => saving(() async {
      try {
        await FirebaseFunctions.instance.httpsCallable('pokeEmployee').call({'uid': uid, 'alertId': ?alertId});
      } on FirebaseFunctionsException catch (e) {
        if (e.code == 'resource-exhausted') {
          final d = e.details;
          throw PokeTooSoon(d is Map ? (d['waitSec'] as num?)?.toInt() ?? 300 : 300);
        }
        rethrow;
      }
    });

/// "I'm on my way" to everyone who poked the signed-in person today; answers how many were told.
Future<int> replyToPoke() => saving(() async {
      final r = await FirebaseFunctions.instance.httpsCallable('pokeReply').call();
      return ((r.data as Map?)?['told'] as num?)?.toInt() ?? 0;
    });

/// Today's unanswered pokes of the signed-in person, newest first.
List<AppNotification> openPokes(List<AppNotification> notes, String today) => [
      for (final n in notes)
        if (n.type == NotificationType.poke && n.date == today && !n.read) n,
    ];

/// Pokes still to show: today's unanswered ones that came after the person's
/// first event of the day (a check-in before the poke doesn't answer it).
List<AppNotification> pokesAfterCheckIn(List<AppNotification> pokes, DateTime? firstEventAt) => [
      for (final p in pokes)
        if (firstEventAt == null || p.createdAt == null || p.createdAt!.isAfter(firstEventAt)) p,
    ];

/// Banner / pop-up text: "please check in" when any poke is about checking
/// in, else "… is asking for you" (2026-12-21: SM / GM poke anyone, also
/// people already checked in; the server sets issue 'general' then).
String pokeText(AppLocalizations l10n, List<AppNotification> pokes, List<String> names) {
  final who = names.isEmpty ? l10n.pokeYourManager : names.join(', ');
  return pokes.every((p) => p.issue == 'general') ? l10n.pokeBannerGeneral(who) : l10n.pokeBanner(who);
}

/// Today's unanswered pokes of the signed-in person, newest first. Own query
/// (equality filters only, no index): the bell list reads 100 notifications
/// in no order, and many people have more than that.
final myOpenPokesProvider = StreamProvider<List<AppNotification>>((ref) {
  final me = ref.watch(currentUserProvider).value;
  if (me == null) return Stream.value(const []);
  final today = attendanceDay(DateTime.now());
  return FirebaseFirestore.instance
      .collection('notifications')
      .where('toId', isEqualTo: me.id)
      .where('type', isEqualTo: 'poke')
      .where('date', isEqualTo: today)
      .snapshots()
      .map((s) {
    final list = openPokes(s.docs.map(AppNotification.fromDoc).toList(), today);
    final now = DateTime.now();
    list.sort((a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now));
    return list;
  });
});


/// The app was opened: stops the poke alarm (Android PokeAlarmService rings
/// until the app is opened, Stop is tapped or a minute passes).
Future<void> stopPokeAlarm() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await const MethodChannel('wpc/device').invokeMethod<bool>('pokeStop');
  } catch (e) {
    debugPrint('poke stop: $e');
  }
}

/// A poke that arrives while the app is open: FCM shows nothing then.
/// Android rings already (PokeAlarmReceiver plays the alarm for every poke,
/// open or closed); iPhone gets strong haptics here.
Future<void> ringPokeInApp() async {
  if (kIsWeb) return;
  try {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return; // PokeAlarmReceiver (native) rings on the alarm volume.
    } else {
      for (var i = 0; i < 4; i++) {
        await HapticFeedback.heavyImpact();
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }
    }
  } catch (e) {
    debugPrint('poke ring: $e');
  }
}

/// The poke button (follow-up page, attendance day sheet).
class PokeButton extends StatefulWidget {
  const PokeButton({super.key, required this.uid, required this.name, this.alertId, this.compact = false});

  final String uid;
  final String name;
  final String? alertId;
  final bool compact;

  @override
  State<PokeButton> createState() => _PokeButtonState();
}

class _PokeButtonState extends State<PokeButton> {
  bool _busy = false;

  Future<void> _poke() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await pokeEmployee(widget.uid, alertId: widget.alertId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.pokeSent(widget.name))));
    } on PokeTooSoon catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.pokeTooSoon(((e.waitSec + 59) ~/ 60).clamp(1, 5)))));
    } on FirebaseFunctionsException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final icon = _busy
        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
        : const Icon(Icons.notifications_active_outlined);
    if (widget.compact) {
      return IconButton(tooltip: l10n.pokeTooltip(widget.name), onPressed: _busy ? null : _poke, icon: icon);
    }
    return FilledButton.tonalIcon(
      onPressed: _busy ? null : _poke,
      icon: icon,
      label: Text(l10n.poke),
    );
  }
}

/// Home banner for the poked person: who is waiting + "I'm on my way".
/// Hidden once they answered or checked in.
class PokeBanner extends ConsumerStatefulWidget {
  const PokeBanner({super.key});

  @override
  ConsumerState<PokeBanner> createState() => _PokeBannerState();
}

class _PokeBannerState extends ConsumerState<PokeBanner> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(myAttendanceTodayProvider).value;
    final events = today?.events ?? const [];
    final pokes = pokesAfterCheckIn(ref.watch(myOpenPokesProvider).value ?? const [], events.isEmpty ? null : events.first.at);
    if (pokes.isEmpty) return const SizedBox.shrink();
    final users = ref.watch(usersProvider).value ?? const [];
    final names = <String>[];
    for (final p in pokes) {
      final n = users.where((u) => u.id == p.fromId).firstOrNull?.name;
      if (n != null && !names.contains(n)) names.add(n);
    }
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.notifications_active, color: scheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                pokeText(l10n, pokes, names),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      try {
                        await stopPokeAlarm();
                        await replyToPoke();
                      } catch (e) {
                        appMessengerKey.currentState?.showSnackBar(SnackBar(content: Text('$e')));
                      } finally {
                        if (mounted) setState(() => _busy = false);
                      }
                    },
              icon: const Icon(Icons.directions_run),
              label: Text(l10n.pokeOnMyWay),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Opening the app stops the poke alarm and shows a pop-up for a poke not
/// answered yet (2026-12-20, user): who is waiting + "I'm on my way" / Close.
/// A poke that arrives while the app is open shows it too; the alarm then
/// stops when the pop-up is answered. Each poke pops up once.
class PokePromptGate extends ConsumerStatefulWidget {
  const PokePromptGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PokePromptGate> createState() => _PokePromptGateState();
}

class _PokePromptGateState extends ConsumerState<PokePromptGate> with WidgetsBindingObserver {
  final _shown = <String>{};
  bool _open = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    stopPokeAlarm();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      stopPokeAlarm();
      _check();
    }
  }

  Future<void> _check() async {
    if (_open || !mounted) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
    // Checked in after the poke: nothing to ask.
    final events = ref.read(myAttendanceTodayProvider).value?.events ?? const [];
    final pokes = pokesAfterCheckIn(ref.read(myOpenPokesProvider).value ?? const [], events.isEmpty ? null : events.first.at)
        .where((p) => !_shown.contains(p.id))
        .toList();
    if (pokes.isEmpty) return;
    _shown.addAll(pokes.map((p) => p.id));
    final users = ref.read(usersProvider).value ?? const [];
    final names = <String>[];
    for (final p in ref.read(myOpenPokesProvider).value ?? const <AppNotification>[]) {
      final n = users.where((u) => u.id == p.fromId).firstOrNull?.name;
      if (n != null && !names.contains(n)) names.add(n);
    }
    final l10n = AppLocalizations.of(context);
    _open = true;
    try {
      final onMyWay = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          icon: Icon(Icons.notifications_active, color: Theme.of(dialog).colorScheme.error, size: 40),
          title: Text(l10n.pokeTitle),
          content: Text(pokeText(l10n, pokes, names)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.close)),
            FilledButton.icon(
              icon: const Icon(Icons.directions_run),
              label: Text(l10n.pokeOnMyWay),
              onPressed: () => Navigator.pop(dialog, true),
            ),
          ],
        ),
      );
      await stopPokeAlarm();
      if (onMyWay == true) {
        try {
          await replyToPoke();
        } catch (e) {
          appMessengerKey.currentState?.showSnackBar(SnackBar(content: Text('$e')));
        }
      }
    } finally {
      _open = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // A new poke while the app is open (or the list loading after start).
    ref.listen(myOpenPokesProvider, (_, _) => Future.microtask(_check));
    return widget.child;
  }
}
