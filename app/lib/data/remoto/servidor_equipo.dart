import 'package:supabase_flutter/supabase_flutter.dart';

import '../sync/servidor_sync.dart';

/// Lo del equipo que se hace directo en el servidor (necesita internet):
/// invitar, retirar una invitación y quitar acceso.
abstract interface class ServidorEquipo {
  /// Crea la invitación y devuelve la fila guardada.
  Future<FilaServidor> invitar({
    required String id,
    required String fincaId,
    required String correo,
    required String rol,
  });

  /// Retira una invitación que nadie aceptó.
  Future<FilaServidor> retirarInvitacion(String id);

  /// Le quita el acceso a [usuarioId] en [fincaId].
  Future<FilaServidor> quitarAcceso({
    required String fincaId,
    required String usuarioId,
  });
}

class ServidorEquipoSupabase implements ServidorEquipo {
  ServidorEquipoSupabase(this._cliente);

  final SupabaseClient _cliente;

  Future<FilaServidor> _hablar(Future<FilaServidor> Function() pedido) async {
    try {
      return await pedido();
    } on PostgrestException catch (e) {
      // Sin filas: la política no dejó (no es dueño, o ya no existe).
      if (e.code == 'PGRST116') {
        throw RechazoDelServidor(codigo: '42501', detalle: e.message);
      }
      if (esRechazo(e.code)) {
        throw RechazoDelServidor(codigo: e.code, detalle: e.message);
      }
      throw ErrorDeRed('${e.code}: ${e.message}');
    } on Object catch (e) {
      throw ErrorDeRed('$e');
    }
  }

  @override
  Future<FilaServidor> invitar({
    required String id,
    required String fincaId,
    required String correo,
    required String rol,
  }) => _hablar(
    () => _cliente
        .from('invitaciones')
        .insert({
          'id': id,
          'finca_id': fincaId,
          'correo': correo,
          'rol': rol,
          'creado_por': _cliente.auth.currentUser?.id,
        })
        .select()
        .single(),
  );

  @override
  Future<FilaServidor> retirarInvitacion(String id) => _hablar(
    () => _cliente
        .from('invitaciones')
        .update({'anulada_en': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .select()
        .single(),
  );

  @override
  Future<FilaServidor> quitarAcceso({
    required String fincaId,
    required String usuarioId,
  }) => _hablar(
    () => _cliente
        .from('usuarios_finca')
        .update({'activo': false})
        .eq('finca_id', fincaId)
        .eq('usuario_id', usuarioId)
        .select()
        .single(),
  );
}
