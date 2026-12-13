import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../core/search_text.dart';
import '../clients/client_tags.dart';
import '../hr/hr_people.dart' show departmentsProvider;
import '../users/users_repository.dart';
import 'announcement.dart';
import 'announcements_repository.dart';

/// `/announcements` (HR, sales manager, GM; 2026-12-01): send a message to
/// every employee and see who has read each one.
class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = ref.watch(currentUserProvider).value;
    final async = ref.watch(allAnnouncementsProvider);
    final users = ref.watch(usersProvider).value ?? const <AppUser>[];
    final names = {for (final u in users) u.id: u.name};
    final locale = Localizations.localeOf(context).toString();
    final lang = Localizations.localeOf(context).languageCode;
    final departments = ref.watch(departmentsProvider).value ?? defaultDepartments;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.announcements)),
      floatingActionButton: me == null || !canSendAnnouncements(me)
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _compose(context, ref, me),
              icon: const Icon(Icons.campaign),
              label: Text(l10n.announcementNew),
            ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? Center(child: Text(l10n.announcementNone))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final a = list[i];
                  final total = a.recipientIds.length;
                  final read = a.readCount;
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _showReaders(context, ref, a, users),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(
                                  child: Text(a.titleFor(lang),
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                                ),
                                if (a.mustRead)
                                  Chip(
                                    label: Text(l10n.announcementMustRead),
                                    visualDensity: VisualDensity.compact,
                                    avatar: const Icon(Icons.lock_outline, size: 16),
                                  ),
                                IconButton(
                                  tooltip: l10n.delete,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _delete(context, ref, a),
                                ),
                              ]),
                              Text(a.bodyFor(lang), maxLines: 3, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Row(children: [
                                Icon(Icons.group_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _audienceLine(l10n, a, names, departments, lang),
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ]),
                              const SizedBox(height: 8),
                              Text(
                                [
                                  names[a.sentBy] ?? '',
                                  if (a.createdAt != null) DateFormat.yMMMd(locale).add_jm().format(a.createdAt!),
                                ].where((s) => s.isNotEmpty).join(' · '),
                                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                              const SizedBox(height: 8),
                              Row(children: [
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: total == 0 ? 0 : read / total,
                                    minHeight: 6,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(l10n.announcementReadBy(read, total), style: theme.textTheme.labelMedium),
                              ]),
                              ..._deliveryLines(context, a),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _compose(BuildContext context, WidgetRef ref, AppUser me) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final draft = await showDialog<_Draft>(context: context, builder: (_) => _ComposeDialog(senderId: me.id));
    if (draft == null || !context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.announcementNew),
        content: Text(l10n.announcementConfirm(draft.recipients.length)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.send)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(announcementsRepositoryProvider).send(
            title: draft.title,
            body: draft.body,
            titleAr: draft.titleAr,
            bodyAr: draft.bodyAr,
            audience: draft.audience,
            departmentIds: draft.departmentIds,
            mustRead: draft.mustRead,
            sentBy: me.id,
            recipientIds: draft.recipients,
          );
      messenger.showSnackBar(SnackBar(content: Text(l10n.announcementSent(draft.recipients.length))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Announcement a) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.announcementDeleteTitle),
        content: Text(l10n.announcementDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok == true) await ref.read(announcementsRepositoryProvider).delete(a.id);
  }

  /// How the push went (2026-12-02, user: make sure it reached everyone).
  List<Widget> _deliveryLines(BuildContext context, Announcement a) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final small = theme.textTheme.bodySmall;
    final d = a.delivery;
    final recent = a.createdAt != null && DateTime.now().difference(a.createdAt!) < const Duration(minutes: 5);
    final unreadNoPhone = d == null ? 0 : d.noPhone.where((id) => !a.readByUser(id)).length;
    return [
      if (d != null || recent) const SizedBox(height: 6),
      if (d == null && recent) Text(l10n.announcementPushPending, style: small),
      if (d != null)
        Row(children: [
          Icon(Icons.phone_android, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(child: Text(l10n.announcementPushed(d.sent, d.people), style: small)),
        ]),
      if (unreadNoPhone > 0)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(l10n.announcementNoPhone(unreadNoPhone), style: small?.copyWith(color: Colors.orange.shade800)),
        ),
      if (a.reminders.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            l10n.announcementReminders(
              a.reminders.length,
              a.reminders.last.at == null ? '' : DateFormat.MMMd(locale).add_jm().format(a.reminders.last.at!),
            ),
            style: small,
          ),
        ),
    ];
  }

  Future<void> _remind(BuildContext context, WidgetRef ref, Announcement a) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final me = ref.read(currentUserProvider).value;
    if (me == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.announcementRemindConfirm(a.unreadIds.length)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.send)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(announcementsRepositoryProvider).remind(a.id, me.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.announcementReminderSent)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  void _showReaders(BuildContext context, WidgetRef ref, Announcement a, List<AppUser> users) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final lang = Localizations.localeOf(context).languageCode;
    final byId = {for (final u in users) u.id: u};
    String name(String id) => byId[id]?.name ?? l10n.deletedUser;
    final read = [for (final id in a.recipientIds) if (a.readByUser(id)) id]
      ..sort((x, y) => (a.readBy[x] ?? DateTime(2100)).compareTo(a.readBy[y] ?? DateTime(2100)));
    final notRead = [for (final id in a.recipientIds) if (!a.readByUser(id)) id]..sort((x, y) => name(x).compareTo(name(y)));
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(a.titleFor(lang)),
        content: SizedBox(
          width: 480,
          child: ListView(shrinkWrap: true, children: [
            Text(a.bodyFor(lang)),
            const Divider(height: 24),
            Text('${l10n.announcementNotRead} (${notRead.length})', style: Theme.of(ctx).textTheme.titleSmall),
            for (final id in notRead)
              ListTile(
                dense: true,
                leading: const Icon(Icons.schedule, color: Colors.orange),
                title: Text(name(id)),
                trailing: a.delivery?.noPhone.contains(id) == true
                    ? Text(l10n.announcementNoPhoneTag,
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Colors.orange.shade800))
                    : null,
              ),
            const SizedBox(height: 8),
            Text('${l10n.announcementRead} (${read.length})', style: Theme.of(ctx).textTheme.titleSmall),
            for (final id in read)
              ListTile(
                dense: true,
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: Text(name(id)),
                trailing: a.readBy[id] == null ? null : Text(DateFormat.MMMd(locale).add_jm().format(a.readBy[id]!)),
              ),
          ]),
        ),
        actions: [
          if (notRead.isNotEmpty)
            TextButton.icon(
              icon: const Icon(Icons.notifications_active_outlined),
              label: Text(l10n.announcementRemind(notRead.length)),
              onPressed: () {
                Navigator.pop(ctx);
                _remind(context, ref, a);
              },
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.close)),
        ],
      ),
    );
  }
}

String _audienceLine(
  AppLocalizations l10n,
  Announcement a,
  Map<String, String> names,
  List<ClientTag> departments,
  String lang,
) =>
    switch (a.audience) {
      AnnouncementAudience.all => l10n.announcementToEveryone(a.recipientIds.length),
      AnnouncementAudience.departments => l10n.announcementToDepartments(
          [
            for (final id in a.departmentIds) departments.where((d) => d.id == id).firstOrNull?.label(lang) ?? id,
          ].join(', '),
          a.recipientIds.length,
        ),
      AnnouncementAudience.people =>
        l10n.announcementToPeople([for (final id in a.recipientIds) names[id] ?? l10n.deletedUser].join(', ')),
    };

typedef _Draft = ({
  String title,
  String body,
  String titleAr,
  String bodyAr,
  AnnouncementAudience audience,
  List<String> departmentIds,
  bool mustRead,
  List<String> recipients,
});

/// Write an announcement (2026-12-01): who it goes to (everyone, departments
/// or chosen people) and the text in English and / or Arabic — each person
/// gets the language their app / phone is set to, else the one written.
class _ComposeDialog extends ConsumerStatefulWidget {
  const _ComposeDialog({required this.senderId});

  final String senderId;

  @override
  ConsumerState<_ComposeDialog> createState() => _ComposeDialogState();
}

class _ComposeDialogState extends ConsumerState<_ComposeDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _titleAr = TextEditingController();
  final _bodyAr = TextEditingController();
  final _search = TextEditingController();
  var _audience = AnnouncementAudience.all;
  final _departments = <String>{};
  final _people = <String>{};
  bool _mustRead = true;
  bool _noText = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_title, _body, _titleAr, _bodyAr]) {
      c.addListener(() {
        if (_noText) setState(() => _noText = false);
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _body, _titleAr, _bodyAr, _search]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _filled(TextEditingController c) => c.text.trim().isNotEmpty;

  void _send(List<String> recipients) {
    final en = _filled(_title) || _filled(_body);
    final ar = _filled(_titleAr) || _filled(_bodyAr);
    if (!en && !ar) {
      setState(() => _noText = true);
      return;
    }
    if (!_form.currentState!.validate()) return;
    Navigator.pop<_Draft>(context, (
      title: _title.text.trim(),
      body: _body.text.trim(),
      titleAr: _titleAr.text.trim(),
      bodyAr: _bodyAr.text.trim(),
      audience: _audience,
      departmentIds: _audience == AnnouncementAudience.departments ? _departments.toList() : const [],
      mustRead: _mustRead,
      recipients: recipients,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final users = [
      for (final u in ref.watch(usersProvider).value ?? const <AppUser>[])
        if (u.active && !u.isPendingApproval && u.id != widget.senderId) u,
    ];
    final departments = ref.watch(departmentsProvider).value ?? defaultDepartments;
    final recipients = announcementRecipients(users, widget.senderId,
        audience: _audience, departmentIds: _departments, peopleIds: _people);
    int inDept(String? id) => users.where((u) => u.departmentId == id).length;
    final q = _search.text.trim();
    final shown = [
      for (final u in users)
        if (searchHas('${u.name} ${u.role.label(l10n)}', q)) u,
    ];

    // Both fields of a language, or neither.
    String? pair(TextEditingController self, TextEditingController other) =>
        !_filled(self) && _filled(other) ? l10n.required : null;
    Widget language(String heading, TextEditingController title, TextEditingController body, TextDirection dir) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Text(heading, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
          ),
          TextFormField(
            controller: title,
            textDirection: dir,
            decoration: InputDecoration(labelText: l10n.announcementTitle, border: const OutlineInputBorder()),
            maxLength: 120,
            validator: (_) => pair(title, body),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: body,
            textDirection: dir,
            decoration: InputDecoration(
              labelText: l10n.announcementMessage,
              border: const OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            minLines: 4,
            maxLines: 10,
            maxLength: 4000,
            validator: (_) => pair(body, title),
          ),
        ]);

    return AlertDialog(
      title: Text(l10n.announcementNew),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l10n.announcementSendToLabel, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              SegmentedButton<AnnouncementAudience>(
                segments: [
                  ButtonSegment(value: AnnouncementAudience.all, label: Text(l10n.everyone), icon: const Icon(Icons.groups)),
                  ButtonSegment(
                    value: AnnouncementAudience.departments,
                    label: Text(l10n.departments),
                    icon: const Icon(Icons.account_tree_outlined),
                  ),
                  ButtonSegment(
                    value: AnnouncementAudience.people,
                    label: Text(l10n.announcementPeople),
                    icon: const Icon(Icons.person_outline),
                  ),
                ],
                selected: {_audience},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _audience = s.first),
              ),
              const SizedBox(height: 8),
              if (_audience == AnnouncementAudience.departments)
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final d in departments)
                    if (inDept(d.id) > 0)
                      FilterChip(
                        label: Text('${d.label(lang)} (${inDept(d.id)})'),
                        selected: _departments.contains(d.id),
                        onSelected: (on) => setState(() => on ? _departments.add(d.id) : _departments.remove(d.id)),
                      ),
                ]),
              if (_audience == AnnouncementAudience.people) ...[
                TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.search,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (_people.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(spacing: 6, runSpacing: 6, children: [
                      for (final u in users)
                        if (_people.contains(u.id))
                          InputChip(label: Text(u.name), onDeleted: () => setState(() => _people.remove(u.id))),
                    ]),
                  ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 220,
                  child: ListView(children: [
                    for (final u in shown)
                      CheckboxListTile(
                        dense: true,
                        value: _people.contains(u.id),
                        title: Text(u.name),
                        subtitle: Text(u.role.label(l10n)),
                        onChanged: (on) => setState(() => on == true ? _people.add(u.id) : _people.remove(u.id)),
                      ),
                  ]),
                ),
              ],
              Text(
                l10n.announcementRecipientCount(recipients.length),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: recipients.isEmpty ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Divider(height: 24),
              Text(l10n.announcementLanguageHelp,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              language(l10n.announcementEnglish, _title, _body, TextDirection.ltr),
              language(l10n.announcementArabic, _titleAr, _bodyAr, TextDirection.rtl),
              if (_noText)
                Text(l10n.announcementNoText, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _mustRead,
                onChanged: (v) => setState(() => _mustRead = v),
                title: Text(l10n.announcementMustRead),
                subtitle: Text(_mustRead ? l10n.announcementMustReadHelp : l10n.announcementOptionalHelp),
              ),
              const SizedBox(height: 4),
              Text(l10n.announcementPhonesNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton.icon(
          onPressed: recipients.isEmpty ? null : () => _send(recipients),
          icon: const Icon(Icons.send),
          label: Text(l10n.send),
        ),
      ],
    );
  }
}
