import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import 'presionable.dart';

/// Mosaico de Anotar (86 px): ícono en un cuadro del color del evento y
/// la palabra abajo. Elegido: fondo verde claro y borde verde.
class Mosaico extends StatelessWidget {
  const Mosaico({
    required this.tipo,
    required this.onTap,
    this.elegido = false,
    this.palabra,
    super.key,
  });

  final TipoEventoVisual tipo;

  /// Otra palabra en lugar de la del tipo ("Murió / se perdió").
  final String? palabra;
  final VoidCallback? onTap;
  final bool elegido;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      seleccionado: elegido,
      child: Container(
        constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoMosaico),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: elegido
              ? MuuvaColores.seleccionFondo
              : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioMosaico),
          border: Border.all(
            color: elegido ? MuuvaColores.primario : MuuvaColores.superficie,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tipo.fondo,
                borderRadius: BorderRadius.circular(
                  MuuvaMedidas.radioCuadroIcono,
                ),
              ),
              child: Icon(tipo.icono, size: 26, color: tipo.tinta),
            ),
            const SizedBox(height: MuuvaMedidas.e4),
            Text(
              palabra ?? tipo.palabra,
              textAlign: TextAlign.center,
              style: MuuvaTexto.etiqueta.copyWith(
                fontWeight: FontWeight.w800,
                color: elegido ? MuuvaColores.primario : MuuvaColores.texto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
