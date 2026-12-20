import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

import 'ayudas.dart';

Categoria cat(Animal a, [List<Evento> eventos = const []]) =>
    categoriaDe(a, v(eventos), hoy, reglas);

void main() {
  group('categoría de hembras', () {
    test('ternera hasta la edad de destete', () {
      final a = animal(registro: Categoria.ternera, nace: dia(2026, 6, 1));
      expect(cat(a), Categoria.ternera);
    });

    test('vaquilla al cumplir 8 meses aunque nadie anote el destete', () {
      final a = animal(registro: Categoria.ternera, nace: dia(2026, 4, 20));
      expect(cat(a), Categoria.vaquilla);
    });

    test('vaquilla con destete antes de la edad', () {
      final a = animal(registro: Categoria.ternera, nace: dia(2026, 6, 1));
      expect(
        cat(a, [ev(const DatosDestete(peso: 150), dia(2026, 12, 1))]),
        Categoria.vaquilla,
      );
    });

    test('vaca con un parto, aunque se haya registrado como ternera', () {
      final a = animal(registro: Categoria.ternera, nace: dia(2024, 1, 1));
      expect(cat(a, [ev(const DatosParto(), dia(2026, 5, 1))]), Categoria.vaca);
    });

    test('nunca retrocede: vaca sin partos sigue siendo vaca', () {
      expect(cat(animal()), Categoria.vaca);
    });

    test('vaquilla joven registrada como vaquilla no vuelve a ternera', () {
      final a = animal(registro: Categoria.vaquilla, nace: dia(2026, 10, 1));
      expect(cat(a), Categoria.vaquilla);
    });

    test('un parto anulado no la hace vaca', () {
      final a = animal(registro: Categoria.vaquilla, nace: dia(2024, 1, 1));
      final parto = ev(const DatosParto(), dia(2026, 5, 1));
      expect(
        cat(a, [parto, anular(parto, dia(2026, 5, 2))]),
        Categoria.vaquilla,
      );
    });
  });

  group('categoría de machos', () {
    Animal macho({Categoria registro = Categoria.ternero, DateTime? nace}) =>
        animal(sexo: Sexo.macho, registro: registro, nace: nace);

    test('ternero, torete por edad y por destete', () {
      expect(cat(macho(nace: dia(2026, 6, 1))), Categoria.ternero);
      expect(cat(macho(nace: dia(2026, 3, 1))), Categoria.torete);
      expect(
        cat(macho(nace: dia(2026, 6, 1)), [
          ev(const DatosDestete(), dia(2026, 12, 1)),
        ]),
        Categoria.torete,
      );
    });

    test('toro con reproductor, novillo con castración', () {
      final t = macho(nace: dia(2024, 1, 1));
      expect(cat(t, [ev(const DatosReproductor(), hoy)]), Categoria.toro);
      expect(cat(t, [ev(const DatosCastracion(), hoy)]), Categoria.novillo);
    });

    test('castrar gana sobre reproductor', () {
      final t = macho(nace: dia(2024, 1, 1));
      expect(
        cat(t, [
          ev(const DatosReproductor(), dia(2026, 1, 1)),
          ev(const DatosCastracion(), dia(2026, 6, 1)),
        ]),
        Categoria.novillo,
      );
      expect(
        cat(macho(registro: Categoria.novillo), [
          ev(const DatosReproductor(), hoy),
        ]),
        Categoria.novillo,
      );
    });

    test('registrados como toro o torete se quedan', () {
      expect(cat(macho(registro: Categoria.toro)), Categoria.toro);
      expect(
        cat(macho(registro: Categoria.torete, nace: dia(2026, 10, 1))),
        Categoria.torete,
      );
    });

    test('categoría de hembra en un macho se lee por su nivel', () {
      expect(cat(macho(registro: Categoria.vaca)), Categoria.toro);
    });
  });

  group('sin fecha de nacimiento', () {
    test(
      'ternero: se estima la mitad de la edad de destete al registrarse',
      () {
        final a = animal(
          sexo: Sexo.macho,
          registro: Categoria.ternero,
          registrado: dia(2026, 6, 1),
        );
        // 8 meses / 2 = 122 días antes del registro.
        expect(nacimientoParaCalcular(a, reglas), dia(2026, 1, 30));
        expect(
          categoriaDe(a, const [], dia(2026, 7, 1), reglas),
          Categoria.ternero,
        );
        expect(categoriaDe(a, const [], hoy, reglas), Categoria.torete);
      },
    );

    test('vaquilla o torete: 15 meses al registrarse', () {
      final a = animal(registro: Categoria.vaquilla, registrado: hoy);
      expect(nacimientoParaCalcular(a, reglas), dia(2025, 9, 20));
    });

    test('adultos: no se sabe', () {
      expect(nacimientoParaCalcular(animal(), reglas), isNull);
      expect(cumplioMeses(animal(), 8, hoy, reglas), isFalse);
    });
  });

  group('edad', () {
    String texto(Animal a) => edadDe(a, hoy, reglas).texto(a.sexo);

    test('con fecha exacta', () {
      expect(texto(animal(nace: dia(2026, 7, 20))), '5 meses');
      expect(texto(animal(nace: dia(2026, 11, 20))), '1 mes');
      expect(texto(animal(nace: dia(2025, 12, 20))), '1 año');
      expect(texto(animal(nace: dia(2025, 11, 20))), '1 año y 1 mes');
      expect(texto(animal(nace: dia(2025, 9, 20))), '1 año y 3 meses');
      expect(texto(animal(nace: dia(2020, 12, 1))), '6 años');
    });

    test('recién nacidos y días', () {
      expect(texto(animal(nace: dia(2026, 12, 10))), '10 días');
      expect(texto(animal(nace: dia(2026, 12, 19))), '1 día');
      expect(texto(animal(nace: hoy)), 'recién nacida');
      expect(texto(animal(sexo: Sexo.macho, nace: hoy)), 'recién nacido');
    });

    test('fecha de nacimiento en el futuro cuenta como recién nacido', () {
      final e = edadDe(animal(nace: dia(2026, 12, 25)), hoy, reglas);
      expect(e.dias, 0);
      expect(e.meses, 0);
    });

    test('aproximada: "unos 3 años"', () {
      expect(
        texto(animal(nace: dia(2023, 12, 20), aprox: true)),
        'unos 3 años',
      );
      expect(texto(animal(nace: dia(2026, 7, 1), aprox: true)), 'unos 5 meses');
      expect(
        texto(animal(nace: dia(2026, 12, 10), aprox: true)),
        'menos de un mes',
      );
      expect(
        edadDe(
          animal(nace: dia(2023, 1, 1), aprox: true),
          hoy,
          reglas,
        ).precision,
        PrecisionEdad.aproximada,
      );
    });

    test('estimada por la categoría al registrar', () {
      final a = animal(registro: Categoria.vaquilla, registrado: hoy);
      final e = edadDe(a, hoy, reglas);
      expect(e.precision, PrecisionEdad.estimada);
      expect(e.seSabe, isTrue);
      expect(e.texto(Sexo.hembra), 'unos 15 meses');
    });

    test('adulto sin fecha', () {
      final e = edadDe(animal(), hoy, reglas);
      expect(e.seSabe, isFalse);
      expect(e.nacimiento, isNull);
      expect(e.texto(Sexo.hembra), 'adulta');
      expect(e.texto(Sexo.macho), 'adulto');
    });
  });
}
