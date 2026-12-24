import 'dart:typed_data';

import 'package:muuva/data/sync/servidor_sync.dart';
import 'package:muuva/domain/domain.dart';

/// Un servidor en memoria con las reglas que importan para sincronizar:
/// `seq` de una sola secuencia, gana el `actualizado_en` más nuevo, lo que
/// solo se agrega ignora duplicados, y se puede cortar la señal.
class ServidorFalso implements ServidorSync {
  final tablas = <String, Map<String, Map<String, Object?>>>{};
  final fotos = <String, Uint8List>{};
  var _seq = 0;

  /// Sin señal: todo pedido falla antes de llegar.
  bool sinSenal = false;

  /// La próxima subida llega al servidor pero la respuesta se pierde.
  bool cortarDespuesDeSubir = false;

  /// Ids que el servidor rechaza, con su código de Postgres.
  final rechazos = <String, String>{};

  /// Si no es null, solo baja `eventos_plata` cuando es `true` (el rol).
  bool veLaPlata = true;

  /// Cuántas veces se pidió subir.
  var pedidosDeSubida = 0;

  void _senal() {
    if (sinSenal) throw const ErrorDeRed('sin señal');
  }

  /// Carga una fila como si la hubiera subido otro celular.
  void agregar(String tabla, Map<String, Object?> fila) {
    _seq++;
    (tablas[tabla] ??= {})[fila[columnaId(tabla)]! as String] = {
      ...fila,
      'seq': _seq,
    };
  }

  @override
  Future<void> subir(String tabla, List<Map<String, Object?>> filas) async {
    _senal();
    pedidosDeSubida++;
    for (final f in filas) {
      final codigo = rechazos[f[columnaId(tabla)]];
      if (codigo != null) {
        throw RechazoDelServidor(codigo: codigo, detalle: 'no');
      }
    }
    final t = tablas[tabla] ??= {};
    for (final f in filas) {
      final id = f[columnaId(tabla)]! as String;
      final antes = t[id];
      if (antes != null) {
        if (tablasSoloAgregar.contains(tabla)) continue;
        final viejo = DateTime.parse(antes['actualizado_en']! as String);
        final nuevo = DateTime.parse(f['actualizado_en']! as String);
        if (nuevo.isBefore(viejo)) continue;
      }
      _seq++;
      t[id] = {...f, 'seq': _seq};
    }
    if (cortarDespuesDeSubir) {
      cortarDespuesDeSubir = false;
      throw const ErrorDeRed('se cortó la respuesta');
    }
  }

  @override
  Future<List<FilaServidor>> bajar(
    String tabla, {
    required String fincaId,
    required int desde,
    int limite = tamanoPagina,
  }) async {
    _senal();
    if (tabla == 'eventos_plata' && !veLaPlata) return [];
    final filas = [
      for (final f in (tablas[tabla] ?? {}).values)
        if ((tabla == 'fincas' ? f['id'] : f['finca_id']) == fincaId &&
            (f['seq']! as int) > desde)
          Map<String, dynamic>.of(f),
    ]..sort((a, b) => (a['seq'] as int).compareTo(b['seq'] as int));
    return filas.take(limite).toList();
  }

  @override
  Future<List<FilaServidor>> bajarPerfiles() async {
    _senal();
    return [
      for (final f in (tablas['perfiles'] ?? {}).values)
        Map<String, dynamic>.of(f),
    ];
  }

  @override
  Future<int> contar(String tabla, {required String fincaId}) async {
    _senal();
    return (tablas[tabla] ?? {}).values
        .where((f) => f['finca_id'] == fincaId)
        .length;
  }

  @override
  Future<void> subirFoto(String ruta, Uint8List bytes) async {
    _senal();
    if (rechazos.containsKey(ruta)) {
      throw const RechazoDelServidor(codigo: '42501', detalle: 'no');
    }
    fotos[ruta] = bytes;
  }

  @override
  Future<Uint8List> bajarFoto(String ruta) async {
    _senal();
    final f = fotos[ruta];
    if (f == null) throw const ErrorDeRed('no está');
    return f;
  }

  /// Las filas de [tabla] (sin `seq`).
  List<Map<String, Object?>> de(String tabla) =>
      (tablas[tabla] ?? {}).values.toList();
}
