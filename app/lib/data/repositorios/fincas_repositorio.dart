import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../local/base_local.dart';
import '../local/mapeo.dart';
import 'repositorio.dart';

/// Fincas, marcas, lotes y la finca activa del celular.
class FincasRepositorio extends Repositorio {
  FincasRepositorio(super.db, {super.ahora, super.nuevoId});

  /// Crea una finca con su primera marca y su primer lote, deja a quien la
  /// crea como dueño y la elige como finca activa. Todo en una transacción:
  /// la finca, la marca y el lote quedan en la cola por subir (el servidor
  /// pone al dueño solo, con un trigger).
  Future<Finca> crearFinca({
    required String nombre,
    required String siglaMarca,
    required String duenoMarca,
    String? ubicacion,
    TamanoFinca? tamano,
    int edadDesteteMeses = 8,
    int edadAdultoMeses = 24,
    String nombreLote = 'Lote 1',
  }) async {
    final (:usuarioId, dispositivoId: _) = await quien();
    final momento = ahora();
    final control = Control(creadoPor: usuarioId, creadoEn: momento);
    final finca = Finca(
      id: nuevoId(),
      nombre: nombre.trim(),
      ubicacion: ubicacion,
      tamanoAprox: tamano,
      edadDesteteMeses: edadDesteteMeses,
      edadAdultoMeses: edadAdultoMeses,
    );
    final marca = Marca(
      id: nuevoId(),
      fincaId: finca.id,
      sigla: siglaMarca.trim().toUpperCase(),
      duenoNombre: duenoMarca.trim(),
      duenoUsuarioId: usuarioId,
    );
    final lote = Lote(id: nuevoId(), fincaId: finca.id, nombre: nombreLote);

    await db.transaction(() async {
      await db.into(db.fincas).insert(filaDeFinca(finca, control));
      await db
          .into(db.usuariosFinca)
          .insert(
            UsuariosFincaCompanion.insert(
              fincaId: finca.id,
              usuarioId: usuarioId,
              rol: 'dueno',
              puedeSanidad: const Value(true),
              creadoEn: momento,
            ),
          );
      await db.into(db.marcas).insert(filaDeMarca(marca, control));
      await db.into(db.lotes).insert(filaDeLote(lote, control));
      await db.encolar(
        tabla: 'fincas',
        filaId: finca.id,
        operacion: 'insert',
        payload: fincaParaServidor(finca, control),
        ahora: momento,
      );
      await db.encolar(
        tabla: 'marcas',
        filaId: marca.id,
        operacion: 'insert',
        payload: marcaParaServidor(marca, control),
        ahora: momento,
      );
      await db.encolar(
        tabla: 'lotes',
        filaId: lote.id,
        operacion: 'insert',
        payload: loteParaServidor(lote, control),
        ahora: momento,
      );
      await db.cambiarYo(YoCompanion(fincaActivaId: Value(finca.id)));
    });
    return finca;
  }

  /// Agrega una marca (un dueño más) a la finca.
  Future<Marca> agregarMarca({
    required String fincaId,
    required String sigla,
    required String duenoNombre,
    bool conFierro = true,
  }) async {
    final (:usuarioId, dispositivoId: _) = await quien();
    final momento = ahora();
    final control = Control(creadoPor: usuarioId, creadoEn: momento);
    final marca = Marca(
      id: nuevoId(),
      fincaId: fincaId,
      sigla: limpiarSigla(sigla),
      duenoNombre: duenoNombre.trim(),
      conFierro: conFierro,
    );
    await db.transaction(() async {
      final repetida =
          await (db.select(db.marcas)..where(
                (m) => m.fincaId.equals(fincaId) & m.sigla.equals(marca.sigla),
              ))
              .getSingleOrNull();
      if (repetida != null) {
        throw NoSePuedeGuardar(
          'Ya hay una marca ${marca.sigla} en esta finca.',
        );
      }
      await db.into(db.marcas).insert(filaDeMarca(marca, control));
      await db.encolar(
        tabla: 'marcas',
        filaId: marca.id,
        operacion: 'insert',
        payload: marcaParaServidor(marca, control),
        ahora: momento,
      );
    });
    return marca;
  }

  /// Agrega un lote a la finca.
  Future<Lote> agregarLote({
    required String fincaId,
    required String nombre,
    ParaQueLote? paraQue,
  }) async {
    final (:usuarioId, dispositivoId: _) = await quien();
    final momento = ahora();
    final control = Control(creadoPor: usuarioId, creadoEn: momento);
    final lote = Lote(
      id: nuevoId(),
      fincaId: fincaId,
      nombre: nombre.trim(),
      paraQue: paraQue,
    );
    await db.transaction(() async {
      await db.into(db.lotes).insert(filaDeLote(lote, control));
      await db.encolar(
        tabla: 'lotes',
        filaId: lote.id,
        operacion: 'insert',
        payload: loteParaServidor(lote, control),
        ahora: momento,
      );
    });
    return lote;
  }

  /// Guarda los cambios de Ajustes en la finca (nombre, edades y nombres de
  /// categorías) y los deja en la cola.
  Future<void> cambiarFinca(Finca finca) async {
    final momento = ahora();
    await db.transaction(() async {
      final fila = await (db.select(
        db.fincas,
      )..where((f) => f.id.equals(finca.id))).getSingle();
      final control = Control(
        creadoPor: fila.creadoPor,
        creadoEn: fila.creadoEn,
        actualizadoEn: momento,
      );
      await (db.update(db.fincas)..where((f) => f.id.equals(finca.id))).write(
        filaDeFinca(finca, control),
      );
      await db.encolar(
        tabla: 'fincas',
        filaId: finca.id,
        operacion: 'update',
        payload: fincaParaServidor(finca, control),
        ahora: momento,
      );
    });
  }

  /// Cambia la sigla, el dueño o "Tiene fierro" de una marca.
  Future<void> editarMarca(Marca marca) async {
    final momento = ahora();
    final limpia = marca.con(
      sigla: limpiarSigla(marca.sigla),
      duenoNombre: marca.duenoNombre.trim(),
    );
    await db.transaction(() async {
      final repetida =
          await (db.select(db.marcas)..where(
                (m) =>
                    m.fincaId.equals(limpia.fincaId) &
                    m.sigla.equals(limpia.sigla) &
                    m.id.equals(limpia.id).not(),
              ))
              .getSingleOrNull();
      if (repetida != null) {
        throw NoSePuedeGuardar(
          'Ya hay una marca ${limpia.sigla} en esta finca.',
        );
      }
      final fila = await (db.select(
        db.marcas,
      )..where((m) => m.id.equals(limpia.id))).getSingle();
      final control = Control(
        creadoPor: fila.creadoPor,
        creadoEn: fila.creadoEn,
        actualizadoEn: momento,
      );
      await (db.update(db.marcas)..where((m) => m.id.equals(limpia.id))).write(
        filaDeMarca(limpia, control),
      );
      await db.encolar(
        tabla: 'marcas',
        filaId: limpia.id,
        operacion: 'update',
        payload: marcaParaServidor(limpia, control),
        ahora: momento,
      );
    });
  }

  /// Renombra, archiva o cambia para qué es un lote.
  Future<void> editarLote(Lote lote) async {
    final momento = ahora();
    final limpio = lote.con(nombre: lote.nombre.trim());
    await db.transaction(() async {
      final fila = await (db.select(
        db.lotes,
      )..where((l) => l.id.equals(limpio.id))).getSingle();
      final control = Control(
        creadoPor: fila.creadoPor,
        creadoEn: fila.creadoEn,
        actualizadoEn: momento,
      );
      await (db.update(db.lotes)..where((l) => l.id.equals(limpio.id))).write(
        filaDeLote(limpio, control),
      );
      await db.encolar(
        tabla: 'lotes',
        filaId: limpio.id,
        operacion: 'update',
        payload: loteParaServidor(limpio, control),
        ahora: momento,
      );
    });
  }

  /// Elige la finca con la que se trabaja en este celular.
  Future<void> elegirFinca(String fincaId) =>
      db.cambiarYo(YoCompanion(fincaActivaId: Value(fincaId)));

  /// Las fincas de este celular, por nombre.
  Stream<List<Finca>> verFincas() =>
      (db.select(db.fincas)
            ..orderBy([(f) => OrderingTerm(expression: f.nombre)]))
          .watch()
          .map((filas) => filas.map(fincaDesdeFila).toList());

  /// La finca activa, o `null` si todavía no hay ninguna.
  Stream<Finca?> verFincaActiva() {
    final consulta = db.select(db.yo).join([
      innerJoin(db.fincas, db.fincas.id.equalsExp(db.yo.fincaActivaId)),
    ]);
    return consulta.watchSingleOrNull().map(
      (fila) => fila == null ? null : fincaDesdeFila(fila.readTable(db.fincas)),
    );
  }

  /// Las marcas de la finca, por sigla.
  Stream<List<Marca>> verMarcas(String fincaId) =>
      (db.select(db.marcas)
            ..where((m) => m.fincaId.equals(fincaId))
            ..orderBy([(m) => OrderingTerm(expression: m.sigla)]))
          .watch()
          .map((filas) => filas.map(marcaDesdeFila).toList());

  /// Los lotes activos de la finca, por nombre.
  Stream<List<Lote>> verLotes(String fincaId) =>
      (db.select(db.lotes)
            ..where((l) => l.fincaId.equals(fincaId) & l.activo.equals(true))
            ..orderBy([(l) => OrderingTerm(expression: l.nombre)]))
          .watch()
          .map((filas) => filas.map(loteDesdeFila).toList());

  /// El rol de quien usa el celular en [fincaId] ('dueno', 'capataz'…).
  Future<String?> miRol(String fincaId) async {
    final yo = await db.leerYo();
    final usuario = yo.usuarioId;
    if (usuario == null) return null;
    final fila =
        await (db.select(db.usuariosFinca)..where(
              (u) =>
                  u.fincaId.equals(fincaId) &
                  u.usuarioId.equals(usuario) &
                  u.activo.equals(true),
            ))
            .getSingleOrNull();
    return fila?.rol;
  }
}
