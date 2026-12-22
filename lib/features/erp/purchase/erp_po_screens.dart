import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/latin_digits.dart';
import '../../../core/fuzzy_search.dart';
import '../../../core/providers.dart';
import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../clients/client_search_widgets.dart' show HighlightedText;
import '../../odoo/odoo_order_page.dart' show sharePdf;
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../kit/erp_record_page.dart';
import '../kit/erp_table.dart';
import '../products/erp_product.dart';
import '../products/erp_products_repository.dart';
import '../products/product_demand_view.dart';
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner, showCommandProgress, showQuoteStockDialog;
import '../sales/erp_quotes.dart' show QuoteLine, sendOdooCommand;
import '../sales/erp_sales.dart' show ErpDelivery;
import 'erp_bills.dart' show orderNeedsCreditNote;
import 'erp_po.dart';
import 'erp_purchase.dart';
import 'erp_purchase_repository.dart';
import 'erp_purchase_screens.dart' show ErpReceiptList;
import 'erp_reorder.dart';

// RFQs / purchase orders from WPC on the Odoo TEST copy (ERP phase 2,
// Purchasing, 2026-12-17): /erp/purchase/test (list), /erp/purchase/test/new
// (form; a draft from the Min / max page fills it), /erp/purchase/test/:id
// (page + Edit / Confirm / Cancel / Back to RFQ), /erp/purchase/test/:id/edit.
// Each product line shows what is already ordered (open RFQs / POs) and how
// many customers have it on an open quotation (user request 2026-12-17).

const _base = '/erp/purchase/test';

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

String _dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// `/erp/purchase/test`: RFQs / POs made from WPC on the test copy.
class ErpTestPurchaseOrdersScreen extends ConsumerWidget {
  const ErpTestPurchaseOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = ref.watch(erpTestPurchaseOrdersProvider);
    final orders = v.value ?? const <ErpPurchaseOrder>[];
    final canBuy = ref.watch(erpAccessProvider).canPurchase;
    final today = _today();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.poTestTitle)),
      floatingActionButton: canBuy
          ? FloatingActionButton.extended(
              onPressed: () => context.push('$_base/new'),
              icon: const Icon(Icons.add),
              label: Text(l10n.poNew),
            )
          : null,
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: v.isLoading && !v.hasValue
              ? const Center(child: CircularProgressIndicator())
              : orders.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.poTestEmpty, textAlign: TextAlign.center)))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                      itemCount: orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (_, i) {
                        final o = orders[i];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            onTap: () => context.push('$_base/${o.id}'),
                            title: Text('${o.name} · ${o.vendor.isNotEmpty ? o.vendor : o.contact}', overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              [erpDay(context, o.ordered), o.buyer, o.company].where((x) => x.isNotEmpty).join(' · '),
                              style: theme.textTheme.bodySmall,
                            ),
                            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(erpMoney(context, o.total, o.currency), style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Wrap(spacing: 4, children: [for (final s in purchaseStatuses(l10n, o, today).take(1)) ErpPill(s)]),
                            ]),
                          ),
                        );
                      },
                    ),
        ),
      ]),
    );
  }
}

/// `/erp/purchase/test/:id`: the RFQ / PO page with its actions.
class ErpTestPurchaseOrderScreen extends ConsumerWidget {
  const ErpTestPurchaseOrderScreen({super.key, required this.orderId});
  final int orderId;

  Future<void> _run(BuildContext context, WidgetRef ref, ErpPurchaseOrder o, String kind, {String? confirmText}) async {
    final l10n = AppLocalizations.of(context);
    if (confirmText != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(confirmText),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.quoteYes)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    }
    final uid = ref.read(currentUserProvider).value?.id;
    if (uid == null) return;
    final id = await sendOdooCommand(uid, kind, {'orderId': o.id, 'baseWriteDate': o.writeDate});
    if (context.mounted) await showCommandProgress(context, id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(erpTestPurchaseOrderProvider(orderId));
    final o = v.value;
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(v.hasError ? l10n.odooFailed('${v.error}') : l10n.erpNotFound)),
      );
    }
    final can = poActions(o.state);
    final canBuy = ref.watch(erpAccessProvider).canPurchase;
    final today = _today();
    String money(double x, String c) => erpMoney(context, x, c);
    String day(DateTime? d) => erpDay(context, d);
    final products = [for (final l in o.lines) if (l.isProduct) l];
    final receipts = ref.watch(erpTestPoReceiptsProvider(orderId)).value ?? const <ErpDelivery>[];
    final bills = ref.watch(erpTestPoBillsProvider(orderId)).value ?? const <ErpVendorBill>[];
    // Receipts / bills come once the order is confirmed (or were read before).
    final showDocs = o.state == 'purchase' || o.state == 'done' || o.receiptIds.isNotEmpty || o.billIds.isNotEmpty || o.docsAt != null;
    return Column(children: [
      const TestDatabaseBanner(),
      if (showDocs) _TestPoDocsBar(order: o),
      Expanded(
        child: ErpRecordPage(
          logPath: 'erp_test_purchase_orders/${o.id}',
          number: o.name,
          party: [o.vendor, if (o.contact != o.vendor) o.contact, if (o.vendorRef.isNotEmpty) o.vendorRef].where((x) => x.isNotEmpty).join(' · '),
          amount: money(o.total, o.currency),
          stages: [
            ErpStage('draft', l10n.erpPoRfq),
            ErpStage('sent', l10n.erpPoRfqSent),
            ErpStage('purchase', l10n.erpPoOrder),
          ],
          stage: switch (o.state) { 'to approve' => 'sent', 'done' => 'purchase', final s => s },
          statuses: [
            ...purchaseStatuses(l10n, o, today).where((s) => s.label != purchaseStateLabel(l10n, o.state) || o.isCancelled),
          ],
          tiles: [
            if (o.foreign) ErpTile(l10n.erpColTotalSar, erpMoney(context, o.totalSar)),
            ErpTile(l10n.erpColExpected, day(o.planned)),
            ErpTile(l10n.erpColBuyer, o.buyer),
            ErpTile(l10n.odooCompany, o.company),
          ],
          actions: [
            _TestPoPdfButton(orderId: o.id),
            if (canBuy && can.edit)
              OutlinedButton.icon(
                onPressed: () => context.push('$_base/${o.id}/edit'),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.quoteEdit),
              ),
            if (canBuy && can.confirm)
              FilledButton.icon(
                onPressed: () => _run(context, ref, o, 'po.confirm', confirmText: l10n.poConfirmAsk(o.name)),
                icon: const Icon(Icons.check),
                label: Text(l10n.poConfirm),
              ),
            if (canBuy && can.cancel)
              OutlinedButton.icon(
                onPressed: () => _run(context, ref, o, 'po.cancel', confirmText: l10n.poCancelAsk(o.name)),
                icon: const Icon(Icons.block),
                label: Text(l10n.quoteCancel),
              ),
            if (canBuy && can.toDraft)
              OutlinedButton.icon(
                onPressed: () => _run(context, ref, o, 'po.draft'),
                icon: const Icon(Icons.undo),
                label: Text(l10n.poToDraft),
              ),
            // Vendor bills from WPC (2026-12-18).
            if (ref.watch(erpAccessProvider).canBill && (o.state == 'purchase' || o.state == 'done'))
              FilledButton.tonalIcon(
                onPressed: () => context.push('/erp/purchase/test/bills/new?order=${o.id}'),
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text(l10n.billCreateFromPo),
              ),
            // Billed more than received (e.g. after a return): the vendor's credit note.
            if (ref.watch(erpAccessProvider).canBill && (o.state == 'purchase' || o.state == 'done') && orderNeedsCreditNote(o))
              OutlinedButton.icon(
                onPressed: () => context.push('/erp/purchase/test/bills/new?order=${o.id}&refund=1'),
                icon: const Icon(Icons.request_quote_outlined),
                label: Text(l10n.billCreditFromPo),
              ),
          ],
          tabs: [
            ErpRecordTab(
              l10n.erpTabLines,
              ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                ErpTable<ErpPurchaseLine>(
                  columns: purchaseLineColumns(l10n, o, money),
                  rows: products,
                  totalsOf: products,
                  totalLabel: l10n.erpTotal,
                ),
              ]),
            ),
            if (showDocs) ...[
              ErpRecordTab('${l10n.erpReceipts} (${receipts.length})', ErpReceiptList(receipts: receipts, test: true)),
              ErpRecordTab(
                '${l10n.erpVendorBills} (${bills.length})',
                ErpListView<ErpVendorBill>(
                  spec: vendorBillSpec(l10n, today: today, money: money, day: day),
                  items: bills,
                  onOpen: (b) => context.push('/erp/purchase/test/bills/${b.id}'),
                ),
              ),
            ],
            ErpRecordTab(
              l10n.poTerms,
              ListView(padding: const EdgeInsets.all(16), children: [SelectableText(o.terms.isEmpty ? l10n.quoteNoTerms : o.terms)]),
            ),
            ErpRecordTab(
              l10n.erpTabDetails,
              ErpFieldList([
                ErpField(l10n.erpColVendor, o.vendor),
                ErpField(l10n.erpColContact, o.contact),
                ErpField(l10n.erpFieldVendorRef, o.vendorRef),
                ErpField(l10n.erpFieldOrderDeadline, day(o.ordered)),
                ErpField(l10n.erpFieldConfirmed, day(o.approved)),
                ErpField(l10n.erpColExpected, day(o.planned)),
                ErpField(l10n.erpColDeliverTo, o.deliverTo),
                ErpField(l10n.erpColCurrency, o.currency),
                ErpField(l10n.odooUntaxed, money(o.untaxed, o.currency)),
                ErpField(l10n.odooTax, money(o.tax, o.currency)),
                ErpField(l10n.odooTotal, money(o.total, o.currency)),
                ErpField(l10n.odooCompany, o.company),
              ]),
            ),
          ],
        ),
      ),
    ]);
  }
}

/// "Receipts and bills read from Odoo at …" + refresh; reads them from the
/// test copy when the page opens (receiving / billing happen in Odoo).
class _TestPoDocsBar extends StatefulWidget {
  const _TestPoDocsBar({required this.order});
  final ErpPurchaseOrder order;

  @override
  State<_TestPoDocsBar> createState() => _TestPoDocsBarState();
}

class _TestPoDocsBarState extends State<_TestPoDocsBar> {
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _check(false);
  }

  Future<void> _check(bool refresh) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await refreshTestPurchaseDocs(widget.order.id, refresh: refresh);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final at = widget.order.docsAt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
      child: Row(children: [
        if (_busy) ...[
          const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.poDocsChecking, style: small)),
        ] else
          Expanded(
            child: Text(
              _error != null
                  ? l10n.odooFailed(_error!)
                  : at == null
                      ? ''
                      : l10n.poDocsChecked(DateFormat.Hm().format(DateTime.fromMillisecondsSinceEpoch(at))),
              style: _error != null ? small?.copyWith(color: Theme.of(context).colorScheme.error) : small,
            ),
          ),
        IconButton(
          tooltip: l10n.poDocsCheck,
          visualDensity: VisualDensity.compact,
          onPressed: _busy ? null : () => _check(true),
          icon: const Icon(Icons.refresh, size: 20),
        ),
      ]),
    );
  }
}

class _TestPoPdfButton extends StatefulWidget {
  const _TestPoPdfButton({required this.orderId});
  final int orderId;

  @override
  State<_TestPoPdfButton> createState() => _TestPoPdfButtonState();
}

class _TestPoPdfButtonState extends State<_TestPoPdfButton> {
  bool _busy = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final pdf = await fetchOdooTestPurchasePdf(widget.orderId);
      if (pdf == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.odooNoPdfYet)));
        return;
      }
      await sharePdf(pdf.$2, pdf.$1);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: _busy ? null : _share,
      icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.picture_as_pdf_outlined),
      label: Text(l10n.odooSharePdf),
    );
  }
}

// --- Form ----------------------------------------------------------------------------

/// One editable line: a product, a section or a note.
class _Row {
  _Row.product({this.product, this.lineId, double qty = 1, double? price, double? discount, this.savedText})
      : kind = null,
        qty = TextEditingController(text: _num(qty)),
        price = TextEditingController(text: price == null ? '' : _num(price)),
        discount = TextEditingController(text: discount == null || discount == 0 ? '' : _num(discount)),
        text = TextEditingController(),
        baseProductId = product?.id;

  _Row.text(String this.kind, {this.lineId, String text = ''})
      : qty = TextEditingController(),
        price = TextEditingController(),
        discount = TextEditingController(),
        text = TextEditingController(text: text),
        savedText = null,
        baseProductId = null;

  final String? kind;
  ErpProduct? product;
  final int? lineId;
  final TextEditingController qty, price, discount, text;
  final int? baseProductId;

  /// A saved line's Odoo text: sent again with its product (Odoo rewrites it
  /// when product_id is written).
  final String? savedText;

  FocusNode? productFocus;
  final lastFocus = FocusNode();
  final qtyFocus = FocusNode();
  final priceFocus = FocusNode();
  final infoFocus = FocusNode(skipTraversal: true);
  final deleteFocus = FocusNode(skipTraversal: true);
  Map<int, FuzzyHit> hits = const {};

  /// The price WPC filled in (last price paid / price list); a vendor change
  /// refills it unless the user typed another one.
  String autoPrice = '';

  bool get isProduct => kind == null;

  static String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : '$v';
  static double? _parse(String s) => double.tryParse(latinDigits(s).trim().replaceAll(',', '.'));

  double? get priceValue => _parse(price.text);
  double get qtyValue => _parse(qty.text) ?? 0;
  double get discountValue => _parse(discount.text) ?? 0;
  double get subtotal => qtyValue * (priceValue ?? 0) * (1 - discountValue / 100);

  QuoteLine? toLine() {
    if (kind == 'section') return QuoteLine.section(text.text, lineId: lineId);
    if (kind == 'note') return QuoteLine.note(text.text, lineId: lineId);
    final p = product;
    if (p == null) return null;
    final kept = lineId != null && p.id == baseProductId;
    // Empty price = Odoo's vendor price. A saved line sends its price and text again.
    return QuoteLine(
      productId: p.id,
      qty: qtyValue,
      price: priceValue,
      discount: discount.text.trim().isEmpty ? (lineId != null ? 0 : null) : _parse(discount.text),
      lineId: lineId,
      label: p.displayName,
      description: kept ? savedText : null,
    );
  }

  void dispose() {
    for (final c in [qty, price, discount, text]) {
      c.dispose();
    }
    lastFocus.dispose();
    qtyFocus.dispose();
    priceFocus.dispose();
    infoFocus.dispose();
    deleteFocus.dispose();
  }
}

/// `/erp/purchase/test/new` and `/erp/purchase/test/:id/edit`.
class PurchaseFormScreen extends ConsumerStatefulWidget {
  const PurchaseFormScreen({super.key, this.orderId});
  final int? orderId;

  @override
  ConsumerState<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends ConsumerState<PurchaseFormScreen> {
  int? _vendorId;
  String _vendorName = '';
  int _companyId = 1;
  DateTime? _planned;
  final _vendorRef = TextEditingController();
  final _plannedText = TextEditingController();
  final _note = TextEditingController();
  final List<_Row> _rows = [];
  bool _loaded = false;
  bool _busy = false;
  bool _tried = false;
  ErpPurchaseOrder? _order;

  bool get _editing => widget.orderId != null;

  @override
  void dispose() {
    _vendorRef.dispose();
    _plannedText.dispose();
    _note.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _load(Map<int, ErpProduct> products) {
    if (_loaded || products.isEmpty) return;
    if (_editing) {
      final o = ref.read(erpTestPurchaseOrderProvider(widget.orderId!)).value;
      if (o == null) return;
      _order = o;
      _vendorId = o.vendorId;
      _vendorName = o.vendor.isNotEmpty ? o.vendor : o.contact;
      _companyId = o.companyId ?? 1;
      _planned = o.planned;
      _vendorRef.text = o.vendorRef;
      _note.text = o.terms;
      for (final l in o.lines) {
        if (!l.isProduct) {
          _rows.add(_Row.text(l.kind!, lineId: l.lineId, text: l.description));
        } else if (l.productId != null) {
          _rows.add(_Row.product(
            product: products[l.productId],
            lineId: l.lineId,
            qty: l.qty,
            price: l.priceUnit,
            discount: l.discount,
            savedText: l.description,
          ));
        }
      }
    } else {
      final draft = pendingRfqDraft;
      pendingRfqDraft = null;
      if (draft != null) {
        _vendorId = draft.vendorId;
        _vendorName = ref.read(poVendorsProvider).where((v) => v.id == draft.vendorId).firstOrNull?.name ?? '';
        for (final l in draft.lines) {
          final p = products[l.productId];
          if (p != null) _rows.add(_Row.product(product: p, qty: l.qty));
        }
        _fillPrices();
      }
      if (_rows.isEmpty) _rows.add(_Row.product());
    }
    _loaded = true;
  }

  /// Fills [r]'s price with the last price paid (to the vendor, else their
  /// price list, else to anyone in the vendor's currency) unless the user typed one.
  void _fillPrice(_Row r, Map<int, ErpReorder> data) {
    final p = r.product;
    if (p == null || !r.isProduct) return;
    if (r.price.text.trim().isNotEmpty && r.price.text != r.autoPrice) return;
    final s = suggestedPoPrice(data[p.id], _vendorId,
        vendorCurrency: vendorCurrency(ref.read(erpPurchaseOrdersProvider).value ?? const [], _vendorId));
    r.price.text = s == null ? '' : _Row._num(s.price);
    r.autoPrice = r.price.text;
  }

  bool _pricesFilled = false;

  void _fillPrices() {
    final data = ref.read(erpReorderProvider).value ?? const <int, ErpReorder>{};
    for (final r in _rows) {
      _fillPrice(r, data);
    }
  }

  void _add(_Row r) {
    setState(() => _rows.add(r));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (r.isProduct ? r.productFocus : r.lastFocus)?.requestFocus();
    });
  }

  Widget _tabTo(FocusNode target, Widget child) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (node, e) {
          if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.tab || HardwareKeyboard.instance.isShiftPressed) {
            return KeyEventResult.ignored;
          }
          target.requestFocus();
          return KeyEventResult.handled;
        },
        child: child,
      );

  /// Tab on a line's last box: the next line's first box; the last line adds one.
  Widget _tabNext(_Row r, Widget child) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (node, e) {
          if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.tab || HardwareKeyboard.instance.isShiftPressed) {
            return KeyEventResult.ignored;
          }
          final i = _rows.indexWhere((x) => identical(x, r));
          if (i < 0) return KeyEventResult.ignored;
          if (i == _rows.length - 1) {
            _add(_Row.product());
            return KeyEventResult.handled;
          }
          final next = _rows[i + 1];
          final target = next.isProduct ? next.productFocus : next.lastFocus;
          if (target == null) return KeyEventResult.ignored;
          target.requestFocus();
          return KeyEventResult.handled;
        },
        child: child,
      );

  /// [order] = create and confirm at once (a purchase order without the RFQ
  /// step, e.g. products bought without asking the supplier first).
  Future<void> _submit({bool order = false}) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _tried = true);
    final lines = [for (final r in _rows) ?r.toLine()];
    final problems = poProblems(vendorId: _editing ? (_order?.vendorId ?? 1) : _vendorId, companyId: _companyId, lines: lines);
    if (problems.isNotEmpty || _rows.any((r) => r.isProduct && r.product == null)) return;
    final me = ref.read(currentUserProvider).value;
    if (me == null) return;
    setState(() => _busy = true);
    try {
      final note = _note.text.trim();
      final payload = <String, Object?>{
        'plannedDate': _planned == null ? null : _dayKey(_planned!),
        'vendorRef': _vendorRef.text.trim(),
        'lines': [for (final l in lines) l.toMap()],
        if (note.isNotEmpty && note != (_order?.terms ?? '').trim()) 'note': note,
      };
      final String id;
      if (_editing) {
        id = await sendOdooCommand(me.id, 'po.update', {...payload, 'orderId': widget.orderId, 'baseWriteDate': _order?.writeDate});
      } else {
        id = await sendOdooCommand(me.id, 'po.create', {...payload, 'partnerId': _vendorId, 'companyId': _companyId});
      }
      if (!mounted) return;
      if (!order) {
        await showCommandProgress(context, id, openOrder: true, openBase: _base);
        return;
      }
      // Created as an RFQ, then confirmed right away (button_confirm).
      int? created;
      await showCommandProgress(context, id, onDone: (c) => created = c.orderId);
      if (!mounted || created == null) return;
      final confirmId = await sendOdooCommand(me.id, 'po.confirm', {'orderId': created});
      if (mounted) await showCommandProgress(context, confirmId);
      if (mounted) context.go('$_base/$created');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(erpAccessProvider);
    final productList = ref.watch(erpProductsProvider).value ?? const <ErpProduct>[];
    final meta = ref.watch(erpProductsMetaProvider).value ?? ErpProductsMeta.empty;
    final products = {for (final p in productList) p.id: p};
    final planning = ref.watch(reorderRowsProvider);
    final data = ref.watch(erpReorderProvider).value ?? const <int, ErpReorder>{};
    final settings = ref.watch(reorderSettingsProvider).value ?? const ReorderSettings();
    final vendors = ref.watch(poVendorsProvider);
    if (_editing) ref.watch(erpTestPurchaseOrderProvider(widget.orderId!));
    _load(products);
    // An RFQ from the Min / max page may open before the prices are read.
    if (_loaded && !_editing && !_pricesFilled && data.isNotEmpty) {
      _pricesFilled = true;
      _fillPrices();
    }

    if (!access.canPurchase) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.poNotAllowed)));
    }
    final buyable = [
      for (final p in productList)
        if (p.purchaseOk && p.active && !p.gone && (p.company == null || p.company == _companyId)) p,
    ];
    final lines = [for (final r in _rows) ?r.toLine()];
    final problems = poProblems(vendorId: _editing ? (_order?.vendorId ?? 1) : _vendorId, companyId: _companyId, lines: lines);
    String q(double v) => erpQty(context, v);
    String problemText(PoProblem p) => switch (p) {
          PoProblem.noVendor => l10n.poNeedVendor,
          PoProblem.noCompany => l10n.quoteNeedCompany,
          PoProblem.noLines => l10n.quoteNeedLines,
          PoProblem.badQty => l10n.quoteBadQty,
          PoProblem.badPrice => l10n.quoteBadPrice,
          PoProblem.badDiscount => l10n.quoteBadDiscount,
          PoProblem.emptyText => l10n.quoteNeedText,
        };
    // What this form already asks per product (several lines of one product).
    final asked = <int, double>{};
    for (final r in _rows) {
      if (r.isProduct && r.product != null) asked[r.product!.id] = (asked[r.product!.id] ?? 0) + r.qtyValue;
    }
    final estimate = _rows.fold<double>(0, (s, r) => s + (r.isProduct ? r.subtotal : 0));

    final errorColor = theme.colorScheme.error;
    InputDecoration box({String? label, String? hint, String? suffix, bool error = false}) => InputDecoration(
          isDense: true,
          labelText: label,
          hintText: hint,
          suffixText: suffix,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          border: const OutlineInputBorder(),
          enabledBorder: error ? OutlineInputBorder(borderSide: BorderSide(color: errorColor)) : null,
        );

    final vendor = _editing
        ? ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.storefront_outlined),
            title: Text(_vendorName),
            subtitle: Text(_order?.company ?? ''),
          )
        : Autocomplete<PoVendor>(
            key: ValueKey('v$_vendorId'),
            initialValue: TextEditingValue(text: _vendorName),
            displayStringForOption: (v) => v.name,
            optionsBuilder: (v) {
              final t = v.text.trim();
              if (t.isEmpty) return vendors.take(40);
              return vendors.where((x) => searchHas(x.name, t)).take(40);
            },
            onSelected: (v) => setState(() {
              _vendorId = v.id;
              _vendorName = v.name;
              _fillPrices();
            }),
            fieldViewBuilder: (ctx, controller, focus, onSubmit) => TextField(
              controller: controller,
              focusNode: focus,
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                labelText: '${l10n.erpColVendor} *',
                prefixIcon: const Icon(Icons.storefront_outlined),
                border: const OutlineInputBorder(),
                errorText: _tried && _vendorId == null ? l10n.poNeedVendor : null,
                // A vendor Odoo doesn't have yet (2026-12-18).
                suffixIcon: IconButton(
                  tooltip: l10n.vendorAddNew,
                  icon: const Icon(Icons.add_business_outlined),
                  onPressed: () async {
                    final v = await context.push<PoVendor>('/erp/purchase/test/vendors/new?pick=1');
                    if (v != null && mounted) {
                      setState(() {
                        _vendorId = v.id;
                        _vendorName = v.name;
                        _fillPrices();
                      });
                    }
                  },
                ),
              ),
            ),
          );

    // --- Per-line planning info (user 2026-12-17) ---------------------------
    Widget info(_Row r) {
      final p = r.product;
      if (p == null) return const SizedBox.shrink();
      final row = planning[p.id];
      final small = theme.textTheme.bodySmall;
      // This RFQ itself isn't "already ordered".
      final others = [for (final l in row?.openLines ?? const <OnOrderLine>[]) if (l.orderId != widget.orderId) l];
      final open = others.fold(0.0, (s, l) => s + l.open);
      final names = {for (final l in others) l.name}.toList();
      final namesText = names.length > 3 ? '${names.take(3).join(', ')} +${names.length - 3}' : names.join(', ');
      final vp = vendorPriceFor(data[p.id], _vendorId);
      final parts = <Widget>[];
      Widget line(IconData icon, String text, Color? color, {bool bold = false}) => Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, size: 15, color: color ?? theme.colorScheme.outline),
              const SizedBox(width: 4),
              Expanded(child: Text(text, style: small?.copyWith(color: color, fontWeight: bold ? FontWeight.w600 : null))),
            ]),
          );
      if (open > 0) {
        parts.add(line(Icons.local_shipping_outlined, l10n.poAlreadyOrdered(q(open), p.uom, namesText), Colors.orange.shade800, bold: true));
      }
      if (row != null && row.data.quoteOrders > 0) {
        parts.add(line(Icons.request_quote_outlined, l10n.poQuotedBy(row.data.quoteCustomers, row.data.quoteOrders, q(row.data.quoteQty), p.uom), Colors.blue.shade700, bold: true));
      }
      final stock = [
        l10n.poFreeStock(q(row?.free ?? p.total.free), p.uom),
        if (row?.monthsOfStock != null) l10n.reorderMonthsShort(row!.monthsOfStock!.toStringAsFixed(1)),
        if (row != null && row.hasSales) l10n.poSoldMonth(q(row.average)),
        if (row != null && row.hasSales) l10n.poMinMax(q(row.suggested.min), q(row.suggested.max)),
        if (vp != null) l10n.poVendorPrice(erpMoney(context, vp.price, vp.currency)),
      ].join(' · ');
      parts.add(line(Icons.inventory_2_outlined, stock, null));
      // Last price paid: to this vendor, else the newest from anyone.
      final buys = data[p.id]?.lastBuys ?? const <LastBuy>[];
      final last = buys.where((b) => b.vendorId == _vendorId).firstOrNull ?? buys.firstOrNull;
      if (last != null) {
        parts.add(line(
          Icons.history,
          l10n.poLastPaid(erpMoney(context, last.price, last.currency), last.uom, last.vendor, last.order, erpDay(context, last.day)),
          last.vendorId == _vendorId ? Colors.green.shade800 : null,
        ));
      }
      if (row != null && row.belowMin) {
        final after = row.position + (asked[p.id] ?? 0);
        parts.add(line(
          Icons.trending_down,
          after >= row.suggested.max
              ? l10n.poCoversMax
              : l10n.poBelowMin(q(row.toOrder), p.uom),
          after >= row.suggested.min ? Colors.green.shade700 : theme.colorScheme.error,
        ));
      }
      return Padding(padding: const EdgeInsets.only(top: 2), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: parts));
    }

    const qtyW = 110.0, priceW = 130.0, discW = 90.0, subW = 120.0, delW = 40.0, gap = 8.0, dragW = 28.0;
    final numbers = numberInputFormatters;

    Widget productBox(_Row r) {
      final p = r.product;
      return Autocomplete<ErpProduct>(
        key: ValueKey('p${identityHashCode(r)}'),
        initialValue: TextEditingValue(text: p?.displayName ?? ''),
        displayStringForOption: (x) => x.displayName,
        optionsBuilder: (v) {
          final hits = fuzzySearch(buyable, v.text, (x) => '${x.displayName} | ${x.ref} ${x.decorCode} ${x.color}', shownLength: (x) => x.displayName.length);
          r.hits = {for (final (x, h) in hits) x.id: h};
          return [for (final (x, _) in hits) x];
        },
        optionsViewBuilder: (ctx, onSelected, options) => _ProductOptions(options: options.toList(), hits: r.hits, onSelected: onSelected, planning: planning),
        onSelected: (x) {
          setState(() {
            r.product = x;
            r.price.text = '';
            _fillPrice(r, data);
            // From the Min / max: what's needed to reach max, else 1.
            final need = planning[x.id]?.toOrder ?? 0;
            if (r.qtyValue <= 1 && need > 0) r.qty.text = _Row._num(need);
          });
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) r.qtyFocus.requestFocus();
          });
        },
        fieldViewBuilder: (ctx, controller, focus, onSubmit) {
          r.productFocus = focus;
          return _tabTo(r.qtyFocus, TextField(
            controller: controller,
            focusNode: focus,
            onSubmitted: (_) => onSubmit(),
            decoration: box(hint: l10n.quoteProduct, error: _tried && p == null).copyWith(
              suffixIcon: p == null
                  ? null
                  : IconButton(
                      focusNode: r.infoFocus,
                      tooltip: l10n.poProductInfo,
                      icon: const Icon(Icons.info_outline, size: 20),
                      onPressed: () => showPoProductDialog(context, p, planning[p.id], meta, settings),
                    ),
            ),
          ));
        },
      );
    }

    TextField numBox(TextEditingController c, {String? label, String? hint, String? suffix, FocusNode? focus}) => TextField(
          controller: c,
          focusNode: focus,
          textAlign: TextAlign.end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: numbers,
          decoration: box(label: label, hint: hint, suffix: suffix),
          onChanged: (_) => setState(() {}),
        );

    Widget remove(_Row r, int i) => SizedBox(
          width: delW,
          height: 44,
          child: IconButton(
            focusNode: r.deleteFocus,
            tooltip: l10n.quoteRemoveLine,
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: () => setState(() => _rows.removeAt(i).dispose()),
          ),
        );

    Widget handle(int i) => SizedBox(
          width: dragW,
          height: 44,
          child: ReorderableDragStartListener(
            index: i,
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: Tooltip(message: l10n.quoteDragHint, child: Icon(Icons.drag_indicator, size: 20, color: theme.colorScheme.outline)),
            ),
          ),
        );

    Widget textLine(_Row r, int i) {
      final section = r.kind == 'section';
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        decoration: section
            ? BoxDecoration(color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(6))
            : null,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          handle(i),
          Expanded(
            child: _tabNext(
              r,
              TextField(
                controller: r.text,
                focusNode: r.lastFocus,
                minLines: 1,
                maxLines: section ? 1 : 4,
                style: section ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                decoration: box(hint: section ? l10n.quoteSectionHint : l10n.quoteNoteHint, error: _tried && r.text.text.trim().isEmpty),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          remove(r, i),
        ]),
      );
    }

    Widget wideLine(_Row r, int i) {
      if (!r.isProduct) return textLine(r, i);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          handle(i),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [productBox(r), info(r)])),
          const SizedBox(width: gap),
          SizedBox(width: qtyW, child: _tabTo(r.priceFocus, numBox(r.qty, suffix: r.product?.uom, focus: r.qtyFocus))),
          const SizedBox(width: gap),
          SizedBox(width: priceW, child: _tabTo(r.lastFocus, numBox(r.price, hint: l10n.poOdooPrice, focus: r.priceFocus))),
          const SizedBox(width: gap),
          SizedBox(width: discW, child: _tabNext(r, numBox(r.discount, suffix: '%', focus: r.lastFocus))),
          const SizedBox(width: gap),
          SizedBox(
            width: subW,
            height: 44,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(r.priceValue == null ? '–' : erpMoney(context, r.subtotal, ''), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ),
          ),
          remove(r, i),
        ]),
      );
    }

    Widget narrowLine(_Row r, int i) {
      if (!r.isProduct) return textLine(r, i);
      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [handle(i), Expanded(child: productBox(r)), remove(r, i)]),
            info(r),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: _tabTo(r.priceFocus, numBox(r.qty, label: l10n.quoteQty, suffix: r.product?.uom, focus: r.qtyFocus))),
              const SizedBox(width: gap),
              Expanded(child: _tabTo(r.lastFocus, numBox(r.price, label: l10n.quotePrice, hint: l10n.poOdooPrice, focus: r.priceFocus))),
              const SizedBox(width: gap),
              Expanded(child: _tabNext(r, numBox(r.discount, label: l10n.quoteDiscount, suffix: '%', focus: r.lastFocus))),
            ]),
          ]),
        ),
      );
    }

    final header = Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.dividerColor))),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        child: Row(children: [
          const SizedBox(width: dragW),
          Expanded(child: Text(l10n.quoteProduct)),
          const SizedBox(width: gap),
          SizedBox(width: qtyW, child: Text(l10n.quoteQty, textAlign: TextAlign.end)),
          const SizedBox(width: gap),
          SizedBox(width: priceW, child: Text(l10n.quotePrice, textAlign: TextAlign.end)),
          const SizedBox(width: gap),
          SizedBox(width: discW, child: Text(l10n.quoteDiscount, textAlign: TextAlign.end)),
          const SizedBox(width: gap),
          SizedBox(width: subW, child: Text(l10n.quoteSubtotal, textAlign: TextAlign.end)),
          const SizedBox(width: delW),
        ]),
      ),
    );

    final linesBlock = LayoutBuilder(builder: (ctx, c) {
      final wide = c.maxWidth >= 760;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (wide) header,
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: _rows.length,
          onReorderStart: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          onReorderItem: (from, to) => setState(() => _rows.insert(to, _rows.removeAt(from))),
          itemBuilder: (ctx, i) => KeyedSubtree(key: ObjectKey(_rows[i]), child: wide ? wideLine(_rows[i], i) : narrowLine(_rows[i], i)),
        ),
        const SizedBox(height: 4),
        Wrap(spacing: 4, children: [
          TextButton.icon(onPressed: () => _add(_Row.product()), icon: const Icon(Icons.add), label: Text(l10n.quoteAddLine)),
          TextButton.icon(onPressed: () => _add(_Row.text('section')), icon: const Icon(Icons.title), label: Text(l10n.quoteAddSection)),
          TextButton.icon(onPressed: () => _add(_Row.text('note')), icon: const Icon(Icons.sticky_note_2_outlined), label: Text(l10n.quoteAddNote)),
        ]),
        if (wide) Text(l10n.quoteTabHint, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
      ]);
    });

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l10n.poEditTitle(_order?.name ?? '') : l10n.poNew)),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              const TestDatabaseBanner(),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1150),
                    child: ListView(padding: const EdgeInsets.all(16), children: [
                      vendor,
                      const SizedBox(height: 16),
                      if (!_editing) ...[
                        Text(l10n.quoteCompany, style: theme.textTheme.labelLarge),
                        const SizedBox(height: 6),
                        SegmentedButton<int>(
                          segments: [
                            ButtonSegment(value: 1, label: Text(l10n.quoteCompanyWpc)),
                            ButtonSegment(value: 4, label: Text(l10n.quoteCompanyServiceCenter)),
                          ],
                          selected: {_companyId},
                          onSelectionChanged: (s) => setState(() => _companyId = s.first),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Wrap(spacing: 12, runSpacing: 12, children: [
                        SizedBox(
                          width: 260,
                          child: TextField(
                            readOnly: true,
                            controller: _plannedText..text = _planned == null ? l10n.quoteOdooDefault : erpDay(context, _planned),
                            mouseCursor: SystemMouseCursors.click,
                            decoration: box(label: l10n.erpColExpected).copyWith(prefixIcon: const Icon(Icons.event_outlined, size: 20)),
                            onTap: () async {
                              final now = DateTime.now();
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _planned ?? now.add(Duration(days: settings.leadDays)),
                                firstDate: DateTime(now.year, now.month, now.day),
                                lastDate: now.add(const Duration(days: 730)),
                              );
                              if (d != null) setState(() => _planned = d);
                            },
                          ),
                        ),
                        SizedBox(
                          width: 260,
                          child: TextField(
                            controller: _vendorRef,
                            decoration: box(label: l10n.erpFieldVendorRef).copyWith(prefixIcon: const Icon(Icons.tag, size: 20)),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 20),
                      Text(l10n.erpTabLines, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(l10n.poPriceHint, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      linesBlock,
                      const SizedBox(height: 16),
                      if (estimate > 0)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(l10n.poEstimate(erpMoney(context, estimate, '')), style: theme.textTheme.titleSmall),
                        ),
                      const SizedBox(height: 16),
                      Text(l10n.poTerms, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      TextField(controller: _note, minLines: 3, maxLines: 12, decoration: box(hint: l10n.poTermsHint)),
                      if (_tried && problems.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        for (final p in problems) Text('• ${problemText(p)}', style: TextStyle(color: theme.colorScheme.error)),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          if (!_editing)
                            Tooltip(
                              message: l10n.poCreateOrderHint,
                              child: OutlinedButton.icon(
                                onPressed: _busy ? null : () => _submit(order: true),
                                icon: const Icon(Icons.shopping_cart_checkout),
                                label: Text(l10n.poCreateOrder),
                              ),
                            ),
                          FilledButton.icon(
                            onPressed: _busy ? null : _submit,
                            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
                            label: Text(_editing ? l10n.quoteSaveChanges : l10n.poCreate),
                          ),
                        ],
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
    );
  }
}

/// Product list under the product box: name (matches in yellow) and, on the
/// right, whether it's already on order / quoted to customers.
class _ProductOptions extends StatelessWidget {
  const _ProductOptions({required this.options, required this.hits, required this.onSelected, required this.planning});
  final List<ErpProduct> options;
  final Map<int, FuzzyHit> hits;
  final AutocompleteOnSelected<ErpProduct> onSelected;
  final Map<int, ReorderRow> planning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final highlighted = AutocompleteHighlightedOption.of(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320, maxWidth: 680),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (ctx, i) {
              final p = options[i];
              final on = i == highlighted;
              if (on) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (ctx.mounted) Scrollable.ensureVisible(ctx, alignment: 0.5);
                });
              }
              final row = planning[p.id];
              final ordered = (row?.onOrder ?? 0) + (row?.onRfq ?? 0);
              return InkWell(
                onTap: () => onSelected(p),
                child: Container(
                  color: on ? theme.focusColor : null,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(children: [
                    Expanded(child: HighlightedText(p.displayName, hits[p.id]?.ranges ?? const [], maxLines: 2)),
                    if (ordered > 0) ...[
                      const SizedBox(width: 8),
                      Tooltip(message: l10n.reorderColOnOrder, child: Icon(Icons.local_shipping_outlined, size: 16, color: Colors.orange.shade800)),
                    ],
                    if ((row?.data.quoteOrders ?? 0) > 0) ...[
                      const SizedBox(width: 6),
                      Tooltip(message: l10n.reorderColQuoted, child: Icon(Icons.request_quote_outlined, size: 16, color: Colors.blue.shade700)),
                    ],
                    const SizedBox(width: 10),
                    Text(erpQty(context, p.total.free), style: theme.textTheme.bodySmall),
                  ]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Everything about ordering [p]: sales, stock, min / max, what's on order,
/// vendor prices, customers' open quotations (live, behind Sales access).
Future<void> showPoProductDialog(BuildContext context, ErpProduct p, ReorderRow? row, ErpProductsMeta meta, ReorderSettings settings) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      String q(double v) => erpQty(ctx, v);
      final title = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
      return Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(p.displayName, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                    Wrap(spacing: 10, runSpacing: 10, children: [
                      _Fact(l10n.reorderColAverage, row == null ? '–' : '${q(row.average)} ${p.uom}'),
                      _Fact(l10n.erpFree, '${q(row?.free ?? p.total.free)} ${p.uom}'),
                      if (row != null && row.data.inTransferQty > 0)
                        _Fact(l10n.reorderInTransfer, '${q(row.data.inTransferQty)} ${p.uom}'),
                      _Fact(l10n.reorderColOnOrder, row == null ? '–' : q(row.onOrder)),
                      _Fact(l10n.poOnRfqs, row == null ? '–' : q(row.onRfq)),
                      _Fact(l10n.reorderColQuoted, row == null ? '–' : l10n.poQuotedShort(row.data.quoteCustomers, q(row.data.quoteQty))),
                    ]),
                    if (row != null && row.hasSales) ...[
                      const SizedBox(height: 14),
                      Text(l10n.reorderMinMaxTitle, style: title),
                      const SizedBox(height: 4),
                      Text(
                        l10n.reorderExplain(
                          q(row.average), p.uom, settings.salesMonths, q(settings.coverMonths), q(row.suggested.min),
                          row.leadDays, q(row.suggested.max),
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        row.odoo == null ? l10n.reorderOdooNone : l10n.reorderOdooIs(q(row.odoo!.min), q(row.odoo!.max)),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    if (row != null && row.data.inTransfer.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(l10n.reorderInTransfer, style: title),
                      const SizedBox(height: 4),
                      Text(l10n.reorderInTransferNote, style: theme.textTheme.bodySmall),
                      for (final m in row.data.inTransfer)
                        Text('${m.ref}: ${m.from} → ${m.to} · ${q(m.qty)} ${p.uom}', style: theme.textTheme.bodySmall),
                    ],
                    const SizedBox(height: 14),
                    Text(l10n.poOpenOrders, style: title),
                    const SizedBox(height: 4),
                    if (row == null || row.openLines.isEmpty)
                      Text(l10n.poNoOpenOrders, style: theme.textTheme.bodySmall)
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 18,
                          headingRowHeight: 36,
                          dataRowMinHeight: 32,
                          dataRowMaxHeight: 38,
                          columns: [
                            DataColumn(label: Text(l10n.erpColNumber)),
                            DataColumn(label: Text(l10n.erpColVendor)),
                            DataColumn(label: Text(l10n.erpColStatus)),
                            DataColumn(label: Text(l10n.poOpenQty), numeric: true),
                            DataColumn(label: Text(l10n.erpColExpected)),
                          ],
                          rows: [
                            for (final l in row.openLines)
                              DataRow(cells: [
                                DataCell(Text(l.test ? '${l.name} (${l10n.poTestTag})' : l.name)),
                                DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 220), child: Text(l.vendor, overflow: TextOverflow.ellipsis))),
                                DataCell(Text(purchaseStateLabel(l10n, l.state))),
                                DataCell(Text(q(l.open))),
                                DataCell(Text(erpDay(ctx, l.planned))),
                              ]),
                          ],
                        ),
                      ),
                    if (row != null && row.data.lastBuys.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(l10n.poLastPrices, style: title),
                      for (final b in row.data.lastBuys)
                        Text(
                          '${b.vendor} · ${erpMoney(ctx, b.price, b.currency)} / ${b.uom} · ${b.order} · ${erpDay(ctx, b.day)} · ${q(b.qty)} ${b.uom}',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                    if (row != null && row.data.vendors.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(l10n.poVendorPrices, style: title),
                      for (final v in row.data.vendors)
                        Text(
                          '${v.name} · ${erpMoney(ctx, v.price, v.currency)}${v.minQty > 1 ? ' · ${l10n.poMinQty(q(v.minQty))}' : ''}'
                          '${settings.vendorLeadDays[v.id] != null ? ' · ${l10n.reorderLeadDays(settings.vendorLeadDays[v.id]!)}' : ''}',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => showQuoteStockDialog(ctx, p, meta, settings.warehouseId),
                        icon: const Icon(Icons.warehouse_outlined, size: 18),
                        label: Text(l10n.poStockPerWarehouse),
                      ),
                    ),
                    // Customers' open quotations + reserved stock (live Odoo; names behind Sales access).
                    ProductDemandSection(productId: p.id, warehouseId: settings.warehouseId, onOpen: () => Navigator.pop(ctx)),
                  ]),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(onPressed: () => Navigator.pop(ctx), child: Text(MaterialLocalizations.of(ctx).closeButtonLabel)),
              ),
            ]),
          ),
        ),
      );
    },
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(border: Border.all(color: theme.dividerColor), borderRadius: BorderRadius.circular(8)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: theme.textTheme.bodySmall),
        Text(value, style: theme.textTheme.titleSmall),
      ]),
    );
  }
}
