import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/data/ejemplo/cargar_ejemplo.dart';
import 'package:muuva/data/ejemplo/finca_ejemplo.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/repositorios/animales_repositorio.dart';
import 'package:muuva/data/repositorios/eventos_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/data/repositorios/repositorio.dart';
import 'package:muuva/domain/domain.dart';

const yoId = '00000000-0000-4000-8000-0000000000aa';
final momento = DateTime.utc(2026, 12, 20, 14);
final hoy = dia(2026, 12, 20);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late FincasRepositorio fincas;
  late AnimalesRepositorio animales;
  late EventosRepositorio eventos;

  setUp(() async {
    db = BaseLocal(NativeDatabase.memory());
    await db.cambiarYo(const YoCompanion(usuarioId: Value(yoId)));
    fincas = FincasRepositorio(db, ahora: () => momento);
    animales = AnimalesRepositorio(db, ahora: () => momento);
    eventos = EventosRepositorio(db, ahora: () => momento);
  });

  tearDown(() => db.close());

  Future<List<EntradaCola>> cola() => (db.select(
    db.colaPorSubir,
  )..orderBy([(c) => OrderingTerm.asc(c.id)])).get();

  Future<({Finca finca, Marca marca, Lote lote})> unaFinca() async {
    final finca = await fincas.crearFinca(
      nombre: 'El Rodeo',
      siglaMarca: 'ez',
      duenoMarca: 'Ernesto',
    );
    final marca = (await fincas.verMarcas(finca.id).first).single;
    final lote = (await fincas.verLotes(finca.id).first).single;
    return (finca: finca, marca: marca, lote: lote);
  }

  Animal vaca(Finca f, Marca m, Lote l, {String numero = '157'}) => Animal(
    id: '',
    fincaId: f.id,
    marcaId: m.id,
    numero: numero,
    sexo: Sexo.hembra,
    categoriaAlRegistrar: Categoria.vaca,
    fechaRegistro: dia(2025, 1, 1),
    fechaNacimiento: dia(2020, 5, 1),
    loteInicialId: l.id,
    origen: OrigenAnimal.cargado,
  );

  group('FincasRepositorio', () {
    test('crear finca guarda finca, dueño, marca y lote, y encola 3', () async {
      final (:finca, :marca, :lote) = await unaFinca();
      expect(marca.sigla, 'EZ');
      expect(lote.nombre, 'Lote 1');
      expect(await fincas.miRol(finca.id), 'dueno');
      expect((await fincas.verFincaActiva().first)?.id, finca.id);

      final c = await cola();
      expect(c.map((e) => e.tabla), ['fincas', 'marcas', 'lotes']);
      final payload = jsonDecode(c.first.payload) as Map<String, Object?>;
      expect(payload['id'], finca.id);
      expect(payload['creado_por'], yoId);
      expect(payload.containsKey('seq'), isFalse);
    });

    test('no deja repetir la sigla de una marca', () async {
      final (:finca, marca: _, lote: _) = await unaFinca();
      expect(
        () => fincas.agregarMarca(
          fincaId: finca.id,
          sigla: 'EZ',
          duenoNombre: 'Otro',
        ),
        throwsA(isA<NoSePuedeGuardar>()),
      );
    });

    test('sin usuario no se puede guardar', () async {
      await db.cambiarYo(const YoCompanion(usuarioId: Value(null)));
      expect(
        () => fincas.crearFinca(nombre: 'X', siglaMarca: 'X', duenoMarca: 'X'),
        throwsStateError,
      );
    });
  });

  group('AnimalesRepositorio', () {
    test('agregar guarda, encola y el Stream ya viene calculado', () async {
      final (:finca, :marca, :lote) = await unaFinca();
      final a = await animales.agregar(vaca(finca, marca, lote));
      expect(a.id, isNotEmpty);

      final c = await cola();
      expect(c, hasLength(4));
      expect(c.last.tabla, 'animales');
      final payload = jsonDecode(c.last.payload) as Map<String, Object?>;
      expect(payload['numero'], '157');
      expect(payload['marca_id'], marca.id);
      expect(payload['fecha_nacimiento'], '2020-05-01');

      final lista = await animales.verAnimales(finca.id, hoy: hoy).first;
      expect(lista.single.categoria, Categoria.vaca);
      expect(lista.single.loteId, lote.id);
      expect(lista.single.enFinca.estado.esta, isTrue);
    });

    test('un número repetido no se guarda ni se encola', () async {
      final (:finca, :marca, :lote) = await unaFinca();
      await animales.agregar(vaca(finca, marca, lote));
      await expectLater(
        animales.agregar(vaca(finca, marca, lote)),
        throwsA(isA<NoSePuedeGuardar>()),
      );
      expect(await cola(), hasLength(4));
      expect(await db.select(db.animales).get(), hasLength(1));
    });

    test('editar deja un cambio por campo y los encola', () async {
      final (:finca, :marca, :lote) = await unaFinca();
      final a = await animales.agregar(vaca(finca, marca, lote));
      final editado = Animal(
        id: a.id,
        fincaId: a.fincaId,
        marcaId: a.marcaId,
        numero: a.numero,
        nombre: 'Pinta',
        raza: 'Nelore',
        sexo: a.sexo,
        categoriaAlRegistrar: a.categoriaAlRegistrar,
        fechaRegistro: a.fechaRegistro,
        fechaNacimiento: a.fechaNacimiento,
        loteInicialId: a.loteInicialId,
        origen: a.origen,
      );
      await animales.editar(editado);

      final cambios = await db.select(db.cambios).get();
      expect(cambios.map((c) => c.campo).toSet(), {'nombre', 'raza'});
      expect((await animales.leer(a.id))?.nombre, 'Pinta');
      final tablas = (await cola()).skip(4).map((e) => e.tabla).toList();
      expect(tablas, ['animales', 'cambios', 'cambios']);
      expect((await cola())[4].operacion, 'update');
    });
  });

  group('EventosRepositorio', () {
    test(
      'guardar un parto crea la cría y deja 2 entradas en la cola',
      () async {
        final (:finca, :marca, :lote) = await unaFinca();
        final madre = await animales.agregar(vaca(finca, marca, lote));
        await db.delete(db.colaPorSubir).go();

        final (:parto, :cria, nota: _) = await eventos.anotarParto(
          madreId: madre.id,
          fecha: dia(2026, 12, 18),
          sexo: Sexo.macho,
          pesoNacer: 32,
        );

        expect(cria, isNotNull);
        expect(cria!.madreId, madre.id);
        expect(cria.marcaId, marca.id);
        expect(cria.loteInicialId, lote.id);
        expect(cria.numero, isNull);
        expect(cria.origen, OrigenAnimal.nacido);
        expect((parto.datos as DatosParto).criaId, cria.id);

        final c = await cola();
        expect(c, hasLength(2));
        expect(c.map((e) => e.tabla), ['animales', 'eventos']);
        expect(c.map((e) => e.filaId), [cria.id, parto.id]);

        final lista = await animales.verAnimales(finca.id, hoy: hoy).first;
        final ternero = lista.firstWhere((x) => x.animal.id == cria.id);
        expect(ternero.categoria, Categoria.ternero);
      },
    );

    test('un parto con la cría muerta no crea animal', () async {
      final (:finca, :marca, :lote) = await unaFinca();
      final madre = await animales.agregar(vaca(finca, marca, lote));
      await db.delete(db.colaPorSubir).go();
      final (parto: _, :cria, nota: _) = await eventos.anotarParto(
        madreId: madre.id,
        fecha: dia(2026, 12, 18),
        sexo: Sexo.hembra,
        nacioVivo: false,
      );
      expect(cria, isNull);
      expect((await cola()).single.tabla, 'eventos');
    });

    test('venta con monto: el dueño la guarda, otro rol no', () async {
      final (:finca, :marca, :lote) = await unaFinca();
      final a = await animales.agregar(vaca(finca, marca, lote));
      await db.delete(db.colaPorSubir).go();

      await eventos.anotar(
        fincaId: finca.id,
        animalId: a.id,
        fecha: dia(2026, 12, 19),
        datos: const DatosVenta(comprador: 'Juan', kg: 420),
        montoCentavos: 650000,
      );
      expect((await cola()).map((e) => e.tabla), ['eventos', 'eventos_plata']);
      expect(await db.select(db.eventosPlata).get(), hasLength(1));

      final lista = await animales.verAnimales(finca.id, hoy: hoy).first;
      expect(lista.single.enFinca.estado, EstadoEnFinca.vendido);

      await (db.update(db.usuariosFinca)
            ..where((u) => u.usuarioId.equals(yoId)))
          .write(const UsuariosFincaCompanion(rol: Value('capataz')));
      await expectLater(
        eventos.anotar(
          fincaId: finca.id,
          animalId: a.id,
          fecha: dia(2026, 12, 19),
          datos: const DatosVenta(),
          montoCentavos: 1,
        ),
        throwsA(isA<NoSePuedeGuardar>()),
      );
      expect(await db.select(db.eventos).get(), hasLength(1));
    });

    test(
      'anular saca el evento de los cálculos y queda en la historia',
      () async {
        final (:finca, :marca, :lote) = await unaFinca();
        final a = await animales.agregar(vaca(finca, marca, lote));
        final venta = await eventos.anotar(
          fincaId: finca.id,
          animalId: a.id,
          fecha: dia(2026, 12, 19),
          datos: const DatosVenta(),
        );
        await eventos.anular(venta, motivo: 'Me equivoqué de vaca');

        final calc = (await animales.verAnimal(a.id, hoy: hoy).first)!;
        expect(calc.enFinca.estado.esta, isTrue);
        final historia = await eventos.verHistoria(a.id).first;
        expect(historia.map((h) => h.evento.id), [venta.id]);
        expect(
          historia.firstWhere((h) => h.evento.id == venta.id).anulado,
          isTrue,
        );
      },
    );

    test('anotar a varios comparte el grupo', () async {
      final (:finca, :marca, :lote) = await unaFinca();
      final a = await animales.agregar(vaca(finca, marca, lote));
      final b = await animales.agregar(vaca(finca, marca, lote, numero: '158'));
      final lista = await eventos.anotarAVarios(
        fincaId: finca.id,
        animalIds: [a.id, b.id],
        fecha: dia(2026, 12, 19),
        datos: const DatosVacuna(producto: 'Aftosa'),
      );
      expect(lista, hasLength(2));
      expect(lista.map((e) => e.grupoId).toSet(), hasLength(1));
      expect(lista.first.grupoId, isNotNull);
    });
  });

  group('Finca de ejemplo', () {
    test('se carga sin encolar nada y da 225 animales en la finca', () async {
      final otra = BaseLocal(NativeDatabase.memory());
      addTearDown(otra.close);
      expect(await cargarFincaEjemploSiVacia(otra), isTrue);
      expect(await cargarFincaEjemploSiVacia(otra), isFalse);
      expect(await otra.select(otra.colaPorSubir).get(), isEmpty);

      final yo = await otra.leerYo();
      expect(yo.usuarioId, ernesto.id);
      final repo = AnimalesRepositorio(otra);
      final lista = await repo
          .verAnimales(yo.fincaActivaId!, hoy: hoyEjemplo)
          .first;
      expect(lista.where((a) => a.enFinca.estado.esta), hasLength(225));
    });
  });
}
