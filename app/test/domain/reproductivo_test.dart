import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

import 'ayudas.dart';

SituacionReproductiva rep(Animal a, List<Evento> eventos) {
  final vig = v(eventos);
  return situacionReproductiva(
    a,
    categoriaDe(a, vig, hoy, reglas),
    vig,
    hoy,
    reglas,
  );
}

void main() {
  final vaca = animal();

  test('terneras y machos no tienen estado reproductivo', () {
    expect(
      rep(
        animal(registro: Categoria.ternera, nace: dia(2026, 8, 1)),
        [],
      ).estado,
      EstadoReproductivo.sinDatos,
    );
    expect(
      rep(animal(sexo: Sexo.macho, registro: Categoria.toro), []).estado,
      EstadoReproductivo.sinDatos,
    );
  });

  test('servicio + tacto preñada: parto 283 días después del servicio', () {
    final s = rep(vaca, [
      ev(const DatosServicio(forma: FormaServicio.monta), dia(2026, 3, 15)),
      ev(prenada(), dia(2026, 6, 1)),
    ]);
    expect(s.fechaProbableParto, dia(2026, 12, 23));
    expect(s.estado, EstadoReproductivo.porParir);
    expect(s.estaPrenada, isTrue);
    expect(s.desde, dia(2026, 6, 1));
  });

  test('solo tacto con meses: tacto + (283 − meses × 30,4) días', () {
    final s = rep(vaca, [ev(prenada(meses: 4), dia(2026, 9, 1))]);
    expect(s.fechaProbableParto, dia(2027, 2, 9));
    expect(s.estado, EstadoReproductivo.prenada);
  });

  test('preñada sin meses ni servicio: fecha sin calcular', () {
    final s = rep(vaca, [ev(prenada(), dia(2026, 10, 1))]);
    expect(s.estado, EstadoReproductivo.prenada);
    expect(s.fechaProbableParto, isNull);
  });

  test('un servicio de antes del último parto no cuenta', () {
    final s = rep(vaca, [
      ev(const DatosServicio(), dia(2025, 1, 1)),
      ev(const DatosParto(), dia(2025, 10, 10)),
      ev(prenada(meses: 2), dia(2026, 11, 1)),
    ]);
    expect(s.fechaProbableParto, sumarDias(dia(2026, 11, 1), 222));
    expect(s.ultimoParto, dia(2025, 10, 10));
  });

  test('parto atrasado sigue "Por parir"', () {
    final s = rep(vaca, [
      ev(const DatosServicio(), sumarDias(hoy, -290)),
      ev(prenada(), sumarDias(hoy, -200)),
    ]);
    expect(s.estado, EstadoReproductivo.porParir);
  });

  test('tacto vacía', () {
    final s = rep(vaca, [ev(vacia, dia(2026, 11, 1))]);
    expect(s.estado, EstadoReproductivo.vacia);
    expect(s.desde, dia(2026, 11, 1));
  });

  test('el último tacto manda', () {
    expect(
      rep(vaca, [
        ev(vacia, dia(2026, 9, 1)),
        ev(prenada(), dia(2026, 11, 1)),
      ]).estado,
      EstadoReproductivo.prenada,
    );
  });

  test('parto sin prenez registrada: recién parida', () {
    final s = rep(vaca, [ev(const DatosParto(), dia(2026, 12, 1))]);
    expect(s.estado, EstadoReproductivo.recienParida);
    expect(s.ultimoParto, dia(2026, 12, 1));
  });

  test('una prenez de antes del parto ya no cuenta', () {
    expect(
      rep(vaca, [
        ev(prenada(meses: 3), dia(2026, 4, 1)),
        ev(const DatosParto(), dia(2026, 11, 1)),
      ]).estado,
      EstadoReproductivo.recienParida,
    );
  });

  test('entre 60 días y 4 meses después del parto: sin datos', () {
    final s = rep(vaca, [ev(const DatosParto(), dia(2026, 9, 20))]);
    expect(s.estado, EstadoReproductivo.sinDatos);
    expect(s.ultimoParto, dia(2026, 9, 20));
  });

  test('vaca con parto hace más de 4 meses y sin prenez: vacía', () {
    final s = rep(vaca, [ev(const DatosParto(), dia(2026, 7, 1))]);
    expect(s.estado, EstadoReproductivo.vacia);
    expect(s.desde, dia(2026, 7, 1));
  });

  test('vaquilla preñada', () {
    final vaquilla = animal(
      registro: Categoria.vaquilla,
      nace: dia(2024, 6, 1),
    );
    expect(
      rep(vaquilla, [ev(prenada(), dia(2026, 11, 1))]).estado,
      EstadoReproductivo.prenada,
    );
    expect(rep(vaquilla, []).estado, EstadoReproductivo.sinDatos);
  });

  test('un tacto anulado no cuenta', () {
    final tacto = ev(prenada(), dia(2026, 11, 1));
    expect(
      rep(vaca, [tacto, anular(tacto, dia(2026, 11, 2))]).estado,
      EstadoReproductivo.sinDatos,
    );
  });

  group('vacas para revisar (más de 14 meses sin parir)', () {
    bool revisar(Animal a, List<Evento> eventos) {
      final vig = v(eventos);
      final c = categoriaDe(a, vig, hoy, reglas);
      return esVacaParaRevisar(
        a,
        c,
        situacionReproductiva(a, c, vig, hoy, reglas),
        hoy,
        reglas,
      );
    }

    test('vaca con último parto hace 15 meses', () {
      expect(revisar(vaca, [ev(const DatosParto(), dia(2025, 9, 1))]), isTrue);
      expect(
        revisar(vaca, [
          ev(const DatosParto(), dia(2025, 9, 1)),
          ev(prenada(), dia(2026, 11, 1)),
        ]),
        isFalse,
      );
    });

    test('vaca cargada sin partos: se cuenta desde el registro', () {
      expect(revisar(animal(registrado: dia(2025, 1, 1)), []), isTrue);
      expect(revisar(animal(registrado: dia(2026, 6, 1)), []), isFalse);
    });

    test('vaquilla: desde que cumplió la edad adulta', () {
      expect(
        revisar(
          animal(registro: Categoria.vaquilla, nace: dia(2023, 9, 1)),
          [],
        ),
        isTrue,
      );
      expect(
        revisar(
          animal(registro: Categoria.vaquilla, nace: dia(2024, 6, 1)),
          [],
        ),
        isFalse,
      );
    });

    test('terneras nunca', () {
      expect(
        revisar(animal(registro: Categoria.ternera, nace: dia(2026, 8, 1)), []),
        isFalse,
      );
    });
  });

  group('servida y malparida', () {
    test('servicio sin tacto después: servida', () {
      final s = rep(vaca, [
        ev(const DatosServicio(forma: FormaServicio.iatf), dia(2026, 12, 18)),
      ]);
      expect(s.estado, EstadoReproductivo.servida);
      expect(s.desde, dia(2026, 12, 18));
    });

    test('un tacto después del servicio manda', () {
      final s = rep(vaca, [
        ev(const DatosServicio(), dia(2026, 8, 1)),
        ev(vacia, dia(2026, 10, 1)),
      ]);
      expect(s.estado, EstadoReproductivo.vacia);
    });

    test('un servicio de hace más de una gestación ya no es servida', () {
      final s = rep(vaca, [ev(const DatosServicio(), dia(2025, 1, 10))]);
      expect(s.estado, isNot(EstadoReproductivo.servida));
    });

    test('malparió: vacía desde el aborto; un servicio después, servida', () {
      final aborto = ev(const DatosAborto(), dia(2026, 10, 13));
      final prenez = ev(prenada(), dia(2026, 8, 1));
      final s = rep(vaca, [prenez, aborto]);
      expect(s.estado, EstadoReproductivo.vacia);
      expect(s.desde, dia(2026, 10, 13));
      expect(
        rep(vaca, [
          prenez,
          aborto,
          ev(const DatosServicio(), dia(2026, 12, 1)),
        ]).estado,
        EstadoReproductivo.servida,
      );
    });
  });
}
