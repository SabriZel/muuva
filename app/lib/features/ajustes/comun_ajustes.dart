import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/proveedores.dart';
import '../../data/repositorios/repositorio.dart';
import '../../data/sync/sincronizador.dart';

/// Las palabras de Ajustes.
abstract final class TextosAjustes {
  static const titulo = 'Ajustes';
  static const volver = 'Ajustes';
  static const volverInicio = 'Inicio';
  static const miFinca = 'MI FINCA';
  static const nombreFinca = 'Nombre de la finca';
  static const marcas = 'Marcas y dueños';
  static const lotes = 'Lotes y potreros';
  static const categorias = 'Categorías y edades';
  static const equipo = 'Equipo y permisos';
  static const paraLeer = 'PARA LEER MEJOR';
  static const letraGrande = 'Letra grande';
  static const letraGrandeDetalle = 'Todo se ve más grande en este celular.';
  static const datos = 'DATOS';
  static const loGuardado = 'Lo guardado';
  static const papeles = 'Papeles y reportes';
  static const excel = 'Descargar todo en Excel';
  static const avisos = 'AVISOS';
  static const recordatorios = 'Recordatorios';
  static const whatsapp = 'Avisos por WhatsApp';
  static const cerrarSesion = 'Cerrar sesión';
  static const guardar = 'Guardar';
  static const cancelar = 'Cancelar';
  static const soloVer = 'Esto lo cambia el dueño. Tú lo puedes ver.';
  static String lotesCuantos(int n) => n == 1 ? '1 lote' : '$n lotes';
  static String destete(int meses) => 'Destete a los $meses meses';
  static String salirConPendientes(int n) => n == 1
      ? 'Hay 1 cosa que todavía no subió. Si sales y entra otra persona en '
            'este celular, se pierde.'
      : 'Hay $n cosas que todavía no subieron. Si sales y entra otra persona '
            'en este celular, se pierden.';
  static const salirSeguro =
      '¿Cerrar la sesión? Lo guardado se queda en el celular si vuelves a '
      'entrar tú.';
  static const salirIgual = 'Salir igual';
  static const subirPrimero = 'Subir primero';
}

/// Pantalla de Ajustes: armazón, "‹ Volver", título y una columna de
/// 640 px como máximo.
class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({
    required this.titulo,
    required this.children,
    this.volverA = Rutas.ajustes,
    this.textoVolver = TextosAjustes.volver,
    this.detalle,
    super.key,
  });

  final String titulo;
  final String? detalle;
  final List<Widget> children;
  final String volverA;
  final String textoVolver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finca = ref.watch(fincaActivaProvider).value;
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );
    final margen = computadora
        ? MuuvaMedidas.margenComputadora
        : MuuvaMedidas.margenCelular;
    return ArmazonMuuva(
      actual: Destino.inicio,
      nombreFinca: finca?.nombre ?? 'Mi finca',
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                margen,
                computadora ? 20 : 12,
                margen,
                120,
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Transform.translate(
                    offset: const Offset(-8, 0),
                    child: BotonVolver(
                      anterior: textoVolver,
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(volverA),
                    ),
                  ),
                ),
                const SizedBox(height: MuuvaMedidas.e8),
                Text(titulo, style: MuuvaTexto.titulo),
                if (detalle != null) ...[
                  const SizedBox(height: MuuvaMedidas.e4),
                  Text(
                    detalle!,
                    style: MuuvaTexto.cuerpo.copyWith(
                      color: MuuvaColores.textoSecundario,
                    ),
                  ),
                ],
                const SizedBox(height: MuuvaMedidas.e20),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "MI FINCA" y una tarjeta blanca con sus filas.
class GrupoAjustes extends StatelessWidget {
  const GrupoAjustes({this.titulo, required this.children, super.key});

  final String? titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: MuuvaMedidas.e20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titulo != null)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                titulo!,
                style: MuuvaTexto.minimo.copyWith(
                  color: MuuvaColores.textoSecundario,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColoredBox(
              color: MuuvaColores.superficie,
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        indent: 16,
                        color: MuuvaColores.separador,
                      ),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Una fila: título, detalle opcional, valor a la derecha y flechita.
class FilaAjuste extends StatelessWidget {
  const FilaAjuste({
    required this.titulo,
    this.detalle,
    this.valor,
    this.onTap,
    this.pronto = false,
    this.icono,
    this.color,
    this.peligro = false,
    super.key,
  });

  final String titulo;
  final String? detalle;
  final String? valor;
  final VoidCallback? onTap;
  final bool pronto;
  final IconData? icono;

  /// Con color, el ícono va en un cuadradito de ese color (como el boceto).
  final Color? color;
  final bool peligro;

  @override
  Widget build(BuildContext context) {
    final activo = onTap != null && !pronto;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: activo ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                if (icono != null && color != null) ...[
                  IconoAjuste(icono: icono!, color: color!),
                  const SizedBox(width: 14),
                ] else if (icono != null) ...[
                  Icon(
                    icono,
                    size: 20,
                    color: peligro
                        ? Estado.problema.tinta
                        : MuuvaColores.textoSecundario,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: MuuvaTexto.cuerpo.copyWith(
                          fontWeight: FontWeight.w700,
                          color: peligro
                              ? Estado.problema.tinta
                              : pronto
                              ? MuuvaColores.textoSecundario
                              : MuuvaColores.texto,
                        ),
                      ),
                      if (detalle != null)
                        Text(
                          detalle!,
                          style: MuuvaTexto.detalle.copyWith(
                            color: MuuvaColores.textoSecundario,
                          ),
                        ),
                    ],
                  ),
                ),
                if (pronto)
                  const PildoraPronto()
                else if (valor != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 150),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(
                        valor!,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: MuuvaTexto.cuerpo.copyWith(
                          color: MuuvaColores.textoSecundario,
                        ),
                      ),
                    ),
                  ),
                if (activo) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: MuuvaColores.textoTerciario,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Una fila con interruptor.
class FilaInterruptor extends StatelessWidget {
  const FilaInterruptor({
    required this.titulo,
    required this.valor,
    required this.onChanged,
    this.detalle,
    this.icono,
    this.color,
    super.key,
  });

  final String titulo;
  final String? detalle;
  final bool valor;
  final ValueChanged<bool>? onChanged;
  final IconData? icono;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            if (icono != null && color != null) ...[
              IconoAjuste(icono: icono!, color: color!),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: MuuvaTexto.cuerpo.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (detalle != null)
                    Text(
                      detalle!,
                      style: MuuvaTexto.detalle.copyWith(
                        color: MuuvaColores.textoSecundario,
                      ),
                    ),
                ],
              ),
            ),
            Switch(
              value: valor,
              activeThumbColor: Colors.white,
              activeTrackColor: MuuvaColores.puntoBien,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: MuuvaColores.deshabilitado,
              trackOutlineColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

/// El cuadradito de color con el ícono de una fila.
class IconoAjuste extends StatelessWidget {
  const IconoAjuste({required this.icono, required this.color, super.key});

  final IconData icono;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(icono, size: 19, color: color),
    );
  }
}

/// Abre una hoja desde abajo (en computadora, un cuadro centrado).
Future<T?> abrirHoja<T>(BuildContext context, Widget hijo) {
  final computadora = MuuvaMedidas.esComputadora(
    MediaQuery.sizeOf(context).width,
  );
  if (computadora) {
    return showDialog<T>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: MuuvaColores.fondo,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: hijo,
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: MuuvaColores.fondo,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: hijo,
      ),
    ),
  );
}

/// Título de una hoja.
class TituloHoja extends StatelessWidget {
  const TituloHoja(this.texto, {this.detalle, super.key});

  final String texto;
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: MuuvaMedidas.e16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texto, style: MuuvaTexto.subtitulo),
          if (detalle != null) ...[
            const SizedBox(height: 4),
            Text(
              detalle!,
              style: MuuvaTexto.detalle.copyWith(
                color: MuuvaColores.textoSecundario,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Guarda con [accion] y, si la regla no deja, muestra el mensaje. Devuelve
/// si se guardó.
Future<bool> guardarConAviso(
  BuildContext context,
  Future<void> Function() accion, {
  String? listo,
}) async {
  final mensajero = ScaffoldMessenger.of(context);
  try {
    await accion();
    if (listo != null) {
      (mensajero..removeCurrentSnackBar()).showSnackBar(
        SnackBar(content: Text(listo)),
      );
    }
    return true;
  } on NoSePuedeGuardar catch (e) {
    (mensajero..removeCurrentSnackBar()).showSnackBar(
      SnackBar(content: Text(e.mensaje)),
    );
  } on NoSeResuelve catch (e) {
    (mensajero..removeCurrentSnackBar()).showSnackBar(
      SnackBar(content: Text(e.mensaje)),
    );
  }
  return false;
}
