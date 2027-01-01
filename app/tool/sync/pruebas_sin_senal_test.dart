// Las 4 pruebas obligatorias de docs/contexto/06-sin-senal.md, contra el
// Supabase LOCAL (nunca contra muuva-prueba). Necesita `supabase start` y la
// finca de ejemplo cargada (supabase/datos_prueba/finca_ejemplo.sql).
//
// Correr desde app/:
//   flutter test tool/sync/pruebas_sin_senal_test.dart
//
// La URL y la clave anon salen de `supabase status`: no se escriben en
// ningún lado. Si la URL no es 127.0.0.1 o localhost, no corre.
@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:io';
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
import 'package:supabase_flutter/supabase_flutter.dart';

const contrasena = 'muuva-local';
const fincaEjemplo = 'd2b244a7-d7fc-47b8-af6d-fa42b66045d1';
final hoy = soloDia(DateTime.now());

late String url;
late String clave;

/// Lee la URL y la clave anon del Supabase local.
Future<void> leerSupabaseLocal() async {
  final r = await Process.run('supabase', [
    'status',
    '-o',
    'json',
  ], workingDirectory: '..');
  if (r.exitCode != 0) {
    fail('No se pudo leer `supabase status`. ¿Corriste `supabase start`?');
  }
  final salida = r.stdout as String;
  final datos =
      jsonDecode(salida.substring(salida.indexOf('{'))) as Map<String, Object?>;
  url = datos['API_URL']! as String;
  clave = datos['ANON_KEY']! as String;
  final host = Uri.parse(url).host;
  if (host != '127.0.0.1' && host != 'localhost') {
    fail('Estas pruebas solo corren contra el Supabase local.');
  }
}

/// Un servidor que se puede "poner en modo avión" o cortar a mitad.
class ServidorConCorte implements ServidorSync {
  ServidorConCorte(this.real);

  final ServidorSync real;
  bool modoAvion = false;

  /// La próxima subida llega al servidor pero la respuesta se pierde.
  bool cortarLaProximaSubida = false;

  Future<T> _si<T>(Future<T> Function() f) {
    if (modoAvion) throw const ErrorDeRed('modo avión');
    return f();
  }

  @override
  Future<void> subir(String tabla, List<FilaServidor> filas) => _si(() async {
    await real.subir(tabla, filas);
    if (cortarLaProximaSubida) {
      cortarLaProximaSubida = false;
      throw const ErrorDeRed('se cortó la señal');
    }
  });

  @override
  Future<List<FilaServidor>> bajar(
    String tabla, {
    required String fincaId,
    required int desde,
    int limite = tamanoPagina,
  }) => _si(
    () => real.bajar(tabla, fincaId: fincaId, desde: desde, limite: limite),
  );

  @override
  Future<bool> tengoAcceso(String fincaId) =>
      _si(() => real.tengoAcceso(fincaId));

  @override
  Future<List<FilaServidor>> bajarPerfiles() => _si(real.bajarPerfiles);

  @override
  Future<int> contar(String tabla, {required String fincaId}) =>
      _si(() => real.contar(tabla, fincaId: fincaId));

  @override
  Future<void> subirFoto(String ruta, Uint8List bytes) =>
      _si(() => real.subirFoto(ruta, bytes));

  @override
  Future<FilaServidor?> buscarAnimal({
    required String fincaId,
    required String marcaId,
    required String numero,
  }) => _si(
    () => real.buscarAnimal(fincaId: fincaId, marcaId: marcaId, numero: numero),
  );

  @override
  Future<Uint8List> bajarFoto(String ruta) => _si(() => real.bajarFoto(ruta));
}

/// Un teléfono: su base (en un archivo, para poder cerrarla y abrirla), su
/// sesión en el servidor y sus repositorios.
class Telefono {
  Telefono._(this.archivo, this.cliente, this.usuarioId) {
    servidor = ServidorConCorte(ServidorSyncSupabase(cliente));
    _abrir();
  }

  static Future<Telefono> entrar(String correo, Directory carpeta) async {
    final cliente = SupabaseClient(
      url,
      clave,
      authOptions: const AuthClientOptions(
        authFlowType: AuthFlowType.implicit,
        autoRefreshToken: false,
      ),
    );
    final sesion = await cliente.auth.signInWithPassword(
      email: correo,
      password: contrasena,
    );
    final t = Telefono._(
      File(
        '${carpeta.path}/${correo.split('@').first}-'
        '${DateTime.now().microsecondsSinceEpoch}.sqlite',
      ),
      cliente,
      sesion.user!.id,
    );
    await t.db.cambiarYo(YoCompanion(usuarioId: Value(t.usuarioId)));
    return t;
  }

  final File archivo;
  final SupabaseClient cliente;
  final String usuarioId;
  late final ServidorConCorte servidor;
  late BaseLocal db;
  late Sincronizador sync;
  late EventosRepositorio eventos;
  late AnimalesRepositorio animales;
  late FincasRepositorio fincas;

  void _abrir() {
    db = BaseLocal(NativeDatabase(archivo));
    sync = Sincronizador(db, servidor);
    eventos = EventosRepositorio(db);
    animales = AnimalesRepositorio(db);
    fincas = FincasRepositorio(db);
  }

  /// "Cerrar la app y abrirla": se cierra la base y se vuelve a abrir.
  Future<void> cerrarYAbrir() async {
    await db.close();
    _abrir();
  }

  set modoAvion(bool v) => servidor.modoAvion = v;

  Future<int> cuantos(String tabla, {String? fincaId}) async {
    final donde = fincaId == null ? '' : " WHERE finca_id = '$fincaId'";
    final fila = await db
        .customSelect('SELECT count(*) AS n FROM $tabla$donde')
        .getSingle();
    return fila.read<int>('n');
  }

  /// Cuántas filas de [tabla] de [fincaId] hay en el servidor.
  Future<int> enElServidor(String tabla, String fincaId) =>
      cliente.from(tabla).count().eq('finca_id', fincaId);

  Future<List<AnimalCalculado>> rebano(String fincaId) =>
      animales.verAnimales(fincaId, hoy: hoy).first;

  Future<Animal> agregarVaca(String fincaId, String numero) async {
    final marcas = await fincas.verMarcas(fincaId).first;
    return eventos.agregarAnimal(
      revisarNuevo(
        BorradorAnimal(tipo: TipoNuevo.vaca, numero: numero),
        fincaId: fincaId,
        hoy: hoy,
        marcas: marcas,
        existentes: const [],
      ).animal!,
    );
  }

  Future<void> pesar(String fincaId, String animalId, double kg) =>
      eventos.anotarEventos(
        fincaId: fincaId,
        fecha: hoy,
        eventos: [EventoAnotado(animalId, DatosPesaje(kg: kg))],
      );

  Future<void> salir() async {
    await db.close();
    await cliente.auth.signOut();
    await cliente.dispose();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory carpeta;

  setUpAll(() async {
    await leerSupabaseLocal();
    carpeta = await Directory.systemTemp.createTemp('muuva_sin_senal');
  });
  tearDownAll(() async {
    try {
      await carpeta.delete(recursive: true);
    } on Object {
      // En Windows el archivo puede seguir tomado un momento.
    }
  });

  Future<Telefono> telefono(String correo) async {
    final t = await Telefono.entrar(correo, carpeta);
    addTearDown(t.salir);
    return t;
  }

  /// Una finca nueva de Ernesto, ya subida, con una vaca.
  Future<({String fincaId, Animal vaca})> fincaDePrueba(Telefono t) async {
    final finca = await t.fincas.crearFinca(
      nombre: 'Prueba sin señal ${DateTime.now().toIso8601String()}',
      siglaMarca: 'PS',
      duenoMarca: 'Ernesto',
    );
    final vaca = await t.agregarVaca(finca.id, '157');
    await t.sync.subir();
    expect(await t.cuantos('cola_por_subir'), 0);
    return (fincaId: finca.id, vaca: vaca);
  }

  test('1 · modo avión, 5 eventos, cerrar y abrir, suben y otro teléfono '
      'los ve', () async {
    final a = await telefono('ernesto@muuva.test');
    final (:fincaId, :vaca) = await fincaDePrueba(a);

    a.modoAvion = true;
    for (var i = 0; i < 5; i++) {
      await a.pesar(fincaId, vaca.id, 400.0 + i);
    }
    await expectLater(a.sync.subir(), throwsA(isA<ErrorDeRed>()));

    await a.cerrarYAbrir();
    expect(await a.cuantos('eventos', fincaId: fincaId), 5);
    expect((await a.sync.verCola().first).porSubir, 5);

    a.modoAvion = false;
    expect(await a.sync.subir(), 5);
    expect(await a.cuantos('cola_por_subir'), 0);
    expect(await a.enElServidor('eventos', fincaId), 5);

    final b = await telefono('ernesto@muuva.test');
    await b.sync.bajar(fincaId);
    expect(await b.cuantos('eventos', fincaId: fincaId), 5);
    final enB = (await b.rebano(fincaId)).single;
    expect(enB.animal.numero, '157');
    expect(enB.ultimoPeso?.kg, 404);
  });

  test('2 · se corta la señal a mitad de una subida: no hay '
      'duplicados', () async {
    final a = await telefono('ernesto@muuva.test');
    final (:fincaId, :vaca) = await fincaDePrueba(a);
    for (var i = 0; i < 5; i++) {
      await a.pesar(fincaId, vaca.id, 300.0 + i);
    }

    a.servidor.cortarLaProximaSubida = true;
    await expectLater(a.sync.subir(), throwsA(isA<ErrorDeRed>()));
    // Llegaron al servidor, pero el teléfono no se enteró.
    expect(await a.enElServidor('eventos', fincaId), 5);
    expect((await a.sync.verCola().first).porSubir, 5);

    await a.sync.subir();
    expect(await a.cuantos('cola_por_subir'), 0);
    expect(await a.enElServidor('eventos', fincaId), 5);
    expect(await a.sync.verRechazadas().first, isEmpty);
  });

  test('3 · dos teléfonos sin señal pesan el mismo animal: quedan los dos '
      'pesajes', () async {
    final a = await telefono('ernesto@muuva.test');
    final (:fincaId, :vaca) = await fincaDePrueba(a);
    final b = await telefono('ernesto@muuva.test');
    await b.sync.bajar(fincaId);

    a.modoAvion = true;
    b.modoAvion = true;
    await a.pesar(fincaId, vaca.id, 420);
    await b.pesar(fincaId, vaca.id, 425);
    a.modoAvion = false;
    b.modoAvion = false;

    await a.sync.subir();
    await b.sync.subir();
    await a.sync.bajar(fincaId);
    await b.sync.bajar(fincaId);
    expect(await a.enElServidor('eventos', fincaId), 2);
    expect(await a.cuantos('eventos', fincaId: fincaId), 2);
    expect(await b.cuantos('eventos', fincaId: fincaId), 2);
  });

  test('4 · el capataz sincroniza: su base no tiene ninguna fila de '
      'eventos_plata', () async {
    final dueno = await telefono('ernesto@muuva.test');
    expect(
      await dueno.enElServidor('eventos_plata', fincaEjemplo),
      greaterThan(0),
      reason: 'La finca de ejemplo tiene que tener plata para que valga',
    );

    final capataz = await telefono('mario@muuva.test');
    await capataz.sync.bajar(fincaEjemplo);
    expect(await capataz.cuantos('eventos'), greaterThan(0));
    expect(await capataz.cuantos('animales'), greaterThan(0));
    expect(await capataz.cuantos('eventos_plata'), 0);
  });

  test('fotos: suben al bucket privado y otro teléfono las baja', () async {
    final a = await telefono('ernesto@muuva.test');
    final (:fincaId, :vaca) = await fincaDePrueba(a);
    final ruta = '$fincaId/${vaca.id}/prueba.jpg';
    final bytes = Uint8List.fromList(List.generate(64, (i) => i));
    await a.db
        .into(a.db.fotosLocales)
        .insert(
          FotosLocalesCompanion.insert(
            ruta: ruta,
            bytes: bytes,
            miniatura: bytes,
            creadoEn: DateTime.now().toUtc(),
          ),
        );
    await a.db
        .into(a.db.fotosPorSubir)
        .insert(
          FotosPorSubirCompanion.insert(
            rutaLocal: ruta,
            rutaServidor: ruta,
            creadoEn: DateTime.now().toUtc(),
          ),
        );
    expect(await a.sync.subirFotos(), 1);
    // Repetir la subida (respuesta perdida) no es un error.
    await a.servidor.subirFoto(ruta, bytes);

    final b = await telefono('ernesto@muuva.test');
    expect(await b.sync.foto(ruta), bytes);

    // Alguien que no es de la finca no la ve.
    final otro = await telefono('rojas@muuva.test');
    expect(await otro.sync.foto(ruta), isNull);
  });
}
