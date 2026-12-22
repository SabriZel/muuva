/// Un lector de `.xlsx` chico y tolerante: solo lee los valores de las
/// celdas (texto, número, fecha). El paquete `excel` falla con archivos que
/// guardan otros programas, así que para leer se usa este.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Las hojas de [bytes] (nombre → filas de celdas). Las celdas son `String`,
/// `num`, `DateTime` (UTC, sin hora) o `null`. Lanza [FormatException] si no
/// es un `.xlsx`.
Map<String, List<List<Object?>>> leerXlsx(Uint8List bytes) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } on Object {
    throw const FormatException('No es un .xlsx');
  }
  final archivos = {
    for (final f in zip.files)
      if (f.isFile) f.name.replaceAll(r'\', '/').toLowerCase(): f,
  };
  XmlDocument? xml(String ruta) {
    final f = archivos[ruta.toLowerCase()];
    if (f == null) return null;
    return XmlDocument.parse(utf8.decode(f.content as List<int>));
  }

  final libro = xml('xl/workbook.xml');
  if (libro == null) throw const FormatException('No es un .xlsx');

  // rId → archivo de la hoja.
  final destinos = <String, String>{};
  for (final r
      in xml('xl/_rels/workbook.xml.rels')?.findAllElements('Relationship') ??
          const <XmlElement>[]) {
    final id = r.getAttribute('Id');
    var destino = r.getAttribute('Target');
    if (id == null || destino == null) continue;
    destino = destino.startsWith('/')
        ? destino.substring(1)
        : 'xl/${destino.replaceFirst(RegExp(r'^\./'), '')}';
    destinos[id] = destino;
  }

  final compartidos = [
    for (final si
        in xml('xl/sharedStrings.xml')?.findAllElements('si') ??
            const <XmlElement>[])
      _textoDe(si),
  ];
  final estilosFecha = _estilosFecha(xml('xl/styles.xml'));

  final hojas = <String, List<List<Object?>>>{};
  var n = 0;
  for (final hoja in libro.findAllElements('sheet')) {
    n++;
    final nombre = hoja.getAttribute('name') ?? 'Hoja $n';
    final rid = hoja.attributes
        .where((a) => a.name.local == 'id')
        .map((a) => a.value)
        .firstOrNull;
    final ruta = destinos[rid] ?? 'xl/worksheets/sheet$n.xml';
    final doc = xml(ruta);
    if (doc == null) continue;
    final filas = <List<Object?>>[];
    for (final fila in doc.findAllElements('row')) {
      final numFila = int.tryParse(fila.getAttribute('r') ?? '');
      final indice = numFila == null ? filas.length : numFila - 1;
      while (filas.length < indice) {
        filas.add([]);
      }
      final celdas = <Object?>[];
      for (final c in fila.findElements('c')) {
        final col = _columna(c.getAttribute('r')) ?? celdas.length;
        while (celdas.length < col) {
          celdas.add(null);
        }
        celdas.add(_valor(c, compartidos, estilosFecha));
      }
      while (celdas.isNotEmpty && celdas.last == null) {
        celdas.removeLast();
      }
      filas.add(celdas);
    }
    while (filas.isNotEmpty && filas.last.every((c) => c == null)) {
      filas.removeLast();
    }
    hojas[nombre] = filas;
  }
  return hojas;
}

String _textoDe(XmlElement e) =>
    e.findAllElements('t').map((t) => t.innerText).join();

/// 'C12' → 2.
int? _columna(String? ref) {
  if (ref == null) return null;
  final letras = RegExp('^[A-Za-z]+').stringMatch(ref);
  if (letras == null) return null;
  var n = 0;
  for (final c in letras.toUpperCase().codeUnits) {
    n = n * 26 + (c - 64);
  }
  return n - 1;
}

Object? _valor(XmlElement c, List<String> compartidos, Set<int> fechas) {
  final tipo = c.getAttribute('t');
  final v = c.getElement('v')?.innerText;
  switch (tipo) {
    case 's':
      final i = int.tryParse(v ?? '');
      return i == null || i >= compartidos.length
          ? null
          : _limpio(compartidos[i]);
    case 'inlineStr':
      final is_ = c.getElement('is');
      return is_ == null ? null : _limpio(_textoDe(is_));
    case 'str':
    case 'e':
      return _limpio(v);
    case 'b':
      return v == '1' ? 'Sí' : 'No';
    case 'd':
      final f = DateTime.tryParse(v ?? '');
      return f == null ? _limpio(v) : DateTime.utc(f.year, f.month, f.day);
  }
  if (v == null) return null;
  final n = num.tryParse(v);
  if (n == null) return _limpio(v);
  final estilo = int.tryParse(c.getAttribute('s') ?? '');
  if (estilo != null && fechas.contains(estilo) && n > 0 && n < 80000) {
    final f = DateTime.utc(1899, 12, 30).add(Duration(days: n.floor()));
    return DateTime.utc(f.year, f.month, f.day);
  }
  return n == n.roundToDouble() && v.contains(RegExp('[.eE]')) == false
      ? n.toInt()
      : n;
}

String? _limpio(String? t) {
  final s = t?.trim();
  return s == null || s.isEmpty ? null : s;
}

/// Índices de estilo (`cellXfs`) que muestran fechas.
Set<int> _estilosFecha(XmlDocument? estilos) {
  if (estilos == null) return const {};
  final propios = <int, String>{
    for (final f in estilos.findAllElements('numFmt'))
      ?int.tryParse(f.getAttribute('numFmtId') ?? ''):
          f.getAttribute('formatCode') ?? '',
  };
  bool esFecha(int id) {
    if ((id >= 14 && id <= 22) || (id >= 45 && id <= 47)) return true;
    if (id >= 27 && id <= 36) return true; // fechas de Asia
    final codigo = propios[id];
    if (codigo == null) return false;
    final sinTexto = codigo
        .replaceAll(RegExp(r'"[^"]*"'), '')
        .replaceAll(RegExp(r'\[[^\]]*\]'), '')
        .toLowerCase();
    return RegExp('[dy]').hasMatch(sinTexto) ||
        RegExp(r'(^|[^h:])m+([^:s]|$)').hasMatch(sinTexto) &&
            sinTexto.contains(RegExp('[dy]'));
  }

  final xfs = estilos.findAllElements('cellXfs').firstOrNull;
  if (xfs == null) return const {};
  final res = <int>{};
  var i = 0;
  for (final xf in xfs.findElements('xf')) {
    final id = int.tryParse(xf.getAttribute('numFmtId') ?? '');
    if (id != null && esFecha(id)) res.add(i);
    i++;
  }
  return res;
}
