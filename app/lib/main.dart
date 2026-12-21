import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/ejemplo/cargar_ejemplo.dart';
import 'data/local/base_local.dart';
import 'data/proveedores.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final base = BaseLocal.abrir();
  if (cargarEjemploAlIniciar) await cargarFincaEjemploSiVacia(base);
  runApp(
    ProviderScope(
      overrides: [baseLocalProvider.overrideWithValue(base)],
      child: const MuuvaApp(),
    ),
  );
}
