import 'package:material_ui/material_ui.dart';

import 'muuva_colores.dart';

/// Tamaños y pesos de letra (docs/contexto/05-diseno.md).
///
/// La familia la pone el tema: Roboto empaquetada en web y Windows, la
/// letra del sistema en Android e iPhone. "Letra grande" multiplica todo
/// por 1,3 desde `MediaQuery`, así que aquí van los tamaños base.
abstract final class MuuvaTexto {
  /// Título de pantalla ("Buenos días", "Mis animales").
  static const TextStyle titulo = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.6,
    color: MuuvaColores.texto,
  );

  /// Contadores de Inicio.
  static const TextStyle numeroGrande = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: MuuvaColores.texto,
  );

  /// Títulos de sección.
  static const TextStyle subtitulo = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: MuuvaColores.texto,
  );

  /// Título de tarjeta o fila.
  static const TextStyle tarjetaTitulo = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: MuuvaColores.texto,
  );

  /// Texto normal. Nunca menos de 16 en lo que hay que leer.
  static const TextStyle cuerpo = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: MuuvaColores.texto,
  );

  /// Etiquetas de campo y chips.
  static const TextStyle etiqueta = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: MuuvaColores.etiqueta,
  );

  /// Detalles bajo un título.
  static const TextStyle detalle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: MuuvaColores.textoSecundario,
  );

  /// Texto de las píldoras de estado.
  static const TextStyle pildora = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    height: 1.2,
  );

  /// Solo fechas y textos de la barra de abajo.
  static const TextStyle minimo = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: MuuvaColores.textoSecundario,
  );

  /// Texto de botones.
  static const TextStyle boton = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
}
