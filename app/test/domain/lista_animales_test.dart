import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/domain/domain.dart';

import 'ayudas.dart';

const ez = Marca(id: 'm1', fincaId: 'f1', sigla: 'EZ', duenoNombre: 'Ernesto');
const cz = Marca(id: 'm2', fincaId: 'f1', sigla: 'CZ', duenoNombre: 'Carmen');
const lote1 = Lote(id: 'l1', fincaId: 'f1', nombre: 'Lote 1');
const lote2 = Lote(id: 'l2', fincaId: 'f1', nombre: 'Lote 2');

Animal conDatos(
  Animal a, {
  String? numero,
  String? nombre,
  String? arete,
  String? madre,
}) => Animal(
  id: a.id,
  fincaId: a.fincaId,
  marcaId: a.marcaId,
  sexo: a.sexo,
  categoriaAlRegistrar: a.categoriaAlRegistrar,
  fechaRegistro: a.fechaRegistro,
  origen: a.origen,
  fechaNacimiento: a.fechaNacimiento,
  loteInicialId: a.loteInicialId,
  numero: numero,
  nombre: nombre,
  arete: arete,
  madreId: madre ?? a.madreId,
);

AnimalCalculado calc(Animal a, [List<Evento> eventos = const []]) =>
    calcularAnimal(a, eventos, hoy: hoy, reglas: reglas);

void main() {
  // Pinta: vaca preñada, pare el 14 mar (servicio 4 jun + 283 días).
  final pinta = conDatos(
    animal(id: 'pinta', nace: dia(2020, 10, 1), lote: 'l2'),
    numero: '157',
    nombre: 'Pinta',
    arete: '0457',
  );
  final eventosPinta = [
    ev(const DatosServicio(), dia(2026, 6, 4), animal: 'pinta'),
    ev(prenada(), dia(2026, 9, 1), animal: 'pinta'),
  ];
  final mil = conDatos(
    animal(id: 'mil', nace: dia(2019, 1, 1), lote: 'l1'),
    numero: '1157',
    nombre: 'Lucera',
  );
  final canela = conDatos(
    animal(id: 'canela', nace: dia(2018, 1, 1), marca: 'm2', lote: 'l1'),
    numero: '088',
    nombre: 'Canela',
  );
  final eventosCanela = [ev(vacia, dia(2026, 7, 1), animal: 'canela')];
  final cria = conDatos(
    animal(
      id: 'cria',
      sexo: Sexo.macho,
      registro: Categoria.ternero,
      nace: dia(2026, 9, 1),
      origen: OrigenAnimal.nacido,
      lote: 'l2',
    ),
    madre: 'pinta',
  );
  final toro = conDatos(
    animal(
      id: 'toro',
      sexo: Sexo.macho,
      registro: Categoria.toro,
      nace: dia(2021, 1, 1),
    ),
    numero: '004',
    nombre: 'Bravo',
  );
  final vendida = conDatos(
    animal(id: 'vendida', nace: dia(2017, 1, 1)),
    numero: '050',
  );
  final eventosVendida = [
    ev(const DatosVenta(), dia(2026, 3, 3), animal: 'vendida'),
  ];

  final calculados = [
    calc(vendida, eventosVendida),
    calc(mil),
    calc(cria),
    calc(canela, eventosCanela),
    calc(toro),
    calc(pinta, eventosPinta),
  ];
  final filas = armarFilas(
    calculados,
    marcas: const [ez, cz],
    lotes: const [lote1, lote2],
  );
  List<String> ids(FiltrosLista f) => [
    for (final x in filtrarFilas(filas, f)) x.id,
  ];

  group('Mis animales', () {
    test('orden: por número, las crías sin número al final', () {
      expect(
        [for (final f in filas) f.id],
        ['toro', 'vendida', 'canela', 'pinta', 'mil', 'cria'],
      );
    });

    test('buscar "157" encuentra a Pinta primero, y "1157" después', () {
      expect(ids(const FiltrosLista(buscado: '157')), ['pinta', 'mil']);
      expect(ids(const FiltrosLista(buscado: 'EZ 157')), ['pinta']);
      expect(ids(const FiltrosLista(buscado: '0457')), ['pinta']);
      expect(ids(const FiltrosLista(buscado: 'pin')), ['pinta']);
      expect(ids(const FiltrosLista(buscado: 'lúcera')), ['mil']);
      expect(ids(const FiltrosLista(buscado: 'xyz')), isEmpty);
    });

    test('los que ya no están solo salen con "Ya no están"', () {
      expect(ids(const FiltrosLista()), isNot(contains('vendida')));
      expect(ids(const FiltrosLista(filtro: FiltroAnimales.yaNoEstan)), [
        'vendida',
      ]);
    });

    test('chips por tipo y estado', () {
      List<String> con(FiltroAnimales f) => ids(FiltrosLista(filtro: f));
      expect(con(FiltroAnimales.vacas), ['canela', 'pinta', 'mil']);
      expect(con(FiltroAnimales.terneros), ['cria']);
      expect(con(FiltroAnimales.toros), ['toro']);
      expect(con(FiltroAnimales.prenadas), ['pinta']);
      expect(con(FiltroAnimales.vacias), ['canela']);
      expect(con(FiltroAnimales.porParir), isEmpty);
      expect(FiltroAnimales.values.where((f) => f.principal).length, 5);
    });

    test('Preñadas incluye las por parir', () {
      final porParir = calcularAnimal(
        pinta,
        eventosPinta,
        hoy: dia(2027, 3, 1),
        reglas: reglas,
      );
      expect(porParir.reproductivo.estado, EstadoReproductivo.porParir);
      expect(FiltroAnimales.prenadas.deja(porParir), isTrue);
      expect(FiltroAnimales.porParir.deja(porParir), isTrue);
    });

    test('filtro por dueño y por lote', () {
      expect(ids(const FiltrosLista(marcaId: 'm2')), ['canela']);
      expect(ids(const FiltrosLista(loteId: 'l2')), ['pinta', 'cria']);
      expect(
        ids(const FiltrosLista(loteId: 'l1', filtro: FiltroAnimales.vacas)),
        ['canela', 'mil'],
      );
      expect(contarPorMarca(filas), {'m1': 4, 'm2': 1});
    });

    test('nombres y detalle de cada fila', () {
      final porId = {for (final f in filas) f.id: f};
      expect(porId['cria']!.nombre, 'Ternero de la 157');
      expect(porId['cria']!.numeroTexto, '—');
      expect(porId['vendida']!.nombre, 'Sin nombre');
      expect(porId['pinta']!.detalle, 'Vaca · Arete 0457');
      expect(porId['toro']!.detalle, 'Toro · 5 años');
      expect(porId['pinta']!.lote?.nombre, 'Lote 2');
    });

    test('píldoras según 04-reglas', () {
      final porId = {for (final f in filas) f.id: f.pildora};
      expect(porId['pinta'], const PildoraEstado('Preñada', TonoEstado.verde));
      expect(porId['canela'], const PildoraEstado('Vacía', TonoEstado.rojo));
      expect(porId['cria'], const PildoraEstado('Al pie', TonoEstado.gris));
      expect(porId['toro'], const PildoraEstado('Activo', TonoEstado.gris));
      expect(porId['mil'], isNull);
      expect(porId['vendida'], const PildoraEstado('Vendida', TonoEstado.gris));
    });

    test('mover de lote deja fuera a los que ya están en ese lote', () {
      expect(paraMover(filas, {'pinta', 'canela', 'cria'}, 'l2'), ['canela']);
    });

    test('planilla para Excel con encabezado y lo que se ve', () {
      final visibles = filtrarFilas(
        filas,
        const FiltrosLista(filtro: FiltroAnimales.prenadas),
      );
      final hoja = planillaAnimales(visibles);
      expect(hoja.first.first, 'Identificación');
      expect(hoja, hasLength(2));
      expect(hoja[1].take(6), [
        'EZ',
        '157',
        'Ernesto',
        '0457',
        'Pinta',
        'Vaca',
      ]);
      expect(hoja[1].last, 'Preñada');
    });
  });

  group('Ficha', () {
    test('título: nombre, "Marca 157" o "Ternero de la 157"', () {
      expect(tituloFicha(pinta), 'Pinta');
      expect(tituloFicha(vendida), 'Identificación 050');
      expect(tituloFicha(cria, madre: pinta), 'Ternero de la 157');
      expect(tituloFicha(cria), 'Ternero sin marcar');
    });

    test('estado grande', () {
      expect(
        estadoGrande(calc(pinta, eventosPinta))?.texto,
        'Preñada · pare aprox. 14 mar',
      );
      expect(
        estadoGrande(calc(canela, eventosCanela))?.texto,
        'Vacía hace 5 meses',
      );
      expect(estadoGrande(calc(cria), madre: pinta)?.texto, 'Al pie de la 157');
      expect(
        estadoGrande(calc(vendida, eventosVendida))?.texto,
        'Vendida · 03 mar',
      );
      expect(estadoGrande(calc(mil)), isNull);
    });

    test('hace cuánto', () {
      expect(haceCuanto(dia(2026, 12, 20), hoy), 'hoy');
      expect(haceCuanto(dia(2026, 12, 19), hoy), 'hace 1 día');
      expect(haceCuanto(dia(2026, 11, 20), hoy), 'hace 1 mes');
    });

    test('su historia: del más nuevo al más viejo, anulados marcados', () {
      final pesaje = ev(const DatosPesaje(kg: 420), dia(2026, 6, 20));
      final mal = ev(const DatosPesaje(kg: 42), dia(2026, 6, 21));
      final mov = ev(
        const DatosMovimiento(loteNuevoId: 'l3'),
        dia(2026, 12, 19),
      );
      final servicio = ev(
        const DatosServicio(forma: FormaServicio.monta, toroId: 'toro'),
        dia(2026, 4, 4),
      );
      final lineas = historiaDe(
        animal(),
        [pesaje, mal, mov, servicio],
        anulados: {mal.id},
        nombres: const NombresHistoria(
          lotes: {'l3': 'Lote 3'},
          animales: {'toro': 'Bravo (marca 004)'},
        ),
      );
      expect(
        [for (final l in lineas) l.titulo],
        ['Pasó al Lote 3', 'Pesaje', 'Pesaje', 'Servicio', 'Se cargó en Muuva'],
      );
      expect(lineas[1].anulado, isTrue);
      expect(lineas[2].detalle, '420 kg');
      expect(
        lineas[3].detalle,
        'Monta natural · con el toro Bravo (marca 004)',
      );
      expect(fechaCorta(lineas.first.fecha), '19 dic');
    });

    test('la cría empieza con "Nació" y el nombre de la madre', () {
      final lineas = historiaDe(cria, const [], anulados: {}, madre: pinta);
      expect(lineas.single.titulo, 'Nació');
      expect(lineas.single.detalle, 'Hijo de la 157');
    });

    test('textos de los eventos', () {
      expect(
        textoDeEvento(
          const DatosPrenez(
            resultado: ResultadoPrenez.prenada,
            meses: 3,
            reviso: 'Dr. Pérez',
          ),
        ),
        ('Está preñada', 'de 3 meses · Revisó: Dr. Pérez'),
      );
      expect(textoDeEvento(vacia).$1, 'Revisión: no está preñada');
      expect(textoDeEvento(const DatosVacuna(producto: 'aftosa')), (
        'Vacuna aftosa',
        '',
      ));
      expect(textoDeEvento(const DatosParto(sexo: Sexo.macho, pesoNacer: 32)), (
        'Parió',
        'Ternero macho · 32 kg al nacer',
      ));
      expect(
        textoDeEvento(const DatosBaja(causa: CausaBaja.noAparece)).$1,
        'No aparece',
      );
      expect(textoKilos(182.5), '182,5 kg');
      expect(fechaCorta(dia(2025, 6, 10), hoy: hoy), '10 jun 2025');
    });

    test('editar datos limpia los vacíos', () {
      final e = pinta.conDatos(
        numero: ' 157 ',
        nombre: ' Pintita ',
        arete: '',
        raza: 'Nelore',
        tieneSena: true,
        fierroPuesto: true,
      );
      expect(e.nombre, 'Pintita');
      expect(e.arete, isNull);
      expect(e.raza, 'Nelore');
      expect(e.tieneSena, isTrue);
      expect(e.fierroPuesto, isTrue);
      expect(e.numero, '157');
      expect(
        pinta
            .conDatos(
              numero: '',
              nombre: null,
              arete: null,
              raza: null,
              tieneSena: null,
              fierroPuesto: null,
            )
            .numero,
        isNull,
      );
    });
  });
}
