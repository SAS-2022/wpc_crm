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
import '../kit/erp_table.dart';
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner, showCommandProgress;
import '../sales/erp_quotes.dart' show sendOdooCommand;
import '../sales/erp_sales.dart' show ErpDelivery;
import 'erp_bills.dart' show testBillsProvider;
import 'erp_landed.dart';
import 'erp_po.dart' show erpTestVendorBillProvider;
import 'erp_purchase.dart';
import 'erp_purchase_repository.dart' show erpReceiptsProvider;
import 'erp_receive.dart' show receivedTestReceiptsProvider;

// Landed costs on the Odoo TEST copy (2026-12-19): /erp/purchase/test/landed
// (test bills waiting for one + the landed costs made), /new?bill= (from a
// confirmed test bill with landed-cost lines, like Odoo's "Create Landed
// Costs"), /:id (page: Edit / Validate / Cancel), /:id/edit (drafts).

const _landed = '/erp/purchase/test/landed';

String _dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

double? _parse(String t) => double.tryParse(latinDigits(t).replaceAll(',', '').trim());

String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// `/erp/purchase/test/landed`.
class TestLandedListScreen extends ConsumerWidget {
  const TestLandedListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final costs = ref.watch(testLandedCostsProvider);
    final waiting = billsWaitingForLanded(ref.watch(testBillsProvider).value ?? const []);
    final canLand = ref.watch(erpAccessProvider).canLand;
    final list = costs.value ?? const <ErpLandedCost>[];
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.landedTestTitle)),
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: costs.isLoading && !costs.hasValue
              ? const Center(child: CircularProgressIndicator())
              : ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 24), children: [
                  Text(l10n.landedHowItWorks, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  if (waiting.isNotEmpty) ...[
                    Text(l10n.landedWaitingBills(waiting.length), style: theme.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    for (final b in waiting)
                      Card(
                        child: ListTile(
                          leading: Icon(Icons.local_shipping_outlined, color: Colors.orange.shade800),
                          title: Text('${b.shownName(l10n.erpDraft)} · ${b.vendor}'),
                          subtitle: Text([erpDay(context, b.day), l10n.landedOnBill(erpMoney(context, b.landedAmount, b.currency))].join(' · ')),
                          trailing: canLand
                              ? FilledButton.tonal(onPressed: () => context.push('$_landed/new?bill=${b.id}'), child: Text(l10n.landedCreate))
                              : null,
                          onTap: () => context.push('/erp/purchase/test/bills/${b.id}'),
                        ),
                      ),
                    const SizedBox(height: 12),
                  ],
                  Text(l10n.landedMade(list.length), style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  if (list.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(l10n.landedTestEmpty, textAlign: TextAlign.center)),
                  for (final c in list)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.price_change_outlined),
                        title: Text([c.name, if (c.billName.isNotEmpty) c.billName].join(' · ')),
                        subtitle: Text([
                          erpDay(context, c.day),
                          landedStateLabel(l10n, c.state),
                          if (c.receiptNames.isNotEmpty) c.receiptNames.join(', '),
                        ].join(' · ')),
                        trailing: Text(erpMoney(context, c.amount, 'SAR'), style: theme.textTheme.titleSmall),
                        onTap: () => context.push('$_landed/${c.id}'),
                      ),
                    ),
                ]),
        ),
      ]),
    );
  }
}

// --- Form ---------------------------------------------------------------------------------------

class _Line {
  _Line(this.line)
      : amount = TextEditingController(text: _plain(line.amount)),
        split = landedSplits.contains(line.split) ? line.split : 'by_current_cost_price';
  final ErpLandedCostLine line;
  final TextEditingController amount;
  String split;
}

/// `/erp/purchase/test/landed/new?bill=` and `/:id/edit`.
class LandedFormScreen extends ConsumerStatefulWidget {
  const LandedFormScreen({super.key, this.billId, this.landedId});
  final int? billId, landedId;

  @override
  ConsumerState<LandedFormScreen> createState() => _LandedFormScreenState();
}

class _LandedFormScreenState extends ConsumerState<LandedFormScreen> {
  final _description = TextEditingController();
  final _search = TextEditingController();
  DateTime _date = DateTime.now();
  final _picked = <int>{};
  List<_Line> _lines = [];
  bool _loaded = false, _tried = false, _busy = false;

  bool get _editing => widget.landedId != null;

  @override
  void dispose() {
    _description.dispose();
    _search.dispose();
    for (final l in _lines) {
      l.amount.dispose();
    }
    super.dispose();
  }

  void _load(ErpLandedCost? c) {
    if (_loaded) return;
    _loaded = true;
    if (c == null) return;
    _date = c.day ?? _date;
    _description.text = c.description;
    _picked.addAll(c.receiptIds);
    _lines = [for (final l in c.lines) if (l.id != null) _Line(l)];
  }

  Future<void> _save(ErpLandedCost? cost) async {
    setState(() => _tried = true);
    final amounts = [for (final l in _lines) _parse(l.amount.text)];
    if (landedProblems(receiptIds: _picked, amounts: amounts).isNotEmpty) return;
    final uid = ref.read(currentUserProvider).value?.id;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final payload = <String, Object?>{
        'date': _dayKey(_date),
        'description': _description.text.trim(),
        'receiptIds': _picked.toList(),
        if (_editing) ...{
          'landedId': widget.landedId,
          'baseWriteDate': cost?.writeDate,
          'lines': [
            for (final (i, l) in _lines.indexed) {'lineId': l.line.id, 'amount': amounts[i], 'split': l.split},
          ],
        } else
          'billId': widget.billId,
      };
      final id = await sendOdooCommand(uid, _editing ? 'landed.update' : 'landed.create', payload);
      if (!mounted) return;
      await showCommandProgress(context, id, onDone: (c) {
        final landedId = (c.result['landedId'] as num?)?.toInt();
        final err = c.result['computeError'];
        if (err is String && err.isNotEmpty && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).landedComputeFailed(err))));
        }
        if (landedId != null && mounted) context.pushReplacement('$_landed/$landedId');
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final costV = _editing ? ref.watch(testLandedCostProvider(widget.landedId!)) : null;
    final billV = widget.billId != null ? ref.watch(erpTestVendorBillProvider(widget.billId!)) : null;
    final cost = costV?.value;
    final bill = billV?.value;
    if ((costV?.isLoading ?? false) && cost == null || (billV?.isLoading ?? false) && bill == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_editing && cost == null || !_editing && bill == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.erpNotFound)));
    }
    _load(cost);
    final companyId = cost?.companyId ?? bill?.companyId;
    final poNames = cost?.poNames ?? bill?.poNames ?? const <String>[];
    final options = landedReceiptOptions(
      ref.watch(erpReceiptsProvider).value ?? const [],
      ref.watch(receivedTestReceiptsProvider).value ?? const [],
      companyId: companyId,
      poNames: poNames,
    );
    final q = _search.text.trim();
    final shown = [
      for (final r in options)
        if (_picked.contains(r.id) || q.isEmpty || searchHas('${r.name} ${r.origin} ${r.purchaseName} ${r.customer} ${r.contact} ${r.products}', q)) r,
    ];
    final amounts = [for (final l in _lines) _parse(l.amount.text)];
    final problems = _tried ? landedProblems(receiptIds: _picked, amounts: amounts) : const <LandedProblem>[];

    Widget receiptTile(ErpDelivery r) => CheckboxListTile(
          dense: true,
          value: _picked.contains(r.id),
          onChanged: (v) => setState(() => v == true ? _picked.add(r.id) : _picked.remove(r.id)),
          title: Text([r.name, if (r.purchaseName.isNotEmpty) r.purchaseName else if (r.origin.isNotEmpty) r.origin].join(' · ')),
          subtitle: Text([
            r.customer.isNotEmpty ? r.customer : r.contact,
            r.warehouse,
            if (r.doneAt != null) l10n.landedReceivedOn(erpDay(context, r.doneAt)),
          ].where((s) => s.isNotEmpty).join(' · ')),
        );

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l10n.landedEditTitle(cost!.name) : l10n.landedNewTitle(bill!.shownName(l10n.erpDraft)))),
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            if (bill != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text('${bill.shownName(l10n.erpDraft)} · ${bill.vendor}'),
                  subtitle: Text(l10n.landedOnBill(erpMoney(context, bill.landedAmount, bill.currency))),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: 200,
                child: InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                        context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime.now().add(const Duration(days: 365)));
                    if (d != null) setState(() => _date = d);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(labelText: '${l10n.odooColDate} *', border: const OutlineInputBorder(), isDense: true),
                    child: Text(erpDay(context, _date)),
                  ),
                ),
              ),
              SizedBox(
                width: 420,
                child: TextField(
                  controller: _description,
                  maxLength: 500,
                  decoration: InputDecoration(labelText: l10n.erpFieldDescription, border: const OutlineInputBorder(), isDense: true),
                ),
              ),
            ]),
            if (_lines.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l10n.erpTabCosts, style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              for (final (i, l) in _lines.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    SizedBox(width: 260, child: Text(l.line.name, style: theme.textTheme.bodyMedium)),
                    SizedBox(
                      width: 150,
                      child: TextField(
                        controller: l.amount,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: numberInputFormatters,
                        textAlign: TextAlign.end,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          suffixText: 'SAR',
                          border: const OutlineInputBorder(),
                          enabledBorder: _tried && (amounts[i] == null || amounts[i]! < 0)
                              ? OutlineInputBorder(borderSide: BorderSide(color: theme.colorScheme.error))
                              : null,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<String>(
                        initialValue: l.split,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l10n.landedSplitLabel, isDense: true, border: const OutlineInputBorder()),
                        items: [for (final s in landedSplits) DropdownMenuItem(value: s, child: Text(landedSplitLabel(l10n, s)))],
                        onChanged: (v) => setState(() => l.split = v ?? l.split),
                      ),
                    ),
                  ]),
                ),
              if (problems.contains(LandedProblem.badAmount))
                Text(l10n.landedNeedAmounts, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 12),
            Text(l10n.landedReceiptsTitle(_picked.length), style: theme.textTheme.titleSmall),
            Text(l10n.landedReceiptsHint, style: theme.textTheme.bodySmall),
            if (problems.contains(LandedProblem.noReceipts))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.landedNeedReceipts, style: TextStyle(color: theme.colorScheme.error)),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.landedReceiptSearch,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 4),
            if (shown.isEmpty) Padding(padding: const EdgeInsets.all(12), child: Text(l10n.landedNoReceipts)),
            for (final r in shown.take(60)) receiptTile(r),
            if (shown.length > 60) Padding(padding: const EdgeInsets.all(8), child: Text(l10n.landedMoreReceipts(shown.length - 60))),
          ]),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.icon(
                onPressed: _busy ? null : () => _save(cost),
                icon: const Icon(Icons.save_outlined),
                label: Text(_editing ? l10n.landedSaveCompute : l10n.landedCreateCompute),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

// --- Page ---------------------------------------------------------------------------------------

/// `/erp/purchase/test/landed/:id`.
class TestLandedScreen extends ConsumerWidget {
  const TestLandedScreen({super.key, required this.landedId});
  final int landedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(testLandedCostProvider(landedId));
    final c = v.value;
    if (c == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(l10n.erpNotFound)));
    }
    final values = ref.watch(testLandedValuesProvider(landedId)).value ?? const {};
    final testReceipts = {for (final r in ref.watch(receivedTestReceiptsProvider).value ?? const <ErpDelivery>[]) r.id};
    final canLand = ref.watch(erpAccessProvider).canLand;
    final can = landedActions(c);

    Future<void> run(String kind, String ask) async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(ask),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.quoteYes)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      final uid = ref.read(currentUserProvider).value?.id;
      if (uid == null) return;
      final id = await sendOdooCommand(uid, kind, {'landedId': c.id, 'baseWriteDate': c.writeDate});
      if (context.mounted) await showCommandProgress(context, id);
    }

    final products = [...c.adjustments]..sort((a, b) => b.added.compareTo(a.added));
    final page = ErpRecordPage(
      logPath: 'erp_test_landed_costs/${c.id}',
      number: c.name,
      party: [c.billName, ...c.costTypes].where((s) => s.isNotEmpty).join(' · '),
      amount: erpMoney(context, c.amount, 'SAR'),
      stages: [ErpStage('draft', l10n.erpDraft), ErpStage('done', l10n.landedPosted)],
      stage: c.isCancelled ? null : c.state,
      statuses: [
        if (c.isCancelled) ErpStatus(l10n.odooStateCancelled, ErpTone.danger),
        if (c.isDraft && !c.computed) ErpStatus(l10n.landedNotComputed, ErpTone.waiting),
        if (c.gone) ErpStatus(l10n.erpGoneFromOdoo, ErpTone.danger),
      ],
      tiles: [
        ErpTile(l10n.odooColDate, erpDay(context, c.day)),
        ErpTile(l10n.erpReceipts, c.receiptNames.isEmpty ? '—' : c.receiptNames.join(', ')),
        ErpTile(l10n.erpPurchaseOrders, c.poNames.isEmpty ? '—' : c.poNames.join(', ')),
      ],
      actions: [
        if (canLand && can.edit)
          OutlinedButton.icon(
            onPressed: () => context.push('$_landed/${c.id}/edit'),
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.edit),
          ),
        if (canLand && can.validate)
          FilledButton.icon(
            onPressed: () => run('landed.validate', l10n.landedValidateAsk),
            icon: const Icon(Icons.check),
            label: Text(l10n.landedValidate),
          ),
        if (canLand && can.cancel)
          OutlinedButton.icon(
            onPressed: () => run('landed.cancel', l10n.landedCancelAsk),
            icon: const Icon(Icons.cancel_outlined),
            label: Text(l10n.cancel),
          ),
        if (c.billId != null)
          OutlinedButton.icon(
            onPressed: () => context.push('/erp/purchase/test/bills/${c.billId}'),
            icon: const Icon(Icons.description_outlined),
            label: Text(l10n.erpOpenBill),
          ),
        for (final (i, id) in c.receiptIds.indexed)
          OutlinedButton.icon(
            onPressed: () => context.push(testReceipts.contains(id) ? '/erp/purchase/test/receipts/$id' : '/erp/purchase/receipts/$id'),
            icon: const Icon(Icons.move_to_inbox_outlined),
            label: Text(i < c.receiptNames.length ? c.receiptNames[i] : '#$id'),
          ),
      ],
      tabs: [
        ErpRecordTab(
          l10n.erpTabCosts,
          ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            ErpTable<ErpLandedCostLine>(
              columns: [
                ErpColumn(id: 'cost', label: l10n.landedColCost, value: (l) => l.name),
                ErpColumn(id: 'split', label: l10n.landedSplitLabel, value: (l) => landedSplitLabel(l10n, l.split), width: 180),
                ErpColumn(id: 'amount', label: l10n.odooColTotalValue, value: (l) => l.amount, kind: ErpKind.money, width: 140, total: true, bold: true),
              ],
              rows: c.lines,
              totalsOf: c.lines,
              totalLabel: l10n.erpTotal,
            ),
          ]),
        ),
        ErpRecordTab(
          '${l10n.landedTabProducts} (${products.length})',
          products.isEmpty
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.landedNoSplitYet, textAlign: TextAlign.center)))
              : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                  ErpTable<ErpLandedAdjustment>(
                    columns: [
                      ErpColumn(id: 'product', label: l10n.odooColItem, value: (a) => a.product),
                      ErpColumn(id: 'qty', label: l10n.odooColQty, value: (a) => a.qty, kind: ErpKind.qty, width: 110),
                      if (values.isNotEmpty)
                        ErpColumn(id: 'former', label: l10n.landedColBefore, value: (a) => values[a.productId]?.former ?? 0,
                            kind: ErpKind.money, width: 140, total: true),
                      ErpColumn(id: 'added', label: l10n.landedColAdded, value: (a) => a.added, kind: ErpKind.money, width: 140, total: true, bold: true),
                      if (values.isNotEmpty)
                        ErpColumn(id: 'final', label: l10n.landedColAfter, value: (a) => values[a.productId]?.finalValue ?? 0,
                            kind: ErpKind.money, width: 140, total: true),
                    ],
                    rows: products,
                    totalsOf: products,
                    totalLabel: l10n.erpTotal,
                  ),
                ]),
        ),
        ErpRecordTab(
          l10n.erpTabDetails,
          ErpFieldList([
            ErpField(l10n.erpColBill, c.billName),
            ErpField(l10n.erpFieldDescription, c.description),
            ErpField(l10n.odooCompany, c.company),
          ]),
        ),
      ],
    );
    return Column(children: [const TestDatabaseBanner(), Expanded(child: page)]);
  }
}
