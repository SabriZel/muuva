import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muuva/app.dart';
import 'package:muuva/core/rutas/rutas.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/proveedores.dart';
import 'package:muuva/data/remoto/autenticacion.dart';
import 'package:muuva/data/repositorios/entrada_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/features/bienvenida/bienvenida_pantalla.dart';
import 'package:muuva/features/entrar/entrar_pantalla.dart';

const ana = UsuarioEntrado(
  id: '00000000-0000-4000-8000-0000000000a1',
  correo: 'ana@gmail.com',
);

/// Entrar sin servidor: el código bueno es 123456.
class AutenticacionDePrueba implements Autenticacion {
  final pedidos = <String>[];

  @override
  Future<void> mandarCodigo(String correo) async => pedidos.add(correo);

  @override
  Future<UsuarioEntrado> verificarCodigo(String correo, String codigo) async {
    if (codigo != '123456') {
      throw const ErrorDeEntrada(MotivoError.codigoMalo);
    }
    return ana;
  }

  @override
  Future<void> entrarConGoogle() async {}

  @override
  Stream<UsuarioEntrado?> cambios() => const Stream.empty();

  @override
  Future<void> salir() async {}
}

BaseLocal baseDePrueba() => BaseLocal(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late AutenticacionDePrueba auth;

  setUp(() {
    db = baseDePrueba();
    auth = AutenticacionDePrueba();
  });

  tearDown(() => db.close());

  Future<ProviderContainer> abrir(WidgetTester tester) async {
    final contenedor = ProviderContainer(
      overrides: [
        baseLocalProvider.overrideWithValue(db),
        autenticacionProvider.overrideWithValue(auth),
        servidorFincasProvider.overrideWithValue(null),
      ],
    );
    addTearDown(contenedor.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: contenedor, child: const MuuvaApp()),
    );
    await tester.pumpAndSettle();
    return contenedor;
  }

  EntradaRepositorio entrada() => EntradaRepositorio(
    db,
    autenticacion: auth,
    fincas: FincasRepositorio(db),
  );

  group('a dónde va cada uno', () {
    test('afuera solo Entrar, sin finca solo Bienvenida, adentro el resto', () {
      expect(redirigir(null, Rutas.inicio), isNull);
      expect(redirigir(EstadoEntrada.afuera, Rutas.inicio), Rutas.entrar);
      expect(redirigir(EstadoEntrada.afuera, Rutas.entrar), isNull);
      expect(redirigir(EstadoEntrada.sinFinca, Rutas.entrar), Rutas.bienvenida);
      expect(redirigir(EstadoEntrada.sinFinca, Rutas.bienvenida), isNull);
      expect(redirigir(EstadoEntrada.adentro, Rutas.entrar), Rutas.inicio);
      expect(redirigir(EstadoEntrada.adentro, Rutas.bienvenida), Rutas.inicio);
      expect(redirigir(EstadoEntrada.adentro, Rutas.arranque), Rutas.inicio);
      expect(redirigir(EstadoEntrada.adentro, Rutas.animales), isNull);
      expect(redirigir(EstadoEntrada.afuera, Rutas.catalogo), isNull);
    });
  });

  testWidgets('alguien nuevo entra con su código, crea su finca y llega a '
      'donde eligió; al abrir otra vez sigue adentro', (tester) async {
    await abrir(tester);
    expect(find.text(TextosEntrar.titulo), findsOneWidget);

    await tester.enterText(find.byType(TextField), ' Ana@Gmail.com ');
    await tester.tap(find.text(TextosEntrar.mandarCodigo));
    await tester.pumpAndSettle();
    expect(auth.pedidos, ['ana@gmail.com']);
    expect(find.text(TextosEntrar.tituloCodigo), findsOneWidget);
    expect(find.text(TextosEntrar.otroCodigoEn(30)), findsOneWidget);

    // Seis números: entra solo, sin tocar "Entrar".
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(find.text(TextosBienvenida.titulo), findsOneWidget);
    expect(find.text(TextosBienvenida.manga), findsOneWidget);
    expect(find.text('Pronto'), findsOneWidget);

    // Sin nombre no empieza.
    await tester.ensureVisible(find.text(TextosBienvenida.empezar));
    await tester.tap(find.text(TextosBienvenida.empezar));
    await tester.pumpAndSettle();
    expect(find.text(TextosBienvenida.faltaNombre), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'El Rodeo');
    await tester.ensureVisible(find.text('100 a 200'));
    await tester.tap(find.text('100 a 200'));
    // Dos toques seguidos: una sola finca.
    await tester.ensureVisible(find.text(TextosBienvenida.empezar));
    await tester.tap(find.text(TextosBienvenida.empezar));
    await tester.ensureVisible(find.text(TextosBienvenida.empezar));
    await tester.tap(find.text(TextosBienvenida.empezar));
    await tester.pumpAndSettle();

    // "Desde un Excel" viene elegida.
    expect(find.text('Cargar desde Excel'), findsOneWidget);
    final finca = await db.select(db.fincas).getSingle();
    expect(finca.nombre, 'El Rodeo');
    expect(finca.tamanoAprox, '100_200');

    // Cerrar y abrir: otra app sobre la misma base.
    await tester.pumpWidget(const SizedBox());
    await abrir(tester);
    expect(find.text('Inicio'), findsWidgets);
    // Finca nueva: Inicio invita a agregar el primer animal.
    expect(find.text('Agregar animal'), findsOneWidget);
    expect(find.text(TextosEntrar.titulo), findsNothing);
  });

  testWidgets('un código malo muestra el error y deja usar otro correo', (
    tester,
  ) async {
    await abrir(tester);
    await tester.enterText(find.byType(TextField), 'ana@gmail.com');
    await tester.tap(find.text(TextosEntrar.mandarCodigo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle();
    expect(
      find.text(TextosEntrar.error(MotivoError.codigoMalo)),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text(TextosEntrar.otroCorreo));
    await tester.tap(find.text(TextosEntrar.otroCorreo));
    await tester.pumpAndSettle();
    expect(find.text(TextosEntrar.mandarCodigo), findsOneWidget);
  });

  testWidgets('un correo incompleto no manda nada', (tester) async {
    await abrir(tester);
    await tester.enterText(find.byType(TextField), 'ana@gmail');
    await tester.tap(find.text(TextosEntrar.mandarCodigo));
    await tester.pumpAndSettle();
    expect(find.text(TextosEntrar.correoMalo), findsOneWidget);
    expect(auth.pedidos, isEmpty);
  });

  testWidgets('elegir "Uno por uno" lleva a Agregar animal', (tester) async {
    await entrada().alEntrar(ana);
    await abrir(tester);
    expect(find.text(TextosBienvenida.titulo), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'El Rodeo');
    await tester.ensureVisible(find.text(TextosBienvenida.mano));
    await tester.tap(find.text(TextosBienvenida.mano));
    await tester.ensureVisible(find.text(TextosBienvenida.empezar));
    await tester.tap(find.text(TextosBienvenida.empezar));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo animal'), findsOneWidget);
  });

  testWidgets('adentro, cada ruta abre su pantalla y la ficha recibe el id', (
    tester,
  ) async {
    await entrada().alEntrar(ana);
    await entrada().empezar(nombreFinca: 'El Rodeo');
    final contenedor = await abrir(tester);
    final GoRouter router = contenedor.read(routerProvider);
    expect(find.text('Inicio'), findsWidgets);

    const esperadas = {
      Rutas.animales: 'Mis animales',
      Rutas.agregar: 'Nuevo animal',
      Rutas.importar: 'Cargar desde Excel',
      Rutas.anotar: 'Anotar',
      Rutas.resumen: 'Resumen',
      Rutas.ajustes: 'Ajustes',
    };
    for (final MapEntry(key: ruta, value: titulo) in esperadas.entries) {
      router.go(ruta);
      await tester.pumpAndSettle();
      // El título puede estar también en el menú.
      expect(find.text(titulo), findsWidgets, reason: ruta);
    }

    // Las pantallas que faltan muestran el menú para ir a otra.
    router.go(Rutas.ajustes);
    await tester.pumpAndSettle();
    expect(find.text('Esta pantalla está en camino.'), findsOneWidget);
    await tester.tap(find.text('Animales'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Rutas.animales);

    // Adentro, Entrar lleva a Inicio.
    router.go(Rutas.entrar);
    await tester.pumpAndSettle();
    expect(find.text(TextosEntrar.titulo), findsNothing);

    router.go(Rutas.fichaDe('abc-123'));
    await tester.pumpAndSettle();
    // La ficha recibe el id: este no existe.
    expect(find.text('No encontramos este animal.'), findsOneWidget);

    router.go('/no-existe');
    await tester.pumpAndSettle();
    expect(find.text('No encontramos esta pantalla.'), findsOneWidget);
  });
}
