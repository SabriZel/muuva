import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

import 'ayudas.dart';

void main() {
  group('Temporada', () {
    test('de noviembre a febrero cruza el año', () {
      final t = Temporada.deServicio(2024);
      expect(t.inicio, dia(2024, 11, 1));
      expect(t.fin, dia(2025, 2, 28));
    });

    test('dentro del mismo año', () {
      final t = Temporada.deServicio(2025, mesInicio: 1, mesFin: 3);
      expect(t.inicio, dia(2025, 1, 1));
      expect(t.fin, dia(2025, 3, 31));
    });
  });

  test('sin vacas: porcentajes vacíos', () {
    final i = indicadoresCria(
      animales: const [],
      eventos: const [],
      temporada: Temporada.deServicio(2024),
      reglas: reglas,
    );
    expect(i.vacasEnServicio, 0);
    expect(i.prenez, isNull);
    expect(i.destete, isNull);
    expect(i.kilosPorVaca, isNull);
    expect(i.intervaloEntrePartosMeses, isNull);
  });

  test('embudo de una temporada', () {
    final animales = [
      animal(id: 'v1'),
      animal(id: 'c1', registro: Categoria.ternera, nace: dia(2025, 8, 20)),
      animal(id: 'v2'),
      animal(id: 'v3'),
      animal(id: 'v4'),
      animal(id: 'v5', registro: Categoria.vaquilla, nace: dia(2023, 12, 1)),
      animal(id: 'v6', registro: Categoria.vaquilla, nace: dia(2022, 6, 1)),
      animal(id: 'v7'),
      animal(id: 'v8', registrado: dia(2025, 6, 1)),
      animal(id: 'v9', registro: Categoria.vaquilla, nace: dia(2023, 12, 1)),
      animal(id: 'toro', sexo: Sexo.macho, registro: Categoria.toro),
    ];
    final eventos = [
      // v1: parió antes, se preñó, parió en la ventana y destetó 180 kg.
      ev(const DatosParto(), dia(2024, 8, 1), animal: 'v1'),
      ev(prenada(), dia(2025, 4, 1), animal: 'v1'),
      ev(const DatosParto(criaId: 'c1'), dia(2025, 8, 20), animal: 'v1'),
      ev(const DatosDestete(peso: 180), dia(2026, 4, 1), animal: 'c1'),
      // v2: vacía.
      ev(vacia, dia(2025, 4, 1), animal: 'v2'),
      // v3: preñada, no parió.
      ev(prenada(), dia(2025, 4, 1), animal: 'v3'),
      // v4: mellizos (dos partos seguidos), sin destete; una cría que no
      // está en la lista y otra sin id.
      ev(const DatosParto(criaId: 'fantasma'), dia(2025, 8, 1), animal: 'v4'),
      ev(const DatosParto(), dia(2025, 8, 5), animal: 'v4'),
      // v7: vendida antes de la temporada.
      ev(const DatosVenta(), dia(2024, 10, 1), animal: 'v7'),
      // v9: vaquilla joven, pero con servicio en la temporada.
      ev(const DatosServicio(), dia(2024, 12, 1), animal: 'v9'),
    ];

    final i = indicadoresCria(
      animales: animales,
      eventos: eventos,
      temporada: Temporada.deServicio(2024),
      reglas: reglas,
    );

    // v1, v2, v3, v4, v6 y v9.
    expect(i.vacasEnServicio, 6);
    expect(i.prenadas, 3);
    expect(i.parieron, 2);
    expect(i.llegaronAlDestete, 1);
    expect(i.ternerosDestetados, 1);
    expect(i.kilosDestetados, 180);
    expect(i.prenez, 0.5);
    expect(i.destete, closeTo(1 / 6, 0.0001));
    expect(i.kilosPorVaca, 30);
    expect(i.perdidas, [3, 1, 1]);
    // Solo v1 tiene dos partos separados: 384 días.
    expect(i.intervaloEntrePartosMeses, closeTo(384 / 30.4, 0.001));
  });
}
