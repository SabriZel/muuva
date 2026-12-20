import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import 'pildora.dart';
import 'presionable.dart';

/// Fila de 60 px con ícono en un cuadro de color, título y subtítulo
/// (Bienvenida). Elegida: fondo verde claro y borde verde de 2 px.
/// Con [pronto] se ve apagada, lleva la etiqueta "Pronto" y no se elige.
class OpcionGrande extends StatelessWidget {
  const OpcionGrande({
    required this.titulo,
    required this.icono,
    required this.colorFondoIcono,
    required this.colorIcono,
    required this.onTap,
    this.subtitulo,
    this.elegida = false,
    this.pronto = false,
    super.key,
  });

  final String titulo;
  final String? subtitulo;
  final IconData icono;
  final Color colorFondoIcono;
  final Color colorIcono;
  final VoidCallback? onTap;
  final bool elegida;
  final bool pronto;

  @override
  Widget build(BuildContext context) {
    final marcada = elegida && !pronto;
    final contenido = Container(
      constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoFila),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: marcada ? MuuvaColores.seleccionFondo : MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioFila),
        border: Border.all(
          color: marcada ? MuuvaColores.primario : MuuvaColores.borde,
          width: MuuvaMedidas.borde,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorFondoIcono,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icono, size: 22, color: colorIcono),
          ),
          const SizedBox(width: MuuvaMedidas.e12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: MuuvaTexto.cuerpo.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                if (subtitulo != null)
                  Text(subtitulo!, style: MuuvaTexto.detalle),
              ],
            ),
          ),
          if (pronto) ...[
            const SizedBox(width: MuuvaMedidas.e8),
            const PildoraPronto(),
          ],
        ],
      ),
    );

    return Presionable(
      onTap: pronto ? null : onTap,
      seleccionado: marcada,
      etiqueta: pronto ? '$titulo. Pronto' : null,
      child: Opacity(opacity: pronto ? 0.6 : 1, child: contenido),
    );
  }
}
