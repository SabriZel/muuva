/// Reglas de Ajustes: nombres de categorías de la finca, lotes, marcas y
/// equipo.
library;

import 'dart:convert';

import '../modelos/animal.dart';
import '../modelos/entrada.dart';
import '../modelos/finca.dart';
import '../modelos/marca_lote.dart';
import 'inicio.dart' show pluralDe;

// ------------------------------------------------------------ categorías

/// Cómo se llama cada categoría en una finca. Solo cambia lo que se ve.
class NombresCategorias {
  const NombresCategorias([this.propios = const {}]);

  factory NombresCategorias.de(Finca? finca) =>
      NombresCategorias(finca?.nombresCategorias ?? const {});

  /// Los nombres que eligió la finca (las demás usan el de Muuva).
  final Map<Categoria, String> propios;

  /// "Vaquillona" o, si no se cambió, "Vaquilla".
  String nombre(Categoria c) => propios[c] ?? c.nombre;

  /// "Vaquillonas" o "Vaquillas".
  String plural(Categoria c) {
    final propio = propios[c];
    return propio == null ? pluralDe(c) : pluralizar(propio);
  }
}

/// Plural simple en castellano: "Vaquillona" → "Vaquillonas", "Torito" →
/// "Toritos", "Buey" → "Bueyes", "Reproductor" → "Reproductores".
String pluralizar(String palabra) {
  final p = palabra.trim();
  if (p.isEmpty) return p;
  final ultima = p[p.length - 1].toLowerCase();
  if ('aeiouáéó'.contains(ultima)) return '${p}s';
  if (ultima == 'z') return '${p.substring(0, p.length - 1)}ces';
  if (ultima == 's' || ultima == 'x') return p;
  return '${p}es';
}

/// Lee los nombres guardados (`{"vaquilla": "Vaquillona"}`). Lo que no se
/// entiende se ignora.
Map<Categoria, String> leerNombresCategorias(String? json) {
  if (json == null || json.trim().isEmpty) return const {};
  try {
    final mapa = jsonDecode(json);
    if (mapa is! Map) return const {};
    return {
      for (final c in Categoria.values)
        if (mapa[c.codigo] case final String n when n.trim().isNotEmpty)
          c: n.trim(),
    };
  } on FormatException {
    return const {};
  }
}

/// Los nombres para guardar, por código de categoría.
Map<String, String> nombresParaGuardar(Map<Categoria, String> nombres) => {
  for (final MapEntry(:key, :value) in nombres.entries)
    if (value.trim().isNotEmpty && value.trim() != key.nombre)
      key.codigo: value.trim(),
};

/// Revisa un nombre propio para [c]. Devuelve el error o `null`.
String? revisarNombreCategoria(
  Categoria c,
  String nombre,
  Map<Categoria, String> otros,
) {
  final limpio = nombre.trim();
  if (limpio.isEmpty) return null; // vacío = vuelve al de Muuva
  if (limpio.length > 20) return 'Que sea corto (hasta 20 letras).';
  final enUso = NombresCategorias(otros);
  for (final otra in Categoria.values) {
    if (otra == c) continue;
    if (enUso.nombre(otra).toLowerCase() == limpio.toLowerCase()) {
      return 'Ya se llama así otra categoría (${otra.nombre}).';
    }
  }
  return null;
}

// --------------------------------------------------------------- edades

/// Revisa las edades de la finca (las mismas cotas que el servidor).
String? revisarEdades({required int destete, required int adulto}) {
  if (destete < 1 || destete > 24) {
    return 'El destete va entre 1 y 24 meses.';
  }
  if (adulto < 6 || adulto > 60) return 'La edad adulta va entre 6 y 60 meses.';
  if (adulto <= destete) {
    return 'La edad adulta tiene que ser mayor que la del destete.';
  }
  return null;
}

// ---------------------------------------------------------------- lotes

/// Revisa el nombre de un lote. [lotes] son los activos de la finca.
String? revisarNombreLote(String nombre, List<Lote> lotes, {String? excepto}) {
  final limpio = nombre.trim();
  if (limpio.isEmpty) return 'Escribe el nombre del lote.';
  if (limpio.length > 40) return 'Que sea más corto (hasta 40 letras).';
  final repetido = lotes.any(
    (l) => l.id != excepto && l.nombre.toLowerCase() == limpio.toLowerCase(),
  );
  if (repetido) return 'Ya hay un lote que se llama así.';
  return null;
}

/// "Lote 2 · 48 animales".
String detalleDeLote(Lote l, int animales) {
  final cuantos = animales == 1 ? '1 animal' : '$animales animales';
  return l.paraQue == null ? cuantos : '${l.paraQue!.nombre} · $cuantos';
}

/// Un lote solo se archiva vacío.
String? revisarArchivar(int animales) => animales == 0
    ? null
    : 'Este lote tiene animales. Muévelos a otro lote antes de archivarlo.';

// --------------------------------------------------------------- marcas

/// La sigla como se guarda: sin espacios y en mayúsculas.
String limpiarSigla(String sigla) =>
    sigla.replaceAll(RegExp(r'\s'), '').toUpperCase();

/// Revisa una marca. [marcas] son las de la finca.
String? revisarMarca({
  required String sigla,
  required String dueno,
  required List<Marca> marcas,
  String? excepto,
}) {
  final s = limpiarSigla(sigla);
  if (s.isEmpty) return 'Escribe la sigla de la marca.';
  if (s.length > 4) return 'La sigla va con hasta 4 letras.';
  if (!RegExp(r'^[A-ZÑ0-9]+$').hasMatch(s)) {
    return 'La sigla lleva solo letras y números.';
  }
  if (dueno.trim().isEmpty) return 'Escribe el nombre del dueño.';
  if (marcas.any((m) => m.id != excepto && m.sigla == s)) {
    return 'Ya hay una marca $s en esta finca.';
  }
  return null;
}

// --------------------------------------------------------------- equipo

/// Los roles de una finca, con lo que puede hacer cada uno.
enum RolFinca {
  dueno('dueno', 'Dueño', 'Todo, también la plata y el equipo.'),
  capataz(
    'capataz',
    'Capataz',
    'Anota todo y maneja lotes y marcas. No ve precios.',
  ),
  peon(
    'peon',
    'Peón',
    'Anota lo del campo. No vende, no mueve lotes ni ve precios.',
  ),
  veterinario(
    'veterinario',
    'Veterinario',
    'Ve y anota sanidad y reproducción.',
  );

  const RolFinca(this.codigo, this.nombre, this.puede);

  final String codigo;
  final String nombre;

  /// Lo que puede hacer, en una línea.
  final String puede;

  static RolFinca? desdeCodigo(String? codigo) {
    for (final r in values) {
      if (r.codigo == codigo) return r;
    }
    return null;
  }

  /// Si puede cambiar el nombre, las edades y los nombres de la finca.
  bool get cambiaLaFinca => this == dueno;

  /// Si puede crear y editar lotes y marcas (el servidor dice lo mismo).
  bool get manejaLotesYMarcas => this == dueno || this == capataz;

  /// Si puede invitar y quitar acceso.
  bool get manejaElEquipo => this == dueno;
}

/// Revisa una invitación: correo válido y que no sea de alguien que ya
/// está o ya fue invitado.
String? revisarInvitacion({
  required String correo,
  required List<String> correosDelEquipo,
  required List<String> invitados,
}) {
  final c = limpiarCorreo(correo);
  if (!correoValido(c)) return 'Revisa el correo: parece que falta algo.';
  if (correosDelEquipo.map(limpiarCorreo).contains(c)) {
    return 'Esa persona ya está en el equipo.';
  }
  if (invitados.map(limpiarCorreo).contains(c)) {
    return 'Ya la invitaste. Entra con ese correo y queda adentro.';
  }
  return null;
}

/// Si [quien] puede quitarle el acceso a [a]: nunca a uno mismo, y nunca
/// al último dueño.
String? revisarQuitar({
  required String quien,
  required String a,
  required RolFinca rolDeA,
  required int duenosActivos,
}) {
  if (quien == a) return 'No puedes quitarte el acceso a ti.';
  if (rolDeA == RolFinca.dueno && duenosActivos <= 1) {
    return 'La finca tiene que tener al menos un dueño.';
  }
  return null;
}

/// Alguien del equipo de la finca.
class Miembro {
  const Miembro({
    required this.usuarioId,
    required this.nombre,
    required this.rol,
    this.correo,
  });

  final String usuarioId;
  final String nombre;
  final String? correo;
  final RolFinca rol;
}

/// Una invitación que todavía nadie aceptó.
class InvitacionPendiente {
  const InvitacionPendiente({
    required this.id,
    required this.correo,
    required this.rol,
  });

  final String id;
  final String correo;
  final RolFinca rol;
}
