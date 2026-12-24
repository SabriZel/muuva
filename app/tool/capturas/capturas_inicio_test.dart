// Capturas de Inicio y Resumen con la finca de ejemplo, para compararlas
// con el boceto (Main, Escritorio-Panel y Resumen).
//
//   flutter test tool/capturas/capturas_inicio_test.dart \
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
import 'package:muuva/data/repositorios/eventos_repositorio.dart';
import 'package:muuva/domain/domain.dart';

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

enum _Pantalla { inicio, avisosNuevos, todoAlDia, delAviso, resumen }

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

/// Un tratamiento con retiro a Mora y un servicio de hace 46 días a una
/// vacía: suman los avisos "en retiro" y "servidas sin tacto".
Future<void> _avisosNuevos(BaseLocal db) async {
  final ejemplo = generarFincaEjemplo();
  final r = calcularRebano(
    ejemplo.animales,
    ejemplo.eventos,
    hoy: hoyEjemplo,
    reglas: ReglasFinca.de(ejemplo.finca),
  );
  final mora = r.firstWhere((a) => a.animal.nombre == 'Mora');
  final vacia = r.firstWhere(
    (a) =>
        a.enFinca.estado.esta &&
        a.reproductivo.estado == EstadoReproductivo.vacia &&
        diasEntre(a.reproductivo.desde ?? hoyEjemplo, hoyEjemplo) > 50,
  );
  final repositorio = EventosRepositorio(db);
  await repositorio.anotarEventos(
    fincaId: mora.animal.fincaId,
    fecha: hoyEjemplo,
    eventos: [
      EventoAnotado(
        mora.id,
        const DatosTratamiento(problema: 'Parásitos', diasRetiro: 30),
      ),
    ],
  );
  await repositorio.anotarEventos(
    fincaId: vacia.animal.fincaId,
    fecha: sumarDias(hoyEjemplo, -46),
    eventos: [EventoAnotado(vacia.id, const DatosServicio())],
  );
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
    if (pantalla == _Pantalla.avisosNuevos) await _avisosNuevos(db);
  });

  final contenedor = ProviderContainer(
    overrides: [
      baseLocalProvider.overrideWithValue(db),
      servidorFincasProvider.overrideWithValue(null),
      hoyProvider.overrideWithValue(hoyEjemplo),
      ahoraProvider.overrideWithValue(DateTime(2026, 12, 19, 8)),
      letraGrandeProvider.overrideWith(() => _LetraFija(grande)),
      haySenalProvider.overrideWithValue(const AsyncValue.data(true)),
      miRolProvider.overrideWithValue(const AsyncValue.data('dueno')),
      if (pantalla == _Pantalla.todoAlDia)
        avisosProvider.overrideWithValue(const AsyncValue.data([])),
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

  router.go(switch (pantalla) {
    _Pantalla.resumen => Rutas.resumen,
    _Pantalla.delAviso => Rutas.animalesDelAviso(TipoAviso.toretesParaDecidir),
    _ => Rutas.inicio,
  });
  await _esperar(tester);
  if (pantalla == _Pantalla.avisosNuevos && tamano.width < 900) {
    // Los avisos nuevos quedan abajo: se baja hasta ellos.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -420));
    await tester.pumpAndSettle();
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
