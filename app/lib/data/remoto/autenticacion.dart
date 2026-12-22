import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/domain.dart';

/// Quien entró: lo que la app necesita de la cuenta.
class UsuarioEntrado {
  const UsuarioEntrado({required this.id, required this.correo, this.nombre});

  final String id;
  final String correo;

  /// El nombre que dio Google, si entró con Google.
  final String? nombre;
}

/// Por qué no se pudo entrar. La pantalla elige las palabras.
enum MotivoError {
  sinSenal,

  /// Hubo conexión, pero el servidor no respondió a tiempo (5xx).
  servidorLento,
  codigoMalo,
  muchosIntentos,
  correoMalo,
  sinServidor,
  otro,
}

class ErrorDeEntrada implements Exception {
  const ErrorDeEntrada(this.motivo, [this.detalle]);

  final MotivoError motivo;

  /// El error original, para el registro (no se muestra).
  final Object? detalle;

  @override
  String toString() => 'ErrorDeEntrada($motivo, $detalle)';
}

/// Entrar con correo y código de 6 dígitos, o con Google.
abstract interface class Autenticacion {
  /// Manda el código al correo (crea la cuenta si no existe).
  Future<void> mandarCodigo(String correo);

  /// Revisa el código. Si está bien, la sesión queda abierta.
  Future<UsuarioEntrado> verificarCodigo(String correo, String codigo);

  /// Abre Google. Al volver, la sesión llega por [cambios].
  Future<void> entrarConGoogle();

  /// Quien tiene la sesión abierta cada vez que cambia (al abrir la app,
  /// al entrar, al volver de Google). `null` si no hay sesión.
  Stream<UsuarioEntrado?> cambios();

  Future<void> salir();
}

/// Sin claves del servidor (`app/.env` vacío): no se puede entrar.
class AutenticacionSinServidor implements Autenticacion {
  const AutenticacionSinServidor();

  static const _error = ErrorDeEntrada(MotivoError.sinServidor);

  @override
  Future<void> mandarCodigo(String correo) => Future.error(_error);

  @override
  Future<UsuarioEntrado> verificarCodigo(String correo, String codigo) =>
      Future.error(_error);

  @override
  Future<void> entrarConGoogle() => Future.error(_error);

  @override
  Stream<UsuarioEntrado?> cambios() => const Stream.empty();

  @override
  Future<void> salir() async {}
}

/// Supabase Auth.
class AutenticacionSupabase implements Autenticacion {
  AutenticacionSupabase(this._auth, {required this.volverA});

  final GoTrueClient _auth;

  /// A dónde vuelve Google: la web misma, o `bo.muuva.muuva://entrar` en
  /// el celular.
  final String volverA;

  @override
  Future<void> mandarCodigo(String correo) =>
      _traducir(() => _auth.signInWithOtp(email: limpiarCorreo(correo)));

  @override
  Future<UsuarioEntrado> verificarCodigo(String correo, String codigo) =>
      _traducir(() async {
        final respuesta = await _auth.verifyOTP(
          email: limpiarCorreo(correo),
          token: codigo,
          type: OtpType.email,
        );
        final usuario = respuesta.user;
        if (usuario == null) {
          throw const ErrorDeEntrada(MotivoError.codigoMalo);
        }
        return _desde(usuario);
      });

  @override
  Future<void> entrarConGoogle() => _traducir(
    () => _auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: volverA,
      authScreenLaunchMode: LaunchMode.externalApplication,
    ),
  );

  @override
  Stream<UsuarioEntrado?> cambios() => _auth.onAuthStateChange
      .where(
        (c) =>
            c.event == AuthChangeEvent.initialSession ||
            c.event == AuthChangeEvent.signedIn ||
            c.event == AuthChangeEvent.signedOut,
      )
      .map((c) => c.session == null ? null : _desde(c.session!.user));

  @override
  Future<void> salir() => _auth.signOut();

  static UsuarioEntrado _desde(User u) => UsuarioEntrado(
    id: u.id,
    correo: u.email ?? '',
    nombre:
        (u.userMetadata?['full_name'] ?? u.userMetadata?['name']) as String?,
  );

  static Future<T> _traducir<T>(Future<T> Function() hacer) async {
    try {
      return await hacer();
    } on ErrorDeEntrada {
      rethrow;
    } on AuthRetryableFetchException catch (e) {
      throw ErrorDeEntrada(motivoReintentable(e.statusCode), e);
    } on AuthException catch (e) {
      throw ErrorDeEntrada(motivoDe(e.code, e.statusCode, e.message), e);
    } on Object catch (e) {
      throw ErrorDeEntrada(
        _pareceSinSenal(e) ? MotivoError.sinSenal : MotivoError.otro,
        e,
      );
    }
  }

  /// Un error que se puede reintentar: sin respuesta es falta de señal; un
  /// 5xx es el servidor que tardó.
  static MotivoError motivoReintentable(String? estado) {
    final numero = int.tryParse(estado ?? '');
    return numero != null && numero >= 500
        ? MotivoError.servidorLento
        : MotivoError.sinSenal;
  }

  /// El motivo de un error de Supabase Auth.
  static MotivoError motivoDe(String? codigo, String? estado, String mensaje) {
    final c = codigo ?? '';
    final m = mensaje.toLowerCase();
    if (c == 'otp_expired' || m.contains('token has expired or is invalid')) {
      return MotivoError.codigoMalo;
    }
    if (c.contains('rate_limit') || estado == '429') {
      return MotivoError.muchosIntentos;
    }
    if (c == 'email_address_invalid' || c == 'validation_failed') {
      return MotivoError.correoMalo;
    }
    return MotivoError.otro;
  }

  static bool _pareceSinSenal(Object e) {
    final t = e.toString();
    return t.contains('SocketException') ||
        t.contains('ClientException') ||
        t.contains('Failed to fetch') ||
        t.contains('TimeoutException');
  }
}
