import 'package:material_ui/material_ui.dart';

/// Espacios, radios y altos (docs/contexto/05-diseno.md).
abstract final class MuuvaMedidas {
  // Espacios
  static const double e4 = 4;
  static const double e8 = 8;
  static const double e12 = 12;
  static const double e16 = 16;
  static const double e20 = 20;
  static const double e24 = 24;
  static const double e32 = 32;

  /// Margen de pantalla.
  static const double margenCelular = 20;
  static const double margenComputadora = 32;

  /// Desde este ancho se usa la vista de computadora.
  static const double corteComputadora = 900;

  /// Ancho de la barra lateral de computadora.
  static const double anchoBarraLateral = 220;

  // Radios
  static const double radioCampo = 14;
  static const double radioChip = 22;
  static const double radioBoton = 16;
  static const double radioFila = 16;
  static const double radioTarjeta = 18;
  static const double radioMosaico = 18;
  static const double radioPildora = 12;
  static const double radioCuadroIcono = 12;

  // Altos mínimos de lo que se toca
  static const double altoMinimo = 48;
  static const double altoBotonPrincipal = 56;
  static const double altoBotonGrande = 64;
  static const double altoCampo = 50;
  static const double altoChip = 44;
  static const double altoMosaico = 86;
  static const double altoFila = 60;

  /// Ancho del borde de campos, chips y opciones.
  static const double borde = 2;

  /// Sombra de lo que flota: 0 1px 3px rgba(0,0,0,0.12).
  static const List<BoxShadow> sombraFlotante = [
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 1), blurRadius: 3),
  ];

  /// Al presionar: escala 0,97 durante 120 ms.
  static const double escalaPresionado = 0.97;
  static const Duration duracionPresionado = Duration(milliseconds: 120);

  /// Multiplicador de "Letra grande".
  static const double escalaLetraGrande = 1.3;

  static bool esComputadora(double ancho) => ancho >= corteComputadora;
}
