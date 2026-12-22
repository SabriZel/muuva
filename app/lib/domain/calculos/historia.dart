/// "Su historia" en la ficha: cada evento con su título, detalle y fecha.
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';

/// Una línea de "Su historia".
class LineaHistoria {
  const LineaHistoria({
    required this.tipo,
    required this.titulo,
    required this.detalle,
    required this.fecha,
    this.evento,
    this.anulado = false,
  });

  /// `null` en la línea de "Nació" o "Se cargó", que no es un evento.
  final Evento? evento;
  final TipoEvento tipo;
  final String titulo;

  /// Puede ir vacío.
  final String detalle;
  final DateTime fecha;

  /// Se muestra tachado.
  final bool anulado;
}

/// Nombres para contar la historia: los lotes y los animales que se nombran
/// (toro del servicio, cría del parto) por id.
class NombresHistoria {
  const NombresHistoria({this.lotes = const {}, this.animales = const {}});

  /// Id de lote → "Lote 3".
  final Map<String, String> lotes;

  /// Id de animal → "Bravo (marca 004)".
  final Map<String, String> animales;
}

/// Texto corto de un animal para nombrarlo en la historia de otro: "Bravo
/// (identificación 004)", "identificación 157" o "sin marcar".
String nombreCorto(Animal a) {
  final nombre = a.nombre;
  final numero = a.numero;
  if (nombre != null && nombre.isNotEmpty) {
    return numero == null ? nombre : '$nombre (identificación $numero)';
  }
  return numero == null ? 'sin marcar' : 'identificación $numero';
}

/// La historia de [animal], del más nuevo al más viejo. [eventos] son los
/// suyos sin las anulaciones; [anulados] los ids de los anulados. Las
/// [crias] que no salen de un parto anotado (se agregaron a mano) van como
/// "Su cría". Al final va cómo llegó: "Nació" o "Se cargó en Muuva".
List<LineaHistoria> historiaDe(
  Animal animal,
  List<Evento> eventos, {
  required Set<String> anulados,
  NombresHistoria nombres = const NombresHistoria(),
  Animal? madre,
  List<Animal> crias = const [],
}) {
  final deParto = {
    for (final e in eventos)
      if (e.datos case DatosParto(:final criaId?) when !anulados.contains(e.id))
        criaId,
  };
  final lineas = [
    for (final e in eventos)
      if (e.tipo != TipoEvento.anulacion)
        _linea(e, nombres, anulado: anulados.contains(e.id)),
    for (final c in crias)
      if (!deParto.contains(c.id)) _deCria(c),
  ]..sort((a, b) => b.fecha.compareTo(a.fecha));
  final llegada = _llegada(animal, madre);
  if (llegada != null) lineas.add(llegada);
  return lineas;
}

LineaHistoria _deCria(Animal c) => LineaHistoria(
  tipo: TipoEvento.parto,
  titulo: 'Su cría',
  detalle: [
    if (c.sexo == Sexo.hembra) 'Ternera' else 'Ternero',
    if (c.numero case final n?) 'identificación $n' else 'sin marcar',
    if (c.nacimientoAproximado || c.fechaNacimiento == null) 'fecha aprox.',
  ].join(' · '),
  fecha: c.fechaNacimiento ?? c.fechaRegistro,
);

LineaHistoria? _llegada(Animal a, Animal? madre) {
  switch (a.origen) {
    case OrigenAnimal.nacido:
      final n = madre?.numero;
      return LineaHistoria(
        tipo: TipoEvento.parto,
        titulo: 'Nació',
        detalle: n == null
            ? ''
            : '${a.sexo == Sexo.hembra ? 'Hija' : 'Hijo'} de la $n',
        fecha: a.fechaNacimiento ?? a.fechaRegistro,
      );
    case OrigenAnimal.cargado:
      return LineaHistoria(
        tipo: TipoEvento.otro,
        titulo: 'Se cargó en Muuva',
        detalle: '',
        fecha: a.fechaRegistro,
      );
    case OrigenAnimal.comprado:
      return null;
  }
}

LineaHistoria _linea(Evento e, NombresHistoria n, {required bool anulado}) {
  final (titulo, detalle) = textoDeEvento(e.datos, n);
  return LineaHistoria(
    evento: e,
    tipo: e.tipo,
    titulo: titulo,
    detalle: detalle,
    fecha: e.fecha,
    anulado: anulado,
  );
}

/// Título y detalle de un evento: ("Está preñada", "de 3 meses · Revisó:
/// Dr. Pérez"), ("Pasó al Lote 3", "").
(String, String) textoDeEvento(
  DatosEvento datos, [
  NombresHistoria n = const NombresHistoria(),
]) {
  String unir(List<String?> partes) =>
      partes.whereType<String>().where((p) => p.isNotEmpty).join(' · ');
  String? kilos(double? kg) => kg == null ? null : textoKilos(kg);

  return switch (datos) {
    DatosParto(
      :final nacioVivo,
      :final sexo,
      :final pesoNacer,
      :final criaId,
    ) =>
      (
        'Parió',
        nacioVivo
            ? unir([
                switch (sexo) {
                  Sexo.hembra => 'Ternera',
                  Sexo.macho => 'Ternero macho',
                  null => 'Cría',
                },
                criaId == null ? null : n.animales[criaId],
                if (pesoNacer != null) '${kilos(pesoNacer)} al nacer',
              ])
            : 'La cría nació muerta',
      ),
    DatosDestete(:final peso) => ('Destete', unir([kilos(peso)])),
    DatosServicio(:final forma, :final toroId, :final pajuela) => (
      'Servicio',
      unir([
        switch (forma) {
          FormaServicio.monta => 'Monta natural',
          FormaServicio.iatf => 'Inseminación (IATF)',
          null => null,
        },
        if (toroId != null)
          'con el toro ${n.animales[toroId] ?? 'de la finca'}',
        if (pajuela != null) 'pajuela $pajuela',
      ]),
    ),
    DatosPrenez(:final resultado, :final meses, :final reviso) =>
      resultado == ResultadoPrenez.prenada
          ? (
              'Está preñada',
              unir([
                if (meses != null) 'de ${_numero(meses)} meses',
                if (reviso != null) 'Revisó: $reviso',
              ]),
            )
          : (
              'Revisión: no está preñada',
              unir([if (reviso != null) 'Revisó: $reviso']),
            ),
    DatosVacuna(
      :final producto,
      :final dosis,
      :final proxima,
      :final diasRetiro,
    ) =>
      (
        'Vacuna $producto',
        unir([
          dosis,
          if (proxima != null) 'próxima: ${fechaCorta(proxima)}',
          _retiro(diasRetiro),
        ]),
      ),
    DatosTratamiento(
      :final problema,
      :final producto,
      :final dosis,
      :final diasRetiro,
    ) =>
      ('Tratamiento', unir([problema, producto, dosis, _retiro(diasRetiro)])),
    DatosPesaje(:final kg) => ('Pesaje', textoKilos(kg)),
    DatosMovimiento(:final loteNuevoId) => (
      'Pasó al ${n.lotes[loteNuevoId] ?? 'otro lote'}',
      '',
    ),
    DatosCastracion() => ('Castrado', 'Pasa a novillo'),
    DatosReproductor() => ('Queda como toro', ''),
    DatosCompra(:final vendedor, :final kg) => (
      'Compra',
      unir([if (vendedor != null) 'A $vendedor', kilos(kg)]),
    ),
    DatosVenta(:final comprador, :final kg) => (
      'Venta',
      unir([if (comprador != null) 'A $comprador', kilos(kg)]),
    ),
    DatosBaja(:final causa, :final nota) => (
      switch (causa) {
        CausaBaja.enfermedad => 'Murió de enfermedad',
        CausaBaja.parto => 'Murió en el parto',
        CausaBaja.noAparece => 'No aparece',
        CausaBaja.accidente => 'Murió por accidente',
        CausaBaja.robo => 'Robo',
        CausaBaja.otra => 'Baja',
      },
      unir([nota]),
    ),
    DatosAparecio() => ('Volvió a aparecer', ''),
    DatosAborto(:final nota) => ('Malparió', unir([nota])),
    DatosNota(:final texto) => ('Nota', texto),
    DatosAnulacion(:final motivo) => ('Anulación', unir([motivo])),
    DatosOtro(:final codigo) => (_mayuscula(codigo.replaceAll('_', ' ')), ''),
  };
}

String? _retiro(int? dias) => dias == null ? null : 'Retiro: $dias días';

String _numero(double n) => n == n.roundToDouble()
    ? n.toStringAsFixed(0)
    : n.toStringAsFixed(1).replaceAll('.', ',');

String _mayuscula(String t) =>
    t.isEmpty ? t : '${t[0].toUpperCase()}${t.substring(1)}';

/// Cuántos partos vigentes tiene (para la tarjeta "Partos").
int contarPartos(List<Evento> vigentes) =>
    vigentes.where((e) => e.tipo == TipoEvento.parto).length;
