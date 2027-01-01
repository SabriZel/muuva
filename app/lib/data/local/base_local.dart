import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'tablas.dart';

export 'tablas.dart';

part 'base_local.g.dart';

/// La base del celular. Todo se guarda acá primero; el sincronizador (parte
/// 12) sube `cola_por_subir` y baja lo nuevo del servidor.
@DriftDatabase(
  tables: [
    Perfiles,
    Fincas,
    UsuariosFinca,
    Invitaciones,
    Marcas,
    Lotes,
    Animales,
    Eventos,
    EventosPlata,
    Cambios,
    ColaPorSubir,
    FotosPorSubir,
    FotosLocales,
    FotosAnimal,
    SyncEstado,
    Yo,
  ],
)
class BaseLocal extends _$BaseLocal {
  /// Con un ejecutor propio (las pruebas usan una base en memoria).
  BaseLocal(super.e);

  /// La base de la app: un archivo en el celular y la computadora; en la web,
  /// SQLite WASM (`web/sqlite3.wasm` y `web/drift_worker.js`) con OPFS o
  /// IndexedDB, lo que el navegador permita.
  factory BaseLocal.abrir() => BaseLocal(
    driftDatabase(
      name: 'muuva',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, desde, hasta) async {
      // 2: las fotos se guardan dentro de la base (Parte 8).
      if (desde < 2) await m.createTable(fotosLocales);
      // 3: varias fotos por animal, "fierro puesto" y dueños sin fierro
      // (Parte 9).
      if (desde < 3) {
        await m.createTable(fotosAnimal);
        await m.createIndex(fotosAnimalAnimal);
        await m.addColumn(animales, animales.fierroPuesto);
        await m.addColumn(marcas, marcas.conFierro);
      }
      // 4: lotes con "para qué", nombres de categorías de la finca,
      // invitaciones retiradas y de quién son los datos (Parte 13).
      if (desde < 4) {
        await m.addColumn(lotes, lotes.paraQue);
        await m.addColumn(fincas, fincas.nombresCategorias);
        await m.addColumn(invitaciones, invitaciones.anuladaEn);
        await m.addColumn(yo, yo.datosDe);
      }
    },
  );

  /// La fila de `yo`; la crea (con un id de dispositivo nuevo) si no existe.
  Future<YoGuardado> leerYo() async {
    final fila = await (select(
      yo,
    )..where((y) => y.id.equals(1))).getSingleOrNull();
    if (fila != null) return fila;
    await into(yo).insert(
      YoCompanion.insert(dispositivoId: const Uuid().v4()),
      mode: InsertMode.insertOrIgnore,
    );
    return (select(yo)..where((y) => y.id.equals(1))).getSingle();
  }

  /// Borra todo lo guardado (fincas, animales, cola, fotos…) menos este
  /// celular y sus preferencias. Se usa cuando entra otra persona.
  Future<void> borrarDatos() => transaction(() async {
    for (final t in allTables) {
      if (t == yo) continue;
      await delete(t).go();
    }
    await (update(yo)..where((y) => y.id.equals(1))).write(
      const YoCompanion(
        usuarioId: Value(null),
        fincaActivaId: Value(null),
        datosDe: Value(null),
      ),
    );
  });

  /// Borra lo de una sola finca (datos, fotos y lo que estaba por subir) y
  /// deja [activa] como la finca de este celular.
  Future<void> borrarFinca(
    String fincaId, {
    required String activa,
  }) => transaction(() async {
    await cambiarYo(YoCompanion(fincaActivaId: Value(activa)));
    for (final t in allTables) {
      if (!t.columnsByName.containsKey('finca_id')) continue;
      await customUpdate(
        'DELETE FROM ${t.actualTableName} WHERE finca_id = ?',
        variables: [Variable.withString(fincaId)],
        updates: {t},
        updateKind: UpdateKind.delete,
      );
    }
    for (final c in await select(colaPorSubir).get()) {
      final fila = jsonDecode(c.payload) as Map;
      if (c.filaId == fincaId || fila['finca_id'] == fincaId) {
        await (delete(colaPorSubir)..where((x) => x.id.equals(c.id))).go();
      }
    }
    await (delete(
      fotosPorSubir,
    )..where((f) => f.rutaServidor.like('$fincaId/%'))).go();
    await (delete(fotosLocales)..where((f) => f.ruta.like('$fincaId/%'))).go();
    await (delete(syncEstado)..where((s) => s.tabla.like('$fincaId:%'))).go();
    await (delete(fincas)..where((f) => f.id.equals(fincaId))).go();
  });

  /// Cambia la fila de `yo`.
  Future<void> cambiarYo(YoCompanion cambios) async {
    await leerYo();
    await (update(yo)..where((y) => y.id.equals(1))).write(cambios);
  }

  /// Agrega una entrada a la cola por subir. Llamar dentro de la misma
  /// transacción que guarda la fila.
  Future<void> encolar({
    required String tabla,
    required String filaId,
    required String operacion,
    required Map<String, Object?> payload,
    required DateTime ahora,
  }) => into(colaPorSubir).insert(
    ColaPorSubirCompanion.insert(
      tabla: tabla,
      filaId: filaId,
      operacion: operacion,
      payload: jsonEncode(payload),
      creadoEn: ahora,
    ),
  );
}
