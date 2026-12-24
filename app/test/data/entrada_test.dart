import 'dart:async';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/remoto/autenticacion.dart';
import 'package:muuva/data/remoto/servidor_fincas.dart';
import 'package:muuva/data/repositorios/entrada_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/domain/domain.dart';

const ana = UsuarioEntrado(
  id: '00000000-0000-4000-8000-0000000000a1',
  correo: 'Ana.Rojas@Gmail.com',
);
const fincaInvitada = '00000000-0000-4000-8000-0000000000f1';

/// Una sesión que se puede empujar a mano.
class AutenticacionFalsa implements Autenticacion {
  // Se cierra en tearDown.
  // ignore: close_sinks
  final sesiones = StreamController<UsuarioEntrado?>.broadcast();
  var salio = false;

  @override
  Stream<UsuarioEntrado?> cambios() => sesiones.stream;

  @override
  Future<void> salir() async => salio = true;

  @override
  Future<void> entrarConGoogle() async {}

  @override
  Future<void> mandarCodigo(String correo) async {}

  @override
  Future<UsuarioEntrado> verificarCodigo(String correo, String codigo) async =>
      ana;
}

class ServidorFalso implements ServidorFincas {
  ServidorFalso({this.invitadas = const [], this.datos, this.falla = false});

  final List<String> invitadas;
  final FincasDelServidor? datos;
  final bool falla;
  var veces = 0;

  @override
  Future<List<String>> aceptarInvitaciones() async {
    veces++;
    if (falla) throw Exception('SocketException: sin señal');
    return invitadas;
  }

  @override
  Future<FincasDelServidor> bajarMisFincas() async =>
      datos ?? const FincasDelServidor();
}

FincasDelServidor fincaDelServidor(String fincaId, String usuarioId) {
  const momento = '2026-12-01T12:00:00+00:00';
  return FincasDelServidor(
    fincas: [
      {
        'id': fincaId,
        'nombre': 'Estancia San José',
        'ubicacion': null,
        'tamano_aprox': '100_200',
        'edad_destete_meses': 8,
        'edad_adulto_meses': 24,
        'creado_en': momento,
        'creado_por': 'otro',
        'actualizado_en': momento,
        'seq': 10,
      },
    ],
    usuariosFinca: [
      {
        'finca_id': fincaId,
        'usuario_id': usuarioId,
        'rol': 'capataz',
        'puede_sanidad': true,
        'activo': true,
        'creado_en': momento,
        'seq': 11,
      },
    ],
    marcas: [
      {
        'id': 'm1',
        'finca_id': fincaId,
        'sigla': 'EZ',
        'dueno_nombre': 'Ernesto',
        'dueno_usuario_id': null,
        'foto_path': null,
        'creado_en': momento,
        'creado_por': 'otro',
        'actualizado_en': momento,
        'seq': 12,
      },
    ],
    lotes: [
      {
        'id': 'l1',
        'finca_id': fincaId,
        'nombre': 'Lote 1',
        'activo': true,
        'creado_en': momento,
        'creado_por': 'otro',
        'actualizado_en': momento,
        'seq': 13,
      },
    ],
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late AutenticacionFalsa auth;

  setUp(() {
    db = BaseLocal(NativeDatabase.memory());
    auth = AutenticacionFalsa();
  });

  tearDown(() async {
    await auth.sesiones.close();
    await db.close();
  });

  EntradaRepositorio repo({ServidorFincas? servidor}) => EntradaRepositorio(
    db,
    autenticacion: auth,
    fincas: FincasRepositorio(db),
    servidor: servidor,
  );

  test('sin nadie adentro, el estado es afuera', () async {
    expect(await repo().verEstado().first, EstadoEntrada.afuera);
  });

  test('alguien nuevo entra, ve la Bienvenida, crea su finca y queda '
      'adentro', () async {
    final entrada = repo(servidor: ServidorFalso());
    final estados = <EstadoEntrada>[];
    final sub = entrada.verEstado().listen(estados.add);

    await entrada.alEntrar(ana);
    final perfil = await db.select(db.perfiles).getSingle();
    expect(perfil.nombre, 'Ana Rojas');
    expect(perfil.correo, 'ana.rojas@gmail.com');

    final finca = await entrada.empezar(
      nombreFinca: '  El Rodeo ',
      tamano: TamanoFinca.de100a200,
    );
    expect(finca.nombre, 'El Rodeo');
    expect(finca.tamanoAprox, TamanoFinca.de100a200);

    final marca = await db.select(db.marcas).getSingle();
    expect(marca.sigla, 'AR');
    expect(marca.duenoNombre, 'Ana Rojas');
    expect(marca.duenoUsuarioId, ana.id);
    expect((await db.select(db.lotes).getSingle()).nombre, 'Lote 1');
    expect(await db.select(db.colaPorSubir).get(), hasLength(3));

    await pumpEventQueue();
    expect(estados, [
      EstadoEntrada.afuera,
      EstadoEntrada.sinFinca,
      EstadoEntrada.adentro,
    ]);
    await sub.cancel();
  });

  test('al cerrar y abrir la app sigue adentro', () async {
    await repo().alEntrar(ana);
    await repo().empezar(nombreFinca: 'El Rodeo');

    // Otra "apertura": repositorio nuevo sobre la misma base.
    expect(await repo().verEstado().first, EstadoEntrada.adentro);
  });

  test('con una invitación pendiente entra directo a esa finca', () async {
    final servidor = ServidorFalso(
      invitadas: [fincaInvitada],
      datos: fincaDelServidor(fincaInvitada, ana.id),
    );
    final entrada = repo(servidor: servidor);
    await entrada.alEntrar(ana);

    expect(await entrada.verEstado().first, EstadoEntrada.adentro);
    final yo = await db.leerYo();
    expect(yo.fincaActivaId, fincaInvitada);
    final rol = await FincasRepositorio(db).miRol(fincaInvitada);
    expect(rol, 'capataz');
    expect((await db.select(db.marcas).getSingle()).sigla, 'EZ');
    expect(await db.select(db.colaPorSubir).get(), isEmpty);
  });

  test('sin señal después de entrar, igual sigue a la Bienvenida', () async {
    final entrada = repo(servidor: ServidorFalso(falla: true));
    await entrada.alEntrar(ana);
    expect(await entrada.verEstado().first, EstadoEntrada.sinFinca);
  });

  test('la sesión que vuelve de Google se registra una sola vez', () async {
    final servidor = ServidorFalso();
    final entrada = repo(servidor: servidor);
    final sub = entrada.vigilarSesion().listen(null);

    auth.sesiones.add(ana);
    await pumpEventQueue();
    auth.sesiones.add(ana);
    await pumpEventQueue();

    expect(servidor.veces, 1);
    expect(await entrada.verEstado().first, EstadoEntrada.sinFinca);
    await sub.cancel();
  });

  test('otra persona en el mismo celular no hereda la finca activa', () async {
    await repo().alEntrar(ana);
    await repo().empezar(nombreFinca: 'El Rodeo');
    await repo().alEntrar(
      const UsuarioEntrado(id: 'otra', correo: 'otra@gmail.com'),
    );
    expect((await db.leerYo()).fincaActivaId, isNull);
  });

  test('si entra otra persona, se borra lo que había en el celular', () async {
    final entrada = repo();
    await entrada.alEntrar(ana);
    await entrada.empezar(nombreFinca: 'El Rodeo');
    await entrada.salir();
    expect(await db.select(db.fincas).get(), hasLength(1));

    await entrada.alEntrar(
      const UsuarioEntrado(id: 'otra', correo: 'otra@gmail.com'),
    );
    expect(await db.select(db.fincas).get(), isEmpty);
    expect(await db.select(db.marcas).get(), isEmpty);
    expect(await db.select(db.colaPorSubir).get(), isEmpty);
    final yo = await db.leerYo();
    expect(yo.usuarioId, 'otra');
    expect(yo.datosDe, 'otra');
    expect(
      yo.dispositivoId,
      isNotEmpty,
      reason: 'el celular sigue siendo el mismo',
    );
  });

  test('si vuelve la misma persona, lo guardado sigue ahí', () async {
    final entrada = repo();
    await entrada.alEntrar(ana);
    final finca = await entrada.empezar(nombreFinca: 'El Rodeo');
    await entrada.salir();
    await entrada.alEntrar(ana);
    expect(await db.select(db.fincas).get(), hasLength(1));
    expect((await db.leerYo()).fincaActivaId, finca.id);
  });

  test('salir deja el celular afuera', () async {
    final entrada = repo();
    await entrada.alEntrar(ana);
    await entrada.empezar(nombreFinca: 'El Rodeo');
    await entrada.salir();
    expect(auth.salio, isTrue);
    expect(await entrada.verEstado().first, EstadoEntrada.afuera);
  });

  test('empezar sin nadie adentro es un error', () async {
    await db.cambiarYo(const YoCompanion(usuarioId: Value(null)));
    expect(() => repo().empezar(nombreFinca: 'X'), throwsStateError);
  });

  group('errores de Supabase Auth', () {
    test('sin respuesta es sin señal; un 5xx es el servidor lento', () {
      expect(
        AutenticacionSupabase.motivoReintentable(null),
        MotivoError.sinSenal,
      );
      expect(
        AutenticacionSupabase.motivoReintentable('504'),
        MotivoError.servidorLento,
      );
    });

    test('se traducen a motivos', () {
      expect(
        AutenticacionSupabase.motivoDe('otp_expired', '403', 'x'),
        MotivoError.codigoMalo,
      );
      expect(
        AutenticacionSupabase.motivoDe(
          null,
          '403',
          'Token has expired or is invalid',
        ),
        MotivoError.codigoMalo,
      );
      expect(
        AutenticacionSupabase.motivoDe(
          'over_email_send_rate_limit',
          '429',
          'x',
        ),
        MotivoError.muchosIntentos,
      );
      expect(
        AutenticacionSupabase.motivoDe('email_address_invalid', '400', 'x'),
        MotivoError.correoMalo,
      );
      expect(
        AutenticacionSupabase.motivoDe(null, '500', 'x'),
        MotivoError.otro,
      );
    });
  });
}
