/// Sección 1 de `04-reglas.md`: la categoría sale del sexo, la edad y los
/// eventos. Avanza, nunca retrocede.
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/finca.dart';
import 'edad.dart';
import 'vigentes.dart';

/// Categoría de [animal] en [hoy]. [vigentes] son sus eventos ya filtrados
/// con `eventosVigentes` (y hasta [hoy]).
Categoria categoriaDe(
  Animal animal,
  List<Evento> vigentes,
  DateTime hoy,
  ReglasFinca reglas,
) {
  final registro = animal.categoriaAlRegistrar;
  final destetado =
      tiene(vigentes, TipoEvento.destete) ||
      cumplioMeses(animal, reglas.edadDesteteMeses, hoy, reglas);

  if (animal.sexo == Sexo.hembra) {
    var nivel = registro.nivel;
    if (destetado && nivel < 1) nivel = 1;
    if (tiene(vigentes, TipoEvento.parto)) nivel = 2;
    return const [Categoria.ternera, Categoria.vaquilla, Categoria.vaca][nivel];
  }

  // Castrar no tiene vuelta: gana sobre "reproductor".
  if (tiene(vigentes, TipoEvento.castracion) || registro == Categoria.novillo) {
    return Categoria.novillo;
  }
  if (tiene(vigentes, TipoEvento.reproductor) || registro.nivel == 2) {
    return Categoria.toro;
  }
  if (destetado || registro.nivel == 1) return Categoria.torete;
  return Categoria.ternero;
}
