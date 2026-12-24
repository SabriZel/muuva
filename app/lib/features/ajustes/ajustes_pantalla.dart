import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/letra_grande.dart';
import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/ajustes_proveedores.dart';
import '../../data/proveedores.dart';
import '../../data/sync/sincronizacion.dart';
import '../../domain/domain.dart';
import '../guardado/comun_guardado.dart';
import 'comun_ajustes.dart';

/// Ajustes de la fase 1: la finca, marcas, lotes, categorías, equipo,
/// Letra grande, lo guardado y cerrar sesión. Lo demás dice "Pronto".
class AjustesPantalla extends ConsumerWidget {
  const AjustesPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finca = ref.watch(fincaActivaProvider).value;
    final rol = ref.watch(rolProvider);
    final marcas = ref.watch(marcasProvider).value ?? const [];
    final lotes = ref.watch(lotesProvider).value ?? const [];
    final equipo = ref.watch(equipoProvider).value ?? const [];
    final letraGrande = ref.watch(letraGrandeProvider);
    final guardado = guardadoDeLaApp(ref.watch(estadoDeGuardadoProvider));
    final esDueno = rol?.cambiaLaFinca ?? false;

    return PantallaAjustes(
      titulo: TextosAjustes.titulo,
      volverA: Rutas.inicio,
      textoVolver: TextosAjustes.volverInicio,
      children: [
        GrupoAjustes(
          titulo: TextosAjustes.miFinca,
          children: [
            FilaAjuste(
              titulo: TextosAjustes.nombreFinca,
              icono: LucideIcons.house,
              color: MuuvaColores.primario,
              detalle: finca?.nombre,
              onTap: esDueno && finca != null
                  ? () => abrirHoja<void>(context, _NombreFinca(finca: finca))
                  : null,
            ),
            FilaAjuste(
              titulo: TextosAjustes.marcas,
              icono: LucideIcons.tag,
              color: const Color(0xFF8A5A00),
              valor: '${marcas.length}',
              onTap: () => context.push(Rutas.ajustesMarcas),
            ),
            FilaAjuste(
              titulo: TextosAjustes.lotes,
              icono: LucideIcons.layoutGrid,
              color: MuuvaColores.numeroTerneros,
              valor: TextosAjustes.lotesCuantos(lotes.length),
              onTap: () => context.push(Rutas.ajustesLotes),
            ),
            FilaAjuste(
              titulo: TextosAjustes.categorias,
              icono: LucideIcons.ruler,
              color: MuuvaColores.numeroToros,
              detalle: finca == null
                  ? null
                  : TextosAjustes.destete(finca.edadDesteteMeses),
              onTap: () => context.push(Rutas.ajustesCategorias),
            ),
            FilaAjuste(
              titulo: TextosAjustes.equipo,
              icono: LucideIcons.users,
              color: MuuvaColores.numeroVacas,
              valor: '${equipo.length}',
              onTap: () => context.push(Rutas.ajustesEquipo),
            ),
          ],
        ),
        GrupoAjustes(
          titulo: TextosAjustes.paraLeer,
          children: [
            FilaInterruptor(
              titulo: TextosAjustes.letraGrande,
              icono: LucideIcons.type,
              color: MuuvaColores.numeroToros,
              detalle: TextosAjustes.letraGrandeDetalle,
              valor: letraGrande,
              onChanged: (v) {
                ref.read(letraGrandeProvider.notifier).cambiar(activa: v);
                guardarLetraGrande(ref.read(baseLocalProvider), activa: v);
              },
            ),
          ],
        ),
        GrupoAjustes(
          titulo: TextosAjustes.datos,
          children: [
            FilaAjuste(
              titulo: TextosAjustes.loGuardado,
              icono: LucideIcons.refreshCw,
              color: const Color(0xFF1B7F8C),
              detalle: textoDeGuardado(guardado),
              onTap: () => context.push(Rutas.guardado),
            ),
            const FilaAjuste(
              titulo: TextosAjustes.papeles,
              icono: LucideIcons.fileText,
              color: MuuvaColores.numeroVacas,
              pronto: true,
            ),
            const FilaAjuste(
              titulo: TextosAjustes.excel,
              icono: LucideIcons.download,
              color: MuuvaColores.textoSecundario,
              pronto: true,
            ),
          ],
        ),
        const GrupoAjustes(
          titulo: TextosAjustes.avisos,
          children: [
            FilaAjuste(
              titulo: TextosAjustes.recordatorios,
              icono: LucideIcons.bell,
              color: Color(0xFFC2185B),
              pronto: true,
            ),
            FilaAjuste(
              titulo: TextosAjustes.whatsapp,
              icono: LucideIcons.messageCircle,
              color: MuuvaColores.primario,
              pronto: true,
            ),
          ],
        ),
        GrupoAjustes(
          children: [
            FilaAjuste(
              titulo: TextosAjustes.cerrarSesion,
              icono: LucideIcons.logOut,
              peligro: true,
              onTap: () => _salir(context, ref),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _salir(BuildContext context, WidgetRef ref) async {
    final pendientes = ref.read(colaProvider).value?.porSubir ?? 0;
    final hayServidor = ref.read(servidorSyncProvider) != null;
    final eleccion = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(TextosAjustes.cerrarSesion),
        content: Text(
          pendientes > 0
              ? TextosAjustes.salirConPendientes(pendientes)
              : TextosAjustes.salirSeguro,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(TextosAjustes.cancelar),
          ),
          if (pendientes > 0 && hayServidor)
            TextButton(
              onPressed: () => Navigator.pop(context, 'subir'),
              child: const Text(TextosAjustes.subirPrimero),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'salir'),
            child: Text(
              pendientes > 0
                  ? TextosAjustes.salirIgual
                  : TextosAjustes.cerrarSesion,
            ),
          ),
        ],
      ),
    );
    if (eleccion == 'subir') {
      await ref.read(sincronizacionProvider.notifier).subirAhora();
      return;
    }
    if (eleccion == 'salir') {
      await ref.read(entradaRepositorioProvider).salir();
    }
  }
}

class _NombreFinca extends ConsumerStatefulWidget {
  const _NombreFinca({required this.finca});

  final Finca finca;

  @override
  ConsumerState<_NombreFinca> createState() => _NombreFincaState();
}

class _NombreFincaState extends ConsumerState<_NombreFinca> {
  late final _nombre = TextEditingController(text: widget.finca.nombre);
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      setState(() => _error = 'Escribe el nombre de la finca.');
      return;
    }
    final ok = await guardarConAviso(
      context,
      () => ref
          .read(fincasRepositorioProvider)
          .cambiarFinca(widget.finca.con(nombre: nombre)),
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloHoja(TextosAjustes.nombreFinca),
        Campo(
          etiqueta: TextosAjustes.nombreFinca,
          controller: _nombre,
          error: _error,
          autofocus: true,
          alEnviar: (_) => _guardar(),
        ),
        const SizedBox(height: MuuvaMedidas.e20),
        BotonPrincipal(texto: TextosAjustes.guardar, onPressed: _guardar),
      ],
    );
  }
}
