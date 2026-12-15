import 'package:excel/excel.dart';
import 'package:intl/intl.dart';

import 'erp_spec.dart';

/// The shown rows of an ERP list as an Excel sheet (the shown columns, in
/// order; numbers stay numbers, dates dd/MM/yyyy, statuses as their labels).
List<int> erpExcel<T>({
  required ErpListSpec<T> spec,
  required List<ErpColumn<T>> columns,
  required List<T> rows,
  required String sheetName,
  bool rtl = false,
}) {
  final excel = Excel.createExcel();
  excel.rename(excel.getDefaultSheet() ?? 'Sheet1', sheetName);
  excel.setDefaultSheet(sheetName);
  final sheet = excel[sheetName];
  sheet.isRTL = rtl;
  final bold = CellStyle(bold: true, backgroundColorHex: ExcelColor.fromHexString('#FFE8EEF4'));
  for (final (i, c) in columns.indexed) {
    sheet.updateCell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0), TextCellValue(c.label), cellStyle: bold);
  }
  final day = DateFormat('dd/MM/yyyy');
  for (final r in rows) {
    sheet.appendRow([
      for (final c in columns)
        if (c.kind == ErpKind.status)
          TextCellValue([for (final s in spec.statuses?.call(r) ?? const <ErpStatus>[]) s.label].join(', '))
        else
          switch (c.value(r)) {
            null => null,
            final num n => DoubleCellValue(n.toDouble()),
            final DateTime d => TextCellValue(day.format(d)),
            final v => TextCellValue('$v'),
          },
    ]);
  }
  return excel.encode()!;
}

/// "quotations_2026-12-13.xlsx"
String erpExportName(String id, DateTime now) => '${id}_${DateFormat('yyyy-MM-dd').format(now)}.xlsx';
