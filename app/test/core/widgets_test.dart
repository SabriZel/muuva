import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muuva/core/catalogo/catalogo.dart';
import 'package:muuva/core/marca/letra_grande.dart';
import 'package:muuva/core/marca/muuva_colores.dart';
import 'package:muuva/core/marca/tema.dart';
import 'package:muuva/core/widgets/widgets.dart';

/// Envuelve con el tema, Riverpod y "Letra grande" como en la app.
Widget _app(Widget hijo, {bool letraGrande = false}) {
  return ProviderScope(
    overrides: [
      letraGrandeProvider.overrideWith(() => _LetraFija(letraGrande)),
    ],
    child: MaterialApp(
      theme: temaMuuva(),
      builder: (context, child) => EscalaDeLetra(child: child!),
      home: hijo,
    ),
  );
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
          ],
        ),
      ),
    );
    expect(find.text('Todo guardado · sincronizado'), findsOneWidget);
    expect(
      find.text('1 por subir · se sube cuando haya señal'),
      findsOneWidget,
    );
    expect(
      find.text('3 por subir · se suben cuando haya señal'),
      findsOneWidget,
    );
    expect(find.text('Sin señal: se guarda en el celular'), findsOneWidget);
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
