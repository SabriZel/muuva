import 'package:uuid/uuid.dart';

import '../local/base_local.dart';

/// Lo que comparten los repositorios: la base, el reloj, cómo crear ids y
/// quién está anotando.
abstract class Repositorio {
  Repositorio(this.db, {DateTime Function()? ahora, String Function()? nuevoId})
    : ahora = ahora ?? (() => DateTime.now().toUtc()),
      nuevoId = nuevoId ?? (() => const Uuid().v4());

  final BaseLocal db;

  /// Momento actual en UTC (las pruebas lo fijan).
  final DateTime Function() ahora;

  /// Un UUID v4 nuevo.
  final String Function() nuevoId;

  /// Quién usa este celular y qué celular es.
  Future<({String usuarioId, String dispositivoId})> quien() async {
    final yo = await db.leerYo();
    final usuario = yo.usuarioId;
    if (usuario == null) {
      throw StateError('Todavía nadie entró en este celular.');
    }
    return (usuarioId: usuario, dispositivoId: yo.dispositivoId);
  }
}

/// Se intentó guardar algo que la regla no permite. [mensaje] está en
/// palabras simples para mostrarlo tal cual.
class NoSePuedeGuardar implements Exception {
  const NoSePuedeGuardar(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}
