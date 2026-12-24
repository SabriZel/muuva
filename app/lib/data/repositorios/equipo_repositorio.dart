import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../local/base_local.dart';
import '../remoto/desde_servidor.dart';
import '../remoto/servidor_equipo.dart';
import '../sync/servidor_sync.dart';
import 'repositorio.dart';

/// El equipo de una finca. Verlo funciona sin señal (baja con la
/// sincronización); invitar y quitar acceso necesitan internet.
class EquipoRepositorio extends Repositorio {
  EquipoRepositorio(super.db, {this.servidor, super.ahora, super.nuevoId});

  /// `null` sin servidor configurado.
  final ServidorEquipo? servidor;

  /// Quienes tienen acceso, los dueños primero.
  Stream<List<Miembro>> verEquipo(String fincaId) {
    final consulta =
        db.select(db.usuariosFinca).join([
          leftOuterJoin(
            db.perfiles,
            db.perfiles.id.equalsExp(db.usuariosFinca.usuarioId),
          ),
        ])..where(
          db.usuariosFinca.fincaId.equals(fincaId) &
              db.usuariosFinca.activo.equals(true),
        );
    return consulta.watch().map((filas) {
      final miembros = [
        for (final f in filas)
          if (RolFinca.desdeCodigo(f.readTable(db.usuariosFinca).rol)
              case final rol?)
            Miembro(
              usuarioId: f.readTable(db.usuariosFinca).usuarioId,
              nombre: _nombre(f.readTableOrNull(db.perfiles)),
              correo: f.readTableOrNull(db.perfiles)?.correo,
              rol: rol,
            ),
      ];
      return miembros..sort((a, b) {
        final r = a.rol.index.compareTo(b.rol.index);
        return r != 0 ? r : a.nombre.compareTo(b.nombre);
      });
    });
  }

  static String _nombre(PerfilGuardado? p) {
    final nombre = p?.nombre?.trim();
    if (nombre != null && nombre.isNotEmpty) return nombre;
    final correo = p?.correo;
    if (correo != null && correo.contains('@')) return correo.split('@').first;
    return 'Sin nombre';
  }

  /// Invitaciones que nadie aceptó ni se retiraron.
  Stream<List<InvitacionPendiente>> verInvitaciones(String fincaId) =>
      (db.select(db.invitaciones)
            ..where(
              (i) =>
                  i.fincaId.equals(fincaId) &
                  i.aceptadaEn.isNull() &
                  i.anuladaEn.isNull(),
            )
            ..orderBy([(i) => OrderingTerm(expression: i.creadoEn)]))
          .watch()
          .map(
            (filas) => [
              for (final f in filas)
                if (RolFinca.desdeCodigo(f.rol) case final rol?)
                  InvitacionPendiente(id: f.id, correo: f.correo, rol: rol),
            ],
          );

  ServidorEquipo _servidor() {
    final s = servidor;
    if (s == null) {
      throw const NoSePuedeGuardar(
        'Esta copia de Muuva no está conectada a un servidor: no se puede '
        'invitar.',
      );
    }
    return s;
  }

  /// Traduce lo que puede salir mal en palabras simples.
  Future<T> _hablar<T>(Future<T> Function() pedido) async {
    try {
      return await pedido();
    } on ErrorDeRed {
      throw const NoSePuedeGuardar(
        'Sin señal no se puede. Prueba de nuevo cuando haya internet.',
      );
    } on RechazoDelServidor catch (e) {
      throw NoSePuedeGuardar(switch (e.codigo) {
        '23514' => 'La finca tiene que tener al menos un dueño.',
        '42501' => 'Solo el dueño puede manejar el equipo.',
        _ => 'El servidor no lo aceptó. Prueba de nuevo.',
      });
    }
  }

  /// Invita a [correo] con [rol]. Cuando esa persona entre con ese correo,
  /// queda adentro de la finca.
  Future<void> invitar({
    required String fincaId,
    required String correo,
    required RolFinca rol,
  }) async {
    final s = _servidor();
    final fila = await _hablar(
      () => s.invitar(
        id: nuevoId(),
        fincaId: fincaId,
        correo: limpiarCorreo(correo),
        rol: rol.codigo,
      ),
    );
    await db
        .into(db.invitaciones)
        .insertOnConflictUpdate(invitacionDelServidor(fila));
  }

  /// Retira una invitación pendiente.
  Future<void> retirarInvitacion(String id) async {
    final s = _servidor();
    final fila = await _hablar(() => s.retirarInvitacion(id));
    await db
        .into(db.invitaciones)
        .insertOnConflictUpdate(invitacionDelServidor(fila));
  }

  /// Le quita el acceso a [usuarioId]: deja de ver la finca. Lo que anotó
  /// queda en la historia.
  Future<void> quitarAcceso({
    required String fincaId,
    required String usuarioId,
  }) async {
    final s = _servidor();
    final fila = await _hablar(
      () => s.quitarAcceso(fincaId: fincaId, usuarioId: usuarioId),
    );
    await db
        .into(db.usuariosFinca)
        .insertOnConflictUpdate(usuarioFincaDelServidor(fila));
  }
}
