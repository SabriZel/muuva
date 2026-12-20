/// Sección 6 de `04-reglas.md`: último peso, ganancia diaria y UA.
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/finca.dart';

/// Un peso con su fecha y de qué evento salió.
class Peso {
  const Peso(this.kg, this.fecha, this.origen);

  final double kg;
  final DateTime fecha;
  final TipoEvento origen;
}

/// Los pesos de [vigentes] en orden: pesajes, destete, compra y venta.
List<Peso> pesosDe(List<Evento> vigentes) => [
  for (final e in vigentes)
    if (_kg(e.datos) case final kg?) Peso(kg, e.fecha, e.tipo),
];

double? _kg(DatosEvento datos) => switch (datos) {
  DatosPesaje(:final kg) => kg,
  DatosDestete(:final peso) => peso,
  DatosCompra(:final kg) => kg,
  DatosVenta(:final kg) => kg,
  _ => null,
};

/// El peso más reciente. Con dos pesajes el mismo día, el último anotado.
Peso? ultimoPeso(List<Evento> vigentes) {
  final pesos = pesosDe(vigentes);
  return pesos.isEmpty ? null : pesos.last;
}

/// Kilos por día entre el último peso y el anterior que tenga al menos
/// [diasMinimos] días de diferencia. `null` si no hay dos pesos así.
double? gananciaDiaria(List<Evento> vigentes, {int diasMinimos = 14}) {
  final pesos = pesosDe(vigentes);
  if (pesos.length < 2) return null;
  final nuevo = pesos.last;
  for (var i = pesos.length - 2; i >= 0; i--) {
    final dias = diasEntre(pesos[i].fecha, nuevo.fecha);
    if (dias >= diasMinimos) return (nuevo.kg - pesos[i].kg) / dias;
  }
  return null;
}

/// Unidad animal: peso / 450 kg; sin peso, según la categoría.
double unidadAnimal(Categoria categoria, double? kg) {
  if (kg != null && kg > 0) return kg / ReglasFinca.kgPorUA;
  return switch (categoria) {
    Categoria.vaca => 1.0,
    Categoria.toro => 1.3,
    Categoria.vaquilla || Categoria.torete || Categoria.novillo => 0.7,
    Categoria.ternero || Categoria.ternera => 0.3,
  };
}
