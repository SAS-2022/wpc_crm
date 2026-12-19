import 'package:flutter/material.dart';
import '../../../core/latin_digits.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../products/erp_product.dart';
import '../products/erp_products_repository.dart';
import '../products/erp_products_screen.dart' show ErpSyncButton;
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner, showCommandProgress;
import '../sales/erp_quotes.dart' show sendOdooCommand;
import 'erp_po.dart';
import 'erp_po_screens.dart' show showPoProductDialog;
import 'erp_reorder.dart';
import '../../history/change_log_pane.dart';

// `/erp/purchase/reorder` "Min / max" (ERP phase 2, Purchasing, 2026-12-17):
// the settings (dynamic: months of sales, months of stock to keep, lead
// time, per-vendor lead time, replenishment warehouse), then every product
// with its average sales, free stock, what's on order / quoted, the
// calculated min / max next to Odoo's, and what to order. Actions on the
// rows shown: write the calculated min / max to Odoo (TEST database), or
// start an RFQ with the products below min.

class ErpReorderScreen extends ConsumerWidget {
  const ErpReorderScreen({super.key});

  Future<void> _apply(BuildContext context, WidgetRef ref, List<ReorderRow> rows) async {
    final l10n = AppLocalizations.of(context);
    final settings = ref.read(reorderSettingsProvider).value ?? const ReorderSettings();
    final meta = ref.read(erpProductsMetaProvider).value ?? ErpProductsMeta.empty;
    final wh = meta.warehouses.where((w) => w.id == settings.warehouseId).firstOrNull?.name ?? '#${settings.warehouseId}';
    final items = [for (final r in rows.take(300)) {'productId': r.product.id, 'min': r.suggested.min, 'max': r.suggested.max}];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.reorderApplyTitle),
        content: Text(l10n.reorderApplyAsk(items.length, wh) + (rows.length > 300 ? '\n${l10n.reorderApplyLimit}' : '')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.reorderApply)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final uid = ref.read(currentUserProvider).value?.id;
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final id = await sendOdooCommand(uid, 'minmax.apply', {'items': items});
    if (!context.mounted) return;
    await showCommandProgress(context, id, onDone: (c) {
      final r = c.result;
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.reorderApplied('${r['updated'] ?? 0}', '${r['created'] ?? 0}', '${r['unchanged'] ?? 0}', '${r['failed'] ?? 0}')),
      ));
    });
  }

  void _rfq(BuildContext context, List<ReorderRow> rows) {
    pendingRfqDraft = RfqDraft(
      vendorId: commonVendor(rows),
      lines: [for (final r in rows) (productId: r.product.id, qty: r.toOrder)],
    );
    context.push('/erp/purchase/test/new');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rows = ref.watch(reorderRowsProvider).values.toList();
    final v = ref.watch(erpReorderProvider);
    final at = ref.watch(erpReorderMetaProvider).value;
    final canBuy = ref.watch(erpAccessProvider).canPurchase;
    final meta = ref.watch(erpProductsMetaProvider).value ?? ErpProductsMeta.empty;
    final settings = ref.watch(reorderSettingsProvider).value ?? const ReorderSettings();
    String q(double x) => erpQty(context, x);
    return WithChangeLog(
      path: canBuy ? 'erp_meta/reorderTest' : null,
      child: Scaffold(
      appBar: AppBar(
        title: Text(l10n.reorderTitle),
        actions: [
          if (canBuy) const ChangeLogButton(path: 'erp_meta/reorderTest'),
          ErpSyncButton(syncedAt: at, what: 'reorder'),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(children: [
        if (canBuy) const TestDatabaseBanner(),
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: _SettingsCard(editable: canBuy)),
        Expanded(
          child: v.isLoading && !v.hasValue
              ? const Center(child: CircularProgressIndicator())
              : rows.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.reorderFirstSync, textAlign: TextAlign.center)))
                  : ErpListView<ReorderRow>(
                      spec: reorderSpec(l10n, qty: q),
                      items: rows,
                      onOpen: (r) => showPoProductDialog(context, r.product, r, meta, settings),
                      actions: canBuy
                          ? (result, view) {
                              final differ = [for (final r in result.rows) if (r.differsFromOdoo) r];
                              final below = [for (final r in result.rows) if (r.belowMin) r];
                              return [
                                OutlinedButton.icon(
                                  onPressed: differ.isEmpty ? null : () => _apply(context, ref, differ),
                                  icon: const Icon(Icons.tune),
                                  label: Text(l10n.reorderApplyButton(differ.length)),
                                ),
                                FilledButton.icon(
                                  onPressed: below.isEmpty ? null : () => _rfq(context, below),
                                  icon: const Icon(Icons.add_shopping_cart),
                                  label: Text(l10n.reorderRfqButton(below.length)),
                                ),
                              ];
                            }
                          : null,
                      summary: (result, view) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(l10n.reorderSummaryHint, style: theme.textTheme.bodySmall),
                      ),
                    ),
        ),
      ]),
    ),
    );
  }
}

/// The min / max settings, folded by default.
class _SettingsCard extends ConsumerStatefulWidget {
  const _SettingsCard({required this.editable});
  final bool editable;

  @override
  ConsumerState<_SettingsCard> createState() => _SettingsCardState();
}

class _SettingsCardState extends ConsumerState<_SettingsCard> {
  ReorderSettings? _draft;
  bool _busy = false;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final d = _draft;
    if (d == null) return;
    setState(() => _busy = true);
    try {
      await saveReorderSettings(d);
      if (mounted) {
        setState(() => _draft = null);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.reorderSettingsSaved)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addVendor(ReorderSettings s) async {
    final l10n = AppLocalizations.of(context);
    final vendors = ref.read(poVendorsProvider);
    PoVendor? picked;
    final days = TextEditingController(text: '${s.leadDays}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.reorderVendorLeadAdd),
        content: SizedBox(
          width: 420,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Autocomplete<PoVendor>(
              displayStringForOption: (v) => v.name,
              optionsBuilder: (v) => v.text.trim().isEmpty ? vendors.take(40) : vendors.where((x) => searchHas(x.name, v.text.trim())).take(40),
              onSelected: (v) => picked = v,
              fieldViewBuilder: (c, controller, focus, submit) => TextField(
                controller: controller,
                focusNode: focus,
                decoration: InputDecoration(labelText: l10n.erpColVendor, border: const OutlineInputBorder()),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: days,
              keyboardType: TextInputType.number,
              inputFormatters: [const LatinDigitsFormatter(), FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l10n.reorderLeadDaysLabel, border: const OutlineInputBorder()),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.save)),
        ],
      ),
    );
    final n = int.tryParse(days.text);
    days.dispose();
    if (ok != true || picked == null || n == null || n > 365) return;
    setState(() => _draft = s.copyWith(vendorLeadDays: {...s.vendorLeadDays, picked!.id: n}));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final saved = ref.watch(reorderSettingsProvider).value ?? const ReorderSettings();
    final s = _draft ?? saved;
    final meta = ref.watch(erpProductsMetaProvider).value ?? ErpProductsMeta.empty;
    final vendors = {for (final v in ref.watch(poVendorsProvider)) v.id: v.name};
    final wh = meta.warehouses.where((w) => w.id == s.warehouseId).firstOrNull?.name ?? '#${s.warehouseId}';
    void set(ReorderSettings x) => setState(() => _draft = x);

    Widget stepper(String label, String value, VoidCallback? minus, VoidCallback? plus) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: theme.textTheme.labelMedium),
          Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(onPressed: widget.editable ? minus : null, icon: const Icon(Icons.remove_circle_outline)),
            SizedBox(width: 64, child: Text(value, textAlign: TextAlign.center, style: theme.textTheme.titleMedium)),
            IconButton(onPressed: widget.editable ? plus : null, icon: const Icon(Icons.add_circle_outline)),
          ]),
        ]);

    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        leading: const Icon(Icons.tune),
        title: Text(l10n.reorderSettingsTitle),
        subtitle: Text(
          l10n.reorderSettingsLine(s.salesMonths, erpQty(context, s.coverMonths), s.leadDays, wh),
          style: theme.textTheme.bodySmall,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.reorderFormula, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Wrap(spacing: 24, runSpacing: 12, children: [
            stepper(l10n.reorderSalesMonths, '${s.salesMonths}',
                s.salesMonths > 1 ? () => set(s.copyWith(salesMonths: s.salesMonths - 1)) : null,
                s.salesMonths < 24 ? () => set(s.copyWith(salesMonths: s.salesMonths + 1)) : null),
            stepper(l10n.reorderCoverMonths, erpQty(context, s.coverMonths),
                s.coverMonths > 0.5 ? () => set(s.copyWith(coverMonths: s.coverMonths - 0.5)) : null,
                s.coverMonths < 24 ? () => set(s.copyWith(coverMonths: s.coverMonths + 0.5)) : null),
            stepper(l10n.reorderLeadDaysLabel, '${s.leadDays}',
                s.leadDays >= 5 ? () => set(s.copyWith(leadDays: s.leadDays - 5)) : null,
                s.leadDays <= 360 ? () => set(s.copyWith(leadDays: s.leadDays + 5)) : null),
            SizedBox(
              width: 280,
              child: DropdownButtonFormField<int>(
                initialValue: meta.warehouses.any((w) => w.id == s.warehouseId) ? s.warehouseId : null,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.reorderWarehouse, border: const OutlineInputBorder(), isDense: true),
                items: [for (final w in meta.warehouses) DropdownMenuItem(value: w.id, child: Text(w.name, overflow: TextOverflow.ellipsis))],
                onChanged: widget.editable ? (id) => id == null ? null : set(s.copyWith(warehouseId: id)) : null,
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Text(l10n.reorderVendorLead, style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 6, children: [
            for (final e in s.vendorLeadDays.entries)
              InputChip(
                label: Text('${vendors[e.key] ?? '#${e.key}'} · ${l10n.reorderLeadDays(e.value)}'),
                onDeleted: widget.editable ? () => set(s.copyWith(vendorLeadDays: {...s.vendorLeadDays}..remove(e.key))) : null,
              ),
            if (widget.editable)
              ActionChip(avatar: const Icon(Icons.add, size: 18), label: Text(l10n.reorderVendorLeadAdd), onPressed: () => _addVendor(s)),
            if (s.vendorLeadDays.isEmpty && !widget.editable) Text(l10n.reorderVendorLeadNone, style: theme.textTheme.bodySmall),
          ]),
          if (widget.editable && _draft != null) ...[
            const SizedBox(height: 12),
            Row(children: [
              FilledButton.icon(
                onPressed: _busy ? null : _save,
                icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
                label: Text(l10n.save),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: _busy ? null : () => setState(() => _draft = null), child: Text(l10n.cancel)),
            ]),
          ],
        ],
      ),
    );
  }
}
