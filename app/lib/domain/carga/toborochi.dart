/// Traduce la copia de Toborochi (`datos.json` del ZIP) a Muuva. Las reglas
/// están en `docs/contexto/07-importar-excel.md` ("Cargar desde Toborochi").
library;

import '../calculos/nuevo_animal.dart' show diasPartoCercano;
import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/marca_lote.dart';
import 'plan_carga.dart';
import 'texto.dart';

/// Un dueño de Toborochi y la marca que tendrá en Muuva.
class DuenoToborochi {
  const DuenoToborochi({
    required this.clave,
    required this.nombre,
    required this.sigla,
    required this.conFierro,
    required this.animales,
    required this.yaEnFinca,
  });

  /// Como viene en Toborochi: 'DUEÑO A'.
  final String clave;

  /// 'Dueño A'
  final String nombre;
  final String sigla;
  final bool conFierro;
  final int animales;

  /// La sigla ya es una marca de la finca: se usa esa.
  final bool yaEnFinca;
}

/// Lo que se corrige en la vista previa antes de cargar.
class AjustesToborochi {
  const AjustesToborochi({
    this.siglas = const {},
    this.conFierro = const {},
    this.numeros = const {},
  });

  /// Clave del dueño → sigla.
  final Map<String, String> siglas;

  /// Clave del dueño → tiene fierro propio.
  final Map<String, bool> conFierro;

  /// Clave del animal → identificación de fierro corregida.
  final Map<String, String> numeros;

  AjustesToborochi conSigla(String dueno, String sigla) => AjustesToborochi(
    siglas: {...siglas, dueno: sigla},
    conFierro: conFierro,
    numeros: numeros,
  );

  AjustesToborochi conFierroDe(String dueno, {required bool tiene}) =>
      AjustesToborochi(
        siglas: siglas,
        conFierro: {...conFierro, dueno: tiene},
        numeros: numeros,
      );

  AjustesToborochi conNumero(String animal, String numero) => AjustesToborochi(
    siglas: siglas,
    conFierro: conFierro,
    numeros: {...numeros, animal: numero},
  );
}

/// Lo que decía Toborochi, para compararlo con Muuva después de cargar.
class ReferenciaToborochi {
  const ReferenciaToborochi({
    required this.enCampo,
    required this.vendidos,
    required this.muertos,
    required this.reproPorAnimal,
    required this.ultimoPesoPorAnimal,
  });

  final int enCampo;
  final int vendidos;
  final int muertos;

  /// Id en Muuva → estado reproductivo en Toborochi ('Preñada', 'Con cría',
  /// 'Vacía', 'Servida', 'Malparida'), solo de los animales en el campo.
  final Map<String, String> reproPorAnimal;

  /// Id en Muuva → último peso en Toborochi.
  final Map<String, double> ultimoPesoPorAnimal;

  int cuantos(String repro) =>
      reproPorAnimal.values.where((r) => r == repro).length;
}

/// La copia traducida: lo que se va a cargar y lo que hay que revisar.
class TraduccionToborochi {
  const TraduccionToborochi({
    required this.finca,
    required this.fecha,
    required this.duenos,
    required this.plan,
    required this.revisiones,
    required this.referencia,
    required this.nombres,
    required this.noSeCargan,
  });

  /// Nombre de la finca en Toborochi.
  final String finca;

  /// Cuándo se hizo la copia.
  final DateTime? fecha;
  final List<DuenoToborochi> duenos;
  final PlanCarga plan;
  final List<Revision> revisiones;
  final ReferenciaToborochi referencia;

  /// Id en Muuva → 'M 157 (Pinta)', para mostrar.
  final Map<String, String> nombres;

  /// Lo que Toborochi tenía y no se carga: 'Proveedores' → 5.
  final Map<String, int> noSeCargan;

  bool get puedeCargar => plan.animales.isNotEmpty;
  int get rojas => revisiones.where((r) => r.gravedad == Gravedad.rojo).length;
}

/// Edad aproximada de Toborochi → meses antes de `edadRef`.
const mesesPorRango = {'<12': 6, '13-24': 18, '25-36': 30, '>36': 48};

/// Una preñez del inventario a estos días o menos de un parto no puede ser:
/// queda solo en la nota.
const diasSinTactoTrasParto = 45;

/// Animales grandes con "Marca: SI" que hacen falta para suponer que un
/// dueño de Toborochi tiene fierro propio.
const minimoConFierro = 2;

/// Notas que solo dicen de dónde vino el dato: no se cargan.
final _soloProcedencia = RegExp(
  r'^(del )?(inventario|hoja de papel|planilla.*)$',
);

/// Palabras de vacunas de verdad (lo demás, anotado como vacuna, es otra
/// cosa: ver "Vacunas que no son vacunas" en `07-importar-excel.md`).
const _vacunas = [
  'vacun',
  'aftosa',
  'rabia',
  'carbun',
  'clostri',
  'brucel',
  'triple',
  'leptos',
  'mancha',
  'polivalente',
  'edema',
  'botul',
  'ibr',
  'dvb',
];

/// Traduce [json] (el `datos.json` de la copia) para la finca [fincaId].
/// [marcasFinca], [lotesFinca] y [animalesFinca] son lo que ya hay: las
/// marcas y lotes con el mismo nombre se usan, y no se repiten
/// identificaciones. Lanza [FormatException] si no es una copia de Toborochi.
TraduccionToborochi traducirToborochi(
  Map<String, Object?> json, {
  required String fincaId,
  required String Function() nuevoId,
  List<Marca> marcasFinca = const [],
  List<Lote> lotesFinca = const [],
  List<Animal> animalesFinca = const [],
  AjustesToborochi ajustes = const AjustesToborochi(),
}) {
  if (json['app'] != 'Toborochi' || json['filas'] is! List) {
    throw const FormatException('Este archivo no es una copia de Toborochi.');
  }
  final filas = <String, List<_Fila>>{};
  for (final f in json['filas']! as List) {
    if (f is! Map) continue;
    final fila = _Fila(
      f['c']?.toString() ?? '',
      f['i']?.toString() ?? '',
      (f['d'] as Map? ?? const {}).cast<String, Object?>(),
    );
    (filas[fila.coleccion] ??= []).add(fila);
  }
  List<_Fila> de(String c) => filas[c] ?? const [];

  final t = _Traductor(
    fincaId: fincaId,
    nuevoId: nuevoId,
    marcasFinca: marcasFinca,
    lotesFinca: lotesFinca,
    animalesFinca: animalesFinca,
    ajustes: ajustes,
  );
  final config = de('config').where((f) => f.id == 'general').firstOrNull;
  t
    ..duenos(de('animales'), config)
    ..lotes(de('animales'))
    ..animales(de('animales'), de('eventos'))
    ..eventos(de('eventos'))
    ..prenecesDelInventario()
    ..inseminaciones(de('insem'))
    ..partosQueFaltan()
    ..ventas(de('movs'))
    ..bajas()
    ..notasDeAnimales()
    ..fotos(de('fotos'))
    ..pesosRaros();

  final destete = entero(config?.datos['desteteMeses']);
  return TraduccionToborochi(
    finca: texto(json['finca']) ?? 'Finca',
    fecha: switch (texto(json['fecha'])) {
      final f? => DateTime.tryParse(f) == null ? null : leerDia(f),
      null => null,
    },
    duenos: t.listaDuenos,
    plan: PlanCarga(
      marcas: t.marcasNuevas,
      lotes: t.lotesNuevos,
      animales: t.animalesPlan,
      eventos: t.eventosPlan,
      fotos: t.fotosPlan,
      edadDesteteMeses: destete,
    ),
    revisiones: t.revisiones,
    referencia: t.referencia(),
    nombres: t.nombres,
    noSeCargan: {
      for (final (c, nombre) in const [
        ('proveedores', 'Proveedores'),
        ('tareas', 'Tareas'),
        ('ventas', 'Listas de venta'),
      ])
        if (de(c).isNotEmpty) nombre: de(c).length,
      if (config?.datos['plan'] is List)
        'Plan sanitario': (config!.datos['plan']! as List).length,
      if (de('config').any((f) => f.id == 'pastos')) 'Pastos': 1,
    },
  );
}

class _Fila {
  const _Fila(this.coleccion, this.id, this.datos);
  final String coleccion;
  final String id;
  final Map<String, Object?> datos;

  String? operator [](String clave) => texto(datos[clave]);
}

class _Traductor {
  _Traductor({
    required this.fincaId,
    required this.nuevoId,
    required this.marcasFinca,
    required this.lotesFinca,
    required this.animalesFinca,
    required this.ajustes,
  });

  final String fincaId;
  final String Function() nuevoId;
  final List<Marca> marcasFinca;
  final List<Lote> lotesFinca;
  final List<Animal> animalesFinca;
  final AjustesToborochi ajustes;

  final listaDuenos = <DuenoToborochi>[];
  final marcasNuevas = <Marca>[];
  final lotesNuevos = <Lote>[];
  final animalesPlan = <Animal>[];
  final eventosPlan = <EventoACargar>[];
  final fotosPlan = <FotoACargar>[];
  final revisiones = <Revision>[];
  final nombres = <String, String>{};

  /// Clave del dueño → marca.
  final _marcaDe = <String, Marca>{};

  /// Serie → lote.
  final _loteDe = <String, String>{};

  /// Clave del animal en Toborochi → id en Muuva.
  final _idDe = <String, String>{};

  /// Las filas de Toborochi de los animales cargados, por id en Muuva.
  final _filaDe = <String, _Fila>{};

  final _prenecesDelInventario = <(String, DateTime)>[];

  /// Pesos de Toborochi por id en Muuva.
  final _pesos = <String, List<PesoFechado>>{};

  // --- Dueños, marcas y lotes ---

  void duenos(List<_Fila> animales, _Fila? config) {
    final orden = <String>[
      for (final d in (config?.datos['duenos'] as List?) ?? const [])
        ?texto(d)?.toUpperCase(),
    ];
    final cuantos = <String, int>{};
    // Animales grandes de cada dueño con "Marca: SI" y con "Marca: NO".
    final marcadosSi = <String, int>{};
    final marcadosNo = <String, int>{};
    for (final a in animales) {
      final d = a['dueno']?.toUpperCase();
      if (d == null) continue;
      if (!orden.contains(d)) orden.add(d);
      cuantos[d] = (cuantos[d] ?? 0) + 1;
      if (a['cat'] == 'TERNERO') continue;
      final marca = a['marca']?.toUpperCase();
      if (marca == 'SI') marcadosSi[d] = (marcadosSi[d] ?? 0) + 1;
      if (marca == 'NO') marcadosNo[d] = (marcadosNo[d] ?? 0) + 1;
    }
    // Toborochi no dice qué dueños tienen fierro propio. Se supone que lo
    // tiene si al menos [minimoConFierro] animales grandes suyos dicen
    // "Marca: SI" y son más de la mitad; si no, entra sin fierro (un animal
    // suelto marcado puede ser un error o un fierro ajeno).
    bool tieneFierro(String d) {
      final si = marcadosSi[d] ?? 0;
      return si >= minimoConFierro && si > (marcadosNo[d] ?? 0);
    }

    final usadas = <String>{};
    for (final clave in orden) {
      if (!cuantos.containsKey(clave)) continue;
      final nombre = nombrePropio(clave);
      final conFierro = ajustes.conFierro[clave] ?? tieneFierro(clave);
      var sigla = ajustes.siglas[clave]?.trim().toUpperCase();
      if (sigla == null || sigla.isEmpty) {
        sigla = _siglaSugerida(nombre, conFierro: conFierro);
        if (usadas.contains(sigla)) {
          sigla = sinTildes(nombre)
              .toUpperCase()
              .padRight(2, 'X')
              .substring(0, 2);
        }
      }
      usadas.add(sigla);
      final existente = marcasFinca
          .where((m) => m.sigla.toUpperCase() == sigla)
          .firstOrNull;
      final marca =
          existente ??
          Marca(
            id: nuevoId(),
            fincaId: fincaId,
            sigla: sigla,
            duenoNombre: nombre,
            conFierro: conFierro,
          );
      if (existente == null) marcasNuevas.add(marca);
      _marcaDe[clave] = marca;
      listaDuenos.add(
        DuenoToborochi(
          clave: clave,
          nombre: nombre,
          sigla: marca.sigla,
          conFierro: marca.conFierro,
          animales: cuantos[clave]!,
          yaEnFinca: existente != null,
        ),
      );
    }
  }

  void lotes(List<_Fila> animales) {
    for (final a in animales) {
      final serie = a['serie'];
      if (serie == null || _loteDe.containsKey(normalizar(serie))) continue;
      final existente = lotesFinca
          .where((l) => normalizar(l.nombre) == normalizar(serie))
          .firstOrNull;
      final lote =
          existente ?? Lote(id: nuevoId(), fincaId: fincaId, nombre: serie);
      if (existente == null) lotesNuevos.add(lote);
      _loteDe[normalizar(serie)] = lote.id;
    }
  }

  // --- Animales ---

  void animales(List<_Fila> filas, List<_Fila> eventos) {
    final primerEvento = <String, DateTime>{};
    for (final e in eventos) {
      final animal = e['animal'];
      final f = _dia(e['f']);
      if (animal == null || f == null) continue;
      final antes = primerEvento[animal];
      if (antes == null || f.isBefore(antes)) primerEvento[animal] = f;
    }
    final usados = <String>{
      for (final a in animalesFinca)
        if (a.numero != null) '${a.marcaId}|${a.numero}',
    };
    final madres = <String, String>{};

    for (final f in filas) {
      final marca = _marcaDe[f['dueno']?.toUpperCase()];
      final cat = f['cat']?.toUpperCase();
      var sexo = switch (f['sexo']?.toUpperCase()) {
        'H' => Sexo.hembra,
        'M' => Sexo.macho,
        _ => null,
      };
      final nivel = switch (cat) {
        'TERNERO' || 'TERNERA' => 0,
        'TAMBERA' || 'VAQUILLA' || 'TORILLO' || 'TORETE' => 1,
        'VACA' || 'TORO' || 'NOVILLO' => 2,
        _ => null,
      };
      final apodo = _apodo(f, marca);
      if (marca == null || nivel == null) {
        revisiones.add(
          Revision(
            tipo: TipoRevision.categoriaRara,
            gravedad: Gravedad.rojo,
            texto: marca == null
                ? '$apodo no tiene dueño: no se carga.'
                : '$apodo dice "${f['cat']}": no se entiende qué es. '
                      'No se carga.',
            clave: f.id,
          ),
        );
        continue;
      }
      final sexoDeCat = switch (cat) {
        'VACA' || 'TAMBERA' || 'VAQUILLA' || 'TERNERA' => Sexo.hembra,
        'TORO' || 'TORILLO' || 'TORETE' || 'NOVILLO' => Sexo.macho,
        _ => null,
      };
      if (sexo == null || (sexoDeCat != null && sexo != sexoDeCat)) {
        revisiones.add(
          Revision(
            tipo: TipoRevision.categoriaRara,
            gravedad: Gravedad.ambar,
            texto:
                '$apodo dice ${f['cat']} pero el sexo es "${f['sexo']}". '
                'Se cargó como ${sexoDeCat == Sexo.macho ? 'macho' : 'hembra'}.',
            clave: f.id,
          ),
        );
        sexo = sexoDeCat ?? Sexo.hembra;
      }
      final categoria = switch ((nivel, sexo)) {
        (0, Sexo.hembra) => Categoria.ternera,
        (0, Sexo.macho) => Categoria.ternero,
        (1, Sexo.hembra) => Categoria.vaquilla,
        (1, Sexo.macho) => Categoria.torete,
        (_, Sexo.hembra) => Categoria.vaca,
        _ => cat == 'NOVILLO' ? Categoria.novillo : Categoria.toro,
      };

      final esCria = categoria.esCria;
      String? numero;
      if (!esCria) {
        numero = (ajustes.numeros[f.id] ?? f['arete'] ?? '')
            .replaceAll(RegExp(r'\s'), '')
            .toUpperCase();
        if (numero.isEmpty) {
          revisiones.add(
            Revision(
              tipo: TipoRevision.faltaNumero,
              gravedad: Gravedad.rojo,
              texto:
                  '$apodo no tiene identificación de fierro. '
                  'Escríbela para cargarlo.',
              clave: f.id,
            ),
          );
          continue;
        }
        if (!usados.add('${marca.id}|$numero')) {
          revisiones.add(
            Revision(
              tipo: TipoRevision.repetido,
              gravedad: Gravedad.rojo,
              texto:
                  'Ya hay otro animal con la identificación '
                  '${marca.sigla} $numero. Corrígela para cargarlo.',
              clave: f.id,
            ),
          );
          continue;
        }
        if (RegExp(r'^0+$').hasMatch(numero)) {
          revisiones.add(
            Revision(
              tipo: TipoRevision.numeroRaro,
              gravedad: Gravedad.ambar,
              texto:
                  '$apodo tiene la identificación "$numero". '
                  'Corrígela acá o después en Editar datos.',
              clave: f.id,
            ),
          );
        }
      }

      final bool? fierro;
      if (esCria) {
        fierro = false;
        if (f['marca']?.toUpperCase() == 'SI') {
          revisiones.add(
            Revision(
              tipo: TipoRevision.terneroMarcado,
              gravedad: Gravedad.ambar,
              texto:
                  '$apodo dice "Marca: SI", pero a los terneros no se los '
                  'marca. Se cargó con "Fierro puesto: No".',
              clave: f.id,
            ),
          );
        }
      } else {
        fierro = siNo(f['marca']);
      }

      final registro = _dia(f['edadRef']);
      DateTime? nacimiento;
      var aproximado = false;
      if (_dia(f['nac']) case final nac?) {
        nacimiento = nac;
      } else if (mesesPorRango[f['edadAprox']] case final meses?
          when registro != null) {
        nacimiento = sumarMeses(registro, -meses);
        aproximado = true;
      }
      var fechaRegistro =
          [registro, primerEvento[f.id]].nonNulls.fold<DateTime?>(
            null,
            (a, b) => a == null || b.isBefore(a) ? b : a,
          ) ??
          nacimiento ??
          dia(2000, 1, 1);
      if (nacimiento != null && fechaRegistro.isBefore(nacimiento)) {
        fechaRegistro = nacimiento;
      }

      final id = nuevoId();
      _idDe[f.id] = id;
      _filaDe[id] = f;
      if (f['madre'] case final m?) madres[id] = m;
      nombres[id] = _apodo(f, marca, numero: numero);
      animalesPlan.add(
        Animal(
          id: id,
          fincaId: fincaId,
          marcaId: marca.id,
          numero: numero,
          arete: esCria ? f['arete'] : f['areteN'],
          nombre: f['nombre'],
          sexo: sexo,
          fechaNacimiento: nacimiento,
          nacimientoAproximado: aproximado,
          categoriaAlRegistrar: categoria,
          fechaRegistro: fechaRegistro,
          loteInicialId: switch (f['serie']) {
            final s? => _loteDe[normalizar(s)],
            null => null,
          },
          tieneSena: siNo(f['sena']),
          fierroPuesto: fierro,
          origen: OrigenAnimal.cargado,
        ),
      );
    }

    // Las madres, ya con todos los ids.
    for (var i = 0; i < animalesPlan.length; i++) {
      final a = animalesPlan[i];
      final clave = madres[a.id];
      if (clave == null) continue;
      final madreId = _idDe[clave];
      if (madreId == null) {
        revisiones.add(
          Revision(
            tipo: TipoRevision.sinMadre,
            gravedad: Gravedad.ambar,
            texto: 'No se encontró la madre de ${nombres[a.id]}.',
            animalId: a.id,
            clave: _filaDe[a.id]?.id,
          ),
        );
        continue;
      }
      animalesPlan[i] = _conMadre(a, madreId);
    }
  }

  // --- Eventos ---

  void eventos(List<_Fila> filas) {
    final ignorados = <String, int>{};
    for (final e in filas) {
      final id = _idDe[e['animal']];
      final fecha = _dia(e['f']);
      if (id == null || fecha == null) {
        ignorados['sin animal o sin fecha'] =
            (ignorados['sin animal o sin fecha'] ?? 0) + 1;
        continue;
      }
      void agregar(DatosEvento datos, {DateTime? en}) => eventosPlan.add(
        EventoACargar(
          id: nuevoId(),
          animalId: id,
          fecha: en ?? fecha,
          datos: datos,
        ),
      );
      void notaDe(String que) {
        final nota = e['nota'];
        if (nota != null && !_soloProcedencia.hasMatch(normalizar(nota))) {
          agregar(DatosNota(texto: '$que: $nota'));
        }
      }

      switch (e['t']) {
        case 'peso':
          final kg = numero(e.datos['kg']);
          if (kg == null || kg <= 0) continue;
          agregar(DatosPesaje(kg: kg));
          (_pesos[id] ??= []).add((fecha: fecha, kg: kg));
          notaDe('Al pesar');
        case 'parto':
          agregar(
            DatosParto(
              criaId: _idDe[e['cria']],
              sexo: switch (e['sexo']?.toUpperCase()) {
                'H' => Sexo.hembra,
                'M' => Sexo.macho,
                _ => null,
              },
              nacioVivo: siNo(e['vivo']) ?? true,
            ),
          );
          notaDe('Parto');
        case 'diagnostico':
          final resultado = _resultado(e['res']);
          if (resultado == null) {
            agregar(
              DatosNota(
                texto:
                    'Diagnóstico: ${e['res'] ?? 'sin '
                            'resultado'}',
              ),
            );
          } else {
            agregar(DatosPrenez(resultado: resultado));
          }
          notaDe('Diagnóstico');
        case 'servicio':
          agregar(_servicio(e));
          notaDe('Servicio');
        case 'vacuna':
          _vacuna(e, id, fecha, agregar);
        case 'desparasitacion':
          agregar(
            DatosTratamiento(
              problema: 'Parásitos',
              producto: e['prod'],
              dosis: e['dosis'],
              diasRetiro: entero(e.datos['retiro']),
            ),
          );
        case 'tratamiento':
          agregar(
            DatosTratamiento(
              problema: e['nota'],
              producto: e['prod'],
              dosis: e['dosis'],
              diasRetiro: entero(e.datos['retiro']),
            ),
          );
        case 'aborto':
          agregar(DatosAborto(nota: e['nota']));
        case 'nota':
          // Lo que Muuva ya guarda en su lugar no se repite en la nota:
          // "Fierro: SI/NO" está en Fierro puesto y "Ternero al pie:
          // Preñada" entra como preñez (o como nota, si no se puede).
          final marcada = e['marcada'];
          final prenada = _resultado(e['tieneT']) == ResultadoPrenez.prenada;
          final partes = [
            if (marcada != null &&
                normalizar(marcada).startsWith('si') &&
                normalizar(marcada).contains('hoy'))
              'Se le puso el fierro',
            if (e['tieneT'] case final t? when !prenada) 'Ternero al pie: $t',
            if (e['edadT'] case final t?) 'Edad del ternero: $t',
            ?e['obs'],
            ?e['nota'],
          ];
          if (partes.isNotEmpty) {
            agregar(DatosNota(texto: 'Inventario · ${partes.join(' · ')}'));
          }
          if (prenada) _prenecesDelInventario.add((id, fecha));
        default:
          final tipo = e['t'] ?? 'sin tipo';
          ignorados[tipo] = (ignorados[tipo] ?? 0) + 1;
      }
    }
    for (final MapEntry(:key, :value) in ignorados.entries) {
      revisiones.add(
        Revision(
          tipo: TipoRevision.otro,
          gravedad: Gravedad.ambar,
          texto:
              '$value ${value == 1 ? 'evento' : 'eventos'} "$key" no se '
              'cargaron.',
        ),
      );
    }
  }

  /// "Preñada" anotado en el inventario (en la columna del ternero): se
  /// carga como preñez, salvo que ese día ya haya un diagnóstico.
  void prenecesDelInventario() {
    for (final (id, fecha) in _prenecesDelInventario) {
      final yaEsta = eventosPlan.any(
        (e) =>
            e.animalId == id &&
            e.datos is DatosPrenez &&
            diasEntre(e.fecha, fecha) == 0,
      );
      if (yaEsta) continue;
      final recienParida = eventosPlan.any(
        (e) =>
            e.animalId == id &&
            e.datos is DatosParto &&
            diasEntre(e.fecha, fecha) >= 0 &&
            diasEntre(e.fecha, fecha) <= diasSinTactoTrasParto,
      );
      if (recienParida) {
        revisiones.add(
          Revision(
            tipo: TipoRevision.otro,
            gravedad: Gravedad.ambar,
            texto:
                '${nombres[id]}: el inventario del ${fechaCorta(fecha)} dice '
                '"Preñada", pero había parido hacía menos de '
                '$diasSinTactoTrasParto días. No se cargó como preñez '
                '(queda en una nota).',
            animalId: id,
            clave: _filaDe[id]?.id,
          ),
        );
        eventosPlan.add(
          EventoACargar(
            id: nuevoId(),
            animalId: id,
            fecha: fecha,
            datos: const DatosNota(
              texto: 'Inventario · Ternero al pie: Preñada',
            ),
          ),
        );
        continue;
      }
      eventosPlan.add(
        EventoACargar(
          id: nuevoId(),
          animalId: id,
          fecha: fecha,
          datos: const DatosPrenez(resultado: ResultadoPrenez.prenada),
        ),
      );
    }
  }

  DatosServicio _servicio(_Fila e) {
    final esIa = normalizar(e['tipo'] ?? '').contains('insemin');
    if (esIa) {
      return DatosServicio(forma: FormaServicio.iatf, pajuela: e['toro']);
    }
    final toro = e['toro'];
    final toroId = toro == null
        ? null
        : animalesPlan
              .where(
                (a) =>
                    a.sexo == Sexo.macho &&
                    (a.numero == toro.toUpperCase() ||
                        normalizar(a.nombre ?? '') == normalizar(toro)),
              )
              .firstOrNull
              ?.id;
    return DatosServicio(
      forma: FormaServicio.monta,
      toroId: toroId,
      pajuela: toroId == null ? toro : null,
    );
  }

  void _vacuna(
    _Fila e,
    String id,
    DateTime fecha,
    void Function(DatosEvento) agregar,
  ) {
    final producto = e['prod'] ?? 'Vacuna';
    final p = normalizar(producto);
    final retiro = entero(e.datos['retiro']);
    String? cambio;
    if (p.contains('ecograf')) {
      final resultado = _resultado(e['res']);
      if (resultado != null) {
        // "Revisó" es para la persona: la ecografía queda en una nota.
        agregar(DatosPrenez(resultado: resultado));
        agregar(DatosNota(texto: ['Ecografía', ?e['nota']].join(' · ')));
        cambio =
            'preñez (${resultado == ResultadoPrenez.prenada ? 'preñada' : 'vacía'})';
      } else {
        agregar(
          DatosNota(
            texto: [
              'Ecografía (sin resultado anotado)',
              ?e['nota'],
            ].join(' · '),
          ),
        );
        cambio = 'nota, porque no dice el resultado';
      }
    } else if (_vacunas.any(p.contains)) {
      agregar(
        DatosVacuna(producto: producto, dosis: e['dosis'], diasRetiro: retiro),
      );
      return;
    } else {
      agregar(
        DatosTratamiento(
          problema: producto,
          dosis: e['dosis'],
          diasRetiro: retiro,
        ),
      );
      cambio = 'tratamiento de "$producto"';
    }
    revisiones.add(
      Revision(
        tipo: TipoRevision.reclasificado,
        gravedad: Gravedad.ambar,
        texto:
            '${nombres[id]}: la "vacuna" $producto del ${fechaCorta(fecha)} '
            'se cargó como $cambio.',
        animalId: id,
        clave: _filaDe[id]?.id,
      ),
    );
  }

  /// Las inseminaciones que no están ya como servicio.
  void inseminaciones(List<_Fila> filas) {
    for (final s in filas) {
      final id = _idDe[s['animal']];
      final fecha = _dia(s['fHecha']) ?? _dia(s['f']);
      if (id == null || fecha == null) continue;
      if (s['estado'] != null && s['estado'] != 'hecha') continue;
      final yaEsta = eventosPlan.any(
        (e) =>
            e.animalId == id &&
            e.datos is DatosServicio &&
            diasEntre(e.fecha, fecha) == 0,
      );
      if (yaEsta) continue;
      eventosPlan.add(
        EventoACargar(
          id: nuevoId(),
          animalId: id,
          fecha: fecha,
          datos: _servicio(s),
        ),
      );
    }
  }

  /// Terneros con madre y fecha de nacimiento cuyo parto no está anotado: se
  /// anota el parto. Si la madre tiene un parto sin cría a 15 días o menos,
  /// la cría se une a ese (como al agregar un animal, Parte 8).
  void partosQueFaltan() {
    for (final cria in animalesPlan) {
      final madre = cria.madreId;
      final nac = cria.fechaNacimiento;
      if (madre == null || nac == null || cria.nacimientoAproximado) continue;
      final tiene = eventosPlan.any(
        (e) =>
            e.datos is DatosParto && (e.datos as DatosParto).criaId == cria.id,
      );
      if (tiene) continue;
      EventoACargar? cercano;
      var menor = diasPartoCercano + 1;
      for (final e in eventosPlan) {
        final d = e.datos;
        if (e.animalId != madre || d is! DatosParto || d.criaId != null) {
          continue;
        }
        if (!d.nacioVivo) continue;
        final dist = diasEntre(e.fecha, nac).abs();
        if (dist < menor) {
          cercano = e;
          menor = dist;
        }
      }
      final datos = DatosParto(criaId: cria.id, sexo: cria.sexo);
      if (cercano != null) {
        eventosPlan[eventosPlan.indexOf(cercano)] = EventoACargar(
          id: cercano.id,
          animalId: madre,
          fecha: cercano.fecha,
          datos: datos,
        );
      } else {
        eventosPlan.add(
          EventoACargar(
            id: nuevoId(),
            animalId: madre,
            fecha: nac,
            datos: datos,
          ),
        );
      }
    }
  }

  // --- Ventas, bajas, notas y fotos ---

  void ventas(List<_Fila> movs) {
    final conVenta = <String>{};
    for (final m in movs) {
      if (m['t'] != 'venta') continue;
      final fecha = _dia(m['f']);
      final ids = [
        for (final a in (m.datos['animales'] as List?) ?? const [])
          ?_idDe[texto(a)],
      ];
      if (fecha == null || ids.isEmpty) continue;
      final kg = numero(m.datos['kg']);
      final monto = numero(m.datos['monto']);
      final pkg = numero(m.datos['pkg']);
      final detalle = [
        m['cat'] ?? 'Venta de ganado',
        if (pkg != null) '${formatoNumero(pkg)} Bs/kg',
      ].join(' · ');

      // Se reparte por el último peso de cada uno (o en partes iguales).
      final pesos = [for (final id in ids) _ultimoPeso(id, fecha)];
      final todos = pesos.every((p) => p != null);
      final suma = todos ? pesos.fold(0.0, (a, p) => a + p!) : ids.length;
      final partes = [
        for (final p in pesos) todos ? p! / suma : 1 / ids.length,
      ];
      final kgs = _repartir(kg == null ? null : kg * 10, partes);
      final centavos = _repartir(monto == null ? null : monto * 100, partes);
      final grupo = ids.length > 1 ? nuevoId() : null;
      for (var i = 0; i < ids.length; i++) {
        conVenta.add(ids[i]);
        eventosPlan.add(
          EventoACargar(
            id: nuevoId(),
            animalId: ids[i],
            fecha: fecha,
            datos: DatosVenta(
              comprador: m['quien'],
              kg: kgs == null ? null : kgs[i] / 10,
            ),
            grupoId: grupo,
            montoCentavos: centavos?[i],
            detallePlata: detalle,
          ),
        );
      }
      if (ids.length > 1) {
        final reparto = [
          for (var i = 0; i < ids.length; i++)
            '${nombres[ids[i]]}: ${kgs == null ? '?' : formatoNumero(kgs[i] / 10)} kg',
        ].join(', ');
        revisiones.add(
          Revision(
            tipo: TipoRevision.otro,
            gravedad: Gravedad.ambar,
            texto:
                'Venta de ${ids.length} animales juntos'
                '${kg == null ? '' : ' (${formatoNumero(kg)} kg)'}: se '
                'repartió ${todos ? 'por su último peso' : 'en partes '
                          'iguales'} ($reparto).',
          ),
        );
      }
    }
    for (final MapEntry(key: id, value: f) in _filaDe.entries) {
      if (f['estado'] != 'vendido' || conVenta.contains(id)) continue;
      final fecha = _dia(f['estadoF']);
      if (fecha == null) continue;
      eventosPlan.add(
        EventoACargar(
          id: nuevoId(),
          animalId: id,
          fecha: fecha,
          datos: DatosVenta(comprador: _despuesDe(f['estadoNota'], 'a ')),
        ),
      );
      revisiones.add(
        Revision(
          tipo: TipoRevision.otro,
          gravedad: Gravedad.ambar,
          texto: '${nombres[id]} figura vendido, pero la venta no tiene monto.',
          animalId: id,
          clave: f.id,
        ),
      );
    }
  }

  void bajas() {
    for (final MapEntry(key: id, value: f) in _filaDe.entries) {
      if (f['estado'] != 'muerto') continue;
      final fecha = _dia(f['estadoF']) ?? _ultimaFecha(id);
      if (fecha == null) continue;
      final (causa, nota) = _causa(f['estadoNota']);
      eventosPlan.add(
        EventoACargar(
          id: nuevoId(),
          animalId: id,
          fecha: fecha,
          datos: DatosBaja(causa: causa, nota: nota),
        ),
      );
    }
  }

  /// Lo que Toborochi guardaba en el animal y Muuva no tiene: una nota.
  void notasDeAnimales() {
    for (final a in animalesPlan) {
      final f = _filaDe[a.id]!;
      final partes = [
        ?f['obs'],
        if (f['areteColor'] case final c?) 'Arete color $c',
        if (f['destino'] case final d?) 'Destino: $d',
        if (f['areteAnt'] case final n?) 'Número anterior: $n',
        if (f['tieneT'] case final t?) 'Tiene ternero: $t',
        if (f['areteT'] case final t?) 'Arete de su ternero: $t',
      ];
      if (partes.isEmpty) continue;
      eventosPlan.add(
        EventoACargar(
          id: nuevoId(),
          animalId: a.id,
          fecha: a.fechaRegistro,
          datos: DatosNota(texto: partes.join(' · ')),
        ),
      );
    }
  }

  void fotos(List<_Fila> filas) {
    for (final f in filas) {
      final id = _idDe[f['animal']];
      if (id == null || f.id.isEmpty) continue;
      fotosPlan.add(
        FotoACargar(
          animalId: id,
          archivo: 'fotos/${f.id}.jpg',
          fecha: _dia(f['f']) ?? _ultimaFecha(id) ?? dia(2000, 1, 1),
        ),
      );
    }
  }

  void pesosRaros() {
    for (final MapEntry(key: id, value: pesos) in _pesos.entries) {
      for (final salto in saltosDePeso(pesos)) {
        revisiones.add(
          Revision(
            tipo: TipoRevision.pesoRaro,
            gravedad: Gravedad.ambar,
            texto: '${nombres[id]}: $salto',
            animalId: id,
            clave: _filaDe[id]?.id,
          ),
        );
      }
    }
  }

  ReferenciaToborochi referencia() {
    var enCampo = 0;
    var vendidos = 0;
    var muertos = 0;
    final repro = <String, String>{};
    final pesos = <String, double>{};
    for (final MapEntry(key: id, value: f) in _filaDe.entries) {
      switch (f['estado']) {
        case 'vendido':
          vendidos++;
        case 'muerto':
          muertos++;
        default:
          enCampo++;
          if (f['repro'] case final r?) repro[id] = r;
      }
      final lista = _pesos[id];
      if (lista != null && lista.isNotEmpty) {
        final orden = [...lista]..sort((a, b) => a.fecha.compareTo(b.fecha));
        pesos[id] = orden.last.kg;
      }
    }
    return ReferenciaToborochi(
      enCampo: enCampo,
      vendidos: vendidos,
      muertos: muertos,
      reproPorAnimal: repro,
      ultimoPesoPorAnimal: pesos,
    );
  }

  // --- Ayudas ---

  double? _ultimoPeso(String id, DateTime hasta) {
    final antes = [
      for (final p in _pesos[id] ?? const <PesoFechado>[])
        if (noDespues(p.fecha, hasta)) p,
    ]..sort((a, b) => a.fecha.compareTo(b.fecha));
    return antes.lastOrNull?.kg;
  }

  DateTime? _ultimaFecha(String id) {
    DateTime? ultima;
    for (final e in eventosPlan) {
      if (e.animalId == id && (ultima == null || e.fecha.isAfter(ultima))) {
        ultima = e.fecha;
      }
    }
    return ultima;
  }

  String _apodo(_Fila f, Marca? marca, {String? numero}) {
    final nombre = f['nombre'];
    final esCria = f['cat']?.toUpperCase() == 'TERNERO';
    final base = esCria
        ? '${f['sexo']?.toUpperCase() == 'H' ? 'Ternera' : 'Ternero'} '
              'arete ${f['arete'] ?? '?'}'
        : '${marca?.sigla ?? f['dueno'] ?? '?'} ${numero ?? f['arete'] ?? '?'}';
    return nombre == null ? base : '$base ($nombre)';
  }
}

String _siglaSugerida(String nombre, {required bool conFierro}) {
  final limpio = sinTildes(nombre)
      .toUpperCase()
      .replaceAll(RegExp('[^A-Z]'), '');
  if (limpio.isEmpty) return 'X';
  if (conFierro) return limpio[0];
  if (limpio.startsWith('DOCTOR')) return 'DR';
  return limpio.padRight(2, 'X').substring(0, 2);
}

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
  padreId: a.padreId,
  padreTexto: a.padreTexto,
  loteInicialId: a.loteInicialId,
  tieneSena: a.tieneSena,
  fierroPuesto: a.fierroPuesto,
  fotoPath: a.fotoPath,
  origen: OrigenAnimal.nacido,
);

DateTime? _dia(String? t) {
  if (t == null) return null;
  final f = DateTime.tryParse(t);
  return f == null ? null : soloDia(f);
}

ResultadoPrenez? _resultado(String? res) {
  final r = normalizar(res ?? '');
  if (RegExp('^pren').hasMatch(r)) return ResultadoPrenez.prenada;
  if (r.startsWith('vac')) return ResultadoPrenez.vacia;
  return null;
}

/// 'Enfermedad – Empachera' → (enfermedad, 'Empachera').
(CausaBaja, String?) _causa(String? nota) {
  if (nota == null) return (CausaBaja.otra, null);
  final partes = nota.split(RegExp(r'\s+[–—-]\s+'));
  final primera = normalizar(partes.first);
  final causa = switch (primera) {
    'enfermedad' => CausaBaja.enfermedad,
    'parto' => CausaBaja.parto,
    'no aparece' || 'perdido' || 'perdida' => CausaBaja.noAparece,
    'accidente' => CausaBaja.accidente,
    'robo' => CausaBaja.robo,
    'otra' || 'otro' => CausaBaja.otra,
    _ => null,
  };
  if (causa == null) return (CausaBaja.otra, nota);
  final resto = partes.skip(1).join(' – ').trim();
  return (causa, resto.isEmpty ? null : resto);
}

String? _despuesDe(String? texto, String marca) {
  if (texto == null) return null;
  final i = texto.indexOf(marca);
  return i < 0 ? null : texto.substring(i + marca.length).trim();
}

/// Reparte [total] según [partes] (que suman 1) en enteros que suman
/// exactamente el total redondeado.
List<int>? _repartir(double? total, List<double> partes) {
  if (total == null) return null;
  final entero = total.round();
  final res = [for (final p in partes) (entero * p).round()];
  res[res.length - 1] += entero - res.fold(0, (a, b) => a + b);
  return res;
}
