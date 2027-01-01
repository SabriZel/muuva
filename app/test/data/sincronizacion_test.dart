import 'dart:async';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/proveedores.dart';
import 'package:muuva/data/remoto/desde_servidor.dart';
import 'package:muuva/data/repositorios/eventos_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/data/sync/sincronizacion.dart';
import 'package:muuva/domain/domain.dart';

import 'entrada_test.dart' show AutenticacionFalsa;
import 'servidor_falso.dart';

const yoId = '00000000-0000-4000-8000-0000000000aa';
final hoy = dia(2026, 12, 20);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ServidorFalso servidor;
  late StreamController<bool> senal;
  late AutenticacionFalsa autenticacion;

  /// Un celular con la app abierta: el estado de guardado ya se mira (como
  /// en la pantalla), así que la sincronización arranca sola.
  Future<(ProviderContainer, BaseLocal)> celular({
    bool conServidor = true,
    bool conSenal = true,
  }) async {
    final db = BaseLocal(NativeDatabase.memory());
    await db.cambiarYo(const YoCompanion(usuarioId: Value(yoId)));
    final c = ProviderContainer(
      overrides: [
        baseLocalProvider.overrideWithValue(db),
        servidorSyncProvider.overrideWithValue(conServidor ? servidor : null),
        servidorFincasProvider.overrideWithValue(null),
        autenticacionProvider.overrideWithValue(autenticacion),
        haySenalProvider.overrideWith((ref) async* {
          yield conSenal;
          yield* senal.stream;
        }),
        hayWifiProvider.overrideWithValue(const AsyncValue.data(true)),
        hoyProvider.overrideWithValue(hoy),
      ],
    );
    c
      ..listen(estadoDeGuardadoProvider, (_, _) {})
      ..listen(fincaActivaProvider, (_, _) {})
      ..listen(animalesProvider, (_, _) {});
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    await pumpEventQueue();
    return (c, db);
  }

  /// Espera a que termine lo que la app hizo sola.
  Future<void> listo(ProviderContainer c) async {
    await pumpEventQueue(times: 50);
    await c.read(sincronizacionProvider.notifier).sincronizar();
    await pumpEventQueue();
  }

  Future<Finca> crearFinca(BaseLocal db) => FincasRepositorio(db)
      .crearFinca(nombre: 'El Rodeo', siglaMarca: 'EZ', duenoMarca: 'Ernesto');

  setUp(() {
    servidor = ServidorFalso();
    senal = StreamController<bool>.broadcast();
    addTearDown(senal.close);
    autenticacion = AutenticacionFalsa();
    addTearDown(autenticacion.sesiones.close);
  });

  test('al abrir con una finca, sube lo que había y queda todo '
      'guardado', () async {
    final (c, db) = await celular();
    await crearFinca(db);
    await listo(c);
    expect(servidor.de('fincas'), hasLength(1));
    expect(c.read(estadoDeGuardadoProvider), (
      situacion: SituacionGuardado.todoGuardado,
      cuantas: 0,
    ));
    expect(c.read(sincronizacionProvider).ultimaVez, isNotNull);
  });

  test('si la red falla, dice que se reintenta y "Subir ahora" lo '
      'vuelve a probar', () async {
    final (c, db) = await celular();
    servidor.sinSenal = true;
    await crearFinca(db);
    await listo(c);
    expect(c.read(sincronizacionProvider).fallosSeguidos, 1);
    expect(
      c.read(estadoDeGuardadoProvider).situacion,
      SituacionGuardado.reintentando,
    );

    // Mientras espera el reintento, una vuelta automática no hace nada…
    servidor.sinSenal = false;
    await c.read(sincronizacionProvider.notifier).sincronizar();
    expect(servidor.de('fincas'), isEmpty);
    // …pero "Subir ahora" sí.
    await c.read(sincronizacionProvider.notifier).subirAhora();
    expect(servidor.de('fincas'), hasLength(1));
    expect(c.read(sincronizacionProvider).fallosSeguidos, 0);
  });

  test('sin señal no intenta solo; al volver la señal sube', () async {
    final (c, db) = await celular(conSenal: false);
    await crearFinca(db);
    await listo(c);
    expect(servidor.de('fincas'), isEmpty);
    expect(
      c.read(estadoDeGuardadoProvider).situacion,
      SituacionGuardado.sinSenal,
    );

    senal.add(true);
    await pumpEventQueue(times: 100);
    expect(servidor.de('fincas'), hasLength(1));
  });

  test('un teléfono nuevo muestra la primera carga mientras baja', () async {
    // Otro teléfono ya subió una finca con dos animales.
    final (a, dbA) = await celular();
    final finca = await crearFinca(dbA);
    final marcas = await FincasRepositorio(dbA).verMarcas(finca.id).first;
    for (final n in ['157', '158']) {
      await EventosRepositorio(dbA).agregarAnimal(
        revisarNuevo(
          BorradorAnimal(tipo: TipoNuevo.vaca, numero: n),
          fincaId: finca.id,
          hoy: hoy,
          marcas: marcas,
          existentes: const [],
        ).animal!,
      );
    }
    await listo(a);
    expect(servidor.de('animales'), hasLength(2));

    // El nuevo solo tiene la finca (la trajo al entrar).
    final (b, dbB) = await celular();
    final cargas = <PrimeraCarga?>[];
    b.listen(
      sincronizacionProvider.select((s) => s.primeraCarga),
      (_, carga) => cargas.add(carga),
    );
    await dbB
        .into(dbB.fincas)
        .insert(fincaDelServidor(servidor.de('fincas').single));
    await dbB.cambiarYo(YoCompanion(fincaActivaId: Value(finca.id)));
    await listo(b);

    expect(cargas.first, isA<TrayendoAnimales>());
    final conAvance = cargas.whereType<TrayendoAnimales>().where(
      (c) => c.avance != null,
    );
    expect(conAvance.last.avance!.total, 2);
    expect(cargas.last, isNull);
    expect(
      (await b.read(animalesProvider.future)).map((x) => x.animal.numero),
      unorderedEquals(['157', '158']),
    );
  });

  test('la primera carga sin señal deja probar de nuevo o seguir', () async {
    final (a, dbA) = await celular();
    final finca = await crearFinca(dbA);
    await listo(a);

    final (b, dbB) = await celular();
    servidor.sinSenal = true;
    await dbB
        .into(dbB.fincas)
        .insert(fincaDelServidor(servidor.de('fincas').single));
    await dbB.cambiarYo(YoCompanion(fincaActivaId: Value(finca.id)));
    await listo(b);
    expect(b.read(sincronizacionProvider).primeraCarga, isA<CargaSinSenal>());

    // "Probar de nuevo" con señal: termina la carga.
    servidor.sinSenal = false;
    await b.read(sincronizacionProvider.notifier).subirAhora();
    expect(b.read(sincronizacionProvider).primeraCarga, isNull);
  });

  test('"Seguir sin ellos" cierra la primera carga y no vuelve', () async {
    final (a, dbA) = await celular();
    final finca = await crearFinca(dbA);
    await listo(a);

    final (b, dbB) = await celular();
    servidor.sinSenal = true;
    await dbB
        .into(dbB.fincas)
        .insert(fincaDelServidor(servidor.de('fincas').single));
    await dbB.cambiarYo(YoCompanion(fincaActivaId: Value(finca.id)));
    await listo(b);
    final notifier = b.read(sincronizacionProvider.notifier)..seguirSinCarga();
    expect(b.read(sincronizacionProvider).primeraCarga, isNull);
    await notifier.subirAhora();
    expect(b.read(sincronizacionProvider).primeraCarga, isNull);
  });

  Future<int> cuantos(BaseLocal db, String tabla) async =>
      (await db.customSelect('SELECT count(*) AS n FROM $tabla').getSingle())
          .read<int>('n');

  test('si le quitan el acceso, se borra lo guardado, se cierra la sesión y '
      'se explica por qué', () async {
    final (c, db) = await celular();
    await crearFinca(db);
    await listo(c);
    expect(await cuantos(db, 'marcas'), 1);

    servidor.sinAcceso = true;
    await listo(c);
    for (final t in ['fincas', 'marcas', 'lotes', 'cola_por_subir']) {
      expect(await cuantos(db, t), 0, reason: t);
    }
    final yo = await db.leerYo();
    expect(yo.usuarioId, isNull);
    expect(yo.fincaActivaId, isNull);
    expect(autenticacion.salio, isTrue);
    expect(c.read(fincaQuitadaProvider), 'El Rodeo');
  });

  test('sin señal no se pierde nada aunque le hayan quitado el acceso; al '
      'volver la señal se entera', () async {
    final (c, db) = await celular();
    await crearFinca(db);
    await listo(c);

    servidor
      ..sinAcceso = true
      ..sinSenal = true;
    await listo(c);
    expect(await cuantos(db, 'fincas'), 1);
    expect(autenticacion.salio, isFalse);

    servidor.sinSenal = false;
    await c.read(sincronizacionProvider.notifier).subirAhora();
    expect(await cuantos(db, 'fincas'), 0);
    expect(autenticacion.salio, isTrue);
  });

  test('una finca que el servidor todavía no aceptó no se borra', () async {
    final (c, db) = await celular();
    servidor.sinSenal = true;
    final finca = await crearFinca(db);
    await listo(c);
    servidor
      ..rechazos[finca.id] = '23514'
      ..sinSenal = false
      ..sinAcceso = true;
    await c.read(sincronizacionProvider.notifier).subirAhora();
    await listo(c);
    expect(await cuantos(db, 'fincas'), 1);
    expect(autenticacion.salio, isFalse);
  });

  test('con otra finca, pasa a la otra y solo se borra la que le '
      'quitaron', () async {
    final (c, db) = await celular(conSenal: false);
    final una = await crearFinca(db);
    final otra = await crearFinca(db);
    await c.read(entradaRepositorioProvider).perdioElAcceso(una.id);
    expect((await db.leerYo()).fincaActivaId, otra.id);
    expect((await db.select(db.fincas).get()).map((f) => f.id), [otra.id]);
    expect((await db.select(db.marcas).get()).map((m) => m.fincaId), [otra.id]);
    final cola = await db.select(db.colaPorSubir).get();
    expect(cola, isNotEmpty);
    expect(cola.where((x) => x.payload.contains(una.id)), isEmpty);
    expect(autenticacion.salio, isFalse);
  });

  test('sin servidor no hace nada y dice "Guardado en este celular"', () async {
    final (c, db) = await celular(conServidor: false);
    await crearFinca(db);
    await listo(c);
    expect(c.read(sincronizacionProvider).ultimaVez, isNull);
    expect(
      c.read(estadoDeGuardadoProvider).situacion,
      SituacionGuardado.soloCelular,
    );
  });
}
