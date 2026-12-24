import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'muuva_medidas.dart';

/// Ajuste "Letra grande". Se guarda en el celular (tabla `yo`) y se lee al
/// abrir la app (ver `ConEstadoDeGuardado`).
class LetraGrande extends Notifier<bool> {
  @override
  bool build() => false;

  void cambiar({required bool activa}) => state = activa;
}

final letraGrandeProvider = NotifierProvider<LetraGrande, bool>(
  LetraGrande.new,
);

/// Respeta el tamaño de letra del teléfono y, si "Letra grande" está
/// activa, lo multiplica por 1,3.
class EscalaDeLetra extends ConsumerWidget {
  const EscalaDeLetra({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grande = ref.watch(letraGrandeProvider);
    if (!grande) return child;
    final sistema = MediaQuery.textScalerOf(context);
    final factor = sistema.scale(16) / 16 * MuuvaMedidas.escalaLetraGrande;
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(factor)),
      child: child,
    );
  }
}
