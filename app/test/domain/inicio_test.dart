import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

import 'avisos_test.dart' show paraParirEn;
import 'ayudas.dart';

void main() {
  test(
    'contadores: vacas, terneros (machos y hembras) y toros en la finca',
    () {
      final rebano = calcularRebano(
        [
          animal(id: 'v1'),
          animal(id: 'v2'),
          animal(id: 'vendida'),
          animal(id: 'vq', registro: Categoria.vaquilla, nace: dia(2025, 3, 1)),
          animal(id: 't1', registro: Categoria.ternera, nace: dia(2026, 10, 1)),
          animal(
            id: 't2',
            sexo: Sexo.macho,
            registro: Categoria.ternero,
            nace: dia(2026, 11, 1),
          ),
          animal(id: 'toro', sexo: Sexo.macho, registro: Categoria.toro),
        ],
        [ev(const DatosVenta(), dia(2026, 5, 1), animal: 'vendida')],
        hoy: hoy,
        reglas: reglas,
      );
      final c = ContadoresInicio.de(rebano);
      expect((c.vacas, c.terneros, c.toros), (2, 2, 1));
      expect(contarPorCategoria(rebano)[Categoria.vaquilla], 1);
    },
  );

  test('saludo según la hora y fecha larga', () {
    expect(saludo(DateTime(2026, 12, 19, 6)), 'Buenos días');
    expect(saludo(DateTime(2026, 12, 19, 12)), 'Buenas tardes');
    expect(saludo(DateTime(2026, 12, 19, 19)), 'Buenas noches');
    expect(fechaLarga(dia(2026, 12, 19)), 'Sábado 19 de diciembre');
  });

  test('textos de los avisos, con singular y plural', () {
    String titulo(TipoAviso t, int n, {DateTime? fecha, Urgencia? u}) =>
        textoDeAviso(
          Aviso(
            tipo: t,
            animalIds: List.generate(n, (i) => '$i'),
            urgencia: u ?? Urgencia.pendiente,
            fecha: fecha,
            producto: 'Aftosa',
          ),
          hoy,
          const ReglasFinca(edadDesteteMeses: 6),
        ).titulo;
    expect(titulo(TipoAviso.porParir, 3), '3 vacas por parir');
    expect(titulo(TipoAviso.porParir, 1), '1 vaca por parir');
    expect(titulo(TipoAviso.vacuna, 2, fecha: hoy), 'Vacuna de Aftosa');
    expect(titulo(TipoAviso.enRetiro, 1, fecha: hoy), '1 animal en retiro');
    expect(titulo(TipoAviso.vacias, 6), '6 vacas vacías');
    expect(titulo(TipoAviso.servidasSinTacto, 2), '2 vacas servidas sin tacto');
    expect(titulo(TipoAviso.destetar, 4), '4 terneros para destetar');
    expect(titulo(TipoAviso.sinFierro, 1), '1 animal destetado sin fierro');
    expect(titulo(TipoAviso.noAparecen, 2), '2 animales no aparecen');

    TextoAviso texto(TipoAviso t, DateTime fecha, Urgencia u) => textoDeAviso(
      Aviso(
        tipo: t,
        animalIds: const ['a', 'b'],
        urgencia: u,
        fecha: fecha,
        producto: 'Aftosa',
      ),
      hoy,
      const ReglasFinca(edadDesteteMeses: 6),
    );
    expect(
      texto(TipoAviso.vacuna, sumarDias(hoy, 5), Urgencia.estaSemana).detalle,
      '2 animales · en 5 días',
    );
    expect(
      texto(TipoAviso.vacuna, sumarDias(hoy, -3), Urgencia.atrasado).detalle,
      '2 animales · venció hace 3 días',
    );
    expect(
      texto(TipoAviso.enRetiro, dia(2027, 1, 9), Urgencia.pendiente).detalle,
      'No vender hasta el 09 ene 2027',
    );
    expect(
      texto(TipoAviso.destetar, hoy, Urgencia.pendiente).detalle,
      'Cumplieron 6 meses',
    );

    String deUno(TipoAviso t) => textoDeAviso(
      Aviso(
        tipo: t,
        animalIds: const ['a'],
        urgencia: Urgencia.pendiente,
        fecha: hoy,
      ),
      hoy,
      const ReglasFinca(edadDesteteMeses: 6),
    ).detalle;
    expect(deUno(TipoAviso.destetar), 'Cumplió 6 meses');
    expect(deUno(TipoAviso.servidasSinTacto), startsWith('Servida hace'));
    expect(deUno(TipoAviso.toretesParaDecidir), contains('cumplió'));
    expect(deUno(TipoAviso.sinFierro), 'Ponerle el fierro de su dueño');
  });

  test('por parir pronto: dentro de los días de "Por parir", la más próxima '
      'primero', () {
    final rebano = calcularRebano(
      [
        animal(id: 'lejos'),
        animal(id: 'pronto'),
        animal(id: 'atrasada'),
        animal(id: 'muy_atrasada'),
        animal(id: 'cerca'),
      ],
      [
        ...paraParirEn('lejos', 40),
        ...paraParirEn('pronto', 24),
        ...paraParirEn('atrasada', -3),
        ...paraParirEn('muy_atrasada', -20),
        ...paraParirEn('cerca', 3),
      ],
      hoy: hoy,
      reglas: reglas,
    );
    final filas = porParirPronto(rebano, hoy, reglas);
    expect(
      [for (final f in filas) (f.animal.id, f.falta)],
      [('atrasada', -3), ('cerca', 3), ('pronto', 24)],
    );
    expect(textoFalta(3), '3 días');
    expect(textoFalta(1), 'Mañana');
    expect(textoFalta(-3), 'Pasó hace 3 días');
  });

  test('nacimientos por mes: nacidos o cargados con fecha cierta del año', () {
    final rebano = calcularRebano(
      [
        animal(id: 'a', registro: Categoria.ternera, nace: dia(2026, 8, 3)),
        animal(id: 'b', registro: Categoria.ternera, nace: dia(2026, 8, 20)),
        animal(
          id: 'c',
          sexo: Sexo.macho,
          registro: Categoria.ternero,
          nace: dia(2026, 1, 5),
          origen: OrigenAnimal.nacido,
        ),
        // Murió: igual nació este año.
        animal(id: 'd', registro: Categoria.ternera, nace: dia(2026, 9, 1)),
        // Comprado, aproximado o de otro año: no.
        animal(
          id: 'e',
          registro: Categoria.ternera,
          nace: dia(2026, 9, 1),
          origen: OrigenAnimal.comprado,
        ),
        animal(
          id: 'f',
          registro: Categoria.ternera,
          nace: dia(2026, 9, 1),
          aprox: true,
        ),
        animal(id: 'g', registro: Categoria.vaquilla, nace: dia(2025, 9, 1)),
      ],
      [
        ev(
          const DatosBaja(causa: CausaBaja.enfermedad),
          dia(2026, 10, 1),
          animal: 'd',
        ),
      ],
      hoy: hoy,
      reglas: reglas,
    );
    expect(nacimientosPorMes(rebano, 2026), [
      1, 0, 0, 0, 0, 0, 0, 2, 1, 0, 0, 0, //
    ]);
  });

  test('bajas del año: vendidos, murieron y no aparecen', () {
    final rebano = calcularRebano(
      [
        for (final id in ['v1', 'v2', 'm1', 'p1', 'n1', 'viejo', 'aparecio'])
          animal(id: id),
      ],
      [
        ev(const DatosVenta(), dia(2026, 3, 1), animal: 'v1'),
        ev(const DatosVenta(), dia(2026, 11, 1), animal: 'v2'),
        ev(
          const DatosBaja(causa: CausaBaja.enfermedad),
          dia(2026, 6, 1),
          animal: 'm1',
        ),
        ev(
          const DatosBaja(causa: CausaBaja.noAparece),
          dia(2026, 2, 1),
          animal: 'p1',
        ),
        ev(
          const DatosBaja(causa: CausaBaja.noAparece),
          dia(2026, 12, 10),
          animal: 'n1',
        ),
        ev(const DatosVenta(), dia(2025, 12, 1), animal: 'viejo'),
        ev(
          const DatosBaja(causa: CausaBaja.noAparece),
          dia(2026, 12, 1),
          animal: 'aparecio',
        ),
        ev(const DatosAparecio(), dia(2026, 12, 5), animal: 'aparecio'),
      ],
      hoy: hoy,
      reglas: reglas,
    );
    final b = bajasDelAnio(rebano, 2026);
    expect((b.vendidos, b.murieron, b.noAparecen, b.total), (2, 1, 2, 5));
  });
}
