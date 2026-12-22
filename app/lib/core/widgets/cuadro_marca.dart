import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';

/// Cuadro con el número de la marca arriba y la sigla del dueño abajo
/// ("157 / EZ"). Un ternero todavía sin marcar muestra "—".
class CuadroMarca extends StatelessWidget {
  const CuadroMarca({
    required this.sigla,
    required this.numero,
    this.tono = TonoMarca.azul,
    super.key,
  });

  final String sigla;

  /// `null` solo en terneros y terneras sin marcar.
  final String? numero;
  final TonoMarca tono;

  @override
  Widget build(BuildContext context) {
    final sinNumero = numero == null || numero!.trim().isEmpty;
    return Semantics(
      label: sinNumero
          ? 'Sin número, identificación $sigla'
          : 'Identificación $sigla $numero',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: tono.fondo,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              sinNumero ? '—' : numero!,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.1,
                color: tono.tinta,
              ),
            ),
            Text(
              sigla,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                height: 1.1,
                letterSpacing: 0.4,
                color: tono.tinta.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
