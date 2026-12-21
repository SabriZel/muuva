// Genera supabase/datos_prueba/finca_ejemplo.sql: la "Estancia de ejemplo"
// del boceto, con unos dos años de historia coherente con las reglas.
//
// Uso (desde app/):  dart run tool/generar_finca_ejemplo.dart
//
// Es determinista (siempre la misma semilla). Al final calcula la finca con
// las reglas de lib/domain/ en la fecha del boceto (19 dic 2026) y se detiene
// con error si los números no cuadran: 142 vacas, 58 terneros, 4 toros y 21
// vaquillas y toretes en la finca.
//
// Los usuarios de prueba (contraseña "muuva-local") existen solo en el
// Supabase local: `supabase db push` no sube este archivo.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:muuva/domain/domain.dart';

final hoy = dia(2026, 12, 19);
final azar = Random(157);

// --- Personas -------------------------------------------------------------

class Persona {
  const Persona(this.id, this.nombre, this.correo, this.rol);
  final String id;
  final String nombre;
  final String correo;
  final String rol;
}

const ernesto = Persona(
  '00000000-0000-4000-8000-000000000001',
  'Ernesto',
  'ernesto@muuva.test',
  'dueno',
);
const carmen = Persona(
  '00000000-0000-4000-8000-000000000002',
  'Carmen',
  'carmen@muuva.test',
  'dueno',
);
const luis = Persona(
  '00000000-0000-4000-8000-000000000003',
  'Luis',
  'luis@muuva.test',
  'dueno',
);
const mario = Persona(
  '00000000-0000-4000-8000-000000000004',
  'Mario',
  'mario@muuva.test',
  'capataz',
);
const juan = Persona(
  '00000000-0000-4000-8000-000000000005',
  'Juan',
  'juan@muuva.test',
  'peon',
);
const rojas = Persona(
  '00000000-0000-4000-8000-000000000006',
  'Dr. Rojas',
  'rojas@muuva.test',
  'veterinario',
);
const personas = [ernesto, carmen, luis, mario, juan, rojas];

// --- Ids --------------------------------------------------------------------

String uuid() {
  final b = List<int>.generate(16, (_) => azar.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

int entre(int desde, int hasta) => desde + azar.nextInt(hasta - desde + 1);
DateTime diaEntre(DateTime desde, DateTime hasta) =>
    sumarDias(desde, azar.nextInt(diasEntre(desde, hasta) + 1));
T alguno<T>(List<T> lista) => lista[azar.nextInt(lista.length)];

// --- La finca -----------------------------------------------------------------

final fincaId = uuid();
final marcas = [
  Marca(id: uuid(), fincaId: fincaId, sigla: 'EZ', duenoNombre: 'Ernesto'),
  Marca(id: uuid(), fincaId: fincaId, sigla: 'CZ', duenoNombre: 'Carmen'),
  Marca(id: uuid(), fincaId: fincaId, sigla: 'LZ', duenoNombre: 'Luis'),
];
final ez = marcas[0], cz = marcas[1], lz = marcas[2];
final lotes = [
  for (final n in ['Lote 1', 'Lote 2', 'Lote 3', 'Toros'])
    Lote(id: uuid(), fincaId: fincaId, nombre: n),
];
final lote1 = lotes[0],
    lote2 = lotes[1],
    lote3 = lotes[2],
    loteToros = lotes[3];

final animales = <Animal>[];
final eventos = <Evento>[];
final plata = <EventoPlata>[];
final creadoPorAnimal = <String, String>{};

/// Números usados por marca, para no repetir.
final usados = <String, Set<String>>{for (final m in marcas) m.id: {}};
final aretesUsados = <String>{};

String numeroLibre(Marca m) {
  while (true) {
    final n = entre(1, 399).toString().padLeft(3, '0');
    if (usados[m.id]!.add(n)) return n;
  }
}

String areteLibre() {
  while (true) {
    final a = entre(1, 999).toString().padLeft(4, '0');
    if (aretesUsados.add(a)) return a;
  }
}

Animal nuevoAnimal({
  required Marca marca,
  required Sexo sexo,
  required Categoria categoria,
  required DateTime registro,
  required OrigenAnimal origen,
  required Lote lote,
  String? numero,
  bool sinNumero = false,
  String? arete,
  bool sinArete = false,
  String? nombre,
  String? raza,
  DateTime? nace,
  bool aprox = false,
  String? madreId,
  String? padreId,
  String? padreTexto,
  Persona por = ernesto,
}) {
  if (numero != null) usados[marca.id]!.add(numero);
  if (arete != null) aretesUsados.add(arete);
  final a = Animal(
    id: uuid(),
    fincaId: fincaId,
    marcaId: marca.id,
    numero: sinNumero ? null : (numero ?? numeroLibre(marca)),
    arete: sinArete ? null : (arete ?? areteLibre()),
    nombre: nombre,
    sexo: sexo,
    raza: raza ?? alguno(['Nelore', 'Nelore', 'Cruza', 'Brahman']),
    fechaNacimiento: nace,
    nacimientoAproximado: aprox,
    categoriaAlRegistrar: categoria,
    fechaRegistro: registro,
    madreId: madreId,
    padreId: padreId,
    padreTexto: padreTexto,
    loteInicialId: lote.id,
    tieneSena: azar.nextInt(10) < 7,
    origen: origen,
  );
  animales.add(a);
  creadoPorAnimal[a.id] = por.id;
  return a;
}

var _segundos = 0;

Evento anotar(
  Animal a,
  DatosEvento datos,
  DateTime fecha, {
  Persona por = mario,
  String? grupo,
  String? anula,
  int? montoCentavos,
}) {
  if (fecha.isAfter(hoy)) {
    throw StateError('Evento en el futuro: ${datos.codigoTipo} $fecha');
  }
  _segundos++;
  final e = Evento(
    id: uuid(),
    fincaId: fincaId,
    fecha: fecha,
    datos: datos,
    creadoPor: por.id,
    creadoEn: fecha.add(Duration(hours: 13, seconds: _segundos)),
    animalId: a.id,
    grupoId: grupo,
    anulaId: anula,
    dispositivoId: 'semilla',
  );
  eventos.add(e);
  if (montoCentavos != null) {
    plata.add(
      EventoPlata(
        eventoId: e.id,
        fincaId: fincaId,
        montoCentavos: montoCentavos,
      ),
    );
  }
  return e;
}

/// Lote de [a] en [fecha] según sus movimientos.
String? loteEn(Animal a, DateTime fecha) {
  String? lote = a.loteInicialId;
  for (final e in eventos) {
    if (e.animalId == a.id && noDespues(e.fecha, fecha)) {
      if (e.datos case DatosMovimiento(:final loteNuevoId)) lote = loteNuevoId;
    }
  }
  return lote;
}

/// Si [a] está en la finca en [fecha] (registrado, no vendido ni muerto).
bool estaEn(Animal a, DateTime fecha) {
  if (a.fechaRegistro.isAfter(fecha)) return false;
  final nace = a.fechaNacimiento;
  if (nace != null && nace.isAfter(fecha)) return false;
  final propios = [
    for (final e in eventos)
      if (e.animalId == a.id && noDespues(e.fecha, fecha)) e,
  ];
  return situacionEnFinca(
    eventosVigentes(propios),
    fecha,
    const ReglasFinca(),
  ).estado.esta;
}

// --- Historia -----------------------------------------------------------------

final carga = dia(2025, 1, 10);
final tacto2025 = dia(2025, 5, 20);
final tacto2026 = dia(2026, 5, 20);
late final Animal bravo;
final toros = <Animal>[];

/// Una vaca con su historia reproductiva. [historia] dice qué le pasa en la
/// temporada 2025-26: 'parida' (ya parió), 'preñada', 'vacia'.
class PlanVaca {
  PlanVaca(this.historia, {this.nombre, this.marca, this.numero, this.arete});
  final String historia;
  final String? nombre;
  final Marca? marca;
  final String? numero;
  final String? arete;
  DateTime? fpp;
  DateTime? ultimoParto2025;
  Lote? lote;
}

const nombresVacas = [
  'Rosilla',
  'Brisa',
  'Chola',
  'Tostada',
  'Paloma',
  'Negra',
  'Manchada',
  'Colorada',
  'Blanquita',
  'Luna',
  'Perla',
  'Flor',
  'Morena',
  'Bonita',
  'Princesa',
  'Canaria',
  'Golondrina',
  'Mariposa',
  'Lucía',
  'Margarita',
];

final cohorte2025 = <Animal>[];
final terneros2026 = <Animal>[];

void main() {
  // Toros.
  bravo = nuevoAnimal(
    marca: ez,
    sexo: Sexo.macho,
    categoria: Categoria.toro,
    registro: carga,
    origen: OrigenAnimal.cargado,
    lote: loteToros,
    numero: '004',
    arete: '0021',
    nombre: 'Bravo',
    raza: 'Brahman',
    nace: dia(2022, 9, 10),
  );
  toros.add(bravo);
  for (final n in ['Moro', 'Pampa']) {
    toros.add(
      nuevoAnimal(
        marca: ez,
        sexo: Sexo.macho,
        categoria: Categoria.toro,
        registro: carga,
        origen: OrigenAnimal.cargado,
        lote: loteToros,
        nombre: n,
        raza: 'Nelore',
        nace: dia(entre(2018, 2021), 1, 1),
        aprox: true,
      ),
    );
  }
  // Un torete que quedó como reproductor.
  final lucero = nuevoAnimal(
    marca: cz,
    sexo: Sexo.macho,
    categoria: Categoria.torete,
    registro: carga,
    origen: OrigenAnimal.cargado,
    lote: loteToros,
    nombre: 'Lucero',
    raza: 'Nelore',
    nace: dia(2023, 3, 15),
  );
  anotar(lucero, const DatosReproductor(), dia(2025, 10, 1), por: ernesto);
  toros.add(lucero);
  // Un toro viejo que se vendió.
  final viejo = nuevoAnimal(
    marca: lz,
    sexo: Sexo.macho,
    categoria: Categoria.toro,
    registro: carga,
    origen: OrigenAnimal.cargado,
    lote: loteToros,
    nombre: 'Cacique',
    raza: 'Nelore',
  );
  anotar(
    viejo,
    const DatosVenta(comprador: 'Frigorífico Santa Cruz', kg: 820),
    dia(2025, 8, 12),
    por: ernesto,
    montoCentavos: 820 * 1000,
  );
  // Un torete de la carga, ya con edad para decidir.
  nuevoAnimal(
    marca: ez,
    sexo: Sexo.macho,
    categoria: Categoria.torete,
    registro: carga,
    origen: OrigenAnimal.cargado,
    lote: lote2,
    nace: dia(2024, 10, 1),
  );

  // Vacas: la historia de cada una en la temporada 2025-26.
  final planes = <PlanVaca>[
    PlanVaca(
        'preñada',
        nombre: 'Pinta',
        marca: ez,
        numero: '157',
        arete: '0457',
      )
      ..fpp = dia(2027, 1, 12)
      ..lote = lote2,
    PlanVaca('preñada', nombre: 'Mora', marca: cz, numero: '212', arete: '0312')
      ..fpp = dia(2026, 12, 22)
      ..lote = lote1,
    PlanVaca('preñada', nombre: 'Gaviota', marca: ez, numero: '075')
      ..fpp = dia(2026, 12, 24)
      ..lote = lote1,
    PlanVaca('preñada', nombre: 'Estrella', marca: ez, numero: '230')
      ..fpp = dia(2026, 12, 23)
      ..lote = lote1,
    PlanVaca('preñada', nombre: 'Lucera', marca: ez, numero: '198')
      ..fpp = dia(2027, 1, 28)
      ..lote = lote1,
    PlanVaca('vacia', nombre: 'Canela', marca: lz, numero: '088', arete: '0288')
      ..ultimoParto2025 = dia(2025, 6, 15)
      ..lote = lote3,
    for (var i = 0; i < 60; i++) PlanVaca('parida'),
    for (var i = 0; i < 47; i++) PlanVaca('preñada'),
    for (var i = 0; i < 5; i++) PlanVaca('vacia'),
    for (var i = 0; i < 8; i++) PlanVaca('descarte2025'),
    for (var i = 0; i < 2; i++) PlanVaca('murio'),
  ];

  var nombre = 0;
  final vacas = <(Animal, PlanVaca)>[];
  for (final p in planes) {
    final marca =
        p.marca ??
        (azar.nextInt(20) < 12 ? ez : (azar.nextInt(8) < 5 ? cz : lz));
    final lote =
        p.lote ??
        (azar.nextInt(142) < 17
            ? lote2
            : (azar.nextInt(2) == 0 ? lote1 : lote3));
    final edadAnios = p.nombre == 'Canela'
        ? 8
        : p.nombre == 'Pinta'
        ? 6
        : entre(4, 11);
    final forma = azar.nextInt(10);
    final a = nuevoAnimal(
      marca: marca,
      sexo: Sexo.hembra,
      categoria: Categoria.vaca,
      registro: carga,
      origen: OrigenAnimal.cargado,
      lote: lote,
      numero: p.numero,
      arete: p.arete,
      nombre:
          p.nombre ??
          (azar.nextInt(4) == 0 && nombre < nombresVacas.length
              ? nombresVacas[nombre++]
              : null),
      // Pinta tiene fecha exacta; la mayoría, aproximada; algunas, ninguna.
      nace: p.nombre == 'Pinta'
          ? dia(2020, 10, 1)
          : forma < 2
          ? null
          : dia(2026 - edadAnios, entre(1, 12), 1),
      aprox: p.nombre != 'Pinta' && forma >= 2,
    );
    vacas.add((a, p));
  }

  // Temporada 2024-25: tacto en mayo de 2025 y partos de ago 2025 a ene 2026.
  for (final (vaca, p) in vacas) {
    if (p.historia == 'descarte2025') {
      anotar(
        vaca,
        const DatosPrenez(
          resultado: ResultadoPrenez.vacia,
          reviso: 'Dr. Rojas',
        ),
        tacto2025,
        por: rojas,
      );
      anotar(
        vaca,
        DatosVenta(
          comprador: 'Frigorífico Santa Cruz',
          kg: entre(360, 430).toDouble(),
        ),
        diaEntre(dia(2025, 6, 20), dia(2025, 7, 20)),
        por: ernesto,
        montoCentavos: entre(360, 430) * 1100,
      );
      continue;
    }
    if (p.historia == 'murio') {
      anotar(
        vaca,
        DatosBaja(
          causa: alguno([CausaBaja.enfermedad, CausaBaja.accidente]),
          nota: 'La encontramos en el potrero del fondo',
        ),
        diaEntre(dia(2025, 3, 1), dia(2026, 2, 28)),
      );
      continue;
    }
    // Casi todas parieron en 2025; algunas no tienen parto anotado.
    final parto =
        p.ultimoParto2025 ??
        (azar.nextInt(100) < 88
            ? diaEntre(dia(2025, 8, 20), dia(2025, 12, 20))
            : null);
    if (parto == null) continue;
    p.ultimoParto2025 = parto;
    final meses =
        (diasEntre(sumarDias(parto, -283), tacto2025) / 30.4 * 2).round() / 2;
    anotar(
      vaca,
      DatosPrenez(
        resultado: ResultadoPrenez.prenada,
        meses: meses,
        reviso: 'Dr. Rojas',
      ),
      tacto2025,
      por: rojas,
    );
    criar(vaca, parto, cohorte: cohorte2025);
  }

  // Temporada 2025-26. Dos terneros nacen muertos.
  var paridas = 0;
  for (final (vaca, p) in vacas) {
    switch (p.historia) {
      case 'parida':
        paridas++;
        final anterior = p.ultimoParto2025;
        final desde =
            anterior == null ||
                sumarDias(anterior, 330).isBefore(dia(2026, 8, 25))
            ? dia(2026, 8, 25)
            : sumarDias(anterior, 330);
        final parto = diaEntre(desde, dia(2026, 12, 17));
        anotar(
          vaca,
          DatosPrenez(
            resultado: ResultadoPrenez.prenada,
            meses:
                (diasEntre(sumarDias(parto, -283), tacto2026) / 30.4 * 2)
                    .round() /
                2,
            reviso: 'Dr. Rojas',
          ),
          tacto2026,
          por: rojas,
        );
        criar(
          vaca,
          parto,
          cohorte: terneros2026,
          muerta: paridas == 10 || paridas == 40,
        );
      case 'preñada':
        final fpp = p.fpp ?? diaEntre(dia(2027, 1, 5), dia(2027, 2, 10));
        final servicio = sumarDias(fpp, -283);
        if (p.nombre != null || azar.nextBool()) {
          final iatf = azar.nextInt(6) == 0;
          anotar(
            vaca,
            iatf
                ? const DatosServicio(
                    forma: FormaServicio.iatf,
                    pajuela: 'Angus',
                  )
                : DatosServicio(forma: FormaServicio.monta, toroId: bravo.id),
            servicio,
            por: iatf ? rojas : mario,
          );
        }
        final tacto = servicio.isBefore(dia(2026, 4, 20))
            ? tacto2026
            : dia(2026, 8, 20);
        anotar(
          vaca,
          DatosPrenez(
            resultado: ResultadoPrenez.prenada,
            meses: (diasEntre(servicio, tacto) / 30.4 * 2).round() / 2,
            reviso: 'Dr. Rojas',
          ),
          tacto,
          por: rojas,
        );
      case 'vacia':
        anotar(
          vaca,
          const DatosPrenez(
            resultado: ResultadoPrenez.vacia,
            reviso: 'Dr. Rojas',
          ),
          tacto2026,
          por: rojas,
        );
    }
  }

  // Vacas compradas en julio y cargadas en octubre (sin datos de preñez).
  for (var i = 0; i < 14; i++) {
    final a = nuevoAnimal(
      marca: alguno([ez, cz]),
      sexo: Sexo.hembra,
      categoria: Categoria.vaca,
      registro: dia(2026, 7, 15),
      origen: OrigenAnimal.comprado,
      lote: lote3,
      nace: dia(entre(2019, 2022), 1, 1),
      aprox: true,
    );
    anotar(
      a,
      DatosCompra(
        vendedor: 'Estancia San Miguel',
        kg: entre(360, 410).toDouble(),
      ),
      dia(2026, 7, 15),
      por: ernesto,
      montoCentavos: 520000,
    );
  }
  for (var i = 0; i < 10; i++) {
    nuevoAnimal(
      marca: lz,
      sexo: Sexo.hembra,
      categoria: Categoria.vaca,
      registro: dia(2026, 10, 5),
      origen: OrigenAnimal.cargado,
      lote: lote3,
      por: luis,
    );
  }

  destinoDeLaCohorte2025();
  vacunas();
  extras();
  verificar();
  escribirSql();
}

/// Parto de [madre] en [fecha]: crea la cría (si nació viva) y su evento.
void criar(
  Animal madre,
  DateTime fecha, {
  required List<Animal> cohorte,
  bool muerta = false,
}) {
  final sexo = azar.nextBool() ? Sexo.macho : Sexo.hembra;
  final kg = entre(28, 36).toDouble();
  if (muerta) {
    anotar(
      madre,
      DatosParto(sexo: sexo, pesoNacer: kg, nacioVivo: false),
      fecha,
    );
    return;
  }
  final marca = marcas.firstWhere((m) => m.id == madre.marcaId);
  final esCohorte2025 = identical(cohorte, cohorte2025);
  final cria = nuevoAnimal(
    marca: marca,
    sexo: sexo,
    categoria: sexo == Sexo.hembra ? Categoria.ternera : Categoria.ternero,
    registro: fecha,
    origen: OrigenAnimal.nacido,
    lote: lotes.firstWhere((l) => l.id == loteEn(madre, fecha)),
    // Los de este año todavía no tienen número ni arete (salvo el 0612).
    sinNumero: !esCohorte2025,
    sinArete: !esCohorte2025 && terneros2026.isNotEmpty,
    arete: !esCohorte2025 && terneros2026.isEmpty ? '0612' : null,
    raza: madre.raza,
    nace: fecha,
    madreId: madre.id,
    padreId: bravo.id,
  );
  anotar(madre, DatosParto(criaId: cria.id, sexo: sexo, pesoNacer: kg), fecha);
  cohorte.add(cria);
}

/// Destete, ventas y los que quedan de los nacidos en 2025.
void destinoDeLaCohorte2025() {
  final hembras = cohorte2025.where((a) => a.sexo == Sexo.hembra).toList();
  final machos = cohorte2025.where((a) => a.sexo == Sexo.macho).toList();
  // Los 4 nacidos más tarde se quedan sin destete anotado (aviso "para destetar").
  final porFecha = [...cohorte2025]
    ..sort((a, b) => b.fechaNacimiento!.compareTo(a.fechaNacimiento!));
  final sinDestete = porFecha.take(4).toSet();
  final quedanHembras = {
    ...hembras.where(sinDestete.contains),
    ...hembras.where((a) => !sinDestete.contains(a)),
  }.take(14).toSet();
  final quedanMachos = {
    ...machos.where(sinDestete.contains),
    ...machos.where((a) => !sinDestete.contains(a)),
  }.take(6).toSet();
  if (sinDestete.difference({...quedanHembras, ...quedanMachos}).isNotEmpty) {
    throw StateError('Los sin destete tienen que quedarse');
  }
  final noAparece = hembras.firstWhere((a) => !quedanHembras.contains(a));
  final murio = machos.firstWhere((a) => !quedanMachos.contains(a));

  for (final a in cohorte2025) {
    if (sinDestete.contains(a)) continue;
    final destete = sumarDias(a.fechaNacimiento!, entre(225, 245));
    final kg = entre(160, 205).toDouble();
    final grupo = 'destete-${escribirDia(destete).substring(0, 7)}';
    anotar(a, DatosDestete(peso: kg), destete, grupo: grupo);
    anotar(
      a,
      DatosMovimiento(loteNuevoId: lote2.id),
      destete,
      grupo: '$grupo-lote',
    );
    final queda = quedanHembras.contains(a) || quedanMachos.contains(a);
    if (a == noAparece) {
      anotar(
        a,
        const DatosBaja(
          causa: CausaBaja.noAparece,
          nota: 'No volvió al corral',
        ),
        dia(2026, 12, 12),
      );
    } else if (a == murio) {
      anotar(
        a,
        const DatosBaja(causa: CausaBaja.enfermedad, nota: 'Neumonía'),
        sumarDias(destete, 20),
      );
    } else if (!queda) {
      final venta = sumarDias(destete, entre(30, 70));
      if (venta.isAfter(hoy)) throw StateError('Venta en el futuro');
      final kgVenta = kg + entre(10, 30);
      anotar(
        a,
        DatosVenta(
          comprador: alguno(['Don Rubén', 'Feria de Montero']),
          kg: kgVenta,
        ),
        venta,
        por: ernesto,
        montoCentavos: (kgVenta * (a.sexo == Sexo.macho ? 1450 : 1350)).round(),
      );
    } else {
      anotar(
        a,
        DatosPesaje(kg: kg + entre(25, 60)),
        dia(2026, 10, 20),
        por: juan,
      );
    }
  }
  // Un torete que no apareció unos días y después volvió.
  final paseador = quedanMachos.firstWhere((a) => !sinDestete.contains(a));
  anotar(
    paseador,
    const DatosBaja(causa: CausaBaja.noAparece),
    dia(2026, 9, 1),
    por: juan,
  );
  anotar(paseador, const DatosAparecio(), dia(2026, 9, 10), por: juan);
}

/// Campañas de vacunación (un grupo por campaña y lote).
void vacunas() {
  void campana(
    String producto,
    DateTime fecha,
    DateTime? proxima, {
    bool Function(Animal)? quien,
    int edadMinimaDias = 60,
  }) {
    final grupos = <String, String>{};
    for (final a in [...animales]) {
      if (!estaEn(a, fecha)) continue;
      final nace = a.fechaNacimiento;
      if (nace != null && diasEntre(nace, fecha) < edadMinimaDias) continue;
      if (quien != null && !quien(a)) continue;
      final lote = loteEn(a, fecha) ?? 'sin-lote';
      anotar(
        a,
        DatosVacuna(producto: producto, dosis: '2 ml', proxima: proxima),
        fecha,
        grupo: grupos[lote] ??= uuid(),
      );
    }
  }

  campana('Aftosa', dia(2025, 5, 15), dia(2025, 11, 15));
  campana('Aftosa', dia(2025, 11, 15), dia(2026, 5, 15));
  campana('Rabia', dia(2026, 3, 10), dia(2027, 3, 10));
  campana(
    'Brucelosis',
    dia(2026, 6, 5),
    null,
    quien: (a) => a.sexo == Sexo.hembra && a.origen == OrigenAnimal.nacido,
    edadMinimaDias: 90,
  );
  // El Lote 2 se vacunó en junio: le toca el 24 dic ("en 5 días").
  final lote2EnJunio = <String>{};
  campana(
    'Aftosa',
    dia(2026, 6, 24),
    dia(2026, 12, 24),
    quien: (a) {
      final esta = loteEn(a, dia(2026, 6, 24)) == lote2.id;
      if (esta) lote2EnJunio.add(a.id);
      return esta;
    },
  );
  campana(
    'Aftosa',
    dia(2026, 5, 15),
    dia(2026, 11, 17),
    quien: (a) => !lote2EnJunio.contains(a.id),
  );
  campana(
    'Aftosa',
    dia(2026, 11, 17),
    dia(2027, 5, 17),
    quien: (a) => !lote2EnJunio.contains(a.id),
  );
}

/// Pesajes, tratamientos y una corrección.
void extras() {
  Animal porNombre(String n) => animales.firstWhere((a) => a.nombre == n);
  anotar(
    porNombre('Pinta'),
    const DatosPesaje(kg: 420),
    dia(2026, 11, 5),
    por: juan,
  );
  anotar(
    porNombre('Pinta'),
    const DatosPesaje(kg: 398),
    dia(2026, 8, 10),
    por: juan,
  );
  anotar(
    porNombre('Bravo'),
    const DatosPesaje(kg: 780),
    dia(2026, 11, 5),
    por: juan,
  );
  anotar(
    porNombre('Mora'),
    const DatosTratamiento(
      problema: 'Bichera',
      producto: 'Ivermectina',
      dosis: '5 ml',
    ),
    dia(2026, 10, 2),
    por: rojas,
  );

  final vaquillas = animales
      .where((a) => a.origen == OrigenAnimal.nacido && estaEn(a, hoy))
      .where((a) => a.fechaNacimiento!.year == 2025)
      .toList();
  // Un pesaje mal anotado (1820 en vez de 182) y su corrección.
  final mal = anotar(
    vaquillas[0],
    const DatosPesaje(kg: 1820),
    dia(2026, 11, 28),
    por: juan,
  );
  anotar(
    vaquillas[0],
    const DatosAnulacion(motivo: 'Era 182, me sobró un cero'),
    dia(2026, 11, 28),
    anula: mal.id,
    por: juan,
  );
  anotar(
    vaquillas[0],
    const DatosPesaje(kg: 182),
    dia(2026, 11, 28),
    por: juan,
  );
  // Dos pesajes el mismo día (dos balanzas).
  anotar(
    vaquillas[1],
    const DatosPesaje(kg: 210),
    dia(2026, 11, 28),
    por: juan,
  );
  anotar(vaquillas[1], const DatosPesaje(kg: 212), dia(2026, 11, 28));

  for (var i = 0; i < 6; i++) {
    final a = alguno(
      animales.where((x) => estaEn(x, dia(2026, 9, 1))).toList(),
    );
    anotar(
      a,
      DatosTratamiento(
        problema: alguno(['Bichera', 'Diarrea', 'Garrapata']),
        producto: alguno(['Ivermectina', 'Oxitetraciclina']),
        dosis: '5 ml',
      ),
      diaEntre(dia(2026, 2, 1), dia(2026, 11, 30)),
      por: alguno([mario, rojas]),
    );
  }
}

/// Calcula la finca con las reglas y comprueba los números del boceto.
void verificar() {
  const reglas = ReglasFinca();
  final rebano = calcularRebano(animales, eventos, hoy: hoy, reglas: reglas);
  final enFinca = rebano.where((a) => a.enFinca.estado.esta).toList();
  int contar(bool Function(AnimalCalculado) f) => enFinca.where(f).length;

  final vacas = contar((a) => a.categoria == Categoria.vaca);
  final terneros = contar((a) => a.categoria.esCria);
  final torosHoy = contar((a) => a.categoria == Categoria.toro);
  final recria = contar(
    (a) => a.categoria == Categoria.vaquilla || a.categoria == Categoria.torete,
  );
  final avisos = avisosDeHoy(rebano, hoy, reglas);
  String nombreDe(String id) {
    final a = animales.firstWhere((x) => x.id == id);
    return a.nombre ?? a.numero ?? '—';
  }

  stdout.writeln('Estancia de ejemplo al ${escribirDia(hoy)}:');
  stdout.writeln(
    '  En la finca: ${enFinca.length} '
    '(vacas $vacas, terneros $terneros, toros $torosHoy, '
    'vaquillas y toretes $recria)',
  );
  stdout.writeln(
    '  Animales en total: ${animales.length}, '
    'eventos: ${eventos.length}, montos: ${plata.length}',
  );
  for (final m in marcas) {
    stdout.writeln(
      '  ${m.sigla} ${m.duenoNombre}: '
      '${contar((a) => a.animal.marcaId == m.id)}',
    );
  }
  for (final av in avisos) {
    final quienes = av.cantidad <= 4
        ? ' (${av.animalIds.map(nombreDe).join(', ')})'
        : '';
    stdout.writeln(
      '  Aviso ${av.tipo.name}${av.producto == null ? '' : ' ${av.producto}'}: '
      '${av.cantidad}$quienes · ${av.urgencia.name}',
    );
  }

  final errores = <String>[
    if (vacas != 142) 'vacas: $vacas (tienen que ser 142)',
    if (terneros != 58) 'terneros: $terneros (tienen que ser 58)',
    if (torosHoy != 4) 'toros: $torosHoy (tienen que ser 4)',
    if (recria != 21) 'vaquillas y toretes: $recria (tienen que ser 21)',
  ];
  final pinta = rebano.firstWhere((a) => a.animal.nombre == 'Pinta');
  if (pinta.reproductivo.fechaProbableParto != dia(2027, 1, 12)) {
    errores.add('Pinta no pare el 12 ene');
  }
  final porParir = avisos.where((a) => a.tipo == TipoAviso.porParir);
  if (porParir.isEmpty ||
      porParir.first.animalIds.map(nombreDe).toSet().difference({
        'Mora',
        'Gaviota',
        'Estrella',
      }).isNotEmpty) {
    errores.add('el aviso de por parir no es Mora, Gaviota y Estrella');
  }
  if (errores.isNotEmpty) {
    stderr.writeln('No cuadra: ${errores.join('; ')}');
    exit(1);
  }
}

// --- SQL ----------------------------------------------------------------------

String q(Object? v) => switch (v) {
  null => 'null',
  final bool b => b ? 'true' : 'false',
  final num n => '$n',
  final DateTime d => "'${escribirDia(d)}'",
  _ => "'${v.toString().replaceAll("'", "''")}'",
};

void escribirSql() {
  final sql = StringBuffer()
    ..writeln(
      '-- Estancia de ejemplo (finca del boceto) para el Supabase local.',
    )
    ..writeln('-- NO editar a mano: se genera con')
    ..writeln('--   cd app && dart run tool/generar_finca_ejemplo.dart')
    ..writeln(
      '-- Usuarios de prueba (contraseña "muuva-local"): '
      '${personas.map((p) => '${p.correo} (${p.rol})').join(', ')}.',
    )
    ..writeln()
    ..writeln('begin;')
    ..writeln();

  for (final p in personas) {
    sql.writeln(
      'insert into auth.users (instance_id, id, aud, role, email, encrypted_password, '
      'email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, '
      'confirmation_token, recovery_token, email_change_token_new, email_change) values ('
      "'00000000-0000-0000-0000-000000000000', ${q(p.id)}, 'authenticated', 'authenticated', "
      "${q(p.correo)}, extensions.crypt('muuva-local', extensions.gen_salt('bf')), now(), "
      "'{\"provider\":\"email\",\"providers\":[\"email\"]}', "
      "${q(jsonEncode({'full_name': p.nombre}))}, now(), now(), '', '', '', '');",
    );
    sql.writeln(
      'insert into auth.identities (id, user_id, provider_id, identity_data, provider, '
      'last_sign_in_at, created_at, updated_at) values ('
      '${q(p.id)}, ${q(p.id)}, ${q(p.id)}, '
      "${q(jsonEncode({'sub': p.id, 'email': p.correo, 'email_verified': true}))}, "
      "'email', now(), now(), now());",
    );
  }
  sql
    ..writeln()
    ..writeln(
      'insert into public.fincas (id, nombre, ubicacion, tamano_aprox, creado_por, creado_en) '
      "values (${q(fincaId)}, 'Estancia de ejemplo', 'Santa Cruz', '100_200', ${q(ernesto.id)}, "
      "'2025-01-10T12:00:00Z');",
    )
    ..writeln('-- Ernesto queda como dueño por el trigger; los demás:')
    ..writeln(
      'insert into public.usuarios_finca (finca_id, usuario_id, rol, puede_sanidad) values',
    )
    ..writeln(
      [
        for (final p in personas.skip(1))
          '  (${q(fincaId)}, ${q(p.id)}, ${q(p.rol)}, ${p.rol != 'peon'})',
      ].join(',\n'),
    )
    ..writeln(';')
    ..writeln()
    ..writeln(
      'insert into public.marcas (id, finca_id, sigla, dueno_nombre, dueno_usuario_id, creado_por, creado_en) values',
    )
    ..writeln(
      [
        for (final m in marcas)
          '  (${q(m.id)}, ${q(fincaId)}, ${q(m.sigla)}, ${q(m.duenoNombre)}, '
              '${q(personas.firstWhere((p) => p.nombre == m.duenoNombre).id)}, '
              "${q(ernesto.id)}, '2025-01-10T12:00:00Z')",
      ].join(',\n'),
    )
    ..writeln(';')
    ..writeln(
      'insert into public.lotes (id, finca_id, nombre, creado_por, creado_en) values',
    )
    ..writeln(
      [
        for (final l in lotes)
          "  (${q(l.id)}, ${q(fincaId)}, ${q(l.nombre)}, ${q(ernesto.id)}, '2025-01-10T12:00:00Z')",
      ].join(',\n'),
    )
    ..writeln(';')
    ..writeln();

  void enTandas<T>(String encabezado, List<T> filas, String Function(T) fila) {
    for (var i = 0; i < filas.length; i += 200) {
      sql
        ..writeln(encabezado)
        ..writeln(
          filas.skip(i).take(200).map((f) => '  ${fila(f)}').join(',\n'),
        )
        ..writeln(';');
    }
  }

  enTandas(
    'insert into public.animales (id, finca_id, marca_id, numero, arete, nombre, sexo, raza, '
    'fecha_nacimiento, nacimiento_aproximado, categoria_al_registrar, fecha_registro, madre_id, '
    'padre_id, padre_texto, lote_inicial_id, tiene_sena, origen, creado_por, creado_en, actualizado_en) values',
    animales,
    (a) =>
        '(${q(a.id)}, ${q(fincaId)}, ${q(a.marcaId)}, ${q(a.numero)}, ${q(a.arete)}, '
        '${q(a.nombre)}, ${q(a.sexo.codigo)}, ${q(a.raza)}, ${q(a.fechaNacimiento)}, '
        '${q(a.nacimientoAproximado)}, ${q(a.categoriaAlRegistrar.codigo)}, ${q(a.fechaRegistro)}, '
        '${q(a.madreId)}, ${q(a.padreId)}, ${q(a.padreTexto)}, ${q(a.loteInicialId)}, '
        '${q(a.tieneSena)}, ${q(a.origen.codigo)}, ${q(creadoPorAnimal[a.id])}, '
        "'${escribirDia(a.fechaRegistro)}T12:00:00Z', '${escribirDia(a.fechaRegistro)}T12:00:00Z')",
  );
  sql.writeln();

  final ordenados = [...eventos]..sort(compararEventos);
  enTandas(
    'insert into public.eventos (id, finca_id, tipo, fecha, animal_id, lote_id, grupo_id, '
    'datos, anula_id, creado_por, dispositivo_id, creado_en) values',
    ordenados,
    (e) {
      final m = e.aMapa();
      return '(${q(e.id)}, ${q(fincaId)}, ${q(m['tipo'])}, ${q(e.fecha)}, ${q(e.animalId)}, '
          '${q(e.loteId)}, ${q(_grupoUuid(e.grupoId))}, ${q(jsonEncode(m['datos']))}, '
          '${q(e.anulaId)}, ${q(e.creadoPor)}, ${q(e.dispositivoId)}, ${q(m['creado_en'])})';
    },
  );
  sql.writeln();
  enTandas(
    'insert into public.eventos_plata (evento_id, finca_id, monto_centavos, creado_por) values',
    plata,
    (p) =>
        '(${q(p.eventoId)}, ${q(fincaId)}, ${p.montoCentavos}, ${q(ernesto.id)})',
  );

  final pinta = animales.firstWhere((a) => a.nombre == 'Pinta');
  sql
    ..writeln()
    ..writeln(
      'insert into public.cambios (id, finca_id, tabla, fila_id, campo, antes, despues, creado_por, creado_en) values '
      "(${q(uuid())}, ${q(fincaId)}, 'animales', ${q(pinta.id)}, 'nombre', '\"Pintada\"', '\"Pinta\"', "
      "${q(mario.id)}, '2025-02-03T15:00:00Z');",
    )
    ..writeln()
    ..writeln(
      'update public.perfiles p set nombre = u.raw_user_meta_data ->> \'full_name\' '
      'from auth.users u where u.id = p.id;',
    )
    ..writeln()
    ..writeln('commit;');

  final destino = File('../supabase/datos_prueba/finca_ejemplo.sql');
  destino.writeAsStringSync(sql.toString());
  stdout.writeln('Escrito ${destino.path} (${sql.length ~/ 1024} KB)');
}

/// Los grupos se nombran legibles al generar; en la base son uuid.
final _grupos = <String, String>{};
String? _grupoUuid(String? grupo) {
  if (grupo == null) return null;
  return _grupos[grupo] ??= uuid();
}
