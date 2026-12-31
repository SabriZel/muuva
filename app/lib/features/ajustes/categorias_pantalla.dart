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

abstract final class TextosCategorias {
  static const edades = 'EDADES';
  static const destete = 'Edad de destete';
  static const desteteDetalle =
      'Ternero pasa a torete y ternera a vaquilla. También avisa "para '
      'destetar".';
  static const adulta = 'Edad adulta';
  static const adultaDetalle =
      'Vaquilla para revisar y torete para decidir si es toro o novillo.';
  static const nombres = 'CÓMO LES DICEN EN LA FINCA';
  static const nombresDetalle =
      'Cambia solo el nombre que se ve. Las reglas siguen iguales. Vacío: el '
      'de Muuva.';
  static String meses(int n) => n == 1 ? '1 mes' : '$n meses';
  static const listo = 'Se guardó.';
  static const menos = 'Un mes menos';
  static const mas = 'Un mes más';
}

/// Ajustes → Categorías y edades: destete, edad adulta y cómo se llama cada
/// categoría en esta finca.
class CategoriasPantalla extends ConsumerStatefulWidget {
  const CategoriasPantalla({super.key});

  @override
  ConsumerState<CategoriasPantalla> createState() => _CategoriasPantallaState();
}

class _CategoriasPantallaState extends ConsumerState<CategoriasPantalla> {
  Finca? _de;
  int _destete = 8;
  int _adulta = 24;
  final _nombres = {
    for (final c in Categoria.values) c: TextEditingController(),
  };
  final _errores = <Categoria, String>{};
  String? _errorEdades;
  bool _guardando = false;

  @override
  void dispose() {
    for (final c in _nombres.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _cargar(Finca f) {
    if (_de?.id == f.id) return;
    _de = f;
    _destete = f.edadDesteteMeses;
    _adulta = f.edadAdultoMeses;
    for (final c in Categoria.values) {
      _nombres[c]!.text = f.nombresCategorias[c] ?? '';
    }
  }

  Future<void> _guardar(Finca f) async {
    final propios = {
      for (final c in Categoria.values)
        if (_nombres[c]!.text.trim().isNotEmpty) c: _nombres[c]!.text.trim(),
    };
    final errores = <Categoria, String>{
      for (final c in Categoria.values)
        c: ?revisarNombreCategoria(c, _nombres[c]!.text, propios),
    };
    final edades = revisarEdades(destete: _destete, adulto: _adulta);
    setState(() {
      _errores
        ..clear()
        ..addAll(errores);
      _errorEdades = edades;
    });
    if (errores.isNotEmpty || edades != null) return;
    setState(() => _guardando = true);
    await guardarConAviso(
      context,
      () => ref
          .read(fincasRepositorioProvider)
          .cambiarFinca(
            f.con(
              edadDesteteMeses: _destete,
              edadAdultoMeses: _adulta,
              nombresCategorias: propios,
            ),
          ),
      listo: TextosCategorias.listo,
    );
    if (mounted) setState(() => _guardando = false);
  }

  @override
  Widget build(BuildContext context) {
    final finca = ref.watch(fincaActivaProvider).value;
    final puede = ref.watch(rolProvider)?.cambiaLaFinca ?? false;
    if (finca != null) _cargar(finca);
    return PantallaAjustes(
      titulo: TextosAjustes.categorias,
      children: [
        GrupoAjustes(
          titulo: TextosCategorias.edades,
          children: [
            _Meses(
              titulo: TextosCategorias.destete,
              detalle: TextosCategorias.desteteDetalle,
              valor: _destete,
              alCambiar: puede ? (v) => setState(() => _destete = v) : null,
            ),
            _Meses(
              titulo: TextosCategorias.adulta,
              detalle: TextosCategorias.adultaDetalle,
              valor: _adulta,
              alCambiar: puede ? (v) => setState(() => _adulta = v) : null,
            ),
          ],
        ),
        if (_errorEdades != null)
          Padding(
            padding: const EdgeInsets.only(bottom: MuuvaMedidas.e16),
            child: Text(
              _errorEdades!,
              style: MuuvaTexto.detalle.copyWith(color: Estado.problema.tinta),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            TextosCategorias.nombres,
            style: MuuvaTexto.minimo.copyWith(
              color: MuuvaColores.textoSecundario,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            TextosCategorias.nombresDetalle,
            style: MuuvaTexto.detalle.copyWith(
              color: MuuvaColores.textoSecundario,
            ),
          ),
        ),
        for (final c in Categoria.values)
          Padding(
            padding: const EdgeInsets.only(bottom: MuuvaMedidas.e12),
            child: puede
                ? Campo(
                    etiqueta: c.nombre,
                    pista: c.nombre,
                    controller: _nombres[c],
                    error: _errores[c],
                  )
                : FilaAjuste(
                    titulo: c.nombre,
                    valor: NombresCategorias.de(finca).nombre(c),
                  ),
          ),
        const SizedBox(height: MuuvaMedidas.e8),
        if (puede && finca != null)
          BotonPrincipal(
            texto: TextosAjustes.guardar,
            cargando: _guardando,
            onPressed: () => _guardar(finca),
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

/// "Edad de destete   − 8 meses +".
class _Meses extends StatelessWidget {
  const _Meses({
    required this.titulo,
    required this.detalle,
    required this.valor,
    required this.alCambiar,
  });

  final String titulo;
  final String detalle;
  final int valor;
  final ValueChanged<int>? alCambiar;

  @override
  Widget build(BuildContext context) {
    final cambiar = alCambiar;
    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: MuuvaTexto.cuerpo.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(
          detalle,
          style: MuuvaTexto.detalle.copyWith(
            color: MuuvaColores.textoSecundario,
          ),
        ),
      ],
    );
    final control = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (cambiar != null)
          IconButton(
            tooltip: TextosCategorias.menos,
            onPressed: valor > 1 ? () => cambiar(valor - 1) : null,
            icon: const Icon(LucideIcons.minus),
          ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 76),
          child: Text(
            TextosCategorias.meses(valor),
            textAlign: TextAlign.center,
            style: MuuvaTexto.cuerpo.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (cambiar != null)
          IconButton(
            tooltip: TextosCategorias.mas,
            onPressed: valor < 60 ? () => cambiar(valor + 1) : null,
            icon: const Icon(LucideIcons.plus),
          ),
      ],
    );
    // Con letra grande el texto queda apretado al lado de los botones.
    final apilar = MediaQuery.textScalerOf(context).scale(1) >= 1.15;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: apilar
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                textos,
                Align(alignment: Alignment.centerRight, child: control),
              ],
            )
          : Row(
              children: [
                Expanded(child: textos),
                control,
              ],
            ),
    );
  }
}
