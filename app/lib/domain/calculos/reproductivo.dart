/// Sección 4 de `04-reglas.md`: estado reproductivo de vacas y vaquillas y
/// fecha probable de parto.
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/finca.dart';
import 'edad.dart';

/// Estado reproductivo. Píldoras: Preñada (verde), Por parir (ámbar), Con
/// cría al pie (gris), Servida (gris), Vacía (rojo); sin datos, sin píldora.
enum EstadoReproductivo {
  prenada,
  porParir,
  recienParida,
  servida,
  vacia,
  sinDatos,
}

/// El estado y las fechas que lo explican.
class SituacionReproductiva {
  const SituacionReproductiva(
    this.estado, {
    this.fechaProbableParto,
    this.ultimoParto,
    this.desde,
  });

  static const sinDatos = SituacionReproductiva(EstadoReproductivo.sinDatos);

  final EstadoReproductivo estado;

  /// "pare aprox. 12 ene". `null` en una preñada si no se pudo calcular
  /// ("Preñada (fecha sin calcular)").
  final DateTime? fechaProbableParto;
  final DateTime? ultimoParto;

  /// Fecha del evento que define el estado (el tacto o el parto): sirve para
  /// "Vacía hace 5 meses".
  final DateTime? desde;

  bool get estaPrenada =>
      estado == EstadoReproductivo.prenada ||
      estado == EstadoReproductivo.porParir;
}

/// Estado reproductivo de [animal], que tiene la categoría [categoria].
/// Solo vacas y vaquillas; las demás, [SituacionReproductiva.sinDatos].
SituacionReproductiva situacionReproductiva(
  Animal animal,
  Categoria categoria,
  List<Evento> vigentes,
  DateTime hoy,
  ReglasFinca reglas,
) {
  if (categoria != Categoria.vaca && categoria != Categoria.vaquilla) {
    return SituacionReproductiva.sinDatos;
  }

  // Solo cuenta lo que pasó después del último parto o aborto.
  var desdeParto = 0;
  DateTime? ultimoParto;
  DateTime? ultimoAborto;
  for (var i = 0; i < vigentes.length; i++) {
    switch (vigentes[i].tipo) {
      case TipoEvento.parto:
        desdeParto = i + 1;
        ultimoParto = vigentes[i].fecha;
        ultimoAborto = null;
      case TipoEvento.aborto:
        desdeParto = i + 1;
        ultimoAborto = vigentes[i].fecha;
      default:
        break;
    }
  }
  final despues = vigentes.sublist(desdeParto);

  // Servida: un servicio después del último tacto, hace menos de una
  // gestación.
  for (var i = despues.length - 1; i >= 0; i--) {
    final e = despues[i];
    if (e.tipo == TipoEvento.prenez) break;
    if (e.tipo == TipoEvento.servicio &&
        diasEntre(e.fecha, hoy) < ReglasFinca.diasGestacion) {
      return SituacionReproductiva(
        EstadoReproductivo.servida,
        ultimoParto: ultimoParto,
        desde: e.fecha,
      );
    }
  }

  Evento? tacto;
  var indiceTacto = -1;
  for (var i = despues.length - 1; i >= 0; i--) {
    if (despues[i].tipo == TipoEvento.prenez) {
      tacto = despues[i];
      indiceTacto = i;
      break;
    }
  }

  if (tacto != null) {
    final datos = tacto.datos as DatosPrenez;
    if (datos.resultado == ResultadoPrenez.vacia) {
      return SituacionReproductiva(
        EstadoReproductivo.vacia,
        ultimoParto: ultimoParto,
        desde: tacto.fecha,
      );
    }
    final fpp = _fechaProbable(tacto, datos, despues.sublist(0, indiceTacto));
    final porParir = fpp != null && diasEntre(hoy, fpp) <= reglas.diasPorParir;
    return SituacionReproductiva(
      porParir ? EstadoReproductivo.porParir : EstadoReproductivo.prenada,
      fechaProbableParto: fpp,
      ultimoParto: ultimoParto,
      desde: tacto.fecha,
    );
  }

  // Malparió y no hay servicio ni tacto después: vacía desde el aborto.
  if (ultimoAborto != null) {
    return SituacionReproductiva(
      EstadoReproductivo.vacia,
      ultimoParto: ultimoParto,
      desde: ultimoAborto,
    );
  }

  if (ultimoParto != null) {
    if (diasEntre(ultimoParto, hoy) < reglas.diasRecienParida) {
      return SituacionReproductiva(
        EstadoReproductivo.recienParida,
        ultimoParto: ultimoParto,
        desde: ultimoParto,
      );
    }
    if (categoria == Categoria.vaca &&
        hoy.isAfter(sumarMeses(ultimoParto, reglas.mesesVaciaTrasParto))) {
      return SituacionReproductiva(
        EstadoReproductivo.vacia,
        ultimoParto: ultimoParto,
        desde: ultimoParto,
      );
    }
  }
  return SituacionReproductiva(
    EstadoReproductivo.sinDatos,
    ultimoParto: ultimoParto,
  );
}

/// Servicio + 283 días; si no hay servicio antes del tacto, tacto + (283 −
/// meses × 30,4) días; sin meses, no se calcula.
DateTime? _fechaProbable(
  Evento tacto,
  DatosPrenez datos,
  List<Evento> antesDelTacto,
) {
  for (var i = antesDelTacto.length - 1; i >= 0; i--) {
    if (antesDelTacto[i].tipo == TipoEvento.servicio) {
      return sumarDias(antesDelTacto[i].fecha, ReglasFinca.diasGestacion);
    }
  }
  final meses = datos.meses;
  if (meses == null) return null;
  return sumarDias(
    tacto.fecha,
    (ReglasFinca.diasGestacion - meses * ReglasFinca.diasPorMes).round(),
  );
}

/// Vaca para revisar (fase 2; la regla queda hecha): no está preñada y lleva
/// más de los meses que fija la finca (14) sin parir. Se cuenta desde el
/// último parto; si nunca parió, desde que se registró como vaca o, en una
/// vaquilla, desde que cumplió la edad adulta.
bool esVacaParaRevisar(
  Animal animal,
  Categoria categoria,
  SituacionReproductiva situacion,
  DateTime hoy,
  ReglasFinca reglas,
) {
  if (situacion.estaPrenada) return false;
  final DateTime? desde;
  switch (categoria) {
    case Categoria.vaca:
      desde = situacion.ultimoParto ?? animal.fechaRegistro;
    case Categoria.vaquilla:
      final nacimiento = nacimientoParaCalcular(animal, reglas);
      desde = nacimiento == null
          ? null
          : sumarMeses(nacimiento, reglas.edadAdultoMeses);
    default:
      return false;
  }
  return desde != null &&
      hoy.isAfter(sumarMeses(desde, reglas.mesesParaRevisar));
}
