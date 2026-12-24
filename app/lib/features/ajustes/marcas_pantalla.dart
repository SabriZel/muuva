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

abstract final class TextosMarcas {
  static const detalle = 'El dueño de cada animal sale de su marca.';
  static const agregar = 'Agregar dueño';
  static const nueva = 'Nuevo dueño';
  static const editar = 'Cambiar marca';
  static const sigla = 'Sigla de la marca';
  static const siglaAyuda = 'Hasta 4 letras, como se ve en el fierro: EZ';
  static const dueno = 'Nombre del dueño';
  static const tieneFierro = 'Tiene fierro';
  static const tieneFierroDetalle =
      'Apágalo si este dueño no tiene fierro propio: la sigla solo sirve para '
      'mostrar y no pide marcar a los animales.';
  static const conFierro = 'Tiene fierro';
  static const sinFierro = 'Sin fierro: la sigla solo se muestra';
  static const listo = 'Se guardó.';
}

/// Marcas y dueños: la sigla, el dueño y si tiene fierro.
class MarcasPantalla extends ConsumerWidget {
  const MarcasPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marcas = ref.watch(marcasProvider).value ?? const <Marca>[];
    final puede = ref.watch(rolProvider)?.manejaLotesYMarcas ?? false;
    return PantallaAjustes(
      titulo: TextosAjustes.marcas,
      detalle: TextosMarcas.detalle,
      children: [
        GrupoAjustes(
          children: [
            for (final m in marcas)
              FilaAjuste(
                titulo: '${m.sigla} · ${m.duenoNombre}',
                detalle: m.conFierro
                    ? TextosMarcas.conFierro
                    : TextosMarcas.sinFierro,
                onTap: puede
                    ? () => abrirHoja<void>(
                        context,
                        HojaMarca(marcas: marcas, marca: m),
                      )
                    : null,
              ),
          ],
        ),
        if (puede)
          BotonSecundario(
            texto: TextosMarcas.agregar,
            icono: LucideIcons.plus,
            onPressed: () =>
                abrirHoja<void>(context, HojaMarca(marcas: marcas)),
          )
        else
          Text(
            TextosAjustes.soloVer,
            style: MuuvaTexto.detalle.copyWith(
              color: MuuvaColores.textoSecundario,
            ),
          ),
      ],
    );
  }
}

/// Agregar o cambiar una marca.
class HojaMarca extends ConsumerStatefulWidget {
  const HojaMarca({required this.marcas, this.marca, super.key});

  final List<Marca> marcas;
  final Marca? marca;

  @override
  ConsumerState<HojaMarca> createState() => _HojaMarcaState();
}

class _HojaMarcaState extends ConsumerState<HojaMarca> {
  late final _sigla = TextEditingController(text: widget.marca?.sigla);
  late final _dueno = TextEditingController(text: widget.marca?.duenoNombre);
  late bool _conFierro = widget.marca?.conFierro ?? true;
  String? _error;

  @override
  void dispose() {
    _sigla.dispose();
    _dueno.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final error = revisarMarca(
      sigla: _sigla.text,
      dueno: _dueno.text,
      marcas: widget.marcas,
      excepto: widget.marca?.id,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final finca = ref.read(fincaActivaProvider).value;
    if (finca == null) return;
    final repo = ref.read(fincasRepositorioProvider);
    final marca = widget.marca;
    final ok = await guardarConAviso(
      context,
      () => marca == null
          ? repo.agregarMarca(
              fincaId: finca.id,
              sigla: _sigla.text,
              duenoNombre: _dueno.text,
              conFierro: _conFierro,
            )
          : repo.editarMarca(
              marca.con(
                sigla: _sigla.text,
                duenoNombre: _dueno.text,
                conFierro: _conFierro,
              ),
            ),
      listo: TextosMarcas.listo,
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloHoja(
          widget.marca == null ? TextosMarcas.nueva : TextosMarcas.editar,
        ),
        Campo(
          etiqueta: TextosMarcas.sigla,
          ayuda: TextosMarcas.siglaAyuda,
          controller: _sigla,
          obligatorio: true,
          autofocus: widget.marca == null,
          error: _error != null && !_error!.contains('dueño') ? _error : null,
        ),
        const SizedBox(height: MuuvaMedidas.e16),
        Campo(
          etiqueta: TextosMarcas.dueno,
          controller: _dueno,
          obligatorio: true,
          error: _error != null && _error!.contains('dueño') ? _error : null,
        ),
        const SizedBox(height: MuuvaMedidas.e16),
        GrupoAjustes(
          children: [
            FilaInterruptor(
              titulo: TextosMarcas.tieneFierro,
              detalle: TextosMarcas.tieneFierroDetalle,
              valor: _conFierro,
              onChanged: (v) => setState(() => _conFierro = v),
            ),
          ],
        ),
        BotonPrincipal(texto: TextosAjustes.guardar, onPressed: _guardar),
      ],
    );
  }
}
