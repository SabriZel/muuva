// Capturas de Mis animales y la ficha con la finca de ejemplo, para
// compararlas con el boceto.
//
//   flutter test tool/capturas/capturas_animales_test.dart \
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
import 'package:muuva/core/widgets/widgets.dart';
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
  lista,
  buscar157,
  prenadas,
  eligiendo,
  fichaPinta,
  fichaCria,
  fichaEditar,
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
  final (pinta, cria) = await tester.runAsync(() async {
    await cargarFincaEjemploSiVacia(db);
    final animales = await db.select(db.animales).get();
    final pinta = animales.firstWhere((a) => a.nombre == 'Pinta');
    final cria = animales.firstWhere(
      (a) => a.madreId == pinta.id && a.numero == null,
      orElse: () =>
          animales.firstWhere((a) => a.numero == null && a.madreId != null),
    );
    return (pinta.id, cria.id);
  }) as (String, String);

  final contenedor = ProviderContainer(
    overrides: [
      baseLocalProvider.overrideWithValue(db),
      servidorFincasProvider.overrideWithValue(null),
      hoyProvider.overrideWithValue(hoyEjemplo),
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
  await _esperar(tester);
  final router = contenedor.read(routerProvider);

  switch (pantalla) {
    case _Pantalla.lista:
    case _Pantalla.buscar157:
    case _Pantalla.prenadas:
    case _Pantalla.eligiendo:
      router.go(Rutas.animales);
    case _Pantalla.fichaPinta:
    case _Pantalla.fichaEditar:
      router.go(Rutas.fichaDe(pinta));
    case _Pantalla.fichaCria:
      router.go(Rutas.fichaDe(cria));
  }
  await _esperar(tester);

  switch (pantalla) {
    case _Pantalla.buscar157:
      await tester.enterText(find.byType(TextField).first, '157');
    case _Pantalla.prenadas:
      await tester.tap(find.text('Preñadas'));
    case _Pantalla.eligiendo:
      if (tamano.width >= 900) {
        final casillas = find.byType(Checkbox);
        await tester.tap(casillas.at(2));
        await tester.pump();
        await tester.tap(casillas.at(3));
        await tester.pump();
        await tester.tap(casillas.at(5));
      } else {
        final filas = find.byType(FilaAnimal);
        await tester.longPress(filas.first);
        await tester.pump();
        // Con letra grande la segunda fila queda bajo la barra de abajo.
        if (!grande) await tester.tap(filas.at(1));
      }
    case _Pantalla.fichaEditar:
      await tester.scrollUntilVisible(
        find.text('Editar datos'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar datos'));
    default:
      break;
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
