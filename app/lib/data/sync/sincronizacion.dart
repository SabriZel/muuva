/// Cuándo se sincroniza y qué se le muestra a la persona: el estado de
/// guardado y la primera carga.
library;

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config.dart';
import '../../domain/domain.dart';
import '../local/base_local.dart' show EntradaCola;
import '../proveedores.dart';
import 'servidor_sync.dart';
import 'sincronizador.dart';

/// El servidor para sincronizar, o `null` sin claves en `app/.env`.
final servidorSyncProvider = Provider<ServidorSync?>(
  (ref) => Config.tieneServidor
      ? ServidorSyncSupabase(Supabase.instance.client)
      : null,
);

final sincronizadorProvider = Provider<Sincronizador>(
  (ref) => Sincronizador(
    ref.watch(baseLocalProvider),
    ref.watch(servidorSyncProvider) ?? const SinServidorSync(),
  ),
);

/// Cuántas cosas esperan para subir y cuántas no se aceptaron.
final colaProvider = StreamProvider<CuentaCola>(
  (ref) => ref.watch(sincronizadorProvider).verCola(),
);

/// Las cosas que el servidor no aceptó, con el motivo.
final rechazadasProvider = StreamProvider<List<EntradaCola>>(
  (ref) => ref.watch(sincronizadorProvider).verRechazadas(),
);

final fotosPorSubirProvider = StreamProvider<int>(
  (ref) => ref.watch(sincronizadorProvider).verFotosPorSubir(),
);

final soloWifiFotosProvider = StreamProvider<bool>(
  (ref) => ref.watch(sincronizadorProvider).verSoloWifiFotos(),
);

/// Si el celular está en wifi (o con cable). Si no se puede saber, no.
final hayWifiProvider = StreamProvider<bool>((ref) async* {
  bool conWifi(List<ConnectivityResult> r) => r.any(
    (c) => c == ConnectivityResult.wifi || c == ConnectivityResult.ethernet,
  );
  final conectividad = Connectivity();
  try {
    yield conWifi(await conectividad.checkConnectivity());
    await for (final r in conectividad.onConnectivityChanged) {
      yield conWifi(r);
    }
  } on Object {
    yield false;
  }
});

/// La primera vez que una finca baja en este celular.
sealed class PrimeraCarga {
  const PrimeraCarga();
}

/// Bajando: "Trayendo tus animales… 120 de 225".
class TrayendoAnimales extends PrimeraCarga {
  const TrayendoAnimales(this.avance);

  final AvanceCarga? avance;
}

/// No se pudo bajar (sin señal o se cortó).
class CargaSinSenal extends PrimeraCarga {
  const CargaSinSenal();
}

/// Lo que sabe el sincronizador en este momento.
@immutable
class EstadoSincronizacion {
  const EstadoSincronizacion({
    this.trabajando = false,
    this.fallosSeguidos = 0,
    this.ultimaVez,
    this.primeraCarga,
  });

  final bool trabajando;

  /// Veces seguidas que falló la red (para esperar más entre intentos).
  final int fallosSeguidos;

  /// La última sincronización completa.
  final DateTime? ultimaVez;

  /// No nula mientras se muestra la pantalla de primera carga.
  final PrimeraCarga? primeraCarga;

  EstadoSincronizacion copiar({
    bool? trabajando,
    int? fallosSeguidos,
    DateTime? ultimaVez,
    PrimeraCarga? Function()? primeraCarga,
  }) => EstadoSincronizacion(
    trabajando: trabajando ?? this.trabajando,
    fallosSeguidos: fallosSeguidos ?? this.fallosSeguidos,
    ultimaVez: ultimaVez ?? this.ultimaVez,
    primeraCarga: primeraCarga == null ? this.primeraCarga : primeraCarga(),
  );
}

/// Sube y baja en segundo plano: al abrir la app, al volver la señal, cada
/// 2 minutos, un rato después de anotar algo y al tocar "Subir ahora". Si la
/// red falla, espera cada vez más (5 s, 30 s, 2 min, 10 min). Sin servidor no
/// hace nada.
class Sincronizacion extends Notifier<EstadoSincronizacion> {
  Timer? _cadaRato;
  Timer? _reintento;
  Timer? _despuesDeAnotar;
  Future<void>? _enCurso;
  String? _fincaRevisada;
  bool _sinCarga = false;

  bool get _hayServidor => ref.read(servidorSyncProvider) != null;

  @override
  EstadoSincronizacion build() {
    ref.onDispose(() {
      _cadaRato?.cancel();
      _reintento?.cancel();
      _despuesDeAnotar?.cancel();
    });
    if (!_hayServidor) return const EstadoSincronizacion();

    _cadaRato = Timer.periodic(cadaCuanto, (_) => _vuelta());
    ref
      ..listen(fincaActivaProvider, (antes, ahora) {
        final id = ahora.value?.id;
        // Después del build: no se puede cambiar el estado mientras se arma.
        if (id != null && id != antes?.value?.id) scheduleMicrotask(_vuelta);
      }, fireImmediately: true)
      ..listen(haySenalProvider, (antes, ahora) {
        if (ahora.value == true && antes?.value != true) {
          unawaited(sincronizar());
        }
      })
      ..listen(colaProvider, (antes, ahora) {
        final n = ahora.value?.porSubir ?? 0;
        if (n > (antes?.value?.porSubir ?? 0)) {
          _despuesDeAnotar?.cancel();
          _despuesDeAnotar = Timer(const Duration(seconds: 3), _vuelta);
        }
      })
      ..listen(fotosPorSubirProvider, (antes, ahora) {
        if ((ahora.value ?? 0) > (antes?.value ?? 0)) {
          _despuesDeAnotar?.cancel();
          _despuesDeAnotar = Timer(const Duration(seconds: 3), _vuelta);
        }
      })
      ..listen(soloWifiFotosProvider, (_, _) {})
      ..listen(hayWifiProvider, (antes, ahora) {
        if (ahora.value == true && antes?.value != true) {
          unawaited(sincronizar());
        }
      });
    return const EstadoSincronizacion();
  }

  void _vuelta() => unawaited(sincronizar());

  /// "Subir ahora": vuelve a probar también lo que el servidor no aceptó.
  Future<void> subirAhora() => sincronizar(aMano: true);

  /// La primera carga sin señal: seguir sin los animales por ahora.
  void seguirSinCarga() {
    _sinCarga = true;
    state = state.copiar(primeraCarga: () => null);
  }

  /// Si ya hay una vuelta andando, espera a que termine y hace la suya.
  Future<void> sincronizar({bool aMano = false}) async {
    if (!_hayServidor) return;
    while (_enCurso != null) {
      await _enCurso;
    }
    final listo = Completer<void>();
    _enCurso = listo.future;
    try {
      await _unaVuelta(aMano: aMano);
    } finally {
      _enCurso = null;
      listo.complete();
    }
  }

  /// Una vuelta: subir, bajar y las fotos.
  Future<void> _unaVuelta({required bool aMano}) async {
    final finca = ref.read(fincaActivaProvider).value;
    if (finca == null) return;
    if (!aMano && ref.read(haySenalProvider).value == false) return;
    if (!aMano && _reintento != null && _reintento!.isActive) return;
    _reintento?.cancel();

    final sync = ref.read(sincronizadorProvider);
    state = state.copiar(trabajando: true);
    try {
      // Si la primera carga quedó a medias, se sigue mostrando hasta que
      // termine (salvo que la persona eligió seguir sin ella).
      final primeraVez =
          state.primeraCarga != null ||
          (!_sinCarga &&
              _fincaRevisada != finca.id &&
              await _esPrimeraCarga(finca.id));
      _fincaRevisada = finca.id;
      if (primeraVez) {
        state = state.copiar(primeraCarga: () => const TrayendoAnimales(null));
      }
      await sync.subir(reintentarErrores: aMano);
      await sync.bajar(
        finca.id,
        avance: primeraVez
            ? (a) =>
                  state = state.copiar(primeraCarga: () => TrayendoAnimales(a))
            : null,
      );
      if (_puedeSubirFotos()) await sync.subirFotos();
      state = state.copiar(
        trabajando: false,
        fallosSeguidos: 0,
        ultimaVez: ref.read(ahoraProvider),
        primeraCarga: () => null,
      );
    } on SinAcceso catch (e) {
      // Le quitaron el acceso: lo de la finca sale de este celular.
      _fincaRevisada = null;
      state = const EstadoSincronizacion();
      ref.read(fincaQuitadaProvider.notifier).poner(finca.nombre);
      await ref.read(entradaRepositorioProvider).perdioElAcceso(e.fincaId);
    } on Object catch (e) {
      final fallos = state.fallosSeguidos + 1;
      if (e is! ErrorDeRed) debugPrint('Sincronizar: $e');
      state = state.copiar(
        trabajando: false,
        fallosSeguidos: fallos,
        primeraCarga: state.primeraCarga == null
            ? null
            : () => const CargaSinSenal(),
      );
      _reintento = Timer(esperaReintento(fallos), () {
        _reintento = null;
        unawaited(sincronizar());
      });
    }
  }

  bool _puedeSubirFotos() {
    final soloWifi = ref.read(soloWifiFotosProvider).value ?? false;
    return !soloWifi || (ref.read(hayWifiProvider).value ?? false);
  }

  /// Primera vez de esta finca y el celular no tiene animales suyos.
  Future<bool> _esPrimeraCarga(String fincaId) async {
    final sync = ref.read(sincronizadorProvider);
    if (!await sync.esPrimeraVez(fincaId)) return false;
    final db = ref.read(baseLocalProvider);
    final fila = await db
        .customSelect(
          'SELECT count(*) AS n FROM animales WHERE finca_id = ?',
          variables: [Variable.withString(fincaId)],
        )
        .getSingle();
    return fila.read<int>('n') == 0;
  }
}

final sincronizacionProvider =
    NotifierProvider<Sincronizacion, EstadoSincronizacion>(Sincronizacion.new);

/// El estado de guardado que se ve en todas las pantallas.
final estadoDeGuardadoProvider = Provider<EstadoDeGuardado>((ref) {
  final cola = ref.watch(colaProvider).value ?? (porSubir: 0, conError: 0);
  final sync = ref.watch(sincronizacionProvider);
  return estadoDeGuardado(
    porSubir: cola.porSubir,
    conError: cola.conError,
    haySenal: ref.watch(haySenalProvider).value ?? true,
    hayServidor: ref.watch(servidorSyncProvider) != null,
    fallaLaRed: sync.fallosSeguidos > 0 && !sync.trabajando,
  );
});
