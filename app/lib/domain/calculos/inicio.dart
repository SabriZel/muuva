/// Lo que muestran Inicio (`02-pantallas.md`, sección 2) y el Resumen
/// simple de la fase 1: contadores, textos de los avisos, la tabla "Por
/// parir pronto", los nacimientos por mes y las bajas del año.
library;

import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/finca.dart';
import 'animal_calculado.dart';
import 'avisos.dart';
import 'estado.dart';

/// Los tres contadores grandes de Inicio. Vaquillas, toretes y novillos se
/// cuentan aparte (en Mis animales y en el Resumen).
class ContadoresInicio {
  const ContadoresInicio({
    required this.vacas,
    required this.terneros,
    required this.toros,
  });

  factory ContadoresInicio.de(List<AnimalCalculado> rebano) {
    final porCategoria = contarPorCategoria(rebano);
    return ContadoresInicio(
      vacas: porCategoria[Categoria.vaca] ?? 0,
      terneros:
          (porCategoria[Categoria.ternero] ?? 0) +
          (porCategoria[Categoria.ternera] ?? 0),
      toros: porCategoria[Categoria.toro] ?? 0,
    );
  }

  final int vacas;

  /// Terneros y terneras al pie.
  final int terneros;
  final int toros;
}

/// Animales en la finca de cada categoría (las que no tienen, no están).
Map<Categoria, int> contarPorCategoria(List<AnimalCalculado> rebano) {
  final cuenta = <Categoria, int>{};
  for (final a in rebano) {
    if (!a.enFinca.estado.esta) continue;
    cuenta.update(a.categoria, (n) => n + 1, ifAbsent: () => 1);
  }
  return cuenta;
}

/// "Buenos días" hasta las 12, "Buenas tardes" hasta las 19, después
/// "Buenas noches".
String saludo(DateTime ahora) => switch (ahora.hour) {
  < 12 => 'Buenos días',
  < 19 => 'Buenas tardes',
  _ => 'Buenas noches',
};

/// "Sábado 19 de diciembre".
String fechaLarga(DateTime fecha) {
  const dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];
  const meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  return '${dias[fecha.weekday - 1]} ${fecha.day} de ${meses[fecha.month - 1]}';
}

// ----------------------------------------------------------------- avisos

/// Título y detalle de la tarjeta de un aviso.
typedef TextoAviso = ({String titulo, String detalle});

String _n(int n, String uno, String varios) => '$n ${n == 1 ? uno : varios}';

/// "en 5 días", "mañana", "hoy", "hace 3 días".
String cuandoEs(DateTime fecha, DateTime hoy) {
  final d = diasEntre(soloDia(hoy), soloDia(fecha));
  return switch (d) {
    0 => 'hoy',
    1 => 'mañana',
    -1 => 'ayer',
    > 1 => 'en $d días',
    _ => 'hace ${-d} días',
  };
}

/// Lo que dice la tarjeta de [aviso] en [hoy].
TextoAviso textoDeAviso(Aviso aviso, DateTime hoy, ReglasFinca reglas) {
  final n = aviso.cantidad;
  final fecha = aviso.fecha;
  return switch (aviso.tipo) {
    TipoAviso.porParir => (
      titulo: '${_n(n, 'vaca', 'vacas')} por parir',
      detalle: switch (aviso.urgencia) {
        _ when fecha == null => 'Esta semana',
        Urgencia.atrasado =>
          'Ya pasó la fecha de una (${fechaCorta(fecha, hoy: hoy)})',
        Urgencia.hoy => 'Hoy',
        _ => 'Esta semana · la primera el ${fechaCorta(fecha, hoy: hoy)}',
      },
    ),
    TipoAviso.vacuna => (
      titulo: 'Vacuna de ${aviso.producto}',
      detalle:
          '${_n(n, 'animal', 'animales')} · '
          '${aviso.urgencia == Urgencia.atrasado ? 'venció ' : ''}'
          '${cuandoEs(fecha!, hoy)}',
    ),
    TipoAviso.enRetiro => (
      titulo: '${_n(n, 'animal', 'animales')} en retiro',
      detalle: 'No vender hasta el ${fechaCorta(fecha!, hoy: hoy)}',
    ),
    TipoAviso.vacias => (
      titulo: _n(n, 'vaca vacía', 'vacas vacías'),
      detalle: 'Revisar o vender',
    ),
    TipoAviso.servidasSinTacto => (
      titulo: '${_n(n, 'vaca servida', 'vacas servidas')} sin tacto',
      detalle:
          '${n == 1 ? 'Servida' : 'Servidas'} hace más de $diasParaTacto días',
    ),
    TipoAviso.destetar => (
      titulo: '${_n(n, 'ternero', 'terneros')} para destetar',
      detalle:
          '${n == 1 ? 'Cumplió' : 'Cumplieron'} ${reglas.edadDesteteMeses} meses',
    ),
    TipoAviso.toretesParaDecidir => (
      titulo: '${_n(n, 'torete', 'toretes')} para decidir',
      detalle:
          '¿Toro o novillo? · ${n == 1 ? 'cumplió' : 'cumplieron'} '
          '${reglas.edadAdultoMeses} meses',
    ),
    TipoAviso.sinFierro => (
      titulo: '${_n(n, 'animal destetado', 'animales destetados')} sin fierro',
      detalle: '${n == 1 ? 'Ponerle' : 'Ponerles'} el fierro de su dueño',
    ),
    TipoAviso.noAparecen => (
      titulo: n == 1 ? '1 animal no aparece' : '$n animales no aparecen',
      detalle: 'Si aparece, anótalo en su ficha',
    ),
  };
}

// --------------------------------------------------------- por parir pronto

/// Una fila de la tabla "Por parir pronto".
typedef PorParirPronto = ({AnimalCalculado animal, DateTime fecha, int falta});

/// Preñadas en la finca con fecha probable dentro de los días de "Por
/// parir" de la finca, o atrasadas hasta [diasPartoAtrasado]; la más
/// próxima primero. `falta` es negativo si ya pasó la fecha.
List<PorParirPronto> porParirPronto(
  List<AnimalCalculado> rebano,
  DateTime hoy,
  ReglasFinca reglas,
) {
  final hoyDia = soloDia(hoy);
  final filas = <PorParirPronto>[
    for (final a in rebano)
      if (a.enFinca.estado.esta && a.reproductivo.estaPrenada)
        if (a.reproductivo.fechaProbableParto case final f?)
          if (diasEntre(hoyDia, f) case final d
              when d <= reglas.diasPorParir && d >= -diasPartoAtrasado)
            (animal: a, fecha: f, falta: d),
  ];
  return filas..sort((a, b) => a.fecha.compareTo(b.fecha));
}

/// "3 días", "mañana", "hoy", "pasó hace 2 días".
String textoFalta(int falta) => switch (falta) {
  0 => 'Hoy',
  1 => 'Mañana',
  > 1 => '$falta días',
  -1 => 'Pasó ayer',
  _ => 'Pasó hace ${-falta} días',
};

// ------------------------------------------------------------ nacimientos

/// Animales nacidos en la finca en cada mes de [anio] (enero primero),
/// según su fecha de nacimiento. No cuentan los comprados ni los de fecha
/// aproximada; sí los que después se vendieron o murieron.
List<int> nacimientosPorMes(List<AnimalCalculado> rebano, int anio) {
  final meses = List.filled(12, 0);
  for (final a in rebano) {
    final animal = a.animal;
    final nace = animal.fechaNacimiento;
    if (nace == null || nace.year != anio) continue;
    if (animal.nacimientoAproximado) continue;
    if (animal.origen == OrigenAnimal.comprado) continue;
    meses[nace.month - 1]++;
  }
  return meses;
}

// ----------------------------------------------------------------- resumen

/// Bajas de un año: lo que salió de la finca.
class BajasDelAnio {
  const BajasDelAnio({
    this.vendidos = 0,
    this.murieron = 0,
    this.noAparecen = 0,
  });

  final int vendidos;

  /// Murieron, robo, accidente: toda baja que no es "no aparece".
  final int murieron;

  /// No aparecen (todavía) o ya se dan por perdidos.
  final int noAparecen;

  int get total => vendidos + murieron + noAparecen;
}

/// Las bajas con fecha en [anio].
BajasDelAnio bajasDelAnio(List<AnimalCalculado> rebano, int anio) {
  var vendidos = 0;
  var murieron = 0;
  var noAparecen = 0;
  for (final a in rebano) {
    final desde = a.enFinca.desde;
    if (desde == null || desde.year != anio) continue;
    switch (a.enFinca.estado) {
      case EstadoEnFinca.vendido:
        vendidos++;
      case EstadoEnFinca.murio:
        murieron++;
      case EstadoEnFinca.perdido || EstadoEnFinca.noAparece:
        noAparecen++;
      case EstadoEnFinca.enLaFinca:
        break;
    }
  }
  return BajasDelAnio(
    vendidos: vendidos,
    murieron: murieron,
    noAparecen: noAparecen,
  );
}

/// Las categorías en el orden del Resumen.
const categoriasDelResumen = [
  Categoria.vaca,
  Categoria.vaquilla,
  Categoria.ternera,
  Categoria.ternero,
  Categoria.torete,
  Categoria.novillo,
  Categoria.toro,
];

/// Nombre en plural de [c]: "Vacas", "Toretes".
String pluralDe(Categoria c) => switch (c) {
  Categoria.ternera => 'Terneras',
  Categoria.vaquilla => 'Vaquillas',
  Categoria.vaca => 'Vacas',
  Categoria.ternero => 'Terneros',
  Categoria.torete => 'Toretes',
  Categoria.toro => 'Toros',
  Categoria.novillo => 'Novillos',
};
