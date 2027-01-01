import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../domain/domain.dart';
import '../local/base_local.dart';
import '../remoto/autenticacion.dart';
import '../remoto/desde_servidor.dart';
import '../remoto/servidor_fincas.dart';
import 'fincas_repositorio.dart';

/// Dónde está la persona en este celular.
enum EstadoEntrada {
  /// No entró: va a Entrar.
  afuera,

  /// Entró pero no tiene finca: va a la Bienvenida.
  sinFinca,

  /// Tiene finca: usa la app.
  adentro,
}

/// Entrar, la primera finca y salir. La sesión queda guardada en `yo`, así
/// que al abrir la app sin señal la persona sigue adentro.
class EntradaRepositorio {
  EntradaRepositorio(
    this.db, {
    required this.autenticacion,
    required this.fincas,
    this.servidor,
  });

  final BaseLocal db;
  final Autenticacion autenticacion;
  final FincasRepositorio fincas;

  /// `null` sin servidor (solo se trabaja en el celular).
  final ServidorFincas? servidor;

  Future<void>? _entrando;
  String? _entrandoId;

  /// El estado según la fila `yo`. Cambia solo al entrar, al crear la
  /// finca o al salir.
  Stream<EstadoEntrada> verEstado() => (db.select(
    db.yo,
  )..where((y) => y.id.equals(1))).watchSingleOrNull().map(estadoDe).distinct();

  /// El estado de una fila `yo` (o de ninguna).
  static EstadoEntrada estadoDe(YoGuardado? yo) {
    if (yo?.usuarioId == null) return EstadoEntrada.afuera;
    if (yo?.fincaActivaId == null) return EstadoEntrada.sinFinca;
    return EstadoEntrada.adentro;
  }

  /// Escucha la sesión: cuando aparece una nueva (por ejemplo al volver de
  /// Google) la registra con [alEntrar]. Hay que escuchar el `Stream`.
  Stream<void> vigilarSesion() => autenticacion.cambios().asyncMap((u) async {
    if (u == null) return;
    final yo = await db.leerYo();
    if (yo.usuarioId != u.id) await alEntrar(u);
  });

  /// Deja a [usuario] adentro de este celular: guarda su perfil, acepta sus
  /// invitaciones y baja sus fincas. Si tiene alguna (invitado o celular
  /// nuevo), entra directo a ella y no ve la Bienvenida.
  Future<void> alEntrar(UsuarioEntrado usuario) {
    if (_entrando != null && _entrandoId == usuario.id) return _entrando!;
    _entrandoId = usuario.id;
    return _entrando = _alEntrar(usuario).whenComplete(() {
      _entrando = null;
      _entrandoId = null;
    });
  }

  Future<void> _alEntrar(UsuarioEntrado usuario) async {
    var yo = await db.leerYo();
    // Lo guardado en el celular es de otra persona: se borra antes de
    // bajar lo de quien entró (nadie ve los datos de otro).
    final deQuien = yo.usuarioId ?? yo.datosDe;
    if (deQuien != null && deQuien != usuario.id) {
      await db.borrarDatos();
      yo = await db.leerYo();
    }
    final mismaPersona = yo.usuarioId == usuario.id;

    // Primero el servidor: así la persona pasa de Entrar directo a su
    // finca, sin ver la Bienvenida un instante.
    var invitadas = const <String>[];
    FincasDelServidor? bajadas;
    final servidor = this.servidor;
    if (servidor != null) {
      try {
        invitadas = await servidor.aceptarInvitaciones();
        bajadas = await servidor.bajarMisFincas();
      } on Object catch (e) {
        // Sin señal justo después de entrar: sigue con lo que hay en el
        // celular. La sincronización baja el resto después.
        debugPrint('No se pudieron bajar las fincas al entrar: $e');
      }
    }

    await db.transaction(() async {
      await db
          .into(db.perfiles)
          .insertOnConflictUpdate(
            PerfilesCompanion.insert(
              id: usuario.id,
              nombre: Value(
                nombreParaMostrar(
                  correo: usuario.correo,
                  nombre: usuario.nombre,
                ),
              ),
              correo: Value(limpiarCorreo(usuario.correo)),
            ),
          );
      if (bajadas != null) await _guardar(bajadas);

      String? activa = mismaPersona ? yo.fincaActivaId : null;
      if (activa == null) {
        final mias = await (db.select(
          db.usuariosFinca,
        )..where((u) => u.usuarioId.equals(usuario.id) & u.activo)).get();
        final ids = mias.map((m) => m.fincaId).toList();
        activa = invitadas.where(ids.contains).firstOrNull ?? ids.firstOrNull;
      }
      await db.cambiarYo(
        YoCompanion(
          usuarioId: Value(usuario.id),
          fincaActivaId: Value(activa),
          datosDe: Value(usuario.id),
        ),
      );
    });
  }

  Future<void> _guardar(FincasDelServidor d) => db.batch((b) {
    b
      ..insertAllOnConflictUpdate(db.fincas, d.fincas.map(fincaDelServidor))
      ..insertAllOnConflictUpdate(
        db.usuariosFinca,
        d.usuariosFinca.map(usuarioFincaDelServidor),
      )
      ..insertAllOnConflictUpdate(db.marcas, d.marcas.map(marcaDelServidor))
      ..insertAllOnConflictUpdate(db.lotes, d.lotes.map(loteDelServidor));
  });

  /// La Bienvenida: crea la finca con una marca a nombre de quien entró
  /// (sigla con sus iniciales) y el "Lote 1". Funciona sin señal: queda en
  /// la cola por subir.
  Future<Finca> empezar({
    required String nombreFinca,
    TamanoFinca? tamano,
  }) async {
    final yo = await db.leerYo();
    final usuarioId = yo.usuarioId;
    if (usuarioId == null) throw StateError('Nadie entró en este celular.');
    final perfil = await (db.select(
      db.perfiles,
    )..where((p) => p.id.equals(usuarioId))).getSingleOrNull();
    final nombre = nombreParaMostrar(
      correo: perfil?.correo ?? '',
      nombre: perfil?.nombre,
    );
    return fincas.crearFinca(
      nombre: nombreFinca,
      siglaMarca: siglaInicial(nombre),
      duenoMarca: nombre.isEmpty ? 'Yo' : nombre,
      tamano: tamano,
    );
  }

  /// El dueño le quitó el acceso a [fincaId]: lo de esa finca se borra de
  /// este celular, también lo que no subió (el servidor ya no lo acepta). Si
  /// la persona tiene otra finca, pasa a esa; si no, se cierra la sesión.
  Future<void> perdioElAcceso(String fincaId) async {
    final yo = await db.leerYo();
    final usuarioId = yo.usuarioId;
    final otra = usuarioId == null
        ? null
        : await (db.select(db.usuariosFinca)
                ..where(
                  (u) =>
                      u.usuarioId.equals(usuarioId) &
                      u.activo &
                      u.fincaId.equals(fincaId).not(),
                )
                ..limit(1))
              .getSingleOrNull();
    if (otra != null) {
      await db.borrarFinca(fincaId, activa: otra.fincaId);
      return;
    }
    await db.borrarDatos();
    try {
      await autenticacion.salir();
    } on Object catch (e) {
      // Los datos ya no están; la sesión sola no deja ver nada.
      debugPrint('No se pudo cerrar la sesión: $e');
    }
  }

  /// Cierra la sesión en este celular. Lo guardado se queda por si vuelve
  /// la misma persona; si entra otra, se borra (ver [alEntrar]). Lo que no
  /// subió se pierde en ese caso: la pantalla avisa antes.
  Future<void> salir() async {
    await autenticacion.salir();
    final yo = await db.leerYo();
    await db.cambiarYo(
      YoCompanion(
        usuarioId: const Value(null),
        fincaActivaId: const Value(null),
        datosDe: Value(yo.usuarioId ?? yo.datosDe),
      ),
    );
  }
}
