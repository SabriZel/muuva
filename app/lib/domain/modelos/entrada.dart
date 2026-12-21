/// Reglas de Entrar y de la Bienvenida que no necesitan servidor.
library;

final _correo = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
final _codigo = RegExp(r'^\d{6}$');

/// El correo como se guarda y se compara: sin espacios y en minúscula.
String limpiarCorreo(String correo) => correo.trim().toLowerCase();

/// `true` si [correo] parece un correo (algo@algo.algo).
bool correoValido(String correo) => _correo.hasMatch(limpiarCorreo(correo));

/// Solo los dígitos de lo escrito o pegado (el correo a veces trae
/// "123 456").
String soloDigitos(String texto) => texto.replaceAll(RegExp(r'\D'), '');

/// `true` si [codigo] tiene exactamente 6 dígitos.
bool codigoCompleto(String codigo) => _codigo.hasMatch(codigo);

/// El nombre para mostrar: el que dio Google, o la parte del correo antes
/// de la @ ("ernesto.zelada@…" → "Ernesto Zelada").
String nombreParaMostrar({required String correo, String? nombre}) {
  final dado = nombre?.trim() ?? '';
  if (dado.isNotEmpty) return dado;
  final usuario = limpiarCorreo(correo).split('@').first;
  final palabras = usuario
      .split(RegExp(r'[._\-+\d]+'))
      .where((p) => p.isNotEmpty)
      .map((p) => p[0].toUpperCase() + p.substring(1));
  final armado = palabras.join(' ');
  return armado.isEmpty ? usuario : armado;
}

/// Sigla de la primera marca de fierro, sacada del nombre del dueño:
/// las iniciales de las dos primeras palabras ("Ernesto Zelada" → "EZ"), o
/// las dos primeras letras si hay una sola ("Ernesto" → "ER"). Sin tildes.
/// Se cambia después en Ajustes.
String siglaInicial(String nombre) {
  final palabras = _sinTildes(nombre.toUpperCase())
      .split(RegExp(r'[^A-ZÑ]+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (palabras.isEmpty) return 'M';
  if (palabras.length == 1) {
    final p = palabras.first;
    return p.length >= 2 ? p.substring(0, 2) : p;
  }
  return palabras[0][0] + palabras[1][0];
}

String _sinTildes(String texto) {
  const de = 'ÁÉÍÓÚÜÀÈÌÒÙÂÊÎÔÛ';
  const a = 'AEIOUUAEIOUAEIOU';
  final buffer = StringBuffer();
  for (final letra in texto.split('')) {
    final i = de.indexOf(letra);
    buffer.write(i < 0 ? letra : a[i]);
  }
  return buffer.toString();
}
