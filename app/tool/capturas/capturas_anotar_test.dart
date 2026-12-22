// Capturas de Anotar con la finca de ejemplo, para compararlas con el
// boceto (Anotar, Escritorio-Anotar y AnotarBaja).
//
//   flutter test tool/capturas/capturas_anotar_test.dart \
//     --dart-define=CAPTURAS=<carpeta>
//
// No corre con `flutter test` (está fuera de test/).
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
import 'package:muuva/core/rutas/rutas.dart';
import 'package:muuva/data/ejemplo/cargar_ejemplo.dart';
import 'package:muuva/data/ejemplo/finca_ejemplo.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/proveedores.dart';

const carpeta = String.fromEnvironment('CAPTURAS');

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

enum _Pantalla {
  parto,
  guardado,
  destete,
  vacuna,
  prenez,
  venta,
  baja,
  errores,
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
  await tester.runAsync(() => cargarFincaEjemploSiVacia(db));

  final contenedor = ProviderContainer(
    overrides: [
      baseLocalProvider.overrideWithValue(db),
      servidorFincasProvider.overrideWithValue(null),
      hoyProvider.overrideWithValue(hoyEjemplo),
      letraGrandeProvider.overrideWith(() => _LetraFija(grande)),
      haySenalProvider.overrideWithValue(
        AsyncValue.data(pantalla != _Pantalla.guardado),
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
  final router = contenedor.read(routerProvider);

  router.go(Rutas.anotar);
  await _esperar(tester);

  // Que no quede bajo la barra de abajo antes de tocar.
  Future<void> tocar(String texto) async {
    final f = find.text(texto).first;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    if (tester.getCenter(f).dy > tamano.height - 140) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -160));
      await tester.pumpAndSettle();
    }
    await tester.tap(f);
    await tester.pump();
  }

  Finder campo(Pattern etiqueta) => find.descendant(
    of: find
        .ancestor(
          of: find.textContaining(etiqueta),
          matching: find.byType(Column),
        )
        .first,
    matching: find.byType(TextField),
  );

  Future<void> buscar(String texto, String elegir) async {
    final buscador = find.widgetWithText(
      TextField,
      'Identificación, arete o nombre',
    );
    await tester.ensureVisible(buscador);
    await tester.pumpAndSettle();
    await tester.enterText(buscador, texto);
    await tester.pump();
    await tocar(elegir);
  }

  switch (pantalla) {
    case _Pantalla.parto:
      await buscar('212', 'Mora');
      await tocar('Macho');
    case _Pantalla.guardado:
      await buscar('212', 'Mora');
      await tocar('Hembra');
      await tocar('Guardar');
      await _esperar(tester, 100);
    case _Pantalla.destete:
      await tocar('Destete');
      final todos = find.textContaining('Todos los de');
      if (todos.evaluate().isNotEmpty) {
        await tester.tap(todos.first);
        await tester.pump();
      }
    case _Pantalla.vacuna:
      await tocar('Vacuna');
      await buscar('157', 'Pinta');
      await buscar('212', 'Mora');
      await tocar('Aftosa');
    case _Pantalla.prenez:
      await tocar('Preñez');
      await buscar('157', 'Pinta');
      await tocar('Preñada');
      await tester.enterText(campo('Meses de preñez'), '5');
      await tester.pump();
    case _Pantalla.venta:
      await tocar('Venta');
      await buscar('004', 'Bravo');
    case _Pantalla.baja:
      await tocar(tamano.width < 900 ? 'Murió' : 'Murió / se perdió');
      await buscar('212', 'Mora');
      await tocar('No aparece');
    case _Pantalla.errores:
      await tocar('Guardar');
  }
  await _esperar(tester, 200);

  final caja =
      llave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final imagen = await caja.toImage(pixelRatio: 2);
    final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
    await File('$carpeta/$nombre.png')
        .writeAsBytes(datos!.buffer.asUint8List());
  });
}
