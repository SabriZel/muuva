/// Lo que se va a guardar al cargar animales desde Excel o desde otra app,
/// ya traducido a Muuva y revisado. El repositorio lo guarda en una sola
/// transacción.
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/marca_lote.dart';

/// Un evento a guardar. Las ventas llevan su monto en [montoCentavos].
class EventoACargar {
  const EventoACargar({
    required this.id,
    required this.animalId,
    required this.fecha,
    required this.datos,
    this.grupoId,
    this.montoCentavos,
    this.detallePlata,
  });

  final String id;
  final String animalId;
  final DateTime fecha;
  final DatosEvento datos;
  final String? grupoId;
  final int? montoCentavos;
  final String? detallePlata;
}

/// Una foto a guardar: [archivo] es su nombre dentro de lo que se subió.
class FotoACargar {
  const FotoACargar({
    required this.animalId,
    required this.archivo,
    required this.fecha,
  });

  final String animalId;
  final String archivo;
  final DateTime fecha;
}

/// Qué tan grave es lo que se encontró al revisar.
enum Gravedad {
  /// No se puede cargar así: queda afuera.
  rojo,

  /// Se carga, pero conviene revisarlo.
  ambar,
}

/// Lo que hay que mirar antes de cargar.
enum TipoRevision {
  faltaNumero('Falta la identificación'),
  categoriaRara('No se entiende qué es'),
  repetido('Identificación repetida'),
  sinMadre('No se encontró la madre'),
  fechaRara('Fecha mal escrita'),
  senaRara('Seña que no es sí o no'),
  pesoRaro('Peso raro'),
  terneroMarcado('Ternero con fierro'),
  numeroRaro('Identificación rara'),
  reclasificado('Evento que se cambió de tipo'),
  otro('Otros avisos');

  const TipoRevision(this.titulo);
  final String titulo;
}

/// Algo que se encontró al revisar, de un animal o de una fila.
class Revision {
  const Revision({
    required this.tipo,
    required this.gravedad,
    required this.texto,
    this.animalId,
    this.clave,
    this.fila,
  });

  final TipoRevision tipo;
  final Gravedad gravedad;

  /// En palabras simples: "Subió 13 kg en 1 día (344 → 357 kg)".
  final String texto;
  final String? animalId;

  /// Cómo se llama el animal en la otra app (para corregirlo antes de cargar).
  final String? clave;

  /// Número de fila en la planilla (1 = la primera), si viene de Excel.
  final int? fila;
}

/// Todo lo que se va a guardar.
class PlanCarga {
  const PlanCarga({
    this.marcas = const [],
    this.lotes = const [],
    this.animales = const [],
    this.eventos = const [],
    this.fotos = const [],
    this.edadDesteteMeses,
  });

  /// Solo las marcas nuevas (las que ya están en la finca no van).
  final List<Marca> marcas;

  /// Solo los lotes nuevos.
  final List<Lote> lotes;
  final List<Animal> animales;
  final List<EventoACargar> eventos;
  final List<FotoACargar> fotos;

  /// Si la otra app traía la edad de destete de la finca.
  final int? edadDesteteMeses;

  int cuantos(TipoEvento tipo) =>
      eventos.where((e) => e.datos.tipo == tipo).length;
}

/// Un pesaje de un animal, para buscar saltos raros.
typedef PesoFechado = ({DateTime fecha, double kg});

/// Más que esto por día es raro (ver `07-importar-excel.md`).
const subidaRaraPorDia = 2.0;
const bajadaRaraPorDia = 1.0;

/// Los saltos raros entre pesajes seguidos de un animal: sube más de 2 kg
/// por día, baja más de 1 kg por día, o dos pesos distintos el mismo día.
List<String> saltosDePeso(List<PesoFechado> pesos) {
  final orden = [...pesos]..sort((a, b) => a.fecha.compareTo(b.fecha));
  final raros = <String>[];
  for (var i = 1; i < orden.length; i++) {
    final antes = orden[i - 1];
    final ahora = orden[i];
    final dias = diasEntre(antes.fecha, ahora.fecha);
    final cambio = ahora.kg - antes.kg;
    final pesosTexto =
        '${_kg(antes.kg)} → ${_kg(ahora.kg)} kg, '
        '${_fecha(antes.fecha)} → ${_fecha(ahora.fecha)}';
    if (dias == 0) {
      if (cambio != 0) {
        raros.add('Dos pesos distintos el mismo día ($pesosTexto)');
      }
      continue;
    }
    final porDia = cambio / dias;
    if (porDia > subidaRaraPorDia || porDia < -bajadaRaraPorDia) {
      final verbo = cambio > 0 ? 'Subió' : 'Bajó';
      final cuanto = _kg(cambio.abs());
      final enDias = dias == 1 ? '1 día' : '$dias días';
      raros.add('$verbo $cuanto kg en $enDias ($pesosTexto)');
    }
  }
  return raros;
}

String _kg(double kg) => kg == kg.roundToDouble()
    ? kg.toStringAsFixed(0)
    : kg.toStringAsFixed(1).replaceAll('.', ',');

String _fecha(DateTime f) =>
    '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}';
