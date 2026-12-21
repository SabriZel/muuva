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
  }) async {
    final (:usuarioId, dispositivoId: _) = await quien();
    final momento = ahora();
    final control = Control(creadoPor: usuarioId, creadoEn: momento);
    final marca = Marca(
      id: nuevoId(),
      fincaId: fincaId,
      sigla: sigla.trim().toUpperCase(),
      duenoNombre: duenoNombre.trim(),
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
  }) async {
    final (:usuarioId, dispositivoId: _) = await quien();
    final momento = ahora();
    final control = Control(creadoPor: usuarioId, creadoEn: momento);
    final lote = Lote(id: nuevoId(), fincaId: fincaId, nombre: nombre.trim());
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
