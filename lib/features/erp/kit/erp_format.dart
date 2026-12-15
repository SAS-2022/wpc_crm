import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'erp_spec.dart';

/// Formats shared by every ERP page (plan: SAR money, dd/MM/yyyy dates).

String erpMoney(BuildContext context, double v, [String currency = 'SAR']) {
  final n = NumberFormat('#,##0.00', Localizations.localeOf(context).toString()).format(v);
  return currency.isEmpty ? n : '$n $currency';
}

String erpQty(BuildContext context, double v) =>
    NumberFormat('#,##0.##', Localizations.localeOf(context).toString()).format(v);

String erpDay(BuildContext context, DateTime? d) =>
    d == null ? '' : DateFormat('dd/MM/yyyy', Localizations.localeOf(context).toString()).format(d);

/// A cell value as text, by column kind.
String erpCellText(BuildContext context, ErpKind kind, Object? v) => switch (v) {
      null => '',
      final DateTime d => erpDay(context, d),
      final num n when kind == ErpKind.money => erpMoney(context, n.toDouble(), ''),
      final num n when kind == ErpKind.percent => n == 0 ? '–' : '${erpQty(context, n.toDouble())}%',
      final num n => erpQty(context, n.toDouble()),
      _ => '$v',
    };

Color? erpToneColor(BuildContext context, ErpTone? tone) => switch (tone) {
      null => null,
      ErpTone.neutral => Theme.of(context).colorScheme.outline,
      ErpTone.info => Colors.blue.shade700,
      ErpTone.waiting => Colors.orange.shade800,
      ErpTone.done => Colors.green.shade700,
      ErpTone.danger => Colors.red.shade700,
    };

class ErpPill extends StatelessWidget {
  const ErpPill(this.status, {super.key});
  final ErpStatus status;

  @override
  Widget build(BuildContext context) {
    final c = erpToneColor(context, status.tone)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(border: Border.all(color: c), borderRadius: BorderRadius.circular(10)),
      child: Text(status.label, style: TextStyle(fontSize: 11, color: c)),
    );
  }
}

/// A summary number (label over value).
class ErpTile extends StatelessWidget {
  const ErpTile(this.label, this.value, {super.key, this.tone});
  final String label, value;
  final ErpTone? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: theme.textTheme.bodySmall),
        Text(value,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: erpToneColor(context, tone))),
      ]),
    );
  }
}
