import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

import 'ayudas.dart';

SituacionEnFinca estado(List<Evento> eventos) =>
    situacionEnFinca(v(eventos), hoy, reglas);

void main() {
  group('estado en la finca', () {
    test('sin eventos está en la finca', () {
      expect(estado([]).estado, EstadoEnFinca.enLaFinca);
      expect(EstadoEnFinca.enLaFinca.esta, isTrue);
    });

    test('vendido', () {
      final s = estado([ev(const DatosVenta(kg: 192), dia(2026, 11, 1))]);
      expect(s.estado, EstadoEnFinca.vendido);
      expect(s.desde, dia(2026, 11, 1));
      expect(s.estado.esta, isFalse);
    });

    test('murió', () {
      final s = estado([
        ev(const DatosBaja(causa: CausaBaja.enfermedad), dia(2026, 11, 1)),
      ]);
      expect(s.estado, EstadoEnFinca.murio);
      expect(s.causa, CausaBaja.enfermedad);
    });

    test('no aparece: aparte 30 días, después perdido', () {
      const noAparece = DatosBaja(causa: CausaBaja.noAparece);
      expect(
        estado([ev(noAparece, dia(2026, 12, 10))]).estado,
        EstadoEnFinca.noAparece,
      );
      expect(
        estado([ev(noAparece, dia(2026, 11, 20))]).estado,
        EstadoEnFinca.noAparece,
      );
      final perdido = estado([ev(noAparece, dia(2026, 11, 1))]);
      expect(perdido.estado, EstadoEnFinca.perdido);
      expect(perdido.causa, CausaBaja.noAparece);
    });

    test('apareció vuelve a la finca', () {
      expect(
        estado([
          ev(const DatosBaja(causa: CausaBaja.noAparece), dia(2026, 10, 1)),
          ev(const DatosAparecio(), dia(2026, 12, 1)),
        ]).estado,
        EstadoEnFinca.enLaFinca,
      );
    });

    test('"apareció" no revive a un animal muerto', () {
      expect(
        estado([
          ev(const DatosBaja(causa: CausaBaja.accidente), dia(2026, 10, 1)),
          ev(const DatosAparecio(), dia(2026, 12, 1)),
        ]).estado,
        EstadoEnFinca.murio,
      );
    });

    test('vendido y vuelto a comprar', () {
      expect(
        estado([
          ev(const DatosVenta(), dia(2025, 10, 1)),
          ev(const DatosCompra(kg: 250), dia(2026, 2, 1)),
        ]).estado,
        EstadoEnFinca.enLaFinca,
      );
    });

    test('una venta anulada no cuenta', () {
      final venta = ev(const DatosVenta(), dia(2026, 10, 1));
      expect(
        estado([venta, anular(venta, dia(2026, 10, 1))]).estado,
        EstadoEnFinca.enLaFinca,
      );
    });
  });

  group('lote y dueño', () {
    test('lote del último movimiento, o el inicial', () {
      final a = animal(lote: 'l1');
      expect(loteActualId(a, const []), 'l1');
      expect(
        loteActualId(
          a,
          v([
            ev(const DatosMovimiento(loteNuevoId: 'l2'), dia(2026, 1, 1)),
            ev(const DatosMovimiento(loteNuevoId: 'l3'), dia(2026, 6, 1)),
            ev(const DatosPesaje(kg: 400), dia(2026, 7, 1)),
          ]),
        ),
        'l3',
      );
    });

    test('el dueño sale de la marca; la cría hereda la de la madre', () {
      const marcas = [
        Marca(id: 'm1', fincaId: 'f1', sigla: 'EZ', duenoNombre: 'Ernesto'),
        Marca(id: 'm2', fincaId: 'f1', sigla: 'CZ', duenoNombre: 'Carmen'),
      ];
      final madre = animal(marca: 'm2');
      expect(marcaDe(madre, marcas)?.sigla, 'CZ');
      expect(duenoDe(madre, marcas), 'Carmen');
      expect(marcaParaCria(madre), 'm2');
      expect(duenoDe(animal(marca: 'mx'), marcas), isNull);
    });
  });

  group('pesos', () {
    test('salen de pesaje, destete, compra y venta', () {
      final pesos = pesosDe(
        v([
          ev(const DatosCompra(kg: 250), dia(2026, 1, 1)),
          ev(const DatosCompra(), dia(2026, 1, 2)),
          ev(const DatosDestete(peso: 260), dia(2026, 2, 1)),
          ev(const DatosVacuna(producto: 'Aftosa'), dia(2026, 3, 1)),
          ev(const DatosPesaje(kg: 300), dia(2026, 4, 1)),
          ev(const DatosVenta(kg: 320), dia(2026, 5, 1)),
        ]),
      );
      expect(pesos.map((p) => p.kg), [250, 260, 300, 320]);
      expect(pesos.map((p) => p.origen), [
        TipoEvento.compra,
        TipoEvento.destete,
        TipoEvento.pesaje,
        TipoEvento.venta,
      ]);
    });

    test('sin pesos: nada', () {
      expect(ultimoPeso(const []), isNull);
      expect(gananciaDiaria(const []), isNull);
    });

    test('dos pesajes el mismo día: vale el último anotado', () {
      final p = ultimoPeso(
        v([
          ev(const DatosPesaje(kg: 400), dia(2026, 12, 1)),
          ev(const DatosPesaje(kg: 404), dia(2026, 12, 1)),
        ]),
      );
      expect(p?.kg, 404);
      expect(p?.fecha, dia(2026, 12, 1));
    });

    test('ganancia diaria con 14 días o más', () {
      final g = gananciaDiaria(
        v([
          ev(const DatosPesaje(kg: 300), dia(2026, 10, 1)),
          ev(const DatosPesaje(kg: 330), dia(2026, 11, 15)),
        ]),
      );
      expect(g, closeTo(0.667, 0.001));
    });

    test('pesajes muy seguidos: compara con uno más viejo', () {
      final eventos = v([
        ev(const DatosPesaje(kg: 300), dia(2026, 10, 1)),
        ev(const DatosPesaje(kg: 320), dia(2026, 11, 5)),
        ev(const DatosPesaje(kg: 325), dia(2026, 11, 15)),
      ]);
      expect(gananciaDiaria(eventos), closeTo(25 / 45, 0.0001));
      expect(
        gananciaDiaria(
          v([
            ev(const DatosPesaje(kg: 300), dia(2026, 11, 5)),
            ev(const DatosPesaje(kg: 310), dia(2026, 11, 15)),
          ]),
        ),
        isNull,
      );
    });

    test('unidad animal por peso o por categoría', () {
      expect(unidadAnimal(Categoria.vaca, 450), 1.0);
      expect(unidadAnimal(Categoria.vaca, 0), 1.0);
      expect(unidadAnimal(Categoria.vaca, null), 1.0);
      expect(unidadAnimal(Categoria.toro, null), 1.3);
      expect(unidadAnimal(Categoria.vaquilla, null), 0.7);
      expect(unidadAnimal(Categoria.torete, null), 0.7);
      expect(unidadAnimal(Categoria.novillo, null), 0.7);
      expect(unidadAnimal(Categoria.ternero, null), 0.3);
      expect(unidadAnimal(Categoria.ternera, null), 0.3);
    });
  });
}
