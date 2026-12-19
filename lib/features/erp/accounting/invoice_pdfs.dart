import 'dart:async';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/erp_access.dart';
import '../../../core/save_file.dart';
import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_order_page.dart' show sharePdf;
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import 'erp_accounting.dart';
import 'erp_accounting_repository.dart' show fetchOdooInvoicePdf;

// Invoices of a client / a sales order, one by one or downloaded together
// (2026-12-19, user: "in client … directly download invoices in sales orders
// … view invoice by invoice and download them as a bulk"). PDFs come from
// Odoo (`odooInvoicePdf`: Odoo's saved copy, else its portal link); invoices
// never printed / sent from Odoo have neither and are listed as missing.
// Web: one ZIP; phones: the share sheet. Tested in test/invoice_pdfs_test.dart.

/// At most this many PDFs in one download.
const maxBulkPdfs = 100;

/// The sales order names an invoice's origin names ("S01234, S01240").
Set<String> invoiceOrderNames(String origin) =>
    {for (final p in origin.split(RegExp(r'[,;\s]+'))) if (p.trim().isNotEmpty) p.trim()};

/// Invoices / credit notes of one sales order, newest first.
List<ErpInvoice> invoicesOfOrder(Iterable<ErpInvoice> invoices, String orderName) => sortInvoices([
      for (final v in invoices)
        if (invoiceOrderNames(v.origin).contains(orderName)) v,
    ]);

/// Confirmed ones (not drafts / cancelled / gone), newest first.
List<ErpInvoice> sortInvoices(Iterable<ErpInvoice> invoices) => [
      for (final v in invoices)
        if (v.isPosted && !v.gone) v,
    ]..sort((a, b) {
        final d = (b.day ?? DateTime(0)).compareTo(a.day ?? DateTime(0));
        return d != 0 ? d : b.id.compareTo(a.id);
      });

/// File names made unique ("INV_1.pdf", "INV_1 (2).pdf").
List<String> uniqueFileNames(List<String> names) {
  final seen = <String, int>{};
  return [
    for (final n in names)
      () {
        final k = n.toLowerCase();
        final c = (seen[k] ?? 0) + 1;
        seen[k] = c;
        if (c == 1) return n;
        final dot = n.lastIndexOf('.');
        return dot > 0 ? '${n.substring(0, dot)} ($c)${n.substring(dot)}' : '$n ($c)';
      }(),
  ];
}

/// The files in one ZIP.
Uint8List zipFiles(List<(String, Uint8List)> files) {
  final a = Archive();
  final names = uniqueFileNames([for (final f in files) f.$1]);
  for (final (i, f) in files.indexed) {
    a.addFile(ArchiveFile(names[i], f.$2.length, f.$2));
  }
  return Uint8List.fromList(ZipEncoder().encode(a) ?? const []);
}

/// A file name from free text (client / order name).
String safeFileName(String s) {
  final t = s.replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '_').replaceAll(RegExp(r'_+'), '_');
  final c = t.replaceAll(RegExp(r'^_|_$'), '');
  return c.isEmpty ? 'invoices' : (c.length > 60 ? c.substring(0, 60) : c);
}

// --- Data -------------------------------------------------------------------------------

/// A client's invoices / credit notes (within the person's Accounting level).
final clientInvoicesProvider = StreamProvider.family<List<ErpInvoice>, String>((ref, clientId) {
  final q = erpQuery(ref, 'erp_invoices', (q) => q.where('clientId', isEqualTo: clientId));
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => sortInvoices([for (final d in s.docs) ErpInvoice({...d.data(), 'id': int.tryParse(d.id) ?? 0})]));
});

/// A sales order's invoices (Sales workspace, no client): Odoo's origin = the order.
final orderInvoicesProvider = StreamProvider.family<List<ErpInvoice>, String>((ref, orderName) {
  final q = erpQuery(ref, 'erp_invoices', (q) => q.where('origin', isEqualTo: orderName));
  if (q == null) return Stream.value(const []);
  return q.snapshots().map((s) => sortInvoices([for (final d in s.docs) ErpInvoice({...d.data(), 'id': int.tryParse(d.id) ?? 0})]));
});

/// Whether the person sees invoices at all (Accounting ≠ none).
final seesInvoicesProvider = Provider<bool>((ref) => erpLevelFor(ref.watch(erpAccessProvider), 'erp_invoices') != ErpLevel.none);

// --- Download ---------------------------------------------------------------------------

/// Reads the PDFs of [invoices] from Odoo (3 at a time, with a progress
/// dialog) and hands them over: one = the PDF, several = a ZIP (web) or the
/// share sheet (phones). Invoices without a PDF are listed afterwards.
Future<void> downloadInvoicePdfs(BuildContext context, List<ErpInvoice> invoices, {required String zipName}) async {
  final l10n = AppLocalizations.of(context);
  final list = invoices.take(maxBulkPdfs).toList();
  final done = ValueNotifier(0);
  var cancelled = false;
  final files = <int, (String, Uint8List)>{};
  final missing = <ErpInvoice>[], failed = <ErpInvoice>[];
  final nav = Navigator.of(context, rootNavigator: true);
  unawaited(showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      content: ValueListenableBuilder<int>(
        valueListenable: done,
        builder: (_, n, _) => Column(mainAxisSize: MainAxisSize.min, children: [
          LinearProgressIndicator(value: list.isEmpty ? null : n / list.length),
          const SizedBox(height: 12),
          Text(l10n.invPdfReading(n, list.length)),
        ]),
      ),
      actions: [TextButton(onPressed: () => cancelled = true, child: Text(l10n.cancel))],
    ),
  ));
  var next = 0;
  Future<void> worker() async {
    while (!cancelled && next < list.length) {
      final v = list[next++];
      try {
        final f = await fetchOdooInvoicePdf(v.id);
        if (f == null) {
          missing.add(v);
        } else {
          files[v.id] = f;
        }
      } catch (_) {
        failed.add(v);
      }
      done.value++;
    }
  }

  await Future.wait([for (var i = 0; i < 3; i++) worker()]);
  nav.pop();
  if (cancelled || !context.mounted) return;
  // In the list's order.
  final ordered = [for (final v in list) if (files[v.id] != null) files[v.id]!];
  if (ordered.length == 1) {
    await sharePdf(ordered.single.$2, ordered.single.$1);
  } else if (ordered.length > 1) {
    if (kIsWeb) {
      saveBytes(zipFiles(ordered), '${safeFileName(zipName)}.zip', 'application/zip');
    } else {
      final names = uniqueFileNames([for (final f in ordered) f.$1]);
      await SharePlus.instance.share(ShareParams(
        files: [for (final (i, f) in ordered.indexed) XFile.fromData(f.$2, mimeType: 'application/pdf', name: names[i])],
        fileNameOverrides: names,
      ));
    }
  }
  if (!context.mounted || (missing.isEmpty && failed.isEmpty)) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ordered.isEmpty ? l10n.invPdfNone : l10n.invPdfSome(ordered.length, list.length)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (missing.isNotEmpty) ...[
            Text(l10n.invPdfMissing(missing.length)),
            const SizedBox(height: 4),
            Text(missing.map((v) => v.name).join(', '), style: Theme.of(ctx).textTheme.bodySmall),
          ],
          if (failed.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.invPdfFailed(failed.length)),
            Text(failed.map((v) => v.name).join(', '), style: Theme.of(ctx).textTheme.bodySmall),
          ],
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(MaterialLocalizations.of(ctx).okButtonLabel))],
    ),
  );
}

// --- List -------------------------------------------------------------------------------

/// Invoices with tick boxes, "Download PDFs (n)" and a PDF button per row.
class InvoicePdfList extends StatefulWidget {
  const InvoicePdfList({super.key, required this.invoices, required this.zipName, this.loading = false, this.showOrder = true});
  final List<ErpInvoice> invoices;
  final String zipName;
  final bool loading;

  /// Show the sales order of each invoice (client list; not on an order's page).
  final bool showOrder;

  @override
  State<InvoicePdfList> createState() => _InvoicePdfListState();
}

class _InvoicePdfListState extends State<InvoicePdfList> {
  final _picked = <int>{};
  String _q = '';
  bool _unpaid = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = DateTime.now();
    if (widget.loading && widget.invoices.isEmpty) return const Center(child: CircularProgressIndicator());
    if (widget.invoices.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.invPdfEmpty)));
    final shown = [
      for (final v in widget.invoices)
        if ((!_unpaid || v.isOpen) && (_q.isEmpty || searchHas('${v.name} ${v.origin} ${v.ref} ${v.products}', _q))) v,
    ];
    final picked = [for (final v in shown) if (_picked.contains(v.id)) v];
    final allPicked = shown.isNotEmpty && picked.length == shown.length;
    final withPdf = widget.invoices.where((v) => v.hasPdf).length;
    return ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 24), children: [
      Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        SizedBox(
          width: 260,
          child: TextField(
            onChanged: (v) => setState(() => _q = v.trim()),
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.invPdfSearch, isDense: true, border: const OutlineInputBorder()),
          ),
        ),
        FilterChip(label: Text(l10n.invPdfUnpaid), selected: _unpaid, onSelected: (v) => setState(() => _unpaid = v)),
        FilledButton.icon(
          onPressed: picked.isEmpty
              ? null
              : () async {
                  await downloadInvoicePdfs(context, picked, zipName: widget.zipName);
                },
          icon: const Icon(Icons.download_outlined),
          label: Text(l10n.invPdfDownload(picked.length)),
        ),
      ]),
      const SizedBox(height: 6),
      Text(l10n.invPdfHasPdf(withPdf, widget.invoices.length), style: theme.textTheme.bodySmall),
      if (picked.length > maxBulkPdfs)
        Text(l10n.invPdfTooMany(maxBulkPdfs), style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange.shade800)),
      CheckboxListTile(
        dense: true,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        value: allPicked ? true : (picked.isEmpty ? false : null),
        tristate: true,
        onChanged: (_) => setState(() {
          if (allPicked) {
            _picked.removeAll(shown.map((v) => v.id));
          } else {
            _picked.addAll(shown.map((v) => v.id));
          }
        }),
        title: Text(l10n.invPdfSelectAll(shown.length)),
      ),
      const Divider(height: 1),
      for (final v in shown)
        Row(children: [
          Checkbox(
            value: _picked.contains(v.id),
            onChanged: (x) => setState(() => x == true ? _picked.add(v.id) : _picked.remove(v.id)),
          ),
          Expanded(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text([v.name, if (widget.showOrder && v.origin.isNotEmpty) v.origin].join(' · ')),
              subtitle: Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(erpDay(context, v.day)),
                for (final s in invoiceStatuses(l10n, v, today)) ErpPill(s),
                if (!v.hasPdf) Text(l10n.invPdfNoPdf, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
              ]),
              trailing: Text(erpMoney(context, v.refund ? -v.total : v.total, v.currency), style: theme.textTheme.titleSmall),
              onTap: () => context.push('/erp/accounting/invoices/${v.id}'),
            ),
          ),
          IconButton(
            tooltip: l10n.invPdfOpen,
            icon: Icon(Icons.picture_as_pdf_outlined, color: v.hasPdf ? theme.colorScheme.primary : theme.colorScheme.outline),
            onPressed: () => downloadInvoicePdfs(context, [v], zipName: v.name),
          ),
        ]),
    ]);
  }
}

/// An "Invoices" tab for a sales order page.
class OrderInvoicesTab extends ConsumerWidget {
  const OrderInvoicesTab({super.key, required this.orderName, this.clientId = ''});
  final String orderName, clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = clientId.isNotEmpty ? ref.watch(clientInvoicesProvider(clientId)) : ref.watch(orderInvoicesProvider(orderName));
    final list = invoicesOfOrder(v.value ?? const [], orderName);
    return InvoicePdfList(invoices: list, zipName: 'Invoices_$orderName', loading: v.isLoading, showOrder: false);
  }
}
