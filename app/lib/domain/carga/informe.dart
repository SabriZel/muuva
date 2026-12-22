/// Después de cargar la copia de Toborochi: los números de Muuva al lado de
/// los de Toborochi, con la explicación de cada diferencia.
library;

import '../calculos/animal_calculado.dart';
import '../calculos/estado.dart';
import '../calculos/reproductivo.dart';
import '../eventos/evento.dart';
import '../modelos/finca.dart';
import 'texto.dart';
import 'toborochi.dart';

/// Una fila del informe.
class FilaInforme {
  const FilaInforme({
    required this.titulo,
    required this.toborochi,
    required this.muuva,
    this.explicaciones = const [],
  });

  final String titulo;
  final int toborochi;
  final int muuva;

  /// Por qué no cuadra: "9 vacas: parieron hace más de 4 meses…".
  final List<String> explicaciones;

  bool get cuadra => toborochi == muuva;
}

/// Estado reproductivo de Muuva con el nombre que usa Toborochi.
String? _comoToborochi(EstadoReproductivo e) => switch (e) {
  EstadoReproductivo.prenada || EstadoReproductivo.porParir => 'Preñada',
  EstadoReproductivo.servida => 'Servida',
  EstadoReproductivo.recienParida => 'Con cría',
  EstadoReproductivo.vacia => 'Vacía',
  EstadoReproductivo.sinDatos => null,
};

/// Compara lo cargado ([rebano], calculado hoy) con [ref]. [nombres] da el
/// nombre corto de cada animal.
List<FilaInforme> compararConToborochi(
  ReferenciaToborochi ref,
  List<AnimalCalculado> rebano, {
  required ReglasFinca reglas,
  Map<String, String> nombres = const {},
}) {
  final enCampo = [
    for (final a in rebano)
      if (a.enFinca.estado == EstadoEnFinca.enLaFinca) a,
  ];

  // Cada animal en el campo: (lo que decía Toborochi, lo que dice Muuva).
  final pares = <(String?, String?), List<AnimalCalculado>>{};
  for (final a in enCampo) {
    final tob = ref.reproPorAnimal[a.id];
    final muuva = _comoToborochi(a.reproductivo.estado);
    if (tob == muuva) continue;
    (pares[(tob, muuva)] ??= []).add(a);
  }

  FilaInforme repro(String titulo, String estado) {
    final muuva = enCampo
        .where((a) => _comoToborochi(a.reproductivo.estado) == estado)
        .length;
    return FilaInforme(
      titulo: titulo,
      toborochi: ref.cuantos(estado),
      muuva: muuva,
      explicaciones: [
        for (final MapEntry(key: (tob, mu), value: animales) in pares.entries)
          if ((tob == estado) != (mu == estado))
            _explicar(tob, mu, animales, reglas, nombres),
      ],
    );
  }

  int cuantos(EstadoEnFinca e) =>
      rebano.where((a) => a.enFinca.estado == e).length;

  // Último peso de cada animal.
  var iguales = 0;
  final distintos = <String>[];
  for (final a in rebano) {
    final tob = ref.ultimoPesoPorAnimal[a.id];
    if (tob == null) continue;
    final mu = a.ultimoPeso?.kg;
    if (mu != null && (mu - tob).abs() < 0.05) {
      iguales++;
    } else {
      distintos.add(
        '${nombres[a.id] ?? 'Un animal'}: Toborochi ${formatoNumero(tob)} kg, '
        'Muuva ${mu == null ? 'sin peso' : '${formatoNumero(mu)} kg'}'
        '${a.ultimoPeso?.origen == TipoEvento.venta ? ' (el peso de la venta)' : ''}.',
      );
    }
  }

  final malparidas = ref.cuantos('Malparida');
  return [
    FilaInforme(
      titulo: 'En el campo',
      toborochi: ref.enCampo,
      muuva: enCampo.length,
      explicaciones: [
        if (ref.enCampo != enCampo.length)
          'Muuva cuenta en el campo a los que no tienen venta ni baja.',
      ],
    ),
    repro('Preñadas', 'Preñada'),
    repro('Servidas', 'Servida'),
    repro('Con cría', 'Con cría'),
    repro('Vacías', 'Vacía'),
    if (malparidas > 0)
      FilaInforme(
        titulo: 'Malparidas',
        toborochi: malparidas,
        muuva: 0,
        explicaciones: [
          _explicar(
            'Malparida',
            'Vacía',
            pares[('Malparida', 'Vacía')] ?? const [],
            reglas,
            nombres,
            cuantos: malparidas,
          ),
        ],
      ),
    FilaInforme(
      titulo: 'Vendidos',
      toborochi: ref.vendidos,
      muuva: cuantos(EstadoEnFinca.vendido),
    ),
    FilaInforme(
      titulo: 'Muertos',
      toborochi: ref.muertos,
      muuva: cuantos(EstadoEnFinca.murio),
    ),
    FilaInforme(
      titulo: 'Último peso igual',
      toborochi: ref.ultimoPesoPorAnimal.length,
      muuva: iguales,
      explicaciones: distintos,
    ),
  ];
}

String _explicar(
  String? tob,
  String? muuva,
  List<AnimalCalculado> animales,
  ReglasFinca reglas,
  Map<String, String> nombres, {
  int? cuantos,
}) {
  final n = cuantos ?? animales.length;
  final quienes = animales.isEmpty
      ? ''
      : ' (${[for (final a in animales) nombres[a.id] ?? '?'].join(', ')})';
  final cabeza = n == 1 ? '1 animal' : '$n animales';
  final motivo = switch ((tob, muuva)) {
    ('Malparida', 'Vacía') =>
      'Muuva no tiene el estado "Malparida": después de malparir queda '
          'Vacía hasta el próximo servicio o tacto.',
    ('Preñada', 'Con cría') =>
      'parieron después de que Toborochi las marcó como Preñada. Muuva '
          'las muestra con cría al pie.',
    ('Con cría', null) =>
      'parieron hace más de ${reglas.diasRecienParida} días. En Muuva '
          '"Con cría al pie" dura ${reglas.diasRecienParida} días; después '
          'quedan sin píldora hasta el tacto. Toborochi muestra "Con cría" '
          'hasta el destete.',
    ('Con cría', 'Vacía') =>
      'parieron hace más de ${reglas.mesesVaciaTrasParto} meses y no tienen '
          'tacto después: Muuva las cuenta como vacías. Toborochi muestra '
          '"Con cría" hasta el destete.',
    ('Vacía', null) =>
      'Toborochi las marcó como Vacía, pero no tienen ningún tacto ni '
          'diagnóstico anotado. Muuva no supone que estén vacías: quedan sin '
          'píldora hasta el primer tacto.',
    ('Preñada', null) =>
      'Toborochi las marcó como Preñada, pero no tienen ningún tacto ni '
          'diagnóstico anotado.',
    (_, 'Servida') =>
      'tienen un servicio después de su último parto o tacto: Muuva las '
          'muestra como Servidas hasta el tacto.',
    (null, 'Vacía') =>
      'Toborochi no les ponía estado. En Muuva salen vacías porque '
          'parieron hace más de ${reglas.mesesVaciaTrasParto} meses sin tacto '
          'después, malparieron o el último tacto dio vacía.',
    (null, final m?) =>
      'Toborochi no les ponía estado; en Muuva salen $m por sus eventos.',
    (final t, final m) =>
      'Toborochi: ${t ?? 'sin estado'}; Muuva: ${m ?? 'sin estado'}.',
  };
  return '$cabeza$quienes: $motivo';
}
