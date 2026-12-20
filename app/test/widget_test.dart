import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:muuva/app.dart';
import 'package:muuva/core/rutas/rutas.dart';

void main() {
  testWidgets('La app abre en Inicio y muestra "Muuva"', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MuuvaApp()));
    await tester.pumpAndSettle();

    expect(find.text('Muuva'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('Cada ruta abre su pantalla y la ficha recibe el id', (
    tester,
  ) async {
    final contenedor = ProviderContainer();
    addTearDown(contenedor.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: contenedor, child: const MuuvaApp()),
    );
    final GoRouter router = contenedor.read(routerProvider);

    const esperadas = {
      Rutas.entrar: 'Entrar',
      Rutas.bienvenida: 'Bienvenida',
      Rutas.animales: 'Mis animales',
      Rutas.agregar: 'Agregar animal',
      Rutas.importar: 'Cargar desde Excel',
      Rutas.anotar: 'Anotar',
      Rutas.resumen: 'Resumen',
      Rutas.ajustes: 'Ajustes',
    };
    for (final MapEntry(key: ruta, value: titulo) in esperadas.entries) {
      router.go(ruta);
      await tester.pumpAndSettle();
      expect(find.text(titulo), findsOneWidget, reason: ruta);
    }

    router.go(Rutas.fichaDe('abc-123'));
    await tester.pumpAndSettle();
    expect(find.text('Ficha del animal'), findsOneWidget);
    expect(find.text('abc-123'), findsOneWidget);

    router.go('/no-existe');
    await tester.pumpAndSettle();
    expect(find.text('No encontramos esta pantalla.'), findsOneWidget);
  });
}
