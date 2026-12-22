import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'muuva_colores.dart';
import 'muuva_medidas.dart';
import 'muuva_texto.dart';

/// Familia de letra empaquetada en `assets/fuentes/` (Roboto 500 a 800).
const String familiaRoboto = 'Roboto';

/// En web y Windows se usa la Roboto empaquetada para que funcione sin
/// internet; en Android e iPhone, la letra del sistema.
String? familiaDeLetra({bool esWeb = kIsWeb, TargetPlatform? plataforma}) {
  final p = plataforma ?? defaultTargetPlatform;
  if (esWeb || p == TargetPlatform.windows || p == TargetPlatform.linux) {
    return familiaRoboto;
  }
  return null;
}

/// [familia] cambia la letra (las pruebas cargan la Roboto real).
ThemeData temaMuuva({String? familia}) {
  final esquema =
      ColorScheme.fromSeed(
        seedColor: MuuvaColores.primario,
        surface: MuuvaColores.superficie,
      ).copyWith(
        primary: MuuvaColores.primario,
        onPrimary: MuuvaColores.superficie,
        secondary: MuuvaColores.acento,
        error: Estado.problema.tinta,
        onSurface: MuuvaColores.texto,
        onSurfaceVariant: MuuvaColores.textoSecundario,
        outline: MuuvaColores.borde,
        outlineVariant: MuuvaColores.separador,
      );

  const textos = TextTheme(
    displaySmall: MuuvaTexto.titulo,
    headlineMedium: MuuvaTexto.titulo,
    titleLarge: MuuvaTexto.subtitulo,
    titleMedium: MuuvaTexto.tarjetaTitulo,
    bodyLarge: MuuvaTexto.cuerpo,
    bodyMedium: MuuvaTexto.cuerpo,
    labelLarge: MuuvaTexto.etiqueta,
    bodySmall: MuuvaTexto.detalle,
    labelSmall: MuuvaTexto.minimo,
  );

  final bordeCampo = OutlineInputBorder(
    borderRadius: BorderRadius.circular(MuuvaMedidas.radioCampo),
    borderSide: const BorderSide(
      color: MuuvaColores.borde,
      width: MuuvaMedidas.borde,
    ),
  );

  return ThemeData(
    colorScheme: esquema,
    scaffoldBackgroundColor: MuuvaColores.fondo,
    canvasColor: MuuvaColores.fondo,
    fontFamily: familia ?? familiaDeLetra(),
    textTheme: textos,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    dividerColor: MuuvaColores.separador,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: MuuvaColores.primario,
      selectionColor: MuuvaColores.seleccionFondo,
      selectionHandleColor: MuuvaColores.primario,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: MuuvaColores.superficie,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: MuuvaTexto.cuerpo.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: MuuvaColores.textoTerciario,
      ),
      border: bordeCampo,
      enabledBorder: bordeCampo,
      focusedBorder: bordeCampo.copyWith(
        borderSide: const BorderSide(
          color: MuuvaColores.primario,
          width: MuuvaMedidas.borde,
        ),
      ),
      errorBorder: bordeCampo.copyWith(
        borderSide: BorderSide(
          color: Estado.problema.tinta,
          width: MuuvaMedidas.borde,
        ),
      ),
      focusedErrorBorder: bordeCampo.copyWith(
        borderSide: BorderSide(
          color: Estado.problema.tinta,
          width: MuuvaMedidas.borde,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: MuuvaColores.texto,
      contentTextStyle: MuuvaTexto.cuerpo.copyWith(
        fontFamily: familia ?? familiaDeLetra(),
        color: MuuvaColores.superficie,
        fontWeight: FontWeight.w700,
      ),
      actionTextColor: MuuvaColores.acento,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioBoton),
      ),
    ),
  );
}
