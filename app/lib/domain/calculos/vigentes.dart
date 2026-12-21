/// Sección 0 de `04-reglas.md`: antes de cualquier cálculo, quitar los
/// eventos anulados y ordenar.
library;

import '../eventos/evento.dart';
import '../modelos/fecha.dart';

/// Orden de los eventos: por `fecha`, a igual fecha por `creado_en`, y por
/// `id` para que el orden sea siempre el mismo.
int compararEventos(Evento a, Evento b) {
  final porFecha = a.fecha.compareTo(b.fecha);
  if (porFecha != 0) return porFecha;
  final porCreado = a.creadoEn.compareTo(b.creadoEn);
  if (porCreado != 0) return porCreado;
  return a.id.compareTo(b.id);
}

/// Ids de los eventos que quedaron sin efecto. Una anulación que a su vez fue
/// anulada no cuenta, así que el evento original vuelve a valer.
Set<String> idsAnulados(Iterable<Evento> eventos) {
  final anulacionesDe = <String, List<Evento>>{};
  for (final e in eventos) {
    final anulaId = e.anulaId;
    if (e.tipo == TipoEvento.anulacion && anulaId != null) {
      (anulacionesDe[anulaId] ??= []).add(e);
    }
  }
  final memoria = <String, bool>{};
  final enCamino = <String>{};

  bool anulado(String id) {
    final sabido = memoria[id];
    if (sabido != null) return sabido;
    // Un ciclo de anulaciones no debería existir; si existe, se corta ahí.
    if (!enCamino.add(id)) return false;
    final resultado = (anulacionesDe[id] ?? const <Evento>[]).any(
      (a) => !anulado(a.id),
    );
    enCamino.remove(id);
    return memoria[id] = resultado;
  }

  return {
    for (final e in eventos)
      if (anulado(e.id)) e.id,
  };
}

/// Los eventos que cuentan para los cálculos: sin anulados ni anulaciones,
/// ordenados con [compararEventos].
List<Evento> eventosVigentes(Iterable<Evento> eventos) {
  final anulados = idsAnulados(eventos);
  return eventos
      .where((e) => e.tipo != TipoEvento.anulacion && !anulados.contains(e.id))
      .toList()
    ..sort(compararEventos);
}

/// Los de [vigentes] que pasaron hasta [hoy] inclusive (mantiene el orden).
List<Evento> hastaElDia(List<Evento> vigentes, DateTime hoy) =>
    vigentes.where((e) => noDespues(e.fecha, hoy)).toList();

/// El último de [vigentes] (ya ordenados) de tipo [tipo], o `null`.
Evento? ultimoDe(List<Evento> vigentes, TipoEvento tipo) {
  for (var i = vigentes.length - 1; i >= 0; i--) {
    if (vigentes[i].tipo == tipo) return vigentes[i];
  }
  return null;
}

/// `true` si hay al menos un evento de [tipo] en [vigentes].
bool tiene(List<Evento> vigentes, TipoEvento tipo) =>
    vigentes.any((e) => e.tipo == tipo);
