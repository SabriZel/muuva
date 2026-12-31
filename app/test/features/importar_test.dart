import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muuva/app.dart';
import 'package:muuva/core/rutas/rutas.dart';
import 'package:muuva/data/ejemplo/cargar_ejemplo.dart';
import 'package:muuva/data/ejemplo/finca_ejemplo.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/proveedores.dart';
import 'package:muuva/features/importar/importar_pantalla.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;

  Future<void> abrir(
    WidgetTester tester, {
    required String nombre,
    required Uint8List bytes,
  }) async {
    tester.view
      ..physicalSize = const Size(390, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = BaseLocal(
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
        elegirArchivoProvider.overrideWithValue(
          (_) async => (nombre: nombre, bytes: bytes),
        ),
      ],
    );
    addTearDown(contenedor.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: contenedor, child: const MuuvaApp()),
    );
    await esperar(tester);
    contenedor.read(routerProvider).go(Rutas.importar);
    await esperar(tester);
  }

  testWidgets('planilla desordenada: columnas, vista previa y carga', (
    tester,
  ) async {
    await abrir(
      tester,
      nombre: 'planilla_desordenada.csv',
      bytes: File('test/fixtures/planilla_desordenada.csv').readAsBytesSync(),
    );
    final antes = (await tester.runAsync(() => db.select(db.animales).get()))!
        .length;
    await tester.tap(find.text('Una planilla de Excel'));
    await esperar(tester);

    expect(find.text('¿Qué es cada columna?'), findsOneWidget);
    expect(find.text('Nro'), findsOneWidget);
    expect(find.text('Identificación de fierro'), findsOneWidget);
    expect(find.text('Mamá'), findsOneWidget);

    await tester.tap(find.text('Ver vista previa'));
    await esperar(tester);
    expect(find.text('Dueños y siglas'), findsOneWidget);
    expect(find.text(TextosImportar.fechaAmbigua), findsOneWidget);

    await tocar(tester, find.text('Cargar 5 animales'));
    await esperar(tester);
    expect(find.text('Se cargaron 5 animales y 5 eventos.'), findsOneWidget);
    final despues = (await tester.runAsync(() => db.select(db.animales).get()))!
        .length;
    expect(despues - antes, 5);
  });

  testWidgets('planilla con errores: se corrige en la vista previa', (
    tester,
  ) async {
    await abrir(
      tester,
      nombre: 'planilla_con_errores.csv',
      bytes: File('test/fixtures/planilla_con_errores.csv').readAsBytesSync(),
    );
    await tester.tap(find.text('Una planilla de Excel'));
    await esperar(tester);
    await tester.tap(find.text('Ver vista previa'));
    await esperar(tester);
    expect(find.text('No entra'), findsNWidgets(4));
    expect(find.text('Cargar 2 animales'), findsOneWidget);

    // La fila 3 no tiene identificación: se escribe en la celda.
    final fila3 = find.ancestor(
      of: find.text('Fila 3'),
      matching: find.byType(Column),
    );
    await tester.tap(
      find
          .descendant(
            of: fila3.first,
            matching: find.text('Identificación de fierro'),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '405');
    await tester.tap(find.text('Listo'));
    await esperar(tester);
    expect(find.text('Cargar 3 animales'), findsOneWidget);

    await tocar(tester, find.text('Cargar 3 animales'));
    await esperar(tester);
    expect(find.text('3 quedaron afuera.'), findsOneWidget);
    expect(find.text('Bajar los que quedaron afuera'), findsOneWidget);
  });

  testWidgets('copia de Toborochi: vista previa, carga e informe', (
    tester,
  ) async {
    final zip = Archive()
      ..addFile(
        ArchiveFile.string(
          'datos.json',
          jsonEncode({
            'app': 'Toborochi',
            'finca': 'Inventada',
            'filas': [
              for (final (i, n, repro) in [
                ('v1', '501', 'Preñada'),
                ('v2', '0', 'Vacía'),
              ])
                {
                  'c': 'animales',
                  'i': i,
                  'd': {
                    'cat': 'VACA',
                    'sexo': 'H',
                    'dueno': 'ROSA',
                    'arete': n,
                    'marca': 'SI',
                    'estado': 'activo',
                    'edadRef': '2026-10-01',
                    'repro': repro,
                  },
                },
              {
                'c': 'eventos',
                'i': 'e1',
                'd': {
                  'animal': 'v1',
                  't': 'diagnostico',
                  'f': '2026-10-06',
                  'res': 'Preñada',
                },
              },
              {
                'c': 'proveedores',
                'i': 'p1',
                'd': {'empresa': 'Uno'},
              },
            ],
          }),
        ),
      );
    await abrir(
      tester,
      nombre: 'copia.zip',
      bytes: Uint8List.fromList(ZipEncoder().encode(zip)!),
    );
    await tester.tap(find.text('Una copia de Toborochi'));
    await esperar(tester);

    expect(find.text('Rosa'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
    expect(find.textContaining('Identificación rara'), findsOneWidget);
    expect(find.text('Proveedores (1)'), findsOneWidget);

    // Se corrige la identificación "0".
    await tester.tap(find.text('Corregir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '502');
    await tester.tap(find.text('Listo'));
    await esperar(tester);
    expect(find.textContaining('Identificación rara'), findsNothing);

    await tocar(tester, find.text('Cargar 2 animales'));
    await esperar(tester);
    expect(find.text('Muuva y Toborochi'), findsOneWidget);
    expect(find.text('Preñadas'), findsOneWidget);
    final animales = await tester.runAsync(() => db.select(db.animales).get());
    expect(animales!.where((a) => a.numero == '502'), hasLength(1));
  });
}

Future<void> tocar(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
  await tester.pumpAndSettle();
  await tester.tap(f);
}

Future<void> esperar(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}
