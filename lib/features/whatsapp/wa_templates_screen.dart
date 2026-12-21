import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import 'wa_send_doc.dart';
import 'wa_templates.dart';

/// /whatsapp/templates: WPC's four WhatsApp templates (quotation, invoice,
/// statement, news), English + Arabic, and Meta's review state in every
/// connected account. "Create in Meta" sends the missing ones for review.
class WaTemplatesScreen extends ConsumerStatefulWidget {
  const WaTemplatesScreen({super.key});

  @override
  ConsumerState<WaTemplatesScreen> createState() => _WaTemplatesScreenState();
}

class _WaTemplatesScreenState extends ConsumerState<WaTemplatesScreen> {
  bool _busy = false;
  List<String> _errors = const [];

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final r = await createWaTemplates();
      ref.invalidate(waTemplatesProvider);
      if (!mounted) return;
      setState(() => _errors = r.errors);
      messenger.showSnackBar(SnackBar(content: Text(l10n.waTemplatesSent)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.waActionFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final infoV = ref.watch(waTemplatesProvider);
    final info = infoV.value;
    final missing = info != null &&
        info.accounts.any((a) => info.templates.any((t) => [
              for (final lang in ['en', 'ar']) info.stateFor(a.wabaId, t.name, lang),
            ].any((s) => s.status.isEmpty || s.rejected)));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.waTemplatesTitle), actions: [
        IconButton(
          tooltip: l10n.waNewsTitle,
          icon: const Icon(Icons.campaign_outlined),
          onPressed: () => context.push('/whatsapp/news'),
        ),
        IconButton(
          tooltip: l10n.waRefresh,
          icon: const Icon(Icons.refresh),
          onPressed: () => ref.invalidate(waTemplatesProvider),
        ),
      ]),
      body: infoV.isLoading && info == null
          ? const Center(child: CircularProgressIndicator())
          : info == null
              ? Center(child: Text(l10n.waActionFailed('${infoV.error}')))
              : ListView(padding: const EdgeInsets.all(16), children: [
                  Text(l10n.waTemplatesIntro),
                  const SizedBox(height: 12),
                  Row(children: [
                    FilledButton.icon(
                      onPressed: _busy || info.accounts.isEmpty ? null : _create,
                      icon: _busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.cloud_upload_outlined),
                      label: Text(l10n.waCreateTemplates),
                    ),
                    const SizedBox(width: 12),
                    if (!missing && info.accounts.isNotEmpty)
                      Expanded(child: Text(l10n.waTemplatesAllSent, style: const TextStyle(color: Colors.black54))),
                  ]),
                  for (final e in {..._errors, ...info.errors})
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(e, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ),
                  const SizedBox(height: 16),
                  if (info.accounts.isEmpty) Text(l10n.waNoNumbersYet),
                  for (final a in info.accounts) _AccountCard(info: info, account: a),
                  const SizedBox(height: 16),
                  Text(l10n.waTemplateTexts, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final t in info.templates) _TemplateText(def: t),
                ]),
    );
  }
}

String waTemplateTitle(AppLocalizations l10n, String key) => switch (key) {
      'quotation' => l10n.waTplQuotation,
      'invoice' => l10n.waTplInvoice,
      'statement' => l10n.waTplStatement,
      'news' => l10n.waTplNews,
      _ => key,
    };

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.info, required this.account});

  final WaTemplatesInfo info;
  final WaNumberInfo account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numbers = info.numbers.where((n) => n.wabaId == account.wabaId).map((n) => n.label).join(', ');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(numbers, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Table(
            columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1.4), 2: FlexColumnWidth(1.6), 3: FlexColumnWidth(1.6)},
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(children: [
                for (final h in [l10n.waTemplateCol, l10n.waTemplateKind, 'English', 'عربي'])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(h, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
              ]),
              for (final t in info.templates)
                TableRow(children: [
                  Text(waTemplateTitle(l10n, t.key)),
                  Text(t.marketing ? l10n.waTplMarketing : l10n.waTplUtility, style: const TextStyle(color: Colors.black54)),
                  for (final lang in ['en', 'ar']) _StatusChip(state: info.stateFor(account.wabaId, t.name, lang)),
                ]),
            ],
          ),
        ]),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.state});

  final WaTemplateState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = state.approved
        ? Colors.green.shade700
        : state.pending
            ? Colors.orange.shade800
            : state.rejected
                ? Colors.red.shade700
                : Colors.grey.shade600;
    final chip = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(waStatusLabel(l10n, state), style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
    final reason = state.reason;
    return reason == null || reason.isEmpty || reason == 'NONE' ? chip : Tooltip(message: reason, child: chip);
  }
}

class _TemplateText extends StatelessWidget {
  const _TemplateText({required this.def});

  final WaTemplateDef def;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget bubble(String lang) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFD9FDD3), borderRadius: BorderRadius.circular(8)),
          child: Directionality(
            textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(def.header == 'IMAGE' ? Icons.image_outlined : Icons.picture_as_pdf, size: 18, color: Colors.black54),
                const SizedBox(width: 6),
                Text(def.header == 'IMAGE' ? l10n.waTplPhotoOnTop : l10n.waTplPdfOnTop, style: const TextStyle(color: Colors.black54)),
              ]),
              const SizedBox(height: 4),
              Text(def.text[lang] ?? '', style: const TextStyle(color: Colors.black87)),
              if (def.footer.isNotEmpty) Text(def.footer, style: const TextStyle(color: Colors.black45, fontSize: 12)),
              if (def.stopButton[lang] != null) ...[
                const Divider(),
                Center(child: Text(def.stopButton[lang]!, style: TextStyle(color: Colors.blue.shade700))),
              ],
            ]),
          ),
        );
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(waTemplateTitle(l10n, def.key)),
      subtitle: Text(def.name),
      children: [
        LayoutBuilder(
          builder: (_, box) => box.maxWidth >= 700
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: bubble('en')),
                  const SizedBox(width: 12),
                  Expanded(child: bubble('ar')),
                ])
              : Column(children: [bubble('en'), bubble('ar')]),
        ),
      ],
    );
  }
}
