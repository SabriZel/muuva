// Capturas de Entrar y la Bienvenida para compararlas con el boceto.
//
//   flutter test tool/capturas/capturas_entrada_test.dart \
//     --dart-define=CAPTURAS=<carpeta>
//
// Dibuja las pantallas con la Roboto y los íconos reales y guarda un PNG por
// pantalla y tamaño. No corre con `flutter test` (está fuera de test/).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muuva/app.dart';
import 'package:muuva/core/marca/letra_grande.dart';
import 'package:muuva/core/marca/tema.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/proveedores.dart';
import 'package:muuva/data/remoto/autenticacion.dart';
import 'package:muuva/data/repositorios/entrada_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';

const carpeta = String.fromEnvironment('CAPTURAS');

const ernesto = UsuarioEntrado(
  id: '00000000-0000-4000-8000-000000000001',
  correo: 'ernesto.zelada@gmail.com',
);

class _AuthDePrueba implements Autenticacion {
  @override
  Future<void> mandarCodigo(String correo) async {}

  @override
  Future<UsuarioEntrado> verificarCodigo(String c, String codigo) async =>
      ernesto;

  @override
  Future<void> entrarConGoogle() async {}

  @override
  Stream<UsuarioEntrado?> cambios() => const Stream.empty();

  @override
  Future<void> salir() async {}
}

class _LetraFija extends LetraGrande {
  _LetraFija(this.valor);

  final bool valor;

  @override
  bool build() => valor;
}

Future<void> _cargarLetras() async {
  final roboto = FontLoader(familiaRoboto);
  for (final peso in ['Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    roboto.addFont(rootBundle.load('assets/fuentes/Roboto-$peso.ttf'));
  }
  await roboto.load();
  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(
      rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
    );
  await lucide.load();
}

enum _Pantalla { correo, codigo, bienvenida, bienvenidaError }

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUpAll(() async {
    if (carpeta.isEmpty) {
      fail('Falta --dart-define=CAPTURAS=<carpeta>');
    }
    await _cargarLetras();
  });


  const tamanos = {
    'celular': Size(390, 844),
    'celular360': Size(360, 740),
    'computadora': Size(1440, 900),
  };

  for (final pantalla in _Pantalla.values) {
    for (final MapEntry(key: nombreTamano, value: tamano) in tamanos.entries) {
      for (final grande in [false, true]) {
        if (grande && nombreTamano != 'celular360') continue;
        final nombre =
            '${pantalla.name}-$nombreTamano${grande ? '-letragrande' : ''}';
        testWidgets(nombre, (tester) async {
          await _capturar(tester, pantalla, tamano, grande, nombre);
        });
      }
    }
  }
}

Future<void> _capturar(
  WidgetTester tester,
  _Pantalla pantalla,
  Size tamano,
  bool grande,
  String nombre,
) async {
  // Como en web y Windows: con la Roboto empaquetada.
  debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
  tester.view
    ..physicalSize = tamano * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  final db = BaseLocal(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  final auth = _AuthDePrueba();
  if (pantalla == _Pantalla.bienvenida ||
      pantalla == _Pantalla.bienvenidaError) {
    await EntradaRepositorio(
      db,
      autenticacion: auth,
      fincas: FincasRepositorio(db),
    ).alEntrar(ernesto);
  }

  final contenedor = ProviderContainer(
    overrides: [
      baseLocalProvider.overrideWithValue(db),
      autenticacionProvider.overrideWithValue(auth),
      servidorFincasProvider.overrideWithValue(null),
      letraGrandeProvider.overrideWith(() => _LetraFija(grande)),
    ],
  );
  addTearDown(contenedor.dispose);
  final llave = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: llave,
      child: UncontrolledProviderScope(
        container: contenedor,
        child: const MuuvaApp(),
      ),
    ),
  );
  // El logo es un SVG: se lee del paquete fuera del reloj falso.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pumpAndSettle();

  switch (pantalla) {
    case _Pantalla.correo:
      break;
    case _Pantalla.codigo:
      await tester.enterText(
        find.byType(TextField),
        'ernesto.zelada@gmail.com',
      );
      await tester.tap(find.text('Mandar código'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '4821');
      await tester.pump(const Duration(seconds: 7));
    case _Pantalla.bienvenida:
      break;
    case _Pantalla.bienvenidaError:
      await tester.ensureVisible(find.text('Empezar'));
      await tester.tap(find.text('Empezar'));
      await tester.pumpAndSettle();
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();

  final caja =
      llave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final imagen = await caja.toImage(pixelRatio: 2);
    final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
    await File('$carpeta/$nombre.png')
        .writeAsBytes(datos!.buffer.asUint8List());
  });
}
