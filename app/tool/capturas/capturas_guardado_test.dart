// Capturas del estado de guardado, "Lo guardado" y la primera carga, con la
// finca de ejemplo.
//
//   flutter test tool/capturas/capturas_guardado_test.dart \
//     --dart-define=CAPTURAS=<carpeta>
//
// No corre con `flutter test` (está fuera de test/).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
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
import 'package:muuva/core/rutas/rutas.dart';
import 'package:muuva/data/ejemplo/cargar_ejemplo.dart';
import 'package:muuva/data/ejemplo/finca_ejemplo.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/proveedores.dart';
import 'package:muuva/data/sync/servidor_sync.dart';
import 'package:muuva/data/sync/sincronizacion.dart';

const carpeta = String.fromEnvironment('CAPTURAS');

class _LetraFija extends LetraGrande {
  _LetraFija(this.valor);

  final bool valor;

  @override
  bool build() => valor;
}

class _Quieta extends Sincronizacion {
  _Quieta(this.inicial);

  final EstadoSincronizacion inicial;

  @override
  EstadoSincronizacion build() => inicial;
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

enum _Pantalla {
  sinSenal,
  noSeSubio,
  guardado,
  guardadoSinServidor,
  primeraCarga,
  cargaSinSenal,
}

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

Future<void> _esperar(WidgetTester tester, [int ms = 400]) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: ms)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

Future<void> _capturar(
  WidgetTester tester,
  _Pantalla pantalla,
  Size tamano,
  bool grande,
  String nombre,
) async {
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
  await tester.runAsync(() async {
    await cargarFincaEjemploSiVacia(db);
    final porSubir = switch (pantalla) {
      _Pantalla.sinSenal || _Pantalla.guardado => 3,
      _ => 0,
    };
    for (var i = 0; i < porSubir; i++) {
      await db.encolar(
        tabla: 'eventos',
        filaId: 'e$i',
        operacion: 'insert',
        payload: {'id': 'e$i'},
        ahora: DateTime.utc(2026, 12, 19),
      );
    }
    if (pantalla == _Pantalla.noSeSubio || pantalla == _Pantalla.guardado) {
      await db
          .into(db.colaPorSubir)
          .insert(
            ColaPorSubirCompanion.insert(
              tabla: 'animales',
              filaId: 'a1',
              operacion: 'insert',
              payload: '{"numero":"157"}',
              creadoEn: DateTime.utc(2026, 12, 18, 15),
              ultimoError: const Value(
                'Ya había un animal con esa identificación en la finca. '
                'Revisa si es el mismo.',
              ),
              intentos: const Value(1),
            ),
          );
    }
  });

  final estado = switch (pantalla) {
    _Pantalla.primeraCarga => const EstadoSincronizacion(
      trabajando: true,
      primeraCarga: TrayendoAnimales((
        animales: 120,
        total: 225,
        historia: false,
      )),
    ),
    _Pantalla.cargaSinSenal => const EstadoSincronizacion(
      primeraCarga: CargaSinSenal(),
    ),
    _ => EstadoSincronizacion(ultimaVez: DateTime(2026, 12, 19, 7, 42)),
  };
  final contenedor = ProviderContainer(
    overrides: [
      baseLocalProvider.overrideWithValue(db),
      servidorFincasProvider.overrideWithValue(null),
      servidorSyncProvider.overrideWithValue(
        pantalla == _Pantalla.guardadoSinServidor
            ? null
            : const SinServidorSync(),
      ),
      sincronizacionProvider.overrideWith(() => _Quieta(estado)),
      hayWifiProvider.overrideWithValue(const AsyncValue.data(true)),
      hoyProvider.overrideWithValue(hoyEjemplo),
      ahoraProvider.overrideWithValue(DateTime(2026, 12, 19, 8)),
      letraGrandeProvider.overrideWith(() => _LetraFija(grande)),
      haySenalProvider.overrideWithValue(
        AsyncValue.data(pantalla != _Pantalla.sinSenal),
      ),
      miRolProvider.overrideWithValue(const AsyncValue.data('dueno')),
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
  await _esperar(tester);
  contenedor.read(routerProvider).go(switch (pantalla) {
    _Pantalla.guardado || _Pantalla.guardadoSinServidor => Rutas.guardado,
    _ => Rutas.inicio,
  });
  await _esperar(tester);

  final caja =
      llave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final imagen = await caja.toImage(pixelRatio: 2);
    final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
    await File('$carpeta/$nombre.png')
        .writeAsBytes(datos!.buffer.asUint8List());
  });
}
