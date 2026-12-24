import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/widgets/widgets.dart';
import '../../data/ajustes_proveedores.dart';
import '../../data/proveedores.dart';
import '../../domain/domain.dart';
import 'comun_ajustes.dart';

abstract final class TextosEquipo {
  static const detalle = 'Quién entra a esta finca y qué puede hacer cada uno.';
  static const quienes = 'EL EQUIPO';
  static const pendientes = 'INVITACIONES SIN ACEPTAR';
  static const invitar = 'Invitar a alguien';
  static const invitarDetalle =
      'Le llega el acceso a su correo: cuando entre a Muuva con ese correo, '
      'ya está en la finca. Hace falta internet.';
  static const correo = 'Correo';
  static const rol = 'Qué hace en la finca';
  static const mandar = 'Invitar';
  static const quitar = 'Quitar acceso';
  static const quePuede = 'QUÉ PUEDE HACER';
  static String quitarSeguro(String nombre) =>
      '¿Quitarle el acceso a $nombre? Deja de ver la finca. Lo que anotó queda '
      'en la historia.';
  static const retirar = 'Retirar invitación';
  static String invitado(String correo) =>
      'Listo. Cuando $correo entre a Muuva, ya está en la finca.';
  static const quitado = 'Se quitó el acceso.';
  static const retirada = 'Se retiró la invitación.';
  static const tu = ' (tú)';
  static const soloDueno = 'El equipo lo maneja el dueño.';
  static const cancelar = 'Cancelar';
}

/// Ajustes → Equipo y permisos.
class EquipoPantalla extends ConsumerWidget {
  const EquipoPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final equipo = ref.watch(equipoProvider).value ?? const <Miembro>[];
    final invitaciones =
        ref.watch(invitacionesProvider).value ?? const <InvitacionPendiente>[];
    final yo = ref.watch(miUsuarioProvider).value;
    final puede = ref.watch(rolProvider)?.manejaElEquipo ?? false;
    final duenos = equipo.where((m) => m.rol == RolFinca.dueno).length;

    return PantallaAjustes(
      titulo: TextosAjustes.equipo,
      detalle: TextosEquipo.detalle,
      children: [
        GrupoAjustes(
          titulo: TextosEquipo.quienes,
          children: [
            for (final m in equipo)
              _FilaMiembro(
                miembro: m,
                esYo: m.usuarioId == yo,
                onTap: () => abrirHoja<void>(
                  context,
                  _HojaMiembro(
                    miembro: m,
                    esYo: m.usuarioId == yo,
                    alQuitar:
                        puede &&
                            yo != null &&
                            revisarQuitar(
                                  quien: yo,
                                  a: m.usuarioId,
                                  rolDeA: m.rol,
                                  duenosActivos: duenos,
                                ) ==
                                null
                        ? () => _quitar(context, ref, m)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        if (invitaciones.isNotEmpty)
          GrupoAjustes(
            titulo: TextosEquipo.pendientes,
            children: [
              for (final i in invitaciones)
                FilaAjuste(
                  titulo: i.correo,
                  detalle: i.rol.nombre,
                  valor: puede ? TextosEquipo.retirar : null,
                  onTap: puede
                      ? () => guardarConAviso(
                          context,
                          () => ref
                              .read(equipoRepositorioProvider)
                              .retirarInvitacion(i.id),
                          listo: TextosEquipo.retirada,
                        )
                      : null,
                ),
            ],
          ),
        if (puede)
          BotonPrincipal(
            texto: TextosEquipo.invitar,
            icono: LucideIcons.userPlus,
            onPressed: () => abrirHoja<void>(
              context,
              HojaInvitar(
                correosDelEquipo: [
                  for (final m in equipo)
                    if (m.correo != null) m.correo!,
                ],
                invitados: [for (final i in invitaciones) i.correo],
              ),
            ),
          )
        else
          Text(
            TextosEquipo.soloDueno,
            style: MuuvaTexto.detalle.copyWith(
              color: MuuvaColores.textoSecundario,
            ),
          ),
      ],
    );
  }

  Future<void> _quitar(BuildContext context, WidgetRef ref, Miembro m) async {
    final finca = ref.read(fincaActivaProvider).value;
    if (finca == null) return;
    final si = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(TextosEquipo.quitar),
        content: Text(TextosEquipo.quitarSeguro(m.nombre)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(TextosEquipo.cancelar),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(TextosEquipo.quitar),
          ),
        ],
      ),
    );
    if (si != true || !context.mounted) return;
    await guardarConAviso(
      context,
      () => ref
          .read(equipoRepositorioProvider)
          .quitarAcceso(fincaId: finca.id, usuarioId: m.usuarioId),
      listo: TextosEquipo.quitado,
    );
  }
}

class _FilaMiembro extends StatelessWidget {
  const _FilaMiembro({
    required this.miembro,
    required this.esYo,
    required this.onTap,
  });

  final Miembro miembro;
  final bool esYo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              _Inicial(miembro.nombre),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${miembro.nombre}${esYo ? TextosEquipo.tu : ''}',
                      style: MuuvaTexto.cuerpo.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      miembro.rol.nombre,
                      style: MuuvaTexto.detalle.copyWith(
                        color: MuuvaColores.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: MuuvaColores.textoTerciario,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Inicial extends StatelessWidget {
  const _Inicial(this.nombre);

  final String nombre;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: Estado.informacion.fondo,
      child: Text(
        nombre.isEmpty ? '?' : nombre.characters.first.toUpperCase(),
        style: MuuvaTexto.cuerpo.copyWith(
          fontWeight: FontWeight.w800,
          color: Estado.informacion.tinta,
        ),
      ),
    );
  }
}

/// Qué puede hacer alguien del equipo y, para el dueño, "Quitar acceso".
class _HojaMiembro extends StatelessWidget {
  const _HojaMiembro({
    required this.miembro,
    required this.esYo,
    required this.alQuitar,
  });

  final Miembro miembro;
  final bool esYo;
  final VoidCallback? alQuitar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloHoja(
          '${miembro.nombre}${esYo ? TextosEquipo.tu : ''}',
          detalle: [miembro.rol.nombre, ?miembro.correo].join(' · '),
        ),
        GrupoAjustes(
          titulo: TextosEquipo.quePuede,
          children: [FilaAjuste(titulo: miembro.rol.puede)],
        ),
        if (alQuitar != null)
          GrupoAjustes(
            children: [
              FilaAjuste(
                titulo: TextosEquipo.quitar,
                icono: LucideIcons.userX,
                peligro: true,
                onTap: () {
                  Navigator.pop(context);
                  alQuitar!();
                },
              ),
            ],
          ),
      ],
    );
  }
}

/// Invitar por correo con un rol.
class HojaInvitar extends ConsumerStatefulWidget {
  const HojaInvitar({
    required this.correosDelEquipo,
    required this.invitados,
    super.key,
  });

  final List<String> correosDelEquipo;
  final List<String> invitados;

  @override
  ConsumerState<HojaInvitar> createState() => _HojaInvitarState();
}

class _HojaInvitarState extends ConsumerState<HojaInvitar> {
  final _correo = TextEditingController();
  RolFinca _rol = RolFinca.capataz;
  String? _error;
  bool _mandando = false;

  @override
  void dispose() {
    _correo.dispose();
    super.dispose();
  }

  Future<void> _invitar() async {
    final error = revisarInvitacion(
      correo: _correo.text,
      correosDelEquipo: widget.correosDelEquipo,
      invitados: widget.invitados,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final finca = ref.read(fincaActivaProvider).value;
    if (finca == null) return;
    setState(() {
      _error = null;
      _mandando = true;
    });
    final correo = limpiarCorreo(_correo.text);
    final ok = await guardarConAviso(
      context,
      () => ref
          .read(equipoRepositorioProvider)
          .invitar(fincaId: finca.id, correo: correo, rol: _rol),
      listo: TextosEquipo.invitado(correo),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _mandando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloHoja(
          TextosEquipo.invitar,
          detalle: TextosEquipo.invitarDetalle,
        ),
        Campo(
          etiqueta: TextosEquipo.correo,
          controller: _correo,
          obligatorio: true,
          autofocus: true,
          teclado: TextInputType.emailAddress,
          error: _error,
        ),
        const SizedBox(height: MuuvaMedidas.e16),
        const Text(TextosEquipo.rol, style: MuuvaTexto.etiqueta),
        const SizedBox(height: MuuvaMedidas.e8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in RolFinca.values)
              ChipMuuva(
                texto: r.nombre,
                activo: _rol == r,
                onTap: () => setState(() => _rol = r),
              ),
          ],
        ),
        const SizedBox(height: MuuvaMedidas.e8),
        Text(
          _rol.puede,
          style: MuuvaTexto.detalle.copyWith(
            color: MuuvaColores.textoSecundario,
          ),
        ),
        const SizedBox(height: MuuvaMedidas.e16),
        BotonPrincipal(
          texto: TextosEquipo.mandar,
          cargando: _mandando,
          onPressed: _invitar,
        ),
      ],
    );
  }
}
