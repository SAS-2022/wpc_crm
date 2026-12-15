import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/time_ago.dart';
import '../../../l10n/app_localizations.dart';
import '../erp_access_providers.dart' show canSetErpAccess;
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../kit/erp_spec.dart';
import 'erp_product.dart';
import 'erp_products_repository.dart';

/// Products workspace → Catalogue (`/erp/products`, web, developer only for
/// now): every Odoo product with stock per warehouse, or the collection by
/// decor. Data from the mirror (synced every 15 minutes in the day).
class ErpProductsScreen extends ConsumerStatefulWidget {
  const ErpProductsScreen({super.key, this.decors = false, this.query = ''});
  final bool decors;

  /// Starting search (a decor opened from the Decors view).
  final String query;

  @override
  ConsumerState<ErpProductsScreen> createState() => _ErpProductsScreenState();
}

class _ErpProductsScreenState extends ConsumerState<ErpProductsScreen> {
  bool get _decors => widget.decors;

  /// A decor opens the products list searched for its code.
  void _openDecor(ErpDecor d) => context.go(Uri(path: '/erp/products', queryParameters: {'q': d.code}).toString());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final products = ref.watch(erpProductsProvider);
    final meta = ref.watch(erpProductsMetaProvider).value ?? ErpProductsMeta.empty;
    final all = products.value ?? const <ErpProduct>[];

    final body = products.isLoading && !products.hasValue
        ? const Center(child: CircularProgressIndicator())
        : _decors
            ? ErpListView<ErpDecor>(
                key: const ValueKey('decors'),
                spec: erpDecorSpec(l10n, qty: (v) => erpQty(context, v)),
                items: erpDecorsOf(all),
                onOpen: _openDecor,
              )
            : ErpListView<ErpProduct>(
                key: ValueKey('products${widget.query}'),
                spec: erpProductSpec(
                  l10n,
                  meta.warehouses,
                  decorKeys: {for (final p in all) if (p.decor.isNotEmpty) p.decor},
                  brands: {for (final p in all) if (p.brandName.isNotEmpty) p.brandName},
                ),
                items: all,
                initialView: ErpView(query: widget.query),
                onOpen: (p) => context.push('/erp/products/${p.id}'),
              );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.erpProducts),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l10n.erpViewProducts)),
                ButtonSegment(value: true, label: Text(l10n.erpViewDecors)),
              ],
              selected: {_decors},
              onSelectionChanged: (s) => context.go(s.first ? '/erp/decors' : '/erp/products'),
            ),
          ),
          ErpSyncButton(syncedAt: meta.syncedAt),
        ],
      ),
      body: body,
    );
  }
}

/// "Synced 5 min ago" + read Odoo now.
class ErpSyncButton extends StatefulWidget {
  const ErpSyncButton({super.key, required this.syncedAt, this.what = 'products'});
  final DateTime? syncedAt;
  final String what;

  @override
  State<ErpSyncButton> createState() => _ErpSyncButtonState();
}

class _ErpSyncButtonState extends State<ErpSyncButton> {
  bool _busy = false;

  Future<void> _sync() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final r = await erpSyncNow(widget.what);
      messenger.showSnackBar(SnackBar(
        content: Text(r['skipped'] != null
            ? l10n.erpSyncRunning
            : widget.what == 'products'
                ? l10n.erpSyncDone((r['written'] as num?)?.toInt() ?? 0)
                : l10n.erpSyncDoneRecords((r['written'] as num?)?.toInt() ?? 0)),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final at = widget.syncedAt;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (at != null)
        Text(l10n.erpSyncedAgo(timeAgo(context, at, DateTime.now())), style: Theme.of(context).textTheme.bodySmall),
      // Reading Odoo now: the developer, sales manager or GM (erpSyncNow).
      Consumer(
        builder: (context, ref, _) => !canSetErpAccess(ref.watch(currentUserProvider).value)
            ? const SizedBox(width: 8)
            : IconButton(
                tooltip: l10n.erpSyncNow,
                onPressed: _busy ? null : _sync,
                icon: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.sync),
              ),
      ),
    ]);
  }
}
