import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../catalogo/catalogo.dart';
import '../textos.dart';
import 'pantalla_pendiente.dart';

/// Direcciones de las pantallas. Usar siempre estas constantes.
abstract final class Rutas {
  static const String entrar = '/entrar';
  static const String bienvenida = '/bienvenida';
  static const String inicio = '/inicio';
  static const String animales = '/animales';
  static const String ficha = '/ficha/:id';
  static const String agregar = '/agregar';
  static const String importar = '/importar';
  static const String anotar = '/anotar';
  static const String resumen = '/resumen';
  static const String ajustes = '/ajustes';

  /// Solo en modo debug: todos los componentes base.
  static const String catalogo = '/catalogo';

  /// Dirección de la ficha de un animal.
  static String fichaDe(String id) => '/ficha/${Uri.encodeComponent(id)}';
}

/// Rutas de la app. Por ahora cada una muestra una pantalla pendiente;
/// cada parte del plan reemplaza la suya.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Rutas.inicio,
    routes: [
      _pendiente(Rutas.entrar, Textos.entrar),
      _pendiente(Rutas.bienvenida, Textos.bienvenida),
      _pendiente(Rutas.inicio, Textos.inicio),
      _pendiente(Rutas.animales, Textos.misAnimales),
      GoRoute(
        path: Rutas.ficha,
        builder: (context, state) => PantallaPendiente(
          titulo: Textos.ficha,
          detalle: state.pathParameters['id'],
        ),
      ),
      _pendiente(Rutas.agregar, Textos.agregarAnimal),
      _pendiente(Rutas.importar, Textos.cargarDesdeExcel),
      _pendiente(Rutas.anotar, Textos.anotar),
      _pendiente(Rutas.resumen, Textos.resumen),
      _pendiente(Rutas.ajustes, Textos.ajustes),
      if (mostrarCatalogo)
        GoRoute(
          path: Rutas.catalogo,
          builder: (context, state) => Catalogo(
            letraGrande: state.uri.queryParameters['letra'] == 'grande',
            desde:
                double.tryParse(state.uri.queryParameters['desde'] ?? '') ?? 0,
          ),
        ),
    ],
    errorBuilder: (context, state) => const PantallaPendiente(
      titulo: Textos.pantallaNoEncontrada,
      mostrarIrAInicio: true,
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});

GoRoute _pendiente(String path, String titulo) => GoRoute(
  path: path,
  builder: (context, state) => PantallaPendiente(titulo: titulo),
);
