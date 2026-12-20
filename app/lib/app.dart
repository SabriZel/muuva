import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/marca/letra_grande.dart';
import 'core/marca/tema.dart';
import 'core/rutas/rutas.dart';
import 'core/textos.dart';

/// Raíz de la app: tema de la marca, "Letra grande" y rutas.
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
      builder: (context, child) =>
          EscalaDeLetra(child: child ?? const SizedBox.shrink()),
    );
  }
}
