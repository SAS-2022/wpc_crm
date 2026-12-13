import 'package:cloud_functions/cloud_functions.dart';

/// Odoo ↔ CRM matching report (2026-12-13, read only), worked out by the
/// `odooMatchReport` Cloud Function (functions/odooMatch.js, node tested):
/// Name → Tax ID → CR → phone. Developer-only page `/odoo`.
class OdooMatchReport {
  OdooMatchReport(this.data);
  final Map<String, Object?> data;

  static Map<String, Object?> _map(Object? v) =>
      v is Map ? v.map((k, v) => MapEntry('$k', v)) : const {};
  static List<Map<String, Object?>> _rows(Object? v) =>
      v is List ? [for (final r in v) _map(r)] : const [];
  static int _int(Object? v) => v is num ? v.toInt() : 0;

  DateTime? get at => data['at'] is num ? DateTime.fromMillisecondsSinceEpoch(_int(data['at'])) : null;
  DateTime? get linksSavedAt =>
      data['linksSavedAt'] is num ? DateTime.fromMillisecondsSinceEpoch(_int(data['linksSavedAt'])) : null;
  int get linksSaved => _int(data['linksSaved']);
  Map<String, Object?> get odoo => _map(data['odoo']);
  Map<String, Object?> get crm => _map(data['crm']);
  Map<String, Object?> get _rowsMap => _map(data['rows']);

  int odooCount(String key) => _int(odoo[key]);
  int crmCount(String key) => _int(crm[key]);
  int skipped(String key) => _int(_map(odoo['skipped'])[key]);
  int via(String step) => _int(_map(odoo['matchedVia'])[step]);

  List<Map<String, Object?>> get matched => _rows(_rowsMap['matched']);
  List<Map<String, Object?>> get several => _rows(_rowsMap['several']);
  List<Map<String, Object?>> get unmatchedOdoo => _rows(_rowsMap['unmatchedOdoo']);
  List<Map<String, Object?>> get unmatchedCrm => _rows(_rowsMap['unmatchedCrm']);
}

/// The last saved report (`refresh: false`) or a new check against Odoo.
Future<OdooMatchReport?> fetchOdooMatchReport({required bool refresh}) async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooMatchReport', options: HttpsCallableOptions(timeout: const Duration(minutes: 5)))
      .call<Object?>({'refresh': refresh});
  final data = res.data;
  return data is Map ? OdooMatchReport(data.map((k, v) => MapEntry('$k', v))) : null;
}

/// Saves the Odoo ids of the matched clients (`odoo_links/{clientId}`).
Future<int> saveOdooLinks() async {
  final res = await FirebaseFunctions.instance
      .httpsCallable('odooSaveLinks', options: HttpsCallableOptions(timeout: const Duration(minutes: 5)))
      .call<Object?>();
  final d = res.data;
  return d is Map && d['clients'] is num ? (d['clients'] as num).toInt() : 0;
}

/// The webhook address for Odoo's automation rules, and what came in so far.
Future<({String url, int count, DateTime? lastAt, String lastModel})> odooWebhookInfo() async {
  final res = await FirebaseFunctions.instance.httpsCallable('odooWebhookInfo').call<Object?>();
  final d = res.data is Map ? res.data as Map : const {};
  return (
    url: '${d['url'] ?? ''}',
    count: d['count'] is num ? (d['count'] as num).toInt() : 0,
    lastAt: d['lastAt'] is num ? DateTime.fromMillisecondsSinceEpoch((d['lastAt'] as num).toInt()) : null,
    lastModel: '${d['lastModel'] ?? ''}',
  );
}
