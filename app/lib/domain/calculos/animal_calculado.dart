/// Todo lo que se calcula de un animal en una fecha, en un solo lugar. Es lo
/// que muestran Mis animales, la ficha e Inicio.
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/finca.dart';
import 'anotar.dart';
import 'categoria.dart';
import 'edad.dart';
import 'estado.dart';
import 'pesos.dart';
import 'reproductivo.dart';
import 'vigentes.dart';

/// Un animal con sus cálculos en [hoy].
class AnimalCalculado {
  const AnimalCalculado({
    required this.animal,
    required this.vigentes,
    required this.hoy,
    required this.categoria,
    required this.edad,
    required this.enFinca,
    required this.reproductivo,
    required this.loteId,
    required this.ultimoPeso,
    required this.gananciaDiaria,
    required this.unidadAnimal,
    required this.paraRevisar,
  });

  final Animal animal;

  /// Sus eventos vigentes hasta [hoy], ordenados.
  final List<Evento> vigentes;
  final DateTime hoy;
  final Categoria categoria;
  final Edad edad;
  final SituacionEnFinca enFinca;
  final SituacionReproductiva reproductivo;
  final String? loteId;
  final Peso? ultimoPeso;
  final double? gananciaDiaria;
  final double unidadAnimal;

  /// Vaca para revisar (fase 2).
  final bool paraRevisar;

  String get id => animal.id;
}

/// Calcula [animal] en [hoy] a partir de sus [eventos] (todos los suyos, con
/// anulaciones; acá se quitan los anulados y los posteriores a [hoy]).
AnimalCalculado calcularAnimal(
  Animal animal,
  Iterable<Evento> eventos, {
  required DateTime hoy,
  required ReglasFinca reglas,
}) {
  final vigentes = hastaElDia(eventosVigentes(eventos), hoy);
  final categoria = categoriaDe(animal, vigentes, hoy, reglas);
  final reproductivo = situacionReproductiva(
    animal,
    categoria,
    vigentes,
    hoy,
    reglas,
  );
  final peso = ultimoPeso(vigentes);
  return AnimalCalculado(
    animal: animal,
    vigentes: vigentes,
    hoy: hoy,
    categoria: categoria,
    edad: edadDe(animal, hoy, reglas),
    enFinca: situacionEnFinca(vigentes, hoy, reglas),
    reproductivo: reproductivo,
    loteId: loteActualId(animal, vigentes),
    ultimoPeso: peso,
    gananciaDiaria: gananciaDiaria(vigentes),
    unidadAnimal: unidadAnimal(categoria, peso?.kg),
    paraRevisar: esVacaParaRevisar(
      animal,
      categoria,
      reproductivo,
      hoy,
      reglas,
    ),
  );
}

/// Agrupa [eventos] por `animal_id` (los que no tienen animal quedan fuera).
Map<String, List<Evento>> eventosPorAnimal(Iterable<Evento> eventos) {
  final grupos = <String, List<Evento>>{};
  for (final e in eventos) {
    final id = e.animalId;
    if (id != null) (grupos[id] ??= []).add(e);
  }
  return grupos;
}

/// Calcula todos los [animales] de la finca en [hoy].
List<AnimalCalculado> calcularRebano(
  Iterable<Animal> animales,
  Iterable<Evento> eventos, {
  required DateTime hoy,
  required ReglasFinca reglas,
}) {
  final todos = eventos.toList();
  final grupos = eventosPorAnimal(todos);
  // Lo que entró por un parto o una compra que se deshizo ya no cuenta.
  final deshechos = entradasDeshechas(animales, todos);
  return [
    for (final a in animales)
      if (!deshechos.contains(a.id))
        calcularAnimal(a, grupos[a.id] ?? const [], hoy: hoy, reglas: reglas),
  ];
}
