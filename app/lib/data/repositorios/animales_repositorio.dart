import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../local/base_local.dart';
import '../local/mapeo.dart';
import 'repositorio.dart';

/// Los animales de una finca, ya calculados con las reglas de `domain/`.
class AnimalesRepositorio extends Repositorio {
  AnimalesRepositorio(super.db, {super.ahora, super.nuevoId});

  /// Guarda un animal nuevo y lo encola, en una transacción. Si [Animal.id]
  /// está vacío, se le da uno nuevo.
  Future<Animal> agregar(Animal animal) async {
    final (:usuarioId, dispositivoId: _) = await quien();
    final momento = ahora();
    final control = Control(creadoPor: usuarioId, creadoEn: momento);
    final nuevo = animal.id.isEmpty ? _conId(animal, nuevoId()) : animal;
    await db.transaction(() => guardarNuevo(nuevo, control));
    return nuevo;
  }

  /// Inserta [animal] y su entrada en la cola. Llamar dentro de una
  /// transacción (la usa también el parto).
  Future<void> guardarNuevo(Animal animal, Control control) async {
    await _revisarNumero(animal);
    await db.into(db.animales).insert(filaDeAnimal(animal, control));
    await db.encolar(
      tabla: 'animales',
      filaId: animal.id,
      operacion: 'insert',
      payload: animalParaServidor(animal, control),
      ahora: control.creadoEn,
    );
  }

  /// Cambia los datos de un animal. Cada campo que cambió queda en
  /// `cambios`; la fila y los cambios se encolan en una transacción.
  Future<void> editar(Animal animal) async {
    final (:usuarioId, dispositivoId: _) = await quien();
    final momento = ahora();
    await db.transaction(() async {
      final fila = await (db.select(
        db.animales,
      )..where((a) => a.id.equals(animal.id))).getSingle();
      final antes = animalDesdeFila(fila);
      final camposAntes = camposEditables(antes);
      final camposDespues = camposEditables(animal);
      final cambiados = [
        for (final campo in camposDespues.keys)
          if (camposAntes[campo] != camposDespues[campo]) campo,
      ];
      if (cambiados.isEmpty) return;
      if (antes.numero != animal.numero) await _revisarNumero(animal);

      final control = Control(
        creadoPor: fila.creadoPor,
        creadoEn: fila.creadoEn,
        actualizadoEn: momento,
      );
      await (db.update(db.animales)..where((a) => a.id.equals(animal.id)))
          .write(filaDeAnimal(animal, control));
      await db.encolar(
        tabla: 'animales',
        filaId: animal.id,
        operacion: 'update',
        payload: animalParaServidor(animal, control),
        ahora: momento,
      );
      for (final campo in cambiados) {
        final id = nuevoId();
        final cambio = CambiosCompanion.insert(
          id: id,
          fincaId: animal.fincaId,
          tabla: 'animales',
          filaId: animal.id,
          campo: campo,
          antes: Value(jsonEncode(camposAntes[campo])),
          despues: Value(jsonEncode(camposDespues[campo])),
          creadoPor: usuarioId,
          creadoEn: momento,
        );
        await db.into(db.cambios).insert(cambio);
        await db.encolar(
          tabla: 'cambios',
          filaId: id,
          operacion: 'insert',
          payload: {
            'id': id,
            'finca_id': animal.fincaId,
            'tabla': 'animales',
            'fila_id': animal.id,
            'campo': campo,
            'antes': camposAntes[campo],
            'despues': camposDespues[campo],
            'creado_por': usuarioId,
            'creado_en': momento.toUtc().toIso8601String(),
          },
          ahora: momento,
        );
      }
    });
  }

  /// El animal guardado con [id], sin calcular.
  Future<Animal?> leer(String id) async {
    final fila = await (db.select(
      db.animales,
    )..where((a) => a.id.equals(id))).getSingleOrNull();
    return fila == null ? null : animalDesdeFila(fila);
  }

  /// Todos los animales de la finca (también los que ya no están), calculados
  /// en [hoy]. Se vuelve a emitir cada vez que cambia un animal, un evento o
  /// la finca.
  Stream<List<AnimalCalculado>> verAnimales(
    String fincaId, {
    required DateTime hoy,
  }) => _cadaCambio().asyncMap((_) => _calcular(fincaId, hoy));

  /// Un animal calculado en [hoy], o `null` si no existe.
  Stream<AnimalCalculado?> verAnimal(String id, {required DateTime hoy}) =>
      _cadaCambio().asyncMap((_) async {
        final fila = await (db.select(
          db.animales,
        )..where((a) => a.id.equals(id))).getSingleOrNull();
        if (fila == null) return null;
        final eventos = await (db.select(
          db.eventos,
        )..where((e) => e.animalId.equals(id))).get();
        return calcularAnimal(
          animalDesdeFila(fila),
          eventos.map(eventoDesdeFila),
          hoy: hoy,
          reglas: await _reglas(fila.fincaId),
        );
      });

  /// Las crías de [madreId], por fecha de nacimiento.
  Stream<List<Animal>> verCrias(String madreId) =>
      (db.select(db.animales)
            ..where((a) => a.madreId.equals(madreId))
            ..orderBy([(a) => OrderingTerm(expression: a.fechaRegistro)]))
          .watch()
          .map((filas) => filas.map(animalDesdeFila).toList());

  Stream<void> _cadaCambio() => db
      .customSelect('SELECT 1', readsFrom: {db.animales, db.eventos, db.fincas})
      .watch();

  Future<List<AnimalCalculado>> _calcular(String fincaId, DateTime hoy) async {
    final animales = await (db.select(
      db.animales,
    )..where((a) => a.fincaId.equals(fincaId))).get();
    final eventos = await (db.select(
      db.eventos,
    )..where((e) => e.fincaId.equals(fincaId))).get();
    return calcularRebano(
      animales.map(animalDesdeFila),
      eventos.map(eventoDesdeFila),
      hoy: hoy,
      reglas: await _reglas(fincaId),
    );
  }

  Future<ReglasFinca> _reglas(String fincaId) async {
    final finca = await (db.select(
      db.fincas,
    )..where((f) => f.id.equals(fincaId))).getSingleOrNull();
    return finca == null
        ? const ReglasFinca()
        : ReglasFinca.de(fincaDesdeFila(finca));
  }

  /// Marca + número no se repite en la finca.
  Future<void> _revisarNumero(Animal animal) async {
    final numero = animal.numero;
    if (numero == null) return;
    final otro =
        await (db.select(db.animales)..where(
              (a) =>
                  a.fincaId.equals(animal.fincaId) &
                  a.marcaId.equals(animal.marcaId) &
                  a.numero.equals(numero) &
                  a.id.equals(animal.id).not(),
            ))
            .getSingleOrNull();
    if (otro != null) {
      final marca = await (db.select(
        db.marcas,
      )..where((m) => m.id.equals(animal.marcaId))).getSingleOrNull();
      final nombre = marca == null ? numero : '${marca.sigla} $numero';
      throw NoSePuedeGuardar('Ya hay un animal $nombre en la finca.');
    }
  }
}

Animal _conId(Animal a, String id) => Animal(
  id: id,
  fincaId: a.fincaId,
  marcaId: a.marcaId,
  numero: a.numero,
  arete: a.arete,
  nombre: a.nombre,
  sexo: a.sexo,
  raza: a.raza,
  fechaNacimiento: a.fechaNacimiento,
  nacimientoAproximado: a.nacimientoAproximado,
  categoriaAlRegistrar: a.categoriaAlRegistrar,
  fechaRegistro: a.fechaRegistro,
  madreId: a.madreId,
  padreId: a.padreId,
  padreTexto: a.padreTexto,
  loteInicialId: a.loteInicialId,
  tieneSena: a.tieneSena,
  fotoPath: a.fotoPath,
  origen: a.origen,
);
