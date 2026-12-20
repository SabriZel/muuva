import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import 'presionable.dart';

/// Chip de filtro de 44 px y radio 22. Activo: verde lleno, texto blanco.
///
/// Se llama `ChipMuuva` para no chocar con el `Chip` de Material.
class ChipMuuva extends StatelessWidget {
  const ChipMuuva({
    required this.texto,
    required this.activo,
    required this.onTap,
    super.key,
  });

  final String texto;
  final bool activo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      seleccionado: activo,
      child: Container(
        constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoChip),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: activo ? MuuvaColores.primario : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioChip),
          border: Border.all(
            color: activo ? MuuvaColores.primario : MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            texto,
            style: MuuvaTexto.etiqueta.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: activo ? MuuvaColores.superficie : MuuvaColores.etiqueta,
            ),
          ),
        ),
      ),
    );
  }
}
