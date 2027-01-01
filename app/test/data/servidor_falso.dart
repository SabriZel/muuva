import 'dart:typed_data';

import 'package:muuva/data/remoto/servidor_equipo.dart';
import 'package:muuva/data/sync/servidor_sync.dart';
import 'package:muuva/domain/domain.dart';

/// Un servidor en memoria con las reglas que importan para sincronizar:
/// `seq` de una sola secuencia, gana el `actualizado_en` más nuevo, lo que
/// solo se agrega ignora duplicados, y se puede cortar la señal.
class ServidorFalso implements ServidorSync, ServidorEquipo {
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
    // Como la llave foránea de eventos → animales.
    if (tabla == 'eventos') {
      final animales = tablas['animales'] ?? {};
      for (final f in filas) {
        final animal = f['animal_id'];
        if (animal != null && !animales.containsKey(animal)) {
          throw const RechazoDelServidor(codigo: '23503', detalle: 'falta');
        }
      }
    }
    // Como la llave única de animales (finca, marca, número).
    if (tabla == 'animales') {
      for (final f in filas) {
        final otro = t.values.any(
          (a) =>
              a['id'] != f['id'] &&
              f['numero'] != null &&
              a['finca_id'] == f['finca_id'] &&
              a['marca_id'] == f['marca_id'] &&
              a['numero'] == f['numero'],
        );
        if (otro) {
          throw const RechazoDelServidor(codigo: '23505', detalle: 'repetido');
        }
      }
    }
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

  /// Como si el dueño le hubiera quitado el acceso a quien pide: el servidor
  /// no da error, solo deja de mandar filas.
  bool sinAcceso = false;

  @override
  Future<bool> tengoAcceso(String fincaId) async {
    _senal();
    return !sinAcceso;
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

  @override
  Future<FilaServidor?> buscarAnimal({
    required String fincaId,
    required String marcaId,
    required String numero,
  }) async {
    _senal();
    for (final a in (tablas['animales'] ?? {}).values) {
      if (a['finca_id'] == fincaId &&
          a['marca_id'] == marcaId &&
          a['numero'] == numero) {
        return Map<String, dynamic>.of(a);
      }
    }
    return null;
  }

  /// Si no es null, el equipo responde como si quien pide no fuera dueño.
  bool equipoRechaza = false;

  @override
  Future<FilaServidor> invitar({
    required String id,
    required String fincaId,
    required String correo,
    required String rol,
  }) async {
    _senal();
    if (equipoRechaza) {
      throw const RechazoDelServidor(codigo: '42501', detalle: 'no');
    }
    agregar('invitaciones', {
      'id': id,
      'finca_id': fincaId,
      'correo': correo,
      'rol': rol,
      'creado_por': 'dueno',
      'creado_en': DateTime.now().toUtc().toIso8601String(),
    });
    return Map<String, dynamic>.of(tablas['invitaciones']![id]!);
  }

  @override
  Future<FilaServidor> retirarInvitacion(String id) async {
    _senal();
    final f = tablas['invitaciones']![id]!;
    _seq++;
    f
      ..['anulada_en'] = DateTime.now().toUtc().toIso8601String()
      ..['seq'] = _seq;
    return Map<String, dynamic>.of(f);
  }

  @override
  Future<FilaServidor> quitarAcceso({
    required String fincaId,
    required String usuarioId,
  }) async {
    _senal();
    if (equipoRechaza) {
      throw const RechazoDelServidor(codigo: '42501', detalle: 'no');
    }
    final f = tablas['usuarios_finca']!['$fincaId:$usuarioId']!;
    _seq++;
    f
      ..['activo'] = false
      ..['seq'] = _seq;
    return Map<String, dynamic>.of(f);
  }

  /// Las filas de [tabla] (sin `seq`).
  List<Map<String, Object?>> de(String tabla) =>
      (tablas[tabla] ?? {}).values.toList();
}
