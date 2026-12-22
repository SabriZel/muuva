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
import 'package:muuva/domain/domain.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late ProviderContainer contenedor;

  Future<void> abrir(
    WidgetTester tester, {
    Size tamano = const Size(390, 2200),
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
    await tester.runAsync(() => cargarFincaEjemploSiVacia(db));
    contenedor = ProviderContainer(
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
    contenedor.read(routerProvider).go(Rutas.agregar);
    await esperar(tester);
  }

  Finder campo(String etiqueta) => find.descendant(
    of: find
        .ancestor(
          of: find.textContaining(etiqueta),
          matching: find.byType(Column),
        )
        .first,
    matching: find.byType(TextField),
  );

  testWidgets('un ternero con madre: mismo dueño y sale en la historia de '
      'la madre', (tester) async {
    await abrir(tester);
    expect(find.text('Nuevo animal'), findsOneWidget);

    await tester.tap(find.text('Ternero'));
    await tester.pump();
    await tester.tap(find.text('Hembra'));
    await tester.pump();
    // Elige un dueño distinto antes: la madre lo corrige.
    await tester.tap(find.text('CZ'));
    await tester.pump();

    await tester.enterText(campo('Su madre'), '157');
    await tester.pump();
    await tester.tap(find.text('Pinta'));
    await tester.pump();
    expect(find.text('Igual que su madre · Ernesto'), findsOneWidget);

    await tester.tap(find.text('+ Raza, edad, peso y lote'));
    await tester.pump();
    await tester.enterText(campo('Fecha de nacimiento'), '15/12/2026');
    await tester.enterText(campo('Peso (kg)'), '30');
    await tester.tap(find.text('Guardar animal'));
    await esperar(tester);

    // Queda en la ficha de la cría, sin número.
    expect(find.text('Ternera de la 157'), findsWidgets);

    final animales = await tester.runAsync(() => db.select(db.animales).get());
    final pinta = animales!.firstWhere((a) => a.nombre == 'Pinta');
    final cria = animales.firstWhere(
      (a) =>
          a.madreId == pinta.id &&
          (a.fechaNacimiento ?? '').startsWith('2026-12-15'),
    );
    expect(cria.marcaId, pinta.marcaId);
    expect(cria.numero, isNull);

    contenedor.read(routerProvider).go(Rutas.fichaDe(pinta.id));
    await esperar(tester);
    expect(find.textContaining('Ternera de la 157'), findsWidgets);
    expect(find.text('Parió'), findsOneWidget);
  });

  testWidgets('la marca repetida avisa al escribir y no deja guardar', (
    tester,
  ) async {
    await abrir(tester);
    await tester.tap(find.text('Vaca'));
    await tester.pump();
    await tester.tap(find.text('EZ'));
    await tester.pump();
    await tester.enterText(campo('Identificación de fierro'), '157');
    await tester.pump();
    expect(
      find.text('Ya hay un animal con la identificación EZ 157. ¿Es el mismo?'),
      findsOneWidget,
    );
    expect(find.text('Ver su ficha'), findsOneWidget);

    final antes = await tester.runAsync(() => db.select(db.animales).get());
    await tester.tap(find.text('Guardar animal'));
    await esperar(tester);
    final despues = await tester.runAsync(() => db.select(db.animales).get());
    expect(despues!.length, antes!.length);
    expect(find.text('Nuevo animal'), findsOneWidget);
  });

  testWidgets('el número es obligatorio salvo en un ternero', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Toro'));
    await tester.pump();
    await tester.tap(find.text('LZ'));
    await tester.pump();
    await tester.tap(find.text('Guardar animal'));
    await esperar(tester);
    expect(find.text(MensajesNuevo.faltaNumero), findsOneWidget);
    await tester.tap(find.text('Ternero'));
    // El error se va con una animación corta.
    await tester.pumpAndSettle();
    expect(find.text(MensajesNuevo.faltaNumero), findsNothing);
    expect(
      find.text('Si todavía no tiene número, déjalo vacío.'),
      findsOneWidget,
    );
  });

  testWidgets('"Guardar y agregar otro" deja la marca y el tipo', (
    tester,
  ) async {
    await abrir(tester, tamano: const Size(1440, 1400));
    expect(find.text('Agregar animales'), findsOneWidget);
    expect(find.text('¿Tienes muchos animales?'), findsOneWidget);

    await tester.tap(find.text('Vaquilla'));
    await tester.pump();
    await tester.tap(find.text('LZ'));
    await tester.pump();
    await tester.enterText(campo('Identificación de fierro'), '901');
    await tester.enterText(campo('Arete'), '7777');
    await tester.enterText(campo('Nombre'), 'Lucera');
    await tester.tap(find.text('Guardar y agregar otro'));
    await esperar(tester);

    expect(find.text('Se guardó LZ 901.'), findsOneWidget);
    expect(find.text('Agregar animales'), findsOneWidget);
    final marca = tester.widget<TextField>(campo('Identificación de fierro'));
    expect(marca.controller!.text, isEmpty);

    // Sigue elegida la vaquilla de LZ: basta el número.
    await tester.enterText(campo('Identificación de fierro'), '902');
    await tester.tap(find.text('Guardar'));
    await esperar(tester);
    final animales = await tester.runAsync(() => db.select(db.animales).get());
    final nuevos = animales!.where(
      (a) => a.numero == '901' || a.numero == '902',
    );
    expect(nuevos.map((a) => a.categoriaAlRegistrar).toSet(), {'vaquilla'});
    expect(nuevos.map((a) => a.marcaId).toSet().length, 1);
    expect(nuevos.firstWhere((a) => a.numero == '901').nombre, 'Lucera');
    expect(nuevos.firstWhere((a) => a.numero == '902').nombre, isNull);
    expect(find.text('Identificación 902'), findsWidgets);
  });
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
