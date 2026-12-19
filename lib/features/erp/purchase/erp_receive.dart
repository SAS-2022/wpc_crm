import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/erp_access.dart';
import '../../attachments/attachments.dart' show PendingFile;
import '../../attachments/image_shrink.dart';
import '../products/erp_product.dart' show ErpWarehouse;
import '../erp_access_providers.dart';
import '../sales/erp_sales.dart';
import 'erp_purchase.dart';

// Receiving goods (2026-12-17, user: warehouse supervisors receive, on phones
// and web; asked each time whether the rest of a short receipt still comes).
// Receipts of the Odoo TEST copy (`erp_test_receipts`, read by
// `odooTestOpenReceipts`); "Validate" queues `receipt.validate` (functions
// odooReceipts.js). Pure parts tested in test/erp_receive_test.dart.

const openReceiptStates = ['confirmed', 'waiting', 'assigned'];

/// What the typed quantities mean for [moves]: nothing typed, some less
/// than ordered (short), some more (over).
({bool empty, bool short, bool over}) receiveCheck(List<ErpDeliveryMove> moves, Map<int, double> typed) {
  var empty = true, short = false, over = false;
  for (final m in moves) {
    final id = m.id;
    if (id == null) continue;
    final q = typed[id] ?? 0;
    if (q > 0) empty = false;
    if (q < m.demand - 1e-9) short = true;
    if (q > m.demand + 1e-9) over = true;
  }
  return (empty: empty, short: short, over: over);
}

/// The command lines: every move with its received quantity (0 when blank).
/// The lines that can be received: Odoo keeps cancelled (and already done)
/// moves on the receipt (e.g. KSA/IN/00032: 13 of 15 cancelled, "Ordered 0");
/// they're not shown and never sent (2026-12-19).
List<ErpDeliveryMove> receivableMoves(Iterable<ErpDeliveryMove> moves) => [
      for (final m in moves)
        if (m.id != null && m.state != 'cancel' && m.state != 'done') m,
    ];

List<Map<String, Object?>> receiveLines(List<ErpDeliveryMove> moves, Map<int, double> typed) => [
      for (final m in moves)
        if (m.id != null) {'moveId': m.id, 'qty': typed[m.id] ?? 0},
    ];

/// Open receipts first by planned date (oldest first), then by name.
List<ErpDelivery> sortReceipts(Iterable<ErpDelivery> rows) => [...rows]..sort((a, b) {
      final x = a.scheduled, y = b.scheduled;
      if (x != null && y != null && x != y) return x.compareTo(y);
      if (x == null && y != null) return 1;
      if (x != null && y == null) return -1;
      return a.name.compareTo(b.name);
    });

/// Returns to the vendor (2026-12-17, user: warehouse supervisors, reason
/// required, the PO's received quantity always goes down).
const returnReasons = ['damaged', 'wrongItem', 'extra', 'quality', 'other'];

/// What can still go back on a received line.
double returnLeft(ErpDeliveryMove m) => (m.done - m.returned) < 0 ? 0 : m.done - m.returned;

/// Problems of a return: 'qty' (nothing typed), 'tooMuch', 'reason', 'note'.
List<String> returnProblems(List<ErpDeliveryMove> moves, Map<int, double> typed, String? reason, String note) => [
      if (!moves.any((m) => (typed[m.id] ?? 0) > 0)) 'qty',
      if (moves.any((m) => (typed[m.id] ?? 0) > returnLeft(m) + 1e-9)) 'tooMuch',
      if (reason == null || !returnReasons.contains(reason)) 'reason',
      if (reason == 'other' && note.trim().isEmpty) 'note',
    ];

/// Whether anything of a received receipt can still go back.
bool canReturnSome(ErpDelivery d) => d.isDone && !d.isReturn && d.moves.any((m) => returnLeft(m) > 0);

/// Who sees the receive pages: the switch, or Stock / Purchasing "all" (view).
bool seesReceiving(ErpAccess a) =>
    a.canReceive || a.of(ErpArea.stock) == ErpLevel.all || a.of(ErpArea.purchasing) == ErpLevel.all;

// --- Own warehouse (2026-12-17, user) ------------------------------------------------

/// The Odoo warehouse of a receipt: receipts carry the warehouse NAME (from
/// the operation type "WH Riyadh: Receipts"), matched to erp_meta/products.
int? warehouseIdOf(ErpDelivery d, List<ErpWarehouse> warehouses) {
  for (final w in warehouses) {
    if (w.name == d.warehouse) return w.id;
  }
  return null;
}

/// Whether [a] receives / returns goods of receipt [d] (switch + warehouse).
bool receivesHere(ErpAccess a, ErpDelivery d, List<ErpWarehouse> warehouses) =>
    a.canReceive && a.coversWarehouse(warehouseIdOf(d, warehouses));

/// Receipts of the person's warehouses only (everyone else: all of them).
List<ErpDelivery> ofMyWarehouses(ErpAccess a, List<ErpDelivery> rows, List<ErpWarehouse> warehouses) =>
    a.warehouses.isEmpty ? rows : [for (final r in rows) if (a.coversWarehouse(warehouseIdOf(r, warehouses))) r];

// --- Photos (2026-12-17, user) --------------------------------------------------------
// Delivery note / damage photos (or a PDF) taken while receiving or returning,
// or added later: uploaded to Storage `erp_receive_photos/{uid}/…` (storage
// rules: own folder, read by Stock / Purchasing "all"), sent with the command;
// the function attaches them to the Odoo transfer (chatter attachment) and
// lists them on the receipt doc as `photos`.

/// At most this many files with one command (= functions odooReceipts.js).
const maxReceivePhotos = 10;

/// Largest file (Odoo takes it as base64 through the API).
const maxReceivePhotoBytes = 10 * 1024 * 1024;

class ReceiptPhoto {
  ReceiptPhoto(Map<String, Object?> m)
      : path = '${m['path'] ?? ''}',
        name = '${m['name'] ?? ''}',
        contentType = '${m['contentType'] ?? ''}',
        byId = '${m['byId'] ?? ''}',
        stage = '${m['stage'] ?? ''}',
        inOdoo = m['odooId'] is num,
        at = m['at'] is num ? DateTime.fromMillisecondsSinceEpoch((m['at'] as num).toInt()) : null;
  final String path, name, contentType, byId;

  /// 'received' | 'returned' | 'added' (later).
  final String stage;
  final bool inOdoo;
  final DateTime? at;
  bool get isImage => contentType.startsWith('image/');
}

List<ReceiptPhoto> receiptPhotos(ErpDelivery d) => photosOf(d.photoData);

/// The `photos` list of a receipt / vendor bill doc.
List<ReceiptPhoto> photosOf(List<Object?> data) => [
      for (final p in data)
        if (p is Map) ReceiptPhoto(Map<String, Object?>.from(p)),
    ];

/// Uploads [files] (photos scaled down) and returns what the command carries.
/// [folder] = the Storage folder (receipts; `erp_bill_files` for vendor bills).
Future<List<Map<String, Object?>>> uploadReceivePhotos(String uid, List<PendingFile> files, {String folder = 'erp_receive_photos'}) async {
  final out = <Map<String, Object?>>[];
  final now = DateTime.now().millisecondsSinceEpoch;
  for (var i = 0; i < files.length; i++) {
    final f = files[i];
    var name = f.name, bytes = f.bytes, type = f.contentType;
    if (const {'image/jpeg', 'image/png', 'image/webp'}.contains(type)) {
      try {
        final s = await shrinkPhotoAsync(bytes);
        if (s != null && s.reencoded) {
          bytes = s.photo;
          type = 'image/jpeg';
          if (!RegExp(r'\.jpe?g$', caseSensitive: false).hasMatch(name)) name = '${name.replaceAll(RegExp(r'\.\w+$'), '')}.jpg';
        }
      } catch (_) {
        // Unreadable: sent as it is.
      }
    }
    final path = '$folder/$uid/${now}_${i}_${name.replaceAll(RegExp(r'[^\w.\-]+'), '_')}';
    await FirebaseStorage.instance.ref(path).putData(bytes, SettableMetadata(contentType: type));
    out.add({'path': path, 'name': name});
  }
  return out;
}

/// Download link of a receipt photo (Storage rules decide who may).
final receiptPhotoUrlProvider = FutureProvider.family<String, String>(
  (ref, path) => FirebaseStorage.instance.ref(path).getDownloadURL(),
);

final _seesProvider = Provider<bool>((ref) => seesReceiving(ref.watch(erpAccessProvider)));
FirebaseFirestore get _db => FirebaseFirestore.instance;
Map<String, Object?> _withId(DocumentSnapshot<Map<String, dynamic>> d) => {...?d.data(), 'id': int.tryParse(d.id) ?? 0};

/// Open receipts of the test copy.
final openTestReceiptsProvider = StreamProvider<List<ErpDelivery>>((ref) {
  if (!ref.watch(_seesProvider)) return Stream.value(const []);
  return _db
      .collection('erp_test_receipts')
      .where('state', whereIn: openReceiptStates)
      .snapshots()
      .map((s) => sortReceipts([for (final d in s.docs) if (d.data()['gone'] != true) erpReceiptOf(_withId(d))]));
});

/// Received (done) receipts of the test copy, newest first (to return goods).
final receivedTestReceiptsProvider = StreamProvider<List<ErpDelivery>>((ref) {
  if (!ref.watch(_seesProvider)) return Stream.value(const []);
  return _db.collection('erp_test_receipts').where('state', isEqualTo: 'done').snapshots().map((s) {
    final rows = [
      for (final d in s.docs)
        if (d.data()['gone'] != true && d.data()['isReturn'] != true) erpReceiptOf(_withId(d)),
    ];
    rows.sort((a, b) => (b.doneAt ?? DateTime(0)).compareTo(a.doneAt ?? DateTime(0)));
    return rows;
  });
});

/// Returns made of receipt [id].
final testReturnsOfProvider = StreamProvider.family<List<ErpDelivery>, int>((ref, id) {
  if (!ref.watch(_seesProvider)) return Stream.value(const []);
  return _db
      .collection('erp_test_receipts')
      .where('returnOfId', isEqualTo: id)
      .snapshots()
      .map((s) => [for (final d in s.docs) if (d.data()['gone'] != true) erpReceiptOf(_withId(d))]);
});

/// One test receipt with its moves (receive page).
final testReceiptProvider = StreamProvider.family<ErpDelivery?, int>((ref, id) {
  if (!ref.watch(_seesProvider)) return Stream.value(null);
  return _db.doc('erp_test_receipts/$id').snapshots().asyncMap((s) async {
    if (!s.exists) return null;
    final moves = await _db.doc('erp_test_receipt_moves/$id').get();
    return erpReceiptOf(_withId(s)).withMoves(moves.data()?['moves'] as List? ?? const []);
  });
});

/// Reads the open receipts from the test copy again (≤ once a minute unless [refresh]).
Future<void> refreshOpenTestReceipts({bool refresh = false}) => FirebaseFunctions.instance
    .httpsCallable('odooTestOpenReceipts', options: HttpsCallableOptions(timeout: const Duration(minutes: 2)))
    .call<Object?>({'refresh': refresh});
