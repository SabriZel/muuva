/// Sección 7 de `04-reglas.md`: avisos de "Hoy tienes que hacer".
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/finca.dart';
import 'animal_calculado.dart';
import 'edad.dart';
import 'estado.dart';
import 'reproductivo.dart';
import 'vigentes.dart';

/// Los avisos de la fase 1, en el orden en que se muestran a igual urgencia.
enum TipoAviso {
  /// Abre Mis animales → Por parir.
  porParir,

  /// Abre Anotar vacuna con el producto y los animales ya elegidos.
  vacuna,

  /// Animales con una vacuna o un tratamiento cuyos días de retiro todavía
  /// no pasaron: no se venden. Abre la lista de esos animales.
  enRetiro,

  /// Abre Mis animales → Vacías.
  vacias,

  /// Servidas hace [diasParaTacto] días o más, sin tacto: abre la lista de
  /// esas vacas.
  servidasSinTacto,

  /// Abre Anotar destete con esos terneros.
  destetar,

  /// Abre la lista de toretes con "Toro" / "Novillo".
  toretesParaDecidir,

  /// Abre la lista con "Apareció".
  noAparecen,

  /// Destetados que todavía no tienen puesto el fierro de su dueño: abre la
  /// lista de esos animales para ponerles la identificación.
  sinFierro;

  /// El botón de la tarjeta: "Anotar" abre Anotar con los animales ya
  /// elegidos; los demás, "Ver", abren la lista. No hay "Marcar hecho": el
  /// aviso se va solo cuando se anota lo que corresponde.
  bool get abreAnotar => this == vacuna || this == destetar;
}

/// Qué tan urgente es: lo atrasado primero, después lo de hoy, después lo de
/// la semana, y al final lo pendiente sin fecha.
enum Urgencia { atrasado, hoy, estaSemana, pendiente }

/// Un aviso de Inicio.
class Aviso {
  const Aviso({
    required this.tipo,
    required this.animalIds,
    required this.urgencia,
    this.fecha,
    this.producto,
  });

  final TipoAviso tipo;

  /// Los animales del aviso (los que se abren ya elegidos).
  final List<String> animalIds;
  final Urgencia urgencia;

  /// La fecha más cercana (parto o vacuna), si el aviso tiene fecha.
  final DateTime? fecha;

  /// Solo en [TipoAviso.vacuna]: "Aftosa".
  final String? producto;

  int get cantidad => animalIds.length;
}

/// Días hacia adelante que mira un aviso con fecha.
const diasAvisoAdelante = 7;

/// Días de atraso hasta los que se avisa un parto.
const diasPartoAtrasado = 15;

/// Días después del servicio desde los que se avisa que falta el tacto.
const diasParaTacto = 45;

/// Calcula los avisos de [rebano] (ya calculado en [hoy]). Solo cuentan los
/// animales en la finca, salvo el aviso de los que no aparecen.
///
/// [marcasSinFierro]: dueños sin fierro propio (sus animales no se marcan).
List<Aviso> avisosDeHoy(
  List<AnimalCalculado> rebano,
  DateTime hoy,
  ReglasFinca reglas, {
  Set<String> marcasSinFierro = const {},
}) {
  final hoyDia = soloDia(hoy);
  final enFinca = rebano.where((a) => a.enFinca.estado.esta).toList();
  final avisos = <Aviso>[];

  // Por parir: preñadas que paren en 7 días o están atrasadas hasta 15.
  final porParir = [
    for (final a in enFinca)
      if (a.reproductivo.estaPrenada)
        if (a.reproductivo.fechaProbableParto case final f?)
          if (diasEntre(hoyDia, f) case final d
              when d <= diasAvisoAdelante && d >= -diasPartoAtrasado)
            (a.id, f),
  ];
  if (porParir.isNotEmpty) {
    avisos.add(_conFechas(TipoAviso.porParir, porParir, hoyDia));
  }

  // Vacunas: la última dosis de cada producto con próxima en 7 días o vencida.
  final vacunas = <String, List<(String, DateTime)>>{};
  final nombres = <String, String>{};
  for (final a in enFinca) {
    final ultimaPorProducto = <String, DatosVacuna>{};
    for (final e in a.vigentes) {
      if (e.datos case final DatosVacuna v) {
        ultimaPorProducto[_clave(v.producto)] = v;
      }
    }
    for (final MapEntry(key: clave, value: v) in ultimaPorProducto.entries) {
      final proxima = v.proxima;
      if (proxima != null && diasEntre(hoyDia, proxima) <= diasAvisoAdelante) {
        (vacunas[clave] ??= []).add((a.id, proxima));
        nombres.putIfAbsent(clave, v.producto.trim);
      }
    }
  }
  for (final MapEntry(key: clave, value: lista) in vacunas.entries) {
    avisos.add(
      _conFechas(TipoAviso.vacuna, lista, hoyDia, producto: nombres[clave]),
    );
  }

  // En retiro: hasta el último día de retiro de cada animal.
  final retiros = [
    for (final a in enFinca)
      if (finDeRetiro(a, hoyDia) case final f?) (a.id, f),
  ];
  if (retiros.isNotEmpty) {
    avisos.add(
      Aviso(
        tipo: TipoAviso.enRetiro,
        animalIds: [for (final r in retiros) r.$1]..sort(),
        urgencia: Urgencia.pendiente,
        fecha: retiros.map((r) => r.$2).reduce((a, b) => a.isAfter(b) ? a : b),
      ),
    );
  }

  void sinFecha(TipoAviso tipo, Iterable<AnimalCalculado> animales) {
    final ids = [for (final a in animales) a.id]..sort();
    if (ids.isNotEmpty) {
      avisos.add(
        Aviso(tipo: tipo, animalIds: ids, urgencia: Urgencia.pendiente),
      );
    }
  }

  sinFecha(
    TipoAviso.vacias,
    enFinca.where((a) => a.reproductivo.estado == EstadoReproductivo.vacia),
  );
  final servidas = [
    for (final a in enFinca)
      if (servidaSinTacto(a, hoyDia)) (a.id, a.reproductivo.desde!),
  ];
  if (servidas.isNotEmpty) {
    avisos.add(
      Aviso(
        tipo: TipoAviso.servidasSinTacto,
        animalIds: [for (final s in servidas) s.$1]..sort(),
        urgencia: Urgencia.pendiente,
        fecha: servidas
            .map((s) => s.$2)
            .reduce((a, b) => a.isBefore(b) ? a : b),
      ),
    );
  }
  sinFecha(TipoAviso.destetar, enFinca.where((a) => _paraDestetar(a, reglas)));
  sinFecha(
    TipoAviso.toretesParaDecidir,
    enFinca.where(
      (a) =>
          a.categoria == Categoria.torete &&
          cumplioMeses(a.animal, reglas.edadAdultoMeses, a.hoy, reglas),
    ),
  );
  sinFecha(
    TipoAviso.sinFierro,
    enFinca.where((a) => destetadoSinFierro(a, reglas, marcasSinFierro)),
  );
  sinFecha(
    TipoAviso.noAparecen,
    rebano.where((a) => a.enFinca.estado == EstadoEnFinca.noAparece),
  );

  return avisos..sort((a, b) {
    final porUrgencia = a.urgencia.index.compareTo(b.urgencia.index);
    if (porUrgencia != 0) return porUrgencia;
    final porTipo = a.tipo.index.compareTo(b.tipo.index);
    if (porTipo != 0) return porTipo;
    return (a.producto ?? '').compareTo(b.producto ?? '');
  });
}

/// Nació como ternero/a, cumplió la edad de destete y no tiene `destete`.
/// (Por la edad ya es torete o vaquilla; el aviso es para dejar el registro.)
bool _paraDestetar(AnimalCalculado a, ReglasFinca reglas) =>
    a.animal.categoriaAlRegistrar.esCria &&
    (a.categoria == Categoria.torete || a.categoria == Categoria.vaquilla) &&
    !tiene(a.vigentes, TipoEvento.destete) &&
    cumplioMeses(a.animal, reglas.edadDesteteMeses, a.hoy, reglas);

/// Ya destetado (tiene `destete` o cumplió la edad de destete), con
/// "Fierro puesto: No" y un dueño que tiene fierro. Los de "no sé" no
/// cuentan.
bool destetadoSinFierro(
  AnimalCalculado a,
  ReglasFinca reglas,
  Set<String> marcasSinFierro,
) =>
    a.animal.fierroPuesto == false &&
    !marcasSinFierro.contains(a.animal.marcaId) &&
    (tiene(a.vigentes, TipoEvento.destete) ||
        cumplioMeses(a.animal, reglas.edadDesteteMeses, a.hoy, reglas));

/// El día en que [a] sale del retiro (ya se puede vender), si en [hoy]
/// todavía está en retiro por una vacuna o un tratamiento con días de retiro.
/// Si hay varios, el último.
DateTime? finDeRetiro(AnimalCalculado a, DateTime hoy) {
  final hoyDia = soloDia(hoy);
  DateTime? fin;
  for (final e in a.vigentes) {
    final dias = switch (e.datos) {
      DatosVacuna(:final diasRetiro) => diasRetiro,
      DatosTratamiento(:final diasRetiro) => diasRetiro,
      _ => null,
    };
    if (dias == null || dias <= 0) continue;
    final libre = sumarDias(soloDia(e.fecha), dias);
    if (libre.isAfter(hoyDia) && (fin == null || libre.isAfter(fin))) {
      fin = libre;
    }
  }
  return fin;
}

/// Servida hace [diasParaTacto] días o más y sin tacto después.
bool servidaSinTacto(AnimalCalculado a, DateTime hoy) =>
    a.reproductivo.estado == EstadoReproductivo.servida &&
    a.reproductivo.desde != null &&
    diasEntre(a.reproductivo.desde!, soloDia(hoy)) >= diasParaTacto;

String _clave(String producto) => producto.trim().toLowerCase();

Aviso _conFechas(
  TipoAviso tipo,
  List<(String, DateTime)> lista,
  DateTime hoy, {
  String? producto,
}) {
  final primera = lista
      .map((x) => x.$2)
      .reduce((a, b) => a.isBefore(b) ? a : b);
  final d = diasEntre(hoy, primera);
  return Aviso(
    tipo: tipo,
    animalIds: [for (final x in lista) x.$1]..sort(),
    urgencia: d < 0
        ? Urgencia.atrasado
        : d == 0
        ? Urgencia.hoy
        : Urgencia.estaSemana,
    fecha: primera,
    producto: producto,
  );
}
