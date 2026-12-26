import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import 'score.dart';

String scorePartLabel(AppLocalizations l10n, ScorePart p) => switch (p) {
      ScorePart.visits => l10n.visitsPlusCalls,
      ScorePart.time => l10n.scoreTime,
      ScorePart.newClients => l10n.mrNewClients,
      ScorePart.salesValue => l10n.scoreSalesValue,
      ScorePart.orders => l10n.scoreOrders,
    };

String scorePartHow(AppLocalizations l10n, ScorePart p) => switch (p) {
      ScorePart.visits => l10n.scoreVisitsHow,
      ScorePart.time => l10n.scoreTimeHow,
      ScorePart.newClients => l10n.scoreNewClientsHow,
      ScorePart.salesValue => l10n.scoreSalesValueHow,
      ScorePart.orders => l10n.scoreOrdersHow,
    };

/// "59.1 / 60", "202,492 / 200,000".
String scoreDoneOfTarget(ScorePart p, ScoreLine l) {
  final whole = NumberFormat('#,##0', 'en'), one = NumberFormat('#,##0.#', 'en');
  return '${(p == ScorePart.time ? one : whole).format(l.done)} / ${(p == ScorePart.salesValue ? whole : one).format(l.target)}';
}
