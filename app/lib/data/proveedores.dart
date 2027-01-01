/// Providers de la capa de datos. Las pantallas leen de acá, nunca de Drift
/// ni de Supabase directo.
library;

import 'package:connectivity_plus/connectivity_plus.dart';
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

/// La hora de ahora, para el saludo de Inicio (las pruebas la fijan).
final ahoraProvider = Provider<DateTime>((ref) => DateTime.now());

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

/// Las marcas de la finca activa, por sigla.
final marcasProvider = StreamProvider<List<Marca>>((ref) {
  final finca = ref.watch(fincaActivaProvider).value;
  if (finca == null) return Stream.value(const []);
  return ref.watch(fincasRepositorioProvider).verMarcas(finca.id);
});

/// Los lotes activos de la finca activa, por nombre.
final lotesProvider = StreamProvider<List<Lote>>((ref) {
  final finca = ref.watch(fincaActivaProvider).value;
  if (finca == null) return Stream.value(const []);
  return ref.watch(fincasRepositorioProvider).verLotes(finca.id);
});

/// El rol de quien usa el celular en la finca activa ('dueno', 'capataz'…).
final miRolProvider = FutureProvider<String?>((ref) async {
  final finca = ref.watch(fincaActivaProvider).value;
  if (finca == null) return null;
  return ref.watch(fincasRepositorioProvider).miRol(finca.id);
});

/// Las filas de Mis animales, armadas una vez por cada cambio de datos
/// (también los que ya no están: la pantalla filtra).
final filasAnimalesProvider = Provider<AsyncValue<List<FilaAnimalLista>>>((
  ref,
) {
  final animales = ref.watch(animalesProvider);
  final marcas = ref.watch(marcasProvider);
  final lotes = ref.watch(lotesProvider);
  if (animales.hasError) {
    return AsyncValue.error(animales.error!, animales.stackTrace!);
  }
  final a = animales.value, m = marcas.value, l = lotes.value;
  if (a == null || m == null || l == null) return const AsyncValue.loading();
  return AsyncValue.data(
    armarFilas(
      a,
      marcas: m,
      lotes: l,
      nombres: ref.watch(nombresCategoriasProvider),
    ),
  );
});

/// Cómo llama la finca activa a cada categoría ("Vaquillona" en vez de
/// "Vaquilla"). Solo cambia lo que se ve.
final nombresCategoriasProvider = Provider<NombresCategorias>(
  (ref) => NombresCategorias.de(ref.watch(fincaActivaProvider).value),
);

/// Las reglas de la finca activa (edad de destete, edad adulta…).
final reglasProvider = Provider<ReglasFinca>((ref) {
  final finca = ref.watch(fincaActivaProvider).value;
  return finca == null ? const ReglasFinca() : ReglasFinca.de(finca);
});

/// Los avisos de "Hoy tienes que hacer" de la finca activa en [hoyProvider].
final avisosProvider = Provider<AsyncValue<List<Aviso>>>((ref) {
  final animales = ref.watch(animalesProvider);
  final marcas = ref.watch(marcasProvider);
  if (animales.hasError) {
    return AsyncValue.error(animales.error!, animales.stackTrace!);
  }
  final a = animales.value, m = marcas.value;
  if (a == null || m == null) return const AsyncValue.loading();
  return AsyncValue.data(
    avisosDeHoy(
      a,
      ref.watch(hoyProvider),
      ref.watch(reglasProvider),
      marcasSinFierro: {
        for (final marca in m)
          if (!marca.conFierro) marca.id,
      },
    ),
  );
});

/// Un animal calculado en [hoyProvider], o `null` si no existe.
final animalProvider = StreamProvider.family<AnimalCalculado?, String>(
  (ref, id) => ref
      .watch(animalesRepositorioProvider)
      .verAnimal(id, hoy: ref.watch(hoyProvider)),
);

/// Si el celular tiene red (wifi o datos). Sin red, lo anotado igual se
/// guarda en el celular y se sube después. Si no se puede saber, se supone
/// que sí.
final haySenalProvider = StreamProvider<bool>((ref) async* {
  bool conRed(List<ConnectivityResult> r) =>
      r.any((c) => c != ConnectivityResult.none);
  final conectividad = Connectivity();
  try {
    yield conRed(await conectividad.checkConnectivity());
    await for (final r in conectividad.onConnectivityChanged) {
      yield conRed(r);
    }
  } on Object {
    yield true;
  }
});

/// Los últimos animales elegidos al anotar (los más nuevos primero), para
/// tenerlos a mano. Duran mientras la app está abierta.
final ultimosUsadosProvider = NotifierProvider<UltimosUsados, List<String>>(
  UltimosUsados.new,
);

class UltimosUsados extends Notifier<List<String>> {
  static const cuantos = 6;

  @override
  List<String> build() => const [];

  void usar(Iterable<String> ids) {
    final nuevos = ids.toList();
    state = [
      ...nuevos,
      ...state.where((id) => !nuevos.contains(id)),
    ].take(cuantos).toList();
  }
}

/// La historia de un animal, del más nuevo al más viejo.
final historiaProvider = StreamProvider.family<List<EventoEnHistoria>, String>(
  (ref, id) => ref.watch(eventosRepositorioProvider).verHistoria(id),
);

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

/// La finca a la que le quitaron el acceso a esta persona, para explicarle
/// en Entrar por qué se cerró su sesión.
class FincaQuitada extends Notifier<String?> {
  @override
  String? build() => null;

  void poner(String nombre) => state = nombre;
  void olvidar() => state = null;
}

final fincaQuitadaProvider = NotifierProvider<FincaQuitada, String?>(
  FincaQuitada.new,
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
