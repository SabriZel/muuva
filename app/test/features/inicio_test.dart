import 'dart:async';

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
import 'package:muuva/data/repositorios/eventos_repositorio.dart';
import 'package:muuva/domain/domain.dart';
import 'package:muuva/features/anotar/anotar_pantalla.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late ProviderContainer contenedor;

  Future<void> abrir(
    WidgetTester tester, {
    Size tamano = const Size(390, 2000),
    String ruta = Rutas.inicio,
    List<Aviso>? avisos,
    Future<void> Function(BaseLocal db)? antes,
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
    await tester.runAsync(() async {
      await cargarFincaEjemploSiVacia(db);
      await antes?.call(db);
    });
    contenedor = ProviderContainer(
      overrides: [
        baseLocalProvider.overrideWithValue(db),
        servidorFincasProvider.overrideWithValue(null),
        hoyProvider.overrideWithValue(hoyEjemplo),
        ahoraProvider.overrideWithValue(DateTime(2026, 12, 19, 8)),
        haySenalProvider.overrideWithValue(const AsyncValue.data(true)),
        miRolProvider.overrideWithValue(const AsyncValue.data('dueno')),
        if (avisos != null)
          avisosProvider.overrideWithValue(AsyncValue.data(avisos)),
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

  /// El botón (Anotar o Ver) de la tarjeta cuyo título es [titulo].
  Finder botonDe(String titulo, String boton) => find.descendant(
    of: find.ancestor(
      of: find.text(titulo),
      matching: find.byType(TarjetaAviso),
    ),
    matching: find.text(boton),
  );

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await esperar(tester);
  }

  Future<List<AnimalCalculado>> rebano(WidgetTester tester) async =>
      (await tester.runAsync(() => contenedor.read(animalesProvider.future)))!;

  testWidgets('celular: saludo, contadores y los avisos de las reglas, cada '
      'uno con Anotar o Ver y sin "Marcar hecho"', (tester) async {
    await abrir(tester);

    expect(find.text('Buenos días'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);
    expect(find.text('58'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    final titulos = [
      for (final t in tester.widgetList<TarjetaAviso>(
        find.byType(TarjetaAviso),
      ))
        (t.titulo, t.detalle, t.accion),
    ];
    expect(titulos, [
      ('3 vacas por parir', 'Esta semana · la primera el 22 dic', 'Ver'),
      ('Vacuna de Aftosa', '25 animales · en 5 días', 'Anotar'),
      ('6 vacas vacías', 'Revisar o vender', 'Ver'),
      ('4 terneros para destetar', 'Cumplieron 8 meses', 'Anotar'),
      (
        '1 torete para decidir',
        '¿Toro o novillo? · cumplieron 24 meses',
        'Ver',
      ),
      ('1 animal no aparece', 'Si aparece, anótalo en su ficha', 'Ver'),
    ]);

    // Coinciden con las reglas calculadas directo del dominio.
    final r = await rebano(tester);
    final reglas = contenedor.read(reglasProvider);
    final esperados = avisosDeHoy(r, hoyEjemplo, reglas);
    expect(titulos.map((t) => t.$1), [
      for (final a in esperados) textoDeAviso(a, hoyEjemplo, reglas).titulo,
    ]);

    expect(find.textContaining('Marcar hecho'), findsNothing);
    expect(find.text('Anotar algo'), findsOneWidget);
  });

  testWidgets('Anotar de la vacuna abre Anotar vacuna con el producto y los '
      'animales ya elegidos', (tester) async {
    await abrir(tester);
    await tocar(tester, botonDe('Vacuna de Aftosa', 'Anotar'));

    final anotar = tester.widget<AnotarPantalla>(find.byType(AnotarPantalla));
    expect(anotar.que, QueAnotar.vacuna);
    expect(anotar.animalIds, hasLength(25));
    expect(anotar.producto, 'Aftosa');
    expect(find.text('Vacuna'), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (w) => w is TextField && w.controller?.text == 'Aftosa',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Anotar del destete abre Anotar destete con esos terneros', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, botonDe('4 terneros para destetar', 'Anotar'));
    final anotar = tester.widget<AnotarPantalla>(find.byType(AnotarPantalla));
    expect(anotar.que, QueAnotar.destete);
    expect(anotar.animalIds, hasLength(4));
  });

  testWidgets('Ver de las vacías abre Mis animales con el filtro Vacías', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, botonDe('6 vacas vacías', 'Ver'));
    expect(find.text('Mis animales'), findsWidgets);
    expect(find.text('6 animales'), findsOneWidget);
  });

  testWidgets('Ver de "no aparece" abre su lista; "Apareció" en la ficha lo '
      'devuelve y el aviso se va solo', (tester) async {
    await abrir(tester);
    await tocar(tester, botonDe('1 animal no aparece', 'Ver'));
    expect(find.text('Del aviso: 1 animal no aparece'), findsOneWidget);

    final perdido = (await rebano(tester))
        .firstWhere((a) => a.enFinca.estado == EstadoEnFinca.noAparece);
    unawaited(contenedor.read(routerProvider).push(Rutas.fichaDe(perdido.id)));
    await esperar(tester);
    await tocar(tester, find.text('Apareció'));
    expect(find.text('Volvió a la finca.'), findsOneWidget);

    contenedor.read(routerProvider).go(Rutas.inicio);
    await esperar(tester);
    expect(find.text('1 animal no aparece'), findsNothing);
  });

  testWidgets('los avisos nuevos: en retiro y servidas sin tacto', (
    tester,
  ) async {
    // Se anota antes de abrir la app: la misma finca de ejemplo, calculada.
    final ejemplo = generarFincaEjemplo();
    final r = calcularRebano(
      ejemplo.animales,
      ejemplo.eventos,
      hoy: hoyEjemplo,
      reglas: ReglasFinca.de(ejemplo.finca),
    );
    final mora = r.firstWhere((a) => a.animal.nombre == 'Mora');
    // Una vacía con el tacto hace más de 50 días: se la sirvió hace 46.
    final vacia = r.firstWhere(
      (a) =>
          a.enFinca.estado.esta &&
          a.reproductivo.estado == EstadoReproductivo.vacia &&
          diasEntre(a.reproductivo.desde ?? hoyEjemplo, hoyEjemplo) > 50,
    );
    await abrir(
      tester,
      antes: (db) async {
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
      },
    );

    expect(find.text('1 animal en retiro'), findsOneWidget);
    expect(find.text('No vender hasta el 18 ene 2027'), findsOneWidget);
    expect(find.text('1 vaca servida sin tacto'), findsOneWidget);
    expect(find.text('5 vacas vacías'), findsOneWidget);
    expect(botonDe('1 animal en retiro', 'Ver'), findsOneWidget);

    await tocar(tester, botonDe('1 vaca servida sin tacto', 'Ver'));
    expect(find.text('Del aviso: 1 vaca servida sin tacto'), findsOneWidget);
  });

  testWidgets('sin avisos: "Todo al día. Buen trabajo."', (tester) async {
    await abrir(tester, avisos: const []);
    expect(find.text('Todo al día. Buen trabajo.'), findsOneWidget);
    expect(find.byType(TarjetaAviso), findsNothing);
  });

  testWidgets('computadora: Por parir pronto y Nacimientos por mes', (
    tester,
  ) async {
    await abrir(tester, tamano: const Size(1440, 1400));
    expect(find.text('Sábado 19 de diciembre'), findsOneWidget);
    expect(find.text('Por parir pronto'), findsOneWidget);
    expect(find.text('Mora'), findsOneWidget);
    expect(find.text('22 dic'), findsOneWidget);
    expect(find.text('3 días'), findsOneWidget);
    expect(find.text('Nacimientos por mes'), findsOneWidget);
    expect(find.text('2026 · 58 nacimientos'), findsOneWidget);

    await tocar(tester, find.text('Ver todas'));
    expect(find.text('Mis animales'), findsWidgets);
  });

  testWidgets('Resumen: animales por categoría y bajas del año', (
    tester,
  ) async {
    await abrir(tester, ruta: Rutas.resumen);
    final r = await rebano(tester);
    final enFinca = r.where((a) => a.enFinca.estado.esta).length;
    final bajas = bajasDelAnio(r, 2026);
    expect(find.text('En la finca: $enFinca animales'), findsOneWidget);
    expect(find.text('Vaquillas'), findsOneWidget);
    expect(find.text('Bajas de 2026'), findsOneWidget);
    expect(find.text('${bajas.vendidos}'), findsOneWidget);
    expect(find.text('Año 2026'), findsOneWidget);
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
