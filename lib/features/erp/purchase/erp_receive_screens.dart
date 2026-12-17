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
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner, showCommandProgress;
import '../sales/erp_quotes.dart' show OdooCommand, sendOdooCommand;
import '../sales/erp_sales.dart';
import 'erp_receive.dart';

// Receive goods (2026-12-17): list of open receipts + the receive page.
// Phones and web; warehouse supervisors validate, Purchasing / Stock "all"
// may look. Odoo TEST copy for now.

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

String _qty(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

/// `/erp/purchase/receive`: the open receipts of the test copy.
class ReceiveListScreen extends ConsumerStatefulWidget {
  const ReceiveListScreen({super.key});

  @override
  ConsumerState<ReceiveListScreen> createState() => _ReceiveListState();
}

class _ReceiveListState extends ConsumerState<ReceiveListScreen> {
  final _search = TextEditingController();
  String? _warehouse;

  /// false = to receive, true = received (last 30 days; return goods from there).
  bool _received = false;
  bool _busy = false;
  String? _error;
  DateTime? _readAt;

  @override
  void initState() {
    super.initState();
    _read(false);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _read(bool refresh) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await refreshOpenTestReceipts(refresh: refresh);
      _readAt = DateTime.now();
    } catch (e) {
      _error = '$e';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final open = ref.watch(openTestReceiptsProvider).value ?? const <ErpDelivery>[];
    final received = ref.watch(receivedTestReceiptsProvider).value ?? const <ErpDelivery>[];
    final all = _received ? received : [for (final r in open) if (!r.isReturn) r];
    final warehouses = {for (final r in all) if (r.warehouse.isNotEmpty) r.warehouse}.toList()..sort();
    final q = _search.text.trim();
    final rows = [
      for (final r in all)
        if ((_warehouse == null || r.warehouse == _warehouse) &&
            (q.isEmpty || searchHas('${r.name} ${r.customer} ${r.contact} ${r.purchaseName} ${r.origin} ${r.products}', q)))
          r,
    ];
    final today = _today();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.receiveTitle),
        actions: [
          IconButton(
            tooltip: l10n.receiveCheck,
            onPressed: _busy ? null : () => _read(true),
            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(children: [
        const TestDatabaseBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.receiveToReceive(open.where((r) => !r.isReturn).length))),
              ButtonSegment(value: true, label: Text(l10n.receiveReceivedTab(received.length))),
            ],
            selected: {_received},
            showSelectedIcon: false,
            onSelectionChanged: (v) => setState(() {
              _received = v.first;
              _warehouse = null;
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.receiveSearch,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        if (warehouses.length > 1)
          SizedBox(
            height: 44,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              for (final w in warehouses)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: FilterChip(
                    label: Text('$w (${all.where((r) => r.warehouse == w).length})'),
                    selected: _warehouse == w,
                    onSelected: (on) => setState(() => _warehouse = on ? w : null),
                  ),
                ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              _error != null
                  ? l10n.odooFailed(_error!)
                  : _busy
                      ? l10n.receiveChecking
                      : _readAt == null
                          ? ''
                          : l10n.receiveChecked(DateFormat.Hm().format(_readAt!)),
              style: theme.textTheme.bodySmall?.copyWith(color: _error != null ? theme.colorScheme.error : null),
            ),
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? Center(child: Text(_busy ? '' : _received ? l10n.receiveNoneReceived : l10n.receiveEmpty))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                  itemCount: rows.length,
                  itemBuilder: (context, i) {
                    final r = rows[i];
                    return Card(
                      child: ListTile(
                        title: Text(r.customer.isNotEmpty ? r.customer : r.contact, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text([
                          r.name,
                          if (r.purchaseName.isNotEmpty) r.purchaseName.split(' (').first,
                          r.warehouse,
                          l10n.receiveLines(r.moveCount),
                          if (_received && r.doneAt != null) erpDay(context, r.doneAt)
                          else if (r.scheduled != null) erpDay(context, r.scheduled),
                        ].where((x) => x.isNotEmpty).join(' · ')),
                        trailing: Wrap(spacing: 4, children: [for (final s in deliveryStatuses(l10n, r, today)) ErpPill(s)]),
                        onTap: () => context.push('/erp/purchase/receive/${r.id}'),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

/// `/erp/purchase/receive/:id`: enter what arrived and validate.
class ReceiveScreen extends ConsumerStatefulWidget {
  const ReceiveScreen({super.key, required this.receiptId});
  final int receiptId;

  @override
  ConsumerState<ReceiveScreen> createState() => _ReceiveState();
}

class _ReceiveState extends ConsumerState<ReceiveScreen> {
  final _boxes = <int, TextEditingController>{};
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _boxes.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// One box per move, starting at the ordered quantity (all arrived).
  TextEditingController _box(ErpDeliveryMove m) =>
      _boxes.putIfAbsent(m.id!, () => TextEditingController(text: _qty(m.done > 0 ? m.done : m.demand)));

  Map<int, double> _typed() => {
        for (final e in _boxes.entries) e.key: ?double.tryParse(latinDigits(e.value.text).trim().replaceAll(',', '.')),
      };

  Future<bool?> _ask(String title, String body, List<(String, Object?)> options) => showDialog<bool?>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: SizedBox(width: 420, child: Text(body)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(ctx).cancel)),
            for (final (label, value) in options)
              value == true
                  ? FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(label))
                  : OutlinedButton(onPressed: () => Navigator.pop(ctx, value as bool?), child: Text(label)),
          ],
        ),
      );

  Future<void> _validate(ErpDelivery d) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final moves = [for (final m in d.moves) if (m.id != null) m];
    final typed = _typed();
    final check = receiveCheck(moves, typed);
    if (check.empty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.receiveEnterQty)));
      return;
    }
    if (check.over) {
      final ok = await _ask(l10n.receiveOverTitle, l10n.receiveOverBody, [(l10n.receiveAnyway, true)]);
      if (ok != true || !mounted) return;
    }
    // Ask each time (user): does the rest still come?
    var backorder = false;
    if (check.short) {
      final choice = await _ask(l10n.receiveShortTitle, l10n.receiveShortBody, [
        (l10n.receiveNoBackorder, false),
        (l10n.receiveBackorder, true),
      ]);
      if (choice == null || !mounted) return;
      backorder = choice;
    }
    final uid = ref.read(currentUserProvider).value?.id;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final id = await sendOdooCommand(uid, 'receipt.validate', {
        'pickingId': d.id,
        'baseWriteDate': d.writeDate,
        'lines': receiveLines(moves, typed),
        'backorder': backorder,
      });
      if (!mounted) return;
      OdooCommand? done;
      await showCommandProgress(context, id, onDone: (c) => done = c);
      final c = done;
      if (c == null || !mounted) return;
      final back = '${c.result['backorderName'] ?? ''}';
      messenger.showSnackBar(SnackBar(
        content: Text(back.isEmpty ? l10n.receiveDone(d.name) : l10n.receiveDoneBackorder(d.name, back)),
      ));
      context.go('/erp/purchase/receive');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = ref.watch(testReceiptProvider(widget.receiptId));
    final d = v.value;
    if (d == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(v.hasError ? l10n.odooFailed('${v.error}') : l10n.erpNotFound)),
      );
    }
    final canReceive = ref.watch(erpAccessProvider).canReceive;
    final open = openReceiptStates.contains(d.state);
    final editable = open && canReceive && !_busy;
    final today = _today();
    final moves = [for (final m in d.moves) if (m.id != null) m];
    final typed = _typed();

    Widget moveCard(ErpDeliveryMove m) {
      final box = _box(m);
      final got = typed[m.id] ?? 0;
      final tone = got < m.demand - 1e-9
          ? Colors.orange.shade800
          : got > m.demand + 1e-9
              ? theme.colorScheme.error
              : Colors.green.shade700;
      return Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            if ([m.ref, m.decorCode].any((x) => x.isNotEmpty))
              Text([m.ref, m.decorCode].where((x) => x.isNotEmpty).join(' · '), style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text(l10n.receiveOrdered(_qty(m.demand), m.uom))),
              if (open) ...[
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: box,
                    enabled: editable,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: numberInputFormatters,
                    textAlign: TextAlign.end,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: l10n.receiveReceived,
                      suffixText: m.uom,
                      border: const OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: tone)),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.receiveAllOfIt,
                  onPressed: editable ? () => setState(() => box.text = _qty(m.demand)) : null,
                  icon: const Icon(Icons.done_all),
                ),
              ] else
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(d.isReturn ? l10n.returnSent(_qty(m.done), m.uom) : l10n.receiveGot(_qty(m.done), m.uom),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (m.returned > 0)
                    Text(l10n.returnReturnedQty(_qty(m.returned), m.uom), style: TextStyle(color: Colors.orange.shade800)),
                ]),
            ]),
          ]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(d.name)),
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 24), children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(d.customer.isNotEmpty ? d.customer : d.contact, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text([
                    if (d.purchaseName.isNotEmpty) d.purchaseName,
                    d.warehouse,
                    if (d.scheduled != null) l10n.receiveExpected(erpDay(context, d.scheduled)),
                  ].where((x) => x.isNotEmpty).join(' · ')),
                  trailing: Wrap(spacing: 4, children: [for (final s in deliveryStatuses(l10n, d, today)) ErpPill(s)]),
                ),
                if (d.isReturn)
                  Card(
                    color: Colors.orange.shade50,
                    child: ListTile(
                      leading: Icon(Icons.assignment_return_outlined, color: Colors.orange.shade800),
                      title: Text(l10n.returnOfReceipt(d.returnOf)),
                      subtitle: Text([
                        if (d.returnReason.isNotEmpty) returnReasonLabel(l10n, d.returnReason),
                        d.returnNote,
                        if (d.doneAt != null) erpDay(context, d.doneAt),
                      ].where((x) => x.isNotEmpty).join(' · ')),
                      onTap: d.returnOfId == null ? null : () => context.push('/erp/purchase/receive/${d.returnOfId}'),
                    ),
                  )
                else if (!open)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l10n.receiveNotOpen(deliveryStateLabel(l10n, d.state))),
                  )
                else if (!canReceive)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l10n.receiveViewOnly, style: TextStyle(color: theme.colorScheme.error)),
                  )
                else
                  Wrap(spacing: 8, children: [
                    TextButton.icon(
                      onPressed: editable ? () => setState(() => [for (final m in moves) _box(m).text = _qty(m.demand)]) : null,
                      icon: const Icon(Icons.done_all),
                      label: Text(l10n.receiveFillAll),
                    ),
                    TextButton.icon(
                      onPressed: editable ? () => setState(() => [for (final m in moves) _box(m).text = '']) : null,
                      icon: const Icon(Icons.clear_all),
                      label: Text(l10n.receiveClearAll),
                    ),
                  ]),
                for (final m in moves) moveCard(m),
                if (d.isDone && !d.isReturn) _ReturnsOf(receipt: d, canReturn: canReceive),
                if (d.purchaseId != null && d.testOrderId != null && ref.watch(erpAccessProvider).canPurchase)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => context.push('/erp/purchase/test/${d.purchaseId}'),
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: Text(l10n.erpOpenOrder(d.purchaseName.split(' (').first)),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ]),
      bottomNavigationBar: canReceive && canReturnSome(d)
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/erp/purchase/receive/${d.id}/return'),
                  icon: const Icon(Icons.assignment_return_outlined),
                  label: Text(l10n.returnToVendor),
                ),
              ),
            )
          : open && canReceive
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: FilledButton.icon(
                  onPressed: editable ? () => _validate(d) : null,
                  icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check),
                  label: Text(l10n.receiveValidate),
                ),
              ),
            )
          : null,
    );
  }
}


String returnReasonLabel(AppLocalizations l10n, String r) => switch (r) {
      'damaged' => l10n.returnReasonDamaged,
      'wrongItem' => l10n.returnReasonWrongItem,
      'extra' => l10n.returnReasonExtra,
      'quality' => l10n.returnReasonQuality,
      'other' => l10n.returnReasonOther,
      _ => r,
    };

/// The returns made of a received receipt.
class _ReturnsOf extends ConsumerWidget {
  const _ReturnsOf({required this.receipt, required this.canReturn});
  final ErpDelivery receipt;
  final bool canReturn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rows = ref.watch(testReturnsOfProvider(receipt.id)).value ?? const <ErpDelivery>[];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l10n.returnsTitle(rows.length), style: Theme.of(context).textTheme.titleSmall),
        for (final r in rows)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.assignment_return_outlined, color: Colors.orange.shade800),
            title: Text(r.name),
            subtitle: Text([
              if (r.returnReason.isNotEmpty) returnReasonLabel(l10n, r.returnReason),
              r.returnNote,
              if (r.doneAt != null) erpDay(context, r.doneAt),
              erpQty(context, r.qty),
            ].where((x) => x.isNotEmpty).join(' · ')),
            onTap: () => context.push('/erp/purchase/receive/${r.id}'),
          ),
      ]),
    );
  }
}

/// `/erp/purchase/receive/:id/return`: send received goods back to the vendor.
class ReturnScreen extends ConsumerStatefulWidget {
  const ReturnScreen({super.key, required this.receiptId});
  final int receiptId;

  @override
  ConsumerState<ReturnScreen> createState() => _ReturnState();
}

class _ReturnState extends ConsumerState<ReturnScreen> {
  final _boxes = <int, TextEditingController>{};
  final _note = TextEditingController();
  String? _reason;
  bool _tried = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _boxes.values) {
      c.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  TextEditingController _box(ErpDeliveryMove m) => _boxes.putIfAbsent(m.id!, () => TextEditingController());

  Map<int, double> _typed() => {
        for (final e in _boxes.entries) e.key: ?double.tryParse(latinDigits(e.value.text).trim().replaceAll(',', '.')),
      };

  Future<void> _send(ErpDelivery d, List<ErpDeliveryMove> moves) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _tried = true);
    final typed = _typed();
    if (returnProblems(moves, typed, _reason, _note.text).isNotEmpty) return;
    final summary = [
      for (final m in moves)
        if ((typed[m.id] ?? 0) > 0) '• ${_qty(typed[m.id]!)} ${m.uom} – ${m.name}',
    ].join('\n');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.returnConfirmTitle(d.customer.isNotEmpty ? d.customer : d.contact)),
        content: SizedBox(width: 460, child: Text('$summary\n\n${l10n.returnConfirmBody}')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.returnToVendor)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final uid = ref.read(currentUserProvider).value?.id;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final id = await sendOdooCommand(uid, 'receipt.return', {
        'pickingId': d.id,
        'lines': [
          for (final m in moves)
            if ((typed[m.id] ?? 0) > 0) {'moveId': m.id, 'qty': typed[m.id]},
        ],
        'reason': _reason,
        'reasonNote': _note.text.trim(),
      });
      if (!mounted) return;
      OdooCommand? done;
      await showCommandProgress(context, id, onDone: (c) => done = c);
      final c = done;
      if (c == null || !mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.returnDone('${c.result['returnName'] ?? ''}'))));
      context.go('/erp/purchase/receive/${d.id}');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = ref.watch(testReceiptProvider(widget.receiptId));
    final d = v.value;
    if (d == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(v.hasError ? l10n.odooFailed('${v.error}') : l10n.erpNotFound)),
      );
    }
    final canReceive = ref.watch(erpAccessProvider).canReceive;
    final moves = [for (final m in d.moves) if (m.id != null && returnLeft(m) > 0) m];
    final typed = _typed();
    final problems = _tried ? returnProblems(moves, typed, _reason, _note.text) : const <String>[];
    final editable = canReceive && canReturnSome(d) && !_busy;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.returnTitle(d.name))),
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 24), children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(d.customer.isNotEmpty ? d.customer : d.contact, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text([if (d.purchaseName.isNotEmpty) d.purchaseName, d.warehouse].where((x) => x.isNotEmpty).join(' · ')),
                ),
                if (!editable && !_busy)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(canReceive ? l10n.returnNothingLeft : l10n.receiveViewOnly, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                Text(l10n.returnHowMany, style: theme.textTheme.titleSmall),
                for (final m in moves)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                            child: Text([
                              l10n.receiveGot(_qty(m.done), m.uom),
                              if (m.returned > 0) l10n.returnReturnedQty(_qty(m.returned), m.uom),
                            ].join(' · ')),
                          ),
                          SizedBox(
                            width: 120,
                            child: TextField(
                              controller: _box(m),
                              enabled: editable,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: numberInputFormatters,
                              textAlign: TextAlign.end,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                isDense: true,
                                labelText: l10n.returnQtyLabel,
                                hintText: '0',
                                suffixText: m.uom,
                                border: const OutlineInputBorder(),
                                errorText: (typed[m.id] ?? 0) > returnLeft(m) + 1e-9 ? l10n.returnAtMost(_qty(returnLeft(m))) : null,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.returnAllOfIt,
                            onPressed: editable ? () => setState(() => _box(m).text = _qty(returnLeft(m))) : null,
                            icon: const Icon(Icons.done_all),
                          ),
                        ]),
                      ]),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(l10n.returnReasonTitle, style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 6, children: [
                  for (final r in returnReasons)
                    ChoiceChip(
                      label: Text(returnReasonLabel(l10n, r)),
                      selected: _reason == r,
                      onSelected: editable ? (on) => setState(() => _reason = on ? r : null) : null,
                    ),
                ]),
                const SizedBox(height: 10),
                TextField(
                  controller: _note,
                  enabled: editable,
                  minLines: 2,
                  maxLines: 5,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: _reason == 'other' ? l10n.returnNoteRequired : l10n.returnNote,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (problems.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final p in problems)
                    Text(
                      '• ${switch (p) {
                        'qty' => l10n.returnProblemQty,
                        'tooMuch' => l10n.returnProblemTooMuch,
                        'reason' => l10n.returnProblemReason,
                        _ => l10n.returnProblemNote,
                      }}',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                ],
                const SizedBox(height: 8),
                Text(l10n.returnLowersReceived, style: theme.textTheme.bodySmall),
              ]),
            ),
          ),
        ),
      ]),
      bottomNavigationBar: canReceive
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: FilledButton.icon(
                  onPressed: editable ? () => _send(d, moves) : null,
                  icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.assignment_return),
                  label: Text(l10n.returnToVendor),
                ),
              ),
            )
          : null,
    );
  }
}
