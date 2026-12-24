import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/letra_grande.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/ajustes_proveedores.dart';
import '../../data/sync/sincronizacion.dart';
import '../../domain/domain.dart';
import 'primera_carga_pantalla.dart';

/// Las palabras de "Lo guardado" y de la primera carga.
abstract final class TextosGuardado {
  static const titulo = 'Lo guardado';
  static const volver = 'Ajustes';
  static const esElMismo = 'Es el mismo';
  static const esOtro = 'Es otro';
  static const esOtroDetalle =
      'Ponle otra identificación a este animal. El que ya estaba queda igual.';
  static const numeroNuevo = 'Identificación nueva';
  static const cancelar = 'Cancelar';
  static const cambiar = 'Cambiar';
  static const unidos = 'Listo: quedó uno solo, con todo lo anotado.';
  static const cambiado = 'Listo: se cambió la identificación.';
  static const subirAhora = 'Subir ahora';
  static const soloWifi = 'Subir fotos solo con wifi';
  static const soloWifiDetalle =
      'Las fotos esperan al wifi para no gastar tus datos. Lo anotado sube '
      'siempre.';
  static const noSeSubieron = 'Cosas que no se pudieron subir';
  static const noSeSubieronDetalle =
      'Lo demás siguió subiendo. Revisa estas y toca "Subir ahora" para '
      'probar de nuevo.';
  static const sinServidor =
      'Esta copia de Muuva no está conectada a un servidor: todo queda '
      'guardado en este celular.';
  static const nadaPorSubir = 'No queda nada por subir.';
  static String porSubir(int n) =>
      n == 1 ? '1 cosa por subir' : '$n cosas por subir';
  static String fotosPorSubir(int n) =>
      n == 1 ? '1 foto por subir' : '$n fotos por subir';
  static String ultimaVez(String cuando) => 'Última vez: $cuando';

  static const trayendo = 'Trayendo tus animales…';
  static const trayendoHistoria = 'Trayendo la historia…';
  static const preparando = 'Buscando tu finca…';
  static String deTantos(int n, int total) => '$n de $total';
  static const noApagues = 'No cierres Muuva. Es solo la primera vez.';
  static const sinSenalCarga =
      'Para traer tus animales la primera vez necesitas internet.';
  static const probarDeNuevo = 'Probar de nuevo';
  static const seguirSinEllos = 'Seguir sin ellos por ahora';
}

/// El estado de guardado de la app, en las palabras de la pantalla.
Guardado guardadoDeLaApp(EstadoDeGuardado e) => switch (e.situacion) {
  SituacionGuardado.todoGuardado => const TodoGuardado(),
  SituacionGuardado.subiendo => PorSubir(e.cuantas),
  SituacionGuardado.reintentando => Reintentando(e.cuantas),
  SituacionGuardado.sinSenal => SinSenal(e.cuantas),
  SituacionGuardado.conError => NoSeSubio(e.cuantas),
  SituacionGuardado.soloCelular => const SoloEnElCelular(),
};

/// Pone el estado de guardado al alcance de todas las pantallas y, la
/// primera vez que una finca baja en este celular, muestra la carga encima.
class ConEstadoDeGuardado extends ConsumerWidget {
  const ConEstadoDeGuardado({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(estadoDeGuardadoProvider);
    // "Letra grande" queda guardada en el celular: al abrir la app se lee
    // una vez; después la cambia Ajustes (que también la guarda).
    ref.listen(letraGrandeGuardadaProvider, (antes, ahora) {
      if (ahora case AsyncData(:final value)
          when value || antes is AsyncData<bool>) {
        ref.read(letraGrandeProvider.notifier).cambiar(activa: value);
      }
    });
    final carga = ref.watch(
      sincronizacionProvider.select((s) => s.primeraCarga),
    );
    return GuardadoDeLaApp(
      guardado: guardadoDeLaApp(estado),
      alTocar: () => ref.read(routerProvider).push(Rutas.guardado),
      alAbrirAjustes: () => ref.read(routerProvider).go(Rutas.ajustes),
      child: Stack(
        children: [
          Positioned.fill(child: child),
          if (carga != null)
            Positioned.fill(child: PrimeraCargaPantalla(carga: carga)),
        ],
      ),
    );
  }
}
