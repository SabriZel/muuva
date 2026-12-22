import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/domain/domain.dart';

import 'ayudas.dart';

AnimalCalculado _calc(Animal a, [List<Evento> eventos = const []]) =>
    calcularAnimal(a, eventos, hoy: hoy, reglas: reglas);

void main() {
  group('a quién se puede elegir', () {
    final vaca = _calc(animal(id: 'v'));
    final toro = _calc(
      animal(id: 't', sexo: Sexo.macho, registro: Categoria.toro),
    );
    final ternero = _calc(
      animal(
        id: 'c',
        sexo: Sexo.macho,
        registro: Categoria.ternero,
        nace: dia(2026, 3, 1),
        registrado: dia(2026, 3, 1),
      ),
    );
    final vendida = _calc(animal(id: 'x'), [
      ev(const DatosVenta(), dia(2026, 11, 1), animal: 'x'),
    ]);

    test('parto y preñez: solo hembras grandes en la finca', () {
      expect(sePuedeElegir(QueAnotar.parto, vaca), isTrue);
      expect(sePuedeElegir(QueAnotar.parto, toro), isFalse);
      expect(sePuedeElegir(QueAnotar.prenez, ternero), isFalse);
      expect(sePuedeElegir(QueAnotar.parto, vendida), isFalse);
    });

    test('destete: crías sin destete; "todos los de 8 meses"', () {
      expect(sePuedeElegir(QueAnotar.destete, ternero), isTrue);
      expect(sePuedeElegir(QueAnotar.destete, vaca), isFalse);
      final destetado = _calc(
        animal(
          id: 'c',
          sexo: Sexo.macho,
          registro: Categoria.ternero,
          nace: dia(2026, 3, 1),
        ),
        [ev(const DatosDestete(), dia(2026, 11, 1), animal: 'c')],
      );
      expect(sePuedeElegir(QueAnotar.destete, destetado), isFalse);
      // Nació el 1 de marzo: el 20 de diciembre tiene 9 meses (destete 8).
      final chico = _calc(
        animal(id: 'ch', registro: Categoria.ternera, nace: dia(2026, 9, 1)),
      );
      expect(cumplieronDestete([ternero, chico, vaca], reglas), [ternero]);
    });

    test('vacuna, pesaje, venta y baja: cualquiera en la finca', () {
      for (final q in [
        QueAnotar.vacuna,
        QueAnotar.pesaje,
        QueAnotar.venta,
        QueAnotar.baja,
      ]) {
        expect(sePuedeElegir(q, toro), isTrue, reason: q.name);
        expect(sePuedeElegir(q, vendida), isFalse, reason: q.name);
      }
    });
  });

  test('¿Cuándo?: hoy, ayer u otro día', () {
    expect(fechaDe(Cuando.hoy, hoy: hoy), hoy);
    expect(fechaDe(Cuando.ayer, hoy: hoy), dia(2026, 12, 19));
    expect(
      fechaDe(Cuando.otroDia, hoy: hoy, otro: dia(2026, 12, 2)),
      dia(2026, 12, 2),
    );
  });

  test('montos como se escriben en Bolivia', () {
    expect(leerMonto(''), isNull);
    expect(leerMonto('1.250'), 125000);
    expect(leerMonto('1.250,50'), 125050);
    expect(leerMonto('Bs 800'), 80000);
    expect(leerMonto('1250.5'), 125050);
    expect(leerMonto('2.500.000'), 250000000);
    expect(() => leerMonto('mil'), throwsFormatException);
    expect(() => leerMonto('0'), throwsFormatException);
    expect(textoPlata(125000), 'Bs 1.250');
    expect(textoPlata(125050), 'Bs 1.250,50');
  });

  test('repartir suma justo el total', () {
    expect(repartir(1000, [1 / 3, 1 / 3, 1 / 3]), [333, 333, 334]);
    expect(partesPorPeso([300, 100]), [0.75, 0.25]);
    expect(partesPorPeso([300, null]), [0.5, 0.5]);
  });

  group('revisar lo anotado', () {
    final rebano = [
      _calc(animal(id: 'a'), [
        ev(const DatosPesaje(kg: 300), hoy, animal: 'a'),
      ]),
      _calc(animal(id: 'b'), [
        ev(const DatosPesaje(kg: 100), hoy, animal: 'b'),
      ]),
    ];
    RevisionAnotacion revisar(BorradorAnotacion b, {bool dueno = false}) =>
        revisarAnotacion(b, hoy: hoy, rebano: rebano, puedePlata: dueno);

    test('parto: vaca y sexo; arete, peso y nota opcionales', () {
      var r = revisar(BorradorAnotacion(que: QueAnotar.parto, fecha: hoy));
      expect(r.errores.keys, [CampoAnotar.animal, CampoAnotar.sexo]);
      r = revisar(
        BorradorAnotacion(
          que: QueAnotar.parto,
          fecha: hoy,
          animalIds: const ['a'],
          sexo: Sexo.hembra,
          peso: '32,5',
          areteCria: ' 0645 ',
        ),
      );
      final parto = r.guardar! as GuardarParto;
      expect(parto.madreId, 'a');
      expect(parto.pesoNacer, 32.5);
      expect(parto.areteCria, '0645');
      expect(parto.nota, isNull);
    });

    test('nunca una fecha futura', () {
      final r = revisar(
        BorradorAnotacion(
          que: QueAnotar.pesaje,
          fecha: dia(2026, 12, 21),
          animalIds: const ['a'],
          peso: '300',
        ),
      );
      expect(r.errores[CampoAnotar.fecha], MensajesAnotar.fechaFutura);
      expect(r.vale, isFalse);
    });

    test('vacuna a varios: el mismo dato; la próxima dosis va adelante', () {
      var r = revisar(
        BorradorAnotacion(
          que: QueAnotar.vacuna,
          fecha: hoy,
          animalIds: const ['a', 'b'],
          producto: 'Aftosa',
          proxima: dia(2027, 6, 20),
          loteId: 'l1',
        ),
      );
      final g = r.guardar! as GuardarEventos;
      expect(g.eventos.map((e) => e.animalId), ['a', 'b']);
      expect(g.loteId, 'l1');
      expect((g.eventos.first.datos as DatosVacuna).proxima, dia(2027, 6, 20));
      r = revisar(
        BorradorAnotacion(
          que: QueAnotar.vacuna,
          fecha: hoy,
          animalIds: const ['a'],
          proxima: dia(2026, 12, 1),
        ),
      );
      expect(r.errores.keys, [CampoAnotar.producto, CampoAnotar.proxima]);
    });

    test('pesaje: los kilos son obligatorios y razonables', () {
      expect(
        revisar(
          BorradorAnotacion(
            que: QueAnotar.pesaje,
            fecha: hoy,
            animalIds: const ['a'],
          ),
        ).errores[CampoAnotar.peso],
        MensajesAnotar.faltaPeso,
      );
      expect(
        revisar(
          BorradorAnotacion(
            que: QueAnotar.pesaje,
            fecha: hoy,
            animalIds: const ['a'],
            peso: '4200',
          ),
        ).errores[CampoAnotar.peso],
        MensajesAnotar.pesoRaro,
      );
    });

    test('preñez: meses solo si está preñada', () {
      final r = revisar(
        BorradorAnotacion(
          que: QueAnotar.prenez,
          fecha: hoy,
          animalIds: const ['a'],
          resultado: ResultadoPrenez.prenada,
          meses: '4',
          reviso: 'Dr. Rojas',
        ),
      );
      final d = (r.guardar! as GuardarEventos).eventos.single.datos;
      expect(d, isA<DatosPrenez>());
      expect((d as DatosPrenez).meses, 4);
      expect(d.reviso, 'Dr. Rojas');
    });

    test('venta de varios: peso y plata se reparten por su último peso', () {
      final r = revisar(
        BorradorAnotacion(
          que: QueAnotar.venta,
          fecha: hoy,
          animalIds: const ['a', 'b'],
          peso: '420',
          monto: '8.400',
          otraPersona: 'Feria',
        ),
        dueno: true,
      );
      final eventos = (r.guardar! as GuardarEventos).eventos;
      expect([for (final e in eventos) (e.datos as DatosVenta).kg], [315, 105]);
      expect([for (final e in eventos) e.montoCentavos], [630000, 210000]);
    });

    test('venta: sin ser dueño, el monto no se guarda', () {
      final r = revisar(
        BorradorAnotacion(
          que: QueAnotar.venta,
          fecha: hoy,
          animalIds: const ['a'],
          monto: '8.400',
        ),
      );
      expect(
        (r.guardar! as GuardarEventos).eventos.single.montoCentavos,
        isNull,
      );
    });

    test('baja: la causa es obligatoria', () {
      var r = revisar(
        BorradorAnotacion(
          que: QueAnotar.baja,
          fecha: hoy,
          animalIds: const ['a'],
        ),
      );
      expect(r.errores.keys, [CampoAnotar.causa]);
      r = revisar(
        BorradorAnotacion(
          que: QueAnotar.baja,
          fecha: hoy,
          animalIds: const ['a'],
          causa: CausaBaja.noAparece,
        ),
      );
      expect(
        (r.guardar! as GuardarEventos).eventos.single.datos,
        isA<DatosBaja>(),
      );
    });

    test('compra: no guarda acá, abre Agregar animal', () {
      final r = revisar(
        BorradorAnotacion(
          que: QueAnotar.compra,
          fecha: hoy,
          otraPersona: 'Feria de Montero',
        ),
      );
      expect((r.guardar! as CargarCompra).vendedor, 'Feria de Montero');
    });
  });

  group('qué va a pasar', () {
    String linea(BorradorAnotacion b) => queVaAPasar(b, reglas: reglas);

    test('textos del boceto', () {
      expect(
        linea(BorradorAnotacion(que: QueAnotar.parto, fecha: hoy)),
        'Se crea su ficha solita, unida a la madre.',
      );
      expect(
        linea(BorradorAnotacion(que: QueAnotar.venta, fecha: hoy)),
        'Sale del stock.',
      );
      expect(
        linea(
          BorradorAnotacion(
            que: QueAnotar.baja,
            fecha: hoy,
            causa: CausaBaja.noAparece,
          ),
        ),
        contains('"no aparece" 30 días'),
      );
    });

    test('preñada con meses: fecha probable de parto', () {
      expect(
        linea(
          BorradorAnotacion(
            que: QueAnotar.prenez,
            fecha: hoy,
            resultado: ResultadoPrenez.prenada,
            meses: '7',
          ),
        ),
        // 283 − 7 × 30,4 = 70 días después del 20 dic.
        'Queda Preñada. Pariría más o menos el 28 feb 2027.',
      );
    });

    test('aviso al guardar', () {
      expect(guardadoDe(QueAnotar.parto, 1), 'Parto guardado');
      expect(guardadoDe(QueAnotar.vacuna, 12), 'Vacuna guardada (12 animales)');
    });
  });

  group('deshacer un parto o una compra', () {
    final madre = animal(id: 'm');
    final cria = animal(
      id: 'c',
      registro: Categoria.ternera,
      nace: dia(2026, 12, 19),
      madre: 'm',
      origen: OrigenAnimal.nacido,
    );
    final parto = ev(
      const DatosParto(criaId: 'c', sexo: Sexo.hembra),
      dia(2026, 12, 19),
      animal: 'm',
    );

    test('la cría de un parto anulado ya no cuenta', () {
      expect(entradasDeshechas([madre, cria], [parto]), isEmpty);
      final deshacer = anular(parto, hoy);
      expect(entradasDeshechas([madre, cria], [parto, deshacer]), {'c'});
      final rebano = calcularRebano(
        [madre, cria],
        [parto, deshacer],
        hoy: hoy,
        reglas: reglas,
      );
      expect(rebano.map((a) => a.id), ['m']);
    });

    test('si se volvió a anotar con la cría (unir), sigue contando', () {
      final otro = ev(
        const DatosParto(criaId: 'c', sexo: Sexo.hembra),
        dia(2026, 12, 19),
        animal: 'm',
      );
      expect(
        entradasDeshechas([madre, cria], [parto, anular(parto, hoy), otro]),
        isEmpty,
      );
    });

    test('el animal comprado cuya compra se anuló ya no cuenta', () {
      final comprado = animal(id: 'k', origen: OrigenAnimal.comprado);
      final compra = ev(const DatosCompra(), hoy, animal: 'k');
      expect(entradasDeshechas([comprado], [compra]), isEmpty);
      expect(entradasDeshechas([comprado], [compra, anular(compra, hoy)]), {
        'k',
      });
      // Cargado sin evento de compra: nada que deshacer.
      expect(entradasDeshechas([comprado], const []), isEmpty);
    });
  });

  test('vender un animal en retiro avisa hasta cuándo', () {
    final rebano = calcularRebano(
      [animal(id: 'tratada'), animal(id: 'libre')],
      [
        ev(
          const DatosTratamiento(problema: 'Parásitos', diasRetiro: 35),
          sumarDias(hoy, -5),
          animal: 'tratada',
        ),
      ],
      hoy: hoy,
      reglas: reglas,
    );
    BorradorAnotacion venta(List<String> ids) =>
        BorradorAnotacion(que: QueAnotar.venta, fecha: hoy, animalIds: ids);
    expect(enRetiroAlVender(venta(['libre']), rebano), isNull);
    expect(enRetiroAlVender(venta(['tratada', 'libre']), rebano), (
      n: 1,
      hasta: sumarDias(hoy, 30),
    ));
    expect(
      queVaAPasar(venta(['tratada']), reglas: reglas, rebano: rebano),
      startsWith(
        'Está en retiro hasta el 19 ene 2027: todavía no conviene '
        'venderlo. Sale del stock.',
      ),
    );
  });
}
