import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muuva/core/catalogo/catalogo.dart';
import 'package:muuva/core/marca/letra_grande.dart';
import 'package:muuva/core/marca/muuva_colores.dart';
import 'package:muuva/core/marca/tema.dart';
import 'package:muuva/core/widgets/widgets.dart';

/// Envuelve con el tema, Riverpod y "Letra grande" como en la app.
Widget _app(Widget hijo, {bool letraGrande = false, bool roboto = false}) {
  return ProviderScope(
    overrides: [
      letraGrandeProvider.overrideWith(() => _LetraFija(letraGrande)),
    ],
    child: MaterialApp(
      theme: temaMuuva(familia: roboto ? familiaRoboto : null),
      builder: (context, child) => EscalaDeLetra(child: child!),
      home: hijo,
    ),
  );
}

/// Carga la Roboto empaquetada para medir textos con la letra real (las
/// pruebas usan por defecto una letra de cuadrados).
Future<void> _cargarRoboto() async {
  final cargador = FontLoader(familiaRoboto);
  for (final peso in ['Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    cargador.addFont(rootBundle.load('assets/fuentes/Roboto-$peso.ttf'));
  }
  await cargador.load();
}

class _LetraFija extends LetraGrande {
  _LetraFija(this.valor);

  final bool valor;

  @override
  bool build() => valor;
}

Future<void> _tamano(WidgetTester tester, Size tamano) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('Catálogo sin cortes', () {
    for (final (nombre, tamano) in [
      ('celular 360 px', const Size(360, 9000)),
      ('computadora 1440 px', const Size(1440, 4000)),
    ]) {
      for (final grande in [false, true]) {
        testWidgets('$nombre${grande ? ' con Letra grande' : ''}', (
          tester,
        ) async {
          await _tamano(tester, tamano);
          await tester.pumpWidget(_app(const Catalogo(), letraGrande: grande));
          await tester.pumpAndSettle();
          // Un desborde (texto cortado) hace fallar la prueba solo.
          expect(tester.takeException(), isNull);
          expect(find.text('Catálogo'), findsOneWidget);
        });
      }
    }
  });

  testWidgets('Celular: barra de abajo; computadora: barra lateral', (
    tester,
  ) async {
    await _tamano(tester, const Size(360, 800));
    await tester.pumpWidget(
      _app(const ArmazonMuuva(actual: Destino.inicio, child: SizedBox())),
    );
    expect(find.byType(BarraAbajo), findsOneWidget);
    expect(find.byType(BarraLateral), findsNothing);
    expect(find.text('Animales'), findsOneWidget);
    // La barra de abajo ocupa solo su franja, no la pantalla entera.
    final barra = tester.getRect(find.byType(BarraAbajo));
    expect(barra.height, lessThan(100));
    expect(barra.bottom, 800);

    await _tamano(tester, const Size(1440, 1000));
    await tester.pumpWidget(
      _app(const ArmazonMuuva(actual: Destino.inicio, child: SizedBox())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BarraLateral), findsOneWidget);
    expect(find.byType(BarraAbajo), findsNothing);
    expect(find.text('Mis animales'), findsOneWidget);
    // Sanidad, Insumos, Potreros, Reproducción y Plata: fase 2 o 3.
    expect(find.text('Pronto'), findsNWidgets(5));
  });

  testWidgets('Con Letra grande la barra lateral se ensancha', (tester) async {
    await _tamano(tester, const Size(1440, 1000));
    await tester.pumpWidget(
      _app(
        const ArmazonMuuva(actual: Destino.inicio, child: SizedBox()),
        letraGrande: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(BarraLateral)).width, closeTo(286, 1));
  });

  group('Computadora de 1366 × 768', () {
    setUpAll(_cargarRoboto);

    Future<void> armar(WidgetTester tester, Size tamano) async {
      await _tamano(tester, tamano);
      await tester.pumpWidget(
        _app(
          const ArmazonMuuva(
            actual: Destino.inicio,
            nombreFinca: 'Estancia de ejemplo',
            guardado: PorSubir(3),
            child: SizedBox(),
          ),
          roboto: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    Rect caja(WidgetTester t) => t.getRect(find.byType(EstadoGuardado));

    testWidgets('el nombre de la finca va en una línea de 13 px', (
      tester,
    ) async {
      await armar(tester, const Size(1366, 768));
      final nombre = tester.renderObject<RenderParagraph>(
        find.text('Estancia de ejemplo'),
      );
      expect(nombre.didExceedMaxLines, isFalse, reason: 'no se acorta');
      expect(nombre.text.style?.fontSize, 13);
      expect(nombre.size.height, lessThan(13 * 1.6));
    });

    testWidgets('se ven las 9 opciones sobre el estado de guardado', (
      tester,
    ) async {
      await armar(tester, const Size(1366, 768));
      for (final d in Destino.values) {
        final r = tester.getRect(find.text(d.nombre));
        expect(r.bottom, lessThanOrEqualTo(caja(tester).top), reason: d.nombre);
        expect(r.bottom, lessThanOrEqualTo(768), reason: d.nombre);
      }
    });

    testWidgets('en una pantalla más baja el menú se desplaza hasta Resumen', (
      tester,
    ) async {
      // 1366 × 768 con la barra de Chrome y la de Windows deja ~600 px.
      await armar(tester, const Size(1366, 560));
      final antes = caja(tester);
      await tester.scrollUntilVisible(
        find.text('Resumen'),
        60,
        scrollable: find.descendant(
          of: find.byType(BarraLateral),
          matching: find.byType(Scrollable),
        ),
      );
      // Que se vea entero, no solo asomado.
      await tester.ensureVisible(find.text('Resumen'));
      await tester.pumpAndSettle();
      final resumen = tester.getRect(find.text('Resumen'));
      expect(resumen.bottom, lessThanOrEqualTo(caja(tester).top));
      expect(caja(tester), antes, reason: 'el estado de guardado no se mueve');
    });
  });

  group('El texto de los botones no se parte', () {
    for (final grande in [false, true]) {
      testWidgets('dos botones lado a lado en 360 px'
          '${grande ? ' con Letra grande' : ''}', (tester) async {
        await _tamano(tester, const Size(360, 800));
        await tester.pumpWidget(
          _app(
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: BotonSecundario(
                      texto: 'Lo que costó',
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BotonPrincipal(
                      texto: '+ Anotar algo',
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            letraGrande: grande,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final t in ['Lo que costó', '+ Anotar algo']) {
          final p = tester.renderObject<RenderParagraph>(find.text(t));
          final linea = p.text.style!.fontSize! * (grande ? 1.3 : 1) * 1.5;
          expect(p.size.height, lessThan(linea), reason: '$t en una línea');
          expect(p.didExceedMaxLines, isFalse, reason: '$t sin cortar');
        }
      });
    }
  });

  testWidgets('El corte entre celular y computadora es 900 px', (tester) async {
    await _tamano(tester, const Size(899, 800));
    await tester.pumpWidget(
      _app(const ArmazonMuuva(actual: Destino.inicio, child: SizedBox())),
    );
    expect(find.byType(BarraAbajo), findsOneWidget);

    await _tamano(tester, const Size(900, 800));
    await tester.pumpWidget(
      _app(const ArmazonMuuva(actual: Destino.inicio, child: SizedBox())),
    );
    expect(find.byType(BarraLateral), findsOneWidget);
  });

  testWidgets('Un ternero sin número muestra "—" en su cuadro', (tester) async {
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            CuadroMarca(sigla: 'EZ', numero: null, tono: TonoMarca.ambar),
            CuadroMarca(sigla: 'EZ', numero: '157'),
          ],
        ),
      ),
    );
    expect(find.text('—'), findsOneWidget);
    expect(find.text('157'), findsOneWidget);
    expect(find.text('EZ'), findsNWidgets(2));
  });

  testWidgets('Botones y mosaicos respetan los altos mínimos', (tester) async {
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            BotonPrincipal(texto: 'Guardar', onPressed: () {}),
            BotonSecundario(
              texto: 'Ver',
              onPressed: () {},
              tamano: TamanoBoton.compacto,
              expandido: false,
            ),
            SizedBox(
              width: 110,
              child: Mosaico(tipo: TipoEventoVisual.parto, onTap: () {}),
            ),
            ChipMuuva(texto: 'Vacas', activo: false, onTap: () {}),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(BotonPrincipal)).height, 56);
    expect(
      tester.getSize(find.byType(BotonSecundario)).height,
      greaterThanOrEqualTo(48),
    );
    expect(tester.getSize(find.byType(Mosaico)).height, 86);
    expect(tester.getSize(find.byType(ChipMuuva)).height, 44);
  });

  testWidgets('Un botón deshabilitado o "Pronto" no responde', (tester) async {
    var toques = 0;
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            const BotonPrincipal(texto: 'Guardar', onPressed: null),
            OpcionGrande(
              titulo: 'Pasando por la manga',
              icono: Icons.qr_code,
              colorFondoIcono: Estado.bien.fondo,
              colorIcono: Estado.bien.tinta,
              pronto: true,
              onTap: () => toques++,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Guardar'));
    await tester.tap(find.text('Pasando por la manga'));
    expect(toques, 0);
    expect(find.text('Pronto'), findsOneWidget);
  });

  testWidgets('Estado de guardado en palabras simples', (tester) async {
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            EstadoGuardado(estado: TodoGuardado()),
            EstadoGuardado(estado: PorSubir(1)),
            EstadoGuardado(estado: PorSubir(3)),
            EstadoGuardado(estado: SinSenal()),
            EstadoGuardado(estado: SinSenal(1)),
            EstadoGuardado(estado: SinSenal(3)),
            EstadoGuardado(estado: Reintentando(3)),
            EstadoGuardado(estado: NoSeSubio(1)),
            EstadoGuardado(estado: NoSeSubio(2)),
            EstadoGuardado(estado: SoloEnElCelular()),
          ],
        ),
      ),
    );
    for (final texto in [
      'Todo guardado · sincronizado',
      'Subiendo 1…',
      'Subiendo 3…',
      'Sin señal: se guarda en el celular',
      'Sin señal: 1 guardado en el celular',
      'Sin señal: 3 guardados en el celular',
      'No se pudo subir. Se intenta de nuevo solo.',
      '1 no se pudo subir · ver',
      '2 no se pudieron subir · ver',
      'Guardado en este celular',
    ]) {
      expect(find.text(texto), findsOneWidget, reason: texto);
    }
  });

  testWidgets('Un aviso con acción muestra su botón y lo atiende', (
    tester,
  ) async {
    var anotado = false;
    await tester.pumpWidget(
      _app(
        TarjetaAviso(
          estado: Estado.bien,
          icono: Icons.vaccines,
          titulo: 'Vacuna de aftosa',
          detalle: 'Lote 2 · en 5 días',
          accion: 'Anotar',
          onTap: () => anotado = true,
        ),
      ),
    );
    expect(find.text('Marcar hecho'), findsNothing);
    await tester.tap(find.text('Anotar'));
    expect(anotado, isTrue);
  });

  test('La Roboto empaquetada se usa en web y Windows', () {
    expect(familiaDeLetra(esWeb: true), familiaRoboto);
    expect(
      familiaDeLetra(esWeb: false, plataforma: TargetPlatform.windows),
      familiaRoboto,
    );
    expect(
      familiaDeLetra(esWeb: false, plataforma: TargetPlatform.android),
      isNull,
    );
    expect(
      familiaDeLetra(esWeb: false, plataforma: TargetPlatform.iOS),
      isNull,
    );
  });

  test('El catálogo existe en modo debug', () {
    expect(
      mostrarCatalogo,
      kDebugMode || const bool.fromEnvironment('CATALOGO'),
    );
  });
}
