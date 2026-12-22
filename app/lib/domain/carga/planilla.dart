/// Cargar animales desde una planilla cualquiera (Excel o CSV): encontrar los
/// títulos, adivinar qué es cada columna, limpiar los valores, revisar y
/// armar lo que se va a guardar. Ver `docs/contexto/07-importar-excel.md`.
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/marca_lote.dart';
import 'plan_carga.dart';
import 'texto.dart';

/// Los datos de Muuva que puede traer una columna.
enum CampoPlanilla {
  numero('Identificación de fierro', [
    'identificacion de fierro',
    'identificacion',
    'numero',
    'nro',
    'n',
    'no',
    'num',
    'marca',
    'caravana',
  ]),
  sigla('Sigla de la identificación', [
    'sigla de la identificacion',
    'sigla',
    'dueno',
    'propietario',
    'identificacion fierro',
    'marca fierro',
    'fierro',
  ]),
  categoria('Categoría', ['categoria', 'que es', 'tipo', 'clase']),
  sexo('Sexo', ['sexo', 's', 'm/h', 'h/m']),
  arete('Arete', ['arete', 'tag', 'chapa']),
  nombre('Nombre', ['nombre']),
  nacimiento('Fecha de nacimiento', [
    'fecha de nacimiento',
    'nacimiento',
    'fecha nac',
    'f nac',
    'nac',
  ]),
  edad('Edad', ['edad', 'anos', 'meses']),
  raza('Raza', ['raza']),
  madre('Madre', ['madre', 'mama', 'nro madre']),
  lote('Lote', ['lote', 'grupo', 'serie', 'potrero']),
  sena('Seña', ['sena', 'senal', 'oreja']),
  fierro('Fierro puesto', [
    'fierro puesto',
    'marcado',
    'marcada',
    'con fierro',
  ]),
  peso('Peso', ['peso', 'ultimo peso', 'kg', 'kilos']),
  fechaPeso('Fecha del peso', [
    'fecha del peso',
    'fecha peso',
    'fecha de pesaje',
    'fecha pesaje',
    'pesado el',
  ]),
  reproductivo('Estado reproductivo', [
    'estado reproductivo',
    'reproduccion',
    'prenada',
    'tacto',
    'estado',
  ]);

  const CampoPlanilla(this.titulo, this.titulos);

  /// Como se muestra y como va en la plantilla.
  final String titulo;

  /// Títulos que se reconocen (normalizados), del más seguro al menos.
  final List<String> titulos;
}

/// Una hoja leída: filas de celdas (texto, número, fecha o `null`).
typedef Hoja = List<List<Object?>>;

/// La fila de títulos: la primera con al menos 3 celdas de texto (o la
/// primera, si ninguna tiene 3).
int filaDeTitulos(Hoja hoja) {
  for (var i = 0; i < hoja.length && i < 30; i++) {
    final textos = hoja[i].where(
      (c) => c is String && c.trim().isNotEmpty && numero(c) == null,
    );
    if (textos.length >= 3) return i;
  }
  return 0;
}

/// Qué campo es cada columna (índice → campo), adivinado por el título. Un
/// campo va a una sola columna: la de título más parecido. Una columna
/// "Marca" con sí/no es [CampoPlanilla.fierro], no la identificación.
Map<int, CampoPlanilla> adivinarColumnas(List<Object?> titulos, Hoja filas) {
  final candidatos = <(int, CampoPlanilla, int)>[];
  for (var i = 0; i < titulos.length; i++) {
    final t = normalizar(
      (texto(titulos[i]) ?? '').replaceAll(RegExp(r'[.:°º#]'), ' '),
    );
    if (t.isEmpty) continue;
    for (final campo in CampoPlanilla.values) {
      for (var j = 0; j < campo.titulos.length; j++) {
        final alias = campo.titulos[j];
        final puntos = t == alias
            ? 200 - j
            : (alias.length > 3 && t.contains(alias))
            ? 100 - j
            : 0;
        if (puntos > 0) candidatos.add((i, campo, puntos));
      }
    }
  }
  candidatos.sort((a, b) => b.$3.compareTo(a.$3));
  final columnas = <int, CampoPlanilla>{};
  for (final (i, campo, _) in candidatos) {
    if (columnas.containsKey(i) || columnas.containsValue(campo)) continue;
    var elegido = campo;
    if (campo == CampoPlanilla.numero && _esSiNo(filas, i)) {
      if (columnas.containsValue(CampoPlanilla.fierro)) continue;
      elegido = CampoPlanilla.fierro;
    }
    columnas[i] = elegido;
  }
  // Muchas planillas llaman "arete" al número del animal.
  if (!columnas.containsValue(CampoPlanilla.numero)) {
    for (final col in columnas.keys.toList()) {
      if (columnas[col] == CampoPlanilla.arete) {
        columnas[col] = CampoPlanilla.numero;
      }
    }
  }
  return columnas;
}

bool _esSiNo(Hoja filas, int columna) {
  var total = 0;
  var siNos = 0;
  for (final f in filas) {
    if (columna >= f.length) continue;
    final v = texto(f[columna]);
    if (v == null) continue;
    total++;
    if (siNo(v) != null && numero(v) == null) siNos++;
  }
  return total > 0 && siNos / total >= 0.8;
}

/// Una fila de la planilla con sus valores por campo (lo que se edita en la
/// vista previa).
class FilaPlanilla {
  const FilaPlanilla(this.numero, this.valores);

  /// Número de fila en la planilla (1 = la de títulos + 1).
  final int numero;
  final Map<CampoPlanilla, Object?> valores;

  FilaPlanilla con(CampoPlanilla campo, Object? valor) =>
      FilaPlanilla(numero, {...valores, campo: valor});

  String? texto(CampoPlanilla c) => switch (valores[c]) {
    final DateTime f => escribirDia(f),
    final v => _texto(v),
  };
}

String? _texto(Object? v) => texto(v);

/// Las filas de [hoja] debajo de [titulos], con las [columnas] elegidas. Las
/// filas vacías no van.
List<FilaPlanilla> filasDeHoja(
  Hoja hoja,
  int titulos,
  Map<int, CampoPlanilla> columnas,
) => [
  for (var i = titulos + 1; i < hoja.length; i++)
    if (hoja[i].any((c) => texto(c) != null))
      FilaPlanilla(i + 1, {
        for (final MapEntry(key: col, value: campo) in columnas.entries)
          campo: col < hoja[i].length ? hoja[i][col] : null,
      }),
];

// --- Limpieza ---

/// 'Vaquillona' → vaquilla; 'becerro' → ternero. `null` si no se entiende.
Categoria? leerCategoria(String? valor, Sexo? sexo) {
  final t = normalizar(valor ?? '');
  if (t.isEmpty) return null;
  bool es(List<String> ps) => ps.any(t.startsWith);
  if (es(['vaquill', 'tamber'])) return Categoria.vaquilla;
  if (es(['vaca'])) return Categoria.vaca;
  if (es(['ternera', 'becerra'])) return Categoria.ternera;
  if (es(['ternero', 'becerro', 'cria'])) {
    return sexo == Sexo.hembra ? Categoria.ternera : Categoria.ternero;
  }
  if (es(['torete', 'torillo'])) return Categoria.torete;
  if (es(['novill'])) return Categoria.novillo;
  if (es(['toro'])) return Categoria.toro;
  return null;
}

/// 'H', 'hembra', 'F' → hembra; 'M', 'macho' → macho.
Sexo? leerSexo(String? valor) {
  final t = normalizar(valor ?? '');
  if (t.isEmpty) return null;
  if (t == 'h' || t == 'f' || t.startsWith('hembr')) return Sexo.hembra;
  if (t == 'm' || t.startsWith('mach')) return Sexo.macho;
  return null;
}

/// Una fecha leída y si era ambigua (03/04/2020: se tomó día/mes).
typedef FechaLeida = ({DateTime fecha, bool ambigua});

/// Acepta fecha de Excel, su número de serie, `aaaa-mm-dd`, `dd/mm/aaaa` y
/// `dd-mm-aa`. `null` si no es una fecha.
FechaLeida? leerFecha(Object? valor) {
  if (valor is DateTime) return (fecha: soloDia(valor), ambigua: false);
  if (valor is num) {
    if (valor < 1 || valor > 80000) return null;
    return (fecha: sumarDias(dia(1899, 12, 30), valor.floor()), ambigua: false);
  }
  final t = texto(valor);
  if (t == null) return null;
  final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(t);
  if (iso != null) {
    return _armar(
      int.parse(iso[1]!),
      int.parse(iso[2]!),
      int.parse(iso[3]!),
      ambigua: false,
    );
  }
  final dmy = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{2,4})$')
      .firstMatch(t);
  if (dmy == null) return null;
  var a = int.parse(dmy[1]!);
  var b = int.parse(dmy[2]!);
  var anio = int.parse(dmy[3]!);
  if (anio < 100) anio += anio > 60 ? 1900 : 2000;
  var ambigua = a <= 12 && b <= 12 && a != b;
  if (b > 12 && a <= 12) {
    (a, b) = (b, a); // venía mes/día
    ambigua = false;
  }
  return _armar(anio, b, a, ambigua: ambigua);
}

FechaLeida? _armar(int anio, int mes, int d, {required bool ambigua}) {
  if (mes < 1 || mes > 12 || d < 1 || d > 31) return null;
  final f = dia(anio, mes, d);
  if (f.month != mes) return null;
  return (fecha: f, ambigua: ambigua);
}

/// Edad en meses: '3', '3 años', '3a' → 36; '18 meses', '18m' → 18;
/// '13-24' → 18 (rangos en meses); '<12' → 6; '>36' → 48.
int? leerEdadMeses(Object? valor) {
  if (valor is num) return (valor * 12).round();
  final t = normalizar(texto(valor) ?? '');
  if (t.isEmpty) return null;
  if (mesesRango[t] case final m?) return m;
  // 'más de 3 años', 'menos de 1 año', '1 a 2 años'.
  final palabras = RegExp(
    r'^(mas de|menos de)?\s*(\d+)(?:\s*a\s*(\d+))?\s*(anos?|a|meses|m)?$',
  ).firstMatch(t);
  if (palabras != null && (palabras[1] != null || palabras[3] != null)) {
    final enMeses = (palabras[4] ?? 'a').startsWith('m') ? 1 : 12;
    final a = int.parse(palabras[2]!) * enMeses;
    if (palabras[3] case final b?) return (a + int.parse(b) * enMeses) ~/ 2;
    return palabras[1] == 'mas de' ? a + 12 : a ~/ 2;
  }
  final rango = RegExp(r'^(\d+)\s*-\s*(\d+)$').firstMatch(t);
  if (rango != null) {
    return (int.parse(rango[1]!) + int.parse(rango[2]!)) ~/ 2;
  }
  final m = RegExp(r'^(\d+(?:[.,]\d+)?)\s*([a-z]*)').firstMatch(t);
  if (m == null) return null;
  final n = numero(m[1])!;
  final unidad = m[2]!;
  if (unidad.startsWith('m')) return n.round();
  if (unidad.isEmpty || unidad.startsWith('a')) return (n * 12).round();
  return null;
}

/// Rangos de edad escritos así ('<12', '>36').
const mesesRango = {'<12': 6, '>36': 48, '+36': 48};

// --- Revisión ---

/// Un dueño (sigla o nombre) que aparece en la planilla y su marca.
class DuenoPlanilla {
  const DuenoPlanilla({
    required this.valor,
    required this.marca,
    required this.yaEnFinca,
    required this.animales,
  });

  /// Lo que dice la planilla: 'EZ' o 'DUEÑO A'.
  final String valor;
  final Marca marca;
  final bool yaEnFinca;
  final int animales;
}

/// Una fila revisada: el animal que sale (si sale) y sus problemas.
class FilaRevisada {
  const FilaRevisada(this.fila, this.animal, this.problemas);

  final FilaPlanilla fila;
  final Animal? animal;
  final List<Revision> problemas;

  bool get entra => animal != null;
  bool get tieneAvisos => problemas.isNotEmpty;
}

/// La planilla revisada y lo que se cargará.
class RevisionPlanilla {
  const RevisionPlanilla({
    required this.filas,
    required this.duenos,
    required this.plan,
    required this.fechaAmbigua,
  });

  final List<FilaRevisada> filas;
  final List<DuenoPlanilla> duenos;
  final PlanCarga plan;

  /// Hubo alguna fecha como 03/04/2020: se tomó día/mes (se avisa una vez).
  final bool fechaAmbigua;

  int get entran => filas.where((f) => f.entra).length;
  int get afuera => filas.length - entran;
}

/// Revisa [filas] y arma el plan. [siglas] corrige la sigla de un dueño
/// (valor de la planilla → sigla). Los animales entran con
/// `fecha_registro` = [hoy]; el peso, con la fecha del peso o [hoy].
RevisionPlanilla revisarPlanilla(
  List<FilaPlanilla> filas, {
  required String fincaId,
  required DateTime hoy,
  required String Function() nuevoId,
  List<Marca> marcasFinca = const [],
  List<Lote> lotesFinca = const [],
  List<Animal> animalesFinca = const [],
  Map<String, String> siglas = const {},
}) {
  var fechaAmbigua = false;

  // Dueños → marcas.
  final duenos = <String, DuenoPlanilla>{};
  final conteo = <String, int>{};
  for (final f in filas) {
    final v = f.texto(CampoPlanilla.sigla)?.toUpperCase();
    if (v != null) conteo[v] = (conteo[v] ?? 0) + 1;
  }
  final usadas = {for (final m in marcasFinca) m.sigla.toUpperCase()};
  for (final valor in conteo.keys) {
    final corregida = siglas[valor]?.trim().toUpperCase();
    final existente = marcasFinca.where((m) {
      final s = m.sigla.toUpperCase();
      return s == (corregida ?? valor) ||
          (corregida == null && normalizar(m.duenoNombre) == normalizar(valor));
    }).firstOrNull;
    if (existente != null) {
      duenos[valor] = DuenoPlanilla(
        valor: valor,
        marca: existente,
        yaEnFinca: true,
        animales: conteo[valor]!,
      );
      continue;
    }
    final esSigla = valor.length <= 3;
    var sigla = corregida ?? (esSigla ? valor : sinTildes(valor)[0]);
    if (corregida == null && usadas.contains(sigla)) {
      sigla = sinTildes(valor).padRight(2, 'X').substring(0, 2);
    }
    usadas.add(sigla);
    duenos[valor] = DuenoPlanilla(
      valor: valor,
      marca: Marca(
        id: nuevoId(),
        fincaId: fincaId,
        sigla: sigla,
        duenoNombre: esSigla ? 'Dueño $sigla' : nombrePropio(valor),
      ),
      yaEnFinca: false,
      animales: conteo[valor]!,
    );
  }
  final unaMarca = marcasFinca.length == 1 && duenos.isEmpty
      ? marcasFinca.single
      : null;

  // Lotes.
  final lotes = <String, Lote>{
    for (final l in lotesFinca) normalizar(l.nombre): l,
  };
  final lotesNuevos = <Lote>[];
  String? loteDe(String? nombre) {
    if (nombre == null) return null;
    final clave = normalizar(nombre);
    return (lotes[clave] ??= () {
      final l = Lote(id: nuevoId(), fincaId: fincaId, nombre: nombre);
      lotesNuevos.add(l);
      return l;
    }()).id;
  }

  // Primera pasada: los animales.
  final usados = <String>{
    for (final a in animalesFinca)
      if (a.numero != null) '${a.marcaId}|${a.numero}',
  };
  final revisadas = <FilaRevisada>[];
  final eventos = <EventoACargar>[];
  for (final f in filas) {
    final problemas = <Revision>[];
    void problema(TipoRevision tipo, Gravedad g, String texto) => problemas.add(
      Revision(tipo: tipo, gravedad: g, texto: texto, fila: f.numero),
    );

    final marca =
        duenos[f.texto(CampoPlanilla.sigla)?.toUpperCase()]?.marca ?? unaMarca;
    final sexoLeido = leerSexo(f.texto(CampoPlanilla.sexo));
    final catTexto = f.texto(CampoPlanilla.categoria);
    var categoria = leerCategoria(catTexto, sexoLeido);
    final sexoMal = f.texto(CampoPlanilla.sexo) != null && sexoLeido == null;
    if (sexoMal) {
      problema(
        TipoRevision.categoriaRara,
        Gravedad.ambar,
        'El sexo "${f.texto(CampoPlanilla.sexo)}" no se entiende.',
      );
    }
    if (categoria == null) {
      problema(
        TipoRevision.categoriaRara,
        Gravedad.rojo,
        catTexto == null
            ? 'Falta la categoría.'
            : 'La categoría "$catTexto" no se entiende.',
      );
    } else if (sexoLeido != null && sexoLeido != categoria.sexo) {
      problema(
        TipoRevision.categoriaRara,
        Gravedad.rojo,
        'Dice ${categoria.nombre.toLowerCase()} pero el sexo es '
        '${sexoLeido == Sexo.hembra ? 'hembra' : 'macho'}.',
      );
      categoria = null;
    }
    if (marca == null) {
      problema(
        TipoRevision.faltaNumero,
        Gravedad.rojo,
        'Falta la sigla de la identificación (el dueño).',
      );
    }

    final esCria = categoria?.esCria ?? false;
    var numero = f
        .texto(CampoPlanilla.numero)
        ?.replaceAll(RegExp(r'\s'), '')
        .toUpperCase();
    var arete = f.texto(CampoPlanilla.arete);
    if (esCria && numero != null) {
      // A los terneros no se los marca: su número va al arete.
      arete ??= numero;
      numero = null;
    }
    if (!esCria && categoria != null && numero == null) {
      problema(
        TipoRevision.faltaNumero,
        Gravedad.rojo,
        'Falta la identificación de fierro.',
      );
    }
    if (numero != null &&
        marca != null &&
        usados.contains('${marca.id}|$numero')) {
      problema(
        TipoRevision.repetido,
        Gravedad.rojo,
        'Ya hay otro animal con la identificación ${marca.sigla} $numero.',
      );
    }

    DateTime? nacimiento;
    var aproximado = false;
    final nacValor = f.valores[CampoPlanilla.nacimiento];
    if (texto(nacValor) != null) {
      final leida = leerFecha(nacValor);
      if (leida == null) {
        problema(
          TipoRevision.fechaRara,
          Gravedad.ambar,
          'La fecha "${f.texto(CampoPlanilla.nacimiento)}" no se entiende.',
        );
      } else {
        nacimiento = leida.fecha;
        fechaAmbigua |= leida.ambigua;
      }
    }
    if (nacimiento == null) {
      final edad = f.valores[CampoPlanilla.edad];
      final meses = leerEdadMeses(edad);
      if (meses != null) {
        nacimiento = sumarMeses(hoy, -meses);
        aproximado = true;
      } else if (texto(edad) != null) {
        problema(
          TipoRevision.fechaRara,
          Gravedad.ambar,
          'La edad "${f.texto(CampoPlanilla.edad)}" no se entiende.',
        );
      }
    }

    final senaTexto = f.texto(CampoPlanilla.sena);
    final sena = siNo(senaTexto);
    if (senaTexto != null && sena == null) {
      problema(
        TipoRevision.senaRara,
        Gravedad.ambar,
        'La seña "$senaTexto" no es sí ni no.',
      );
    }

    final entra = !problemas.any((p) => p.gravedad == Gravedad.rojo);
    if (!entra) {
      revisadas.add(FilaRevisada(f, null, problemas));
      continue;
    }
    if (numero != null) usados.add('${marca!.id}|$numero');
    final animal = Animal(
      id: nuevoId(),
      fincaId: fincaId,
      marcaId: marca!.id,
      numero: numero,
      arete: arete,
      nombre: f.texto(CampoPlanilla.nombre),
      sexo: categoria!.sexo,
      raza: f.texto(CampoPlanilla.raza),
      fechaNacimiento: nacimiento,
      nacimientoAproximado: aproximado,
      categoriaAlRegistrar: categoria,
      fechaRegistro: hoy,
      loteInicialId: loteDe(f.texto(CampoPlanilla.lote)),
      tieneSena: sena ?? (senaTexto == null ? null : false),
      fierroPuesto: esCria ? false : siNo(f.texto(CampoPlanilla.fierro)),
      origen: OrigenAnimal.cargado,
    );
    revisadas.add(FilaRevisada(f, animal, problemas));

    final kg = numeroDe(f.valores[CampoPlanilla.peso]);
    if (kg != null && kg > 0) {
      final fechaPeso = leerFecha(f.valores[CampoPlanilla.fechaPeso])?.fecha;
      eventos.add(
        EventoACargar(
          id: nuevoId(),
          animalId: animal.id,
          fecha: fechaPeso ?? hoy,
          datos: DatosPesaje(kg: kg),
        ),
      );
    }
    final repro = normalizar(f.texto(CampoPlanilla.reproductivo) ?? '');
    final resultado = RegExp('^pren').hasMatch(repro)
        ? ResultadoPrenez.prenada
        : repro.startsWith('vac')
        ? ResultadoPrenez.vacia
        : null;
    if (resultado != null && categoria.sexo == Sexo.hembra && !esCria) {
      eventos.add(
        EventoACargar(
          id: nuevoId(),
          animalId: animal.id,
          fecha: hoy,
          datos: DatosPrenez(resultado: resultado),
        ),
      );
    }
  }

  // Segunda pasada: las madres.
  final todos = [...animalesFinca, for (final r in revisadas) ?r.animal];
  final marcas = [...marcasFinca, for (final d in duenos.values) d.marca];
  final siglaDe = {for (final m in marcas) m.id: m.sigla.toUpperCase()};
  final unaSigla = siglaDe.values.toSet().length == 1;
  for (var i = 0; i < revisadas.length; i++) {
    final r = revisadas[i];
    final madreTexto = r.fila.texto(CampoPlanilla.madre);
    if (madreTexto == null) continue;
    final buscado = madreTexto.toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
    final hembras = [
      for (final a in todos)
        if (a.sexo == Sexo.hembra && a.numero != null && a.id != r.animal?.id)
          a,
    ];
    var madre = hembras.where((a) {
      final completo = '${siglaDe[a.marcaId]} ${a.numero}';
      return buscado == completo ||
          buscado.replaceAll(' ', '') == completo.replaceAll(' ', '') ||
          (unaSigla && buscado == a.numero);
    }).firstOrNull;
    if (madre == null) {
      // Solo el número: sirve si es de una sola hembra (o de una sola del
      // mismo dueño que la cría).
      final mismoNumero = [
        for (final a in hembras)
          if (a.numero == buscado) a,
      ];
      final delDueno = [
        for (final a in mismoNumero)
          if (a.marcaId == r.animal?.marcaId) a,
      ];
      madre = mismoNumero.length == 1
          ? mismoNumero.single
          : delDueno.length == 1
          ? delDueno.single
          : null;
    }
    if (madre == null) {
      revisadas[i] = FilaRevisada(r.fila, r.animal, [
        ...r.problemas,
        Revision(
          tipo: TipoRevision.sinMadre,
          gravedad: Gravedad.ambar,
          texto:
              'La madre "$madreTexto" no está en la planilla ni en la '
              'finca: se carga sin madre.',
          fila: r.fila.numero,
        ),
      ]);
    } else if (r.animal case final a?) {
      revisadas[i] = FilaRevisada(r.fila, _conMadre(a, madre.id), r.problemas);
    }
  }

  final usadasMarcas = {for (final r in revisadas) ?r.animal?.marcaId};
  return RevisionPlanilla(
    filas: revisadas,
    duenos: duenos.values.toList(),
    fechaAmbigua: fechaAmbigua,
    plan: PlanCarga(
      marcas: [
        for (final d in duenos.values)
          if (!d.yaEnFinca && usadasMarcas.contains(d.marca.id)) d.marca,
      ],
      lotes: lotesNuevos,
      animales: [for (final r in revisadas) ?r.animal],
      eventos: eventos,
    ),
  );
}

/// El número de una celda (acepta coma decimal).
double? numeroDe(Object? v) => numero(v);

Animal _conMadre(Animal a, String madreId) => Animal(
  id: a.id,
  fincaId: a.fincaId,
  marcaId: a.marcaId,
  numero: a.numero,
  arete: a.arete,
  nombre: a.nombre,
  sexo: a.sexo,
  raza: a.raza,
  fechaNacimiento: a.fechaNacimiento,
  nacimientoAproximado: a.nacimientoAproximado,
  categoriaAlRegistrar: a.categoriaAlRegistrar,
  fechaRegistro: a.fechaRegistro,
  madreId: madreId,
  loteInicialId: a.loteInicialId,
  tieneSena: a.tieneSena,
  fierroPuesto: a.fierroPuesto,
  origen: a.origen,
);
