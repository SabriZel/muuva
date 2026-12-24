import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/repositorios/animales_repositorio.dart';
import 'package:muuva/data/repositorios/eventos_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/data/sync/servidor_sync.dart';
import 'package:muuva/data/sync/sincronizador.dart';
import 'package:muuva/domain/domain.dart';

import 'servidor_falso.dart';

const yoId = '00000000-0000-4000-8000-0000000000aa';
final hoy = dia(2026, 12, 20);

/// Un celular: su base, sus repositorios y su sincronizador.
class Celular {
  Celular(this.servidor) : db = BaseLocal(NativeDatabase.memory()) {
    sync = Sincronizador(db, servidor);
    eventos = EventosRepositorio(db);
    animales = AnimalesRepositorio(db);
    fincas = FincasRepositorio(db);
  }

  final ServidorSync servidor;
  final BaseLocal db;
  late final Sincronizador sync;
  late final EventosRepositorio eventos;
  late final AnimalesRepositorio animales;
  late final FincasRepositorio fincas;

  Future<void> entrar() =>
      db.cambiarYo(const YoCompanion(usuarioId: Value(yoId)));

  Future<int> cuantos(String tabla) async =>
      (await db.customSelect('SELECT count(*) AS n FROM $tabla').getSingle())
          .read<int>('n');

  Future<List<AnimalCalculado>> rebano(String fincaId) =>
      animales.verAnimales(fincaId, hoy: hoy).first;

  Future<void> pesar(String fincaId, String animalId, double kg) =>
      eventos.anotarEventos(
        fincaId: fincaId,
        fecha: hoy,
        eventos: [EventoAnotado(animalId, DatosPesaje(kg: kg))],
      );

  Future<void> cerrar() => db.close();
}

/// El animal con otro nombre o arete (lo demás igual).
Animal cambiar(Animal x, {String? nombre, String? arete}) => x.conDatos(
  numero: x.numero,
  nombre: nombre ?? x.nombre,
  arete: arete ?? x.arete,
  raza: x.raza,
  tieneSena: x.tieneSena,
  fierroPuesto: x.fierroPuesto,
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ServidorFalso servidor;
  late Celular a;
  late Finca finca;
  late List<Marca> marcas;

  Future<Animal> vaca(Celular c, String numero) => c.eventos.agregarAnimal(
    revisarNuevo(
      BorradorAnimal(tipo: TipoNuevo.vaca, numero: numero),
      fincaId: finca.id,
      hoy: hoy,
      marcas: marcas,
      existentes: const [],
    ).animal!,
  );

  Future<Celular> otroCelular() async {
    final b = Celular(servidor);
    addTearDown(b.cerrar);
    await b.entrar();
    return b;
  }

  setUp(() async {
    servidor = ServidorFalso();
    a = Celular(servidor);
    addTearDown(a.cerrar);
    await a.entrar();
    finca = await a.fincas.crearFinca(
      nombre: 'El Rodeo',
      siglaMarca: 'EZ',
      duenoMarca: 'Ernesto',
    );
    marcas = await a.fincas.verMarcas(finca.id).first;
  });

  test('sube la cola en orden (la finca antes que sus animales) y la deja '
      'vacía', () async {
    final pinta = await vaca(a, '157');
    await a.pesar(finca.id, pinta.id, 420);
    final enCola = await a.cuantos('cola_por_subir');

    expect(await a.sync.subir(), enCola);
    expect(await a.cuantos('cola_por_subir'), 0);
    expect(servidor.de('fincas'), hasLength(1));
    expect(servidor.de('animales').single['numero'], '157');
    expect(servidor.de('eventos'), hasLength(1));
    // La finca subió antes que el animal y el animal antes que el pesaje.
    int seq(String t) => servidor.de(t).first['seq']! as int;
    expect(seq('fincas'), lessThan(seq('animales')));
    expect(seq('animales'), lessThan(seq('eventos')));
  });

  test('sin señal no sube nada, no marca errores y lo anotado sigue', () async {
    final pinta = await vaca(a, '157');
    for (var i = 0; i < 5; i++) {
      await a.pesar(finca.id, pinta.id, 400.0 + i);
    }
    final enCola = await a.cuantos('cola_por_subir');
    servidor.sinSenal = true;

    await expectLater(a.sync.subir(), throwsA(isA<ErrorDeRed>()));
    expect(await a.cuantos('cola_por_subir'), enCola);
    expect(await a.sync.verCola().first, (porSubir: enCola, conError: 0));
    expect(await a.cuantos('eventos'), 5);

    servidor.sinSenal = false;
    await a.sync.subir();
    expect(servidor.de('eventos'), hasLength(5));
  });

  test('se corta la señal a mitad de una subida: al volver no hay '
      'duplicados', () async {
    final pinta = await vaca(a, '157');
    for (var i = 0; i < 5; i++) {
      await a.pesar(finca.id, pinta.id, 400.0 + i);
    }
    servidor.cortarDespuesDeSubir = true;
    await expectLater(a.sync.subir(), throwsA(isA<ErrorDeRed>()));
    // La finca llegó, pero el celular no se enteró: sigue en la cola.
    expect(servidor.de('fincas'), hasLength(1));
    expect(await a.cuantos('cola_por_subir'), greaterThan(0));

    await a.sync.subir();
    expect(await a.cuantos('cola_por_subir'), 0);
    expect(servidor.de('fincas'), hasLength(1));
    expect(servidor.de('animales'), hasLength(1));
    expect(servidor.de('eventos'), hasLength(5));
  });

  test('una fila que el servidor no acepta no frena al resto y se puede '
      'reintentar', () async {
    final mala = await vaca(a, '157');
    await vaca(a, '158');
    servidor.rechazos[mala.id] = '23505';

    await a.sync.subir();
    expect(servidor.de('animales').single['numero'], '158');
    expect(await a.sync.verCola().first, (porSubir: 0, conError: 1));
    final rechazada = (await a.sync.verRechazadas().first).single;
    expect(rechazada.filaId, mala.id);
    expect(rechazada.ultimoError, startsWith('Ya había un animal'));
    expect(rechazada.intentos, 1);

    // Sin "Subir ahora" no se vuelve a probar.
    servidor.rechazos.clear();
    await a.sync.subir();
    expect(servidor.de('animales'), hasLength(1));

    await a.sync.subir(reintentarErrores: true);
    expect(servidor.de('animales'), hasLength(2));
    expect(await a.sync.verCola().first, (porSubir: 0, conError: 0));
  });

  test(
    'una cosa editada antes de subir va una sola vez, con lo último',
    () async {
      final pinta = await vaca(a, '157');
      await a.animales.editar(cambiar(pinta, nombre: 'Pinta'));
      final pedidos = servidor.pedidosDeSubida;
      await a.sync.subir();
      expect(servidor.de('animales').single['nombre'], 'Pinta');
      // fincas, marcas, lotes, animales, cambios: un pedido por tabla.
      expect(servidor.pedidosDeSubida - pedidos, 5);
    },
  );

  test('otro celular baja todo y ve el mismo rebaño; después solo lo '
      'nuevo', () async {
    final pinta = await vaca(a, '157');
    await a.pesar(finca.id, pinta.id, 420);
    await a.sync.subir();

    final b = await otroCelular();
    expect(await b.sync.esPrimeraVez(finca.id), isTrue);
    final avances = <AvanceCarga>[];
    await b.sync.bajar(finca.id, avance: avances.add);
    expect(await b.sync.esPrimeraVez(finca.id), isFalse);
    expect(avances.first, (animales: 1, total: 1, historia: false));

    final rebano = await b.rebano(finca.id);
    expect(rebano.single.animal.numero, '157');
    expect(rebano.single.ultimoPeso?.kg, 420);
    expect(await b.cuantos('cola_por_subir'), 0);

    await a.pesar(finca.id, pinta.id, 430);
    await a.sync.subir();
    await b.sync.bajar(finca.id);
    expect((await b.rebano(finca.id)).single.ultimoPeso?.kg, 430);
    expect(await b.cuantos('eventos'), 2);
  });

  test(
    'baja de a 500 y vuelve a pedir desde un poco antes sin duplicar',
    () async {
      await a.sync.subir();
      for (var i = 0; i < 1200; i++) {
        servidor.agregar('eventos', {
          'id': 'ev$i',
          'finca_id': finca.id,
          'tipo': 'nota',
          'fecha': '2026-12-01',
          'datos': {'texto': 'Nota $i'},
          'creado_por': yoId,
          'creado_en': '2026-12-01T10:00:00Z',
        });
      }
      final b = await otroCelular();
      await b.sync.bajar(finca.id);
      expect(await b.cuantos('eventos'), 1200);
      // Otra vez: pide desde antes del último (repite) pero no duplica.
      await b.sync.bajar(finca.id);
      expect(await b.cuantos('eventos'), 1200);
    },
  );

  test('al bajar gana el cambio más nuevo: lo editado en el celular sin '
      'subir no se pisa', () async {
    final pinta = await vaca(a, '157');
    await a.sync.subir();
    final b = await otroCelular();
    await b.sync.bajar(finca.id);

    // B cambia el nombre (sin subir); después A cambia el arete y sube.
    final enB = (await b.rebano(finca.id)).single.animal;
    await b.animales.editar(cambiar(enB, nombre: 'Pinta'));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await a.animales.editar(cambiar(pinta, arete: '0457'));
    await a.sync.subir();

    // A es más nuevo: al bajar, B toma la versión de A.
    await b.sync.bajar(finca.id);
    expect((await b.rebano(finca.id)).single.animal.arete, '0457');

    // B edita de nuevo (más nuevo que A) y baja antes de subir: se queda
    // con lo suyo, y al subir gana en el servidor.
    final otra = (await b.rebano(finca.id)).single.animal;
    await b.animales.editar(cambiar(otra, nombre: 'La Pinta'));
    await b.sync.bajar(finca.id);
    expect((await b.rebano(finca.id)).single.animal.nombre, 'La Pinta');
    await b.sync.subir();
    expect(servidor.de('animales').single['nombre'], 'La Pinta');
  });

  test('dos celulares sin señal pesan el mismo animal: quedan los dos '
      'pesajes', () async {
    final pinta = await vaca(a, '157');
    await a.sync.subir();
    final b = await otroCelular();
    await b.sync.bajar(finca.id);

    servidor.sinSenal = true;
    await a.pesar(finca.id, pinta.id, 420);
    await b.pesar(finca.id, pinta.id, 425);
    servidor.sinSenal = false;

    await a.sync.subir();
    await b.sync.subir();
    await a.sync.bajar(finca.id);
    await b.sync.bajar(finca.id);
    expect(servidor.de('eventos'), hasLength(2));
    expect(await a.cuantos('eventos'), 2);
    expect(await b.cuantos('eventos'), 2);
  });

  test('quien no ve la plata no la recibe', () async {
    final pinta = await vaca(a, '157');
    await a.eventos.anotarEventos(
      fincaId: finca.id,
      fecha: hoy,
      eventos: [
        EventoAnotado(
          pinta.id,
          const DatosVenta(kg: 420),
          montoCentavos: 500000,
        ),
      ],
    );
    await a.sync.subir();
    expect(servidor.de('eventos_plata'), hasLength(1));

    servidor.veLaPlata = false;
    final capataz = await otroCelular();
    await capataz.sync.bajar(finca.id);
    expect(await capataz.cuantos('eventos'), 1);
    expect(await capataz.cuantos('eventos_plata'), 0);
  });

  test('las fotos suben aparte y la foto se baja la primera vez que se '
      'abre', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    const ruta = 'f/a/foto.jpg';
    await a.db
        .into(a.db.fotosLocales)
        .insert(
          FotosLocalesCompanion.insert(
            ruta: ruta,
            bytes: bytes,
            miniatura: bytes,
            creadoEn: DateTime.utc(2026),
          ),
        );
    await a.db
        .into(a.db.fotosPorSubir)
        .insert(
          FotosPorSubirCompanion.insert(
            rutaLocal: ruta,
            rutaServidor: ruta,
            creadoEn: DateTime.utc(2026),
          ),
        );
    expect(await a.sync.verFotosPorSubir().first, 1);

    servidor.sinSenal = true;
    await expectLater(a.sync.subirFotos(), throwsA(isA<ErrorDeRed>()));
    expect(await a.sync.verFotosPorSubir().first, 1);

    servidor.sinSenal = false;
    expect(await a.sync.subirFotos(), 1);
    expect(await a.sync.verFotosPorSubir().first, 0);
    expect(servidor.fotos[ruta], bytes);

    final b = await otroCelular();
    expect(await b.sync.foto(ruta), bytes);
    servidor.sinSenal = true;
    // Ya quedó en el celular: se ve sin señal.
    expect(await b.sync.foto(ruta), bytes);
    expect(await b.sync.foto('otra.jpg'), isNull);
  });
}
