/// Ayudas para leer lo que viene de una planilla o de otra app: textos con
/// espacios, números con coma, "SI"/"No", tildes y mayúsculas.
library;

/// El texto de [valor] sin espacios a los lados; `null` si está vacío.
String? texto(Object? valor) {
  if (valor == null) return null;
  final t = (valor is double && valor == valor.roundToDouble())
      ? valor.toInt().toString()
      : valor.toString().trim();
  return t.isEmpty ? null : t;
}

/// El número de [valor]: acepta 420, "420", "182,5" y "1.250,5".
double? numero(Object? valor) {
  if (valor is num) return valor.toDouble();
  var t = texto(valor);
  if (t == null) return null;
  t = t.replaceAll(RegExp(r'[^0-9,.\-]'), '');
  if (t.contains(',') && t.contains('.')) {
    t = t.replaceAll('.', '').replaceAll(',', '.');
  } else {
    t = t.replaceAll(',', '.');
  }
  return double.tryParse(t);
}

/// El número entero de [valor] (redondeado).
int? entero(Object? valor) => numero(valor)?.round();

/// "SI", "Sí", "si", "S", "x" → `true`; "NO", "N" → `false`; lo demás,
/// `null`.
bool? siNo(Object? valor) {
  final t = normalizar(texto(valor) ?? '');
  if (t.isEmpty) return null;
  if (const {'si', 's', 'x', 'yes', 'true', '1'}.contains(t)) return true;
  if (const {'no', 'n', 'false', '0'}.contains(t)) return false;
  return null;
}

/// Sin tildes ni diéresis (la ñ queda).
String sinTildes(String t) {
  const de = 'áéíóúüÁÉÍÓÚÜàèìòùÀÈÌÒÙ';
  const a = 'aeiouuAEIOUUaeiouAEIOU';
  final sb = StringBuffer();
  for (final c in t.split('')) {
    final i = de.indexOf(c);
    sb.write(i < 0 ? c : a[i]);
  }
  return sb.toString();
}

/// En minúscula, sin tildes, con la ñ como n y un solo espacio entre
/// palabras: para comparar títulos de columna y valores escritos de
/// distintas formas.
String normalizar(String t) =>
    sinTildes(t.toLowerCase())
        .replaceAll('ñ', 'n')
        .replaceAll(RegExp(r'[\s_]+'), ' ')
        .trim();

/// 'MARÍA JOSÉ' → 'María José'.
String nombrePropio(String t) => t
    .trim()
    .toLowerCase()
    .split(RegExp(r'\s+'))
    .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
    .join(' ');

/// 17 → '17'; 182.5 → '182,5'.
String formatoNumero(double n) {
  final r = (n * 10).round() / 10;
  return r == r.roundToDouble()
      ? r.toStringAsFixed(0)
      : r.toStringAsFixed(1).replaceAll('.', ',');
}
