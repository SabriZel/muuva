import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/widgets/widgets.dart';
import '../../data/sync/sincronizacion.dart';
import 'comun_guardado.dart';

/// "Trayendo tus animales… 120 de 225": la primera vez que la finca baja
/// en este celular.
class PrimeraCargaPantalla extends ConsumerWidget {
  const PrimeraCargaPantalla({required this.carga, super.key});

  final PrimeraCarga carga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Widget> contenido;
    switch (carga) {
      case TrayendoAnimales(:final avance):
        final total = avance?.total ?? 0;
        final n = avance?.animales ?? 0;
        final titulo = avance == null
            ? TextosGuardado.preparando
            : avance.historia
            ? TextosGuardado.trayendoHistoria
            : TextosGuardado.trayendo;
        contenido = [
          Text(titulo, style: MuuvaTexto.titulo, textAlign: TextAlign.center),
          const SizedBox(height: MuuvaMedidas.e12),
          if (total > 0)
            Text(
              TextosGuardado.deTantos(n > total ? total : n, total),
              style: MuuvaTexto.subtitulo.copyWith(
                color: MuuvaColores.textoSecundario,
              ),
            ),
          const SizedBox(height: MuuvaMedidas.e20),
          SizedBox(
            width: 280,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                minHeight: 10,
                value: total > 0 && !(avance?.historia ?? false)
                    ? (n / total).clamp(0, 1)
                    : null,
                color: MuuvaColores.primario,
                backgroundColor: MuuvaColores.deshabilitado,
              ),
            ),
          ),
          const SizedBox(height: MuuvaMedidas.e20),
          Text(
            TextosGuardado.noApagues,
            textAlign: TextAlign.center,
            style: MuuvaTexto.cuerpo.copyWith(
              color: MuuvaColores.textoSecundario,
            ),
          ),
        ];
      case CargaSinSenal():
        final sync = ref.read(sincronizacionProvider.notifier);
        contenido = [
          const Icon(
            LucideIcons.wifiOff,
            size: 48,
            color: MuuvaColores.textoSecundario,
          ),
          const SizedBox(height: MuuvaMedidas.e12),
          const Text(
            TextosGuardado.sinSenalCarga,
            textAlign: TextAlign.center,
            style: MuuvaTexto.subtitulo,
          ),
          const SizedBox(height: MuuvaMedidas.e24),
          SizedBox(
            width: 320,
            child: BotonPrincipal(
              texto: TextosGuardado.probarDeNuevo,
              onPressed: sync.subirAhora,
            ),
          ),
          const SizedBox(height: MuuvaMedidas.e12),
          BotonTexto(
            texto: TextosGuardado.seguirSinEllos,
            onPressed: sync.seguirSinCarga,
          ),
        ];
    }
    return Material(
      color: MuuvaColores.fondo,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(MuuvaMedidas.e24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SimboloMuuva(tamano: 72),
                const SizedBox(height: MuuvaMedidas.e24),
                ...contenido,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
