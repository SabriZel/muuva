/// Claves que llegan al compilar con `--dart-define-from-file=.env`.
///
/// Solo la URL del proyecto y la clave `anon` (pública) de Supabase.
/// La clave `service_role` nunca va en la app.
abstract final class Config {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// `false` mientras no haya claves: la app igual funciona sin servidor,
  /// guardando todo en el celular.
  static bool get tieneServidor =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
