import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../textos.dart';
import 'rutas.dart';

/// Pantalla provisoria: muestra el nombre de la app y de la pantalla
/// hasta que la parte del plan que le toca la reemplace.
class PantallaPendiente extends StatelessWidget {
  const PantallaPendiente({
    required this.titulo,
    this.detalle,
    this.mostrarIrAInicio = false,
    super.key,
  });

  final String titulo;
  final String? detalle;
  final bool mostrarIrAInicio;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    // Dentro del armazón no hace falta otro Scaffold con fondo propio.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Textos.nombreApp,
                  style: texto.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(titulo, style: texto.titleLarge),
                if (detalle != null) ...[
                  const SizedBox(height: 4),
                  Text(detalle!, style: texto.bodyLarge),
                ],
                const SizedBox(height: 8),
                Text(Textos.pantallaEnCamino, style: texto.bodyLarge),
                if (mostrarIrAInicio) ...[
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go(Rutas.inicio),
                    child: const Text(Textos.irAInicio),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
