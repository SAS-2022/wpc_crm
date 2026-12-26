import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_user.dart';
import '../../core/latin_digits.dart';
import '../../core/saving.dart';
import '../../l10n/app_localizations.dart';
import '../users/users_repository.dart';
import 'score.dart';
import 'score_widgets.dart';

/// App settings → Score (`/settings/score`; GM / sales manager): the points
/// of each part, the monthly targets and a sales target per person.
class ScoreSettingsScreen extends ConsumerWidget {
  const ScoreSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(scoreSettingsProvider);
    final users = ref.watch(usersProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scoreSettings)),
      body: settings.hasError
          ? Center(child: Text(l10n.errorWithMessage('${settings.error}')))
          : !settings.hasValue || users == null
              ? const Center(child: CircularProgressIndicator())
              : ScoreSettingsForm(
                  initial: settings.value!,
                  people: [
                    for (final u in users)
                      if (u.active && (u.role == UserRole.salesExec || u.role == UserRole.kam)) u,
                  ]..sort((a, b) => a.name.compareTo(b.name)),
                  onSave: (s) => saving(() => saveScoreSettings(s)),
                ),
    );
  }
}

class ScoreSettingsForm extends StatefulWidget {
  const ScoreSettingsForm({super.key, required this.initial, required this.people, required this.onSave});

  final ScoreSettings initial;
  final List<AppUser> people;
  final Future<void> Function(ScoreSettings) onSave;

  @override
  State<ScoreSettingsForm> createState() => _ScoreSettingsFormState();
}

class _ScoreSettingsFormState extends State<ScoreSettingsForm> {
  Map<ScorePart, TextEditingController> _boxes(Map<ScorePart, int> m) =>
      {for (final p in ScorePart.values) p: TextEditingController(text: '${m[p]}')};

  late final _weights = _boxes(widget.initial.weights);
  late final _exec = _boxes(widget.initial.exec);
  late final _kam = _boxes(widget.initial.kam);
  late final _person = {
    for (final u in widget.people) u.id: TextEditingController(text: '${widget.initial.personSales[u.id] ?? ''}'),
  };
  bool _busy = false;

  Iterable<TextEditingController> get _all => [..._weights.values, ..._exec.values, ..._kam.values, ..._person.values];

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  int _n(TextEditingController c) => int.tryParse(c.text) ?? 0;
  int get _total => _weights.values.fold(0, (s, c) => s + _n(c));
  bool get _targetsOk => [..._exec.values, ..._kam.values].every((c) => _n(c) > 0);

  void _reset() => setState(() {
        for (final (boxes, m) in [
          (_weights, ScoreSettings.defaultWeights),
          (_exec, ScoreSettings.defaultExec),
          (_kam, ScoreSettings.defaultKam),
        ]) {
          for (final p in ScorePart.values) {
            boxes[p]!.text = '${m[p]}';
          }
        }
        for (final c in _person.values) {
          c.clear();
        }
      });

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Map<ScorePart, int> read(Map<ScorePart, TextEditingController> b) => {for (final e in b.entries) e.key: _n(e.value)};
    setState(() => _busy = true);
    try {
      await widget.onSave(ScoreSettings(
        weights: read(_weights),
        exec: read(_exec),
        kam: read(_kam),
        personSales: {
          // Targets of people not listed now (inactive) stay.
          for (final e in widget.initial.personSales.entries)
            if (!_person.containsKey(e.key)) e.key: e.value,
          for (final e in _person.entries)
            if (_n(e.value) > 0) e.key: _n(e.value),
        },
      ));
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorWithMessage('$e'))));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    Widget box(String key, TextEditingController c, {String? hint, bool required = true}) => SizedBox(
          width: 110,
          child: TextField(
            key: ValueKey(key),
            controller: c,
            textAlign: TextAlign.end,
            keyboardType: TextInputType.number,
            inputFormatters: [const LatinDigitsFormatter(), FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              isDense: true,
              border: const OutlineInputBorder(),
              hintText: hint,
              error: required && _n(c) <= 0 ? const SizedBox.shrink() : null,
            ),
          ),
        );
    Widget card(String title, String help, List<Widget> children) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(help, style: muted),
              const SizedBox(height: 8),
              ...children,
            ]),
          ),
        );
    Widget row(Widget label, List<Widget> boxes) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Expanded(child: label),
            for (final b in boxes) ...[const SizedBox(width: 8), b],
          ]),
        );
    Widget head(String s) => SizedBox(width: 110, child: Text(s, textAlign: TextAlign.end, style: theme.textTheme.labelMedium));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          card(l10n.scorePoints, l10n.scorePointsHelp, [
            for (final p in ScorePart.values)
              row(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(scorePartLabel(l10n, p)),
                  Text(scorePartHow(l10n, p), style: muted),
                ]),
                [box('weight.${p.name}', _weights[p]!, required: false)],
              ),
            const Divider(),
            Text(
              l10n.scorePointsTotal(_total),
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: _total == 100 ? Colors.green.shade700 : theme.colorScheme.error),
            ),
          ]),
          card(l10n.scoreTargets, l10n.scoreTargetsHelp, [
            row(const SizedBox.shrink(), [head(l10n.salesExecutivesSection), head(l10n.kamSection)]),
            for (final p in ScorePart.values)
              row(
                Text(switch (p) {
                  ScorePart.time => l10n.scoreTimeHours,
                  ScorePart.salesValue => l10n.scoreSalesValueSar,
                  _ => scorePartLabel(l10n, p),
                }),
                [box('exec.${p.name}', _exec[p]!), box('kam.${p.name}', _kam[p]!)],
              ),
          ]),
          card(l10n.scorePersonSales, l10n.scorePersonSalesHelp, [
            for (final u in widget.people)
              row(Text(u.name), [
                box(
                  'person.${u.id}',
                  _person[u.id]!,
                  hint: (u.role == UserRole.kam ? _kam : _exec)[ScorePart.salesValue]!.text,
                  required: false,
                ),
              ]),
          ]),
          Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
            TextButton(onPressed: _busy ? null : _reset, child: Text(l10n.resetToDefault)),
            FilledButton(
              onPressed: _busy || _total != 100 || !_targetsOk ? null : _save,
              child: BusyLabel(busy: _busy, child: Text(l10n.save)),
            ),
          ]),
        ]),
      ),
    );
  }
}
