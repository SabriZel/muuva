/// Mis animales (sección 3 de `02-pantallas.md`): cómo se nombra cada
/// animal, su píldora, el buscador, los filtros y la planilla para Excel.
library;

import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/marca_lote.dart';
import 'ajustes.dart' show NombresCategorias;
import 'animal_calculado.dart';
import 'estado.dart';
import 'reproductivo.dart';

/// Color de una píldora o del estado grande de la ficha. La pantalla lo
/// traduce a los colores de la marca.
enum TonoEstado { verde, ambar, rojo, gris }

/// Una etiqueta de estado con su color: "Preñada" en verde.
class PildoraEstado {
  const PildoraEstado(this.texto, this.tono);

  final String texto;
  final TonoEstado tono;

  @override
  bool operator ==(Object other) =>
      other is PildoraEstado && other.texto == texto && other.tono == tono;

  @override
  int get hashCode => Object.hash(texto, tono);

  @override
  String toString() => '$texto ($tono)';
}

/// Los filtros en chips. Los cinco primeros se ven siempre; el resto va en
/// "Más ▾".
enum FiltroAnimales {
  todas('Todas'),
  vacas('Vacas'),
  terneros('Terneros'),
  toros('Toros'),
  prenadas('Preñadas'),
  vaquillas('Vaquillas'),
  toretes('Toretes'),
  porParir('Por parir'),
  vacias('Vacías'),

  /// Vendidos, muertos y perdidos: no aparecen con ningún otro filtro.
  yaNoEstan('Ya no están');

  const FiltroAnimales(this.texto);

  final String texto;

  /// Los que van a la vista; los demás, en "Más ▾".
  bool get principal => index <= prenadas.index;

  /// Si [a] entra en este filtro.
  bool deja(AnimalCalculado a) {
    if (this == yaNoEstan) return !a.enFinca.estado.esta;
    if (!a.enFinca.estado.esta) return false;
    final c = a.categoria;
    final r = a.reproductivo.estado;
    return switch (this) {
      todas => true,
      vacas => c == Categoria.vaca,
      terneros => c.esCria,
      toros => c == Categoria.toro,
      prenadas => a.reproductivo.estaPrenada,
      vaquillas => c == Categoria.vaquilla,
      toretes => c == Categoria.torete,
      porParir => r == EstadoReproductivo.porParir,
      vacias => r == EstadoReproductivo.vacia,
      yaNoEstan => false,
    };
  }
}

/// Píldora de la lista según `04-reglas.md` (secciones 3 y 4). Las vacas y
/// vaquillas sin datos no llevan.
PildoraEstado? pildoraDe(AnimalCalculado a) {
  final fuera = _fuera(a.enFinca.estado, a.animal.sexo);
  if (fuera != null) return fuera;
  switch (a.categoria) {
    case Categoria.vaca || Categoria.vaquilla:
      return switch (a.reproductivo.estado) {
        EstadoReproductivo.prenada => const PildoraEstado(
          'Preñada',
          TonoEstado.verde,
        ),
        EstadoReproductivo.porParir => const PildoraEstado(
          'Por parir',
          TonoEstado.ambar,
        ),
        EstadoReproductivo.vacia => const PildoraEstado(
          'Vacía',
          TonoEstado.rojo,
        ),
        EstadoReproductivo.recienParida => const PildoraEstado(
          'Con cría al pie',
          TonoEstado.gris,
        ),
        EstadoReproductivo.servida => const PildoraEstado(
          'Servida',
          TonoEstado.gris,
        ),
        EstadoReproductivo.sinDatos => null,
      };
    case Categoria.ternero || Categoria.ternera:
      return const PildoraEstado('Al pie', TonoEstado.gris);
    case Categoria.toro:
      return const PildoraEstado('Activo', TonoEstado.gris);
    case Categoria.torete:
      return const PildoraEstado('Destetado', TonoEstado.gris);
    case Categoria.novillo:
      return const PildoraEstado('Novillo', TonoEstado.gris);
  }
}

PildoraEstado? _fuera(EstadoEnFinca estado, Sexo sexo) {
  final a = sexo == Sexo.hembra ? 'a' : 'o';
  return switch (estado) {
    EstadoEnFinca.enLaFinca => null,
    EstadoEnFinca.vendido => PildoraEstado('Vendid$a', TonoEstado.gris),
    EstadoEnFinca.murio => const PildoraEstado('Murió', TonoEstado.gris),
    EstadoEnFinca.perdido => PildoraEstado('Perdid$a', TonoEstado.gris),
    EstadoEnFinca.noAparece => const PildoraEstado(
      'No aparece',
      TonoEstado.ambar,
    ),
  };
}

/// El estado grande de la ficha: "Preñada · pare aprox. 12 ene", "Vacía
/// hace 5 meses", "Al pie de la 157". [madre] es la de la cría, si está.
PildoraEstado? estadoGrande(AnimalCalculado a, {Animal? madre}) {
  final s = a.enFinca;
  final desde = s.desde;
  if (!s.estado.esta) {
    final p = _fuera(s.estado, a.animal.sexo)!;
    if (desde == null) return p;
    final cuando = fechaCorta(desde, hoy: a.hoy);
    return PildoraEstado(
      s.estado == EstadoEnFinca.noAparece
          ? 'No aparece desde el $cuando'
          : '${p.texto} · $cuando',
      p.tono,
    );
  }
  final r = a.reproductivo;
  final fpp = r.fechaProbableParto;
  switch (r.estado) {
    case EstadoReproductivo.prenada || EstadoReproductivo.porParir:
      final palabra = r.estado == EstadoReproductivo.prenada
          ? 'Preñada'
          : 'Por parir';
      final tono = r.estado == EstadoReproductivo.prenada
          ? TonoEstado.verde
          : TonoEstado.ambar;
      return PildoraEstado(
        fpp == null
            ? '$palabra (fecha sin calcular)'
            : '$palabra · pare aprox. ${fechaCorta(fpp)}',
        tono,
      );
    case EstadoReproductivo.vacia:
      final d = r.desde;
      return PildoraEstado(
        d == null ? 'Vacía' : 'Vacía ${haceCuanto(d, a.hoy)}',
        TonoEstado.rojo,
      );
    case EstadoReproductivo.recienParida:
      final d = r.ultimoParto;
      return PildoraEstado(
        d == null
            ? 'Con cría al pie'
            : 'Con cría al pie · parió ${haceCuanto(d, a.hoy)}',
        TonoEstado.gris,
      );
    case EstadoReproductivo.servida:
      final d = r.desde;
      return PildoraEstado(
        d == null ? 'Servida' : 'Servida ${haceCuanto(d, a.hoy)}',
        TonoEstado.gris,
      );
    case EstadoReproductivo.sinDatos:
      break;
  }
  if (a.categoria.esCria) {
    final n = madre?.numero;
    return PildoraEstado(
      n == null ? 'Al pie de su madre' : 'Al pie de la $n',
      TonoEstado.gris,
    );
  }
  if (a.categoria == Categoria.vaca || a.categoria == Categoria.vaquilla) {
    return null;
  }
  return pildoraDe(a);
}

/// "hace 5 meses", "hace 1 mes", "hace 12 días", "hoy".
String haceCuanto(DateTime desde, DateTime hoy) {
  final meses = mesesCumplidos(desde, hoy);
  if (meses >= 1) return meses == 1 ? 'hace 1 mes' : 'hace $meses meses';
  final dias = diasEntre(desde, hoy);
  if (dias <= 0) return 'hoy';
  return dias == 1 ? 'hace 1 día' : 'hace $dias días';
}

/// "Ternero" o "Ternera" para una cría según su sexo.
String palabraCria(Sexo sexo) => sexo == Sexo.hembra ? 'Ternera' : 'Ternero';

/// Nombre para la lista: el suyo, "Ternero de la 157" si es una cría sin
/// número y se sabe la madre, o "Sin nombre".
String nombreEnLista(Animal a, {Animal? madre}) {
  final nombre = a.nombre;
  if (nombre != null && nombre.isNotEmpty) return nombre;
  final n = madre?.numero;
  if (a.numero == null && n != null) return '${palabraCria(a.sexo)} de la $n';
  return 'Sin nombre';
}

/// Título de la ficha: el nombre, "Marca 157" o "Ternero de la 157".
String tituloFicha(Animal a, {Animal? madre}) {
  final nombre = a.nombre;
  if (nombre != null && nombre.isNotEmpty) return nombre;
  final numero = a.numero;
  if (numero != null) return 'Identificación $numero';
  final n = madre?.numero;
  if (n != null) return '${palabraCria(a.sexo)} de la $n';
  return '${palabraCria(a.sexo)} sin marcar';
}

/// Una fila de Mis animales con todo lo que se muestra ya armado: se arma
/// una vez cuando cambian los datos, no al desplazar la lista.
class FilaAnimalLista {
  FilaAnimalLista({
    required this.calculado,
    required this.marca,
    required this.madre,
    required this.lote,
    this.nombres = const NombresCategorias(),
  }) : nombre = nombreEnLista(calculado.animal, madre: madre),
       pildora = pildoraDe(calculado),
       _clave = _claveDe(calculado.animal, marca);

  final AnimalCalculado calculado;
  final Marca? marca;
  final Animal? madre;
  final Lote? lote;

  /// Cómo llama la finca a cada categoría.
  final NombresCategorias nombres;

  /// "Vaca", o el nombre que le puso la finca ("Vaquillona").
  String get tipo => nombres.nombre(calculado.categoria);

  /// "Pinta", "Ternero de la 157" o "Sin nombre".
  final String nombre;
  final PildoraEstado? pildora;

  /// Lo que se compara con el buscador (sin mayúsculas ni tildes).
  final String _clave;

  Animal get animal => calculado.animal;
  String get id => calculado.id;
  String get sigla => marca?.sigla ?? '';

  /// "157", o "—" si todavía no tiene número.
  String get numeroTexto => animal.numero ?? '—';

  /// "Vaca · Arete 0457", o "Vaca · 6 años" si no tiene arete.
  String get detalle {
    final arete = animal.arete;
    if (arete != null && arete.isNotEmpty) return '$tipo · Arete $arete';
    return '$tipo · ${calculado.edad.texto(animal.sexo)}';
  }

  /// "Sí", "No" o "" si no se sabe.
  String get sena => switch (animal.tieneSena) {
    true => 'Sí',
    false => 'No',
    null => '',
  };

  /// "420 kg" o "".
  String get peso {
    final p = calculado.ultimoPeso;
    return p == null ? '' : textoKilos(p.kg);
  }

  /// Qué tan bien coincide con lo buscado [buscado] (ya normalizado):
  /// 0 = igual al número, arete, marca o nombre; 1 = empieza igual; 2 =
  /// lo contiene; `null` = no coincide.
  int? coincidencia(String buscado) {
    if (buscado.isEmpty) return 2;
    var mejor = 3;
    for (final parte in _clave.split('|')) {
      if (parte.isEmpty) continue;
      if (parte == buscado) return 0;
      if (parte.startsWith(buscado)) {
        mejor = 1;
      } else if (mejor > 2 && parte.contains(buscado)) {
        mejor = 2;
      }
    }
    return mejor == 3 ? null : mejor;
  }

  static String _claveDe(Animal a, Marca? m) {
    final numero = normalizarBusqueda(a.numero ?? '');
    final sigla = normalizarBusqueda(m?.sigla ?? '');
    return [
      numero,
      if (numero.isNotEmpty) '$sigla$numero',
      normalizarBusqueda(a.arete ?? ''),
      normalizarBusqueda(a.nombre ?? ''),
    ].join('|');
  }
}

/// Minúsculas, sin tildes ni espacios: "EZ 157" → "ez157", "Ñata" → "ñata".
String normalizarBusqueda(String texto) {
  const con = 'áéíóúüàèìòù';
  const sin = 'aeiouuaeiou';
  final b = StringBuffer();
  for (final ch in texto.toLowerCase().split('')) {
    if (ch.trim().isEmpty || ch == '-' || ch == '.') continue;
    final i = con.indexOf(ch);
    b.write(i < 0 ? ch : sin[i]);
  }
  return b.toString();
}

/// Arma las filas de todos los animales de la finca (también los que ya no
/// están), en el orden de la lista: por número, los sin número al final.
List<FilaAnimalLista> armarFilas(
  List<AnimalCalculado> animales, {
  required List<Marca> marcas,
  required List<Lote> lotes,
  NombresCategorias nombres = const NombresCategorias(),
}) {
  final porId = {for (final a in animales) a.id: a.animal};
  final marcasPorId = {for (final m in marcas) m.id: m};
  final lotesPorId = {for (final l in lotes) l.id: l};
  final filas = [
    for (final a in animales)
      FilaAnimalLista(
        calculado: a,
        marca: marcasPorId[a.animal.marcaId],
        madre: porId[a.animal.madreId],
        lote: lotesPorId[a.loteId],
        nombres: nombres,
      ),
  ]..sort(compararFilas);
  return filas;
}

/// Orden de la lista: por número (como número: 75 antes que 157), después
/// por marca; las crías sin número al final, por el número de la madre.
int compararFilas(FilaAnimalLista a, FilaAnimalLista b) {
  final na = a.animal.numero, nb = b.animal.numero;
  if ((na == null) != (nb == null)) return na == null ? 1 : -1;
  var c = _compararNumero(
    na ?? a.madre?.numero ?? '',
    nb ?? b.madre?.numero ?? '',
  );
  if (c != 0) return c;
  c = a.sigla.compareTo(b.sigla);
  if (c != 0) return c;
  return a.id.compareTo(b.id);
}

int _compararNumero(String a, String b) {
  final ia = int.tryParse(a), ib = int.tryParse(b);
  if (ia != null && ib != null && ia != ib) return ia.compareTo(ib);
  if ((ia == null) != (ib == null)) return ia == null ? 1 : -1;
  return a.compareTo(b);
}

/// Lo que eligió la persona en Mis animales.
class FiltrosLista {
  const FiltrosLista({
    this.filtro = FiltroAnimales.todas,
    this.buscado = '',
    this.marcaId,
    this.loteId,
    this.ids,
  });

  final FiltroAnimales filtro;
  final String buscado;

  /// `null` = todos los dueños.
  final String? marcaId;

  /// `null` = todos los lotes.
  final String? loteId;

  /// Solo estos animales (los de un aviso de Inicio), estén o no en la
  /// finca: reemplaza a [filtro]. `null` = sin esta limitación.
  final Set<String>? ids;

  FiltrosLista con({
    FiltroAnimales? filtro,
    String? buscado,
    String? Function()? marcaId,
    String? Function()? loteId,
  }) => FiltrosLista(
    filtro: filtro ?? this.filtro,
    buscado: buscado ?? this.buscado,
    marcaId: marcaId == null ? this.marcaId : marcaId(),
    loteId: loteId == null ? this.loteId : loteId(),
    ids: filtro != null ? null : ids,
  );
}

/// Las filas que se ven con [filtros]. Con algo en el buscador, primero
/// las que coinciden exacto ("157" → la 157 antes que la 1157).
List<FilaAnimalLista> filtrarFilas(
  List<FilaAnimalLista> filas,
  FiltrosLista filtros,
) {
  final buscado = normalizarBusqueda(filtros.buscado);
  final quedan = <(int, int, FilaAnimalLista)>[];
  for (var i = 0; i < filas.length; i++) {
    final f = filas[i];
    if (filtros.ids case final ids?) {
      if (!ids.contains(f.id)) continue;
    } else if (!filtros.filtro.deja(f.calculado)) {
      continue;
    }
    if (filtros.marcaId != null && f.animal.marcaId != filtros.marcaId) {
      continue;
    }
    if (filtros.loteId != null && f.calculado.loteId != filtros.loteId) {
      continue;
    }
    final nivel = f.coincidencia(buscado);
    if (nivel == null) continue;
    quedan.add((nivel, i, f));
  }
  if (buscado.isNotEmpty) {
    quedan.sort((a, b) {
      final c = a.$1.compareTo(b.$1);
      return c != 0 ? c : a.$2.compareTo(b.$2);
    });
  }
  return [for (final q in quedan) q.$3];
}

/// Animales en la finca de cada marca: "EZ · Ernesto · 205".
Map<String, int> contarPorMarca(List<FilaAnimalLista> filas) {
  final cuenta = <String, int>{};
  for (final f in filas) {
    if (!f.calculado.enFinca.estado.esta) continue;
    cuenta.update(f.animal.marcaId, (n) => n + 1, ifAbsent: () => 1);
  }
  return cuenta;
}

/// Los de [ids] que no están ya en [loteNuevoId] (para no anotar un
/// movimiento que no mueve nada).
List<String> paraMover(
  List<FilaAnimalLista> filas,
  Set<String> ids,
  String loteNuevoId,
) => [
  for (final f in filas)
    if (ids.contains(f.id) && f.calculado.loteId != loteNuevoId) f.id,
];

/// La planilla de "Descargar Excel": encabezado y una fila por animal, en
/// el orden en que se ven.
List<List<Object>> planillaAnimales(List<FilaAnimalLista> filas) => [
  const [
    'Identificación',
    'Número',
    'Dueño',
    'Arete',
    'Nombre',
    'Tipo',
    'Sexo',
    'Edad',
    'Peso (kg)',
    'Fecha del peso',
    'Lote',
    'Seña',
    'Estado',
  ],
  for (final f in filas)
    [
      f.sigla,
      f.animal.numero ?? '',
      f.marca?.duenoNombre ?? '',
      f.animal.arete ?? '',
      f.animal.nombre ?? '',
      f.tipo,
      f.animal.sexo == Sexo.hembra ? 'Hembra' : 'Macho',
      f.calculado.edad.texto(f.animal.sexo),
      f.calculado.ultimoPeso?.kg ?? '',
      switch (f.calculado.ultimoPeso) {
        final p? => escribirDia(p.fecha),
        null => '',
      },
      f.lote?.nombre ?? '',
      f.sena,
      f.pildora?.texto ?? '',
    ],
];
