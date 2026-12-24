import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/ajustes_proveedores.dart';
import '../../data/proveedores.dart';
import '../../domain/domain.dart';
import 'comun_ajustes.dart';

abstract final class TextosLotes {
  static const detalle =
      'En esta etapa un lote es un grupo de animales. Los potreros llegan '
      'más adelante.';
  static const agregar = 'Lote';
  static const nuevo = 'Nuevo lote';
  static const nombre = 'Nombre del lote';
  static const paraQue = 'Para qué es (opcional)';
  static const cambiarNombre = 'Cambiar nombre';
  static const verAnimales = 'Ver sus animales';
  static const moverATodos = 'Mover a todos';
  static const moverDetalle = 'Pasa todos los animales de este lote a otro.';
  static const archivar = 'Archivar';
  static const archivarDetalle =
      'Deja de aparecer en las listas. La historia de los animales sigue '
      'diciendo por dónde pasaron.';
  static String aDonde(String lote) => '¿A qué lote van los de $lote?';
  static String movidos(int n, String lote) => n == 1
      ? 'Se movió 1 animal a $lote.'
      : 'Se movieron $n animales a $lote.';
  static const archivado = 'Se archivó el lote.';
  static const listo = 'Se guardó.';
  static const sinOtro = 'Primero crea otro lote para moverlos ahí.';
  static const vacio = 'Este lote no tiene animales.';
}

/// Ajustes → Lotes y potreros.
class LotesPantalla extends ConsumerWidget {
  const LotesPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lotes = ref.watch(lotesProvider).value ?? const <Lote>[];
    final cuenta = ref.watch(animalesPorLoteProvider);
    final puede = ref.watch(rolProvider)?.manejaLotesYMarcas ?? false;
    return PantallaAjustes(
      titulo: TextosAjustes.lotes,
      detalle: TextosLotes.detalle,
      children: [
        GrupoAjustes(
          children: [
            for (final l in lotes)
              FilaAjuste(
                titulo: l.nombre,
                detalle: detalleDeLote(l, cuenta[l.id] ?? 0),
                onTap: () =>
                    abrirHoja<void>(context, HojaLote(lote: l, puede: puede)),
              ),
          ],
        ),
        if (puede)
          BotonSecundario(
            texto: TextosLotes.agregar,
            icono: LucideIcons.plus,
            onPressed: () => abrirHoja<void>(context, const HojaNombreLote()),
          )
        else
          Text(
            'Los lotes los cambian el dueño y el capataz.',
            style: MuuvaTexto.detalle.copyWith(
              color: MuuvaColores.textoSecundario,
            ),
          ),
      ],
    );
  }
}

/// Lo que se hace con un lote.
class HojaLote extends ConsumerWidget {
  const HojaLote({required this.lote, required this.puede, super.key});

  final Lote lote;
  final bool puede;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cuantos = ref.watch(animalesPorLoteProvider)[lote.id] ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloHoja(lote.nombre, detalle: detalleDeLote(lote, cuantos)),
        GrupoAjustes(
          children: [
            FilaAjuste(
              titulo: TextosLotes.verAnimales,
              icono: LucideIcons.list,
              onTap: () {
                Navigator.pop(context);
                context.go(Rutas.animalesDelLote(lote.id));
              },
            ),
            if (puede) ...[
              FilaAjuste(
                titulo: TextosLotes.cambiarNombre,
                icono: LucideIcons.pencil,
                onTap: () {
                  Navigator.pop(context);
                  abrirHoja<void>(context, HojaNombreLote(lote: lote));
                },
              ),
              FilaAjuste(
                titulo: TextosLotes.moverATodos,
                detalle: TextosLotes.moverDetalle,
                icono: LucideIcons.arrowRightLeft,
                onTap: cuantos == 0
                    ? null
                    : () {
                        Navigator.pop(context);
                        abrirHoja<void>(context, HojaMover(de: lote));
                      },
              ),
              FilaAjuste(
                titulo: TextosLotes.archivar,
                detalle: TextosLotes.archivarDetalle,
                icono: LucideIcons.archive,
                onTap: () => _archivar(context, ref, cuantos),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _archivar(
    BuildContext context,
    WidgetRef ref,
    int cuantos,
  ) async {
    final error = revisarArchivar(cuantos);
    final mensajero = ScaffoldMessenger.of(context);
    if (error != null) {
      (mensajero..removeCurrentSnackBar()).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    Navigator.pop(context);
    await ref
        .read(fincasRepositorioProvider)
        .editarLote(lote.con(activo: false));
    (mensajero..removeCurrentSnackBar()).showSnackBar(
      const SnackBar(content: Text(TextosLotes.archivado)),
    );
  }
}

/// Crear un lote o cambiarle el nombre y para qué es.
class HojaNombreLote extends ConsumerStatefulWidget {
  const HojaNombreLote({this.lote, super.key});

  final Lote? lote;

  @override
  ConsumerState<HojaNombreLote> createState() => _HojaNombreLoteState();
}

class _HojaNombreLoteState extends ConsumerState<HojaNombreLote> {
  late final _nombre = TextEditingController(text: widget.lote?.nombre);
  late ParaQueLote? _paraQue = widget.lote?.paraQue;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final lotes = ref.read(lotesProvider).value ?? const <Lote>[];
    final error = revisarNombreLote(
      _nombre.text,
      lotes,
      excepto: widget.lote?.id,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final finca = ref.read(fincaActivaProvider).value;
    if (finca == null) return;
    final repo = ref.read(fincasRepositorioProvider);
    final lote = widget.lote;
    final ok = await guardarConAviso(
      context,
      () => lote == null
          ? repo.agregarLote(
              fincaId: finca.id,
              nombre: _nombre.text,
              paraQue: _paraQue,
            )
          : repo.editarLote(
              lote.con(nombre: _nombre.text, paraQue: () => _paraQue),
            ),
      listo: TextosLotes.listo,
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloHoja(
          widget.lote == null ? TextosLotes.nuevo : TextosLotes.cambiarNombre,
        ),
        Campo(
          etiqueta: TextosLotes.nombre,
          controller: _nombre,
          obligatorio: true,
          autofocus: true,
          error: _error,
        ),
        const SizedBox(height: MuuvaMedidas.e16),
        const Text(TextosLotes.paraQue, style: MuuvaTexto.etiqueta),
        const SizedBox(height: MuuvaMedidas.e8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in ParaQueLote.values)
              ChipMuuva(
                texto: p.nombre,
                activo: _paraQue == p,
                onTap: () =>
                    setState(() => _paraQue = _paraQue == p ? null : p),
              ),
          ],
        ),
        const SizedBox(height: MuuvaMedidas.e24),
        BotonPrincipal(texto: TextosAjustes.guardar, onPressed: _guardar),
      ],
    );
  }
}

/// "Mover a todos": elige el lote al que van.
class HojaMover extends ConsumerStatefulWidget {
  const HojaMover({required this.de, super.key});

  final Lote de;

  @override
  ConsumerState<HojaMover> createState() => _HojaMoverState();
}

class _HojaMoverState extends ConsumerState<HojaMover> {
  Lote? _a;
  bool _moviendo = false;

  Future<void> _mover() async {
    final a = _a;
    final finca = ref.read(fincaActivaProvider).value;
    if (a == null || finca == null) return;
    final animales = (ref.read(animalesProvider).value ?? const [])
        .where((x) => x.loteId == widget.de.id && x.enFinca.estado.esta)
        .toList();
    if (animales.isEmpty) {
      Navigator.pop(context);
      return;
    }
    setState(() => _moviendo = true);
    final ok = await guardarConAviso(
      context,
      () => ref
          .read(eventosRepositorioProvider)
          .anotarEventos(
            fincaId: finca.id,
            fecha: ref.read(hoyProvider),
            loteId: widget.de.id,
            eventos: [
              for (final x in animales)
                EventoAnotado(x.id, DatosMovimiento(loteNuevoId: a.id)),
            ],
          ),
      listo: TextosLotes.movidos(animales.length, a.nombre),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _moviendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final otros = (ref.watch(lotesProvider).value ?? const <Lote>[])
        .where((l) => l.id != widget.de.id)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloHoja(TextosLotes.aDonde(widget.de.nombre)),
        if (otros.isEmpty)
          const Text(TextosLotes.sinOtro, style: MuuvaTexto.cuerpo)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final l in otros)
                ChipMuuva(
                  texto: l.nombre,
                  activo: _a?.id == l.id,
                  onTap: () => setState(() => _a = l),
                ),
            ],
          ),
        const SizedBox(height: MuuvaMedidas.e24),
        BotonPrincipal(
          texto: _a == null
              ? TextosLotes.moverATodos
              : '${TextosLotes.moverATodos} a ${_a!.nombre}',
          cargando: _moviendo,
          onPressed: _a == null ? null : _mover,
        ),
      ],
    );
  }
}
