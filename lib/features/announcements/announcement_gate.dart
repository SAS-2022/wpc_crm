import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../users/users_repository.dart';
import 'announcement.dart';
import 'announcements_repository.dart';

/// Pop-up over the whole app (phones and web) with the oldest announcement
/// the signed-in person hasn't read (2026-12-01, user: "an on screen pop up
/// that must be read to be closed"). "Must be read": no Close, and
/// "I have read this" works only once the text was scrolled to the end.
/// Sits in `MaterialApp.builder` (above the router's Navigator).
class AnnouncementGate extends ConsumerWidget {
  const AnnouncementGate({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(myUnreadAnnouncementsProvider).value ?? const <Announcement>[];
    final content = child ?? const SizedBox.shrink();
    if (pending.isEmpty) return content;
    return Stack(children: [
      content,
      const ModalBarrier(dismissible: false, color: Colors.black54),
      _AnnouncementDialog(key: ValueKey(pending.first.id), announcement: pending.first, left: pending.length),
    ]);
  }
}

class _AnnouncementDialog extends ConsumerStatefulWidget {
  const _AnnouncementDialog({super.key, required this.announcement, required this.left});

  final Announcement announcement;

  /// Announcements still to read, this one included.
  final int left;

  @override
  ConsumerState<_AnnouncementDialog> createState() => _AnnouncementDialogState();
}

class _AnnouncementDialogState extends ConsumerState<_AnnouncementDialog> {
  final _scroll = ScrollController();
  bool _reachedEnd = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _check() {
    if (_reachedEnd || !_scroll.hasClients) return;
    final p = _scroll.position;
    if (p.pixels >= p.maxScrollExtent - 8) setState(() => _reachedEnd = true);
  }

  Future<void> _done() async {
    final me = ref.read(currentUserProvider).value;
    if (me == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(announcementsRepositoryProvider).markRead(widget.announcement.id, me.id);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final a = widget.announcement;
    final users = ref.watch(usersProvider).value ?? const [];
    final sender = users.where((u) => u.id == a.sentBy).firstOrNull?.name ?? '';
    final locale = Localizations.localeOf(context).toString();
    final lang = Localizations.localeOf(context).languageCode;
    final canFinish = !a.mustRead || _reachedEnd;
    final size = MediaQuery.sizeOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 560, maxHeight: size.height * 0.85),
          child: Material(
            elevation: 12,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            color: theme.colorScheme.surface,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                color: theme.colorScheme.primaryContainer,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Row(children: [
                  Icon(Icons.campaign, color: theme.colorScheme.onPrimaryContainer, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        sender.isEmpty ? l10n.announcement : l10n.announcementFrom(sender),
                        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                      ),
                      if (a.createdAt != null)
                        Text(
                          DateFormat.yMMMd(locale).add_jm().format(a.createdAt!),
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                        ),
                    ]),
                  ),
                  if (widget.left > 1)
                    Chip(label: Text(l10n.announcementsWaiting(widget.left)), visualDensity: VisualDensity.compact),
                ]),
              ),
              Flexible(
                child: Scrollbar(
                  controller: _scroll,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.titleFor(lang), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      Text(a.bodyFor(lang), style: theme.textTheme.bodyLarge),
                    ]),
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (!canFinish)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.keyboard_double_arrow_down, size: 18, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Text(l10n.announcementScrollHint,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ]),
                    ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    onPressed: canFinish && !_busy ? _done : null,
                    icon: _busy
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(a.mustRead ? Icons.check_circle_outline : Icons.close),
                    label: Text(a.mustRead ? l10n.announcementIHaveRead : l10n.close),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
