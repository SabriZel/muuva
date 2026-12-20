/// Sección 3 de `04-reglas.md` (en la finca o no), el lote actual y el
/// dueño (sección 5).
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/finca.dart';
import '../modelos/marca_lote.dart';

/// Si el animal sigue en la finca.
enum EstadoEnFinca {
  enLaFinca,
  vendido,

  /// Baja con causa distinta de "no aparece" (murió, robo, accidente…).
  murio,

  /// No aparece desde hace más de los días que fija la finca.
  perdido,

  /// No aparece, todavía dentro de esos días: se cuenta aparte.
  noAparece;

  /// Solo los que están en la finca cuentan en Inicio y Mis animales.
  bool get esta => this == enLaFinca;
}

/// El estado y desde cuándo.
class SituacionEnFinca {
  const SituacionEnFinca(this.estado, {this.desde, this.causa});

  final EstadoEnFinca estado;

  /// Fecha de la venta o la baja.
  final DateTime? desde;

  /// Causa de la baja, si la hubo.
  final CausaBaja? causa;
}

/// Estado en la finca según [vigentes] (ordenados, hasta [hoy]). Manda el
/// último evento que mueve el stock: venta, baja, aparecio o compra.
SituacionEnFinca situacionEnFinca(
  List<Evento> vigentes,
  DateTime hoy,
  ReglasFinca reglas,
) {
  var actual = const SituacionEnFinca(EstadoEnFinca.enLaFinca);
  for (final e in vigentes) {
    switch (e.datos) {
      case DatosVenta():
        actual = SituacionEnFinca(EstadoEnFinca.vendido, desde: e.fecha);
      case DatosBaja(:final causa):
        actual = SituacionEnFinca(
          causa == CausaBaja.noAparece
              ? EstadoEnFinca.noAparece
              : EstadoEnFinca.murio,
          desde: e.fecha,
          causa: causa,
        );
      case DatosAparecio() when actual.estado == EstadoEnFinca.noAparece:
      case DatosCompra():
        actual = const SituacionEnFinca(EstadoEnFinca.enLaFinca);
      default:
        break;
    }
  }
  final desde = actual.desde;
  if (actual.estado == EstadoEnFinca.noAparece &&
      desde != null &&
      diasEntre(desde, hoy) > reglas.diasNoAparece) {
    return SituacionEnFinca(
      EstadoEnFinca.perdido,
      desde: desde,
      causa: CausaBaja.noAparece,
    );
  }
  return actual;
}

/// Lote actual: el del último `movimiento`, o el lote inicial.
String? loteActualId(Animal animal, List<Evento> vigentes) {
  for (var i = vigentes.length - 1; i >= 0; i--) {
    if (vigentes[i].datos case DatosMovimiento(:final loteNuevoId)) {
      return loteNuevoId;
    }
  }
  return animal.loteInicialId;
}

/// La marca de [animal] (que define su dueño), o `null` si no está en
/// [marcas].
Marca? marcaDe(Animal animal, Iterable<Marca> marcas) {
  for (final m in marcas) {
    if (m.id == animal.marcaId) return m;
  }
  return null;
}

/// Nombre del dueño de [animal]: el de su marca.
String? duenoDe(Animal animal, Iterable<Marca> marcas) =>
    marcaDe(animal, marcas)?.duenoNombre;

/// La marca que recibe la cría de un parto: la de su madre.
String marcaParaCria(Animal madre) => madre.marcaId;
