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

  @override
  bool operator ==(Object other) => other is TodoGuardado;
  @override
  int get hashCode => 0;
}

/// Hay cosas anotadas que se están subiendo: "Subiendo 3…".
class PorSubir extends Guardado {
  const PorSubir(this.cuantas);

  final int cuantas;

  @override
  bool operator ==(Object other) =>
      other is PorSubir && other.cuantas == cuantas;
  @override
  int get hashCode => Object.hash(1, cuantas);
}

/// Hay señal, pero no se pudo subir: se reintenta solo.
class Reintentando extends Guardado {
  const Reintentando(this.cuantas);

  final int cuantas;

  @override
  bool operator ==(Object other) =>
      other is Reintentando && other.cuantas == cuantas;
  @override
  int get hashCode => Object.hash(2, cuantas);
}

/// No hay internet: se guarda en el celular.
class SinSenal extends Guardado {
  const SinSenal([this.cuantas = 0]);

  /// Cuántas cosas esperan para subir.
  final int cuantas;

  @override
  bool operator ==(Object other) =>
      other is SinSenal && other.cuantas == cuantas;
  @override
  int get hashCode => Object.hash(3, cuantas);
}

/// El servidor no aceptó [cuantas] cosas: "1 no se pudo subir · ver".
class NoSeSubio extends Guardado {
  const NoSeSubio(this.cuantas);

  final int cuantas;

  @override
  bool operator ==(Object other) =>
      other is NoSeSubio && other.cuantas == cuantas;
  @override
  int get hashCode => Object.hash(4, cuantas);
}

/// No hay servidor configurado: todo queda en este celular.
class SoloEnElCelular extends Guardado {
  const SoloEnElCelular();

  @override
  bool operator ==(Object other) => other is SoloEnElCelular;
  @override
  int get hashCode => 5;
}

/// El estado de guardado de toda la app y qué hacer al tocarlo. Lo pone la
/// raíz de la app; [ArmazonMuuva] lo muestra en cada pantalla.
class GuardadoDeLaApp extends InheritedWidget {
  const GuardadoDeLaApp({
    required this.guardado,
    required super.child,
    this.alTocar,
    this.alAbrirAjustes,
    super.key,
  });

  final Guardado guardado;
  final VoidCallback? alTocar;

  /// Abre Ajustes (al tocar el nombre de la finca o el engranaje).
  final VoidCallback? alAbrirAjustes;

  static GuardadoDeLaApp? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GuardadoDeLaApp>();

  @override
  bool updateShouldNotify(GuardadoDeLaApp old) =>
      old.guardado != guardado ||
      old.alTocar != alTocar ||
      old.alAbrirAjustes != alAbrirAjustes;
}

/// "Todo guardado", "Subiendo 3…" o "Sin señal", siempre a la vista.
/// [caja] es la versión de la barra lateral de computadora y [franja] la de
/// arriba en celular (con el margen de arriba del teléfono).
class EstadoGuardado extends StatelessWidget {
  const EstadoGuardado({
    required this.estado,
    this.caja = false,
    this.franja = false,
    this.alTocar,
    this.conVer = true,
    super.key,
  });

  final Guardado estado;
  final bool caja;
  final bool franja;
  final VoidCallback? alTocar;

  /// `false` donde ya se ve lo que no se pudo subir (sin " · ver").
  final bool conVer;

  String get texto => textoDeGuardado(estado, conVer: conVer);

  @override
  Widget build(BuildContext context) {
    final (Color fondo, Color punto) = switch (estado) {
      TodoGuardado() => (Estado.bien.fondo, MuuvaColores.puntoBien),
      PorSubir() ||
      Reintentando() => (Estado.atencion.fondo, MuuvaColores.puntoAtencion),
      NoSeSubio() => (Estado.problema.fondo, Estado.problema.tinta),
      SinSenal() ||
      SoloEnElCelular() => (Estado.neutro.fondo, MuuvaColores.textoSecundario),
    };
    final marca = switch (estado) {
      SinSenal() => Icon(LucideIcons.wifiOff, size: 16, color: punto),
      NoSeSubio() => Icon(LucideIcons.circleAlert, size: 16, color: punto),
      SoloEnElCelular() => Icon(LucideIcons.smartphone, size: 16, color: punto),
      _ => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: punto, shape: BoxShape.circle),
      ),
    };
    final ancho = caja || franja;
    final fila = Row(
      mainAxisSize: ancho ? MainAxisSize.max : MainAxisSize.min,
      children: [
        marca,
        const SizedBox(width: MuuvaMedidas.e8),
        Flexible(
          fit: ancho ? FlexFit.tight : FlexFit.loose,
          child: Text(
            texto,
            style: MuuvaTexto.detalle.copyWith(
              fontWeight: FontWeight.w700,
              color: MuuvaColores.etiqueta,
            ),
          ),
        ),
        if (alTocar != null && ancho) ...[
          const SizedBox(width: MuuvaMedidas.e4),
          const Icon(
            LucideIcons.chevronRight,
            size: 16,
            color: MuuvaColores.textoSecundario,
          ),
        ],
      ],
    );

    final Widget contenido = caja
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(14),
            ),
            child: fila,
          )
        : franja
        ? ColoredBox(
            color: fondo,
            child: SafeArea(
              bottom: false,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: MuuvaMedidas.e16,
                  vertical: MuuvaMedidas.e8,
                ),
                alignment: Alignment.centerLeft,
                child: fila,
              ),
            ),
          )
        : fila;

    return Semantics(
      liveRegion: true,
      button: alTocar != null,
      child: alTocar == null
          ? contenido
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: alTocar,
                borderRadius: caja ? BorderRadius.circular(14) : null,
                child: contenido,
              ),
            ),
    );
  }
}

/// Las palabras de cada estado (ver docs/contexto/06-sin-senal.md).
String textoDeGuardado(Guardado estado, {bool conVer = true}) =>
    switch (estado) {
      TodoGuardado() => 'Todo guardado · sincronizado',
      PorSubir(:final cuantas) => 'Subiendo $cuantas…',
      Reintentando() => 'No se pudo subir. Se intenta de nuevo solo.',
      SinSenal(cuantas: 0) => 'Sin señal: se guarda en el celular',
      SinSenal(cuantas: 1) => 'Sin señal: 1 guardado en el celular',
      SinSenal(:final cuantas) => 'Sin señal: $cuantas guardados en el celular',
      NoSeSubio(cuantas: 1) => '1 no se pudo subir${conVer ? ' · ver' : ''}',
      NoSeSubio(:final cuantas) =>
        '$cuantas no se pudieron subir${conVer ? ' · ver' : ''}',
      SoloEnElCelular() => 'Guardado en este celular',
    };
