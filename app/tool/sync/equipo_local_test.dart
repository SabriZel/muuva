// "Terminado" de la Parte 13, contra el Supabase LOCAL (nunca contra
// muuva-prueba): el dueño invita a un capataz por correo; el capataz entra,
// ve la finca, anota, y no ve ningún precio.
//
// Correr desde app/ (con `supabase start`):
//   flutter test tool/sync/equipo_local_test.dart
@Timeout(Duration(minutes: 3))
library;

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/data/remoto/servidor_equipo.dart';
import 'package:muuva/data/repositorios/equipo_repositorio.dart';
import 'package:muuva/domain/domain.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pruebas_sin_senal_test.dart'
    show Telefono, clave, contrasena, hoy, leerSupabaseLocal, url;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory carpeta;

  setUpAll(() async {
    await leerSupabaseLocal();
    carpeta = await Directory.systemTemp.createTemp('muuva-equipo-');
  });

  tearDownAll(() async {
    try {
      await carpeta.delete(recursive: true);
    } on Object {
      // En Windows el archivo puede seguir tomado un momento.
    }
  });

  test('el dueño invita a un capataz: entra, ve la finca, anota y no ve '
      'precios', () async {
    // Ernesto arma una finca con una vaca comprada (con precio).
    final ernesto = await Telefono.entrar('ernesto@muuva.test', carpeta);
    addTearDown(ernesto.salir);
    final finca = await ernesto.fincas.crearFinca(
      nombre: 'Prueba equipo ${DateTime.now().toIso8601String()}',
      siglaMarca: 'PE',
      duenoMarca: 'Ernesto',
    );
    final vaca = await ernesto.agregarVaca(finca.id, '157');
    await ernesto.eventos.anotar(
      fincaId: finca.id,
      animalId: vaca.id,
      fecha: hoy,
      datos: const DatosCompra(vendedor: 'Feria'),
      montoCentavos: 650000,
    );
    await ernesto.sync.subir();
    expect(await ernesto.enElServidor('eventos_plata', finca.id), 1);

    // Invita por correo a alguien que todavía no tiene cuenta.
    final correo =
        'capataz-${DateTime.now().microsecondsSinceEpoch}@muuva.test';
    final equipo = EquipoRepositorio(
      ernesto.db,
      servidor: ServidorEquipoSupabase(ernesto.cliente),
    );
    await equipo.invitar(
      fincaId: finca.id,
      correo: correo,
      rol: RolFinca.capataz,
    );

    // Esa persona crea su cuenta y entra (como en la app: al entrar se
    // aceptan sus invitaciones).
    final alta = SupabaseClient(
      url,
      clave,
      authOptions: const AuthClientOptions(
        authFlowType: AuthFlowType.implicit,
        autoRefreshToken: false,
      ),
    );
    await alta.auth.signUp(email: correo, password: contrasena);
    await alta.auth.signOut();
    await alta.dispose();

    final capataz = await Telefono.entrar(correo, carpeta);
    addTearDown(capataz.salir);
    final aceptadas = await capataz.cliente.rpc<List<dynamic>>(
      'aceptar_invitaciones',
    );
    expect(aceptadas, contains(finca.id));

    // Ve la finca y la vaca.
    await capataz.sync.bajar(finca.id);
    expect(await capataz.cuantos('fincas'), greaterThanOrEqualTo(1));
    final rebano = await capataz.rebano(finca.id);
    expect(rebano.single.animal.numero, '157');

    // No ve ningún precio: ni en el servidor ni en su celular.
    expect(await capataz.enElServidor('eventos_plata', finca.id), 0);
    expect(await capataz.cuantos('eventos_plata', fincaId: finca.id), 0);

    // Anota un peso y sube.
    await capataz.pesar(finca.id, vaca.id, 420);
    expect(await capataz.sync.subir(), 1);
    expect(await capataz.sync.verRechazadas().first, isEmpty);
    // La compra de Ernesto y el peso del capataz.
    final pesos = await ernesto.cliente
        .from('eventos')
        .count()
        .eq('finca_id', finca.id)
        .eq('tipo', 'pesaje');
    expect(pesos, 1);
  });
}
