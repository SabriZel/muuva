import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/rutas/rutas.dart';
import 'core/textos.dart';

/// Raíz de la app. El tema de la marca llega en la Parte 2.
class MuuvaApp extends ConsumerWidget {
  const MuuvaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: Textos.nombreApp,
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
