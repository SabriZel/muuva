/// Providers de Ajustes y equipo.
library;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config.dart';
import '../domain/domain.dart';
import 'local/base_local.dart';
import 'proveedores.dart';
import 'remoto/servidor_equipo.dart';
import 'repositorios/equipo_repositorio.dart';

/// Invitar y quitar acceso en el servidor, o `null` sin claves.
final servidorEquipoProvider = Provider<ServidorEquipo?>(
  (ref) => Config.tieneServidor
      ? ServidorEquipoSupabase(Supabase.instance.client)
      : null,
);

final equipoRepositorioProvider = Provider<EquipoRepositorio>(
  (ref) => EquipoRepositorio(
    ref.watch(baseLocalProvider),
    servidor: ref.watch(servidorEquipoProvider),
  ),
);

/// El equipo de la finca activa.
final equipoProvider = StreamProvider<List<Miembro>>((ref) {
  final finca = ref.watch(fincaActivaProvider).value;
  if (finca == null) return Stream.value(const []);
  return ref.watch(equipoRepositorioProvider).verEquipo(finca.id);
});

/// Las invitaciones pendientes de la finca activa.
final invitacionesProvider = StreamProvider<List<InvitacionPendiente>>((ref) {
  final finca = ref.watch(fincaActivaProvider).value;
  if (finca == null) return Stream.value(const []);
  return ref.watch(equipoRepositorioProvider).verInvitaciones(finca.id);
});

/// El rol de quien usa el celular en la finca activa.
final rolProvider = Provider<RolFinca?>(
  (ref) => RolFinca.desdeCodigo(ref.watch(miRolProvider).value),
);

/// Quién usa el celular (para no quitarse el acceso a uno mismo).
final miUsuarioProvider = FutureProvider<String?>((ref) async {
  ref.watch(fincaActivaProvider);
  return (await ref.watch(baseLocalProvider).leerYo()).usuarioId;
});

/// Cómo se llaman las categorías en la finca activa.

/// Cuántos animales hay en la finca en cada lote (por id de lote).
final animalesPorLoteProvider = Provider<Map<String, int>>((ref) {
  final animales = ref.watch(animalesProvider).value ?? const [];
  final cuenta = <String, int>{};
  for (final a in animales) {
    final lote = a.loteId;
    if (lote == null || !a.enFinca.estado.esta) continue;
    cuenta[lote] = (cuenta[lote] ?? 0) + 1;
  }
  return cuenta;
});

/// "Letra grande" guardada en el celular.
final letraGrandeGuardadaProvider = StreamProvider<bool>((ref) async* {
  final db = ref.watch(baseLocalProvider);
  await db.leerYo();
  yield* (db.select(
    db.yo,
  )..where((y) => y.id.equals(1))).watchSingle().map((y) => y.letraGrande);
});

/// Guarda "Letra grande".
Future<void> guardarLetraGrande(BaseLocal db, {required bool activa}) =>
    db.cambiarYo(YoCompanion(letraGrande: Value(activa)));
