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

  test('en retiro: hasta que pasan los días de retiro; el último manda', () {
    final rebano = calcularRebano(
      [
        animal(id: 'vacunada'),
        animal(id: 'tratada'),
        animal(id: 'libre'),
        animal(id: 'sin_retiro'),
        animal(id: 'vendida'),
      ],
      [
        // Vacuna hace 10 días con 30 de retiro: hasta el 9 ene.
        ev(
          const DatosVacuna(producto: 'Aftosa', diasRetiro: 30),
          sumarDias(hoy, -10),
          animal: 'vacunada',
        ),
        // Tratamiento hace 2 días con 5 de retiro, y otro anterior más largo.
        ev(
          const DatosTratamiento(problema: 'Parásitos', diasRetiro: 35),
          sumarDias(hoy, -20),
          animal: 'tratada',
        ),
        ev(
          const DatosTratamiento(problema: 'Pietín', diasRetiro: 5),
          sumarDias(hoy, -2),
          animal: 'tratada',
        ),
        // Justo hoy termina: ya se puede vender.
        ev(
          const DatosVacuna(producto: 'Rabia', diasRetiro: 21),
          sumarDias(hoy, -21),
          animal: 'libre',
        ),
        ev(const DatosVacuna(producto: 'Carbunco'), hoy, animal: 'sin_retiro'),
        ev(
          const DatosVacuna(producto: 'Aftosa', diasRetiro: 30),
          sumarDias(hoy, -10),
          animal: 'vendida',
        ),
        ev(const DatosVenta(), sumarDias(hoy, -1), animal: 'vendida'),
      ],
      hoy: hoy,
      reglas: reglas,
    );
    final aviso = avisosDeHoy(
      rebano,
      hoy,
      reglas,
    ).where((a) => a.tipo == TipoAviso.enRetiro).single;
    expect(aviso.animalIds, ['tratada', 'vacunada']);
    expect(aviso.urgencia, Urgencia.pendiente);
    expect(aviso.fecha, sumarDias(hoy, 20));
    final porId = {for (final a in rebano) a.id: a};
    expect(finDeRetiro(porId['tratada']!, hoy), sumarDias(hoy, 15));
    expect(finDeRetiro(porId['libre']!, hoy), isNull);
  });

  test('servidas sin tacto: desde los $diasParaTacto días del servicio', () {
    final rebano = calcularRebano(
      [
        animal(id: 'vieja'),
        animal(id: 'justa'),
        animal(id: 'reciente'),
        animal(id: 'con_tacto'),
      ],
      [
        ev(const DatosServicio(), sumarDias(hoy, -90), animal: 'vieja'),
        ev(
          const DatosServicio(),
          sumarDias(hoy, -diasParaTacto),
          animal: 'justa',
        ),
        ev(const DatosServicio(), sumarDias(hoy, -20), animal: 'reciente'),
        ev(const DatosServicio(), sumarDias(hoy, -90), animal: 'con_tacto'),
        ev(prenada(), sumarDias(hoy, -30), animal: 'con_tacto'),
      ],
      hoy: hoy,
      reglas: reglas,
    );
    final aviso = avisosDeHoy(
      rebano,
      hoy,
      reglas,
    ).where((a) => a.tipo == TipoAviso.servidasSinTacto).single;
    expect(aviso.animalIds, ['justa', 'vieja']);
    expect(aviso.fecha, sumarDias(hoy, -90));
  });

  test('destetar usa la edad de destete de la finca', () {
    final rebano6 = calcularRebano(
      [
        animal(
          id: 'ternero',
          sexo: Sexo.macho,
          registro: Categoria.ternero,
          nace: dia(2026, 6, 1),
        ),
      ],
      const [],
      hoy: hoy,
      reglas: const ReglasFinca(edadDesteteMeses: 6),
    );
    final con6 = avisosDeHoy(
      rebano6,
      hoy,
      const ReglasFinca(edadDesteteMeses: 6),
    );
    expect(con6.map((a) => a.tipo), [TipoAviso.destetar]);
    final rebano8 = calcularRebano(
      rebano6.map((a) => a.animal).toList(),
      const [],
      hoy: hoy,
      reglas: reglas,
    );
    expect(avisosDeHoy(rebano8, hoy, reglas), isEmpty);
  });

  test('solo vacuna y destetar abren Anotar; los demás, Ver', () {
    expect(
      [
        for (final t in TipoAviso.values)
          if (t.abreAnotar) t,
      ],
      [TipoAviso.vacuna, TipoAviso.destetar],
    );
  });
}
