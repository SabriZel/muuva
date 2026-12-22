import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/data/ejemplo/cargar_ejemplo.dart';
import 'package:muuva/data/ejemplo/finca_ejemplo.dart';
import 'package:muuva/data/exportar/excel_animales.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/repositorios/animales_repositorio.dart';
import 'package:muuva/data/repositorios/eventos_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/domain/domain.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late String fincaId;
  late List<FilaAnimalLista> filas;
  late List<Lote> lotes;

  Future<List<FilaAnimalLista>> leerFilas() async {
    final animales = await AnimalesRepositorio(db)
        .verAnimales(fincaId, hoy: hoyEjemplo)
        .first;
    final fincas = FincasRepositorio(db);
    return armarFilas(
      animales,
      marcas: await fincas.verMarcas(fincaId).first,
      lotes: await fincas.verLotes(fincaId).first,
    );
  }

  setUp(() async {
    db = BaseLocal(NativeDatabase.memory());
    await cargarFincaEjemploSiVacia(db);
    fincaId = (await db.leerYo()).fincaActivaId!;
    lotes = await FincasRepositorio(db).verLotes(fincaId).first;
    filas = await leerFilas();
  });

  tearDown(() => db.close());

  group('Mis animales con la finca de ejemplo', () {
    test('225 en total; los vendidos y muertos solo en "Ya no están"', () {
      final todas = filtrarFilas(filas, const FiltrosLista());
      expect(todas, hasLength(225));
      final fuera = filtrarFilas(
        filas,
        const FiltrosLista(filtro: FiltroAnimales.yaNoEstan),
      );
      expect(fuera, hasLength(filas.length - 225));
      expect(fuera.every((f) => !f.calculado.enFinca.estado.esta), isTrue);
    });

    test('buscar "157" encuentra a Pinta primero', () {
      final r = filtrarFilas(filas, const FiltrosLista(buscado: '157'));
      expect(r.first.nombre, 'Pinta');
      expect(r.first.sigla, 'EZ');
      expect(r.first.detalle, 'Vaca · Arete 0457');
      expect(
        filtrarFilas(filas, const FiltrosLista(buscado: 'ez 157')).first.nombre,
        'Pinta',
      );
    });

    test('Preñadas cuadra con las reglas: tacto preñada después del parto', () {
      final r = filtrarFilas(
        filas,
        const FiltrosLista(filtro: FiltroAnimales.prenadas),
      );
      expect(r, isNotEmpty);
      for (final f in r) {
        final a = f.calculado;
        expect(a.enFinca.estado.esta, isTrue);
        expect([Categoria.vaca, Categoria.vaquilla], contains(a.categoria));
        // El último tacto vigente dice preñada y es posterior al último parto.
        final ultimoTacto = a.vigentes.lastWhere(
          (e) => e.tipo == TipoEvento.prenez,
        );
        expect(
          (ultimoTacto.datos as DatosPrenez).resultado,
          ResultadoPrenez.prenada,
        );
        final partos = a.vigentes.where((e) => e.tipo == TipoEvento.parto);
        if (partos.isNotEmpty) {
          expect(ultimoTacto.fecha.isAfter(partos.last.fecha), isTrue);
        }
      }
      final nombres = r.map((f) => f.nombre).toSet();
      expect(nombres, containsAll(['Pinta', 'Mora', 'Gaviota', 'Lucera']));
      expect(nombres, isNot(contains('Canela')));
      // Por parir es parte de Preñadas.
      final porParir = filtrarFilas(
        filas,
        const FiltrosLista(filtro: FiltroAnimales.porParir),
      );
      expect(r.map((f) => f.id), containsAll(porParir.map((f) => f.id)));
      expect(porParir.map((f) => f.nombre), contains('Mora'));
    });

    test('filtro por dueño: CZ solo trae animales de Carmen', () {
      final cz = filas.firstWhere((f) => f.sigla == 'CZ').marca!;
      final r = filtrarFilas(filas, FiltrosLista(marcaId: cz.id));
      expect(r, isNotEmpty);
      expect(r.every((f) => f.marca?.duenoNombre == 'Carmen'), isTrue);
      expect(contarPorMarca(filas)[cz.id], r.length);
    });

    test(
      'mover varios de lote: un movimiento por animal, mismo grupo',
      () async {
        final lote3 = lotes.firstWhere((l) => l.nombre == 'Lote 3');
        final elegidos = filtrarFilas(
          filas,
          const FiltrosLista(filtro: FiltroAnimales.terneros),
        ).take(4).map((f) => f.id).toSet();
        final ids = paraMover(filas, elegidos, lote3.id);
        final eventos = await EventosRepositorio(db).moverALote(
          fincaId: fincaId,
          animalIds: ids,
          loteNuevoId: lote3.id,
          fecha: hoyEjemplo,
        );
        expect(eventos, hasLength(ids.length));
        expect(eventos.map((e) => e.grupoId).toSet(), hasLength(1));
        expect(eventos.every((e) => e.tipo == TipoEvento.movimiento), isTrue);

        final despues = await leerFilas();
        final enLote3 = filtrarFilas(despues, FiltrosLista(loteId: lote3.id));
        expect(enLote3.map((f) => f.id), containsAll(elegidos));
        expect(await db.select(db.colaPorSubir).get(), hasLength(ids.length));

        // En su historia queda "Pasó al Lote 3".
        final historia = await EventosRepositorio(db)
            .verHistoria(ids.first)
            .first;
        final lineas = historiaDe(
          despues.firstWhere((f) => f.id == ids.first).animal,
          [for (final h in historia) h.evento],
          anulados: {},
          nombres: NombresHistoria(
            lotes: {for (final l in lotes) l.id: l.nombre},
          ),
        );
        expect(lineas.first.titulo, 'Pasó al Lote 3');
      },
    );

    test('Descargar Excel: una fila por animal visible', () {
      final visibles = filtrarFilas(
        filas,
        const FiltrosLista(filtro: FiltroAnimales.toros),
      );
      final bytes = excelDe(planillaAnimales(visibles));
      final libro = Excel.decodeBytes(bytes);
      final hoja = libro['Animales'];
      expect(hoja.maxRows, visibles.length + 1);
      expect(hoja.rows.first.first?.value.toString(), 'Identificación');
      expect(
        nombreArchivoAnimales('Estancia: de ejemplo', dia(2026, 12, 19)),
        'Animales Estancia de ejemplo 2026-12-19.xlsx',
      );
    });
  });
}
