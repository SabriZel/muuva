import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../local/mapeo.dart';
import 'animales_repositorio.dart';
import 'repositorio.dart';

/// Un evento de la historia de un animal, con la marca de si fue anulado
/// (se muestra tachado).
class EventoEnHistoria {
  const EventoEnHistoria(this.evento, {required this.anulado});
  final Evento evento;
  final bool anulado;
}

/// Anotar lo que pasa en el campo. Los eventos solo se agregan: para
/// corregir se anula ([anular]) y se anota de nuevo.
class EventosRepositorio extends Repositorio {
  EventosRepositorio(super.db, {super.ahora, super.nuevoId});

  late final _animales = AnimalesRepositorio(
    db,
    ahora: ahora,
    nuevoId: nuevoId,
  );

  /// Anota un evento de [animalId] en [fecha]. [montoCentavos] (compra o
  /// venta) solo lo puede poner el dueño y va a `eventos_plata`.
  Future<Evento> anotar({
    required String fincaId,
    required String animalId,
    required DateTime fecha,
    required DatosEvento datos,
    String? loteId,
    String? grupoId,
    String? anulaId,
    int? montoCentavos,
  }) async {
    final (:usuarioId, :dispositivoId) = await quien();
    final momento = ahora();
    late Evento evento;
    await db.transaction(() async {
      evento = await _guardarEvento(
        fincaId: fincaId,
        animalId: animalId,
        fecha: fecha,
        datos: datos,
        loteId: loteId,
        grupoId: grupoId,
        anulaId: anulaId,
        usuarioId: usuarioId,
        dispositivoId: dispositivoId,
        momento: momento,
      );
      if (montoCentavos != null) {
        await _guardarPlata(evento, montoCentavos, usuarioId, momento);
      }
    });
    return evento;
  }

  /// Anota lo mismo a varios animales (por ejemplo, la vacuna a un lote):
  /// un evento por animal, todos con el mismo `grupo_id`.
  Future<List<Evento>> anotarAVarios({
    required String fincaId,
    required List<String> animalIds,
    required DateTime fecha,
    required DatosEvento datos,
    String? loteId,
  }) async {
    final (:usuarioId, :dispositivoId) = await quien();
    final momento = ahora();
    final grupo = nuevoId();
    final eventos = <Evento>[];
    await db.transaction(() async {
      for (final animalId in animalIds) {
        eventos.add(
          await _guardarEvento(
            fincaId: fincaId,
            animalId: animalId,
            fecha: fecha,
            datos: datos,
            loteId: loteId,
            grupoId: grupo,
            usuarioId: usuarioId,
            dispositivoId: dispositivoId,
            momento: momento,
          ),
        );
      }
    });
    return eventos;
  }

  /// Pasa [animalIds] al lote [loteNuevoId]: un `movimiento` por animal; si
  /// son varios, todos con el mismo `grupo_id`. Devuelve los eventos.
  Future<List<Evento>> moverALote({
    required String fincaId,
    required List<String> animalIds,
    required String loteNuevoId,
    required DateTime fecha,
  }) async {
    if (animalIds.isEmpty) return const [];
    final datos = DatosMovimiento(loteNuevoId: loteNuevoId);
    if (animalIds.length == 1) {
      return [
        await anotar(
          fincaId: fincaId,
          animalId: animalIds.single,
          fecha: fecha,
          datos: datos,
        ),
      ];
    }
    return anotarAVarios(
      fincaId: fincaId,
      animalIds: animalIds,
      fecha: fecha,
      datos: datos,
    );
  }

  /// Parto de [madreId]: si la cría nació viva, la crea (con la marca y el
  /// lote de la madre, origen "nacido") y anota el parto con su `cria_id`.
  /// Todo en una transacción: la cría y el parto quedan en la cola.
  Future<({Evento parto, Animal? cria})> anotarParto({
    required String madreId,
    required DateTime fecha,
    required Sexo sexo,
    double? pesoNacer,
    bool nacioVivo = true,
    String? numeroCria,
    String? nombreCria,
    String? areteCria,
  }) async {
    final (:usuarioId, :dispositivoId) = await quien();
    final momento = ahora();
    late Evento parto;
    Animal? cria;
    await db.transaction(() async {
      final filaMadre = await (db.select(
        db.animales,
      )..where((a) => a.id.equals(madreId))).getSingle();
      final madre = animalDesdeFila(filaMadre);
      if (madre.sexo != Sexo.hembra) {
        throw const NoSePuedeGuardar('Solo una hembra puede parir.');
      }
      if (nacioVivo) {
        final eventosMadre = await (db.select(
          db.eventos,
        )..where((e) => e.animalId.equals(madreId))).get();
        final vigentes = eventosVigentes(eventosMadre.map(eventoDesdeFila));
        cria = Animal(
          id: nuevoId(),
          fincaId: madre.fincaId,
          marcaId: marcaParaCria(madre),
          numero: numeroCria,
          arete: areteCria,
          nombre: nombreCria,
          sexo: sexo,
          raza: madre.raza,
          fechaNacimiento: soloDia(fecha),
          categoriaAlRegistrar: sexo == Sexo.hembra
              ? Categoria.ternera
              : Categoria.ternero,
          fechaRegistro: soloDia(fecha),
          madreId: madre.id,
          loteInicialId: loteActualId(madre, vigentes),
          origen: OrigenAnimal.nacido,
        );
        await _animales.guardarNuevo(
          cria!,
          Control(creadoPor: usuarioId, creadoEn: momento),
        );
      }
      parto = await _guardarEvento(
        fincaId: madre.fincaId,
        animalId: madre.id,
        fecha: fecha,
        datos: DatosParto(
          criaId: cria?.id,
          sexo: sexo,
          pesoNacer: pesoNacer,
          nacioVivo: nacioVivo,
        ),
        usuarioId: usuarioId,
        dispositivoId: dispositivoId,
        momento: momento,
      );
    });
    return (parto: parto, cria: cria);
  }

  /// Anula [evento] (deja de contar y se muestra tachado). Es el "Deshacer".
  Future<Evento> anular(Evento evento, {String? motivo}) {
    final animalId = evento.animalId;
    if (animalId == null) {
      throw const NoSePuedeGuardar('Ese evento no es de un animal.');
    }
    return anotar(
      fincaId: evento.fincaId,
      animalId: animalId,
      fecha: soloDia(ahora()),
      datos: DatosAnulacion(motivo: motivo),
      anulaId: evento.id,
    );
  }

  /// La historia de un animal, del evento más nuevo al más viejo, sin las
  /// anulaciones (el anulado se marca).
  Stream<List<EventoEnHistoria>> verHistoria(String animalId) =>
      (db.select(
        db.eventos,
      )..where((e) => e.animalId.equals(animalId))).watch().map((filas) {
        final eventos = filas.map(eventoDesdeFila).toList();
        final anulados = idsAnulados(eventos);
        return [
          for (final e in [...eventos]..sort((a, b) => compararEventos(b, a)))
            if (e.tipo != TipoEvento.anulacion)
              EventoEnHistoria(e, anulado: anulados.contains(e.id)),
        ];
      });

  Future<Evento> _guardarEvento({
    required String fincaId,
    required String animalId,
    required DateTime fecha,
    required DatosEvento datos,
    required String usuarioId,
    required String dispositivoId,
    required DateTime momento,
    String? loteId,
    String? grupoId,
    String? anulaId,
  }) async {
    final evento = Evento(
      id: nuevoId(),
      fincaId: fincaId,
      fecha: soloDia(fecha),
      datos: datos,
      creadoPor: usuarioId,
      creadoEn: momento,
      animalId: animalId,
      loteId: loteId,
      grupoId: grupoId,
      anulaId: anulaId,
      dispositivoId: dispositivoId,
    );
    await db.into(db.eventos).insert(filaDeEvento(evento));
    await db.encolar(
      tabla: 'eventos',
      filaId: evento.id,
      operacion: 'insert',
      payload: eventoParaServidor(evento),
      ahora: momento,
    );
    return evento;
  }

  Future<void> _guardarPlata(
    Evento evento,
    int montoCentavos,
    String usuarioId,
    DateTime momento,
  ) async {
    if (!evento.tipo.llevaPlata) {
      throw const NoSePuedeGuardar('Solo las compras y ventas llevan monto.');
    }
    final rol =
        await (db.select(db.usuariosFinca)..where(
              (u) =>
                  u.fincaId.equals(evento.fincaId) &
                  u.usuarioId.equals(usuarioId) &
                  u.activo.equals(true),
            ))
            .getSingleOrNull();
    if (rol?.rol != 'dueno') {
      throw const NoSePuedeGuardar('Solo el dueño anota montos.');
    }
    final plata = EventoPlata(
      eventoId: evento.id,
      fincaId: evento.fincaId,
      montoCentavos: montoCentavos,
    );
    final control = Control(creadoPor: usuarioId, creadoEn: momento);
    await db.into(db.eventosPlata).insert(filaDePlata(plata, control));
    await db.encolar(
      tabla: 'eventos_plata',
      filaId: evento.id,
      operacion: 'insert',
      payload: plataParaServidor(plata, control),
      ahora: momento,
    );
  }
}
