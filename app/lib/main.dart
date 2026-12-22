import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config.dart';
import 'data/ejemplo/cargar_ejemplo.dart';
import 'data/local/base_local.dart';
import 'data/proveedores.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Config.tieneServidor) {
    // Guarda la sesión en el teléfono (o en el navegador) y, en la web,
    // recibe la vuelta de Google con `?code=` en la dirección.
    await Supabase.initialize(
      url: Config.supabaseUrl,
      // Sirve la clave "anon" de siempre o la nueva "publishable".
      publishableKey: Config.supabaseAnonKey,
    );
  }
  final base = BaseLocal.abrir();
  if (cargarEjemploAlIniciar) await cargarFincaEjemploSiVacia(base);
  runApp(
    ProviderScope(
      overrides: [baseLocalProvider.overrideWithValue(base)],
      child: const MuuvaApp(),
    ),
  );
}
