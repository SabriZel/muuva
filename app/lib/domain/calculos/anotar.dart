/// Anotar rápido (sección 7 de `02-pantallas.md`): qué se puede anotar, a
/// quién, cuándo, qué va a pasar y lo que se guarda. Dart puro.
library;

import '../carga/texto.dart';
import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/finca.dart';
import 'animal_calculado.dart';
import 'avisos.dart';
import 'vigentes.dart';

/// Los 9 mosaicos de "¿Qué pasó?", en el orden del boceto (celular).
enum QueAnotar {
  parto('Anotar parto', '¿Qué vaca?'),
  destete('Anotar destete', '¿Qué terneros?'),
  vacuna('Anotar vacuna', '¿A quién?'),
  tratamiento('Anotar tratamiento', '¿Qué animal?'),
  pesaje('Anotar peso', '¿Qué animal?'),
  prenez('¿Está preñada?', '¿Qué vaca?'),
  compra('Anotar compra', '¿A quién le compraste?'),
  venta('Anotar venta', '¿Qué animales?'),
  baja('Murió o se perdió', '¿Qué animal?');

  const QueAnotar(this.titulo, this.quien);

  /// Título del formulario.
  final String titulo;

  /// La pregunta por el animal (o por el vendedor, en la compra).
  final String quien;

  /// Se puede elegir más de un animal.
  bool get varios => this == destete || this == vacuna || this == venta;

  /// En computadora se puede anotar a todo un lote.
  bool get aLote =>
      this == destete || this == vacuna || this == tratamiento || this == venta;

  /// Lleva un monto (solo lo ve y lo anota el dueño).
  bool get llevaPlata => this == compra || this == venta;
}

/// "¿Cuándo?": Hoy viene elegido.
enum Cuando {
  hoy('Hoy'),
  ayer('Ayer'),
  otroDia('Otro día');

  const Cuando(this.texto);
  final String texto;
}

/// El día de [cuando]: [otro] es el elegido en el calendario.
DateTime fechaDe(Cuando cuando, {required DateTime hoy, DateTime? otro}) =>
    switch (cuando) {
      Cuando.hoy => soloDia(hoy),
      Cuando.ayer => sumarDias(soloDia(hoy), -1),
      Cuando.otroDia => soloDia(otro ?? hoy),
    };

/// Si [a] se puede elegir para [que]. Solo los que están en la finca.
bool sePuedeElegir(QueAnotar que, AnimalCalculado a) {
  if (!a.enFinca.estado.esta) return false;
  final hembraGrande = a.animal.sexo == Sexo.hembra && !a.categoria.esCria;
  return switch (que) {
    QueAnotar.parto || QueAnotar.prenez => hembraGrande,
    QueAnotar.destete => paraDestetar(a),
    QueAnotar.compra => false,
    _ => true,
  };
}

/// Entró como cría y todavía no tiene `destete`.
bool paraDestetar(AnimalCalculado a) =>
    a.animal.categoriaAlRegistrar.esCria &&
    !a.vigentes.any((e) => e.tipo == TipoEvento.destete);

/// "Todos los de [edad]": las crías sin destete que ya cumplieron la edad de
/// destete de la finca.
List<AnimalCalculado> cumplieronDestete(
  Iterable<AnimalCalculado> rebano,
  ReglasFinca reglas,
) => [
  for (final a in rebano)
    if (a.enFinca.estado.esta &&
        paraDestetar(a) &&
        a.edad.seSabe &&
        a.edad.meses >= reglas.edadDesteteMeses)
      a,
];

/// Plata escrita como en Bolivia: "1.250", "1.250,50", "1250.5", "Bs 800".
/// Devuelve centavos; `null` si está vacío; lanza [FormatException] si no
/// es un monto.
int? leerMonto(String escrito) {
  var t = escrito.replaceAll(RegExp(r'[Bb][Ss]\.?|\s'), '');
  if (t.isEmpty) return null;
  if (!RegExp(r'^[0-9.,]+$').hasMatch(t)) {
    throw const FormatException('No es un monto');
  }
  if (t.contains(',')) {
    // La coma es la de los decimales; los puntos, de los miles.
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'\.\d{3}$').hasMatch(t) || '.'.allMatches(t).length > 1) {
    // "1.250" o "1.250.000": puntos de miles.
    t = t.replaceAll('.', '');
  }
  final n = double.tryParse(t);
  if (n == null || n <= 0) throw const FormatException('No es un monto');
  return (n * 100).round();
}

/// "Bs 1.250" o "Bs 1.250,50".
String textoPlata(int centavos) {
  final bs = centavos ~/ 100;
  final resto = centavos % 100;
  final miles = bs.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  return resto == 0
      ? 'Bs $miles'
      : 'Bs $miles,${resto.toString().padLeft(2, '0')}';
}

/// Reparte [total] (en unidades enteras: centavos o décimas de kg) según
/// [partes] (que suman 1). Lo que sobra del redondeo va al último.
List<int> repartir(int total, List<double> partes) {
  final res = [for (final p in partes) (total * p).round()];
  res[res.length - 1] += total - res.fold(0, (a, b) => a + b);
  return res;
}

/// Las partes de cada animal al vender varios juntos: por su último peso si
/// todos lo tienen; si no, iguales.
List<double> partesPorPeso(List<double?> pesos) {
  final todos = pesos.every((p) => p != null && p > 0);
  final suma = todos ? pesos.fold(0.0, (a, p) => a + p!) : pesos.length;
  return [for (final p in pesos) todos ? p! / suma : 1 / pesos.length];
}

/// Lo que se escribió en el formulario.
class BorradorAnotacion {
  const BorradorAnotacion({
    required this.que,
    required this.fecha,
    this.animalIds = const [],
    this.loteId,
    this.sexo,
    this.areteCria = '',
    this.peso = '',
    this.nota = '',
    this.producto = '',
    this.dosis = '',
    this.problema = '',
    this.diasRetiro = '',
    this.proxima,
    this.resultado,
    this.meses = '',
    this.reviso = '',
    this.otraPersona = '',
    this.monto = '',
    this.causa,
  });

  final QueAnotar que;
  final DateTime fecha;

  /// Los animales elegidos (o los del lote, si se anota a todo un lote).
  final List<String> animalIds;

  /// El lote, si se anota a todo un lote.
  final String? loteId;
  final Sexo? sexo;
  final String areteCria;

  /// Kilos: del pesaje, al nacer, al destete o de la venta (en total).
  final String peso;
  final String nota;
  final String producto;
  final String dosis;
  final String problema;
  final String diasRetiro;
  final DateTime? proxima;
  final ResultadoPrenez? resultado;
  final String meses;
  final String reviso;

  /// Vendedor (compra) o comprador (venta).
  final String otraPersona;

  /// Precio (compra) o lo que pagaron (venta), en total.
  final String monto;
  final CausaBaja? causa;
}

/// Los campos que pueden tener un error.
enum CampoAnotar {
  animal,
  fecha,
  sexo,
  peso,
  producto,
  problema,
  diasRetiro,
  proxima,
  resultado,
  meses,
  monto,
  causa,
}

abstract final class MensajesAnotar {
  static String faltaAnimal(QueAnotar q) => switch (q) {
    QueAnotar.parto || QueAnotar.prenez => 'Elige la vaca.',
    QueAnotar.destete => 'Elige al menos un ternero.',
    QueAnotar.vacuna || QueAnotar.venta => 'Elige al menos un animal.',
    _ => 'Elige el animal.',
  };
  static const fechaFutura = 'La fecha no puede ser después de hoy.';
  static const faltaSexo = 'Elige si es macho o hembra.';
  static const pesoRaro = 'Escribe los kilos con números, como 182 o 182,5.';
  static const faltaPeso = 'Escribe cuántos kilos pesó.';
  static const faltaProducto = 'Escribe qué vacuna le pusiste.';
  static const faltaProblema = 'Escribe qué tiene o qué le pusiste.';
  static const diasRaros = 'Escribe los días con números.';
  static const proximaPasada = 'La próxima dosis tiene que ser después.';
  static const faltaResultado = 'Elige Preñada o Vacía.';
  static const mesesRaros = 'Escribe los meses con números, del 1 al 9.';
  static const montoRaro = 'Escribe el monto con números, como 1.250.';
  static const faltaCausa = 'Elige qué pasó.';
}

/// Un evento para guardar, con su monto si lleva.
class EventoAnotado {
  const EventoAnotado(this.animalId, this.datos, {this.montoCentavos});
  final String animalId;
  final DatosEvento datos;
  final int? montoCentavos;
}

/// Lo que hay que guardar.
sealed class QueGuardar {
  const QueGuardar();
}

/// El parto (y la cría, si nació viva) va por `anotarParto`.
class GuardarParto extends QueGuardar {
  const GuardarParto({
    required this.madreId,
    required this.sexo,
    this.pesoNacer,
    this.areteCria,
    this.nota,
  });
  final String madreId;
  final Sexo sexo;
  final double? pesoNacer;
  final String? areteCria;
  final String? nota;
}

/// Uno o varios eventos (varios llevan el mismo `grupo_id`).
class GuardarEventos extends QueGuardar {
  const GuardarEventos(this.eventos, {this.loteId});
  final List<EventoAnotado> eventos;
  final String? loteId;
}

/// La compra no se guarda acá: abre Agregar animal con el vendedor y el día.
class CargarCompra extends QueGuardar {
  const CargarCompra({this.vendedor});
  final String? vendedor;
}

class RevisionAnotacion {
  const RevisionAnotacion(this.errores, this.guardar);
  final Map<CampoAnotar, String> errores;
  final QueGuardar? guardar;
  bool get vale => errores.isEmpty && guardar != null;
}

/// Revisa [b] y arma lo que se guarda. [rebano] da el último peso de cada
/// animal (para repartir una venta de varios).
RevisionAnotacion revisarAnotacion(
  BorradorAnotacion b, {
  required DateTime hoy,
  required Iterable<AnimalCalculado> rebano,
  bool puedePlata = false,
}) {
  final errores = <CampoAnotar, String>{};
  final que = b.que;
  final fecha = soloDia(b.fecha);
  if (fecha.isAfter(soloDia(hoy))) {
    errores[CampoAnotar.fecha] = MensajesAnotar.fechaFutura;
  }
  if (que != QueAnotar.compra && b.animalIds.isEmpty) {
    errores[CampoAnotar.animal] = MensajesAnotar.faltaAnimal(que);
  }

  double? kilos({bool obligatorio = false}) {
    if (b.peso.trim().isEmpty) {
      if (obligatorio) errores[CampoAnotar.peso] = MensajesAnotar.faltaPeso;
      return null;
    }
    final kg = numero(b.peso);
    if (kg == null || kg <= 0 || kg > 2000) {
      errores[CampoAnotar.peso] = MensajesAnotar.pesoRaro;
      return null;
    }
    return kg;
  }

  int? dias() {
    if (b.diasRetiro.trim().isEmpty) return null;
    final d = int.tryParse(b.diasRetiro.trim());
    if (d == null || d < 0 || d > 365) {
      errores[CampoAnotar.diasRetiro] = MensajesAnotar.diasRaros;
    }
    return d;
  }

  int? monto() {
    if (!puedePlata || !que.llevaPlata) return null;
    try {
      return leerMonto(b.monto);
    } on FormatException {
      errores[CampoAnotar.monto] = MensajesAnotar.montoRaro;
      return null;
    }
  }

  String? escrito(String t) => texto(t);

  QueGuardar? guardar;
  switch (que) {
    case QueAnotar.parto:
      final sexo = b.sexo;
      if (sexo == null) errores[CampoAnotar.sexo] = MensajesAnotar.faltaSexo;
      final kg = kilos();
      if (sexo != null && b.animalIds.isNotEmpty) {
        guardar = GuardarParto(
          madreId: b.animalIds.first,
          sexo: sexo,
          pesoNacer: kg,
          areteCria: escrito(b.areteCria),
          nota: escrito(b.nota),
        );
      }
    case QueAnotar.destete:
      // El peso al destete es de un ternero: con varios no se pide.
      final kg = b.animalIds.length == 1 ? kilos() : null;
      guardar = GuardarEventos([
        for (final id in b.animalIds) EventoAnotado(id, DatosDestete(peso: kg)),
      ], loteId: b.loteId);
    case QueAnotar.vacuna:
      final producto = escrito(b.producto);
      if (producto == null) {
        errores[CampoAnotar.producto] = MensajesAnotar.faltaProducto;
      }
      final proxima = b.proxima;
      if (proxima != null && !soloDia(proxima).isAfter(fecha)) {
        errores[CampoAnotar.proxima] = MensajesAnotar.proximaPasada;
      }
      final retiro = dias();
      if (producto != null) {
        final datos = DatosVacuna(
          producto: producto,
          dosis: escrito(b.dosis),
          proxima: proxima == null ? null : soloDia(proxima),
          diasRetiro: retiro,
        );
        guardar = GuardarEventos([
          for (final id in b.animalIds) EventoAnotado(id, datos),
        ], loteId: b.loteId);
      }
    case QueAnotar.tratamiento:
      final problema = escrito(b.problema);
      final producto = escrito(b.producto);
      if (problema == null && producto == null) {
        errores[CampoAnotar.problema] = MensajesAnotar.faltaProblema;
      }
      final retiro = dias();
      final datos = DatosTratamiento(
        problema: problema,
        producto: producto,
        dosis: escrito(b.dosis),
        diasRetiro: retiro,
      );
      guardar = GuardarEventos([
        for (final id in b.animalIds) EventoAnotado(id, datos),
      ], loteId: b.loteId);
    case QueAnotar.pesaje:
      final kg = kilos(obligatorio: true);
      if (kg != null) {
        guardar = GuardarEventos([
          for (final id in b.animalIds) EventoAnotado(id, DatosPesaje(kg: kg)),
        ]);
      }
    case QueAnotar.prenez:
      final resultado = b.resultado;
      if (resultado == null) {
        errores[CampoAnotar.resultado] = MensajesAnotar.faltaResultado;
      }
      double? meses;
      if (resultado == ResultadoPrenez.prenada && b.meses.trim().isNotEmpty) {
        meses = numero(b.meses);
        if (meses == null || meses < 1 || meses > 9.5) {
          errores[CampoAnotar.meses] = MensajesAnotar.mesesRaros;
          meses = null;
        }
      }
      if (resultado != null) {
        final datos = DatosPrenez(
          resultado: resultado,
          meses: meses,
          reviso: escrito(b.reviso),
        );
        guardar = GuardarEventos([
          for (final id in b.animalIds) EventoAnotado(id, datos),
        ]);
      }
    case QueAnotar.compra:
      guardar = CargarCompra(vendedor: escrito(b.otraPersona));
    case QueAnotar.venta:
      final kg = kilos();
      final plata = monto();
      final ids = b.animalIds;
      if (ids.isNotEmpty) {
        final porId = {for (final a in rebano) a.id: a};
        final partes = partesPorPeso([
          for (final id in ids) porId[id]?.ultimoPeso?.kg,
        ]);
        final decimas = kg == null ? null : repartir((kg * 10).round(), partes);
        final centavos = plata == null ? null : repartir(plata, partes);
        guardar = GuardarEventos([
          for (var i = 0; i < ids.length; i++)
            EventoAnotado(
              ids[i],
              DatosVenta(
                comprador: escrito(b.otraPersona),
                kg: decimas == null ? null : decimas[i] / 10,
              ),
              montoCentavos: centavos?[i],
            ),
        ], loteId: b.loteId);
      }
    case QueAnotar.baja:
      final causa = b.causa;
      if (causa == null) errores[CampoAnotar.causa] = MensajesAnotar.faltaCausa;
      if (causa != null) {
        guardar = GuardarEventos([
          for (final id in b.animalIds)
            EventoAnotado(id, DatosBaja(causa: causa, nota: escrito(b.nota))),
        ]);
      }
  }
  return RevisionAnotacion(errores, errores.isEmpty ? guardar : null);
}

/// La línea de abajo del formulario: qué va a pasar al guardar.
String queVaAPasar(
  BorradorAnotacion b, {
  required ReglasFinca reglas,
  Iterable<AnimalCalculado> rebano = const [],
}) {
  final n = b.animalIds.length;
  final varios = n > 1;
  switch (b.que) {
    case QueAnotar.parto:
      return 'Se crea su ficha solita, unida a la madre.';
    case QueAnotar.destete:
      return varios
          ? 'Se anota a los $n. Pasan a torete o vaquilla y suman a los '
                'kilos destetados por vaca.'
          : 'Pasa a torete o vaquilla y suma a los kilos destetados por vaca.';
    case QueAnotar.vacuna:
      final proxima = b.proxima;
      final aQuien = varios ? 'Se anota a los $n animales. ' : '';
      return proxima == null
          ? '${aQuien}Queda en su historia.'
          : '${aQuien}Te avisamos cuando se acerque la próxima dosis '
                '(${fechaCorta(proxima, hoy: b.fecha)}).';
    case QueAnotar.tratamiento:
      return varios
          ? 'Se anota a los $n animales. Queda en su historia.'
          : 'Queda en su historia.';
    case QueAnotar.pesaje:
      return 'Queda como su último peso y se ve cuánto gana por día.';
    case QueAnotar.prenez:
      if (b.resultado == ResultadoPrenez.vacia) {
        return 'Queda Vacía hasta el próximo servicio o tacto.';
      }
      final meses = numero(b.meses);
      if (b.resultado == ResultadoPrenez.prenada && meses != null) {
        final parto = sumarDias(
          soloDia(b.fecha),
          (ReglasFinca.diasGestacion - meses * ReglasFinca.diasPorMes).round(),
        );
        return 'Queda Preñada. Pariría más o menos el '
            '${fechaCorta(parto, hoy: b.fecha)}.';
      }
      return 'Queda Preñada o Vacía según lo que elijas.';
    case QueAnotar.compra:
      return 'Después cargas los animales que llegaron: entran al stock.';
    case QueAnotar.venta:
      final retiro = enRetiroAlVender(b, rebano);
      final ojo = retiro == null
          ? ''
          : '${retiro.n == 1 ? (varios ? 'Uno está' : 'Está') : '${retiro.n} están'}'
                ' en retiro hasta el ${fechaCorta(retiro.hasta, hoy: b.fecha)}: '
                'todavía no conviene venderl${retiro.n == 1 ? 'o' : 'os'}. ';
      return ojo +
          (varios
              ? 'Salen del stock. El peso y la plata se reparten entre los $n '
                    'por su último peso.'
              : 'Sale del stock.');
    case QueAnotar.baja:
      if (b.causa == CausaBaja.noAparece) {
        return 'Queda como "no aparece" ${reglas.diasNoAparece} días. Si '
            'aparece, se marca de nuevo y vuelve al stock.';
      }
      return 'Sale del stock.';
  }
}

/// En una venta: cuántos de los elegidos siguen en retiro en la fecha de
/// la venta y hasta cuándo (el último). `null` si ninguno.
({int n, DateTime hasta})? enRetiroAlVender(
  BorradorAnotacion b,
  Iterable<AnimalCalculado> rebano,
) {
  if (b.que != QueAnotar.venta) return null;
  final ids = b.animalIds.toSet();
  var n = 0;
  DateTime? hasta;
  for (final a in rebano) {
    if (!ids.contains(a.id)) continue;
    final fin = finDeRetiro(a, b.fecha);
    if (fin == null) continue;
    n++;
    if (hasta == null || fin.isAfter(hasta)) hasta = fin;
  }
  return hasta == null ? null : (n: n, hasta: hasta);
}

/// El aviso de abajo al guardar: "Parto guardado".
String guardadoDe(QueAnotar que, int cuantos) {
  final que_ = switch (que) {
    QueAnotar.parto => 'Parto guardado',
    QueAnotar.destete => 'Destete guardado',
    QueAnotar.vacuna => 'Vacuna guardada',
    QueAnotar.tratamiento => 'Tratamiento guardado',
    QueAnotar.pesaje => 'Peso guardado',
    QueAnotar.prenez => 'Tacto guardado',
    QueAnotar.compra => 'Compra guardada',
    QueAnotar.venta => 'Venta guardada',
    QueAnotar.baja => 'Baja guardada',
  };
  return cuantos > 1 ? '$que_ ($cuantos animales)' : que_;
}

/// Animales que entraron por un evento que después se deshizo: la cría de
/// un parto anulado (si ningún parto vigente la nombra) o el animal comprado
/// cuya compra se anuló (y no tiene otra vigente). Ya no cuentan.
Set<String> entradasDeshechas(Iterable<Animal> animales, List<Evento> eventos) {
  final anulados = idsAnulados(eventos);
  final criaEnParto = <String, bool>{}; // cría → tiene un parto vigente
  final compras = <String, bool>{}; // animal → tiene una compra vigente
  for (final e in eventos) {
    final vigente = !anulados.contains(e.id);
    switch (e.datos) {
      case DatosParto(:final criaId?):
        criaEnParto[criaId] = (criaEnParto[criaId] ?? false) || vigente;
      case DatosCompra():
        final id = e.animalId;
        if (id != null) compras[id] = (compras[id] ?? false) || vigente;
      default:
    }
  }
  return {
    for (final a in animales)
      if ((a.origen == OrigenAnimal.nacido && criaEnParto[a.id] == false) ||
          (a.origen == OrigenAnimal.comprado && compras[a.id] == false))
        a.id,
  };
}
