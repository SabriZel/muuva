import 'dart:typed_data';

import 'package:excel/excel.dart';

/// Arma un `.xlsx` con [planilla] (la primera fila es el encabezado, en
/// negrita) en una hoja llamada "Animales".
Uint8List excelDe(List<List<Object>> planilla, {String hoja = 'Animales'}) {
  final libro = Excel.createExcel();
  final inicial = libro.getDefaultSheet() ?? 'Sheet1';
  libro.rename(inicial, hoja);
  final sheet = libro[hoja];
  for (final (i, fila) in planilla.indexed) {
    sheet.appendRow([
      for (final valor in fila)
        switch (valor) {
          final int n => IntCellValue(n),
          final double d => DoubleCellValue(d),
          final Object o => TextCellValue(o.toString()),
        },
    ]);
    if (i == 0) {
      for (var c = 0; c < fila.length; c++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0))
            .cellStyle = CellStyle(
          bold: true,
        );
      }
    }
  }
  if (planilla.isNotEmpty) {
    for (var c = 0; c < planilla.first.length; c++) {
      sheet.setColumnWidth(c, 16);
    }
  }
  return Uint8List.fromList(libro.encode()!);
}

/// Nombre del archivo: "Animales Estancia de ejemplo 2026-12-19.xlsx".
String nombreArchivoAnimales(String finca, DateTime hoy) {
  final limpio = finca.replaceAll(RegExp(r'[\\/:*?"<>|]'), '').trim();
  String dos(int n) => n.toString().padLeft(2, '0');
  return 'Animales $limpio ${hoy.year}-${dos(hoy.month)}-${dos(hoy.day)}.xlsx';
}
