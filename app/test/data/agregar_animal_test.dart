import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:muuva/data/fotos/comprimir_foto.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/local/mapeo.dart';
import 'package:muuva/data/repositorios/animales_repositorio.dart';
import 'package:muuva/data/repositorios/eventos_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/data/repositorios/repositorio.dart';
import 'package:muuva/domain/domain.dart';

const yoId = '00000000-0000-4000-8000-0000000000aa';
final hoy = dia(2026, 12, 20);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late EventosRepositorio eventos;
  late AnimalesRepositorio animales;
  late Finca finca;
  late List<Marca> marcas;
  late Animal pinta;

  setUp(() async {
    db = BaseLocal(NativeDatabase.memory());
    await db.cambiarYo(const YoCompanion(usuarioId: Value(yoId)));
    final fincas = FincasRepositorio(db);
    finca = await fincas.crearFinca(
      nombre: 'El Rodeo',
      siglaMarca: 'EZ',
      duenoMarca: 'Ernesto',
    );
    await fincas.agregarMarca(
      fincaId: finca.id,
      sigla: 'CZ',
      duenoNombre: 'Carmen',
    );
    marcas = await fincas.verMarcas(finca.id).first;
    eventos = EventosRepositorio(db);
    animales = AnimalesRepositorio(db);
    final cz = marcas.firstWhere((m) => m.sigla == 'CZ');
    pinta = await eventos.agregarAnimal(
      revisarNuevo(
        BorradorAnimal(
          tipo: TipoNuevo.vaca,
          numero: '157',
          marcaId: cz.id,
          nombre: 'Pinta',
          raza: 'Nelore',
        ),
        fincaId: finca.id,
        hoy: hoy,
        marcas: marcas,
        existentes: const [],
      ).animal!,
    );
  });

  tearDown(() => db.close());

  test(
    'un ternero con madre queda con su dueño y en la historia de ella',
    () async {
      final existentes = (await db.select(db.animales).get()).length;
      expect(existentes, 1);
      final borrador = BorradorAnimal(
        tipo: TipoNuevo.ternero,
        sexoCria: Sexo.macho,
        madre: pinta,
        fechaTexto: '01/12/2026',
        pesoTexto: '32',
      );
      final r = revisarNuevo(
        BorradorAnimal(
          tipo: borrador.tipo,
          sexoCria: borrador.sexoCria,
          madre: pinta,
          marcaId: marcaHeredada(borrador),
          fechaTexto: borrador.fechaTexto,
          pesoTexto: borrador.pesoTexto,
        ),
        fincaId: finca.id,
        hoy: hoy,
        marcas: marcas,
        existentes: [pinta],
      );
      final cria = await eventos.agregarAnimal(
        r.animal!,
        pesoKg: r.pesoKg,
        conParto: r.conParto,
      );

      expect(cria.marcaId, pinta.marcaId);
      expect(cria.numero, isNull);
      expect(cria.raza, 'Nelore');

      final historia = await eventos.verHistoria(pinta.id).first;
      final parto = historia.single.evento;
      expect(parto.tipo, TipoEvento.parto);
      expect((parto.datos as DatosParto).criaId, cria.id);
      expect(parto.fecha, dia(2026, 12, 1));

      final madre = await animales.verAnimal(pinta.id, hoy: hoy).first;
      expect(madre!.reproductivo.estado, EstadoReproductivo.recienParida);
      final calculada = await animales.verAnimal(cria.id, hoy: hoy).first;
      expect(calculada!.ultimoPeso?.kg, 32);

      // Animal, pesaje y parto (más Pinta) esperan para subir.
      final cola = await db.select(db.colaPorSubir).get();
      expect(cola.map((c) => c.tabla), containsAll(['animales', 'eventos']));
    },
  );

  test('marca repetida: el repositorio tampoco la deja pasar', () async {
    final otra = pinta.conId('');
    await expectLater(
      eventos.agregarAnimal(otra),
      throwsA(isA<NoSePuedeGuardar>()),
    );
  });

  test('la foto se comprime y queda guardada y en la cola', () async {
    final original = img.encodeJpg(
      img.Image(width: 2400, height: 1600)..clear(img.ColorRgb8(30, 90, 60)),
    );
    final foto = comprimirFotoYa(original)!;
    final grande = img.decodeJpg(foto.grande)!;
    expect(grande.width, ladoGrande);
    expect(grande.height, 800);
    expect(img.decodeJpg(foto.miniatura)!.width, ladoMiniatura);
    expect(foto.grande.length, lessThan(pesoBuscado));
    expect(comprimirFotoYa(Uint8List.fromList([1, 2, 3])), isNull);

    final toro = await eventos.agregarAnimal(
      revisarNuevo(
        const BorradorAnimal(tipo: TipoNuevo.toro, numero: '4'),
        fincaId: finca.id,
        hoy: hoy,
        marcas: [marcas.first],
        existentes: [pinta],
      ).animal!,
      foto: foto,
    );
    expect(toro.fotoPath, startsWith('${finca.id}/${toro.id}/'));
    final guardada = await db.select(db.fotosLocales).getSingle();
    expect(guardada.ruta, toro.fotoPath);
    final porSubir = await db.select(db.fotosPorSubir).getSingle();
    expect(porSubir.rutaServidor, toro.fotoPath);
  });

  group('si la madre ya tiene el parto anotado', () {
    Future<Animal> agregarCria(String fecha) => eventos.agregarAnimal(
      revisarNuevo(
        BorradorAnimal(
          tipo: TipoNuevo.ternero,
          sexoCria: Sexo.hembra,
          madre: pinta,
          marcaId: pinta.marcaId,
          fechaTexto: fecha,
        ),
        fincaId: finca.id,
        hoy: hoy,
        marcas: marcas,
        existentes: [pinta],
      ).animal!,
      conParto: true,
    );

    Future<List<Evento>> partosVigentes() async {
      final filas = await (db.select(
        db.eventos,
      )..where((e) => e.animalId.equals(pinta.id))).get();
      return eventosVigentes(filas.map(eventoDesdeFila))
          .where((e) => e.tipo == TipoEvento.parto)
          .toList();
    }

    test('a 15 días o menos, la cría se une a ese parto', () async {
      await eventos.anotar(
        fincaId: finca.id,
        animalId: pinta.id,
        fecha: dia(2026, 11, 20),
        datos: const DatosParto(sexo: Sexo.hembra, pesoNacer: 28),
      );
      final cria = await agregarCria('05/12/2026');

      final partos = await partosVigentes();
      expect(partos, hasLength(1));
      final datos = partos.single.datos as DatosParto;
      expect(datos.criaId, cria.id);
      expect(datos.pesoNacer, 28);
      expect(partos.single.fecha, dia(2026, 11, 20));
    });

    test('a más de 15 días, es otro parto', () async {
      await eventos.anotar(
        fincaId: finca.id,
        animalId: pinta.id,
        fecha: dia(2026, 11, 19),
        datos: const DatosParto(sexo: Sexo.hembra),
      );
      await agregarCria('05/12/2026');
      expect(await partosVigentes(), hasLength(2));
    });

    test('si ese parto ya tiene su cría, no se toca ni se duplica', () async {
      final (:parto, cria: _, nota: _) = await eventos.anotarParto(
        madreId: pinta.id,
        fecha: dia(2026, 12, 1),
        sexo: Sexo.macho,
      );
      await agregarCria('03/12/2026');
      final partos = await partosVigentes();
      expect(partos.map((e) => e.id), [parto.id]);
    });
  });
}
