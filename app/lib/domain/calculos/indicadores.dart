/// Sección 8 de `04-reglas.md`: indicadores de cría por temporada de
/// servicio. La pantalla llega en la fase 4; las funciones quedan hechas.
///
/// Supuestos a confirmar con la finca (⚙):
/// - "Vacas en servicio": hembras de la finca al empezar la temporada que ya
///   eran vacas, o vaquillas con la edad adulta cumplida, o que tienen un
///   `servicio` anotado en la temporada.
/// - "Preñada": tacto preñada entre el inicio y 180 días después del fin, o
///   un parto en la ventana de parición (inicio + 283 días a fin + 283 días,
///   con 21 días de margen a cada lado).
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/finca.dart';
import 'animal_calculado.dart';
import 'categoria.dart';
import 'edad.dart';
import 'estado.dart';
import 'vigentes.dart';

/// Temporada de servicio (por ejemplo, de noviembre a febrero).
class Temporada {
  const Temporada(this.inicio, this.fin);

  /// La temporada que empieza en [mesInicio] de [anio] y termina al final de
  /// [mesFin] (del año siguiente si [mesFin] es antes que [mesInicio]).
  factory Temporada.deServicio(int anio, {int mesInicio = 11, int mesFin = 2}) {
    final anioFin = mesFin < mesInicio ? anio + 1 : anio;
    return Temporada(dia(anio, mesInicio, 1), dia(anioFin, mesFin + 1, 0));
  }

  final DateTime inicio;
  final DateTime fin;
}

/// Margen de días alrededor de la ventana de parición.
const diasMargenParicion = 21;

/// Días después del fin de la temporada en que todavía vale un tacto.
const diasTactoDespues = 180;

/// Partos con menos días que esto entre sí no cuentan para el intervalo
/// (mellizos o un parto anotado dos veces).
const diasMinimosEntrePartos = 180;

/// Embudo y porcentajes de una temporada.
class IndicadoresCria {
  const IndicadoresCria({
    required this.vacasEnServicio,
    required this.prenadas,
    required this.parieron,
    required this.llegaronAlDestete,
    required this.ternerosDestetados,
    required this.kilosDestetados,
    required this.intervaloEntrePartosMeses,
  });

  /// Embudo: vacas en servicio → preñadas → parieron → llegaron al destete.
  final int vacasEnServicio;
  final int prenadas;
  final int parieron;
  final int llegaronAlDestete;

  /// Crías de esos partos con `destete`.
  final int ternerosDestetados;

  /// Suma de los pesos al destete de esas crías.
  final double kilosDestetados;

  /// Promedio de meses entre partos seguidos (de todas las vacas, con toda
  /// la historia). `null` si ninguna vaca tiene dos partos.
  final double? intervaloEntrePartosMeses;

  double? _sobreVacas(num n) =>
      vacasEnServicio == 0 ? null : n / vacasEnServicio;

  /// Preñez %, como fracción (0,85 = 85 %).
  double? get prenez => _sobreVacas(prenadas);

  /// Destete %, como fracción.
  double? get destete => _sobreVacas(ternerosDestetados);

  /// Kilos destetados por vaca: el número clave.
  double? get kilosPorVaca => _sobreVacas(kilosDestetados);

  /// Pérdida en cada paso del embudo: [no se preñaron, no parieron, no
  /// llegaron al destete].
  List<int> get perdidas => [
    vacasEnServicio - prenadas,
    prenadas - parieron,
    parieron - llegaronAlDestete,
  ];
}

/// Indicadores de cría de [temporada] con todos los [animales] y [eventos]
/// de la finca.
IndicadoresCria indicadoresCria({
  required Iterable<Animal> animales,
  required Iterable<Evento> eventos,
  required Temporada temporada,
  required ReglasFinca reglas,
}) {
  final grupos = eventosPorAnimal(eventos);
  final vigentesDe = <String, List<Evento>>{
    for (final a in animales) a.id: eventosVigentes(grupos[a.id] ?? const []),
  };
  final porId = {for (final a in animales) a.id: a};

  final inicio = temporada.inicio;
  final fin = temporada.fin;
  final paricionDesde = sumarDias(
    inicio,
    ReglasFinca.diasGestacion - diasMargenParicion,
  );
  final paricionHasta = sumarDias(
    fin,
    ReglasFinca.diasGestacion + diasMargenParicion,
  );
  bool entre(DateTime f, DateTime desde, DateTime hasta) =>
      noDespues(desde, f) && noDespues(f, hasta);

  var enServicio = 0;
  var prenadas = 0;
  var parieron = 0;
  var llegaron = 0;
  var destetados = 0;
  var kilos = 0.0;
  final intervalos = <int>[];

  for (final a in animales) {
    if (a.sexo != Sexo.hembra) continue;
    final vigentes = vigentesDe[a.id]!;

    final partos = [
      for (final e in vigentes)
        if (e.tipo == TipoEvento.parto) e,
    ];
    for (var i = 1; i < partos.length; i++) {
      final dias = diasEntre(partos[i - 1].fecha, partos[i].fecha);
      if (dias >= diasMinimosEntrePartos) intervalos.add(dias);
    }

    if (!_enServicio(a, vigentes, temporada, reglas)) continue;
    enServicio++;

    final partosTemporada = [
      for (final p in partos)
        if (entre(p.fecha, paricionDesde, paricionHasta)) p,
    ];
    final tactoPrenada = vigentes.any(
      (e) =>
          e.datos is DatosPrenez &&
          (e.datos as DatosPrenez).resultado == ResultadoPrenez.prenada &&
          entre(e.fecha, inicio, sumarDias(fin, diasTactoDespues)),
    );
    if (tactoPrenada || partosTemporada.isNotEmpty) prenadas++;
    if (partosTemporada.isEmpty) continue;
    parieron++;

    var llego = false;
    for (final p in partosTemporada) {
      final criaId = (p.datos as DatosParto).criaId;
      if (criaId == null || !porId.containsKey(criaId)) continue;
      final destete = ultimoDe(vigentesDe[criaId]!, TipoEvento.destete);
      if (destete == null) continue;
      llego = true;
      destetados++;
      kilos += (destete.datos as DatosDestete).peso ?? 0;
    }
    if (llego) llegaron++;
  }

  return IndicadoresCria(
    vacasEnServicio: enServicio,
    prenadas: prenadas,
    parieron: parieron,
    llegaronAlDestete: llegaron,
    ternerosDestetados: destetados,
    kilosDestetados: kilos,
    intervaloEntrePartosMeses: intervalos.isEmpty
        ? null
        : intervalos.reduce((a, b) => a + b) /
              intervalos.length /
              ReglasFinca.diasPorMes,
  );
}

bool _enServicio(
  Animal a,
  List<Evento> vigentes,
  Temporada temporada,
  ReglasFinca reglas,
) {
  if (temporada.fin.isBefore(soloDia(a.fechaRegistro))) return false;
  final alInicio = hastaElDia(vigentes, temporada.inicio);
  if (!situacionEnFinca(alInicio, temporada.inicio, reglas).estado.esta) {
    return false;
  }
  final tuvoServicio = vigentes.any(
    (e) =>
        e.tipo == TipoEvento.servicio &&
        noDespues(temporada.inicio, e.fecha) &&
        noDespues(e.fecha, temporada.fin),
  );
  if (tuvoServicio) return true;
  return switch (categoriaDe(a, alInicio, temporada.inicio, reglas)) {
    Categoria.vaca => true,
    Categoria.vaquilla => cumplioMeses(
      a,
      reglas.edadAdultoMeses,
      temporada.inicio,
      reglas,
    ),
    _ => false,
  };
}
