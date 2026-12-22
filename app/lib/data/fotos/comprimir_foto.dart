import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Una foto lista para guardar: la grande (hasta 1.200 px de lado mayor,
/// unos 150 KB) y la miniatura de 300 px. Ver `03-datos.md`.
class FotoComprimida {
  const FotoComprimida({required this.grande, required this.miniatura});

  final Uint8List grande;
  final Uint8List miniatura;
}

/// Lado mayor de la foto grande y de la miniatura.
const ladoGrande = 1200;
const ladoMiniatura = 300;

/// Hasta cuántos bytes se busca dejar la foto grande.
const pesoBuscado = 160 * 1024;

/// Comprime [original] (jpg, png, heic que el teléfono ya convirtió…) fuera
/// del hilo de la pantalla. `null` si no es una imagen.
Future<FotoComprimida?> comprimirFoto(Uint8List original) =>
    compute(comprimirFotoYa, original);

/// Lo mismo que [comprimirFoto], en este hilo (para las pruebas).
FotoComprimida? comprimirFotoYa(Uint8List original) {
  img.Image? leida;
  try {
    leida = img.decodeImage(original);
  } on Object {
    // Bytes que no son una imagen: el paquete a veces lanza en vez de
    // devolver null.
    return null;
  }
  if (leida == null) return null;
  // La foto del celular viene girada en el EXIF: se deja derecha.
  final derecha = img.bakeOrientation(leida);
  final grande = _achicar(derecha, ladoGrande);
  var calidad = 80;
  var bytes = img.encodeJpg(grande, quality: calidad);
  while (bytes.length > pesoBuscado && calidad > 45) {
    calidad -= 10;
    bytes = img.encodeJpg(grande, quality: calidad);
  }
  final mini = img.encodeJpg(_achicar(derecha, ladoMiniatura), quality: 70);
  return FotoComprimida(grande: bytes, miniatura: mini);
}

img.Image _achicar(img.Image foto, int lado) {
  final mayor = math.max(foto.width, foto.height);
  if (mayor <= lado) return foto;
  return foto.width >= foto.height
      ? img.copyResize(
          foto,
          width: lado,
          interpolation: img.Interpolation.average,
        )
      : img.copyResize(
          foto,
          height: lado,
          interpolation: img.Interpolation.average,
        );
}
