import 'dart:convert';

import '../modelos/fecha.dart';
import 'datos_evento.dart';

export 'datos_evento.dart';

/// Algo que pasó en el campo. Los eventos no se editan ni se borran: para
/// corregir, se anota una `anulacion` que apunta al equivocado.
class Evento {
  const Evento({
    required this.id,
    required this.fincaId,
    required this.fecha,
    required this.datos,
    required this.creadoPor,
    required this.creadoEn,
    this.animalId,
    this.loteId,
    this.grupoId,
    this.anulaId,
    this.dispositivoId,
    this.seq,
  });

  /// Lee una fila de `eventos` (de Supabase o de Drift). `datos` puede venir
  /// como mapa o como texto JSON.
  factory Evento.desdeMapa(Map<String, Object?> m) {
    final crudo = m['datos'];
    final datos = switch (crudo) {
      null => <String, Object?>{},
      final String s when s.trim().isEmpty => <String, Object?>{},
      final String s => (jsonDecode(s) as Map).cast<String, Object?>(),
      final Map<Object?, Object?> mapa => mapa.cast<String, Object?>(),
      _ => throw FormatException('Datos de evento raros: $crudo'),
    };
    String texto(String clave) => switch (m[clave]) {
      final String s => s,
      _ => throw FormatException('Al evento le falta "$clave"'),
    };
    String? opcional(String clave) => m[clave] as String?;
    return Evento(
      id: texto('id'),
      fincaId: texto('finca_id'),
      fecha: leerDia(texto('fecha')),
      datos: DatosEvento.desdeJson(texto('tipo'), datos),
      creadoPor: texto('creado_por'),
      creadoEn: DateTime.parse(texto('creado_en')).toUtc(),
      animalId: opcional('animal_id'),
      loteId: opcional('lote_id'),
      grupoId: opcional('grupo_id'),
      anulaId: opcional('anula_id'),
      dispositivoId: opcional('dispositivo_id'),
      seq: (m['seq'] as num?)?.toInt(),
    );
  }

  /// UUID v4 creado en el teléfono.
  final String id;
  final String fincaId;

  /// El día en que pasó, en el campo.
  final DateTime fecha;
  final DatosEvento datos;
  final String creadoPor;

  /// Momento en que se anotó en el teléfono (desempata eventos del mismo día).
  final DateTime creadoEn;
  final String? animalId;
  final String? loteId;

  /// Une los eventos anotados juntos (por ejemplo, la vacuna a un lote).
  final String? grupoId;

  /// Solo en `anulacion`: el evento que deja sin efecto.
  final String? anulaId;
  final String? dispositivoId;

  /// Lo pone el servidor.
  final int? seq;

  TipoEvento get tipo => datos.tipo;

  /// La fila para `eventos`, con `datos` como mapa.
  Map<String, Object?> aMapa() => {
    'id': id,
    'finca_id': fincaId,
    'tipo': datos.codigoTipo,
    'fecha': escribirDia(fecha),
    'animal_id': animalId,
    'lote_id': loteId,
    'grupo_id': grupoId,
    'datos': datos.aJson(),
    'anula_id': anulaId,
    'creado_por': creadoPor,
    'dispositivo_id': dispositivoId,
    'creado_en': creadoEn.toUtc().toIso8601String(),
    'seq': seq,
  };
}

/// Monto de una compra o venta (tabla `eventos_plata`, solo para el dueño).
class EventoPlata {
  const EventoPlata({
    required this.eventoId,
    required this.fincaId,
    required this.montoCentavos,
    this.moneda = 'BOB',
    this.detalle,
  });

  final String eventoId;
  final String fincaId;

  /// Bs 1.250,00 → 125000.
  final int montoCentavos;
  final String moneda;
  final String? detalle;
}
