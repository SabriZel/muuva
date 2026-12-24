import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../domain/domain.dart';
import '../local/base_local.dart';
import '../remoto/desde_servidor.dart';
import 'servidor_sync.dart';

/// Cuántas entradas esperan en la cola y cuántas el servidor no aceptó.
typedef CuentaCola = ({int porSubir, int conError});

/// Qué se está bajando la primera vez: "Trayendo tus animales… 120 de 225".
typedef AvanceCarga = ({int animales, int total, bool historia});

/// Sube la cola por subir y baja lo nuevo de la finca (`06-sin-senal.md`).
/// No decide cuándo correr: eso lo hace [SincronizacionNotifier].
class Sincronizador {
  Sincronizador(this.db, this.servidor);

  final BaseLocal db;
  final ServidorSync servidor;

  /// Las tablas que bajan, en orden (las llaves foráneas primero).
  static const tablasQueBajan = [
    'fincas',
    'usuarios_finca',
    'invitaciones',
    'marcas',
    'lotes',
    'animales',
    'fotos_animal',
    'eventos',
    'eventos_plata',
    'cambios',
  ];

  // ------------------------------------------------------------------ cola

  /// Si las fotos esperan al wifi para subir (Ajustes).
  Stream<bool> verSoloWifiFotos() async* {
    await db.leerYo();
    yield* (db.select(
      db.yo,
    )..where((y) => y.id.equals(1))).watchSingle().map((y) => y.soloWifiFotos);
  }

  Future<void> cambiarSoloWifiFotos(bool valor) =>
      db.cambiarYo(YoCompanion(soloWifiFotos: Value(valor)));

  /// La cola, para el estado de guardado.
  Stream<CuentaCola> verCola() {
    final porSubir = db.colaPorSubir.id.count(
      filter: db.colaPorSubir.ultimoError.isNull(),
    );
    final conError = db.colaPorSubir.id.count(
      filter: db.colaPorSubir.ultimoError.isNotNull(),
    );
    return (db.selectOnly(
      db.colaPorSubir,
    )..addColumns([porSubir, conError])).watchSingle().map(
      (f) => (porSubir: f.read(porSubir) ?? 0, conError: f.read(conError) ?? 0),
    );
  }

  /// Las entradas que el servidor no aceptó, para mostrarlas.
  Stream<List<EntradaCola>> verRechazadas() =>
      (db.select(db.colaPorSubir)
            ..where((c) => c.ultimoError.isNotNull())
            ..orderBy([(c) => OrderingTerm(expression: c.id)]))
          .watch();

  // ----------------------------------------------------------------- subir

  /// Sube la cola en tandas de [tamanoTanda], en orden. Devuelve cuántas
  /// entradas subieron. Si falla la red, corta con [ErrorDeRed] (lo que ya
  /// subió queda fuera de la cola). Con [reintentarErrores] vuelve a probar
  /// las que el servidor no había aceptado.
  Future<int> subir({bool reintentarErrores = false}) async {
    if (reintentarErrores) {
      await (db.update(db.colaPorSubir)
            ..where((c) => c.ultimoError.isNotNull()))
          .write(const ColaPorSubirCompanion(ultimoError: Value(null)));
    }
    var subidas = 0;
    while (true) {
      final tanda =
          await (db.select(db.colaPorSubir)
                ..where((c) => c.ultimoError.isNull())
                ..orderBy([(c) => OrderingTerm(expression: c.id)])
                ..limit(tamanoTanda))
              .get();
      if (tanda.isEmpty) return subidas;
      final grupos = armarGrupos([
        for (final e in tanda)
          EntradaParaSubir(
            id: e.id,
            tabla: e.tabla,
            filaId: e.filaId,
            payload: (jsonDecode(e.payload) as Map).cast<String, Object?>(),
          ),
      ]);
      for (final g in grupos) {
        subidas += await _subirGrupo(g);
      }
    }
  }

  Future<int> _subirGrupo(GrupoParaSubir g) async {
    try {
      await servidor.subir(g.tabla, g.filas);
      final ids = g.entradas.expand((e) => e).toList();
      await _sacarDeLaCola(ids);
      return ids.length;
    } on RechazoDelServidor catch (r) {
      if (g.filas.length == 1) {
        await _marcar(
          g.entradas.single,
          mensajeDeRechazo(r.codigo, g.tabla),
          r,
        );
        return 0;
      }
    }
    // Alguna fila no sirve: se prueban de a una para no frenar al resto.
    var subidas = 0;
    for (var i = 0; i < g.filas.length; i++) {
      final entradas = g.entradas[i];
      try {
        await servidor.subir(g.tabla, [g.filas[i]]);
        await _sacarDeLaCola(entradas);
        subidas += entradas.length;
      } on RechazoDelServidor catch (r) {
        await _marcar(entradas, mensajeDeRechazo(r.codigo, g.tabla), r);
      }
    }
    return subidas;
  }

  Future<void> _sacarDeLaCola(List<int> ids) =>
      (db.delete(db.colaPorSubir)..where((c) => c.id.isIn(ids))).go();

  Future<void> _marcar(
    List<int> ids,
    String mensaje,
    RechazoDelServidor r,
  ) async {
    debugPrint('No se pudo subir ($ids): $r');
    await db.customUpdate(
      'UPDATE cola_por_subir SET ultimo_error = ?, intentos = intentos + 1 '
      'WHERE id IN (${List.filled(ids.length, '?').join(', ')})',
      variables: [
        Variable.withString(mensaje),
        for (final id in ids) Variable.withInt(id),
      ],
      updates: {db.colaPorSubir},
    );
  }

  // ----------------------------------------------------------------- bajar

  String _clave(String fincaId, String tabla) => '$fincaId:$tabla';

  /// Si esta finca todavía no bajó nunca en este celular.
  Future<bool> esPrimeraVez(String fincaId) async {
    final fila =
        await (db.select(db.syncEstado)
              ..where((s) => s.tabla.like('$fincaId:%'))
              ..limit(1))
            .getSingleOrNull();
    return fila == null;
  }

  /// Baja lo nuevo de [fincaId], tabla por tabla, de a [tamanoPagina] filas,
  /// desde un poco antes del último `seq` visto. [avance] cuenta los
  /// animales la primera vez.
  Future<void> bajar(
    String fincaId, {
    void Function(AvanceCarga avance)? avance,
  }) async {
    final total = avance == null
        ? 0
        : await servidor.contar('animales', fincaId: fincaId);
    var animales = 0;
    for (final tabla in tablasQueBajan) {
      final clave = _clave(fincaId, tabla);
      final estado = await (db.select(
        db.syncEstado,
      )..where((s) => s.tabla.equals(clave))).getSingleOrNull();
      var ultimo = estado?.ultimoSeq ?? 0;
      var desde = desdeSeq(ultimo);
      while (true) {
        final filas = await servidor.bajar(
          tabla,
          fincaId: fincaId,
          desde: desde,
        );
        if (filas.isNotEmpty) {
          final mayor = filas
              .map((f) => (f['seq'] as num).toInt())
              .reduce((a, b) => a > b ? a : b);
          if (mayor > ultimo) ultimo = mayor;
          await db.transaction(() async {
            await _guardar(tabla, filas);
            await db
                .into(db.syncEstado)
                .insertOnConflictUpdate(
                  SyncEstadoCompanion.insert(
                    tabla: clave,
                    ultimoSeq: Value(ultimo),
                  ),
                );
          });
          desde = (filas.last['seq'] as num).toInt();
        } else if (estado == null) {
          // Tabla vacía: igual queda registrado que ya se bajó.
          await db
              .into(db.syncEstado)
              .insertOnConflictUpdate(SyncEstadoCompanion.insert(tabla: clave));
        }
        if (tabla == 'animales') animales += filas.length;
        if (tabla == 'animales' || tabla == 'eventos') {
          avance?.call((
            animales: animales,
            total: total,
            historia: tabla == 'eventos',
          ));
        }
        if (filas.length < tamanoPagina) break;
      }
    }
    await _guardarPerfiles(await servidor.bajarPerfiles());
  }

  Future<void> _guardarPerfiles(List<FilaServidor> filas) => db.batch(
    (b) =>
        b.insertAllOnConflictUpdate(db.perfiles, filas.map(perfilDelServidor)),
  );

  Future<void> _guardar(String tabla, List<FilaServidor> filas) async {
    switch (tabla) {
      case 'fincas':
        await _guardarEditables(
          filas.map(fincaDelServidor),
          db.fincas,
          (f) => f.id,
          (f) => f.actualizadoEn,
        );
      case 'marcas':
        await _guardarEditables(
          filas.map(marcaDelServidor),
          db.marcas,
          (f) => f.id,
          (f) => f.actualizadoEn,
        );
      case 'lotes':
        await _guardarEditables(
          filas.map(loteDelServidor),
          db.lotes,
          (f) => f.id,
          (f) => f.actualizadoEn,
        );
      case 'animales':
        await _guardarEditables(
          filas.map(animalDelServidor),
          db.animales,
          (f) => f.id,
          (f) => f.actualizadoEn,
        );
      case 'usuarios_finca':
        await db.batch(
          (b) => b.insertAllOnConflictUpdate(
            db.usuariosFinca,
            filas.map(usuarioFincaDelServidor),
          ),
        );
      case 'invitaciones':
        await db.batch(
          (b) => b.insertAllOnConflictUpdate(
            db.invitaciones,
            filas.map(invitacionDelServidor),
          ),
        );
      case 'fotos_animal':
        await db.batch(
          (b) => b.insertAllOnConflictUpdate(
            db.fotosAnimal,
            filas.map(fotoAnimalDelServidor),
          ),
        );
      case 'eventos':
        await db.batch(
          (b) => b.insertAllOnConflictUpdate(
            db.eventos,
            filas.map(eventoDelServidor),
          ),
        );
      case 'eventos_plata':
        await db.batch(
          (b) => b.insertAllOnConflictUpdate(
            db.eventosPlata,
            filas.map(plataDelServidor),
          ),
        );
      case 'cambios':
        await db.batch(
          (b) => b.insertAllOnConflictUpdate(
            db.cambios,
            filas.map(cambioDelServidor),
          ),
        );
    }
  }

  /// Guarda las cosas editables que bajaron, salvo las que en el celular
  /// tienen un cambio más nuevo (todavía por subir). Una que choca con otra
  /// del celular (la misma identificación cargada sin señal en dos
  /// teléfonos) se deja: la del celular sale como "no se pudo subir".
  Future<void> _guardarEditables<T extends Table, D extends DataClass>(
    Iterable<D> filas,
    TableInfo<T, D> tabla,
    String Function(D) idDe,
    DateTime Function(D) actualizadoDe,
  ) async {
    final lista = filas.toList();
    final locales = await _actualizadoEnLocal(tabla.actualTableName, [
      for (final f in lista) idDe(f),
    ]);
    for (final f in lista) {
      final gana = ganaElServidor(
        local: locales[idDe(f)],
        servidor: actualizadoDe(f),
      );
      if (!gana) continue;
      try {
        await db.into(tabla).insertOnConflictUpdate(f as Insertable<D>);
      } on Object catch (e) {
        debugPrint('No se guardó ${tabla.actualTableName} ${idDe(f)}: $e');
      }
    }
  }

  /// `actualizado_en` de las filas de [tabla] que ya están en el celular.
  Future<Map<String, DateTime>> _actualizadoEnLocal(
    String tabla,
    List<String> ids,
  ) async {
    if (ids.isEmpty) return const {};
    final filas = await db
        .customSelect(
          'SELECT id, actualizado_en FROM $tabla '
          'WHERE id IN (${List.filled(ids.length, '?').join(', ')})',
          variables: [for (final id in ids) Variable.withString(id)],
        )
        .get();
    return {
      for (final f in filas)
        f.read<String>('id'): f.read<DateTime>('actualizado_en'),
    };
  }

  // ----------------------------------------------------------------- fotos

  /// Sube las fotos que esperan. Devuelve cuántas subieron.
  Future<int> subirFotos() async {
    final pendientes =
        await (db.select(db.fotosPorSubir)
              ..where((f) => f.ultimoError.isNull())
              ..orderBy([(f) => OrderingTerm(expression: f.id)]))
            .get();
    var subidas = 0;
    for (final p in pendientes) {
      final local = await (db.select(
        db.fotosLocales,
      )..where((f) => f.ruta.equals(p.rutaLocal))).getSingleOrNull();
      if (local != null) {
        try {
          await servidor.subirFoto(p.rutaServidor, local.bytes);
        } on RechazoDelServidor catch (r) {
          await (db.update(
            db.fotosPorSubir,
          )..where((f) => f.id.equals(p.id))).write(
            FotosPorSubirCompanion(
              ultimoError: Value(mensajeDeRechazo(r.codigo, 'fotos_animal')),
              intentos: Value(p.intentos + 1),
            ),
          );
          continue;
        }
        subidas++;
      }
      await (db.delete(db.fotosPorSubir)..where((f) => f.id.equals(p.id))).go();
    }
    return subidas;
  }

  /// Las fotos que esperan subir.
  Stream<int> verFotosPorSubir() {
    final n = db.fotosPorSubir.id.count(
      filter: db.fotosPorSubir.ultimoError.isNull(),
    );
    return (db.selectOnly(
      db.fotosPorSubir,
    )..addColumns([n])).watchSingle().map((f) => f.read(n) ?? 0);
  }

  /// La foto de [ruta]: la del celular o, si no está, la baja y la guarda.
  /// `null` si no está y no se pudo bajar.
  Future<Uint8List?> foto(String ruta) async {
    final local = await (db.select(
      db.fotosLocales,
    )..where((f) => f.ruta.equals(ruta))).getSingleOrNull();
    if (local != null) return local.bytes;
    try {
      final bytes = await servidor.bajarFoto(ruta);
      await db
          .into(db.fotosLocales)
          .insertOnConflictUpdate(
            FotosLocalesCompanion.insert(
              ruta: ruta,
              bytes: bytes,
              miniatura: bytes,
              creadoEn: DateTime.now().toUtc(),
            ),
          );
      return bytes;
    } on ErrorDeRed {
      return null;
    }
  }
}
