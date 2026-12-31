// Capturas de Cargar desde Excel.
//
//   flutter test tool/capturas/capturas_importar_test.dart \
//     --dart-define=CAPTURAS=<carpeta> \
//     [--dart-define=TOBOROCHI=<ruta del .zip>] \
//     [--dart-define=COLA=<archivo .json>]
//
// Las planillas son las de test/fixtures (inventadas). La copia de Toborochi
// se pasa con TOBOROCHI y nunca se copia al repositorio: con ella también se
// carga todo en una finca nueva y, con COLA, se guarda la cola por subir para
// probarla contra el Supabase local. Las capturas y la cola tienen datos de
// la finca: déjalas fuera del repositorio.
//
// No corre con `flutter test` (está fuera de test/).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart'
    show DatabaseConnection, OrderingTerm, Value, driftRuntimeOptions;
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
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/domain/domain.dart';
import 'package:muuva/features/importar/importar_pantalla.dart';

const carpeta = String.fromEnvironment('CAPTURAS');
const toborochi = String.fromEnvironment('TOBOROCHI');
const cola = String.fromEnvironment('COLA');

/// Quien carga en la finca nueva (el mismo id se crea en el Supabase local).
const usuarioPrueba = '00000000-0000-4000-8000-00000000c0de';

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

const celular = Size(390, 844);
const celular360 = Size(360, 740);
const computadora = Size(1440, 900);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUpAll(() async {
    if (carpeta.isEmpty) fail('Falta --dart-define=CAPTURAS=<carpeta>');
    await _cargarLetras();
  });

  for (final (nombre, tamano) in [
    ('celular', celular),
    ('celular360', celular360),
    ('celular360-letragrande', celular360),
    ('computadora', computadora),
  ]) {
    final grande = nombre.endsWith('letragrande');
    testWidgets('elegir-$nombre', (tester) async {
      final s = await _abrir(tester, tamano, grande: grande);
      await s.foto('1-elegir-$nombre');
    });

    testWidgets('columnas-$nombre', (tester) async {
      final s = await _abrir(
        tester,
        tamano,
        grande: grande,
        archivo: 'test/fixtures/planilla_desordenada.csv',
      );
      await s.tocar('Una planilla de Excel');
      await s.foto('2-columnas-$nombre');
    });

    testWidgets('previa-planilla-$nombre', (tester) async {
      final s = await _abrir(
        tester,
        tamano,
        grande: grande,
        archivo: 'test/fixtures/planilla_con_errores.csv',
      );
      await s.tocar('Una planilla de Excel');
      await s.tocar('Ver vista previa');
      await s.foto('3-previa-planilla-$nombre', alto: 2000);
    });

    testWidgets('listo-planilla-$nombre', (tester) async {
      final s = await _abrir(
        tester,
        tamano,
        grande: grande,
        archivo: 'test/fixtures/planilla_desordenada.csv',
      );
      await s.tocar('Una planilla de Excel');
      await s.tocar('Ver vista previa');
      await s.tocar('Cargar 5 animales');
      await s.foto('4-listo-planilla-$nombre');
    });

    if (toborochi.isNotEmpty && !nombre.startsWith('celular360')) {
      testWidgets('toborochi-$nombre', (tester) async {
        final s = await _abrir(
          tester,
          tamano,
          grande: grande,
          archivo: toborochi,
          fincaNueva: true,
        );
        await s.tocar('Una copia de Toborochi');
        await s.foto('5-previa-toborochi-$nombre', alto: 2600);
        // Los dueños sin fierro propio ya vienen con el interruptor
        // apagado (ver 08-finca.md): no se toca nada.
        final interruptores = find.byType(Switch);
        await tester.ensureVisible(interruptores.last);
        await tester.pumpAndSettle();
        await s.foto('6-duenos-toborochi-$nombre', alto: 2600);
        await s.tocar(RegExp(r'^Cargar \d+ animales$'));
        await s.foto('7-cargando-toborochi-$nombre');
        for (var i = 0; i < 600; i++) {
          if (find.text('Muuva y Toborochi').evaluate().isNotEmpty) break;
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 500)),
          );
          await tester.pump();
        }
        expect(find.text('Muuva y Toborochi'), findsOneWidget);
        await _esperar(tester);
        await s.foto('8-informe-toborochi-$nombre', alto: 2600);
        if (cola.isNotEmpty && nombre == 'computadora') {
          await tester.runAsync(() async {
            final filas = await (s.db.select(
              s.db.colaPorSubir,
            )..orderBy([(c) => OrderingTerm.asc(c.id)])).get();
            await File(cola).writeAsString(
              jsonEncode([
                for (final f in filas)
                  {
                    'tabla': f.tabla,
                    'operacion': f.operacion,
                    'payload': jsonDecode(f.payload),
                  },
              ]),
            );
          });
        }
      }, timeout: const Timeout(Duration(minutes: 10)));
    }
  }
}

class _Sesion {
  _Sesion(this.tester, this.tamano, this.db, this.llave);

  final WidgetTester tester;
  final Size tamano;
  final BaseLocal db;
  final GlobalKey llave;

  Future<void> tocar(Pattern texto, {int espera = 400}) async {
    final f = texto is String
        ? find.text(texto).first
        : find.textContaining(texto).first;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    if (tester.getCenter(f).dy > tester.view.physicalSize.height / 2 - 140) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -160));
      await tester.pumpAndSettle();
    }
    await tester.tap(f);
    await _esperar(tester, espera);
  }

  /// Saca la foto; con [alto], de la pantalla entera hasta ese alto.
  Future<void> foto(String nombre, {double? alto}) async {
    if (alto != null) {
      tester.view.physicalSize = Size(tamano.width, alto) * 2;
      await _esperar(tester, 200);
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 5000));
    await tester.pumpAndSettle();
    final caja =
        llave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final imagen = await caja.toImage(pixelRatio: 2);
      final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
      await File('$carpeta/$nombre.png')
          .writeAsBytes(datos!.buffer.asUint8List());
    });
    if (alto != null) {
      tester.view.physicalSize = tamano * 2;
      await _esperar(tester, 200);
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

Future<_Sesion> _abrir(
  WidgetTester tester,
  Size tamano, {
  String? archivo,
  bool fincaNueva = false,
  bool grande = false,
}) async {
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
  var hoy = hoyEjemplo;
  if (fincaNueva) {
    hoy = dia(2026, 12, 22);
    await tester.runAsync(() async {
      await db.cambiarYo(const YoCompanion(usuarioId: Value(usuarioPrueba)));
      await FincasRepositorio(db).crearFinca(
        nombre: 'Finca de prueba',
        siglaMarca: 'EZ',
        duenoMarca: 'Ernesto',
      );
    });
  } else {
    await tester.runAsync(() => cargarFincaEjemploSiVacia(db));
  }
  final bytes = archivo == null
      ? Uint8List(0)
      : (await tester.runAsync(() => File(archivo).readAsBytes()))!;
  final contenedor = ProviderContainer(
    overrides: [
      baseLocalProvider.overrideWithValue(db),
      letraGrandeProvider.overrideWith(() => _LetraFija(grande)),
      servidorFincasProvider.overrideWithValue(null),
      hoyProvider.overrideWithValue(hoy),
      elegirArchivoProvider.overrideWithValue(
        (_) async => (
          nombre: archivo?.split(RegExp(r'[\\/]')).last ?? 'x',
          bytes: bytes,
        ),
      ),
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
  contenedor.read(routerProvider).go(Rutas.importar);
  await _esperar(tester);
  return _Sesion(tester, tamano, db, llave);
}
