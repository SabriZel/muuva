import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import 'botones.dart';
import 'presionable.dart';

/// Aviso de "Hoy tienes que hacer": ícono en cuadro blanco, título y
/// detalle en el color de su estado.
///
/// No hay "Marcar hecho": el aviso se va solo cuando se anota lo que
/// corresponde. Si tiene [accion] ("Anotar", "Ver") se muestra un botón;
/// si no, toda la tarjeta se toca y lleva una flecha.
class TarjetaAviso extends StatelessWidget {
  const TarjetaAviso({
    required this.estado,
    required this.icono,
    required this.titulo,
    required this.onTap,
    this.detalle,
    this.accion,
    super.key,
  });

  final Estado estado;
  final IconData icono;
  final String titulo;
  final String? detalle;
  final VoidCallback? onTap;

  /// Texto del botón de acción.
  final String? accion;

  @override
  Widget build(BuildContext context) {
    final cuerpo = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: estado.fondo,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioTarjeta),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: MuuvaColores.superficie,
              borderRadius: BorderRadius.circular(
                MuuvaMedidas.radioCuadroIcono,
              ),
            ),
            child: Icon(icono, size: 24, color: estado.tinta),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: MuuvaTexto.tarjetaTitulo.copyWith(
                    color: estado.tintaFuerte,
                  ),
                ),
                if (detalle != null)
                  Text(
                    detalle!,
                    style: MuuvaTexto.etiqueta.copyWith(
                      fontWeight: FontWeight.w600,
                      color: estado.tinta,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: MuuvaMedidas.e8),
          if (accion != null)
            BotonSecundario(
              texto: accion!,
              onPressed: onTap,
              tamano: TamanoBoton.compacto,
              expandido: false,
            )
          else if (onTap != null)
            Icon(LucideIcons.chevronRight, size: 22, color: estado.tinta),
        ],
      ),
    );

    if (accion != null) return cuerpo;
    return Presionable(onTap: onTap, child: cuerpo);
  }
}
