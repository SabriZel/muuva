import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

import 'ayudas.dart';

/// Vaca preñada cuya fecha probable de parto cae [dias] días desde hoy.
List<Evento> paraParirEn(String id, int dias) => [
  ev(
    const DatosServicio(),
    sumarDias(hoy, dias - ReglasFinca.diasGestacion),
    animal: id,
  ),
  ev(prenada(), sumarDias(hoy, dias - 100), animal: id),
];

void main() {
  test('sin animales no hay avisos', () {
    expect(avisosDeHoy(const [], hoy, reglas), isEmpty);
  });

  test('la finca de prueba da los avisos en orden', () {
    final animales = <Animal>[
      animal(id: 'mora'),
      animal(id: 'gaviota'),
      animal(id: 'lucera'),
      animal(id: 'lejos'),
      animal(id: 'vendida'),
      animal(id: 'vacia'),
      animal(id: 'aftosa1'),
      animal(id: 'aftosa2'),
      animal(id: 'aftosa_al_dia'),
      animal(
        id: 'ternero',
        sexo: Sexo.macho,
        registro: Categoria.ternero,
        nace: dia(2026, 3, 1),
      ),
      animal(
        id: 'destetado',
        sexo: Sexo.macho,
        registro: Categoria.ternero,
        nace: dia(2026, 3, 1),
      ),
      animal(id: 'chica', registro: Categoria.ternera, nace: dia(2026, 8, 1)),
      animal(
        id: 'torete',
        sexo: Sexo.macho,
        registro: Categoria.torete,
        nace: dia(2024, 11, 1),
      ),
      animal(
        id: 'torete_joven',
        sexo: Sexo.macho,
        registro: Categoria.torete,
        nace: dia(2025, 6, 1),
      ),
      animal(id: 'perdida'),
      animal(id: 'perdida_vieja'),
    ];
    final eventos = <Evento>[
      ...paraParirEn('mora', 3),
      ...paraParirEn('gaviota', -7),
      ...paraParirEn('lucera', -20),
      ...paraParirEn('lejos', 10),
      ...paraParirEn('vendida', 2),
      ev(const DatosVenta(), dia(2026, 12, 1), animal: 'vendida'),
      ev(vacia, dia(2026, 11, 1), animal: 'vacia'),
      ev(
        DatosVacuna(producto: 'Aftosa', proxima: hoy),
        dia(2026, 6, 20),
        animal: 'aftosa1',
      ),
      ev(
        DatosVacuna(producto: 'aftosa ', proxima: dia(2026, 12, 25)),
        dia(2026, 6, 25),
        animal: 'aftosa2',
      ),
      ev(
        DatosVacuna(producto: 'Aftosa', proxima: dia(2026, 12, 1)),
        dia(2026, 6, 1),
        animal: 'aftosa_al_dia',
      ),
      ev(
        DatosVacuna(producto: 'Aftosa', proxima: dia(2027, 6, 1)),
        dia(2026, 12, 1),
        animal: 'aftosa_al_dia',
      ),
      ev(
        DatosVacuna(producto: 'Rabia', proxima: dia(2026, 12, 10)),
        dia(2025, 12, 10),
        animal: 'aftosa1',
      ),
      ev(const DatosVacuna(producto: 'Carbunco'), hoy, animal: 'aftosa1'),
      ev(const DatosDestete(peso: 180), dia(2026, 11, 1), animal: 'destetado'),
      ev(
        const DatosBaja(causa: CausaBaja.noAparece),
        dia(2026, 12, 15),
        animal: 'perdida',
      ),
      ev(
        const DatosBaja(causa: CausaBaja.noAparece),
        dia(2026, 10, 1),
        animal: 'perdida_vieja',
      ),
    ];

    final avisos = avisosDeHoy(
      calcularRebano(animales, eventos, hoy: hoy, reglas: reglas),
      hoy,
      reglas,
    );

    expect(avisos.map((a) => (a.tipo, a.urgencia, a.producto)), [
      (TipoAviso.porParir, Urgencia.atrasado, null),
      (TipoAviso.vacuna, Urgencia.atrasado, 'Rabia'),
      (TipoAviso.vacuna, Urgencia.hoy, 'Aftosa'),
      (TipoAviso.vacias, Urgencia.pendiente, null),
      (TipoAviso.destetar, Urgencia.pendiente, null),
      (TipoAviso.toretesParaDecidir, Urgencia.pendiente, null),
      (TipoAviso.noAparecen, Urgencia.pendiente, null),
    ]);

    final porParir = avisos[0];
    expect(porParir.animalIds, ['gaviota', 'mora']);
    expect(porParir.cantidad, 2);
    expect(porParir.fecha, sumarDias(hoy, -7));

    final aftosa = avisos[2];
    expect(aftosa.animalIds, ['aftosa1', 'aftosa2']);
    expect(aftosa.fecha, hoy);

    expect(avisos[3].animalIds, ['vacia']);
    expect(avisos[4].animalIds, ['ternero']);
    expect(avisos[5].animalIds, ['torete']);
    expect(avisos[6].animalIds, ['perdida']);
  });

  test('parto dentro de la semana es "esta semana"', () {
    final avisos = avisosDeHoy(
      calcularRebano(
        [animal(id: 'mora')],
        paraParirEn('mora', 5),
        hoy: hoy,
        reglas: reglas,
      ),
      hoy,
      reglas,
    );
    expect(avisos.single.urgencia, Urgencia.estaSemana);
  });

  test(
    'vacunas de distinto producto a igual urgencia se ordenan por nombre',
    () {
      final avisos = avisosDeHoy(
        calcularRebano(
          [animal()],
          [
            ev(DatosVacuna(producto: 'Rabia', proxima: hoy), dia(2026, 1, 1)),
            ev(DatosVacuna(producto: 'Aftosa', proxima: hoy), dia(2026, 1, 1)),
          ],
          hoy: hoy,
          reglas: reglas,
        ),
        hoy,
        reglas,
      );
      expect(avisos.map((a) => a.producto), ['Aftosa', 'Rabia']);
    },
  );

  test('destetados sin fierro: con "No", destetados y de un dueño con '
      'fierro', () {
    final rebano = calcularRebano(
      [
        // Ternera de 3 meses: todavía no.
        animal(
          id: 'chica',
          registro: Categoria.ternera,
          nace: dia(2026, 9, 20),
          fierro: false,
        ),
        // Ternera de 10 meses sin fierro: sí.
        animal(
          id: 'grande',
          registro: Categoria.ternera,
          nace: dia(2026, 2, 1),
          fierro: false,
        ),
        // Igual, pero de un dueño sin fierro: no.
        animal(
          id: 'doctor',
          registro: Categoria.ternera,
          nace: dia(2026, 2, 1),
          fierro: false,
          marca: 'sin',
        ),
        // Con "no sé": no.
        animal(id: 'nose', registro: Categoria.ternera, nace: dia(2026, 2, 1)),
        // Ya marcada: no.
        animal(
          id: 'marcada',
          registro: Categoria.ternera,
          nace: dia(2026, 2, 1),
          fierro: true,
        ),
      ],
      const [],
      hoy: hoy,
      reglas: reglas,
    );
    final aviso = avisosDeHoy(
      rebano,
      hoy,
      reglas,
      marcasSinFierro: {'sin'},
    ).where((a) => a.tipo == TipoAviso.sinFierro).single;
    expect(aviso.animalIds, ['grande']);
  });
}
