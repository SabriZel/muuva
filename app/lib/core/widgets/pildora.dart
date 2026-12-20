import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';

/// Etiqueta de estado: "Preñada", "Por parir", "Vacía", "Al pie".
/// Siempre con palabra, nunca solo color.
class Pildora extends StatelessWidget {
  const Pildora({required this.texto, required this.estado, super.key});

  final String texto;
  final Estado estado;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: estado.fondo,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioPildora),
      ),
      child: Text(
        texto,
        style: MuuvaTexto.pildora.copyWith(color: estado.tinta),
      ),
    );
  }
}

/// Lo que todavía no existe en esta fase.
class PildoraPronto extends StatelessWidget {
  const PildoraPronto({super.key});

  @override
  Widget build(BuildContext context) {
    return const Pildora(texto: 'Pronto', estado: Estado.neutro);
  }
}
