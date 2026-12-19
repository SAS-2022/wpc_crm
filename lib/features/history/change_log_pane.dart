import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import 'change_log.dart';

// The change log as a right pane (2026-12-19, user: "make the log window
// collapsible, to appear like a right pane and can be closed"). Wide screens
// (≥ [changeLogPaneMinWidth]): the page with the pane beside it, opened /
// closed by [ChangeLogButton] (remembered per browser); narrower: the button
// opens the log in a bottom sheet.

const changeLogPaneMinWidth = 1000.0;
const changeLogPaneWidth = 380.0;
const _prefsKey = 'changeLogPaneOpen';

class ChangeLogOpen extends Notifier<bool> {
  @override
  bool build() {
    SharedPreferences.getInstance().then((p) {
      final v = p.getBool(_prefsKey);
      if (v != null && v != state) state = v;
    });
    return true;
  }

  void toggle() {
    state = !state;
    final v = state;
    SharedPreferences.getInstance().then((p) => p.setBool(_prefsKey, v));
  }
}

final changeLogOpenProvider = NotifierProvider<ChangeLogOpen, bool>(ChangeLogOpen.new);

/// [child] with the log of [path] as a closable right pane on wide screens;
/// [path] null = just [child].
class WithChangeLog extends ConsumerWidget {
  const WithChangeLog({super.key, required this.path, required this.child});
  final String? path;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = path;
    if (p == null) return child;
    final open = ref.watch(changeLogOpenProvider);
    return LayoutBuilder(builder: (context, box) {
      if (!open || box.maxWidth < changeLogPaneMinWidth) return child;
      return Row(children: [
        Expanded(child: child),
        const VerticalDivider(width: 1),
        SizedBox(
          width: changeLogPaneWidth,
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: SafeArea(
              left: false,
              child: ChangeLogPane(path: p, onClose: () => ref.read(changeLogOpenProvider.notifier).toggle()),
            ),
          ),
        ),
      ]);
    });
  }
}

/// App-bar button: shows / hides the pane, or opens the log in a sheet on
/// narrow screens.
class ChangeLogButton extends ConsumerWidget {
  const ChangeLogButton({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= changeLogPaneMinWidth;
    final open = ref.watch(changeLogOpenProvider);
    return IconButton(
      icon: Icon(wide && open ? Icons.history_toggle_off : Icons.history),
      tooltip: wide && open ? l10n.changeLogHide : l10n.changeLogShow,
      onPressed: () {
        if (wide) {
          ref.read(changeLogOpenProvider.notifier).toggle();
        } else {
          showChangeLogSheet(context, path);
        }
      },
    );
  }
}

Future<void> showChangeLogSheet(BuildContext context, String path) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => ChangeLogPane(path: path, onClose: () => Navigator.pop(ctx), controller: scroll),
      ),
    );

/// The log of one record, newest first (Odoo's chatter, WPC's version).
class ChangeLogPane extends ConsumerWidget {
  const ChangeLogPane({super.key, required this.path, this.onClose, this.controller});
  final String path;
  final VoidCallback? onClose;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = ref.watch(changeLogProvider(path));
    final entries = v.value ?? const <ChangeLogEntry>[];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 4),
        child: Row(children: [
          const Icon(Icons.history, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.changeLogTitle, style: theme.textTheme.titleMedium)),
          if (onClose != null) IconButton(icon: const Icon(Icons.close), tooltip: l10n.changeLogHide, onPressed: onClose),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: v.hasError && entries.isEmpty
            ? Padding(padding: const EdgeInsets.all(16), child: Text(l10n.errorWithMessage('${v.error}')))
            : v.isLoading && entries.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : entries.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.changeLogEmpty, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                      )
                    : ListView.separated(
                        controller: controller,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const Divider(height: 1, indent: 56),
                        itemBuilder: (_, i) => ChangeLogTile(entry: entries[i]),
                      ),
      ),
    ]);
  }
}

class ChangeLogTile extends StatefulWidget {
  const ChangeLogTile({super.key, required this.entry});
  final ChangeLogEntry entry;

  @override
  State<ChangeLogTile> createState() => _ChangeLogTileState();
}

class _ChangeLogTileState extends State<ChangeLogTile> {
  static const _shown = 6;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final e = widget.entry;
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12);
    final who = e.byName.isNotEmpty ? e.byName : (e.byId == null ? l10n.changeLogAutomatic : l10n.changeLogUnknownPerson);
    final at = e.at;
    final when = at == null ? '' : DateFormat('dd/MM/yyyy HH:mm', lang).format(at);
    final changes = _all ? e.changes : e.changes.take(_shown).toList();
    String value(String s) => s.isEmpty ? l10n.changeLogEmptyValue : s;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: e.byId == null ? theme.colorScheme.surfaceContainerHighest : theme.colorScheme.primaryContainer,
          child: e.byId == null
              ? const Icon(Icons.smart_toy_outlined, size: 18)
              : Text(_initials(who), style: TextStyle(fontSize: 12, color: theme.colorScheme.onPrimaryContainer)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(who, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(when, style: muted),
            ]),
            const SizedBox(height: 2),
            Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(changeActionLabel(e.action, lang)),
              if (e.via.isNotEmpty) Text(l10n.changeLogVia(e.via), style: muted),
              if (e.failed) _Chip(l10n.changeLogFailed, theme.colorScheme.error),
              if (e.conflict) _Chip(l10n.changeLogConflict, Colors.orange.shade800),
              if (e.onTestDatabase) _Chip(l10n.changeLogTest, Colors.orange.shade700),
            ]),
            if (e.error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(e.error, style: TextStyle(color: theme.colorScheme.error, fontSize: 12)),
              ),
            if (e.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(e.note, style: muted)),
            for (final c in changes)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text.rich(
                  TextSpan(style: const TextStyle(fontSize: 13), children: [
                    if (c.line.isNotEmpty) TextSpan(text: '${c.line} – ', style: muted.copyWith(fontSize: 13)),
                    TextSpan(text: '${changeFieldLabel(c.field, lang)}: ', style: const TextStyle(fontWeight: FontWeight.w500)),
                    if (c.from.isNotEmpty || c.to.isEmpty) ...[
                      TextSpan(
                        text: value(c.from),
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant, decoration: c.from.isEmpty ? null : TextDecoration.lineThrough),
                      ),
                      const TextSpan(text: '  →  '),
                    ],
                    TextSpan(text: value(c.to), style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            if (e.changes.length > _shown)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                onPressed: () => setState(() => _all = !_all),
                child: Text(_all ? l10n.changeLogLess : l10n.changeLogMore(e.changes.length - _shown)),
              ),
          ]),
        ),
      ]),
    );
  }

  static String _initials(String name) {
    final w = name.split(RegExp(r'\s+')).where((x) => x.isNotEmpty && x != '@').toList();
    if (w.isEmpty) return '?';
    return (w.first.characters.first + (w.length > 1 ? w[1].characters.first : '')).toUpperCase();
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(10)),
        child: Text(text, style: TextStyle(color: color, fontSize: 11)),
      );
}
