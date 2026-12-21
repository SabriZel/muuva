import 'package:supabase_flutter/supabase_flutter.dart';

/// Filas del servidor (`snake_case`, como las devuelve la API) de las fincas
/// donde la persona es miembro.
class FincasDelServidor {
  const FincasDelServidor({
    this.fincas = const [],
    this.usuariosFinca = const [],
    this.marcas = const [],
    this.lotes = const [],
  });

  final List<Map<String, dynamic>> fincas;
  final List<Map<String, dynamic>> usuariosFinca;
  final List<Map<String, dynamic>> marcas;
  final List<Map<String, dynamic>> lotes;
}

/// Lo que se pide al servidor al entrar. Los animales y eventos llegan con
/// la sincronización (Parte 12).
abstract interface class ServidorFincas {
  /// Acepta las invitaciones pendientes para el correo de la sesión y
  /// devuelve los ids de esas fincas.
  Future<List<String>> aceptarInvitaciones();

  /// Fincas, equipo, marcas y lotes que la persona puede ver (RLS decide).
  Future<FincasDelServidor> bajarMisFincas();
}

class ServidorFincasSupabase implements ServidorFincas {
  ServidorFincasSupabase(this._cliente);

  final SupabaseClient _cliente;

  @override
  Future<List<String>> aceptarInvitaciones() async {
    final filas = await _cliente.rpc<List<dynamic>>('aceptar_invitaciones');
    // `setof uuid` llega como lista de textos (o de filas de una columna).
    return [
      for (final f in filas)
        f is Map ? f.values.first.toString() : f.toString(),
    ];
  }

  @override
  Future<FincasDelServidor> bajarMisFincas() async {
    final resultados = await Future.wait([
      _cliente.from('fincas').select(),
      _cliente.from('usuarios_finca').select(),
      _cliente.from('marcas').select(),
      _cliente.from('lotes').select(),
    ]);
    return FincasDelServidor(
      fincas: resultados[0],
      usuariosFinca: resultados[1],
      marcas: resultados[2],
      lotes: resultados[3],
    );
  }
}
