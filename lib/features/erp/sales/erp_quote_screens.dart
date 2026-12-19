import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/latin_digits.dart';
import '../../../core/app_user.dart';
import '../../../core/erp_access.dart';
import '../../../core/fuzzy_search.dart';
import '../../../core/providers.dart';
import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../clients/client.dart';
import '../../clients/client_search_widgets.dart' show HighlightedText;
import '../../clients/clients_repository.dart';
import '../../odoo/odoo_client_data.dart';
import '../../odoo/odoo_order_page.dart';
import '../../odoo/odoo_specs.dart';
import '../../users/users_repository.dart';
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../kit/erp_record_page.dart';
import '../kit/erp_spec.dart';
import '../products/erp_product.dart';
import '../products/erp_products_repository.dart';
import '../accounting/erp_accounting.dart';
import '../products/product_demand_view.dart';
import 'erp_quotes.dart';
import 'erp_sales.dart';

// Quotations from WPC on the Odoo TEST copy (ERP phase 2, 2026-12-15):
// /erp/sales/test (list), /erp/sales/test/new?client= (form),
// /erp/sales/test/:id (order page + Edit / Confirm / Cancel / Back to
// quotation), /erp/sales/test/:id/edit.

/// Banner on every page of this flow: nothing here reaches the live Odoo.
class TestDatabaseBanner extends StatelessWidget {
  const TestDatabaseBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.amber.shade100,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          Icon(Icons.science_outlined, color: Colors.amber.shade900),
          const SizedBox(width: 10),
          Expanded(child: Text(l10n.quoteTestBanner, style: TextStyle(color: Colors.amber.shade900))),
        ]),
      ),
    );
  }
}

/// `/erp/sales/test`: quotations made from WPC on the test copy.
class ErpTestQuotesScreen extends ConsumerWidget {
  const ErpTestQuotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = ref.watch(erpTestOrdersProvider);
    final orders = v.value ?? const <OdooOrder>[];
    final canQuote = ref.watch(erpAccessProvider).canQuote;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.quoteTestTitle)),
      floatingActionButton: canQuote
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/erp/sales/test/new'),
              icon: const Icon(Icons.add),
              label: Text(l10n.quoteNew),
            )
          : null,
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: v.isLoading && !v.hasValue
              ? const Center(child: CircularProgressIndicator())
              : orders.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.quoteTestEmpty, textAlign: TextAlign.center)))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                      itemCount: orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (_, i) {
                        final o = orders[i];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            onTap: () => context.push('/erp/sales/test/${o.id}'),
                            title: Text('${o.name} · ${o.customer.isNotEmpty ? o.customer : o.contact}', overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              [erpDay(context, o.date), o.salesperson, o.company].where((x) => x.isNotEmpty).join(' · '),
                              style: theme.textTheme.bodySmall,
                            ),
                            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(erpMoney(context, o.total, o.currency), style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              ErpPill(ErpStatus(odooStateLabel(l10n, o.state), _tone(o.state))),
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

ErpTone _tone(String state) => switch (state) {
      'sale' => ErpTone.done,
      'cancel' => ErpTone.danger,
      'sent' => ErpTone.info,
      _ => ErpTone.neutral,
    };

/// `/erp/sales/test/:id`: the order page with the quotation actions.
class ErpTestOrderScreen extends ConsumerWidget {
  const ErpTestOrderScreen({super.key, required this.orderId});
  final int orderId;

  Future<void> _run(BuildContext context, WidgetRef ref, OdooOrder o, String kind, {String? confirmText}) async {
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
    final v = ref.watch(erpTestOrderProvider(orderId));
    final o = v.value;
    if (o == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: v.isLoading ? const CircularProgressIndicator() : Text(v.hasError ? l10n.odooFailed('${v.error}') : l10n.quoteNotFound)),
      );
    }
    final can = quoteActions(o.state);
    final canQuote = ref.watch(erpAccessProvider).canQuote;
    final deliveries = ref.watch(erpTestOrderDeliveriesProvider(orderId)).value ?? const <ErpDelivery>[];
    final invoices = ref.watch(erpTestOrderInvoicesProvider(orderId)).value ?? const <ErpInvoice>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Column(children: [
      const TestDatabaseBanner(),
      if (o.partnerId != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: QuoteLangNote(partnerId: o.partnerId!, hint: false),
        ),
      if (o.pdfPreparing)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Row(children: [
            const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 8),
            Text(l10n.quotePdfPreparingShort, style: Theme.of(context).textTheme.bodySmall),
          ]),
        )
      else if (o.pdfSavedAt != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Row(children: [
            Icon(Icons.picture_as_pdf_outlined, size: 16, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.quotePdfSaved('${erpDay(context, o.pdfSavedAt)} ${DateFormat.Hm().format(o.pdfSavedAt!)}'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ]),
        ),
      if (o.isConfirmed || o.isCancelled || o.deliveryIds.isNotEmpty || o.invoiceIds.isNotEmpty) _TestDocsBar(order: o),
      Expanded(
        child: OdooOrderPage(
          logPath: 'erp_test_sale_orders/${o.id}',
          order: o,
          clientId: '',
          clientName: o.customer,
          fetchPdf: () => fetchOdooTestOrderPdf(o),
          extraTabs: [
            if (deliveries.isNotEmpty)
              ErpRecordTab(
                '${l10n.erpTabDeliveries} (${deliveries.length})',
                ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                  for (final d in deliveries)
                    ListTile(
                      leading: const Icon(Icons.local_shipping_outlined),
                      title: Text(d.name),
                      subtitle: Text([erpDay(context, d.day), d.warehouse, erpQty(context, d.qty)].where((x) => x.isNotEmpty).join(' · ')),
                      trailing: Wrap(spacing: 4, children: [for (final st in deliveryStatuses(l10n, d, today)) ErpPill(st)]),
                      onTap: () => context.push('/erp/sales/test/deliveries/${d.id}'),
                    ),
                ]),
              ),
            if (invoices.isNotEmpty)
              ErpRecordTab(
                '${l10n.erpInvoices} (${invoices.length})',
                ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                  for (final inv in invoices)
                    ListTile(
                      leading: const Icon(Icons.receipt_outlined),
                      title: Text(inv.name.isEmpty || inv.name == '/' ? l10n.erpDeliveryDraft : inv.name),
                      subtitle: Text([erpDay(context, inv.day), erpMoney(context, inv.total, inv.currency)].where((x) => x.isNotEmpty).join(' · ')),
                      trailing: Wrap(spacing: 4, children: [for (final st in invoiceStatuses(l10n, inv, today)) ErpPill(st)]),
                      onTap: () => context.push('/erp/sales/test/invoices/${inv.id}'),
                    ),
                ]),
              ),
            ErpRecordTab(
              l10n.quoteTermsTab,
              ListView(padding: const EdgeInsets.all(16), children: [
                if (o.templateName.isNotEmpty) Text(o.templateName, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                SelectableText(o.terms.isEmpty ? l10n.quoteNoTerms : o.terms),
              ]),
            ),
          ],
          extraActions: [
            if (canQuote && can.edit)
              OutlinedButton.icon(
                onPressed: () => context.push('/erp/sales/test/${o.id}/edit'),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.quoteEdit),
              ),
            if (canQuote && can.confirm)
              FilledButton.icon(
                onPressed: () => _run(context, ref, o, 'quote.confirm', confirmText: l10n.quoteConfirmAsk(o.name)),
                icon: const Icon(Icons.check),
                label: Text(l10n.quoteConfirm),
              ),
            if (canQuote && can.cancel)
              OutlinedButton.icon(
                onPressed: () => _run(context, ref, o, 'quote.cancel', confirmText: l10n.quoteCancelAsk(o.name)),
                icon: const Icon(Icons.block),
                label: Text(l10n.quoteCancel),
              ),
            if (canQuote && can.toDraft)
              OutlinedButton.icon(
                onPressed: () => _run(context, ref, o, 'quote.draft'),
                icon: const Icon(Icons.undo),
                label: Text(l10n.quoteToDraft),
              ),
            if (o.clientId != null)
              OutlinedButton.icon(
                onPressed: () => context.push('/clients/${o.clientId}'),
                icon: const Icon(Icons.store_outlined),
                label: Text(l10n.erpOpenClient),
              ),
          ],
        ),
      ),
    ]);
  }
}

/// Reads the order's deliveries / invoices from the test copy when the page
/// opens (they're made / validated in Odoo, not from WPC) and on Refresh.
class _TestDocsBar extends StatefulWidget {
  const _TestDocsBar({required this.order});
  final OdooOrder order;

  @override
  State<_TestDocsBar> createState() => _TestDocsBarState();
}

class _TestDocsBarState extends State<_TestDocsBar> {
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
      await refreshTestOrderDocs(widget.order.id, refresh: refresh);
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
          Expanded(child: Text(l10n.quoteDocsChecking, style: small)),
        ] else
          Expanded(
            child: Text(
              _error != null
                  ? l10n.odooFailed(_error!)
                  : at == null
                      ? ''
                      : l10n.quoteDocsChecked(DateFormat.Hm().format(DateTime.fromMillisecondsSinceEpoch(at))),
              style: _error != null ? small?.copyWith(color: Theme.of(context).colorScheme.error) : small,
            ),
          ),
        IconButton(
          tooltip: l10n.quoteDocsCheck,
          visualDensity: VisualDensity.compact,
          onPressed: _busy ? null : () => _check(true),
          icon: const Icon(Icons.refresh, size: 20),
        ),
      ]),
    );
  }
}

/// Share Odoo's PDF of a test delivery (delivery slip) or invoice.
class TestDocPdfButton extends StatefulWidget {
  const TestDocPdfButton({super.key, required this.delivery, required this.id, this.enabled = true});
  final bool delivery;
  final int id;
  final bool enabled;

  @override
  State<TestDocPdfButton> createState() => _TestDocPdfButtonState();
}

class _TestDocPdfButtonState extends State<TestDocPdfButton> {
  bool _busy = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final pdf = await fetchOdooTestDocPdf(delivery: widget.delivery, id: widget.id);
      if (pdf == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.quoteInvoiceNoPdf)));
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
    final icon = _busy
        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
        : const Icon(Icons.picture_as_pdf_outlined);
    final button = OutlinedButton.icon(
      onPressed: _busy || !widget.enabled ? null : _share,
      icon: icon,
      label: Text(l10n.odooSharePdf),
    );
    return widget.enabled ? button : Tooltip(message: l10n.quoteInvoiceNoPdf, child: button);
  }
}

/// "Sending to Odoo…" until the command is done; done = open the order.
/// [openBase] = where the order page lives (quotations, or test RFQs at
/// /erp/purchase/test); [onDone] runs instead of opening a page (min / max).
Future<void> showCommandProgress(
  BuildContext context,
  String commandId, {
  bool openOrder = false,
  String openBase = '/erp/sales/test',
  void Function(OdooCommand c)? onDone,
}) async {
  var fired = false;
  final orderId = await showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Consumer(builder: (ctx, ref, _) {
      final l10n = AppLocalizations.of(ctx);
      final c = ref.watch(odooCommandProvider(commandId)).value;
      if (c != null && c.status == 'done') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (fired) return;
          fired = true;
          if (Navigator.of(ctx).canPop()) Navigator.of(ctx).pop(c.orderId);
          onDone?.call(c);
        });
      }
      final failed = c?.status == 'failed';
      final conflict = c?.status == 'conflict';
      return AlertDialog(
        title: Text(failed ? l10n.quoteFailed : conflict ? l10n.quoteConflictTitle : l10n.quoteSending),
        content: SizedBox(
          width: 420,
          child: failed
              ? Text(c!.error)
              : conflict
                  ? Text(l10n.quoteConflict)
                  : Row(children: [
                      const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
                      const SizedBox(width: 16),
                      Expanded(child: Text(c?.status == 'running' ? l10n.quoteRunning : l10n.quoteQueued)),
                    ]),
        ),
        actions: [
          if (failed || conflict) TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.close)),
        ],
      );
    }),
  );
  if (openOrder && orderId != null && context.mounted) context.go('$openBase/$orderId');
}

/// One editable line of the form: a product, a section or a note.
class _Row {
  _Row.product({this.product, this.lineId, double qty = 1, double? price, double? discount, String details = ''})
      : kind = null,
        qty = TextEditingController(text: _num(qty)),
        price = TextEditingController(text: price == null ? (product == null ? '' : _num(product.price)) : _num(price)),
        discount = TextEditingController(text: discount == null || discount == 0 ? '' : _num(discount)),
        details = TextEditingController(text: details),
        text = TextEditingController(),
        basePrice = price ?? product?.price,
        baseProductId = product?.id,
        showDetails = details.isNotEmpty;

  _Row.text(String this.kind, {this.lineId, String text = ''})
      : qty = TextEditingController(),
        price = TextEditingController(),
        discount = TextEditingController(),
        details = TextEditingController(),
        text = TextEditingController(text: text),
        basePrice = null,
        baseProductId = null,
        showDetails = false;

  /// null = product; 'section' | 'note'.
  final String? kind;
  ErpProduct? product;
  final int? lineId;
  final TextEditingController qty, price, discount, details, text;

  /// The price the line starts from (the product's sales price, or the saved
  /// one): sent to Odoo only when changed, so Odoo's price list stays in charge.
  double? basePrice;
  final int? baseProductId;
  bool showDetails;

  /// The product box (given by the Autocomplete) and the line's last box.
  FocusNode? productFocus;
  final lastFocus = FocusNode();
  final qtyFocus = FocusNode();
  final priceFocus = FocusNode();

  /// "Add description": mouse only, Tab goes box to box.
  final addDetailsFocus = FocusNode(skipTraversal: true);
  final detailsFocus = FocusNode();

  /// The last product search's matches (highlights in the list).
  Map<int, FuzzyHit> hits = const {};

  /// The stock info button, left out of the Tab order.
  final infoFocus = FocusNode(skipTraversal: true);

  /// The line's delete button, left out of the Tab order.
  final deleteFocus = FocusNode(skipTraversal: true);

  bool get isProduct => kind == null;

  static String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : '$v';
  static double? _parse(String s) => double.tryParse(latinDigits(s).trim().replaceAll(',', '.'));

  void pick(ErpProduct p) {
    product = p;
    basePrice = p.price;
    price.text = _num(p.price);
  }

  double? get priceValue => _parse(price.text);
  double get qtyValue => _parse(qty.text) ?? 0;
  double get discountValue => _parse(discount.text) ?? 0;
  double get subtotal => qtyValue * (priceValue ?? 0) * (1 - discountValue / 100);

  QuoteLine? toLine() {
    if (kind == 'section') return QuoteLine.section(text.text, lineId: lineId);
    if (kind == 'note') return QuoteLine.note(text.text, lineId: lineId);
    final p = product;
    if (p == null) return null;
    final typed = priceValue;
    final base = basePrice;
    final d = details.text.trim();
    // A saved line with the same product: Odoo rewrites the line's text (and
    // may reprice it) when the product is sent again, so its current text
    // and price always go along.
    final kept = lineId != null && p.id == baseProductId;
    return QuoteLine(
      productId: p.id,
      qty: qtyValue,
      price: typed != null && (kept || base == null || (typed - base).abs() > 0.0001) ? typed : null,
      discount: discount.text.trim().isEmpty ? (lineId != null ? 0 : null) : _parse(discount.text),
      lineId: lineId,
      label: p.displayName,
      description: kept || d.isNotEmpty ? quoteLineText(p.displayName, d) : null,
    );
  }

  void dispose() {
    for (final c in [qty, price, discount, details, text]) {
      c.dispose();
    }
    lastFocus.dispose();
    qtyFocus.dispose();
    priceFocus.dispose();
    addDetailsFocus.dispose();
    detailsFocus.dispose();
    deleteFocus.dispose();
    infoFocus.dispose();
  }
}

/// `/erp/sales/test/new?client=` and `/erp/sales/test/:id/edit`.
class QuoteFormScreen extends ConsumerStatefulWidget {
  const QuoteFormScreen({super.key, this.clientId, this.orderId});
  final String? clientId;
  final int? orderId;

  @override
  ConsumerState<QuoteFormScreen> createState() => _QuoteFormScreenState();
}

class _QuoteFormScreenState extends ConsumerState<QuoteFormScreen> {
  Client? _client;
  int? _partnerId;
  int _companyId = 1;
  DateTime? _validity;
  final _customerRef = TextEditingController();
  final _validityText = TextEditingController();

  /// Terms typed for this quotation (sent only when changed).
  final _note = TextEditingController();
  int? _templateId;
  bool _templateSet = false;
  bool _editTerms = false;
  final List<_Row> _rows = [];
  bool _loaded = false;
  bool _busy = false;
  bool _tried = false;
  OdooOrder? _order;

  bool get _editing => widget.orderId != null;

  @override
  void dispose() {
    _customerRef.dispose();
    _validityText.dispose();
    _note.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  /// Fills the form once the data it needs is there.
  void _load(List<Client> clients, Map<int, ErpProduct> products) {
    if (_loaded) return;
    if (_editing) {
      final o = ref.read(erpTestOrderProvider(widget.orderId!)).value;
      if (o == null || products.isEmpty) return;
      _order = o;
      _partnerId = o.partnerId;
      _companyId = o.companyId ?? 1;
      _validity = o.validity;
      _customerRef.text = o.customerRef;
      _note.text = o.terms;
      _client = clients.where((c) => c.id == o.clientId).firstOrNull;
      for (final l in o.lines) {
        if (!l.isProduct) {
          _rows.add(_Row.text(l.kind, lineId: l.lineId, text: l.description));
        } else if (l.productId != null) {
          _rows.add(_Row.product(
            product: products[l.productId],
            lineId: l.lineId,
            qty: l.qty,
            price: l.priceUnit,
            discount: l.discount,
            details: quoteLineDetails(l.description, l.product),
          ));
        }
      }
    } else {
      if (widget.clientId != null) {
        if (clients.isEmpty) return;
        _client = clients.where((c) => c.id == widget.clientId).firstOrNull;
      }
      _rows.add(_Row.product());
    }
    _loaded = true;
  }

  /// Adds a line and puts the cursor in it.
  void _add(_Row r) {
    setState(() => _rows.add(r));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (r.isProduct ? r.productFocus : r.lastFocus)?.requestFocus();
    });
  }

  /// Tab on a line's last box goes to the NEXT line's first box (product, or
  /// the section / note text), in the order the lines are now — also after
  /// dragging (2026-12-16, user: Tab from a section moved above the product
  /// never reached the product); on the last line it adds a product line
  /// (like Odoo).
  /// Tab (not Shift+Tab) moves to [target]: the order inside a product line
  /// is product → quantity → price → discount, set by hand (Flutter's
  /// reading order went from the quantity to "Add description").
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

  Future<void> _submit(String templateTerms) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _tried = true);
    final lines = [for (final r in _rows) ?r.toLine()];
    final problems = quoteProblems(partnerId: _partnerId, companyId: _companyId, lines: lines);
    if (problems.isNotEmpty || _rows.any((r) => r.isProduct && r.product == null)) return;
    final me = ref.read(currentUserProvider).value;
    if (me == null) return;
    setState(() => _busy = true);
    try {
      final validity = _validity == null
          ? null
          : '${_validity!.year}-${_validity!.month.toString().padLeft(2, '0')}-${_validity!.day.toString().padLeft(2, '0')}';
      // Terms go only when changed: otherwise Odoo keeps / fills them from the template.
      final terms = _note.text.trim();
      final base = _editing ? (_order?.terms ?? '') : templateTerms;
      final payload = <String, Object?>{
        'validity': validity,
        'customerRef': _customerRef.text.trim(),
        'lines': [for (final l in lines) l.toMap()],
        if (_editTerms && terms.isNotEmpty && terms != base.trim()) 'note': terms,
      };
      final String id;
      if (_editing) {
        id = await sendOdooCommand(me.id, 'quote.update', {...payload, 'orderId': widget.orderId, 'baseWriteDate': _order?.writeDate});
      } else {
        id = await sendOdooCommand(me.id, 'quote.create', {
          ...payload,
          'clientId': _client?.id,
          'partnerId': _partnerId,
          'companyId': _companyId,
          'templateId': ?_templateId,
        });
      }
      if (mounted) await showCommandProgress(context, id, openOrder: true);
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
    final me = ref.watch(currentUserProvider).value;
    final access = ref.watch(erpAccessProvider);
    final allClients = ref.watch(allClientsProvider).value ?? const <Client>[];
    final users = ref.watch(usersProvider).value ?? const <AppUser>[];
    final productList = ref.watch(erpProductsProvider).value ?? const <ErpProduct>[];
    final meta = ref.watch(erpProductsMetaProvider).value ?? ErpProductsMeta.empty;
    final products = {for (final p in productList) p.id: p};
    if (_editing) ref.watch(erpTestOrderProvider(widget.orderId!));
    _load(allClients, products);

    if (me == null || !access.canQuote) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.quoteNotAllowed)));
    }
    final clients = quotableClients(allClients, me, access.of(ErpArea.sales), users)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final sellable = [
      for (final p in productList)
        if (p.saleOk && p.active && !p.gone && (p.company == null || p.company == _companyId)) p,
    ];
    final lines = [for (final r in _rows) ?r.toLine()];
    final problems = quoteProblems(partnerId: _partnerId, companyId: _companyId, lines: lines);
    // Stock: the warehouse serving this client, and what the whole quotation
    // asks of each product (2026-12-16, user).
    final warehouseId = quoteWarehouseFor(
      companyId: _companyId,
      lat: _client?.lat,
      lng: _client?.lng,
      city: _client?.city ?? '',
    );
    final warehouseName = meta.warehouses.where((w) => w.id == warehouseId).firstOrNull?.name ?? '';
    final asked = <int, double>{};
    for (final r in _rows) {
      if (r.isProduct && r.product != null) asked[r.product!.id] = (asked[r.product!.id] ?? 0) + r.qtyValue;
    }
    String whName(int id) => meta.warehouses.where((w) => w.id == id).firstOrNull?.name ?? '#$id';
    String qtyText(double v) => erpQty(context, v);
    final estimate = _rows.fold<double>(0, (s, r) => s + (r.isProduct ? r.subtotal : 0));
    String problemText(QuoteProblem p) => switch (p) {
          QuoteProblem.noCustomer => l10n.quoteNeedCustomer,
          QuoteProblem.noCompany => l10n.quoteNeedCompany,
          QuoteProblem.noLines => l10n.quoteNeedLines,
          QuoteProblem.badQty => l10n.quoteBadQty,
          QuoteProblem.badPrice => l10n.quoteBadPrice,
          QuoteProblem.badDiscount => l10n.quoteBadDiscount,
          QuoteProblem.emptyText => l10n.quoteNeedText,
        };

    // Quotation template (= Odoo's terms): the company's default until picked.
    final templates = quoteTemplatesFor(meta.quoteTemplates, _companyId);
    if (!_editing && !_templateSet && meta.quoteTemplates.isNotEmpty) {
      _templateSet = true;
      _templateId = meta.defaultTemplates[_companyId];
    }
    final template = templates.where((t) => t.id == _templateId).firstOrNull;
    final templateTerms = template?.terms ?? '';

    final links = _client == null ? null : ref.watch(odooLinkProvider(_client!.id));
    final linkList = links?.value ?? const <({int id, String name})>[];
    if (!_editing && links != null && links.hasValue && linkList.isNotEmpty && !linkList.any((l) => l.id == _partnerId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _partnerId = linkList.first.id);
      });
    }

    final errorColor = theme.colorScheme.error;
    InputDecoration box({String? label, String? hint, String? suffix, bool error = false, TextStyle? hintStyle}) => InputDecoration(
          isDense: true,
          labelText: label,
          hintText: hint,
          hintStyle: hintStyle,
          suffixText: suffix,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          border: const OutlineInputBorder(),
          enabledBorder: error ? OutlineInputBorder(borderSide: BorderSide(color: errorColor)) : null,
        );

    final customer = _editing
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.store_outlined),
              title: Text(_order?.customer ?? ''),
              subtitle: Text(_order?.contact ?? ''),
            ),
            if (_order?.partnerId != null) QuoteLangNote(partnerId: _order!.partnerId!),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Autocomplete<Client>(
              key: ValueKey(_client?.id),
              initialValue: TextEditingValue(text: _client?.name ?? ''),
              displayStringForOption: (c) => c.name,
              optionsBuilder: (v) {
                final q = v.text.trim();
                if (q.isEmpty) return clients.take(30);
                return clients.where((c) => searchHas('${c.name} ${c.aliases.join(' ')} ${c.city}', q)).take(30);
              },
              onSelected: (c) => setState(() {
                _client = c;
                _partnerId = null;
              }),
              fieldViewBuilder: (ctx, controller, focus, onSubmit) => TextField(
                controller: controller,
                focusNode: focus,
                decoration: InputDecoration(
                  labelText: '${l10n.quoteCustomer} *',
                  prefixIcon: const Icon(Icons.store_outlined),
                  border: const OutlineInputBorder(),
                  errorText: _tried && _partnerId == null ? l10n.quoteNeedCustomer : null,
                ),
              ),
            ),
            if (links != null) ...[
              const SizedBox(height: 8),
              if (links.isLoading)
                const LinearProgressIndicator()
              else if (linkList.isEmpty)
                Text(l10n.quoteNotLinked, style: TextStyle(color: theme.colorScheme.error))
              else if (linkList.length > 1)
                DropdownButtonFormField<int>(
                  initialValue: linkList.any((l) => l.id == _partnerId) ? _partnerId : null,
                  decoration: InputDecoration(labelText: l10n.quoteOdooContact, border: const OutlineInputBorder()),
                  items: [for (final l in linkList) DropdownMenuItem(value: l.id, child: Text(l.name, overflow: TextOverflow.ellipsis))],
                  onChanged: (v) => setState(() => _partnerId = v),
                )
              else
                Text(l10n.quoteOdooContactIs(linkList.first.name), style: theme.textTheme.bodySmall),
              if (_partnerId != null) ...[const SizedBox(height: 6), QuoteLangNote(partnerId: _partnerId!)],
            ],
          ]);

    // --- Lines (Odoo-like table on wide screens, cards on phones) ---------
    const qtyW = 110.0, priceW = 130.0, discW = 90.0, subW = 120.0, delW = 40.0, gap = 8.0, dragW = 28.0;
    final numbers = numberInputFormatters;

    Widget productBox(_Row r, int i) {
      final p = r.product;
      return Autocomplete<ErpProduct>(
        // One key per line, NOT per product: a new key after a pick rebuilt
        // the box with a new focus node and Tab then jumped back to an
        // earlier box (2026-12-16, user).
        key: ValueKey('p${identityHashCode(r)}'),
        initialValue: TextEditingValue(text: p?.displayName ?? ''),
        displayStringForOption: (x) => x.displayName,
        // Loose word-by-word search, best first (2026-12-16, user: "002 snk
        // 18" → SW 002 Senkron 18mm), matched letters in yellow.
        optionsBuilder: (v) {
          final hits = fuzzySearch(
            sellable,
            v.text,
            (x) => '${x.displayName} | ${x.ref} ${x.decorCode} ${x.color}',
            shownLength: (x) => x.displayName.length,
          );
          r.hits = {for (final (x, h) in hits) x.id: h};
          return [for (final (x, _) in hits) x];
        },
        optionsViewBuilder: (ctx, onSelected, options) => _ProductOptions(
          options: options.toList(),
          hits: r.hits,
          onSelected: onSelected,
        ),
        // Picked (Enter or click): on to the quantity, like Odoo.
        onSelected: (x) {
          setState(() => r.pick(x));
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) r.qtyFocus.requestFocus();
          });
        },
        fieldViewBuilder: (ctx, controller, focus, onSubmit) {
          r.productFocus = focus;
          return _tabTo(r.qtyFocus, TextField(
            controller: controller,
            focusNode: focus,
            // Enter picks the highlighted product (without this it only
            // closed the list).
            onSubmitted: (_) => onSubmit(),
            decoration: box(hint: l10n.quoteProduct, error: _tried && p == null).copyWith(
              suffixIcon: p == null
                  ? null
                  : IconButton(
                      focusNode: r.infoFocus,
                      tooltip: l10n.quoteStockInfo,
                      icon: const Icon(Icons.info_outline, size: 20),
                      onPressed: () => showQuoteStockDialog(context, p, meta, warehouseId),
                    ),
            ),
          ));
        },
      );
    }

    // Only when short: the list stays clean otherwise.
    Widget stockWarning(_Row r) {
      final p = r.product;
      if (p == null) return const SizedBox.shrink();
      final short = quoteStockShort(
        product: p,
        asked: asked[p.id] ?? 0,
        warehouseId: warehouseId,
        warehouses: meta.warehouses,
        companyId: _companyId,
      );
      if (short == null) return const SizedBox.shrink();
      final color = Colors.orange.shade800;
      final main = short.free <= 0
          ? l10n.quoteStockNone(warehouseName, qtyText(short.asked), p.uom)
          : l10n.quoteStockShort(qtyText(short.free), p.uom, warehouseName, qtyText(short.asked));
      final other = short.elsewhere.isEmpty
          ? ''
          : ' · ${l10n.quoteStockElsewhere([for (final (id, f) in short.elsewhere) '${whName(id)} (${qtyText(f)})'].join(', '))}';
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.warning_amber_rounded, size: 16, color: color),
          const SizedBox(width: 4),
          Expanded(child: Text('$main$other', style: theme.textTheme.bodySmall?.copyWith(color: color))),
        ]),
      );
    }

    Widget details(_Row r) => r.showDetails
        ? Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _tabTo(r.qtyFocus, TextField(
              controller: r.details,
              focusNode: r.detailsFocus,
              minLines: 1,
              maxLines: 4,
              style: theme.textTheme.bodySmall,
              decoration: box(hint: l10n.quoteDescription),
            )),
          )
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              focusNode: r.addDetailsFocus,
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 4)),
              onPressed: () {
                setState(() => r.showDetails = true);
                WidgetsBinding.instance.addPostFrameCallback((_) => r.detailsFocus.requestFocus());
              },
              icon: const Icon(Icons.notes, size: 16),
              label: Text(l10n.quoteAddDescription, style: theme.textTheme.bodySmall),
            ),
          );

    TextField numBox(TextEditingController c, {String? label, String? suffix, FocusNode? focus}) => TextField(
          controller: c,
          focusNode: focus,
          textAlign: TextAlign.end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: numbers,
          decoration: box(label: label, suffix: suffix),
          onChanged: (_) => setState(() {}),
        );

    Widget remove(_Row r, int i) => SizedBox(
          width: delW,
          height: 44,
          // Not in the Tab order: Tab goes box to box, line to line.
          child: IconButton(
            focusNode: r.deleteFocus,
            tooltip: l10n.quoteRemoveLine,
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: () => setState(() => _rows.removeAt(i).dispose()),
          ),
        );

    // Drag handle: lines and sections are moved like in Odoo (user 2026-12-15).
    Widget handle(int i) => SizedBox(
          width: dragW,
          height: 44,
          child: ReorderableDragStartListener(
            index: i,
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: Tooltip(
                message: l10n.quoteDragHint,
                child: Icon(Icons.drag_indicator, size: 20, color: theme.colorScheme.outline),
              ),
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
                style: section
                    ? theme.textTheme.titleSmall
                    : theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                decoration: box(
                  hint: section ? l10n.quoteSectionHint : l10n.quoteNoteHint,
                  error: _tried && r.text.text.trim().isEmpty,
                ),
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
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          handle(i),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [productBox(r, i), stockWarning(r), details(r)])),
          const SizedBox(width: gap),
          SizedBox(width: qtyW, child: _tabTo(r.priceFocus, numBox(r.qty, suffix: r.product?.uom, focus: r.qtyFocus))),
          const SizedBox(width: gap),
          SizedBox(width: priceW, child: _tabTo(r.lastFocus, numBox(r.price, focus: r.priceFocus))),
          const SizedBox(width: gap),
          SizedBox(width: discW, child: _tabNext(r, numBox(r.discount, suffix: '%', focus: r.lastFocus))),
          const SizedBox(width: gap),
          SizedBox(
            width: subW,
            height: 44,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(erpMoney(context, r.subtotal, ''), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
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
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [handle(i), Expanded(child: productBox(r, i)), remove(r, i)]),
            stockWarning(r),
            details(r),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: _tabTo(r.priceFocus, numBox(r.qty, label: l10n.quoteQty, suffix: r.product?.uom, focus: r.qtyFocus))),
              const SizedBox(width: gap),
              Expanded(child: _tabTo(r.lastFocus, numBox(r.price, label: l10n.quotePrice, focus: r.priceFocus))),
              const SizedBox(width: gap),
              Expanded(child: _tabNext(r, numBox(r.discount, label: l10n.quoteDiscount, suffix: '%', focus: r.lastFocus))),
            ]),
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text('${l10n.quoteSubtotal}: ${erpMoney(context, r.subtotal, '')}', style: theme.textTheme.bodyMedium),
            ),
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
          // A focused text box would be dragged with its cursor anchors.
          onReorderStart: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          onReorderItem: (from, to) => setState(() => _rows.insert(to, _rows.removeAt(from))),
          itemBuilder: (ctx, i) => KeyedSubtree(
            key: ObjectKey(_rows[i]),
            child: wide ? wideLine(_rows[i], i) : narrowLine(_rows[i], i),
          ),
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

    // --- Terms ------------------------------------------------------------
    final shownTerms = _editing ? (_order?.terms ?? '') : templateTerms;
    final termsBlock = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l10n.quoteTerms, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      if (!_editing)
        if (meta.quoteTemplates.isEmpty)
          Text(l10n.quoteTermsLoading, style: theme.textTheme.bodySmall)
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 360,
              child: DropdownButtonFormField<int?>(
                key: ValueKey('tmpl$_companyId'),
                initialValue: template?.id,
                isDense: true,
                isExpanded: true,
                decoration: box(label: l10n.quoteTemplate),
                items: [
                  DropdownMenuItem<int?>(value: null, child: Text(l10n.quoteNoTemplate)),
                  for (final t in templates) DropdownMenuItem<int?>(value: t.id, child: Text(t.name, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() {
                  _templateId = v;
                  if (_editTerms) _note.text = templates.where((t) => t.id == v).firstOrNull?.terms ?? '';
                }),
              ),
            ),
          ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(l10n.quoteEditTerms),
        value: _editTerms,
        onChanged: (v) => setState(() {
          _editTerms = v;
          if (v && (_note.text.trim().isEmpty || !_editing)) _note.text = shownTerms;
        }),
      ),
      if (_editTerms)
        TextField(controller: _note, minLines: 4, maxLines: 14, decoration: box(label: l10n.quoteTerms))
      else if (shownTerms.isNotEmpty)
        Container(
          constraints: const BoxConstraints(maxHeight: 220),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(border: Border.all(color: theme.dividerColor), borderRadius: BorderRadius.circular(6)),
          child: SingleChildScrollView(child: SelectableText(shownTerms, style: theme.textTheme.bodySmall)),
        )
      else
        Text(l10n.quoteNoTerms, style: theme.textTheme.bodySmall),
      if (!_editing && !_editTerms && shownTerms.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(l10n.quoteTermsFromTemplate, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
      ],
    ]);

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l10n.quoteEditTitle(_order?.name ?? '') : l10n.quoteNew)),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              const TestDatabaseBanner(),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: ListView(padding: const EdgeInsets.all(16), children: [
                      customer,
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
                          onSelectionChanged: (s) => setState(() {
                            _companyId = s.first;
                            _templateId = meta.defaultTemplates[_companyId];
                            if (_editTerms) {
                              _note.text =
                                  quoteTemplatesFor(meta.quoteTemplates, _companyId).where((t) => t.id == _templateId).firstOrNull?.terms ?? '';
                            }
                          }),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Wrap(spacing: 12, runSpacing: 12, children: [
                        // Same field type, width and height for both (user 2026-12-15).
                        SizedBox(
                          width: 260,
                          child: TextField(
                            readOnly: true,
                            controller: _validityText
                              ..text = _validity == null ? l10n.quoteOdooDefault : erpDay(context, _validity),
                            mouseCursor: SystemMouseCursors.click,
                            decoration: box(label: l10n.erpColValidUntil)
                                .copyWith(prefixIcon: const Icon(Icons.event_outlined, size: 20)),
                            onTap: () async {
                              final now = DateTime.now();
                              final d = await showDatePicker(
                                context: context,
                                initialDate: _validity ?? now.add(const Duration(days: 30)),
                                firstDate: DateTime(now.year, now.month, now.day),
                                lastDate: now.add(const Duration(days: 365)),
                              );
                              if (d != null) setState(() => _validity = d);
                            },
                          ),
                        ),
                        SizedBox(
                          width: 260,
                          child: TextField(
                            controller: _customerRef,
                            decoration: box(label: l10n.quoteCustomerRef)
                                .copyWith(prefixIcon: const Icon(Icons.tag, size: 20)),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 20),
                      Text(l10n.erpTabLines, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(l10n.quotePriceHint, style: theme.textTheme.bodySmall),
                      if (warehouseName.isNotEmpty)
                        Text(
                          meta.syncedAt == null
                              ? l10n.quoteStockFrom(warehouseName)
                              : l10n.quoteStockFromAt(warehouseName, '${erpDay(context, meta.syncedAt)} ${DateFormat.Hm().format(meta.syncedAt!)}'),
                          style: theme.textTheme.bodySmall,
                        ),
                      const SizedBox(height: 8),
                      linesBlock,
                      const SizedBox(height: 16),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(l10n.quoteEstimate(erpMoney(context, estimate, 'SAR')), style: theme.textTheme.titleSmall),
                      ),
                      const SizedBox(height: 20),
                      termsBlock,
                      if (_tried && problems.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        for (final p in problems) Text('• ${problemText(p)}', style: TextStyle(color: theme.colorScheme.error)),
                      ],
                      const SizedBox(height: 16),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FilledButton.icon(
                          onPressed: _busy ? null : () => _submit(templateTerms),
                          icon: _busy
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.send),
                          label: Text(_editing ? l10n.quoteSaveChanges : l10n.quoteCreate),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
    );
  }
}

/// The product list under the product box: names with the matched letters
/// in yellow, sales price on the right; arrow keys move like Autocomplete's own.
class _ProductOptions extends StatelessWidget {
  const _ProductOptions({required this.options, required this.hits, required this.onSelected});
  final List<ErpProduct> options;
  final Map<int, FuzzyHit> hits;
  final AutocompleteOnSelected<ErpProduct> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlighted = AutocompleteHighlightedOption.of(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320, maxWidth: 640),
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
              return InkWell(
                onTap: () => onSelected(p),
                child: Container(
                  color: on ? theme.focusColor : null,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(children: [
                    Expanded(child: HighlightedText(p.displayName, hits[p.id]?.ranges ?? const [], maxLines: 2)),
                    if (p.price > 0) ...[
                      const SizedBox(width: 12),
                      Text(erpMoney(context, p.price, ''), style: theme.textTheme.bodySmall),
                    ],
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

/// "Odoo makes this quotation in Arabic": the customer's language in Odoo
/// (2026-12-16, user: shown, changed in Odoo on the contact). [hint] adds how
/// to change it.
class QuoteLangNote extends ConsumerWidget {
  const QuoteLangNote({super.key, required this.partnerId, this.hint = true});
  final int partnerId;
  final bool hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = ref.watch(odooPartnerLangProvider(partnerId));
    final String text;
    if (v.isLoading) {
      text = l10n.quoteLangChecking;
    } else if (v.hasError) {
      text = l10n.quoteLangUnknown;
    } else {
      text = switch (v.value) {
        QuoteLang.arabic => l10n.quoteLangIs(l10n.quoteLangArabic),
        QuoteLang.english => l10n.quoteLangIs(l10n.quoteLangEnglish),
        null => l10n.quoteLangNotSet,
      };
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.translate, size: 16, color: theme.colorScheme.primary),
      const SizedBox(width: 6),
      Expanded(
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: text, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (hint && !v.isLoading) TextSpan(text: ' – ${l10n.quoteLangHint}'),
          ]),
          style: theme.textTheme.bodySmall,
        ),
      ),
    ]);
  }
}

/// Every warehouse's stock of [p] (2026-12-16, user: the info icon on a
/// quotation line). The client's warehouse is marked.
Future<void> showQuoteStockDialog(BuildContext context, ErpProduct p, ErpProductsMeta meta, int clientWarehouse) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      String q(double v) => erpQty(ctx, v);
      final rows = [
        for (final w in meta.warehouses) (w, p.stock[w.id] ?? const ErpStock()),
      ];
      final total = p.total;
      DataRow row(String name, ErpStock s, {bool mine = false, bool bold = false}) {
        final style = TextStyle(fontWeight: mine || bold ? FontWeight.w700 : null);
        Text n(double v) => Text(q(v), style: style.copyWith(color: v < 0 ? theme.colorScheme.error : null));
        return DataRow(
          color: mine ? WidgetStatePropertyAll(theme.colorScheme.primaryContainer.withValues(alpha: 0.5)) : null,
          cells: [
            DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
              Text(name, style: style),
              if (mine) ...[
                const SizedBox(width: 6),
                Text('(${l10n.quoteStockThisClient})', style: theme.textTheme.bodySmall),
              ],
            ])),
            DataCell(n(s.onHand)),
            DataCell(n(s.reserved)),
            DataCell(n(s.free)),
            DataCell(n(s.incoming)),
            DataCell(n(s.forecast)),
          ],
        );
      }

      // A plain Dialog, not AlertDialog: AlertDialog measures its content's
      // intrinsic size, which the Reserved / quotations tables can't give.
      return Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(p.displayName, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            if (!p.storable)
              Text(l10n.quoteStockNotTracked, style: theme.textTheme.bodySmall)
            else ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 20,
                  headingRowHeight: 40,
                  dataRowMinHeight: 36,
                  dataRowMaxHeight: 40,
                  columns: [
                    DataColumn(label: Text(l10n.erpWarehouse)),
                    DataColumn(label: Text(l10n.erpOnHand), numeric: true),
                    DataColumn(label: Text(l10n.erpReserved), numeric: true),
                    DataColumn(label: Text(l10n.erpFree), numeric: true),
                    DataColumn(label: Text(l10n.erpIncoming), numeric: true),
                    DataColumn(label: Text(l10n.erpForecast), numeric: true),
                  ],
                  rows: [
                    for (final (w, s) in rows) row(w.name, s, mine: w.id == clientWarehouse),
                    row(l10n.quoteStockTotal, total, bold: true),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text('${l10n.erpColUom}: ${p.uom}', style: theme.textTheme.bodySmall),
              // Who the reserved stock is for + open quotations (live Odoo).
              ProductDemandSection(productId: p.id, warehouseId: clientWarehouse, onOpen: () => Navigator.pop(ctx)),
            ],
            if (meta.syncedAt != null)
              Text(
                l10n.quoteStockAsOf('${erpDay(ctx, meta.syncedAt)} ${DateFormat.Hm().format(meta.syncedAt!)}'),
                style: theme.textTheme.bodySmall,
              ),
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
