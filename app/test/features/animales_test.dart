import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muuva/app.dart';
import 'package:muuva/core/rutas/rutas.dart';
import 'package:muuva/core/widgets/widgets.dart';
import 'package:muuva/data/ejemplo/cargar_ejemplo.dart';
import 'package:muuva/data/ejemplo/finca_ejemplo.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/proveedores.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;

  /// Abre la app con la finca de ejemplo en [ruta].
  Future<ProviderContainer> abrir(
    WidgetTester tester,
    String Function(String pinta) ruta, {
    Size tamano = const Size(390, 1800),
  }) async {
    tester.view
      ..physicalSize = tamano
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = BaseLocal(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    final pinta = await tester.runAsync(() async {
      await cargarFincaEjemploSiVacia(db);
      return (await db.select(db.animales).get())
          .firstWhere((a) => a.nombre == 'Pinta')
          .id;
    });
    final contenedor = ProviderContainer(
      overrides: [
        baseLocalProvider.overrideWithValue(db),
        servidorFincasProvider.overrideWithValue(null),
        hoyProvider.overrideWithValue(hoyEjemplo),
      ],
    );
    addTearDown(contenedor.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: contenedor, child: const MuuvaApp()),
    );
    await esperar(tester);
    contenedor.read(routerProvider).go(ruta(pinta!));
    await esperar(tester);
    return contenedor;
  }

  testWidgets('Mis animales: 225 en total y buscar "157" muestra a Pinta', (
    tester,
  ) async {
    await abrir(tester, (_) => Rutas.animales);
    expect(find.text('225 en total'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '157');
    await tester.pump();
    expect(find.text('Pinta'), findsOneWidget);
    expect(find.byType(FilaAnimal), findsOneWidget);
  });

  testWidgets('mantener apretado elige varios y los mueve de lote', (
    tester,
  ) async {
    await abrir(tester, (_) => Rutas.animales);
    final filas = find.byType(FilaAnimal);
    await tester.longPress(filas.at(0));
    await tester.pump();
    await tester.tap(filas.at(1));
    await tester.pump();
    expect(find.text('2 elegidos'), findsOneWidget);

    await tester.tap(find.text('Mover a otro lote'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toros').last);
    await esperar(tester);
    expect(find.text('2 animales pasaron al Toros.'), findsOneWidget);
    expect(find.text('2 elegidos'), findsNothing);

    final movimientos = await tester.runAsync(
      () => db.select(db.eventos).get(),
    );
    final nuevos = movimientos!.where((e) => e.tipo == 'movimiento').toList();
    final grupos = nuevos.map((e) => e.grupoId).whereType<String>().toSet();
    expect(
      grupos.any((g) => nuevos.where((e) => e.grupoId == g).length == 2),
      isTrue,
    );
  });

  testWidgets('la ficha de Pinta: estado, historia y Cambiar de lote', (
    tester,
  ) async {
    await abrir(tester, Rutas.fichaDe);
    expect(find.text('Pinta'), findsOneWidget);
    expect(find.text('Por parir · pare aprox. 12 ene'), findsOneWidget);
    expect(find.text('Su historia'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Cambiar de lote'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Cambiar de lote'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lote 3').last);
    await esperar(tester);
    expect(find.text('1 animal pasó al Lote 3.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Pasó al Lote 3'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pasó al Lote 3'), findsOneWidget);
  });

  testWidgets('Editar datos guarda el nombre nuevo', (tester) async {
    await abrir(tester, Rutas.fichaDe);
    await tester.scrollUntilVisible(
      find.text('Editar datos'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Editar datos'));
    await tester.pumpAndSettle();
    await tester.enterText(campoDe('Nombre'), 'Pintita');
    await tester.tap(find.text('Guardar'));
    await esperar(tester);
    expect(find.text('Se guardaron los cambios.'), findsOneWidget);
    final cambios = await tester.runAsync(() => db.select(db.cambios).get());
    // La finca de ejemplo ya trae un cambio; este es el nuevo.
    expect(
      cambios!.where((c) => c.campo == 'nombre' && c.despues == '"Pintita"'),
      hasLength(1),
    );
  });

  testWidgets('Editar datos: ponerle número a una cría, sin repetir', (
    tester,
  ) async {
    final contenedor = await abrir(tester, Rutas.fichaDe);
    final filas = await tester.runAsync(() => db.select(db.animales).get());
    final pinta = filas!.firstWhere((a) => a.nombre == 'Pinta');
    final cria = filas
        .firstWhere(
          (a) =>
              a.numero == null &&
              a.marcaId == pinta.marcaId &&
              (a.categoriaAlRegistrar == 'ternero' ||
                  a.categoriaAlRegistrar == 'ternera'),
        )
        .id;
    contenedor.read(routerProvider).go(Rutas.fichaDe(cria));
    await esperar(tester);
    await tester.scrollUntilVisible(
      find.text('Editar datos'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Editar datos'));
    await tester.pumpAndSettle();
    expect(find.text('Ponle el número cuando lo marquen.'), findsOneWidget);

    await tester.enterText(campoDe('Número de la identificación'), '157');
    await tester.pump();
    expect(
      find.text('Ya hay un animal con la identificación EZ 157. ¿Es el mismo?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Guardar'));
    await esperar(tester);
    expect(find.text('Se guardaron los cambios.'), findsNothing);

    await tester.enterText(campoDe('Número de la identificación'), '9 99');
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await esperar(tester);
    expect(find.text('Se guardaron los cambios.'), findsOneWidget);
    final despues = await tester.runAsync(
      () =>
          (db.select(db.animales)..where((a) => a.id.equals(cria))).getSingle(),
    );
    expect(despues!.numero, '999');
  });

  testWidgets('computadora: tabla con panel y Ver ficha completa', (
    tester,
  ) async {
    await abrir(tester, (_) => Rutas.animales, tamano: const Size(1440, 900));
    expect(find.text('Descargar Excel'), findsOneWidget);
    expect(find.text('Ver ficha completa'), findsOneWidget);
    await tester.tap(find.text('Preñadas'));
    await tester.pump();
    expect(find.text('Vacía'), findsNothing);
  });
}

/// El campo de texto con la etiqueta [etiqueta].
Finder campoDe(String etiqueta) => find.descendant(
  of: find
      .ancestor(of: find.text(etiqueta), matching: find.byType(Column))
      .first,
  matching: find.byType(TextField),
);

/// Deja correr la base (fuera del reloj falso) y redibuja.
Future<void> esperar(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}
