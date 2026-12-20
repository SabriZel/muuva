import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';

/// Cómo está lo anotado en este teléfono.
sealed class Guardado {
  const Guardado();
}

/// Todo subió al servidor.
class TodoGuardado extends Guardado {
  const TodoGuardado();
}

/// Hay cosas anotadas que todavía no subieron.
class PorSubir extends Guardado {
  const PorSubir(this.cuantas);

  final int cuantas;
}

/// No hay internet: se guarda en el celular.
class SinSenal extends Guardado {
  const SinSenal();
}

/// "Todo guardado", "3 por subir" o "Sin señal", siempre a la vista.
/// [caja] es la versión de la barra lateral de computadora.
class EstadoGuardado extends StatelessWidget {
  const EstadoGuardado({required this.estado, this.caja = false, super.key});

  final Guardado estado;
  final bool caja;

  String get texto => switch (estado) {
    TodoGuardado() => 'Todo guardado · sincronizado',
    PorSubir(cuantas: 1) => '1 por subir · se sube cuando haya señal',
    PorSubir(:final cuantas) =>
      '$cuantas por subir · se suben cuando haya señal',
    SinSenal() => 'Sin señal: se guarda en el celular',
  };

  @override
  Widget build(BuildContext context) {
    final (Color fondo, Color punto) = switch (estado) {
      TodoGuardado() => (Estado.bien.fondo, MuuvaColores.puntoBien),
      PorSubir() => (Estado.atencion.fondo, MuuvaColores.puntoAtencion),
      SinSenal() => (Estado.neutro.fondo, MuuvaColores.textoSecundario),
    };
    final marca = estado is SinSenal
        ? Icon(LucideIcons.wifiOff, size: 16, color: punto)
        : Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: punto, shape: BoxShape.circle),
          );
    final fila = Row(
      mainAxisSize: caja ? MainAxisSize.max : MainAxisSize.min,
      children: [
        marca,
        const SizedBox(width: MuuvaMedidas.e8),
        Flexible(
          child: Text(
            texto,
            style: MuuvaTexto.detalle.copyWith(
              fontWeight: FontWeight.w700,
              color: MuuvaColores.etiqueta,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      liveRegion: true,
      child: caja
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: fondo,
                borderRadius: BorderRadius.circular(14),
              ),
              child: fila,
            )
          : fila,
    );
  }
}
