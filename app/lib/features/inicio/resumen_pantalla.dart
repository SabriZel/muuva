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
import '../../domain/domain.dart';
import 'comun_inicio.dart';

abstract final class TextosResumen {
  static const titulo = 'Resumen';
  static const enLaFinca = 'En la finca';
  static const vendidos = 'Vendidos';
  static const murieron = 'Murieron';
  static const noAparecen = 'No aparecen';
  static const verQuienes = 'Ver quiénes';
  static const sinBajas = 'Ninguna baja este año.';

  static String anio(int a) => 'Año $a';
  static String animales(int n) => n == 1 ? '1 animal' : '$n animales';
  static String bajasDe(int a) => 'Bajas de $a';
}

/// Resumen simple de la fase 1: los animales de cada categoría, las bajas
/// del año y los nacimientos por mes.
class ResumenPantalla extends ConsumerWidget {
  const ResumenPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finca = ref.watch(fincaActivaProvider).value;
    final animales = ref.watch(animalesProvider);
    final hoy = ref.watch(hoyProvider);
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );
    final margen = computadora
        ? MuuvaMedidas.margenComputadora
        : MuuvaMedidas.margenCelular;

    final Widget cuerpo = switch (animales) {
      AsyncData(value: final rebano) => _Contenido(
        rebano: rebano,
        hoy: hoy,
        nombres: ref.watch(nombresCategoriasProvider),
        computadora: computadora,
        margen: margen,
      ),
      AsyncError(:final error) => Center(
        child: Text('$error', style: MuuvaTexto.cuerpo),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };

    return ArmazonMuuva(
      actual: Destino.resumen,
      nombreFinca: finca?.nombre ?? 'Mi finca',
      child: SafeArea(bottom: false, child: cuerpo),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({
    required this.rebano,
    required this.hoy,
    required this.nombres,
    required this.computadora,
    required this.margen,
  });

  final List<AnimalCalculado> rebano;
  final DateTime hoy;
  final NombresCategorias nombres;
  final bool computadora;
  final double margen;

  @override
  Widget build(BuildContext context) {
    final abajo = MediaQuery.paddingOf(context).bottom;
    final porCategoria = contarPorCategoria(rebano);
    final total = porCategoria.values.fold(0, (a, b) => a + b);
    final bajas = bajasDelAnio(rebano, hoy.year);
    final porMes = nacimientosPorMes(rebano, hoy.year);
    final nacidos = porMes.fold(0, (a, b) => a + b);
    final columnas = computadora ? 4 : 2;

    final categorias = [
      for (final c in categoriasDelResumen)
        Contador(
          numero: porCategoria[c] ?? 0,
          palabra: nombres.plural(c),
          color: switch (c) {
            Categoria.vaca || Categoria.vaquilla => MuuvaColores.numeroVacas,
            Categoria.ternero ||
            Categoria.ternera => MuuvaColores.numeroTerneros,
            _ => MuuvaColores.numeroToros,
          },
        ),
    ];

    final tarjetaBajas = TarjetaBlanca(
      titulo: TextosResumen.bajasDe(hoy.year),
      derecha: bajas.total == 0
          ? null
          : BotonTexto(
              texto: TextosResumen.verQuienes,
              iconoDespues: LucideIcons.arrowRight,
              onPressed: () =>
                  context.push(Rutas.animalesCon(FiltroAnimales.yaNoEstan)),
            ),
      child: bajas.total == 0
          ? Text(
              TextosResumen.sinBajas,
              style: MuuvaTexto.cuerpo.copyWith(
                color: MuuvaColores.textoSecundario,
              ),
            )
          : Column(
              children: [
                _FilaBaja(TextosResumen.vendidos, bajas.vendidos),
                _FilaBaja(TextosResumen.murieron, bajas.murieron),
                _FilaBaja(TextosResumen.noAparecen, bajas.noAparecen),
              ],
            ),
    );

    final tarjetaNacimientos = TarjetaBlanca(
      titulo: TextosInicio.nacimientosPorMes,
      derecha: Text(
        TextosInicio.anioYTotal(hoy.year, nacidos),
        style: MuuvaTexto.detalle.copyWith(color: MuuvaColores.textoSecundario),
      ),
      child: nacidos == 0
          ? const Vacio(frase: TextosInicio.sinNacimientos)
          : GraficoNacimientos(porMes: porMes),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        margen,
        computadora ? 28 : 24,
        margen,
        computadora ? margen : abajo + 110,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                TextosResumen.titulo,
                style: MuuvaTexto.titulo.copyWith(fontSize: 34),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                TextosResumen.anio(hoy.year),
                style: MuuvaTexto.etiqueta.copyWith(
                  fontSize: 17,
                  color: MuuvaColores.textoSecundario,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          '${TextosResumen.enLaFinca}: ${TextosResumen.animales(total)}',
          style: MuuvaTexto.subtitulo,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) {
            const espacio = 10.0;
            final ancho = (c.maxWidth - espacio * (columnas - 1)) / columnas;
            return Wrap(
              spacing: espacio,
              runSpacing: espacio,
              children: [
                for (final t in categorias) SizedBox(width: ancho, child: t),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        if (computadora)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tarjetaBajas),
              const SizedBox(width: 18),
              Expanded(child: tarjetaNacimientos),
            ],
          )
        else ...[
          tarjetaBajas,
          const SizedBox(height: 16),
          tarjetaNacimientos,
        ],
      ],
    );
  }
}

class _FilaBaja extends StatelessWidget {
  const _FilaBaja(this.texto, this.numero);

  final String texto;
  final int numero;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: MuuvaTexto.cuerpo)),
          Text('$numero', style: MuuvaTexto.tarjetaTitulo),
        ],
      ),
    );
  }
}
