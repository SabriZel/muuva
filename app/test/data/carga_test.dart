import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:muuva/data/carga/leer_archivos.dart';
import 'package:muuva/data/carga/leer_xlsx.dart';
import 'package:muuva/data/fotos/comprimir_foto.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/repositorios/carga_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/data/repositorios/repositorio.dart';
import 'package:muuva/domain/carga/plan_carga.dart';
import 'package:muuva/domain/carga/planilla.dart';
import 'package:muuva/domain/carga/toborochi.dart';
import 'package:muuva/domain/domain.dart';

const yoId = '00000000-0000-4000-8000-0000000000aa';
final hoy = dia(2026, 12, 20);

Uint8List _fixture(String nombre) =>
    File('test/fixtures/$nombre').readAsBytesSync();

/// Lee [nombre], adivina las columnas y revisa, como la pantalla.
RevisionPlanilla _revisar(
  String nombre, {
  List<Marca> marcas = const [],
  Map<String, String> siglas = const {},
}) {
  final hoja = leerPlanilla(_fixture(nombre), nombre).values.first;
  final t = filaDeTitulos(hoja);
  final columnas = adivinarColumnas(hoja[t], hoja.sublist(t + 1));
  var n = 0;
  return revisarPlanilla(
    filasDeHoja(hoja, t, columnas),
    fincaId: 'f1',
    hoy: hoy,
    nuevoId: () => 'id${n++}',
    marcasFinca: marcas,
    siglas: siglas,
  );
}

void main() {
  group('lector de .xlsx', () {
    test('varias hojas, celdas vacías, fechas, decimales y texto en celda', () {
      final hojas = leerXlsx(_fixture('planilla_varias_hojas.xlsx'));
      expect(hojas.keys, ['Ganado', 'Lotes']);
      final ganado = hojas['Ganado']!;
      // El título de arriba y la fila vacía se leen tal cual.
      expect(ganado[0].first, 'Animales de la finca (inventado)');
      expect(ganado[1].every((c) => c == null), isTrue);
      expect(ganado[2], [
        'N°',
        'Dueño',
        null,
        'Nacimiento',
        'Peso',
        'Pesado el',
        'Notas',
      ]);
      // Fechas con formatos distintos salen como día, sin hora.
      expect(ganado[3], [
        12,
        'AB',
        null,
        DateTime.utc(2024, 3, 15),
        412.5,
        DateTime.utc(2026, 11, 2),
        'Mansa',
      ]);
      // Celda vacía en el medio y texto escrito dentro de la celda
      // (sin espacios de más).
      expect(ganado[4][0], 7);
      expect(ganado[4][3], isNull);
      expect(ganado[4][5], DateTime.utc(2026, 11, 2));
      expect(ganado[4][6], 'Brava');
      expect(hojas['Lotes'], [
        ['Lote', 'Hectáreas'],
        ['Potrero del río', 12],
      ]);
    });

    test('las columnas se encuentran aunque haya un título arriba', () {
      final hoja = leerPlanilla(
        _fixture('planilla_varias_hojas.xlsx'),
        'planilla_varias_hojas.xlsx',
      ).values.first;
      final t = filaDeTitulos(hoja);
      expect(t, 2);
      final columnas = adivinarColumnas(hoja[t], hoja.sublist(t + 1));
      expect(columnas[0], CampoPlanilla.numero);
      expect(columnas[1], CampoPlanilla.sigla);
      expect(columnas[3], CampoPlanilla.nacimiento);
      expect(columnas[4], CampoPlanilla.peso);
      expect(columnas[5], CampoPlanilla.fechaPeso);
    });

    test('lo que no es un .xlsx se avisa', () {
      expect(
        () => leerXlsx(Uint8List.fromList(utf8.encode('hola'))),
        throwsFormatException,
      );
    });
  });

  group('planillas', () {
    test('limpia: entra todo, con madres, pesos y preñez', () {
      final r = _revisar('planilla_limpia.xlsx');
      expect(r.afuera, 0);
      expect(r.entran, 6);
      expect(r.filas.where((f) => f.tieneAvisos), isEmpty);
      expect(r.duenos.map((d) => d.marca.sigla), ['AB', 'CD']);
      final a = r.plan.animales;
      final toro = a.firstWhere((x) => x.nombre == 'Bravo');
      expect(toro.numero, '0457'); // sin perder el cero
      expect(toro.nacimientoAproximado, isTrue);
      final ternero = a.firstWhere((x) => x.arete == '35');
      expect(ternero.numero, isNull);
      expect(ternero.fierroPuesto, isFalse);
      expect(ternero.madreId, a.firstWhere((x) => x.numero == '101').id);
      expect(ternero.fechaNacimiento, dia(2026, 10, 15));
      expect(r.plan.cuantos(TipoEvento.pesaje), 6);
      expect(r.plan.cuantos(TipoEvento.prenez), 2);
      expect(r.plan.lotes.map((l) => l.nombre), ['Lote 1', 'Toros']);
    });

    test('desordenada: títulos abajo, nombres raros, valores sucios', () {
      final hoja = leerPlanilla(
        _fixture('planilla_desordenada.csv'),
        'planilla_desordenada.csv',
      ).values.first;
      final t = filaDeTitulos(hoja);
      expect(t, 2);
      final columnas = adivinarColumnas(hoja[t], hoja.sublist(t + 1));
      expect(columnas.values.toSet(), {
        CampoPlanilla.numero,
        CampoPlanilla.sigla,
        CampoPlanilla.categoria,
        CampoPlanilla.sexo,
        CampoPlanilla.nacimiento,
        CampoPlanilla.edad,
        CampoPlanilla.lote,
        CampoPlanilla.sena,
        CampoPlanilla.peso,
        CampoPlanilla.madre,
      });
      final r = _revisar('planilla_desordenada.csv');
      expect(r.afuera, 0);
      expect(r.fechaAmbigua, isTrue); // 03/04/2019
      final a = r.plan.animales;
      final vaca = a.firstWhere((x) => x.numero == '301');
      expect(vaca.fechaNacimiento, dia(2019, 4, 3)); // día/mes
      expect(vaca.tieneSena, isTrue);
      expect(
        a.firstWhere((x) => x.numero == '302').categoriaAlRegistrar,
        Categoria.vaquilla,
      );
      final becerro = a.firstWhere((x) => x.numero == null);
      expect(becerro.categoriaAlRegistrar, Categoria.ternero);
      expect(becerro.madreId, vaca.id);
      expect(becerro.tieneSena, isFalse);
      expect(becerro.fechaNacimiento, dia(2026, 11, 20));
      final novillo = a.firstWhere((x) => x.numero == '303');
      expect(novillo.fechaNacimiento, sumarMeses(hoy, -36));
      final kilos = [
        for (final e in r.plan.eventos)
          if (e.datos case DatosPesaje(:final kg)) kg,
      ];
      expect(kilos, contains(402.5));
      expect(r.duenos.map((d) => d.valor), ['AB', 'CD']);
    });

    test('con errores: rojos afuera, ámbar avisan', () {
      final r = _revisar('planilla_con_errores.csv');
      expect(r.entran, 2); // 401 y 403
      String problemasDe(int fila) => r.filas
          .firstWhere((f) => f.fila.numero == fila)
          .problemas
          .map((p) => '${p.gravedad.name}: ${p.texto}')
          .join(' | ');
      expect(problemasDe(3), contains('rojo: Falta la identificación'));
      expect(problemasDe(4), contains('"Burro" no se entiende'));
      expect(problemasDe(5), contains('rojo: Ya hay otro animal'));
      final f6 = problemasDe(6);
      expect(f6, contains('ambar: La fecha "31/02/2026"'));
      expect(f6, contains('ambar: La seña "quizas"'));
      expect(f6, contains('ambar: La madre "AB 999"'));
      expect(
        problemasDe(7),
        contains('rojo: Dice toro pero el sexo es hembra'),
      );
    });

    test('una sigla de la planilla se puede cambiar o usar la de la finca', () {
      const ab = Marca(id: 'mAB', fincaId: 'f1', sigla: 'AB', duenoNombre: 'A');
      final r = _revisar(
        'planilla_limpia.xlsx',
        marcas: const [ab],
        siglas: const {'CD': 'XY'},
      );
      expect(r.plan.marcas.map((m) => m.sigla), ['XY']);
      expect(r.duenos.first.yaEnFinca, isTrue);
      expect(r.plan.animales.where((a) => a.marcaId == 'mAB'), hasLength(4));
    });

    test('CSV con comillas y separador coma', () {
      expect(leerCsv('a,b,c\n"1,5","dice ""hola""",x\n'), [
        ['a', 'b', 'c'],
        ['1,5', 'dice "hola"', 'x'],
      ]);
    });

    test('limpieza de fechas, edades y categorías', () {
      expect(leerFecha('2024-05-10')?.fecha, dia(2024, 5, 10));
      expect(leerFecha('15/10/26')?.fecha, dia(2026, 10, 15));
      expect(leerFecha('10/15/2026')?.fecha, dia(2026, 10, 15)); // mes/día
      expect(leerFecha(45000)?.fecha, dia(2023, 3, 15)); // serie de Excel
      expect(leerFecha('31/02/2026'), isNull);
      expect(leerEdadMeses('3 años'), 36);
      expect(leerEdadMeses('18 meses'), 18);
      expect(leerEdadMeses('13-24'), 18);
      expect(leerEdadMeses('<12'), 6);
      expect(leerEdadMeses('más de 3 años'), 48);
      expect(leerEdadMeses('menos de 1 año'), 6);
      expect(leerEdadMeses('1 a 2 años'), 18);
      expect(leerCategoria('Tambera', null), Categoria.vaquilla);
      expect(leerCategoria('becerro', Sexo.hembra), Categoria.ternera);
      expect(leerCategoria('Torillo', null), Categoria.torete);
    });

    test('la plantilla se vuelve a leer con las mismas columnas', () {
      final hoja = leerPlanilla(
        plantillaExcel(),
        'plantilla.xlsx',
      ).values.first;
      final columnas = adivinarColumnas(hoja.first, hoja.sublist(1));
      expect(columnas.length, 15);
      expect(columnas[0], CampoPlanilla.numero);
      expect(columnas[12], CampoPlanilla.fierro);
    });
  });

  group('cargar', () {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    late BaseLocal db;
    late Finca finca;

    setUp(() async {
      db = BaseLocal(NativeDatabase.memory());
      await db.cambiarYo(const YoCompanion(usuarioId: Value(yoId)));
      finca = await FincasRepositorio(
        db,
      ).crearFinca(nombre: 'El Rodeo', siglaMarca: 'EZ', duenoMarca: 'Ernesto');
      // Quien crea la finca es el dueño (en el servidor lo pone un trigger).
      await db
          .into(db.usuariosFinca)
          .insertOnConflictUpdate(
            UsuariosFincaCompanion.insert(
              fincaId: finca.id,
              usuarioId: yoId,
              rol: 'dueno',
              creadoEn: DateTime.utc(2026),
            ),
          );
    });
    tearDown(() => db.close());

    Uint8List foto(int lado) =>
        Uint8List.fromList(img.encodeJpg(img.Image(width: lado, height: lado)));

    test(
      'una copia de Toborochi entra en una transacción, con la cola',
      () async {
        final zip = Archive()
          ..addFile(
            ArchiveFile.string(
              'copia/datos.json',
              jsonEncode({
                'app': 'Toborochi',
                'finca': 'Inventada',
                'filas': [
                  {
                    'c': 'config',
                    'i': 'general',
                    'd': {'desteteMeses': 6},
                  },
                  for (final (i, n) in [('v1', '10'), ('v2', '11')])
                    {
                      'c': 'animales',
                      'i': i,
                      'd': {
                        'cat': 'VACA',
                        'sexo': 'H',
                        'dueno': 'ROSA',
                        'arete': n,
                        'marca': 'SI',
                        'estado': i == 'v2' ? 'vendido' : 'activo',
                        'edadRef': '2026-10-01',
                      },
                    },
                  {
                    'c': 'eventos',
                    'i': 'e1',
                    'd': {
                      'animal': 'v2',
                      't': 'peso',
                      'f': '2026-10-01',
                      'kg': 400,
                    },
                  },
                  {
                    'c': 'movs',
                    'i': 'm1',
                    'd': {
                      't': 'venta',
                      'f': '2026-11-08',
                      'animales': ['v2'],
                      'kg': 400,
                      'monto': 6800,
                      'pkg': 17,
                    },
                  },
                  for (final (i, f) in [
                    ('f1', '2026-10-01'),
                    ('f2', '2026-11-01'),
                  ])
                    {
                      'c': 'fotos',
                      'i': i,
                      'd': {'animal': 'v1', 'f': f},
                    },
                  {
                    'c': 'fotos',
                    'i': 'rota',
                    'd': {'animal': 'v1', 'f': '2026-09-01'},
                  },
                ],
              }),
            ),
          )
          ..addFile(ArchiveFile('copia/fotos/f1.jpg', 0, foto(40)))
          ..addFile(ArchiveFile('copia/fotos/f2.jpg', 0, foto(50)))
          ..addFile(ArchiveFile.string('copia/fotos/rota.jpg', 'no es foto'));
        final copia = leerCopiaToborochi(
          Uint8List.fromList(ZipEncoder().encode(zip)!),
        );
        final t = traducirToborochi(
          copia.datos,
          fincaId: finca.id,
          nuevoId: () => const Uuid4().v4(),
          marcasFinca: await FincasRepositorio(db).verMarcas(finca.id).first,
        );
        final avances = <int>[];
        final r = await CargaRepositorio(db).cargar(
          finca.id,
          t.plan,
          leerFoto: (a) async => copia.archivo(a),
          comprimir: (b) async => comprimirFotoYa(b),
          avance: (h, _) => avances.add(h),
        );
        expect(r.animales, 2);
        expect(r.fotos, 2);
        expect(r.fotosQueNoSeLeyeron, 1);
        expect(r.montosSinGuardar, 0);
        expect(avances, [1, 2, 3]);

        final finca2 = await db.select(db.fincas).getSingle();
        expect(finca2.edadDesteteMeses, 6);
        final animales = await db.select(db.animales).get();
        final v1 = animales.firstWhere((a) => a.numero == '10');
        final fotos = await db.select(db.fotosAnimal).get();
        expect(fotos, hasLength(2));
        // La foto del animal es la más nueva.
        expect(
          v1.fotoPath,
          fotos.firstWhere((f) => f.fecha == '2026-11-01').ruta,
        );
        expect(await db.select(db.fotosLocales).get(), hasLength(2));
        expect(await db.select(db.fotosPorSubir).get(), hasLength(2));
        final plata = await db.select(db.eventosPlata).getSingle();
        expect(plata.montoCentavos, 680000);
        expect(plata.detalle, 'Venta de ganado · 17 Bs/kg');

        final cola = await db.select(db.colaPorSubir).get();
        int en(String tabla) => cola.where((c) => c.tabla == tabla).length;
        expect(en('marcas'), 2); // la de la finca y la nueva
        expect(en('animales'), 2);
        expect(en('fotos_animal'), 2);
        expect(en('eventos'), 2); // peso y venta
        expect(en('eventos_plata'), 1);
        expect(en('fincas'), greaterThanOrEqualTo(2)); // creada y destete
      },
    );

    test('si una identificación ya está, no se carga nada', () async {
      final marcas = await FincasRepositorio(db).verMarcas(finca.id).first;
      final ez = marcas.single;
      Animal vaca(String id) => Animal(
        id: id,
        fincaId: finca.id,
        marcaId: ez.id,
        numero: '157',
        sexo: Sexo.hembra,
        categoriaAlRegistrar: Categoria.vaca,
        fechaRegistro: hoy,
        origen: OrigenAnimal.cargado,
      );
      final repo = CargaRepositorio(db);
      await repo.cargar(finca.id, PlanCarga(animales: [vaca('a1')]));
      await expectLater(
        repo.cargar(
          finca.id,
          PlanCarga(
            lotes: [Lote(id: 'l9', fincaId: finca.id, nombre: 'Nuevo')],
            animales: [vaca('a2')],
          ),
        ),
        throwsA(isA<NoSePuedeGuardar>()),
      );
      expect(await db.select(db.animales).get(), hasLength(1));
      expect(
        (await db.select(db.lotes).get()).map((l) => l.nombre),
        isNot(contains('Nuevo')),
      );
    });
  });
}

/// UUID v4 simple para la prueba (el repositorio usa el paquete uuid).
class Uuid4 {
  const Uuid4();
  static var _n = 0;
  String v4() {
    _n++;
    final h = _n.toRadixString(16).padLeft(12, '0');
    return '00000000-0000-4000-8000-$h';
  }
}
