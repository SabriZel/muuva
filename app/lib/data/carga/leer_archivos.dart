/// Lee lo que se elige en "Cargar desde Excel": una planilla (`.xlsx` o
/// `.csv`) o la copia de Toborochi (`.zip` con `datos.json` y `fotos/`).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../domain/carga/planilla.dart';
import '../exportar/excel_animales.dart';
import 'leer_xlsx.dart';

/// El archivo no se pudo leer; [mensaje] es para mostrarlo tal cual.
class ArchivoIlegible implements Exception {
  const ArchivoIlegible(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Las hojas de una planilla (nombre → filas). Un `.csv` tiene una sola.
Map<String, Hoja> leerPlanilla(Uint8List bytes, String nombreArchivo) {
  final nombre = nombreArchivo.toLowerCase();
  if (nombre.endsWith('.csv') || nombre.endsWith('.txt')) {
    return {'Hoja 1': leerCsv(_texto(bytes))};
  }
  if (!nombre.endsWith('.xlsx')) {
    throw const ArchivoIlegible(
      'Elige un archivo de Excel (.xlsx) o .csv. Si es un .xls viejo, '
      'ábrelo en Excel y guárdalo como .xlsx.',
    );
  }
  final Map<String, Hoja> leidas;
  try {
    leidas = leerXlsx(bytes);
  } on Object {
    throw const ArchivoIlegible(
      'No se pudo abrir el archivo. ¿Está dañado o tiene contraseña?',
    );
  }
  final hojas = {
    for (final MapEntry(:key, :value) in leidas.entries)
      if (value.isNotEmpty) key: value,
  };
  if (hojas.isEmpty) {
    throw const ArchivoIlegible('El archivo no tiene ninguna hoja con datos.');
  }
  return hojas;
}

String _texto(Uint8List bytes) {
  try {
    return utf8.decode(bytes).replaceFirst('\uFEFF', '');
  } on FormatException {
    return latin1.decode(bytes); // CSV guardado por Excel en Windows
  }
}

/// Lee un CSV con `;`, `,` o tabulador (el que más aparece en la primera
/// línea), con comillas dobles.
Hoja leerCsv(String texto) {
  final primera = texto.split('\n').first;
  final separador = [';', ',', '\t'].reduce(
    (a, b) =>
        b.allMatches(primera).length > a.allMatches(primera).length ? b : a,
  );
  final filas = <List<Object?>>[];
  var fila = <Object?>[];
  final celda = StringBuffer();
  var comillas = false;
  void cerrarCelda() {
    final v = celda.toString().trim();
    fila.add(v.isEmpty ? null : v);
    celda.clear();
  }

  for (var i = 0; i < texto.length; i++) {
    final c = texto[i];
    if (comillas) {
      if (c == '"') {
        if (i + 1 < texto.length && texto[i + 1] == '"') {
          celda.write('"');
          i++;
        } else {
          comillas = false;
        }
      } else {
        celda.write(c);
      }
    } else if (c == '"') {
      comillas = true;
    } else if (c == separador) {
      cerrarCelda();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < texto.length && texto[i + 1] == '\n') i++;
      cerrarCelda();
      filas.add(fila);
      fila = [];
    } else {
      celda.write(c);
    }
  }
  if (celda.isNotEmpty || fila.isNotEmpty) {
    cerrarCelda();
    filas.add(fila);
  }
  return [
    for (final f in filas)
      if (f.any((c) => c != null)) f,
  ];
}

/// La copia de Toborochi abierta: su `datos.json` y sus fotos.
class CopiaToborochi {
  const CopiaToborochi(this.datos, this._archivos);

  final Map<String, Object?> datos;
  final Map<String, ArchiveFile> _archivos;

  /// Los bytes de [ruta] ('fotos/abc.jpg'), o `null` si no está.
  Uint8List? archivo(String ruta) {
    final a = _archivos[ruta.toLowerCase()];
    if (a == null) return null;
    final contenido = a.content;
    return contenido is Uint8List
        ? contenido
        : Uint8List.fromList(contenido as List<int>);
  }
}

/// Abre el `.zip` de Toborochi.
CopiaToborochi leerCopiaToborochi(Uint8List bytes) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } on Object {
    throw const ArchivoIlegible('No se pudo abrir el .zip. ¿Está completo?');
  }
  final archivos = <String, ArchiveFile>{};
  ArchiveFile? datos;
  for (final f in zip.files) {
    if (!f.isFile) continue;
    // Dentro puede venir en una carpeta: se quita lo que hay antes de
    // `datos.json` o `fotos/`.
    final ruta = f.name.replaceAll(r'\', '/').toLowerCase();
    if (ruta.endsWith('datos.json')) datos = f;
    final i = ruta.indexOf('fotos/');
    if (i >= 0) archivos[ruta.substring(i)] = f;
  }
  if (datos == null) {
    throw const ArchivoIlegible(
      'El .zip no tiene datos.json: no parece una copia de Toborochi.',
    );
  }
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(datos.content as List<int>));
  } on FormatException {
    throw const ArchivoIlegible('El datos.json de la copia está dañado.');
  }
  if (json is! Map || json['app'] != 'Toborochi') {
    throw const ArchivoIlegible('Este .zip no es una copia de Toborochi.');
  }
  return CopiaToborochi(json.cast<String, Object?>(), archivos);
}

/// La plantilla para ordenar una planilla antes de cargarla: los títulos que
/// Muuva reconoce y dos filas de ejemplo.
Uint8List plantillaExcel() => excelDe([
  for (final fila in plantillaFilas) [for (final c in fila) c ?? ''],
]);

/// Títulos y ejemplos de la plantilla (inventados).
const plantillaFilas = <List<Object?>>[
  [
    'Identificación de fierro',
    'Sigla de la identificación',
    'Categoría',
    'Sexo',
    'Arete',
    'Nombre',
    'Fecha de nacimiento',
    'Edad',
    'Raza',
    'Madre',
    'Lote',
    'Seña',
    'Fierro puesto',
    'Peso',
    'Estado reproductivo',
  ],
  [
    '157',
    'EZ',
    'Vaca',
    'H',
    '',
    'Pinta',
    '',
    '5 años',
    'Nelore',
    '',
    'Lote 1',
    'Sí',
    'Sí',
    420,
    'Preñada',
  ],
  [
    '',
    'EZ',
    'Ternero',
    'M',
    '35',
    '',
    '15/10/2026',
    '',
    'Nelore',
    'EZ 157',
    'Lote 1',
    'No',
    'No',
    95,
    '',
  ],
];
