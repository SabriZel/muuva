import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import 'botones.dart';
import 'logo.dart';

/// Pantalla o sección sin datos: símbolo de Muuva en gris claro, una
/// frase simple y, si hace falta, un botón.
class Vacio extends StatelessWidget {
  const Vacio({required this.frase, this.boton, this.onBoton, super.key});

  /// "Todavía no hay animales. Agrega el primero."
  final String frase;
  final String? boton;
  final VoidCallback? onBoton;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: MuuvaMedidas.e24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SimboloMuuva(tamano: 72, color: MuuvaColores.deshabilitado),
          const SizedBox(height: MuuvaMedidas.e12),
          Text(
            frase,
            textAlign: TextAlign.center,
            style: MuuvaTexto.cuerpo.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: MuuvaColores.textoSecundario,
            ),
          ),
          if (boton != null) ...[
            const SizedBox(height: MuuvaMedidas.e20),
            BotonPrincipal(texto: boton!, onPressed: onBoton, expandido: false),
          ],
        ],
      ),
    );
  }
}
