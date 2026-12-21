import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

import 'ayudas.dart';

void main() {
  test('Pinta: vaca por parir, en el Lote 2, con su último peso', () {
    final pinta = animal(id: 'pinta', nace: dia(2020, 10, 1), lote: 'l1');
    final c = calcularAnimal(
      pinta,
      [
        ev(
          const DatosMovimiento(loteNuevoId: 'l2'),
          dia(2026, 2, 1),
          animal: 'pinta',
        ),
        ev(const DatosPesaje(kg: 400), dia(2026, 9, 1), animal: 'pinta'),
        ev(const DatosPesaje(kg: 420), dia(2026, 11, 1), animal: 'pinta'),
        ev(const DatosServicio(), dia(2026, 4, 4), animal: 'pinta'),
        ev(prenada(), dia(2026, 7, 1), animal: 'pinta'),
        // Anotado con fecha futura: todavía no cuenta.
        ev(const DatosVenta(), dia(2027, 3, 1), animal: 'pinta'),
      ],
      hoy: hoy,
      reglas: reglas,
    );
    expect(c.id, 'pinta');
    expect(c.categoria, Categoria.vaca);
    expect(c.edad.texto(Sexo.hembra), '6 años');
    expect(c.enFinca.estado, EstadoEnFinca.enLaFinca);
    expect(c.reproductivo.estado, EstadoReproductivo.porParir);
    expect(c.reproductivo.fechaProbableParto, dia(2027, 1, 12));
    expect(c.loteId, 'l2');
    expect(c.ultimoPeso?.kg, 420);
    expect(c.gananciaDiaria, closeTo(20 / 61, 0.0001));
    expect(c.unidadAnimal, closeTo(420 / 450, 0.0001));
    expect(c.paraRevisar, isFalse);
    expect(c.vigentes, hasLength(5));
  });

  test('madre desconocida y sin eventos', () {
    final c = calcularAnimal(
      animal(id: 'x', registro: Categoria.ternera, nace: dia(2026, 9, 1)),
      const [],
      hoy: hoy,
      reglas: reglas,
    );
    expect(c.animal.madreId, isNull);
    expect(c.categoria, Categoria.ternera);
    expect(c.ultimoPeso, isNull);
    expect(c.unidadAnimal, 0.3);
  });

  test('calcularRebano reparte los eventos por animal', () {
    final rebano = calcularRebano(
      [animal(id: 'a'), animal(id: 'b')],
      [
        ev(const DatosPesaje(kg: 400), hoy, animal: 'a'),
        ev(const DatosPesaje(kg: 500), hoy, animal: 'b'),
        Evento(
          id: 'lluvia',
          fincaId: 'f1',
          fecha: hoy,
          datos: const DatosOtro('lluvia', {'mm': 20}),
          creadoPor: 'u1',
          creadoEn: DateTime.utc(2026),
        ),
      ],
      hoy: hoy,
      reglas: reglas,
    );
    expect(rebano.map((a) => a.ultimoPeso?.kg), [400, 500]);
  });
}
