import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_user.dart';
import '../../core/providers.dart';
import '../attachments/attachments.dart';
import '../import/import_plan.dart';
import '../import/location_import.dart';
import '../notifications/notifications.dart';
import '../plan/plan_task.dart';
import 'client.dart';
import 'client_required.dart';
import 'given_items.dart';
import 'duplicates.dart';
import 'merge.dart';
import 'transfer.dart';
import '../../core/saving.dart';
import 'client_status.dart';
import 'client_tags.dart';
import 'client_visitors.dart';
import 'client_links.dart';
import '../projects/project.dart';
import '../projects/projects_repository.dart';
import 'client_stamp.dart';

/// Every client the signed-in user may read (all for KAM/managers, own for
/// sales execs), hidden ones included: for the client page, imports and
/// duplicate checks.
final allClientsProvider = StreamProvider<List<Client>>((ref) {
  final me = ref.watch(currentUserProvider).value;
  if (me == null) return Stream.value(const []);
  final clients = FirebaseFirestore.instance.collection('clients');
  List<Client> sorted(Iterable<Client> list) => list.toList()..sort((a, b) => a.name.compareTo(b.name));
  if (me.can.isSupervisor) return clients.snapshots().map((s) => sorted(s.docs.map(Client.fromDoc)));
  // A sales exec: their own clients plus those they are asked to visit
  // (`visitorIds`, 2026-11-21), the latter with only their locations.
  return _mergeClientStreams(
    clients.where('assignedTo', isEqualTo: me.id).snapshots(),
    clients.where('visitorIds', arrayContains: me.id).snapshots(),
    (docs) => sorted(docs.map((d) => Client.fromDoc(d, viewerId: me.id))),
  );
});

/// Both queries' latest results as one list (a client in both once, own first).
Stream<List<Client>> _mergeClientStreams(
  Stream<QuerySnapshot<Map<String, dynamic>>> own,
  Stream<QuerySnapshot<Map<String, dynamic>>> visiting,
  List<Client> Function(Iterable<DocumentSnapshot<Map<String, dynamic>>>) build,
) {
  late StreamController<List<Client>> out;
  QuerySnapshot<Map<String, dynamic>>? a, b;
  var visitingFailed = false;
  final subs = <StreamSubscription<Object?>>[];
  void emit() {
    if (a == null || (b == null && !visitingFailed)) return;
    final byId = <String, DocumentSnapshot<Map<String, dynamic>>>{
      for (final d in b?.docs ?? const <QueryDocumentSnapshot<Map<String, dynamic>>>[]) d.id: d,
      for (final d in a!.docs) d.id: d,
    };
    out.add(build(byId.values));
  }
  out = StreamController<List<Client>>(
    onListen: () {
      subs.add(own.listen((s) {
        a = s;
        emit();
      }, onError: out.addError));
      // Rules not deployed yet / older data: own clients still show.
      subs.add(visiting.listen((s) {
        b = s;
        emit();
      }, onError: (_) {
        visitingFailed = true;
        emit();
      }));
    },
    onCancel: () async {
      for (final s in subs) {
        await s.cancel();
      }
    },
  );
  return out.stream;
}

/// The clients used everywhere else (lists, map, plans, statistics): hidden
/// ones left out.
final clientsProvider = Provider<AsyncValue<List<Client>>>(
  (ref) => ref.watch(allClientsProvider).whenData((list) => list.where((c) => !c.hidden).toList()),
);

/// Every readable client by id (e.g. a branch's main company name).
final clientsByIdProvider = Provider<Map<String, Client>>(
  (ref) => {for (final c in ref.watch(allClientsProvider).value ?? const <Client>[]) c.id: c},
);

/// Ids of hidden clients, to leave their visits and plan items out of statistics.
final hiddenClientIdsProvider = Provider<Set<String>>((ref) => {
      for (final c in ref.watch(allClientsProvider).value ?? const <Client>[])
        if (c.hidden) c.id,
    });

/// Salesperson filter shared by the client list and map: clients of any of
/// these people (several allowed, user request 2026-10-19); empty = everyone,
/// [unassignedFilter] = clients without a salesperson.
final salesFilterProvider = NotifierProvider<SalesFilter, Set<String>>(SalesFilter.new);
const unassignedFilter = '_unassigned';

/// Also the clients a picked person is asked to visit (2026-11-21).
bool matchesSalesFilter(Client c, Set<String> filter) => matchesOwnerOrVisitor(c, filter, unassignedFilter);

class SalesFilter extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) => state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};

  /// Only this person (null = everyone).
  void only(String? id) => state = id == null ? const {} : {id};

  void clear() => state = const {};
}

/// Company / individual filter shared by the client list and map; null = all.
final clientTypeFilterProvider = NotifierProvider<ClientTypeFilter, String?>(ClientTypeFilter.new);

class ClientTypeFilter extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

/// Tag filter shared by the client list and map: clients with any of these
/// tags; empty = all.
final tagFilterProvider = NotifierProvider<TagFilter, Set<String>>(TagFilter.new);

class TagFilter extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) => state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};

  void clear() => state = const {};
}

/// Clients due for a new catalog / display stand: any of these items given
/// longer ago than its renewal days (`settings/givenItems`); empty = all.
final givenDueFilterProvider = NotifierProvider<GivenDueFilter, Set<GivenItem>>(GivenDueFilter.new);

class GivenDueFilter extends Notifier<Set<GivenItem>> {
  @override
  Set<GivenItem> build() => const {};

  void toggle(GivenItem item) => state = state.contains(item) ? ({...state}..remove(item)) : {...state, item};

  void clear() => state = const {};
}

/// Client status filter shared by the client list and map: the statuses
/// shown. Active only by default; closed / not working clients appear when
/// ticked (user request 2026-10-19).
final clientStatusFilterProvider = NotifierProvider<ClientStatusFilter, Set<ClientStatus>>(ClientStatusFilter.new);

const defaultStatusFilter = {ClientStatus.active};

class ClientStatusFilter extends Notifier<Set<ClientStatus>> {
  @override
  Set<ClientStatus> build() => defaultStatusFilter;

  /// Never empty: unticking the last one goes back to active.
  void toggle(ClientStatus s) {
    final next = state.contains(s) ? ({...state}..remove(s)) : {...state, s};
    state = next.isEmpty ? defaultStatusFilter : next;
  }

  void reset() => state = defaultStatusFilter;
}

bool isDefaultStatusFilter(Set<ClientStatus> s) => s.length == 1 && s.contains(ClientStatus.active);

/// Active clients only, for plans, Home statistics and reports: closed and
/// not working clients aren't expected to be visited.
final workingClientsProvider = Provider<AsyncValue<List<Client>>>(
  (ref) => ref.watch(clientsProvider).whenData((list) => list.where((c) => c.isActive).toList()),
);

/// Salesperson, company / individual, tag, "catalog due", status and project filters together.
bool Function(Client) _clientFilter(Ref ref) {
  final inProject = projectClientFilter(
    ref.watch(projectsProvider).value ?? const [],
    ref.watch(projectFilterProvider),
    ref.watch(projectStageFilterProvider),
  );
  final sales = ref.watch(salesFilterProvider);
  final type = ref.watch(clientTypeFilterProvider);
  final tags = ref.watch(tagFilterProvider);
  final knownTags = ref.watch(clientTagsByIdProvider).keys.toSet();
  final due = ref.watch(givenDueFilterProvider);
  final statuses = ref.watch(clientStatusFilterProvider);
  final givenRules = ref.watch(givenItemRulesProvider).value ?? GivenItemRules.defaults;
  final now = DateTime.now();
  return (c) =>
      matchesSalesFilter(c, sales) &&
      (type == null || c.clientType == type) &&
      matchesTagFilter(c.tagIds, tags, knownTags) &&
      statuses.contains(c.status) &&
      inProject(c.id) &&
      (due.isEmpty || due.any((item) => givenStatus(c.given[item], item, givenRules, now) == GivenStatus.due));
}

final filteredClientsProvider = Provider<AsyncValue<List<Client>>>((ref) {
  final matches = _clientFilter(ref);
  return ref.watch(clientsProvider).whenData((list) => list.where(matches).toList());
});

/// Hidden clients under the sales filter, for the client list's "Hidden" chip.
final filteredHiddenClientsProvider = Provider<List<Client>>((ref) {
  final matches = _clientFilter(ref);
  return [
    for (final c in ref.watch(allClientsProvider).value ?? const <Client>[])
      if (c.hidden && matches(c)) c,
  ];
});

/// Possible duplicates among the visible clients (KAM / managers). With a
/// salesperson filter, groups with at least one of their clients.
final duplicateGroupsProvider = Provider<List<DuplicateGroup>>((ref) {
  final me = ref.watch(currentUserProvider).value;
  if (me == null || !me.can.isSupervisor) return const [];
  final groups = ref.watch(_allDuplicateGroupsProvider);
  final filter = ref.watch(salesFilterProvider);
  return [
    for (final g in groups)
      if (g.clients.any((c) => matchesSalesFilter(c, filter))) g,
  ];
});

final _allDuplicateGroupsProvider =
    Provider<List<DuplicateGroup>>((ref) => findDuplicates(ref.watch(clientsProvider).value ?? const []));

final clientsRepositoryProvider = Provider((ref) => ClientsRepository());

class ClientsRepository {
  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _clients => _db.collection('clients');

  /// Adds a client by hand (not from Odoo); returns its id.
  Future<String> create(Map<String, dynamic> data, {required String createdBy}) => saving(() async {
    final missing = missingClientFields(data);
    if (missing.isNotEmpty) throw ArgumentError('Client is missing: ${missing.map((f) => f.name).join(', ')}');
    final ref = await _clients.add({...clientChangeStamp(),
      ...data,
      'nameKey': Client.normalizeName(data['name'] as String),
      'aliases': const <String>[],
      'tags': '',
      'odooSalesperson': '',
      'googlePin': '',
      'lastVisitAt': null,
      'source': 'manual',
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  });

  Future<void> update(String clientId, Map<String, dynamic> data) => saving(() {
    if (data.containsKey('name') && ((data['name'] as String?) ?? '').trim().isEmpty) {
      throw ArgumentError('A client needs a name');
    }
    return _clients.doc(clientId).update({...clientChangeStamp(), ...data, 'updatedAt': FieldValue.serverTimestamp()});
  });

  /// KAM / managers hide a client from lists and statistics, or show it again.
  Future<void> setHidden(String clientId, {required bool hidden, required String by}) => saving(() =>
      setHiddenMany([clientId], hidden: hidden, by: by));

  /// [setHidden] for several clients, in batches (500 writes per batch max).
  Future<void> setHiddenMany(List<String> clientIds, {required bool hidden, required String by}) => saving(() async {
    for (var i = 0; i < clientIds.length; i += 400) {
      final batch = _db.batch();
      for (final id in clientIds.skip(i).take(400)) {
        batch.update(_clients.doc(id), {...clientChangeStamp(),
          'hidden': hidden,
          'hiddenBy': hidden ? by : null,
          'hiddenAt': hidden ? FieldValue.serverTimestamp() : null,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
  });

  /// Adds [add] and removes [remove] tag ids on several clients, in batches.
  Future<void> setTagsMany(List<String> clientIds, {Set<String> add = const {}, Set<String> remove = const {}}) => saving(() async {
    // Firestore can't arrayUnion and arrayRemove one field in one update.
    for (final (field, ids) in [(FieldValue.arrayUnion, add), (FieldValue.arrayRemove, remove)]) {
      if (ids.isEmpty) continue;
      for (var i = 0; i < clientIds.length; i += 400) {
        final batch = _db.batch();
        for (final id in clientIds.skip(i).take(400)) {
          batch.update(_clients.doc(id), {...clientChangeStamp(), 'tagIds': field(ids.toList()), 'updatedAt': FieldValue.serverTimestamp()});
        }
        await batch.commit();
      }
    }
  });

  /// Marks [clients] as different customers, so they stop showing as
  /// possible duplicates of each other.
  /// Saves who else visits [client] and where ("Also visited by",
  /// 2026-11-21); people newly added (or given other locations) are told.
  Future<void> setVisitAssignments(Client client, List<VisitAssignment> list, {required String byId}) => saving(() async {
    await _clients.doc(client.id).update({...clientChangeStamp(), ...visitAssignmentsUpdate(list), 'updatedAt': FieldValue.serverTimestamp()});
    final before = {for (final a in client.visitAssignments) a.uid: a.locationIds.toSet()};
    for (final a in list) {
      final old = before[a.uid];
      if (old != null && old.length == a.locationIds.length && old.containsAll(a.locationIds)) continue;
      await sendNotifications(
        toIds: [a.uid],
        type: NotificationType.clientVisitAssigned,
        fromId: byId,
        ownerId: client.assignedTo ?? '',
        date: '',
        count: a.locationIds.length,
        ref: client.id,
        clientName: client.name,
      );
    }
  });

  Future<void> markNotDuplicates(List<Client> clients) => saving(() async {
    final batch = _db.batch();
    for (final c in clients) {
      batch.update(_clients.doc(c.id), {...clientChangeStamp(),
        'notDuplicates': FieldValue.arrayUnion([for (final o in clients) if (o.id != c.id) o.id]),
      });
    }
    await batch.commit();
  });

  /// How many visits (and calls) were made to the client, by anyone.
  Future<int> visitCount(String clientId) async =>
      (await _db.collection('visits').where('clientId', isEqualTo: clientId).count().get()).count ?? 0;

  /// Sales manager / GM: deletes the client with its plan items and its
  /// photos / files. Its visits stay (they carry the client's name), so
  /// visit history, reports and targets don't change (user decision 2026-10-17).
  Future<void> delete(Client client) => saving(() async {
    final files = AttachmentsRepository();
    final owner = (parent: AttachmentParent.clients, id: client.id);
    for (final d in (await _clients.doc(client.id).collection('attachments').get()).docs) {
      await files.delete(owner, Attachment.fromDoc(d));
    }
    final tasks = await _db.collection('tasks').where('clientId', isEqualTo: client.id).get();
    for (var i = 0; i < tasks.docs.length; i += 400) {
      final batch = _db.batch();
      for (final t in tasks.docs.skip(i).take(400)) {
        batch.delete(t.reference);
      }
      await batch.commit();
    }
    // Its branches go to its own main company (or stand alone).
    await moveBranches(client.id, client.parentId);
    // Last, so a failure above leaves the client in place.
    await _clients.doc(client.id).delete();
  });

  /// Sales manager / GM: merges [others] into [keep]. Their visits, plan
  /// items and attachments move to [keep] (files stay where they are; the
  /// download links keep working), [keep] gets their details (see
  /// [mergeUpdate]) and they are deleted.
  Future<void> merge(Client keep, List<Client> others, {required String byId}) => saving(() async {
    final ops = <void Function(WriteBatch)>[];
    for (final o in others) {
      for (final collection in ['visits', 'tasks']) {
        final s = await _db.collection(collection).where('clientId', isEqualTo: o.id).get();
        for (final d in s.docs) {
          ops.add((b) => b.update(d.reference, {'clientId': keep.id, 'clientName': keep.name}));
        }
      }
      final files = await _clients.doc(o.id).collection('attachments').get();
      for (final d in files.docs) {
        ops.add((b) => b.set(_clients.doc(keep.id).collection('attachments').doc(d.id), d.data()));
        ops.add((b) => b.delete(d.reference));
      }
    }
    for (var i = 0; i < ops.length; i += 400) {
      final batch = _db.batch();
      for (final op in ops.skip(i).take(400)) {
        op(batch);
      }
      await batch.commit();
    }
    // Branches of the merged clients now belong to the kept one.
    for (final o in others) {
      await moveBranches(o.id, keep.id);
    }
    // Last, so a failure above leaves both clients in place.
    final batch = _db.batch();
    batch.update(_clients.doc(keep.id), {...clientChangeStamp(),
      ...mergeUpdate(keep, others, byId: byId, at: DateTime.now()),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    for (final o in others) {
      batch.delete(_clients.doc(o.id));
    }
    await batch.commit();
  });

  /// Moves [clients] to the sales executive [toId] (null = unassigned):
  /// logs the move on each client, removes the previous owner's open plan
  /// items for them from today on, and notifies both people. Clients already
  /// with [toId] are skipped; returns how many were moved.
  Future<int> transfer(List<Client> clients, {required String? toId, required AppUser by}) => saving(() async {
    final moved = clients.where((c) => c.assignedTo != toId).toList();
    if (moved.isEmpty) return 0;
    final now = DateTime.now();
    for (var i = 0; i < moved.length; i += 400) {
      final batch = _db.batch();
      for (final c in moved.skip(i).take(400)) {
        final entry = ClientTransfer(fromId: c.assignedTo, toId: toId, byId: by.id, at: now);
        batch.update(_clients.doc(c.id), {...clientChangeStamp(),
          'assignedTo': toId,
          'transfers': FieldValue.arrayUnion([entry.toMap()]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }

    // Open plan items of the previous owners (whereIn takes 30 values).
    final previousOwner = {for (final c in moved) c.id: c.assignedTo};
    final tasks = <PlanTask>[];
    final ids = previousOwner.keys.toList();
    for (var i = 0; i < ids.length; i += 30) {
      final s = await _db.collection('tasks').where('clientId', whereIn: ids.skip(i).take(30).toList()).get();
      tasks.addAll(s.docs.map(PlanTask.fromDoc));
    }
    final drop = planItemsToDrop(tasks, previousOwner, dayKey(now));
    for (var i = 0; i < drop.length; i += 400) {
      final batch = _db.batch();
      for (final t in drop.skip(i).take(400)) {
        batch.delete(_db.collection('tasks').doc(t.id));
      }
      await batch.commit();
    }

    if (toId != null) {
      await sendNotifications(
        toIds: [toId],
        type: NotificationType.clientsTransferredIn,
        fromId: by.id,
        ownerId: '',
        date: '',
        count: moved.length,
      );
    }
    final countByOwner = <String, int>{};
    for (final owner in previousOwner.values.nonNulls) {
      countByOwner[owner] = (countByOwner[owner] ?? 0) + 1;
    }
    for (final MapEntry(key: owner, value: count) in countByOwner.entries) {
      await sendNotifications(
        toIds: [owner],
        type: NotificationType.clientsTransferredOut,
        fromId: by.id,
        ownerId: toId ?? '',
        date: '',
        count: count,
      );
    }
    return moved.length;
  });

  /// Sets the location of matched clients (from a "name → location" sheet).
  Future<void> updateLocations(List<LocationUpdate> updates) => saving(() async {
    for (var i = 0; i < updates.length; i += 400) {
      final batch = _db.batch();
      for (final u in updates.skip(i).take(400)) {
        batch.update(_clients.doc(u.client.id), {...clientChangeStamp(),
          'lat': u.coords.lat,
          'lng': u.coords.lng,
          if (u.row.link.isNotEmpty) 'googlePin': u.row.link,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
  });

  /// Adds the unmatched rows of a "name → location" sheet as new clients,
  /// assigned through `users.odooName`, and records an `import_batches` entry.
  Future<void> createFromLocationSheet(
    List<NewLocationClient> rows, {
    required Map<String, String> uidBySalesperson,
    required String fileName,
    required String importedBy,
    required String defaultCategory,
  }) => saving(() async {
    final batchRef = _db.collection('import_batches').doc();
    for (var i = 0; i < rows.length; i += 400) {
      final batch = _db.batch();
      for (final (:row, :coords) in rows.skip(i).take(400)) {
        batch.set(_clients.doc(), {...clientChangeStamp(),
          'name': row.name,
          'nameKey': Client.normalizeName(row.name),
          'aliases': const <String>[],
          'vat': row.vat,
          'city': row.area,
          'address': '',
          'phone': '',
          'mobile': '',
          'tags': '',
          'odooSalesperson': row.salesperson,
          'notes': row.note,
          'googlePin': row.link,
          'lat': coords?.lat,
          'lng': coords?.lng,
          'assignedTo': uidBySalesperson[normalizeSalesperson(row.salesperson)],
          'category': defaultCategory,
          'lastVisitAt': null,
          'source': 'import',
          'importBatchId': batchRef.id,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
    await batchRef.set({
      'fileName': fileName,
      'importedBy': importedBy,
      'added': rows.length,
      'updated': 0,
      'unchanged': 0,
      'withoutLocation': rows.where((r) => r.coords == null).length,
      'createdAt': FieldValue.serverTimestamp(),
    });
  });

  /// Writes the plan in batches (Firestore allows 500 writes per batch) and
  /// records an `import_batches` entry for the dashboard.
  Future<void> commitImport(
    ImportPlan plan, {
    required String fileName,
    required String importedBy,
    required String defaultCategory,
  }) => saving(() async {
    final batchRef = _db.collection('import_batches').doc();
    final ops = <void Function(WriteBatch)>[
      for (final w in plan.creates)
        (b) => b.set(_clients.doc(), {...clientChangeStamp(),
              ...w.data,
              if (!w.data.containsKey('category')) 'category': defaultCategory,
              'importBatchId': batchRef.id,
              'createdAt': FieldValue.serverTimestamp(),
            }),
      for (final w in plan.updates)
        (b) => b.update(_clients.doc(w.existingId), {...clientChangeStamp(),
              ...w.data,
              'updatedAt': FieldValue.serverTimestamp(),
            }),
    ];
    for (var i = 0; i < ops.length; i += 400) {
      final batch = _db.batch();
      for (final op in ops.skip(i).take(400)) {
        op(batch);
      }
      await batch.commit();
    }
    await batchRef.set({
      'fileName': fileName,
      'importedBy': importedBy,
      'added': plan.creates.length,
      'updated': plan.updates.length,
      'unchanged': plan.unchanged,
      'withoutLocation': plan.newWithoutPin.length + plan.newWithUnreadablePin.length,
      'createdAt': FieldValue.serverTimestamp(),
    });
  });
}
