import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import 'cuadro_marca.dart';
import 'pildora.dart';
import 'presionable.dart';

/// Fila de Mis animales: cuadro de la marca, nombre, detalle
/// ("Vaca · Arete 0457") y píldora de estado a la derecha.
///
/// Con letra agrandada (Letra grande o la del teléfono) la píldora baja
/// debajo del detalle para que nada se corte en 360 px.
class FilaAnimal extends StatelessWidget {
  const FilaAnimal({
    required this.sigla,
    required this.numero,
    required this.nombre,
    required this.detalle,
    required this.onTap,
    this.tono = TonoMarca.azul,
    this.estado,
    this.colorEstado = Estado.neutro,
    this.onLongPress,
    this.elegida,
    super.key,
  });

  final String sigla;

  /// `null` en terneros todavía sin marcar.
  final String? numero;
  final TonoMarca tono;

  /// "Pinta", o "Ternero de la 157" si no tiene nombre.
  final String nombre;
  final String detalle;
  final String? estado;
  final Estado colorEstado;
  final VoidCallback? onTap;

  /// Mantener apretada la fila (empieza a elegir varias).
  final VoidCallback? onLongPress;

  /// `null` fuera del modo de elegir; si no, si está elegida.
  final bool? elegida;

  /// A partir de esta escala de letra la píldora va abajo.
  static const double _escalaApilar = 1.15;

  @override
  Widget build(BuildContext context) {
    // Eligiendo, la casilla quita lugar: la píldora va abajo.
    final apilar =
        elegida != null ||
        MediaQuery.textScalerOf(context).scale(1) >= _escalaApilar;
    final pildora = estado == null
        ? null
        : Pildora(texto: estado!, estado: colorEstado);

    final marcada = elegida ?? false;
    return Presionable(
      onTap: onTap,
      onLongPress: onLongPress,
      seleccionado: elegida,
      child: Container(
        constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoFila),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: marcada
              ? MuuvaColores.seleccionFondo
              : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioTarjeta),
          border: Border.all(
            color: marcada ? MuuvaColores.primario : Colors.transparent,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Row(
          children: [
            if (elegida != null) ...[
              Icon(
                marcada ? LucideIcons.circleCheck : LucideIcons.circle,
                size: 26,
                color: marcada
                    ? MuuvaColores.primario
                    : MuuvaColores.textoTerciario,
              ),
              const SizedBox(width: 12),
            ],
            CuadroMarca(sigla: sigla, numero: numero, tono: tono),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: MuuvaTexto.tarjetaTitulo),
                  Text(
                    detalle,
                    style: MuuvaTexto.etiqueta.copyWith(
                      fontWeight: FontWeight.w600,
                      color: MuuvaColores.textoSecundario,
                    ),
                  ),
                  if (apilar && pildora != null) ...[
                    const SizedBox(height: 6),
                    pildora,
                  ],
                ],
              ),
            ),
            if (!apilar && pildora != null) ...[
              const SizedBox(width: 8),
              pildora,
            ],
          ],
        ),
      ),
    );
  }
}
