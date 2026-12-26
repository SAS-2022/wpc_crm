import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../../core/text_input_dialog.dart';
import '../../l10n/app_localizations.dart';
import '../users/users_repository.dart';
import 'wa_numbers.dart';
import 'wa_signup.dart';

/// /whatsapp/numbers: the WhatsApp numbers connected to WPC and the
/// "Connect WhatsApp" button (Meta's Embedded Signup; web only). Developer
/// only while built (2026-12-20).
class WaNumbersScreen extends ConsumerStatefulWidget {
  const WaNumbersScreen({super.key});

  @override
  ConsumerState<WaNumbersScreen> createState() => _WaNumbersScreenState();
}

class _WaNumbersScreenState extends ConsumerState<WaNumbersScreen> {
  WaSignupConfig? _config;
  Object? _configError;
  bool _sdkReady = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) _loadConfig();
  }

  Future<void> _loadConfig({String? configId}) async {
    try {
      final c = await fetchWaSignupConfig(configId: configId);
      if (!mounted) return;
      setState(() {
        _config = c;
        _configError = null;
      });
      if (c.ready && !_sdkReady) {
        await loadWaSignup(c.appId, c.graphVersion);
        if (mounted) setState(() => _sdkReady = waSignupReady());
      }
    } catch (e) {
      if (mounted) setState(() => _configError = e);
    }
  }

  Future<void> _connect(AppUser me) async {
    final l10n = AppLocalizations.of(context);
    final config = _config;
    if (config == null || !config.ready || !_sdkReady) return;
    final choice = await showDialog<_ConnectChoice>(
      context: context,
      builder: (_) => _ConnectDialog(me: me),
    );
    if (choice == null || !mounted) return;
    // The pop-up opens right away: still inside the click's user activation.
    final r = await runWaSignup(config, coexistence: choice.coexistence);
    if (!mounted) return;
    if (!r.finished) {
      final text = r.error.isNotEmpty ? l10n.waConnectMetaError(r.error) : l10n.waConnectCancelled;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      return;
    }
    setState(() => _busy = true);
    try {
      final res = await connectWaNumber(r, coexistence: choice.coexistence, ownerId: choice.ownerId);
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (_) => _ResultDialog(result: res));
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l10n.waConnectFailed),
          content: Text(e.message ?? e.code),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.close))],
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value;
    final numbersV = ref.watch(waNumbersProvider);
    final users = ref.watch(usersProvider).value ?? const <AppUser>[];
    final config = _config;
    final canConnect = kIsWeb && config != null && config.ready && _sdkReady && !_busy && me != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.waNumbersTitle),
        actions: [
          if (kIsWeb)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: FilledButton.icon(
                onPressed: canConnect ? () => _connect(me) : null,
                icon: _busy
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.add_link),
                label: Text(_busy ? l10n.waConnecting : l10n.waConnect),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!kIsWeb) _Note(text: l10n.waConnectWebOnly),
          if (kIsWeb && _configError != null) _Note(text: '$_configError', error: true),
          if (kIsWeb && config != null && config.configId.isEmpty)
            _ConfigCard(onSave: (id) => _loadConfig(configId: id)),
          if (kIsWeb && config != null && config.ready && !_sdkReady && _configError == null)
            _Note(text: l10n.waLoadingSignup),
          numbersV.when(
            loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
            error: (e, _) => _Note(text: '$e', error: true),
            data: (numbers) => numbers.isEmpty
                ? _Note(text: l10n.waNoNumbers)
                : Column(children: [for (final n in numbers) _NumberCard(number: n, users: users)]),
          ),
          if (kIsWeb && config != null && config.configId.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () async {
                  final id = await _askConfigId(context, config.configId);
                  if (id != null) _loadConfig(configId: id);
                },
                child: Text(l10n.waChangeConfigId),
              ),
            ),
        ],
      ),
    );
  }
}

Future<String?> _askConfigId(BuildContext context, String current) {
  final l10n = AppLocalizations.of(context);
  final ctrl = TextEditingController(text: current);
  return showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.waConfigIdLabel),
      content: TextField(controller: ctrl, autofocus: true, decoration: InputDecoration(hintText: l10n.waConfigIdHint)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: Text(l10n.save)),
      ],
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: error ? scheme.errorContainer : scheme.surfaceContainerHighest,
      child: Padding(padding: const EdgeInsets.all(16), child: Text(text)),
    );
  }
}

class _ConfigCard extends StatefulWidget {
  const _ConfigCard({required this.onSave});

  final ValueChanged<String> onSave;

  @override
  State<_ConfigCard> createState() => _ConfigCardState();
}

class _ConfigCardState extends State<_ConfigCard> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.waConfigMissingTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(l10n.waConfigMissingHelp),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                decoration: InputDecoration(
                  labelText: l10n.waConfigIdLabel,
                  hintText: l10n.waConfigIdHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: () => widget.onSave(_ctrl.text.trim()), child: Text(l10n.save)),
          ]),
        ]),
      ),
    );
  }
}

class _ConnectChoice {
  const _ConnectChoice({required this.coexistence, required this.ownerId});

  final bool coexistence;
  final String ownerId;
}

class _ConnectDialog extends ConsumerStatefulWidget {
  const _ConnectDialog({required this.me});

  final AppUser me;

  @override
  ConsumerState<_ConnectDialog> createState() => _ConnectDialogState();
}

class _ConnectDialogState extends ConsumerState<_ConnectDialog> {
  bool _coexistence = true;
  late String _ownerId = widget.me.id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final people = waOwnerChoices(ref.watch(usersProvider).value ?? const [], widget.me);
    return AlertDialog(
      title: Text(l10n.waConnect),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.waConnectIntro),
            const SizedBox(height: 12),
            RadioGroup<bool>(
              groupValue: _coexistence,
              onChanged: (v) => setState(() => _coexistence = v ?? true),
              child: Column(children: [
                RadioListTile<bool>(
                  value: true,
                  title: Text(l10n.waModeCoexistence),
                  subtitle: Text(l10n.waModeCoexistenceHelp),
                ),
                RadioListTile<bool>(
                  value: false,
                  title: Text(l10n.waModeApiOnly),
                  subtitle: Text(l10n.waModeApiOnlyHelp),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _ownerId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.waNumberUsedBy, border: const OutlineInputBorder()),
              items: [for (final u in people) DropdownMenuItem(value: u.id, child: Text(u.name))],
              onChanged: (v) => setState(() => _ownerId = v ?? widget.me.id),
            ),
            const SizedBox(height: 12),
            Text(l10n.waConnectPopupNote, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, _ConnectChoice(coexistence: _coexistence, ownerId: _ownerId)),
          child: Text(l10n.waContinueWithMeta),
        ),
      ],
    );
  }
}

/// People a number can belong to: active sales people, plus [me].
List<AppUser> waOwnerChoices(List<AppUser> users, AppUser me) {
  final list = [for (final u in users) if (u.active && (u.can.isSales || u.id == me.id)) u];
  if (!list.any((u) => u.id == me.id)) list.add(me);
  list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return list;
}

String waStepLabel(AppLocalizations l10n, String step) => switch (step) {
      'subscribe' => l10n.waStepSubscribe,
      'syncContacts' => l10n.waStepContacts,
      'syncHistory' => l10n.waStepHistory,
      'register' => l10n.waStepRegister,
      _ => step,
    };

class _ResultDialog extends StatelessWidget {
  const _ResultDialog({required this.result});

  final WaConnectResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ok = result.failed.isEmpty;
    return AlertDialog(
      icon: Icon(ok ? Icons.check_circle : Icons.warning_amber, color: ok ? Colors.green : Colors.orange),
      title: Text(ok ? l10n.waConnectedTitle : l10n.waConnectedWithProblems),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text([result.display, result.verifiedName].where((s) => s.isNotEmpty).join(' · ')),
        const SizedBox(height: 8),
        for (final s in result.steps) _StepRow(step: s),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close))],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step});

  final WaConnectStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(step.ok ? Icons.check : Icons.close, size: 18, color: step.ok ? Colors.green : Colors.red),
        const SizedBox(width: 6),
        Expanded(
          child: Text(step.ok ? waStepLabel(l10n, step.step) : '${waStepLabel(l10n, step.step)}: ${step.error}'),
        ),
      ]),
    );
  }
}

class _NumberCard extends StatelessWidget {
  const _NumberCard({required this.number, required this.users});

  final WaNumber number;
  final List<AppUser> users;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final n = number;
    final owner = users.where((u) => u.id == n.ownerId).firstOrNull;
    final mode = switch (n.coexistence) {
      true => l10n.waModeCoexistence,
      false => l10n.waModeApiOnly,
      null => l10n.waConnectedByHand,
    };
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.phone_android),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (n.label.isNotEmpty) Text(n.label, style: theme.textTheme.titleMedium),
                Text(
                  [waNumberPhone(n), n.verifiedName].where((s) => s.isNotEmpty).join(' · '),
                  style: n.label.isNotEmpty ? theme.textTheme.bodyMedium : theme.textTheme.titleMedium,
                ),
              ]),
            ),
            IconButton(
              tooltip: l10n.waNumberName,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final v = await showTextInputDialog(
                  context,
                  title: l10n.waNumberName,
                  initialText: n.label,
                  hint: l10n.waNumberNameHint,
                  maxLines: 1,
                );
                if (v != null) await setWaNumberLabel(n.id, v.trim());
              },
            ),
            if (n.quality.isNotEmpty) Chip(label: Text(n.quality), visualDensity: VisualDensity.compact),
          ]),
          const SizedBox(height: 4),
          Text(mode, style: theme.textTheme.bodySmall),
          if (n.connectedAt != null)
            Text(l10n.waConnectedOn(fmt.format(n.connectedAt!)), style: theme.textTheme.bodySmall),
          if (n.lastEventAt != null)
            Text(l10n.waLastMessageAt(fmt.format(n.lastEventAt!)), style: theme.textTheme.bodySmall),
          for (final s in n.failedSteps) _StepRow(step: s),
          const SizedBox(height: 8),
          // The one number that sends news (2026-12-21, user).
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: n.broadcast,
            title: Text(l10n.waBroadcastNumber),
            subtitle: Text(l10n.waBroadcastNumberHelp),
            onChanged: (v) => setWaBroadcastNumber(n.id, v),
          ),
          Row(children: [
            Text('${l10n.waNumberUsedBy}: '),
            PopupMenuButton<String>(
              tooltip: l10n.waNumberUsedBy,
              onSelected: (uid) => setWaNumberOwner(n.id, uid.isEmpty ? null : uid),
              itemBuilder: (_) => [
                PopupMenuItem(value: '', child: Text(l10n.waNobody)),
                for (final u in users.where((u) => u.active && u.can.isSales)) PopupMenuItem(value: u.id, child: Text(u.name)),
              ],
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(owner?.name ?? l10n.waNobody, style: TextStyle(color: theme.colorScheme.primary)),
                Icon(Icons.arrow_drop_down, color: theme.colorScheme.primary),
              ]),
            ),
          ]),
        ]),
      ),
    );
  }
}
