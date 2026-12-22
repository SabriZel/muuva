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
    Size tamano = const Size(390, 2400),
    String ruta = Rutas.anotar,
    bool senal = true,
    String rol = 'dueno',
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
        haySenalProvider.overrideWithValue(AsyncValue.data(senal)),
        miRolProvider.overrideWithValue(AsyncValue.data(rol)),
      ],
    );
    addTearDown(contenedor.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: contenedor, child: const MuuvaApp()),
    );
    await esperar(tester);
    contenedor.read(routerProvider).go(ruta);
    await esperar(tester);
  }

  /// Toca [f] (contando el toque) después de mostrarlo.
  var toques = 0;
  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    toques++;
    await esperar(tester);
  }

  Future<List<FilaAnimalLista>> filas(WidgetTester tester) async {
    final lista = await tester.runAsync(
      () => contenedor.read(animalesProvider.future),
    );
    return armarFilas(
      lista!,
      marcas: contenedor.read(marcasProvider).value!,
      lotes: contenedor.read(lotesProvider).value!,
    );
  }

  testWidgets('un parto sin señal en 3 toques: el ternero aparece al instante '
      'en Mis animales, y Deshacer lo saca', (tester) async {
    await abrir(tester, senal: false);
    toques = 0;
    expect(find.text('¿Qué pasó?'), findsOneWidget);
    // Parió viene elegido.
    expect(find.text('Anotar parto'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '212');
    await tester.pump();
    await tocar(tester, find.text('Mora'));
    await tocar(tester, find.text('Macho'));
    expect(
      find.text('Se crea su ficha solita, unida a la madre.'),
      findsOneWidget,
    );
    await tocar(tester, find.text('Guardar'));
    expect(toques, lessThanOrEqualTo(5));

    // Sin señal: igual se guarda, en el celular.
    expect(
      find.text('Guardado en el celular. Se sube cuando haya señal.'),
      findsOneWidget,
    );
    var lista = await filas(tester);
    final mora = lista.firstWhere((f) => f.animal.nombre == 'Mora');
    final ternero = lista.where(
      (f) =>
          f.animal.madreId == mora.id && f.animal.fechaNacimiento == hoyEjemplo,
    );
    expect(ternero, hasLength(1));
    expect(ternero.single.animal.sexo, Sexo.macho);
    final cola = await tester.runAsync(() => db.select(db.colaPorSubir).get());
    expect(cola!.map((c) => c.tabla), containsAll(['animales', 'eventos']));

    // El formulario queda listo para otro parto, con Mora en los últimos
    // usados.
    expect(find.text('Últimos usados'), findsOneWidget);
    expect(find.text('Mora'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await esperar(tester);
    lista = await filas(tester);
    expect(
      lista.where(
        (f) =>
            f.animal.madreId == mora.id &&
            f.animal.fechaNacimiento == hoyEjemplo,
      ),
      isEmpty,
    );
  });

  testWidgets('desde la ficha: el animal ya elegido y vuelve a la ficha', (
    tester,
  ) async {
    final lista = await (() async {
      await abrir(tester);
      return filas(tester);
    })();
    final pinta = lista.firstWhere((f) => f.animal.nombre == 'Pinta');
    contenedor.read(routerProvider).go(Rutas.fichaDe(pinta.id));
    await esperar(tester);
    contenedor.read(routerProvider).go(Rutas.anotarA(pinta.id));
    await esperar(tester);

    expect(find.textContaining('Pinta'), findsWidgets);
    await tocar(tester, find.text('Pesaje'));
    expect(find.textContaining('Pinta'), findsWidgets);
    await tester.enterText(find.byType(TextField).last, '455');
    await tocar(tester, find.text('Guardar'));

    expect(find.text('Peso guardado'), findsOneWidget);
    expect(find.textContaining('455 kg'), findsWidgets);
  });

  testWidgets('computadora: vacuna a todo un lote, un evento por animal', (
    tester,
  ) async {
    await abrir(tester, tamano: const Size(1440, 1200));
    await tocar(tester, find.text('Vacuna'));
    await tocar(tester, find.text('Anotar a todo un lote'));
    final lotes = contenedor.read(lotesProvider).value!;
    final lote = lotes.first;
    await tocar(tester, find.text(lote.nombre).last);
    expect(find.textContaining('${lote.nombre} · '), findsOneWidget);

    await tocar(tester, find.text('Aftosa'));
    await tocar(tester, find.text('Guardar'));

    final lista = await filas(tester);
    final enLote = lista
        .where(
          (f) =>
              f.calculado.loteId == lote.id && f.calculado.enFinca.estado.esta,
        )
        .length;
    final vacunas = await tester.runAsync(
      () =>
          (db.select(db.eventos)..where((e) => e.tipo.equals('vacuna'))).get(),
    );
    final nuevas = vacunas!.where((e) => e.fecha == '2026-12-19').toList();
    expect(nuevas, hasLength(enLote));
    expect(nuevas.map((e) => e.grupoId).toSet(), hasLength(1));
    expect(find.text('Vacuna guardada ($enLote animales)'), findsOneWidget);
  });

  testWidgets('la venta pide precio solo al dueño', (tester) async {
    await abrir(tester);
    await tocar(tester, find.text('Venta'));
    expect(find.text('Precio (Bs, opcional)'), findsOneWidget);
  });

  testWidgets('el capataz no ve el precio de la venta', (tester) async {
    await abrir(tester, rol: 'capataz');
    await tocar(tester, find.text('Venta'));
    expect(find.text('Precio (Bs, opcional)'), findsNothing);
  });

  testWidgets('compra: abre Agregar animal y cada uno entra comprado', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, find.text('Compra'));
    expect(find.text('¿A quién le compraste?'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Feria de Montero');
    await tocar(tester, find.text('Cargar los animales comprados'));

    expect(find.text('Animales comprados'), findsOneWidget);
    expect(
      find.textContaining('Compra a Feria de Montero, el 19 dic'),
      findsOneWidget,
    );
    Finder campo(String etiqueta) => find.descendant(
      of: find
          .ancestor(
            of: find.textContaining(etiqueta),
            matching: find.byType(Column),
          )
          .first,
      matching: find.byType(TextField),
    );
    await tester.enterText(campo('Precio de este animal'), '4.500');
    await tester.enterText(campo('Identificación de fierro'), '901');
    await tocar(tester, find.text('Torete'));
    await tocar(tester, find.text('EZ'));
    await tocar(tester, find.text('Guardar animal'));

    final animales = await tester.runAsync(() => db.select(db.animales).get());
    final nuevo = animales!.firstWhere((a) => a.numero == '901');
    expect(nuevo.origen, 'comprado');
    final compra = await tester.runAsync(
      () => (db.select(
        db.eventos,
      )..where((e) => e.animalId.equals(nuevo.id))).getSingle(),
    );
    expect(compra!.tipo, 'compra');
    expect(compra.datos, contains('Feria de Montero'));
    final plata = await tester.runAsync(
      () => (db.select(
        db.eventosPlata,
      )..where((p) => p.eventoId.equals(compra.id))).getSingle(),
    );
    expect(plata!.montoCentavos, 450000);
  });

  testWidgets('sin elegir, avisa en rojo y no guarda', (tester) async {
    await abrir(tester);
    await tocar(tester, find.text('Guardar'));
    expect(find.text('Elige la vaca.'), findsOneWidget);
    expect(find.text('Elige si es macho o hembra.'), findsOneWidget);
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
