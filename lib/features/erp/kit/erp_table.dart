import 'package:flutter/material.dart';

import 'erp_format.dart';
import 'erp_spec.dart';

/// A plain table of rows by columns (web list, order lines). Columns with a
/// width are fixed; the others share the rest. Optional sortable header and
/// totals row.
class ErpTable<T> extends StatelessWidget {
  const ErpTable({
    super.key,
    required this.columns,
    required this.rows,
    this.statuses,
    this.onTap,
    this.sort,
    this.onSort,
    this.totalsOf,
    this.totalLabel,
  });

  final List<ErpColumn<T>> columns;
  final List<T> rows;
  final List<ErpStatus> Function(T row)? statuses;
  final void Function(T row)? onTap;
  final ErpSort? sort;
  final void Function(ErpColumn<T> column)? onSort;

  /// Rows the totals row sums (all shown rows, not only this page); null = no
  /// totals row.
  final List<T>? totalsOf;
  final String? totalLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final head = theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final line = BorderSide(color: theme.dividerColor.withValues(alpha: 0.4));

    Widget cellBox(ErpColumn<T> c, Widget child) {
      final aligned = Align(alignment: c.numeric ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart, child: child);
      final padded = Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: aligned);
      return c.width == null ? Expanded(child: padded) : SizedBox(width: c.width, child: padded);
    }

    Widget row(List<Widget> cells, {Color? color, VoidCallback? tap}) {
      final r = Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        decoration: BoxDecoration(color: color, border: Border(bottom: line)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells),
      );
      return tap == null ? r : InkWell(onTap: tap, child: r);
    }

    Widget headCell(ErpColumn<T> c) {
      final active = sort?.columnId == c.id;
      final label = Text(c.label, style: head?.copyWith(fontWeight: active ? FontWeight.w700 : null));
      if (onSort == null || !c.sortable) return cellBox(c, label);
      return cellBox(
        c,
        InkWell(
          onTap: () => onSort!(c),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(child: label),
            if (active) Icon(sort!.descending ? Icons.arrow_downward : Icons.arrow_upward, size: 14),
          ]),
        ),
      );
    }

    Widget bodyCell(ErpColumn<T> c, T r) {
      if (c.kind == ErpKind.status) {
        final s = statuses?.call(r) ?? const [];
        return cellBox(c, Wrap(spacing: 4, runSpacing: 4, children: [for (final x in s) ErpPill(x)]));
      }
      final text = erpCellText(context, c.kind, c.value(r));
      final second = c.secondary?.call(r) ?? '';
      final style = TextStyle(
        fontWeight: c.bold ? FontWeight.w600 : null,
        color: erpToneColor(context, c.tone?.call(r)),
      );
      return cellBox(
        c,
        second.isEmpty
            ? Text(text, style: style)
            : Column(crossAxisAlignment: c.numeric ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
                Text(text, style: style),
                Text(second, style: theme.textTheme.bodySmall),
              ]),
      );
    }

    final totals = totalsOf;
    final table = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      row([for (final c in columns) headCell(c)], color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)),
      for (final r in rows) row([for (final c in columns) bodyCell(c, r)], tap: onTap == null ? null : () => onTap!(r)),
      if (totals != null && columns.any((c) => c.total))
        row([
          for (final (i, c) in columns.indexed)
            cellBox(
              c,
              c.total
                  ? Text(erpCellText(context, c.kind, erpTotal(c, totals)), style: const TextStyle(fontWeight: FontWeight.w700))
                  : Text(i == 0 ? (totalLabel ?? '') : '', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
        ], color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35)),
    ]);
    // Narrower than the columns need (phones): scroll sideways instead of
    // squeezing the fixed-width columns past the edge.
    final needed = columns.fold<double>(12, (s, c) => s + (c.width ?? 220));
    return LayoutBuilder(builder: (context, box) {
      if (!box.hasBoundedWidth || box.maxWidth >= needed) return table;
      return SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(width: needed, child: table));
    });
  }
}
