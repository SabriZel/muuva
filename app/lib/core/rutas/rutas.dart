import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/proveedores.dart';
import '../../data/repositorios/entrada_repositorio.dart';
import '../../domain/domain.dart';
import '../../features/agregar/agregar_pantalla.dart';
import '../../features/ajustes/ajustes_pantalla.dart';
import '../../features/ajustes/categorias_pantalla.dart';
import '../../features/ajustes/equipo_pantalla.dart';
import '../../features/ajustes/lotes_pantalla.dart';
import '../../features/ajustes/marcas_pantalla.dart';
import '../../features/animales/animales_pantalla.dart';
import '../../features/animales/ficha_pantalla.dart';
import '../../features/anotar/anotar_pantalla.dart';
import '../../features/bienvenida/bienvenida_pantalla.dart';
import '../../features/entrar/entrar_pantalla.dart';
import '../../features/guardado/guardado_pantalla.dart';
import '../../features/importar/importar_pantalla.dart';
import '../../features/inicio/inicio_pantalla.dart';
import '../../features/inicio/resumen_pantalla.dart';
import '../catalogo/catalogo.dart';
import '../marca/muuva_colores.dart';
import '../textos.dart';
import 'pantalla_pendiente.dart';

/// Direcciones de las pantallas. Usar siempre estas constantes.
abstract final class Rutas {
  /// Arranque: se queda aquí lo que tarda en leerse la base.
  static const String arranque = '/';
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

  /// "Lo guardado" (dentro de Ajustes): se abre al tocar el estado.
  static const String guardado = '/ajustes/guardado';
  static const String ajustesMarcas = '/ajustes/marcas';
  static const String ajustesLotes = '/ajustes/lotes';
  static const String ajustesCategorias = '/ajustes/categorias';
  static const String ajustesEquipo = '/ajustes/equipo';

  /// Solo en modo debug: todos los componentes base.
  static const String catalogo = '/catalogo';

  /// Dirección de la ficha de un animal.
  static String fichaDe(String id) => '/ficha/${Uri.encodeComponent(id)}';

  /// Anotar con [animalId] ya elegido (desde la ficha).
  static String anotarA(String animalId) =>
      Uri(path: anotar, queryParameters: {'animal': animalId}).toString();

  /// Mis animales con un filtro ya elegido.
  static String animalesCon(FiltroAnimales filtro) =>
      Uri(path: animales, queryParameters: {'filtro': filtro.name}).toString();

  /// Mis animales solo con los animales de un aviso de Inicio.
  static String animalesDelAviso(TipoAviso aviso) =>
      Uri(path: animales, queryParameters: {'aviso': aviso.name}).toString();

  /// Mis animales con un lote ya elegido.
  static String animalesDelLote(String loteId) =>
      Uri(path: animales, queryParameters: {'lote': loteId}).toString();

  /// Anotar [que] con [ids] ya elegidos (desde un aviso de Inicio).
  static String anotarVarios(
    QueAnotar que,
    List<String> ids, {
    String? producto,
  }) => Uri(
    path: anotar,
    queryParameters: {
      'que': que.name,
      'animales': ids.join(','),
      'producto': ?producto,
    },
  ).toString();

  /// Agregar los animales de una compra (Anotar → Compra).
  static String agregarCompra({String? vendedor, required DateTime fecha}) =>
      Uri(
        path: agregar,
        queryParameters: {'compra': escribirDia(fecha), 'vendedor': ?vendedor},
      ).toString();
}

/// A dónde tiene que ir alguien en [estado] que pidió [ruta] (`null`: se
/// queda). Afuera solo se ve Entrar; sin finca, solo la Bienvenida; adentro,
/// todo menos esas dos.
String? redirigir(EstadoEntrada? estado, String ruta) {
  if (ruta == Rutas.catalogo) return null;
  return switch (estado) {
    null => null,
    EstadoEntrada.afuera => ruta == Rutas.entrar ? null : Rutas.entrar,
    EstadoEntrada.sinFinca =>
      ruta == Rutas.bienvenida ? null : Rutas.bienvenida,
    EstadoEntrada.adentro =>
      ruta == Rutas.entrar || ruta == Rutas.bienvenida || ruta == Rutas.arranque
          ? Rutas.inicio
          : null,
  };
}

/// Rutas de la app. Las que todavía no existen muestran una pantalla
/// pendiente; cada parte del plan reemplaza la suya.
final routerProvider = Provider<GoRouter>((ref) {
  // Avisa al router cada vez que cambia el estado de entrada.
  final cambio = ValueNotifier<EstadoEntrada?>(null);
  ref
    ..listen(
      estadoEntradaProvider,
      (_, siguiente) => cambio.value = siguiente.value,
      fireImmediately: true,
    )
    // Registra la sesión que vuelve de Google.
    ..listen(vigilarSesionProvider, (_, _) {});

  final router = GoRouter(
    initialLocation: Rutas.arranque,
    refreshListenable: cambio,
    redirect: (context, state) =>
        redirigir(cambio.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: Rutas.arranque,
        builder: (context, state) =>
            const ColoredBox(color: MuuvaColores.fondo),
      ),
      GoRoute(
        path: Rutas.entrar,
        builder: (context, state) => const EntrarPantalla(),
      ),
      GoRoute(
        path: Rutas.bienvenida,
        builder: (context, state) => const BienvenidaPantalla(),
      ),
      GoRoute(
        path: Rutas.inicio,
        builder: (context, state) => const InicioPantalla(),
      ),
      GoRoute(
        path: Rutas.animales,
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return AnimalesPantalla(
            filtro: FiltroAnimales.values.asNameMap()[q['filtro']],
            aviso: TipoAviso.values.asNameMap()[q['aviso']],
            loteId: q['lote'],
          );
        },
      ),
      GoRoute(
        path: Rutas.ficha,
        builder: (context, state) =>
            FichaPantalla(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Rutas.agregar,
        builder: (context, state) {
          final compra = state.uri.queryParameters['compra'];
          return AgregarPantalla(
            compra: compra == null
                ? null
                : DatosCompraAgregar(
                    fecha: leerDia(compra),
                    vendedor: state.uri.queryParameters['vendedor'],
                  ),
          );
        },
      ),
      GoRoute(
        path: Rutas.importar,
        builder: (context, state) => const ImportarPantalla(),
      ),
      GoRoute(
        path: Rutas.anotar,
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return AnotarPantalla(
            animalId: q['animal'],
            que: QueAnotar.values.asNameMap()[q['que']],
            animalIds: [
              for (final id in (q['animales'] ?? '').split(','))
                if (id.isNotEmpty) id,
            ],
            producto: q['producto'],
          );
        },
      ),
      GoRoute(
        path: Rutas.resumen,
        builder: (context, state) => const ResumenPantalla(),
      ),
      GoRoute(
        path: Rutas.guardado,
        builder: (context, state) => const GuardadoPantalla(),
      ),
      GoRoute(
        path: Rutas.ajustes,
        builder: (context, state) => const AjustesPantalla(),
      ),
      GoRoute(
        path: Rutas.ajustesMarcas,
        builder: (context, state) => const MarcasPantalla(),
      ),
      GoRoute(
        path: Rutas.ajustesLotes,
        builder: (context, state) => const LotesPantalla(),
      ),
      GoRoute(
        path: Rutas.ajustesCategorias,
        builder: (context, state) => const CategoriasPantalla(),
      ),
      GoRoute(
        path: Rutas.ajustesEquipo,
        builder: (context, state) => const EquipoPantalla(),
      ),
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
  ref.onDispose(() {
    router.dispose();
    cambio.dispose();
  });
  return router;
});
