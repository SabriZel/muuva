/// Providers de la capa de datos. Las pantallas leen de acá, nunca de Drift
/// ni de Supabase directo.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config.dart';

import '../domain/domain.dart';
import 'local/base_local.dart';
import 'remoto/autenticacion.dart';
import 'remoto/servidor_fincas.dart';
import 'repositorios/animales_repositorio.dart';
import 'repositorios/entrada_repositorio.dart';
import 'repositorios/eventos_repositorio.dart';
import 'repositorios/fincas_repositorio.dart';

/// La base del celular. `main.dart` la abre y la pasa con un override; las
/// pruebas pasan una en memoria.
final baseLocalProvider = Provider<BaseLocal>((ref) {
  final db = BaseLocal.abrir();
  ref.onDispose(db.close);
  return db;
});

/// El día de hoy (para los cálculos).
final hoyProvider = Provider<DateTime>((ref) => soloDia(DateTime.now()));

final fincasRepositorioProvider = Provider<FincasRepositorio>(
  (ref) => FincasRepositorio(ref.watch(baseLocalProvider)),
);

final animalesRepositorioProvider = Provider<AnimalesRepositorio>(
  (ref) => AnimalesRepositorio(ref.watch(baseLocalProvider)),
);

final eventosRepositorioProvider = Provider<EventosRepositorio>(
  (ref) => EventosRepositorio(ref.watch(baseLocalProvider)),
);

/// La finca con la que se trabaja en este celular.
final fincaActivaProvider = StreamProvider<Finca?>(
  (ref) => ref.watch(fincasRepositorioProvider).verFincaActiva(),
);

/// Todos los animales de la finca activa, calculados en [hoyProvider]
/// (también los que ya no están: la pantalla filtra).
final animalesProvider = StreamProvider<List<AnimalCalculado>>((ref) {
  final finca = ref.watch(fincaActivaProvider).value;
  if (finca == null) return Stream.value(const []);
  return ref
      .watch(animalesRepositorioProvider)
      .verAnimales(finca.id, hoy: ref.watch(hoyProvider));
});

/// A dónde vuelve Google después de elegir la cuenta.
String get volverDeGoogle =>
    kIsWeb ? '${Uri.base.origin}/' : 'bo.muuva.muuva://entrar';

/// Entrar con correo o Google. Sin claves en `app/.env` no se puede entrar
/// (la app igual abre si ya había alguien adentro).
final autenticacionProvider = Provider<Autenticacion>(
  (ref) => Config.tieneServidor
      ? AutenticacionSupabase(
          Supabase.instance.client.auth,
          volverA: volverDeGoogle,
        )
      : const AutenticacionSinServidor(),
);

/// Lo que se pide al servidor al entrar, o `null` sin servidor.
final servidorFincasProvider = Provider<ServidorFincas?>(
  (ref) => Config.tieneServidor
      ? ServidorFincasSupabase(Supabase.instance.client)
      : null,
);

final entradaRepositorioProvider = Provider<EntradaRepositorio>(
  (ref) => EntradaRepositorio(
    ref.watch(baseLocalProvider),
    autenticacion: ref.watch(autenticacionProvider),
    fincas: ref.watch(fincasRepositorioProvider),
    servidor: ref.watch(servidorFincasProvider),
  ),
);

/// Afuera, sin finca o adentro. Las rutas lo usan para elegir pantalla.
final estadoEntradaProvider = StreamProvider<EstadoEntrada>(
  (ref) => ref.watch(entradaRepositorioProvider).verEstado(),
);

/// Mientras la app está abierta, registra la sesión que llegue (Google).
final vigilarSesionProvider = Provider<void>((ref) {
  final suscripcion = ref
      .watch(entradaRepositorioProvider)
      .vigilarSesion()
      .listen(null, onError: (Object e) => debugPrint('Sesión: $e'));
  ref.onDispose(suscripcion.cancel);
});
