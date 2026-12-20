import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Colores de la marca (docs/contexto/05-diseno.md). Ninguna pantalla
/// escribe un color a mano: siempre usa estos.
abstract final class MuuvaColores {
  /// Verde bosque: botones principales, barra activa, enlaces, selección.
  static const Color primario = Color(0xFF1F5E3A);
  static const Color primarioPresionado = Color(0xFF17502D);

  /// Verde pasto: solo marca y detalles de éxito. Nunca texto sobre blanco.
  static const Color acento = Color(0xFF6DBA5F);

  static const Color fondo = Color(0xFFF2F2F7);
  static const Color superficie = Color(0xFFFFFFFF);
  static const Color texto = Color(0xFF1C1C1E);
  static const Color textoSecundario = Color(0xFF6C6C70);
  static const Color textoTerciario = Color(0xFF8E8E93);

  /// Etiquetas de campos y texto de chips sin elegir.
  static const Color etiqueta = Color(0xFF3A3A3C);
  static const Color borde = Color(0xFFE5E5EA);
  static const Color separador = Color(0xFFEEEEF1);

  /// Opción elegida (con borde [primario] de 2 px).
  static const Color seleccionFondo = Color(0xFFEAF5EE);

  /// Fondo de lo que no se puede tocar todavía.
  static const Color deshabilitado = Color(0xFFD1D1D6);

  /// Línea de arriba de la barra de abajo: rgba(60,60,67,0.14).
  static const Color lineaBarra = Color(0x243C3C43);

  /// Fondo translúcido de las barras (80 % y 85 % de blanco).
  static const Color barraAbajo = Color(0xCCFFFFFF);
  static const Color barraLateral = Color(0xD9FFFFFF);

  /// Puntos del estado de guardado.
  static const Color puntoBien = Color(0xFF34A853);
  static const Color puntoAtencion = Color(0xFFE0922F);

  /// Números de los contadores de Inicio.
  static const Color numeroVacas = Color(0xFF1F6FB2);
  static const Color numeroTerneros = Color(0xFFC26A00);
  static const Color numeroToros = Color(0xFF7048C2);
}

/// Colores con significado. La píldora siempre lleva palabra: nunca se
/// dice algo solo con color.
enum Estado {
  bien(Color(0xFFE6F4EA), Color(0xFF226B40), Color(0xFF17502D)),
  atencion(Color(0xFFFFF3DF), Color(0xFF8A4B00), Color(0xFF6B3A00)),
  problema(Color(0xFFFDE8E6), Color(0xFFB3261E), Color(0xFF8C1D18)),
  informacion(Color(0xFFE4EEFA), Color(0xFF1F6FB2), Color(0xFF1A5C96)),
  neutro(Color(0xFFEBEBF0), Color(0xFF3A3A3C), Color(0xFF1C1C1E));

  const Estado(this.fondo, this.tinta, this.tintaFuerte);

  final Color fondo;

  /// Texto e íconos sobre [fondo].
  final Color tinta;

  /// Títulos sobre [fondo] (un tono más oscuro que [tinta]).
  final Color tintaFuerte;
}

/// Color, ícono y palabra de cada tipo de evento: mosaicos de Anotar y
/// puntos de la historia de la ficha.
enum TipoEventoVisual {
  parto('Parió', Color(0xFFFCE7EF), Color(0xFFB83267), LucideIcons.heart),
  destete('Destete', Color(0xFFFFF6D6), Color(0xFF9A6B00), LucideIcons.milk),
  vacuna('Vacuna', Color(0xFFE6F4EA), Color(0xFF226B40), LucideIcons.syringe),
  tratamiento(
    'Tratamiento',
    Color(0xFFFDE8E6),
    Color(0xFFB3261E),
    LucideIcons.pill,
  ),
  pesaje('Pesaje', Color(0xFFE0F3F7), Color(0xFF16788F), LucideIcons.scale),
  prenez(
    'Preñez',
    Color(0xFFEFE9FB),
    Color(0xFF7048C2),
    LucideIcons.circleCheck,
  ),
  compra(
    'Compra',
    Color(0xFFE4EEFA),
    Color(0xFF1F6FB2),
    LucideIcons.shoppingCart,
  ),
  venta('Venta', Color(0xFFFFF0DC), Color(0xFFC26A00), LucideIcons.dollarSign),
  baja('Murió', Color(0xFFEEEEF1), Color(0xFF5A5A60), LucideIcons.x);

  const TipoEventoVisual(this.palabra, this.fondo, this.tinta, this.icono);

  final String palabra;
  final Color fondo;
  final Color tinta;
  final IconData icono;
}

/// Tono del cuadro de la marca según el tipo de animal (boceto Animales).
enum TonoMarca {
  /// Vacas y vaquillas.
  azul(Color(0xFFE4EEFA), Color(0xFF1A5C96)),

  /// Terneros y terneras.
  ambar(Color(0xFFFFF0DC), Color(0xFF9A4F00)),

  /// Toros, toretes y novillos.
  lila(Color(0xFFEFE9FB), Color(0xFF5B34A8));

  const TonoMarca(this.fondo, this.tinta);

  final Color fondo;
  final Color tinta;
}
