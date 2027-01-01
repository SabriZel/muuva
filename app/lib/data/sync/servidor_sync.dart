import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/domain.dart';

typedef FilaServidor = Map<String, dynamic>;

/// No se pudo hablar con el servidor (sin señal, se cortó, tardó
/// demasiado): se reintenta más tarde y no se marca ninguna fila.
class ErrorDeRed implements Exception {
  const ErrorDeRed(this.detalle);
  final String detalle;

  @override
  String toString() => 'Error de red: $detalle';
}

/// El servidor recibió la fila y no la aceptó (permisos, un dato que no
/// sirve, una identificación repetida): se marca y no bloquea al resto.
class RechazoDelServidor implements Exception {
  const RechazoDelServidor({this.codigo, required this.detalle});

  /// Código de Postgres ('23505', '42501'…), si vino.
  final String? codigo;
  final String detalle;

  @override
  String toString() => 'Rechazo ($codigo): $detalle';
}

/// El dueño le quitó a esta persona el acceso a la finca.
class SinAcceso implements Exception {
  const SinAcceso(this.fincaId);
  final String fincaId;

  @override
  String toString() => 'Sin acceso a la finca $fincaId';
}

/// Lo que el sincronizador le pide al servidor. Hay una versión con
/// Supabase y otra de mentira para las pruebas.
abstract interface class ServidorSync {
  /// Sube [filas] de [tabla]. Las que solo se agregan ignoran duplicados;
  /// las editables actualizan (el servidor deja ganar al más nuevo).
  Future<void> subir(String tabla, List<Map<String, Object?>> filas);

  /// Hasta [limite] filas de [tabla] de la finca con `seq` mayor que
  /// [desde], ordenadas por `seq`.
  Future<List<FilaServidor>> bajar(
    String tabla, {
    required String fincaId,
    required int desde,
    int limite = tamanoPagina,
  });

  /// Si la persona que entró sigue en el equipo de la finca. Sin esto no se
  /// nota que le quitaron el acceso: el servidor solo deja de mandar filas.
  Future<bool> tengoAcceso(String fincaId);

  /// Los perfiles que la persona puede ver (el suyo y los de su equipo).
  Future<List<FilaServidor>> bajarPerfiles();

  /// Cuántas filas de [tabla] tiene la finca (para "120 de 225").
  Future<int> contar(String tabla, {required String fincaId});

  /// Sube una foto al bucket `fotos`. Si ya estaba, no es error.
  Future<void> subirFoto(String ruta, Uint8List bytes);

  /// Baja una foto del bucket `fotos`.
  /// El animal de la finca con esa marca y número, o `null` si no hay.
  Future<FilaServidor?> buscarAnimal({
    required String fincaId,
    required String marcaId,
    required String numero,
  });

  Future<Uint8List> bajarFoto(String ruta);
}

/// Códigos de Postgres que quieren decir "esta fila no sirve": clase 22
/// (dato inválido), 23 (regla de la tabla), 42501 (sin permiso) y P0001
/// (un trigger que la rechazó).
bool esRechazo(String? codigo) =>
    codigo != null &&
    (codigo.startsWith('22') ||
        codigo.startsWith('23') ||
        codigo == '42501' ||
        codigo == 'P0001');

class ServidorSyncSupabase implements ServidorSync {
  ServidorSyncSupabase(this._cliente);

  final SupabaseClient _cliente;

  static const _bucket = 'fotos';

  Future<T> _hablar<T>(Future<T> Function() pedido) async {
    try {
      return await pedido();
    } on PostgrestException catch (e) {
      if (esRechazo(e.code)) {
        throw RechazoDelServidor(codigo: e.code, detalle: e.message);
      }
      throw ErrorDeRed('${e.code}: ${e.message}');
    } on RechazoDelServidor {
      rethrow;
    } on Object catch (e) {
      // Sin conexión, tiempo agotado, sesión que no se pudo renovar…
      throw ErrorDeRed('$e');
    }
  }

  @override
  Future<void> subir(String tabla, List<Map<String, Object?>> filas) => _hablar(
    () => _cliente
        .from(tabla)
        .upsert(
          filas,
          onConflict: columnaId(tabla),
          ignoreDuplicates: tablasSoloAgregar.contains(tabla),
        ),
  );

  @override
  Future<List<FilaServidor>> bajar(
    String tabla, {
    required String fincaId,
    required int desde,
    int limite = tamanoPagina,
  }) => _hablar(
    () => _cliente
        .from(tabla)
        .select()
        .eq(tabla == 'fincas' ? 'id' : 'finca_id', fincaId)
        .gt('seq', desde)
        .order('seq')
        .limit(limite),
  );

  @override
  Future<bool> tengoAcceso(String fincaId) => _hablar(() async {
    final yo = _cliente.auth.currentUser?.id;
    if (yo == null) throw const ErrorDeRed('sin sesión');
    final filas = await _cliente
        .from('usuarios_finca')
        .select('usuario_id')
        .eq('finca_id', fincaId)
        .eq('usuario_id', yo)
        .eq('activo', true);
    return filas.isNotEmpty;
  });

  @override
  Future<List<FilaServidor>> bajarPerfiles() =>
      _hablar(() => _cliente.from('perfiles').select());

  @override
  Future<int> contar(String tabla, {required String fincaId}) =>
      _hablar(() => _cliente.from(tabla).count().eq('finca_id', fincaId));

  @override
  Future<void> subirFoto(String ruta, Uint8List bytes) async {
    try {
      await _cliente.storage
          .from(_bucket)
          .uploadBinary(
            ruta,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
    } on StorageException catch (e) {
      // Ya estaba (un envío anterior llegó y se cortó la respuesta).
      if (e.statusCode == '409' || e.error == 'Duplicate') return;
      if (e.statusCode == '400' || e.statusCode == '403') {
        throw RechazoDelServidor(codigo: '42501', detalle: e.message);
      }
      throw ErrorDeRed('foto: ${e.statusCode} ${e.message}');
    } on Object catch (e) {
      throw ErrorDeRed('foto: $e');
    }
  }

  @override
  Future<FilaServidor?> buscarAnimal({
    required String fincaId,
    required String marcaId,
    required String numero,
  }) => _hablar(
    () => _cliente
        .from('animales')
        .select()
        .eq('finca_id', fincaId)
        .eq('marca_id', marcaId)
        .eq('numero', numero)
        .maybeSingle(),
  );

  @override
  Future<Uint8List> bajarFoto(String ruta) async {
    try {
      return await _cliente.storage.from(_bucket).download(ruta);
    } on Object catch (e) {
      throw ErrorDeRed('foto: $e');
    }
  }
}

/// Sin claves en `app/.env`: no hay servidor y nada sube ni baja.
class SinServidorSync implements ServidorSync {
  const SinServidorSync();

  static Never _nada() => throw const ErrorDeRed('sin servidor');

  @override
  Future<void> subir(String tabla, List<FilaServidor> filas) async => _nada();

  @override
  Future<List<FilaServidor>> bajar(
    String tabla, {
    required String fincaId,
    required int desde,
    int limite = tamanoPagina,
  }) async => _nada();

  @override
  Future<bool> tengoAcceso(String fincaId) async => _nada();

  @override
  Future<List<FilaServidor>> bajarPerfiles() async => _nada();

  @override
  Future<int> contar(String tabla, {required String fincaId}) async => _nada();

  @override
  Future<void> subirFoto(String ruta, Uint8List bytes) async => _nada();

  @override
  Future<FilaServidor?> buscarAnimal({
    required String fincaId,
    required String marcaId,
    required String numero,
  }) async => _nada();

  @override
  Future<Uint8List> bajarFoto(String ruta) async => _nada();
}
