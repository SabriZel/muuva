import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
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
import 'package:muuva/data/sync/sincronizacion.dart';
import 'package:muuva/domain/domain.dart';
import 'package:muuva/features/guardado/guardado_pantalla.dart';

import '../data/servidor_falso.dart';

/// La sincronización quieta: muestra [inicial] y anota lo que se toca, sin
/// timers ni servidor de verdad.
class SincronizacionQuieta extends Sincronizacion {
  SincronizacionQuieta(this.inicial);

  final EstadoSincronizacion inicial;
  int subirAhoraTocado = 0;
  int seguirTocado = 0;

  @override
  EstadoSincronizacion build() => inicial;

  @override
  Future<void> subirAhora() async => subirAhoraTocado++;

  @override
  void seguirSinCarga() {
    seguirTocado++;
    state = const EstadoSincronizacion();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late ProviderContainer contenedor;
  late SincronizacionQuieta sync;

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
    Size tamano = const Size(390, 900),
    String ruta = Rutas.inicio,
    bool senal = true,
    bool servidor = true,
    int porSubir = 0,
    String? rechazo,
    EstadoSincronizacion estado = const EstadoSincronizacion(),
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
      for (var i = 0; i < porSubir; i++) {
        await db.encolar(
          tabla: 'eventos',
          filaId: 'e$i',
          operacion: 'insert',
          payload: {'id': 'e$i'},
          ahora: DateTime.utc(2026, 12, 19),
        );
      }
      if (rechazo != null) {
        await db
            .into(db.colaPorSubir)
            .insert(
              ColaPorSubirCompanion.insert(
                tabla: 'animales',
                filaId: 'a1',
                operacion: 'insert',
                payload: '{"numero":"157"}',
                creadoEn: DateTime.utc(2026, 12, 18, 15),
                ultimoError: Value(rechazo),
                intentos: const Value(1),
              ),
            );
      }
    });
    sync = SincronizacionQuieta(estado);
    contenedor = ProviderContainer(
      overrides: [
        baseLocalProvider.overrideWithValue(db),
        servidorFincasProvider.overrideWithValue(null),
        servidorSyncProvider.overrideWithValue(
          servidor ? ServidorFalso() : null,
        ),
        sincronizacionProvider.overrideWith(() => sync),
        hayWifiProvider.overrideWithValue(const AsyncValue.data(true)),
        hoyProvider.overrideWithValue(hoyEjemplo),
        ahoraProvider.overrideWithValue(DateTime(2026, 12, 19, 8)),
        haySenalProvider.overrideWithValue(AsyncValue.data(senal)),
        miRolProvider.overrideWithValue(const AsyncValue.data('dueno')),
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

  testWidgets('en celular, con todo guardado no hay franja arriba', (
    tester,
  ) async {
    await abrir(tester);
    expect(find.byType(EstadoGuardado), findsNothing);
  });

  testWidgets('en celular sin señal, la franja dice cuántas esperan y '
      'abre Lo guardado', (tester) async {
    await abrir(tester, senal: false, porSubir: 3);
    final franja = find.text('Sin señal: 3 guardados en el celular');
    expect(franja, findsOneWidget);
    // Va arriba de todo, antes del saludo.
    expect(tester.getRect(franja).top, lessThan(40));

    await tester.tap(franja);
    await esperar(tester);
    expect(find.byType(GuardadoPantalla), findsOneWidget);
    expect(find.text('3 cosas por subir'), findsOneWidget);
  });

  testWidgets('en computadora el estado va abajo de la barra lateral', (
    tester,
  ) async {
    await abrir(tester, tamano: const Size(1366, 900), porSubir: 2);
    final estado = find.descendant(
      of: find.byType(BarraLateral),
      matching: find.text('Subiendo 2…'),
    );
    expect(estado, findsOneWidget);
  });

  testWidgets('Lo guardado muestra lo que no se pudo subir y deja '
      'reintentar', (tester) async {
    await abrir(
      tester,
      ruta: Rutas.guardado,
      rechazo: 'Ya había un animal con esa identificación en la finca.',
    );
    expect(find.text('1 no se pudo subir'), findsOneWidget);
    expect(find.text('Cosas que no se pudieron subir'), findsOneWidget);
    expect(find.text('El animal 157 · 18 dic'), findsOneWidget);
    expect(
      find.text('Ya había un animal con esa identificación en la finca.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Subir ahora'));
    await tester.pump();
    expect(sync.subirAhoraTocado, 1);
  });

  testWidgets('"Subir fotos solo con wifi" queda guardado', (tester) async {
    await abrir(tester, ruta: Rutas.guardado);
    expect((await tester.runAsync(db.leerYo))!.soloWifiFotos, isFalse);
    await tester.tap(find.byType(Switch));
    await esperar(tester);
    expect((await tester.runAsync(db.leerYo))!.soloWifiFotos, isTrue);
  });

  testWidgets('sin servidor, Lo guardado lo explica y no ofrece subir', (
    tester,
  ) async {
    await abrir(tester, ruta: Rutas.guardado, servidor: false);
    expect(find.text('Guardado en este celular'), findsOneWidget);
    expect(find.textContaining('no está conectada a un servidor'), findsOne);
    expect(find.text('Subir ahora'), findsNothing);
  });

  testWidgets('la primera carga tapa todo y cuenta los animales', (
    tester,
  ) async {
    await abrir(
      tester,
      estado: const EstadoSincronizacion(
        trabajando: true,
        primeraCarga: TrayendoAnimales((
          animales: 120,
          total: 225,
          historia: false,
        )),
      ),
    );
    expect(find.text('Trayendo tus animales…'), findsOneWidget);
    expect(find.text('120 de 225'), findsOneWidget);
  });

  testWidgets('la primera carga sin señal deja seguir', (tester) async {
    await abrir(
      tester,
      estado: const EstadoSincronizacion(primeraCarga: CargaSinSenal()),
    );
    expect(
      find.text('Para traer tus animales la primera vez necesitas internet.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Probar de nuevo'));
    await tester.pump();
    expect(sync.subirAhoraTocado, 1);

    await tester.tap(find.text('Seguir sin ellos por ahora'));
    await esperar(tester);
    expect(sync.seguirTocado, 1);
    expect(find.text('Probar de nuevo'), findsNothing);
  });

  testWidgets('identificación repetida: "Es el mismo" o "Es otro"', (
    tester,
  ) async {
    await abrir(tester, ruta: Rutas.guardado, rechazo: mensajeAnimalRepetido);
    expect(find.text('Es el mismo'), findsOneWidget);
    expect(find.text('Es otro'), findsOneWidget);

    // "Es otro" pide la identificación nueva; vacía no sirve.
    await tester.ensureVisible(find.text('Es otro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Es otro'));
    await esperar(tester);
    expect(find.textContaining('Ponle otra identificación'), findsOneWidget);
    await tester.tap(find.text('Cambiar'));
    await esperar(tester);
    expect(find.text('Escribe el número nuevo.'), findsOneWidget);
    expect(sync.subirAhoraTocado, 0);

    // Volver lleva a Ajustes.
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BotonVolver));
    await esperar(tester);
    expect(contenedor.read(routerProvider).state.uri.path, Rutas.ajustes);
  });

  testWidgets('otros rechazos no muestran esos botones', (tester) async {
    await abrir(
      tester,
      ruta: Rutas.guardado,
      rechazo: 'El servidor no aceptó el animal.',
    );
    expect(find.text('Es el mismo'), findsNothing);
  });
}
