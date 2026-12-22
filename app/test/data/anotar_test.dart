import 'package:drift/drift.dart' show OrderingTerm, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:muuva/data/fotos/comprimir_foto.dart';
import 'package:muuva/data/local/base_local.dart';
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
  late Lote lote;

  Future<Animal> vaca(String numero) => eventos.agregarAnimal(
    revisarNuevo(
      BorradorAnimal(tipo: TipoNuevo.vaca, numero: numero, loteId: lote.id),
      fincaId: finca.id,
      hoy: hoy,
      marcas: marcas,
      existentes: const [],
    ).animal!,
  );

  Future<List<String>> cola() async => [
    for (final f in await (db.select(
      db.colaPorSubir,
    )..orderBy([(c) => OrderingTerm(expression: c.id)])).get())
      f.tabla,
  ];

  Future<List<AnimalCalculado>> rebano() =>
      animales.verAnimales(finca.id, hoy: hoy).first;

  setUp(() async {
    db = BaseLocal(NativeDatabase.memory());
    await db.cambiarYo(const YoCompanion(usuarioId: Value(yoId)));
    final fincas = FincasRepositorio(db);
    finca = await fincas.crearFinca(
      nombre: 'El Rodeo',
      siglaMarca: 'EZ',
      duenoMarca: 'Ernesto',
    );
    marcas = await fincas.verMarcas(finca.id).first;
    lote = await fincas.agregarLote(fincaId: finca.id, nombre: 'Lote 2');
    eventos = EventosRepositorio(db);
    animales = AnimalesRepositorio(db);
  });

  tearDown(() => db.close());

  test('vacuna a todo un lote: un evento por animal, mismo grupo', () async {
    final a = await vaca('1');
    final b = await vaca('2');
    await db.delete(db.colaPorSubir).go();
    const datos = DatosVacuna(producto: 'Aftosa');
    final guardados = await eventos.anotarEventos(
      fincaId: finca.id,
      fecha: hoy,
      loteId: lote.id,
      eventos: [EventoAnotado(a.id, datos), EventoAnotado(b.id, datos)],
    );
    expect(guardados.map((e) => e.animalId), [a.id, b.id]);
    expect(guardados.map((e) => e.grupoId).toSet(), hasLength(1));
    expect(guardados.first.grupoId, isNotNull);
    expect(guardados.first.loteId, lote.id);
    expect(await cola(), ['eventos', 'eventos']);
  });

  test('venta de dos con plata (dueño); deshacer las anula juntas', () async {
    final a = await vaca('1');
    final b = await vaca('2');
    await db.delete(db.colaPorSubir).go();
    final guardados = await eventos.anotarEventos(
      fincaId: finca.id,
      fecha: hoy,
      eventos: [
        EventoAnotado(a.id, const DatosVenta(kg: 400), montoCentavos: 600000),
        EventoAnotado(b.id, const DatosVenta(kg: 300), montoCentavos: 450000),
      ],
    );
    expect(await cola(), [
      'eventos',
      'eventos_plata',
      'eventos',
      'eventos_plata',
    ]);
    expect((await rebano()).map((x) => x.enFinca.estado).toSet(), {
      EstadoEnFinca.vendido,
    });

    await eventos.anularTodos(guardados);
    expect((await rebano()).map((x) => x.enFinca.estado).toSet(), {
      EstadoEnFinca.enLaFinca,
    });
    final anulaciones = await (db.select(
      db.eventos,
    )..where((e) => e.tipo.equals('anulacion'))).get();
    expect(anulaciones, hasLength(2));
  });

  test('venta con plata sin ser dueño: no se guarda nada', () async {
    final a = await vaca('1');
    await (db.update(db.usuariosFinca)..where((u) => u.usuarioId.equals(yoId)))
        .write(const UsuariosFincaCompanion(rol: Value('capataz')));
    await expectLater(
      eventos.anotarEventos(
        fincaId: finca.id,
        fecha: hoy,
        eventos: [EventoAnotado(a.id, const DatosVenta(), montoCentavos: 100)],
      ),
      throwsA(isA<NoSePuedeGuardar>()),
    );
    expect(
      await (db.select(db.eventos)..where((e) => e.tipo.equals('venta'))).get(),
      isEmpty,
    );
  });

  test('baja con foto: la foto queda en el celular y por subir', () async {
    final a = await vaca('1');
    final foto = comprimirFotoYa(
      img.encodeJpg(
        img.Image(width: 800, height: 600)..clear(img.ColorRgb8(90, 90, 90)),
      ),
    )!;
    final baja = (await eventos.anotarEventos(
      fincaId: finca.id,
      fecha: hoy,
      foto: foto,
      eventos: [
        EventoAnotado(a.id, const DatosBaja(causa: CausaBaja.enfermedad)),
      ],
    )).single;
    final ruta = (baja.datos as DatosBaja).fotoPath!;
    expect(ruta, startsWith('${finca.id}/${a.id}/'));
    expect(await db.select(db.fotosLocales).get(), hasLength(1));
    expect((await db.select(db.fotosPorSubir).get()).single.rutaServidor, ruta);
    expect((await rebano()).single.enFinca.estado, EstadoEnFinca.murio);
  });

  test('parto con nota; deshacer saca también a la cría', () async {
    final madre = await vaca('157');
    final r = await eventos.anotarParto(
      madreId: madre.id,
      fecha: hoy,
      sexo: Sexo.macho,
      areteCria: '0645',
      nota: 'Parto difícil',
    );
    expect(r.nota!.grupoId, r.parto.grupoId);
    expect(r.parto.grupoId, isNotNull);
    expect((await rebano()).map((x) => x.id), contains(r.cria!.id));

    await eventos.anularTodos([r.parto, r.nota!]);
    expect((await rebano()).map((x) => x.id), [madre.id]);
  });

  test('compra: el animal entra comprado, con su compra y su precio', () async {
    const grupo = 'g-compra';
    final comprado = await eventos.agregarAnimal(
      revisarNuevo(
        const BorradorAnimal(tipo: TipoNuevo.torete, numero: '88'),
        fincaId: finca.id,
        hoy: hoy,
        marcas: marcas,
        existentes: const [],
        compradoEl: dia(2026, 12, 18),
      ).animal!,
      pesoKg: 250,
      compra: const CompraDeAnimal(
        vendedor: 'Feria de Montero',
        montoCentavos: 520000,
        grupoId: grupo,
      ),
    );
    expect(comprado.origen, OrigenAnimal.comprado);
    expect(comprado.fechaRegistro, dia(2026, 12, 18));
    final lista = await (db.select(
      db.eventos,
    )..where((e) => e.animalId.equals(comprado.id))).get();
    // Sin pesaje aparte: los kilos van en la compra.
    expect(lista.map((e) => e.tipo), ['compra']);
    expect(lista.single.grupoId, grupo);
    expect(await db.select(db.eventosPlata).get(), hasLength(1));
    final calculado = (await rebano()).single;
    expect(calculado.ultimoPeso!.kg, 250);
  });
}
