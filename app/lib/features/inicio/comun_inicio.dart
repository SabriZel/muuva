import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../domain/domain.dart';

abstract final class TextosInicio {
  static const ajustes = 'Ajustes';
  static const hoyTienesQueHacer = 'Hoy tienes que hacer';
  static const todoAlDia = 'Todo al día. Buen trabajo.';
  static const anotarAlgo = 'Anotar algo';
  static const anotar = 'Anotar';
  static const ver = 'Ver';
  static const vacas = 'Vacas';
  static const terneros = 'Terneros';
  static const toros = 'Toros';
  static const porParirPronto = 'Por parir pronto';
  static const verTodas = 'Ver todas';
  static const nacimientosPorMes = 'Nacimientos por mes';
  static const sinPorParir = 'Ninguna vaca pare en los próximos 30 días.';
  static const sinNacimientos = 'Todavía no hay nacimientos este año.';
  static const columnas = [
    'Identificación',
    'Nombre',
    'Lote',
    'Fecha probable',
    'Falta',
  ];
  static const meses = [
    'E',
    'F',
    'M',
    'A',
    'M',
    'J',
    'J',
    'A',
    'S',
    'O',
    'N',
    'D',
  ];
  static const mesesLargos = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static String anioYTotal(int anio, int n) =>
      '$anio · ${n == 1 ? '1 nacimiento' : '$n nacimientos'}';
  static String nacieronEn(int mes, int n) =>
      '${mesesLargos[mes]}: ${n == 1 ? '1 nacimiento' : '$n nacimientos'}';
}

/// Color e ícono de la tarjeta de cada aviso.
({Estado estado, IconData icono}) visualDeAviso(Aviso a) => switch (a.tipo) {
  TipoAviso.porParir => (
    estado: a.urgencia == Urgencia.atrasado ? Estado.problema : Estado.atencion,
    icono: LucideIcons.loader,
  ),
  TipoAviso.vacuna => (
    estado: a.urgencia == Urgencia.atrasado ? Estado.problema : Estado.bien,
    icono: LucideIcons.syringe,
  ),
  TipoAviso.enRetiro => (estado: Estado.atencion, icono: LucideIcons.ban),
  TipoAviso.vacias => (
    estado: Estado.problema,
    icono: LucideIcons.triangleAlert,
  ),
  TipoAviso.servidasSinTacto => (
    estado: Estado.informacion,
    icono: LucideIcons.circleHelp,
  ),
  TipoAviso.destetar => (estado: Estado.atencion, icono: LucideIcons.milk),
  TipoAviso.toretesParaDecidir => (
    estado: Estado.informacion,
    icono: LucideIcons.beef,
  ),
  TipoAviso.sinFierro => (estado: Estado.atencion, icono: LucideIcons.stamp),
  TipoAviso.noAparecen => (estado: Estado.problema, icono: LucideIcons.searchX),
};

/// A dónde lleva el botón del aviso: Anotar con los animales ya elegidos,
/// Mis animales con su filtro, o la lista de sus animales.
String destinoDeAviso(Aviso a) => switch (a.tipo) {
  TipoAviso.vacuna => Rutas.anotarVarios(
    QueAnotar.vacuna,
    a.animalIds,
    producto: a.producto,
  ),
  TipoAviso.destetar => Rutas.anotarVarios(QueAnotar.destete, a.animalIds),
  TipoAviso.porParir => Rutas.animalesCon(FiltroAnimales.porParir),
  TipoAviso.vacias => Rutas.animalesCon(FiltroAnimales.vacias),
  _ => Rutas.animalesDelAviso(a.tipo),
};

/// Un contador grande de Inicio: número de color y palabra.
class Contador extends StatelessWidget {
  const Contador({
    required this.numero,
    required this.palabra,
    required this.color,
    super.key,
  });

  final int numero;
  final String palabra;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$numero $palabra',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioTarjeta),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$numero',
                style: MuuvaTexto.numeroGrande.copyWith(
                  fontSize: 32,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                palabra,
                style: MuuvaTexto.etiqueta.copyWith(
                  fontSize: 16,
                  color: MuuvaColores.textoSecundario,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta blanca con título, como las del panel de la computadora.
class TarjetaBlanca extends StatelessWidget {
  const TarjetaBlanca({
    required this.child,
    this.titulo,
    this.derecha,
    this.padding = const EdgeInsets.all(22),
    super.key,
  });

  final String? titulo;
  final Widget? derecha;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioTarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titulo != null) ...[
            Row(
              children: [
                Expanded(child: Text(titulo!, style: MuuvaTexto.subtitulo)),
                ?derecha,
              ],
            ),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    );
  }
}

/// Barras de nacimientos por mes: una sola serie, un solo color, el número
/// arriba de cada mes con nacimientos y la inicial del mes abajo. Al tocar
/// (o pasar el mouse) una barra dice el mes y cuántos nacieron.
class GraficoNacimientos extends StatelessWidget {
  const GraficoNacimientos({required this.porMes, this.alto = 170, super.key});

  /// 12 números, enero primero.
  final List<int> porMes;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final maximo = porMes.fold(0, (a, b) => a > b ? a : b);
    const altoNumero = 20.0;
    const altoMes = 24.0;
    final altoBarras = alto - altoNumero - altoMes;
    return SizedBox(
      height: alto,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 12; i++)
            Expanded(
              child: Tooltip(
                message: TextosInicio.nacieronEn(i, porMes[i]),
                triggerMode: TooltipTriggerMode.tap,
                child: Semantics(
                  label: TextosInicio.nacieronEn(i, porMes[i]),
                  excludeSemantics: true,
                  child: Padding(
                    // 2 px de cada lado: 4 px entre barras.
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: altoNumero,
                          child: porMes[i] == 0
                              ? null
                              : Text(
                                  '${porMes[i]}',
                                  style: MuuvaTexto.minimo.copyWith(
                                    color: MuuvaColores.texto,
                                  ),
                                ),
                        ),
                        Container(
                          height: maximo == 0
                              ? 0
                              : (porMes[i] / maximo * altoBarras).clamp(
                                  porMes[i] == 0 ? 0 : 4,
                                  altoBarras,
                                ),
                          constraints: const BoxConstraints(maxWidth: 34),
                          decoration: const BoxDecoration(
                            color: MuuvaColores.primario,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                        Container(height: 1, color: MuuvaColores.borde),
                        SizedBox(
                          height: altoMes - 1,
                          child: Center(
                            child: Text(
                              TextosInicio.meses[i],
                              style: MuuvaTexto.minimo.copyWith(
                                color: MuuvaColores.textoSecundario,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
