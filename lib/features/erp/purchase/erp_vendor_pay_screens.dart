import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/latin_digits.dart';
import '../../../core/providers.dart';
import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../kit/erp_record_page.dart';
import '../kit/erp_spec.dart';
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner, showCommandProgress;
import '../sales/erp_quotes.dart' show sendOdooCommand;
import 'erp_po.dart' show PoVendor, poVendorsProvider;
import 'erp_purchase.dart';
import 'erp_vendor_pay.dart';

// Vendor payments on the Odoo TEST copy (2026-12-19): "Pay" on a confirmed
// test bill (Odoo's Register Payment), /erp/purchase/test/payments (list),
// /new (a payment without a bill, "on account"), /:id (page). Odoo keeps
// payments in its audit trail: WPC never takes one back (undo in Odoo).

const _payments = '/erp/purchase/test/payments';

String _dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

double? _parse(String t) => double.tryParse(latinDigits(t).replaceAll(',', '').trim());

String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// The pieces both payment forms share: journal, date, amount, memo.
class _PayFields extends ConsumerWidget {
  const _PayFields({
    super.key,
    required this.companyId,
    required this.currency,
    required this.journalId,
    required this.onJournal,
    required this.date,
    required this.onDate,
    required this.amount,
    required this.memo,
    required this.problems,
    this.due,
    this.onChanged,
  });

  final int? companyId, journalId;
  final String? currency;
  final ValueChanged<int?> onJournal;
  final DateTime date;
  final ValueChanged<DateTime> onDate;
  final TextEditingController amount, memo;
  final List<PayProblem> problems;
  final double? due;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final jv = ref.watch(payJournalsProvider);
    final journals = journalsFor(jv.value ?? const [], companyId, currency: currency);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (jv.isLoading && !jv.hasValue)
        const LinearProgressIndicator()
      else if (jv.hasError)
        Text(l10n.payJournalsFailed, style: TextStyle(color: theme.colorScheme.error))
      else
        DropdownButtonFormField<int>(
          initialValue: journals.any((j) => j.id == journalId) ? journalId : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: '${l10n.payJournal} *',
            border: const OutlineInputBorder(),
            isDense: true,
            errorText: problems.contains(PayProblem.noJournal) ? l10n.payNeedJournal : null,
            helperText: companyId == null ? l10n.payPickCompanyFirst : null,
          ),
          items: [
            for (final j in journals)
              DropdownMenuItem(value: j.id, child: Text([j.name, if (j.currency != null) j.currency!].join(' · '), overflow: TextOverflow.ellipsis)),
          ],
          onChanged: onJournal,
        ),
      const SizedBox(height: 12),
      Wrap(spacing: 12, runSpacing: 12, children: [
        SizedBox(
          width: 180,
          child: InkWell(
            onTap: () async {
              final d = await showDatePicker(
                  context: context, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime.now().add(const Duration(days: 365)));
              if (d != null) onDate(d);
            },
            child: InputDecorator(
              decoration: InputDecoration(labelText: '${l10n.payDate} *', border: const OutlineInputBorder(), isDense: true),
              child: Text(erpDay(context, date)),
            ),
          ),
        ),
        SizedBox(
          width: 200,
          child: TextField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: numberInputFormatters,
            textAlign: TextAlign.end,
            onChanged: (_) => onChanged?.call(),
            decoration: InputDecoration(
              labelText: '${l10n.payAmount} *',
              suffixText: currency ?? 'SAR',
              isDense: true,
              border: const OutlineInputBorder(),
              errorText: problems.contains(PayProblem.noAmount)
                  ? l10n.payNeedAmount
                  : problems.contains(PayProblem.overDue)
                      ? l10n.payOverDue
                      : null,
              helperText: due == null ? null : l10n.payDueHint(erpMoney(context, due!, currency ?? 'SAR')),
            ),
          ),
        ),
      ]),
      const SizedBox(height: 12),
      TextField(
        controller: memo,
        maxLength: 200,
        decoration: InputDecoration(labelText: l10n.payMemo, border: const OutlineInputBorder(), isDense: true),
      ),
    ]);
  }
}

Future<void> _send(BuildContext context, WidgetRef ref, Map<String, Object?> payload, {bool openPayment = true}) async {
  final uid = ref.read(currentUserProvider).value?.id;
  if (uid == null) return;
  final id = await sendOdooCommand(uid, 'payment.create', payload);
  if (!context.mounted) return;
  await showCommandProgress(context, id, onDone: (c) {
    final pid = (c.result['paymentId'] as num?)?.toInt();
    if (openPayment && pid != null && context.mounted) context.pushReplacement('$_payments/$pid');
  });
}

Future<bool> _confirmNoUndo(BuildContext context, String text) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.payConfirmTitle),
      content: Text('$text\n\n${l10n.payNoUndo}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.payConfirm)),
      ],
    ),
  );
  return ok == true;
}

/// Odoo's "Register Payment" on a confirmed test bill.
Future<void> showPayBillDialog(BuildContext context, WidgetRef ref, ErpVendorBill b) async {
  final l10n = AppLocalizations.of(context);
  final amount = TextEditingController(text: _plain(b.residual));
  final memo = TextEditingController(text: b.name);
  var date = DateTime.now();
  int? journalId;
  var tried = false;
  final send = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
      final a = _parse(amount.text);
      final problems = tried ? payProblems(journalId: journalId, amount: a, due: b.residual) : const <PayProblem>[];
      return AlertDialog(
        title: Text(l10n.payBillTitle(b.shownName(l10n.erpDraft))),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${b.vendor} · ${b.company}', style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 12),
              _PayFields(
                companyId: b.companyId,
                currency: b.currency,
                journalId: journalId,
                onJournal: (v) => setState(() => journalId = v),
                date: date,
                onDate: (d) => setState(() => date = d),
                amount: amount,
                memo: memo,
                problems: problems,
                due: b.residual,
                onChanged: () => setState(() {}),
              ),
              if (a != null && a < b.residual - 0.005 && a > 0)
                Text(l10n.payPartial(erpMoney(ctx, b.residual - a, b.currency)), style: Theme.of(ctx).textTheme.bodySmall),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              setState(() => tried = true);
              if (payProblems(journalId: journalId, amount: _parse(amount.text), due: b.residual).isEmpty) Navigator.pop(ctx, true);
            },
            child: Text(l10n.payPay),
          ),
        ],
      );
    }),
  );
  if (send != true || !context.mounted) return;
  final a = _parse(amount.text)!;
  if (!await _confirmNoUndo(context, l10n.payAsk(erpMoney(context, a, b.currency), b.vendor)) || !context.mounted) return;
  await _send(context, ref, {
    'billIds': [b.id],
    'journalId': journalId,
    'date': _dayKey(date),
    'amount': a,
    'memo': memo.text.trim(),
  }, openPayment: false);
}

/// `/erp/purchase/test/payments/new`: a payment without a bill.
class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({super.key});

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _amount = TextEditingController();
  final _memo = TextEditingController();
  DateTime _date = DateTime.now();
  int? _vendorId, _companyId = 1, _journalId;
  String _vendorName = '';
  bool _tried = false;

  @override
  void dispose() {
    _amount.dispose();
    _memo.dispose();
    super.dispose();
  }

  List<PayProblem> get _problems =>
      payProblems(journalId: _journalId, amount: _parse(_amount.text), needsVendor: true, vendorId: _vendorId);

  Future<void> _save() async {
    setState(() => _tried = true);
    if (_problems.isNotEmpty) return;
    final l10n = AppLocalizations.of(context);
    final a = _parse(_amount.text)!;
    if (!await _confirmNoUndo(context, l10n.payAsk(erpMoney(context, a, 'SAR'), _vendorName)) || !mounted) return;
    await _send(context, ref, {
      'partnerId': _vendorId,
      'companyId': _companyId,
      'journalId': _journalId,
      'date': _dayKey(_date),
      'amount': a,
      'memo': _memo.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vendors = ref.watch(poVendorsProvider);
    final problems = _tried ? _problems : const <PayProblem>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.payNewTitle)),
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text(l10n.payOnAccountHint, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Autocomplete<PoVendor>(
              displayStringForOption: (v) => v.name,
              optionsBuilder: (v) {
                final t = v.text.trim();
                if (t.isEmpty) return vendors.take(40);
                return vendors.where((x) => searchHas(x.name, t)).take(40);
              },
              onSelected: (v) => setState(() {
                _vendorId = v.id;
                _vendorName = v.name;
              }),
              fieldViewBuilder: (ctx, controller, focus, onSubmit) => TextField(
                controller: controller,
                focusNode: focus,
                onSubmitted: (_) => onSubmit(),
                decoration: InputDecoration(
                  labelText: '${l10n.erpColVendor} *',
                  prefixIcon: const Icon(Icons.storefront_outlined),
                  border: const OutlineInputBorder(),
                  errorText: problems.contains(PayProblem.noVendor) ? l10n.poNeedVendor : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.quoteCompany, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 1, label: Text(l10n.quoteCompanyWpc)),
                ButtonSegment(value: 4, label: Text(l10n.quoteCompanyServiceCenter)),
              ],
              selected: {?_companyId},
              onSelectionChanged: (s) => setState(() {
                _companyId = s.firstOrNull;
                _journalId = null;
              }),
            ),
            const SizedBox(height: 16),
            _PayFields(
              key: ValueKey('c$_companyId'),
              companyId: _companyId,
              currency: null,
              journalId: _journalId,
              onJournal: (v) => setState(() => _journalId = v),
              date: _date,
              onDate: (d) => setState(() => _date = d),
              amount: _amount,
              memo: _memo,
              problems: problems,
              onChanged: () => setState(() {}),
            ),
          ]),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.icon(onPressed: _save, icon: const Icon(Icons.payments_outlined), label: Text(l10n.payPay)),
            ),
          ),
        ),
      ]),
    );
  }
}

/// `/erp/purchase/test/payments`.
class TestPaymentsScreen extends ConsumerWidget {
  const TestPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(testVendorPaymentsProvider);
    final list = v.value ?? const <ErpVendorPayment>[];
    final canPay = ref.watch(erpAccessProvider).canPayVendors;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.payTestTitle)),
      floatingActionButton: canPay
          ? FloatingActionButton.extended(
              onPressed: () => context.push('$_payments/new'),
              icon: const Icon(Icons.payments_outlined),
              label: Text(l10n.payWithoutBill),
            )
          : null,
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: v.isLoading && !v.hasValue
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.payTestEmpty, textAlign: TextAlign.center)))
                  : ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 88), children: [
                      for (final p in list)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.payments_outlined),
                            title: Text('${p.name} · ${p.vendor}'),
                            subtitle: Text([
                              erpDay(context, p.day),
                              p.journal,
                              p.onAccount ? l10n.payOnAccount : p.billNames.join(', '),
                            ].where((s) => s.isNotEmpty).join(' · ')),
                            trailing: Text(erpMoney(context, p.amount, p.currency), style: Theme.of(context).textTheme.titleSmall),
                            onTap: () => context.push('$_payments/${p.id}'),
                          ),
                        ),
                    ]),
        ),
      ]),
    );
  }
}

String payStateLabel(AppLocalizations l10n, String s) => switch (s) {
      'draft' => l10n.erpDraft,
      'in_process' => l10n.payInProcess,
      'paid' => l10n.payPaid,
      'canceled' || 'cancel' => l10n.odooStateCancelled,
      'rejected' => l10n.payRejected,
      _ => s,
    };

/// `/erp/purchase/test/payments/:id`.
class TestPaymentScreen extends ConsumerWidget {
  const TestPaymentScreen({super.key, required this.paymentId});
  final int paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(testVendorPaymentProvider(paymentId));
    final p = v.value;
    if (p == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    final page = ErpRecordPage(
      logPath: 'erp_test_vendor_payments/${p.id}',
      number: p.name,
      party: p.vendor,
      amount: erpMoney(context, p.amount, p.currency),
      statuses: [
        ErpStatus(payStateLabel(l10n, p.state), p.state == 'paid' ? ErpTone.done : ErpTone.info),
        if (p.onAccount) ErpStatus(l10n.payOnAccount, ErpTone.waiting),
        if (p.gone) ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger),
      ],
      tiles: [
        ErpTile(l10n.payDate, erpDay(context, p.day)),
        ErpTile(l10n.payJournal, p.journal),
        ErpTile(l10n.erpVendorBills, p.billNames.isEmpty ? '—' : p.billNames.join(', ')),
      ],
      actions: [
        for (final (i, id) in p.billIds.indexed)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/purchase/test/bills/$id'),
            icon: const Icon(Icons.description_outlined),
            label: Text(i < p.billNames.length ? p.billNames[i] : '#$id'),
          ),
      ],
      tabs: [
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpColVendor, p.vendor),
            ErpField(l10n.payJournal, p.journal),
            ErpField(l10n.payMethod, p.method),
            ErpField(l10n.payMemo, p.memo),
            ErpField(l10n.odooCompany, p.company),
          ]),
        ),
      ],
    );
    return Column(children: [const TestDatabaseBanner(), Expanded(child: page)]);
  }
}
