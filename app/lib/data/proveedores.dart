/// Providers de la capa de datos. Las pantallas leen de acá, nunca de Drift
/// ni de Supabase directo.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/domain.dart';
import 'local/base_local.dart';
import 'repositorios/animales_repositorio.dart';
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
