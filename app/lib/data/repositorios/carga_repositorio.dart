import 'package:drift/drift.dart';

import '../../domain/carga/plan_carga.dart';
import '../../domain/domain.dart';
import '../fotos/comprimir_foto.dart';
import '../local/base_local.dart';
import '../local/mapeo.dart';
import 'repositorio.dart';

/// Lo que quedó guardado al cargar.
class ResultadoCarga {
  const ResultadoCarga({
    required this.animales,
    required this.eventos,
    required this.fotos,
    required this.fotosQueNoSeLeyeron,
    required this.montosSinGuardar,
  });

  final int animales;
  final int eventos;
  final int fotos;

  /// Fotos del archivo que no eran imágenes o no estaban.
  final int fotosQueNoSeLeyeron;

  /// Ventas cuyo monto no se guardó porque quien carga no es el dueño.
  final int montosSinGuardar;
}

/// Guarda lo que viene de una planilla o de otra app.
class CargaRepositorio extends Repositorio {
  CargaRepositorio(super.db, {super.ahora, super.nuevoId});

  /// Guarda [plan] en la finca [fincaId]: primero comprime las fotos (las
  /// lee con [leerFoto]) y después guarda todo en **una transacción** con su
  /// entrada en la cola por subir: o entra todo o nada. [avance] recibe
  /// (hechas, total) mientras se comprimen las fotos.
  Future<ResultadoCarga> cargar(
    String fincaId,
    PlanCarga plan, {
    Future<Uint8List?> Function(String archivo)? leerFoto,
    Future<FotoComprimida?> Function(Uint8List) comprimir = comprimirFoto,
    void Function(int hechas, int total)? avance,
  }) async {
    final (:usuarioId, :dispositivoId) = await quien();

    // 1. Las fotos, fuera de la transacción (es lo que más tarda).
    final fotos = <({FotoACargar foto, FotoComprimida datos, String ruta})>[];
    var noSeLeyeron = 0;
    if (leerFoto != null) {
      for (var i = 0; i < plan.fotos.length; i++) {
        final f = plan.fotos[i];
        final bytes = await leerFoto(f.archivo);
        final datos = bytes == null ? null : await comprimir(bytes);
        if (datos == null) {
          noSeLeyeron++;
        } else {
          final ruta = '$fincaId/${f.animalId}/${nuevoId()}.jpg';
          fotos.add((foto: f, datos: datos, ruta: ruta));
        }
        avance?.call(i + 1, plan.fotos.length);
      }
    }
    // La más nueva de cada animal es su foto.
    final fotoDe = <String, ({DateTime fecha, String ruta})>{};
    for (final f in fotos) {
      final antes = fotoDe[f.foto.animalId];
      if (antes == null || !f.foto.fecha.isBefore(antes.fecha)) {
        fotoDe[f.foto.animalId] = (fecha: f.foto.fecha, ruta: f.ruta);
      }
    }

    final momento = ahora();
    final control = Control(creadoPor: usuarioId, creadoEn: momento);
    var montosSinGuardar = 0;
    await db.transaction(() async {
      final rol =
          await (db.select(db.usuariosFinca)..where(
                (u) =>
                    u.fincaId.equals(fincaId) &
                    u.usuarioId.equals(usuarioId) &
                    u.activo.equals(true),
              ))
              .getSingleOrNull();
      final esDueno = rol?.rol == 'dueno';

      if (plan.edadDesteteMeses case final meses?) {
        await _cambiarDestete(fincaId, meses, momento);
      }
      for (final m in plan.marcas) {
        await db.into(db.marcas).insert(filaDeMarca(m, control));
        await db.encolar(
          tabla: 'marcas',
          filaId: m.id,
          operacion: 'insert',
          payload: marcaParaServidor(m, control),
          ahora: momento,
        );
      }
      for (final l in plan.lotes) {
        await db.into(db.lotes).insert(filaDeLote(l, control));
        await db.encolar(
          tabla: 'lotes',
          filaId: l.id,
          operacion: 'insert',
          payload: loteParaServidor(l, control),
          ahora: momento,
        );
      }
      for (final a in _madresPrimero(plan.animales)) {
        final animal = a.conId(a.id, fotoPath: fotoDe[a.id]?.ruta);
        await _revisarNumero(animal);
        await db.into(db.animales).insert(filaDeAnimal(animal, control));
        await db.encolar(
          tabla: 'animales',
          filaId: animal.id,
          operacion: 'insert',
          payload: animalParaServidor(animal, control),
          ahora: momento,
        );
      }
      for (final f in fotos) {
        await db
            .into(db.fotosLocales)
            .insert(
              FotosLocalesCompanion.insert(
                ruta: f.ruta,
                bytes: f.datos.grande,
                miniatura: f.datos.miniatura,
                creadoEn: momento,
              ),
            );
        await db
            .into(db.fotosPorSubir)
            .insert(
              FotosPorSubirCompanion.insert(
                rutaLocal: f.ruta,
                rutaServidor: f.ruta,
                creadoEn: momento,
              ),
            );
        final id = nuevoId();
        final datos = (
          id: id,
          animalId: f.foto.animalId,
          ruta: f.ruta,
          fecha: f.foto.fecha,
        );
        await db
            .into(db.fotosAnimal)
            .insert(
              filaDeFotoAnimal(
                id: datos.id,
                fincaId: fincaId,
                animalId: datos.animalId,
                ruta: datos.ruta,
                fecha: datos.fecha,
                c: control,
              ),
            );
        await db.encolar(
          tabla: 'fotos_animal',
          filaId: id,
          operacion: 'insert',
          payload: fotoAnimalParaServidor(
            id: datos.id,
            fincaId: fincaId,
            animalId: datos.animalId,
            ruta: datos.ruta,
            fecha: datos.fecha,
            c: control,
          ),
          ahora: momento,
        );
      }

      // Los eventos en orden de fecha; los del mismo día, en el orden del
      // archivo (un microsegundo entre uno y otro).
      final orden = [...plan.eventos]
        ..sort((a, b) => a.fecha.compareTo(b.fecha));
      for (var i = 0; i < orden.length; i++) {
        final e = orden[i];
        final evento = Evento(
          id: e.id,
          fincaId: fincaId,
          fecha: soloDia(e.fecha),
          datos: e.datos,
          creadoPor: usuarioId,
          creadoEn: momento.add(Duration(microseconds: i)),
          animalId: e.animalId,
          grupoId: e.grupoId,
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
        final monto = e.montoCentavos;
        if (monto == null || !evento.tipo.llevaPlata) continue;
        if (!esDueno) {
          montosSinGuardar++;
          continue;
        }
        final plata = EventoPlata(
          eventoId: evento.id,
          fincaId: fincaId,
          montoCentavos: monto,
          detalle: e.detallePlata,
        );
        await db.into(db.eventosPlata).insert(filaDePlata(plata, control));
        await db.encolar(
          tabla: 'eventos_plata',
          filaId: evento.id,
          operacion: 'insert',
          payload: plataParaServidor(plata, control),
          ahora: momento,
        );
      }
    });
    return ResultadoCarga(
      animales: plan.animales.length,
      eventos: plan.eventos.length,
      fotos: fotos.length,
      fotosQueNoSeLeyeron: noSeLeyeron,
      montosSinGuardar: montosSinGuardar,
    );
  }

  Future<void> _cambiarDestete(
    String fincaId,
    int meses,
    DateTime momento,
  ) async {
    final fila = await (db.select(
      db.fincas,
    )..where((f) => f.id.equals(fincaId))).getSingle();
    if (fila.edadDesteteMeses == meses) return;
    final finca = fincaDesdeFila(fila);
    final nueva = Finca(
      id: finca.id,
      nombre: finca.nombre,
      ubicacion: finca.ubicacion,
      tamanoAprox: finca.tamanoAprox,
      edadDesteteMeses: meses,
      edadAdultoMeses: finca.edadAdultoMeses,
    );
    final control = Control(
      creadoPor: fila.creadoPor,
      creadoEn: fila.creadoEn,
      actualizadoEn: momento,
    );
    await (db.update(db.fincas)..where((f) => f.id.equals(fincaId))).write(
      FincasCompanion(
        edadDesteteMeses: Value(meses),
        actualizadoEn: Value(momento),
      ),
    );
    await db.encolar(
      tabla: 'fincas',
      filaId: fincaId,
      operacion: 'update',
      payload: fincaParaServidor(nueva, control),
      ahora: momento,
    );
  }

  /// Una identificación que ya está en la finca no se puede repetir.
  Future<void> _revisarNumero(Animal a) async {
    final numero = a.numero;
    if (numero == null) return;
    final otro =
        await (db.select(db.animales)..where(
              (x) =>
                  x.fincaId.equals(a.fincaId) &
                  x.marcaId.equals(a.marcaId) &
                  x.numero.equals(numero),
            ))
            .getSingleOrNull();
    if (otro != null) {
      throw NoSePuedeGuardar(
        'Ya hay un animal con la identificación $numero en la finca. '
        'No se cargó nada.',
      );
    }
  }
}

/// Las madres antes que sus crías (la cola sube en este orden).
List<Animal> _madresPrimero(List<Animal> animales) {
  final ids = {for (final a in animales) a.id};
  final hechos = <String>{};
  final res = <Animal>[];
  var pendientes = animales;
  while (pendientes.isNotEmpty) {
    final siguen = <Animal>[];
    for (final a in pendientes) {
      final madre = a.madreId;
      if (madre == null || !ids.contains(madre) || hechos.contains(madre)) {
        res.add(a);
        hechos.add(a.id);
      } else {
        siguen.add(a);
      }
    }
    if (siguen.length == pendientes.length) {
      res.addAll(siguen); // madres en círculo: no debería pasar
      break;
    }
    pendientes = siguen;
  }
  return res;
}
