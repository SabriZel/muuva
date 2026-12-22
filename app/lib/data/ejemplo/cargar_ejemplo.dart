import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../core/config.dart';
import '../local/base_local.dart';
import '../local/mapeo.dart';
import 'finca_ejemplo.dart';

/// En modo debug y sin servidor, la app arranca con la finca de ejemplo si
/// la base está vacía (entra como Ernesto, sin pasar por Entrar). Con
/// servidor no se carga: se entra de verdad. Para apagarla igual:
/// `--dart-define=SIN_EJEMPLO=true`.
bool get cargarEjemploAlIniciar =>
    kDebugMode &&
    !Config.tieneServidor &&
    !const bool.fromEnvironment('SIN_EJEMPLO');

/// Carga la finca de ejemplo si el celular no tiene ninguna finca. Entra como
/// Ernesto (dueño). No encola nada: es para probar sin servidor.
Future<bool> cargarFincaEjemploSiVacia(BaseLocal db) async {
  final hayFincas = await db.select(db.fincas).get();
  if (hayFincas.isNotEmpty) return false;
  await cargarFincaEjemplo(db);
  return true;
}

/// Guarda la finca de ejemplo completa en [db] en una transacción.
Future<void> cargarFincaEjemplo(BaseLocal db) async {
  final f = generarFincaEjemplo();
  final creada = DateTime.utc(2025, 1, 10, 12);
  final porCreador = Control(creadoPor: f.creador.id, creadoEn: creada);

  await db.transaction(() async {
    await db.batch((b) {
      b
        ..insertAll(db.perfiles, [
          for (final p in personas)
            PerfilesCompanion.insert(
              id: p.id,
              nombre: Value(p.nombre),
              correo: Value(p.correo),
            ),
        ])
        ..insert(db.fincas, filaDeFinca(f.finca, porCreador))
        ..insertAll(db.usuariosFinca, [
          for (final p in personas)
            UsuariosFincaCompanion.insert(
              fincaId: f.finca.id,
              usuarioId: p.id,
              rol: p.rol,
              puedeSanidad: Value(p.rol != 'peon'),
              creadoEn: creada,
            ),
        ])
        ..insertAll(db.marcas, [
          for (final m in f.marcas)
            filaDeMarca(
              m,
              porCreador,
            ).copyWith(duenoUsuarioId: Value(f.duenoDe(m).id)),
        ])
        ..insertAll(db.lotes, [
          for (final l in f.lotes) filaDeLote(l, porCreador),
        ])
        ..insertAll(db.animales, [
          for (final a in f.animales)
            filaDeAnimal(
              a,
              Control(
                creadoPor: f.creadoPorAnimal[a.id]!,
                creadoEn: DateTime.utc(
                  a.fechaRegistro.year,
                  a.fechaRegistro.month,
                  a.fechaRegistro.day,
                  12,
                ),
              ),
            ),
        ])
        ..insertAll(db.eventos, [for (final e in f.eventos) filaDeEvento(e)])
        ..insertAll(db.eventosPlata, [
          for (final p in f.plata) filaDePlata(p, porCreador),
        ])
        ..insertAll(db.cambios, [
          for (final c in f.cambios)
            CambiosCompanion.insert(
              id: c.id,
              fincaId: f.finca.id,
              tabla: 'animales',
              filaId: c.filaId,
              campo: c.campo,
              antes: Value('"${c.antes}"'),
              despues: Value('"${c.despues}"'),
              creadoPor: c.creadoPor,
              creadoEn: c.creadoEn,
            ),
        ]);
    });
    await db.cambiarYo(
      YoCompanion(
        usuarioId: Value(f.creador.id),
        fincaActivaId: Value(f.finca.id),
      ),
    );
  });
}
