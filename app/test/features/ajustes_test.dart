import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muuva/app.dart';
import 'package:muuva/core/marca/letra_grande.dart';
import 'package:muuva/core/rutas/rutas.dart';
import 'package:muuva/data/ajustes_proveedores.dart';
import 'package:muuva/data/ejemplo/cargar_ejemplo.dart';
import 'package:muuva/data/ejemplo/finca_ejemplo.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/proveedores.dart';
import 'package:muuva/data/sync/sincronizacion.dart';
import 'package:muuva/domain/domain.dart';

import '../data/servidor_falso.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late ProviderContainer contenedor;
  late ServidorFalso servidor;

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
  }

  Future<void> abrir(
    WidgetTester tester, {
    String ruta = Rutas.ajustes,
    String rol = 'dueno',
    Size tamano = const Size(390, 1400),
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
    servidor = ServidorFalso();
    contenedor = ProviderContainer(
      overrides: [
        baseLocalProvider.overrideWithValue(db),
        servidorFincasProvider.overrideWithValue(null),
        servidorSyncProvider.overrideWithValue(null),
        servidorEquipoProvider.overrideWithValue(servidor),
        hoyProvider.overrideWithValue(hoyEjemplo),
        ahoraProvider.overrideWithValue(DateTime(2026, 12, 19, 8)),
        haySenalProvider.overrideWithValue(const AsyncValue.data(true)),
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

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await esperar(tester);
  }

  Future<List<Lote>> lotes(WidgetTester tester) async =>
      (await tester.runAsync(() => contenedor.read(lotesProvider.future)))!;

  testWidgets('el engranaje de Inicio abre Ajustes con sus grupos', (
    tester,
  ) async {
    await abrir(tester, ruta: Rutas.inicio);
    await tocar(tester, find.byTooltip('Ajustes'));
    expect(contenedor.read(routerProvider).state.uri.path, Rutas.ajustes);
    for (final t in [
      'MI FINCA',
      'Marcas y dueños',
      'Lotes y potreros',
      'Categorías y edades',
      'Equipo y permisos',
      'Letra grande',
      'Lo guardado',
      'Cerrar sesión',
    ]) {
      expect(find.text(t), findsWidgets, reason: t);
    }

    // "Lo guardado" vive dentro de Ajustes y vuelve a Ajustes.
    await tocar(tester, find.text('Lo guardado'));
    expect(contenedor.read(routerProvider).state.uri.path, Rutas.guardado);
  });

  testWidgets('Letra grande queda guardada en el celular', (tester) async {
    await abrir(tester);
    await tocar(tester, find.byType(Switch));
    expect(contenedor.read(letraGrandeProvider), isTrue);
    final yo = await tester.runAsync(db.leerYo);
    expect(yo!.letraGrande, isTrue);
  });

  testWidgets('lotes: crear, cambiar nombre, archivar y mover a todos', (
    tester,
  ) async {
    await abrir(tester, ruta: Rutas.ajustesLotes);
    expect(find.text('Lote 1'), findsOneWidget);

    // Crear "Engorde", para recría.
    await tocar(tester, find.text('Lote'));
    await tester.enterText(find.byType(TextField), 'Engorde');
    await tocar(tester, find.text('Recría'));
    await tocar(tester, find.text('Guardar'));
    expect(find.text('Engorde'), findsOneWidget);
    expect(find.text('Recría · 0 animales'), findsOneWidget);

    // El mismo nombre no se repite.
    await tocar(tester, find.text('Lote'));
    await tester.enterText(find.byType(TextField), 'lote 1');
    await tocar(tester, find.text('Guardar'));
    expect(find.textContaining('Ya hay'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await esperar(tester);

    // Mover a todos los del Lote 3 a Engorde.
    final antes = await lotes(tester);
    final lote3 = antes.firstWhere((l) => l.nombre == 'Lote 3');
    final engorde = antes.firstWhere((l) => l.nombre == 'Engorde');
    final enLote3 = contenedor.read(animalesPorLoteProvider)[lote3.id] ?? 0;
    expect(enLote3, greaterThan(0));
    await tocar(tester, find.text('Lote 3'));
    await tocar(tester, find.text('Mover a todos'));
    await tocar(
      tester,
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Engorde'),
      ),
    );
    await tocar(tester, find.text('Mover a todos a Engorde'));
    await esperar(tester);
    final cuenta = contenedor.read(animalesPorLoteProvider);
    expect(cuenta[lote3.id] ?? 0, 0);
    expect(cuenta[engorde.id], enLote3);

    // Lote 3 quedó vacío: se cambia el nombre y se archiva.
    await tocar(tester, find.text('Lote 3'));
    await tocar(tester, find.text('Cambiar nombre'));
    await tester.enterText(find.byType(TextField), 'Potrero del río');
    await tocar(tester, find.text('Guardar'));
    expect(find.text('Potrero del río'), findsOneWidget);
    await tocar(tester, find.text('Potrero del río'));
    await tocar(tester, find.text('Archivar'));
    expect(find.text('Potrero del río'), findsNothing);
    expect(
      (await lotes(tester)).map((l) => l.nombre),
      isNot(contains('Potrero del río')),
    );

    // Un lote con animales no se archiva.
    await tocar(tester, find.text('Lote 1'));
    await tocar(tester, find.text('Archivar'));
    expect(find.textContaining('Muévelos a otro lote'), findsOneWidget);
  });

  testWidgets('marcas: un dueño nuevo sin fierro y la sigla repetida', (
    tester,
  ) async {
    await abrir(tester, ruta: Rutas.ajustesMarcas);
    expect(find.text('EZ · Ernesto'), findsOneWidget);

    await tocar(tester, find.text('Agregar dueño'));
    final campos = find.byType(TextField);
    await tester.enterText(campos.at(0), 'ez');
    await tester.enterText(campos.at(1), 'Mario');
    await tocar(tester, find.text('Guardar'));
    expect(find.text('Ya hay una marca EZ en esta finca.'), findsOneWidget);

    await tester.enterText(campos.at(0), 'mz');
    await tocar(
      tester,
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Switch),
      ),
    );
    await tocar(tester, find.text('Guardar'));
    final marcas = (await tester.runAsync(
      () => contenedor.read(marcasProvider.future),
    ))!;
    final mz = marcas.firstWhere((m) => m.sigla == 'MZ');
    expect(mz.duenoNombre, 'Mario');
    expect(mz.conFierro, isFalse);
    expect(find.text('MZ · Mario'), findsOneWidget);
    expect(find.text('Sin fierro: la sigla solo se muestra'), findsOneWidget);
  });

  testWidgets('categorías: Vaquilla pasa a Vaquillona y cambia el destete', (
    tester,
  ) async {
    await abrir(tester, ruta: Rutas.ajustesCategorias);
    final i = Categoria.values.indexOf(Categoria.vaquilla);
    await tester.enterText(find.byType(TextField).at(i), 'Vaquillona');
    await tocar(tester, find.byTooltip('Un mes más').first);
    final antes = contenedor.read(fincaActivaProvider).value!.edadDesteteMeses;
    await tocar(tester, find.text('Guardar'));
    final finca = contenedor.read(fincaActivaProvider).value!;
    expect(finca.nombresCategorias, {Categoria.vaquilla: 'Vaquillona'});
    expect(finca.edadDesteteMeses, antes + 1);
    expect(
      contenedor.read(nombresCategoriasProvider).plural(Categoria.vaquilla),
      'Vaquillonas',
    );

    // En el Resumen ya se ve con el nombre de la finca.
    contenedor.read(routerProvider).go(Rutas.resumen);
    await esperar(tester);
    expect(find.text('Vaquillonas'), findsOneWidget);
  });

  testWidgets('equipo: el dueño invita a un capataz y lo puede retirar', (
    tester,
  ) async {
    await abrir(
      tester,
      ruta: Rutas.ajustesEquipo,
      tamano: const Size(390, 2400),
    );
    expect(find.text('Ernesto (tú)'), findsOneWidget);
    expect(find.text('Mario'), findsOneWidget);
    // A uno mismo no se le quita el acceso; a los demás, sí.
    await tocar(tester, find.text('Ernesto (tú)'));
    expect(find.text('Todo, también la plata y el equipo.'), findsOneWidget);
    expect(find.text('Quitar acceso'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await esperar(tester);

    await tocar(tester, find.text('Invitar a alguien'));
    await tester.enterText(find.byType(TextField), 'mario@muuva.test');
    await tocar(tester, find.text('Invitar').last);
    expect(find.textContaining('ya está en el equipo'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Nuevo@Finca.test');
    await tocar(tester, find.text('Invitar').last);
    expect(servidor.de('invitaciones'), hasLength(1));
    expect(find.text('nuevo@finca.test'), findsOneWidget);
    expect(find.text('INVITACIONES SIN ACEPTAR'), findsOneWidget);

    await tocar(tester, find.text('Retirar invitación'));
    expect(find.text('nuevo@finca.test'), findsNothing);

    // Quitarle el acceso a Mario (el capataz).
    final fincaId = contenedor.read(fincaActivaProvider).value!.id;
    servidor.agregar('usuarios_finca', {
      'id': '$fincaId:${mario.id}',
      'finca_id': fincaId,
      'usuario_id': mario.id,
      'rol': 'capataz',
      'activo': true,
      'creado_en': '2025-01-10T12:00:00Z',
    });
    await tocar(tester, find.text('Mario'));
    await tocar(tester, find.text('Quitar acceso'));
    await tocar(tester, find.text('Quitar acceso').last);
    expect(find.text('Mario'), findsNothing);
  });

  testWidgets('el peón ve los lotes y el equipo pero no los cambia', (
    tester,
  ) async {
    await abrir(tester, ruta: Rutas.ajustesLotes, rol: 'peon');
    expect(find.text('Lote 1'), findsOneWidget);
    expect(find.text('Lote'), findsNothing);
    await tocar(tester, find.text('Lote 1'));
    expect(find.text('Ver sus animales'), findsOneWidget);
    expect(find.text('Archivar'), findsNothing);

    contenedor.read(routerProvider).go(Rutas.ajustesEquipo);
    await esperar(tester);
    await tocar(tester, find.text('Mario'));
    expect(find.text('Quitar acceso'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await esperar(tester);
    expect(find.text('Invitar a alguien'), findsNothing);
    expect(find.text('El equipo lo maneja el dueño.'), findsOneWidget);
  });
}
