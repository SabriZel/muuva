import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/marca/letra_grande.dart';
import 'core/marca/muuva_medidas.dart';
import 'core/marca/tema.dart';
import 'core/rutas/rutas.dart';
import 'core/textos.dart';
import 'features/guardado/comun_guardado.dart';

/// Raíz de la app: tema de la marca, "Letra grande", rutas y el estado de
/// guardado (que también arranca la sincronización).
class MuuvaApp extends ConsumerWidget {
  const MuuvaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: Textos.nombreApp,
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      theme: temaMuuva(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => EscalaDeLetra(
        child: _AvisosAngostos(
          child: ConEstadoDeGuardado(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}

/// En computadora los avisos de abajo ("Se guardó…") no cruzan toda la
/// pantalla: quedan angostos y al centro.
class _AvisosAngostos extends StatelessWidget {
  const _AvisosAngostos({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ancha = MuuvaMedidas.esComputadora(MediaQuery.sizeOf(context).width);
    return Theme(
      data: ancha
          ? tema.copyWith(
              snackBarTheme: tema.snackBarTheme.copyWith(width: 560),
            )
          : tema,
      child: child,
    );
  }
}
