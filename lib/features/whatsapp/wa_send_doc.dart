import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../core/ltr_phone.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../clients/client.dart';
import '../clients/clients_repository.dart';
import 'wa_access.dart';
import 'wa_chat.dart';
import 'wa_numbers.dart' show waNumbersProvider;
import 'wa_templates.dart';

/// "Send on WhatsApp" for a quotation, invoice or statement (2026-12-21).
class WaSendDocRequest {
  const WaSendDocRequest({
    required this.key,
    required this.customer,
    required this.values,
    required this.fileName,
    required this.loadPdf,
    this.clientId,
  });

  /// quotation | invoice | statement.
  final String key;

  /// The CRM client (its numbers and salesperson); null = type a number.
  final String? clientId;
  final String customer;

  /// The template's values after the customer's name (e.g. number, date).
  final List<String> values;
  final String fileName;

  /// The PDF; null when Odoo has none.
  final Future<Uint8List?> Function() loadPdf;
}

/// Values in templates are always written the same way (Latin digits).
String waMoney(double v, String currency) =>
    '${NumberFormat('#,##0.00', 'en').format(v)}${currency.isEmpty ? '' : ' $currency'}';
String waDay(DateTime? d) =>
    d == null ? '' : '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}/${d.year}';

/// The button; shown to whoever has a WhatsApp number to send from.
class WaSendDocButton extends ConsumerWidget {
  const WaSendDocButton({super.key, required this.request, this.enabled = true});

  final WaSendDocRequest Function() request;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).value;
    if (!managesWhatsapp(me) &&
        !(ref.watch(waNumbersProvider).value ?? const []).any((n) => writesFromWa(me, n.ownerId))) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: enabled ? () => showWaSendDocDialog(context, request()) : null,
      icon: const Icon(Icons.chat_outlined, color: Color(0xFF1DA851)),
      label: Text(l10n.waSendOnWhatsapp),
    );
  }
}

/// [chat]: opened from a chat (dropped on it): its number and customer are picked.
Future<void> showWaSendDocDialog(BuildContext context, WaSendDocRequest req, {WaChat? chat}) =>
    showDialog<void>(context: context, builder: (_) => _SendDocDialog(req: req, chat: chat));

class _SendDocDialog extends ConsumerStatefulWidget {
  const _SendDocDialog({required this.req, this.chat});

  final WaChat? chat;
  final WaSendDocRequest req;

  @override
  ConsumerState<_SendDocDialog> createState() => _SendDocDialogState();
}

class _SendDocDialogState extends ConsumerState<_SendDocDialog> {
  late String? _to = widget.chat?.waId; // waId picked from the client's numbers; '' = typed
  final _typed = TextEditingController();
  final _name = TextEditingController();
  late final List<TextEditingController> _values =
      [for (final v in widget.req.values) TextEditingController(text: v)];
  late String? _from = widget.chat?.phoneNumberId;
  String? _lang;
  bool _sending = false;
  String _error = '';

  @override
  void dispose() {
    _typed.dispose();
    _name.dispose();
    for (final c in _values) {
      c.dispose();
    }
    super.dispose();
  }

  /// The greeting WPC filled in (a typed one is kept).
  String _autoName = '';

  /// Who has the chosen number, else the main contact person, else the customer.
  String _greet(Client? client) {
    if (client == null) return widget.req.customer;
    final person = _to == null || _to!.isEmpty ? '' : waPersonOf(_to!, client);
    if (person.isNotEmpty) return person;
    return client.contactPerson.trim().isNotEmpty ? client.contactPerson.trim() : widget.req.customer;
  }

  String get _toId => _to == null || _to!.isEmpty ? waIdFromPhone(_typed.text) : _to!;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final req = widget.req;
    final infoV = ref.watch(waTemplatesProvider);
    final clients = ref.watch(allClientsProvider).value ?? const <Client>[];
    final client = req.clientId == null ? null : clients.where((c) => c.id == req.clientId).firstOrNull;
    final me = ref.watch(currentUserProvider).value;
    final chatTo = widget.chat?.waId;
    final known = client == null ? const <({String waId, String label})>[] : clientWaNumbers(client);
    final numbers = [
      // The chat's number, also when the client has it written another way.
      if (chatTo != null && !known.any((n) => n.waId == chatTo)) (waId: chatTo, label: ltrPhone('+$chatTo')),
      ...known,
    ];
    _to ??= numbers.isEmpty ? '' : numbers.first.waId;
    if (_name.text.isEmpty && _lang == null) {
      _name.text = _autoName = _greet(client);
    }
    _lang ??= guessWaLang('${_name.text} ${req.customer}');

    final info = infoV.value;
    final def = info?.def(req.key);
    final ready = info != null && def != null && info.numbers.isNotEmpty;
    WaNumberInfo? from;
    var open = false;
    var state = const WaTemplateState();
    final to = _toId;
    if (ready) {
      // Default sender: the client's salesperson's number, else mine, else the first.
      _from ??= (info.numbers.where((n) => n.ownerId != null && n.ownerId == client?.assignedTo).firstOrNull ??
              info.numbers.where((n) => n.ownerId == me?.id).firstOrNull ??
              info.numbers.first)
          .phoneNumberId;
      from = info.numbers.firstWhere((n) => n.phoneNumberId == _from, orElse: () => info.numbers.first);
      final chat = (ref.watch(waChatsProvider).value ?? const <WaChat>[])
          .where((c) => c.id == '${from!.phoneNumberId}_$to')
          .firstOrNull;
      open = chat?.windowOpen(DateTime.now()) ?? false;
      state = info.stateFor(from.wabaId, def.name, _lang!);
    }
    final canSend = ready && to.isNotEmpty && (open || state.approved) && !_sending;

    Widget content() {
      if (infoV.isLoading && info == null) {
        return const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()));
      }
      if (infoV.hasError && info == null) return Text(l10n.waActionFailed('${infoV.error}'));
      if (!ready) return Text(l10n.waNoNumbersYet);
      final values = [_name.text, for (final c in _values) c.text];
      final paramLabels = def.params.skip(1).toList();
      return SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(l10n.waSendTo, style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final n in numbers)
              ChoiceChip(label: Text(n.label), selected: _to == n.waId, onSelected: (_) => setState(() {
                _to = n.waId;
                // The greeting follows the person, unless it was typed.
                if (_name.text == _autoName) _name.text = _autoName = _greet(client);
              })),
            ChoiceChip(label: Text(l10n.waOtherNumber), selected: _to == '', onSelected: (_) => setState(() => _to = '')),
          ]),
          if (_to == '')
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: TextField(
                controller: _typed,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: l10n.waPhoneNumber,
                  helperText: l10n.waPhoneHint,
                  errorText: _typed.text.isNotEmpty && to.isEmpty ? l10n.waPhoneBad : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: from!.phoneNumberId,
                isExpanded: true,
                decoration: InputDecoration(isDense: true, labelText: l10n.waSendFrom),
                items: [
                  for (final n in info.numbers)
                    DropdownMenuItem(value: n.phoneNumberId, child: Text(n.label, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _from = v),
              ),
            ),
            const SizedBox(width: 12),
            SegmentedButton<String>(
              segments: const [ButtonSegment(value: 'en', label: Text('English')), ButtonSegment(value: 'ar', label: Text('عربي'))],
              selected: {_lang!},
              onSelectionChanged: (s) => setState(() => _lang = s.first),
            ),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: InputDecoration(isDense: true, labelText: l10n.waGreetName),
            onChanged: (_) => setState(() {}),
          ),
          for (var i = 0; i < _values.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextField(
                controller: _values[i],
                decoration: InputDecoration(isDense: true, labelText: waParamLabel(l10n, paramLabels[i])),
                onChanged: (_) => setState(() {}),
              ),
            ),
          const SizedBox(height: 12),
          // What the customer gets.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFD9FDD3), borderRadius: BorderRadius.circular(8)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.picture_as_pdf, color: Colors.red, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(req.fileName, overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 6),
              Directionality(
                textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                child: Text(def.fill(_lang!, values), style: const TextStyle(color: Colors.black87)),
              ),
              if (!open) ...[
                const SizedBox(height: 4),
                Text(def.footer, style: const TextStyle(color: Colors.black45, fontSize: 12)),
              ],
            ]),
          ),
          const SizedBox(height: 8),
          _WindowLine(open: open, state: state, langName: _lang == 'ar' ? 'عربي' : 'English'),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(_error, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ]),
      );
    }

    return AlertDialog(
      title: Text(l10n.waSendDocTitle),
      content: SizedBox(width: 520, child: content()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1DA851)),
          onPressed: canSend ? () => _send(from!.phoneNumberId) : null,
          icon: _sending
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.send),
          label: Text(l10n.waSend),
        ),
      ],
    );
  }

  Future<void> _send(String fromId) async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _sending = true;
      _error = '';
    });
    try {
      final pdf = await widget.req.loadPdf();
      if (pdf == null) {
        setState(() => _error = l10n.odooNoPdfYet);
        return;
      }
      final r = await sendWaTemplate(
        phoneNumberId: fromId,
        to: _toId,
        key: widget.req.key,
        lang: _lang!,
        params: [_name.text, for (final c in _values) c.text],
        pdf: pdf,
        fileName: widget.req.fileName,
        clientId: widget.req.clientId,
      );
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(
        content: Text(r.template ? l10n.waSentAsTemplate : l10n.waSentAsMessage),
        action: widget.chat?.id == r.chatId
            ? null
            : SnackBarAction(label: l10n.waOpenChat, onPressed: () => router.push('/whatsapp?chat=${r.chatId}')),
      ));
    } on WaTemplateNotApproved {
      if (mounted) setState(() => _error = l10n.waTemplateNotApprovedYet);
    } on FirebaseFunctionsException catch (e) {
      if (mounted) setState(() => _error = l10n.waActionFailed(e.message ?? e.code));
    } catch (e) {
      if (mounted) setState(() => _error = l10n.waActionFailed('$e'));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}

/// Free message (window open) / template (approved) / can't (not approved).
class _WindowLine extends StatelessWidget {
  const _WindowLine({required this.open, required this.state, required this.langName});

  final bool open;
  final WaTemplateState state;
  final String langName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, color, text) = open
        ? (Icons.check_circle_outline, Colors.green.shade700, l10n.waGoesAsMessage)
        : state.approved
            ? (Icons.verified_outlined, Colors.blue.shade700, l10n.waGoesAsTemplate)
            : (Icons.block, Colors.red.shade700, l10n.waTemplateNotReady(langName, waStatusLabel(l10n, state)));
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 13))),
    ]);
  }
}

String waParamLabel(AppLocalizations l10n, String p) => switch (p) {
      'customer' => l10n.waGreetName,
      'number' => l10n.waParamNumber,
      'validUntil' => l10n.waParamValidUntil,
      'date' => l10n.waParamDate,
      'amount' => l10n.waParamAmount,
      'balance' => l10n.waParamBalance,
      'message' => l10n.waParamMessage,
      _ => p,
    };

String waStatusLabel(AppLocalizations l10n, WaTemplateState s) => s.status.isEmpty
    ? l10n.waTplNotCreated
    : s.approved
        ? l10n.waTplApproved
        : s.pending
            ? l10n.waTplPending
            : s.rejected
                ? l10n.waTplRejected
                : s.status;
