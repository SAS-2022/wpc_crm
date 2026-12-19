import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/latin_digits.dart';
import '../../../core/providers.dart';
import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/attachments.dart' show PendingFile;
import '../../attachments/attachments_section.dart' show pickAttachments;
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../products/erp_product.dart' show ErpWarehouse;
import '../products/erp_products_repository.dart' show erpProductsMetaProvider;
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner, showCommandProgress;
import '../sales/erp_quotes.dart' show OdooCommand, sendOdooCommand;
import '../sales/erp_sales.dart';
import 'erp_receive.dart';
import '../../history/change_log_pane.dart';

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
    final access = ref.watch(erpAccessProvider);
    final whs = ref.watch(erpProductsMetaProvider).value?.warehouses ?? const <ErpWarehouse>[];
    final toReceive = ofMyWarehouses(access, [for (final r in open) if (!r.isReturn) r], whs);
    final receivedMine = ofMyWarehouses(access, received, whs);
    final all = _received ? receivedMine : toReceive;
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
              ButtonSegment(value: false, label: Text(l10n.receiveToReceive(toReceive.length))),
              ButtonSegment(value: true, label: Text(l10n.receiveReceivedTab(receivedMine.length))),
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
  final _photos = <PendingFile>[];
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
    final moves = receivableMoves(d.moves);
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
      final photos = await uploadReceivePhotos(uid, _photos);
      final id = await sendOdooCommand(uid, 'receipt.validate', {
        'pickingId': d.id,
        'baseWriteDate': d.writeDate,
        'lines': receiveLines(moves, typed),
        'backorder': backorder,
        if (photos.isNotEmpty) 'photos': photos,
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
      _photos.clear();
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
    final access = ref.watch(erpAccessProvider);
    final whs = ref.watch(erpProductsMetaProvider).value?.warehouses ?? const <ErpWarehouse>[];
    // The switch AND this receipt's warehouse (2026-12-17, user: own warehouse).
    final canReceive = receivesHere(access, d, whs);
    final otherWarehouse = access.canReceive && !canReceive;
    final open = openReceiptStates.contains(d.state);
    final editable = open && canReceive && !_busy;
    final today = _today();
    final moves = open ? receivableMoves(d.moves) : [for (final m in d.moves) if (m.id != null && m.state != 'cancel') m];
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

    return WithChangeLog(
      path: 'erp_test_receipts/${d.id}',
      child: Scaffold(
      appBar: AppBar(title: Text(d.name), actions: [ChangeLogButton(path: 'erp_test_receipts/${d.id}')]),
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
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l10n.receiveNotOpen(deliveryStateLabel(l10n, d.state))),
                      if (otherWarehouse)
                        Text(l10n.receiveOtherWarehouse(d.warehouse), style: TextStyle(color: theme.colorScheme.error)),
                    ]),
                  )
                else if (!canReceive)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(otherWarehouse ? l10n.receiveOtherWarehouse(d.warehouse) : l10n.receiveViewOnly,
                        style: TextStyle(color: theme.colorScheme.error)),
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
                ReceivePhotos(
                  receipt: d,
                  pending: _photos,
                  // Open: sent with "Validate receipt"; done: added at once.
                  canAdd: canReceive && !_busy && (open || d.isDone),
                  sendNow: !open,
                  onChanged: () => setState(() {}),
                ),
                if (d.isDone && !d.isReturn) _ReturnsOf(receipt: d, canReturn: canReceive),
                // A return sent back: the vendor's credit note for it (2026-12-18).
                if (d.isReturn && d.isDone && d.purchaseId != null && ref.watch(erpAccessProvider).canBill)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.tonalIcon(
                      onPressed: () => context.push('/erp/purchase/test/bills/new?order=${d.purchaseId}&refund=1'),
                      icon: const Icon(Icons.request_quote_outlined),
                      label: Text(l10n.billCreditForReturn),
                    ),
                  ),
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
    ),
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
  final _photos = <PendingFile>[];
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
      final photos = await uploadReceivePhotos(uid, _photos);
      final id = await sendOdooCommand(uid, 'receipt.return', {
        if (photos.isNotEmpty) 'photos': photos,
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
    final access = ref.watch(erpAccessProvider);
    final whs = ref.watch(erpProductsMetaProvider).value?.warehouses ?? const <ErpWarehouse>[];
    final canReceive = receivesHere(access, d, whs);
    final otherWarehouse = access.canReceive && !canReceive;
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
                    child: Text(
                        canReceive
                            ? l10n.returnNothingLeft
                            : otherWarehouse
                                ? l10n.receiveOtherWarehouse(d.warehouse)
                                : l10n.receiveViewOnly,
                        style: TextStyle(color: theme.colorScheme.error)),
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
                const SizedBox(height: 12),
                ReceivePhotos(
                  pending: _photos,
                  canAdd: editable,
                  title: l10n.returnPhotosTitle,
                  onChanged: () => setState(() {}),
                ),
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

/// Photos / files of a receipt (delivery note, damage): the saved ones of
/// [receipt] and the [pending] picks. [sendNow]: a picked file is uploaded and
/// attached at once (`receipt.photos`), else it waits for the page's command.
class ReceivePhotos extends ConsumerStatefulWidget {
  const ReceivePhotos({
    super.key,
    this.receipt,
    required this.pending,
    required this.canAdd,
    this.sendNow = false,
    this.title,
    required this.onChanged,
    this.saved,
    this.folder = 'erp_receive_photos',
    this.sendKind = 'receipt.photos',
    this.sendPayload,
    this.hint,
    this.hintLater,
  });

  /// Reused for vendor bills (2026-12-18): [saved] files shown instead of the
  /// receipt's, uploaded to [folder] and sent as [sendKind] with
  /// [sendPayload] (+ photos); [hint] / [hintLater] replace the receipt texts.
  final List<ReceiptPhoto>? saved;
  final String folder, sendKind;
  final Map<String, Object?>? sendPayload;
  final String? hint, hintLater;

  final ErpDelivery? receipt;
  final List<PendingFile> pending;
  final bool canAdd, sendNow;
  final String? title;
  final VoidCallback onChanged;

  @override
  ConsumerState<ReceivePhotos> createState() => _ReceivePhotosState();
}

class _ReceivePhotosState extends ConsumerState<ReceivePhotos> {
  bool _sending = false;

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final picked = await pickAttachments(context, maxBytes: maxReceivePhotoBytes);
    if (picked.isEmpty || !mounted) return;
    // At most maxReceivePhotos with one command.
    final room = maxReceivePhotos - widget.pending.length;
    if (picked.length > room) messenger.showSnackBar(SnackBar(content: Text(l10n.receivePhotosMax(maxReceivePhotos))));
    final take = picked.take(room < 0 ? 0 : room).toList();
    if (take.isEmpty) return;
    if (!widget.sendNow) {
      widget.pending.addAll(take);
      widget.onChanged();
      return;
    }
    final uid = ref.read(currentUserProvider).value?.id;
    if (uid == null) return;
    setState(() => _sending = true);
    try {
      final photos = await uploadReceivePhotos(uid, take, folder: widget.folder);
      final id = await sendOdooCommand(uid, widget.sendKind, {...widget.sendPayload ?? {'pickingId': widget.receipt!.id}, 'photos': photos});
      if (!mounted) return;
      OdooCommand? done;
      await showCommandProgress(context, id, onDone: (c) => done = c);
      if (done != null && mounted) messenger.showSnackBar(SnackBar(content: Text(l10n.receivePhotosAdded(photos.length))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _open(ReceiptPhoto p) async {
    final url = await ref.read(receiptPhotoUrlProvider(p.path).future);
    if (!mounted) return;
    if (!p.isImage) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Stack(children: [
          InteractiveViewer(child: Image.network(url, fit: BoxFit.contain)),
          PositionedDirectional(
            top: 4,
            end: 4,
            child: IconButton.filledTonal(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final saved = widget.saved ?? (widget.receipt == null ? const <ReceiptPhoto>[] : receiptPhotos(widget.receipt!));
    if (saved.isEmpty && widget.pending.isEmpty && !widget.canAdd) return const SizedBox.shrink();
    Widget tile({required Widget child, VoidCallback? onTap, VoidCallback? onRemove, String? caption}) => SizedBox(
          width: 96,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(width: 96, height: 96, color: theme.colorScheme.surfaceContainerHighest, child: child),
                ),
              ),
              if (onRemove != null)
                PositionedDirectional(
                  top: 2,
                  end: 2,
                  child: InkWell(
                    onTap: onRemove,
                    child: CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: const Icon(Icons.close, size: 16, color: Colors.white)),
                  ),
                ),
            ]),
            if (caption != null) Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelSmall),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(widget.title ?? l10n.receivePhotosTitle(saved.length), style: theme.textTheme.titleSmall)),
          if (widget.canAdd)
            TextButton.icon(
              onPressed: _sending ? null : _add,
              icon: _sending
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_a_photo_outlined),
              label: Text(l10n.receiveAddPhoto),
            ),
        ]),
        if (widget.canAdd && saved.isEmpty && widget.pending.isEmpty)
          Text(widget.sendNow ? widget.hintLater ?? l10n.receivePhotosHintLater : widget.hint ?? l10n.receivePhotosHint,
              style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in saved)
            tile(
              onTap: () => _open(p),
              caption: [
                if (p.at != null) erpDay(context, p.at),
                if (p.inOdoo) l10n.receivePhotoInOdoo,
              ].join(' · '),
              child: p.isImage
                  ? Consumer(builder: (context, ref, _) {
                      final url = ref.watch(receiptPhotoUrlProvider(p.path)).value;
                      return url == null
                          ? const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)))
                          : Image.network(url, fit: BoxFit.cover, cacheWidth: 240);
                    })
                  : _FileIcon(name: p.name),
            ),
          for (final f in widget.pending)
            tile(
              onRemove: _sending ? null : () {
                widget.pending.remove(f);
                widget.onChanged();
              },
              caption: l10n.receivePhotoWaiting,
              child: f.contentType.startsWith('image/') ? Image.memory(f.bytes, fit: BoxFit.cover, cacheWidth: 240) : _FileIcon(name: f.name),
            ),
        ]),
      ]),
    );
  }
}

class _FileIcon extends StatelessWidget {
  const _FileIcon({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(6),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.description_outlined, size: 32),
          Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall),
        ]),
      );
}
