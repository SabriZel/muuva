import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/domain/carga/informe.dart';
import 'package:muuva/domain/carga/plan_carga.dart';
import 'package:muuva/domain/carga/toborochi.dart';
import 'package:muuva/domain/domain.dart';

// Una copia de Toborochi inventada (ningún dato es de una finca real).
Map<String, Object?> _copia() {
  Map<String, Object?> fila(String c, String i, Map<String, Object?> d) => {
    'c': c,
    'i': i,
    'd': d,
  };
  Map<String, Object?> animal(String i, Map<String, Object?> d) =>
      fila('animales', i, {'estado': 'activo', 'edadRef': '2026-10-01', ...d});
  var n = 0;
  Map<String, Object?> evento(String animal, Map<String, Object?> d) =>
      fila('eventos', 'e${n++}', {'animal': animal, ...d});
  return {
    'app': 'Toborochi',
    'v': 1,
    'fecha': '2026-12-20T10:00:00.000Z',
    'finca': 'Finca Inventada',
    'filas': [
      fila('config', 'general', {
        'desteteMeses': '6',
        'duenos': ['ROSA', 'TOMAS', 'DOCTORA'],
        'plan': [
          {'id': 'aftosa', 'nombre': 'Aftosa', 'cada': 180},
        ],
      }),
      fila('config', 'pastos', {'lista': <Object?>[]}),
      animal('v1', {
        'cat': 'VACA',
        'sexo': 'H',
        'dueno': 'ROSA',
        'arete': '10',
        'marca': 'SI',
        'sena': 'SI',
        'serie': 'Hato',
        'edadAprox': '>36',
        'nombre': 'Luna',
        'obs': 'Mancha blanca',
        'areteColor': 'Rojo',
        'repro': 'Con cría',
      }),
      animal('v2', {
        'cat': 'VACA',
        'sexo': 'H',
        'dueno': 'ROSA',
        'arete': '11',
        'marca': 'NO',
        'serie': 'Hato',
        'edadAprox': '25-36',
        'repro': 'Con cría',
      }),
      animal('v3', {
        'cat': 'TAMBERA',
        'sexo': 'H',
        'dueno': 'TOMAS',
        'arete': '5',
        'marca': 'SI',
        'serie': 'Lote B',
        'edadAprox': '13-24',
        'repro': 'Malparida',
      }),
      animal('v4', {
        'cat': 'VACA',
        'sexo': 'H',
        'dueno': 'ROSA',
        'arete': '0',
        'marca': 'SI',
        'serie': 'Hato',
        'repro': 'Servida',
      }),
      animal('v5', {
        'cat': 'VACA',
        'sexo': 'H',
        'dueno': 'ROSA',
        'arete': '10',
        'serie': 'Hato',
      }),
      animal('t1', {
        'cat': 'TERNERO',
        'sexo': 'M',
        'dueno': 'ROSA',
        'arete': '10',
        'nac': '2026-10-20',
        'madre': 'v1',
        'marca': 'SI',
        'serie': 'Terneros',
      }),
      animal('t2', {
        'cat': 'TERNERO',
        'sexo': 'H',
        'dueno': 'TOMAS',
        'arete': '12',
        'nac': '2026-11-10',
        'madre': 'v2',
        'serie': 'Terneros',
      }),
      animal('t3', {
        'cat': 'TERNERO',
        'sexo': 'H',
        'dueno': 'ROSA',
        'arete': '13',
        'nac': '2026-09-01',
        'madre': 'x-99',
        'serie': 'Terneros',
      }),
      animal('m1', {
        'cat': 'TERNERO',
        'sexo': 'M',
        'dueno': 'ROSA',
        'arete': '14',
        'nac': '2026-10-01',
        'serie': 'Terneros',
        'estado': 'muerto',
        'estadoF': '2026-10-15',
        'estadoNota': 'Enfermedad – Diarrea',
      }),
      animal('v6', {
        'cat': 'TORO',
        'sexo': 'M',
        'dueno': 'TOMAS',
        'arete': '6',
        'marca': 'SI',
        'serie': 'Lote B',
        'edadAprox': '>36',
      }),
      animal('tor', {
        'cat': 'TORILLO',
        'sexo': 'M',
        'dueno': 'DOCTORA',
        'arete': '7',
        'marca': 'SI',
        'serie': 'Hato',
        'estado': 'vendido',
        'estadoF': '2026-11-08',
      }),
      animal('tor2', {
        'cat': 'TORILLO',
        'sexo': 'M',
        'dueno': 'DOCTORA',
        'arete': '8',
        'serie': 'Hato',
        'estado': 'vendido',
        'estadoF': '2026-11-08',
      }),
      evento('v1', {
        't': 'parto',
        'f': '2026-10-20',
        'cria': 't1',
        'sexo': 'M',
        'vivo': 'SI',
      }),
      evento('v2', {'t': 'parto', 'f': '2026-11-05', 'vivo': 'SI'}),
      evento('v1', {
        't': 'peso',
        'f': '2026-10-01',
        'kg': 400,
        'nota': 'Inventario',
      }),
      evento('v1', {'t': 'peso', 'f': '2026-10-02', 'kg': 430}),
      evento('v3', {
        't': 'diagnostico',
        'f': '2026-10-06',
        'res': 'Preñada',
        'nota': 'Del inventario',
      }),
      evento('v3', {'t': 'aborto', 'f': '2026-11-01', 'nota': 'Malparió'}),
      evento('v4', {
        't': 'servicio',
        'f': '2026-12-18',
        'tipo': 'Inseminación',
        'toro': 'Sindo',
      }),
      evento('v4', {'t': 'nota', 'f': '2026-10-09', 'tieneT': 'Preñada'}),
      evento('v2', {
        't': 'nota',
        'f': '2026-11-20',
        'marcada': 'NO',
        'tieneT': 'Preñada',
      }),
      evento('v1', {'t': 'vacuna', 'f': '2026-12-08', 'prod': 'Ecografía'}),
      evento('v2', {'t': 'vacuna', 'f': '2026-12-08', 'prod': 'Aftosa'}),
      evento('v3', {'t': 'vacuna', 'f': '2026-12-08', 'prod': 'Diarrea'}),
      evento('v2', {
        't': 'desparasitacion',
        'f': '2026-10-20',
        'prod': 'Ivermectina',
        'dosis': '5 ml',
        'retiro': 35,
        'nota': 'Hoja de papel',
      }),
      evento('tor', {'t': 'peso', 'f': '2026-11-01', 'kg': 300}),
      evento('tor2', {'t': 'peso', 'f': '2026-11-01', 'kg': 200}),
      fila('insem', 's1', {
        'animal': 'v4',
        'f': '2026-12-18',
        'estado': 'hecha',
        'tipo': 'Inseminación',
        'toro': 'Sindo',
      }),
      fila('insem', 's2', {
        'animal': 'v2',
        'f': '2026-12-01',
        'estado': 'hecha',
        'tipo': 'Inseminación',
        'toro': 'Sindo',
      }),
      fila('movs', 'mv1', {
        't': 'venta',
        'f': '2026-11-08',
        'animales': ['tor', 'tor2'],
        'kg': 500,
        'monto': 8500,
        'pkg': 17,
        'quien': 'Comprador X',
      }),
      fila('fotos', 'foto1', {'animal': 'v1', 'f': '2026-10-01'}),
      fila('fotos', 'foto2', {'animal': 'v1', 'f': '2026-11-01'}),
      fila('proveedores', 'p1', {'empresa': 'Uno'}),
      fila('tareas', 'k1', {'titulo': 'Algo'}),
      fila('ventas', 'l1', {'animales': <Object?>[]}),
    ],
  };
}

TraduccionToborochi _traducir({
  AjustesToborochi ajustes = const AjustesToborochi(),
  List<Marca> marcas = const [],
}) {
  var n = 0;
  return traducirToborochi(
    _copia(),
    fincaId: 'f1',
    nuevoId: () => 'id${n++}',
    marcasFinca: marcas,
    ajustes: ajustes,
  );
}

void main() {
  late TraduccionToborochi t;
  setUp(() => t = _traducir());

  Animal porNombre(String nombre) =>
      t.plan.animales.firstWhere((a) => t.nombres[a.id] == nombre);
  List<EventoACargar> eventosDe(Animal a, TipoEvento tipo) => [
    for (final e in t.plan.eventos)
      if (e.animalId == a.id && e.datos.tipo == tipo) e,
  ];
  Iterable<Revision> revisiones(TipoRevision tipo) =>
      t.revisiones.where((r) => r.tipo == tipo);

  test('no acepta un archivo que no es de Toborochi', () {
    expect(
      () =>
          traducirToborochi({'app': 'Otra'}, fincaId: 'f1', nuevoId: () => 'x'),
      throwsFormatException,
    );
  });

  test(
    'dueños: sigla por la inicial; sin fierro, dos letras (Doctora = DR)',
    () {
      expect(
        [for (final d in t.duenos) (d.nombre, d.sigla, d.conFierro)],
        [('Rosa', 'R', true), ('Tomas', 'T', true), ('Doctora', 'DR', false)],
      );
      expect(t.plan.marcas.map((m) => m.sigla), ['R', 'T', 'DR']);
      expect(t.plan.marcas.last.conFierro, isFalse);
    },
  );

  test('el fierro viene apagado si el dueño no tiene animales marcados', () {
    // DOCTORA tiene un solo animal grande con "Marca: SI": no alcanza.
    expect(minimoConFierro, 2);
    final doctora = t.duenos.singleWhere((d) => d.nombre == 'Doctora');
    expect(doctora.conFierro, isFalse);
    // ROSA (2 con SI y 1 con NO) y TOMAS (2 con SI) sí tienen fierro.
    expect(t.duenos.where((d) => d.conFierro).map((d) => d.nombre), [
      'Rosa',
      'Tomas',
    ]);
  });

  test('lotes desde la serie y destete de la finca', () {
    expect(t.plan.lotes.map((l) => l.nombre), ['Hato', 'Lote B', 'Terneros']);
    expect(t.plan.edadDesteteMeses, 6);
  });

  test('adulto: identificación de fierro, fierro puesto, seña y edad', () {
    final luna = porNombre('R 10 (Luna)');
    expect(luna.numero, '10');
    expect(luna.categoriaAlRegistrar, Categoria.vaca);
    expect(luna.fierroPuesto, isTrue);
    expect(luna.tieneSena, isTrue);
    expect(luna.fechaNacimiento, dia(2022, 10, 1));
    expect(luna.nacimientoAproximado, isTrue);
    expect(luna.fechaRegistro, dia(2026, 10, 1));
    expect(porNombre('R 11').fierroPuesto, isFalse);
    expect(porNombre('T 5').categoriaAlRegistrar, Categoria.vaquilla);
    expect(porNombre('DR 7').categoriaAlRegistrar, Categoria.torete);
  });

  test('ternero: el número va al arete, sin fierro, con su madre', () {
    final ternero = porNombre('Ternero arete 10');
    expect(ternero.numero, isNull);
    expect(ternero.arete, '10');
    expect(ternero.fierroPuesto, isFalse);
    expect(ternero.madreId, porNombre('R 10 (Luna)').id);
    expect(ternero.origen, OrigenAnimal.nacido);
    expect(ternero.fechaNacimiento, dia(2026, 10, 20));
    expect(
      revisiones(TipoRevision.terneroMarcado).single.texto,
      contains('Ternero arete 10'),
    );
  });

  test('identificación repetida queda afuera; la "0" se avisa', () {
    expect(t.plan.animales, hasLength(11));
    final repetido = revisiones(TipoRevision.repetido).single;
    expect(repetido.gravedad, Gravedad.rojo);
    expect(repetido.clave, 'v5');
    final cero = revisiones(TipoRevision.numeroRaro).single;
    expect(cero.gravedad, Gravedad.ambar);
    expect(cero.clave, 'v4');
    expect(
      revisiones(TipoRevision.sinMadre).single.texto,
      contains('arete 13'),
    );
  });

  test('ajustes de la vista previa: identificación, sigla y fierro', () {
    t = _traducir(
      ajustes: const AjustesToborochi()
          .conNumero('v4', '44')
          .conSigla('DOCTORA', 'dx')
          .conFierroDe('ROSA', tiene: false),
    );
    expect(revisiones(TipoRevision.numeroRaro), isEmpty);
    expect(t.plan.animales.where((a) => a.numero == '44'), hasLength(1));
    expect(t.duenos.last.sigla, 'DX');
    expect(t.duenos.first.conFierro, isFalse);
  });

  test('una sigla que ya es marca de la finca se usa, no se repite', () {
    t = _traducir(
      marcas: const [
        Marca(id: 'mR', fincaId: 'f1', sigla: 'R', duenoNombre: 'Rosa'),
      ],
    );
    expect(t.plan.marcas.map((m) => m.sigla), ['T', 'DR']);
    expect(t.duenos.first.yaEnFinca, isTrue);
    expect(porNombre('R 10 (Luna)').marcaId, 'mR');
  });

  test('partos: la cría sin parto se une al parto sin cría cercano', () {
    final v2 = porNombre('R 11');
    final partos = eventosDe(v2, TipoEvento.parto);
    expect(partos, hasLength(1));
    expect(
      (partos.single.datos as DatosParto).criaId,
      porNombre('Ternera arete 12').id,
    );
    expect(t.plan.cuantos(TipoEvento.parto), 2);
  });

  test('preñez del diagnóstico y del inventario (no tras un parto)', () {
    expect(eventosDe(porNombre('T 5'), TipoEvento.prenez), hasLength(1));
    final v4 = eventosDe(porNombre('R 0'), TipoEvento.prenez).single;
    expect((v4.datos as DatosPrenez).reviso, isNull);
    // Lo que ya está en su lugar (fierro, preñez) no se repite en notas.
    final notas = [
      for (final e in t.plan.eventos)
        if (e.datos case DatosNota(:final texto)) texto,
    ];
    expect(notas.where((n) => n.contains('Fierro:')), isEmpty);
    expect(
      notas.where((n) => n.contains('Ternero al pie: Preñada')),
      hasLength(1), // la de R 11, que no entró como preñez
    );
    expect(eventosDe(porNombre('R 11'), TipoEvento.prenez), isEmpty);
    expect(
      revisiones(TipoRevision.otro).map((r) => r.texto),
      contains(contains('había parido hacía menos de 45 días')),
    );
  });

  test('servicios: la inseminación repetida no se duplica', () {
    expect(eventosDe(porNombre('R 0'), TipoEvento.servicio), hasLength(1));
    final ia = eventosDe(porNombre('R 11'), TipoEvento.servicio).single;
    expect((ia.datos as DatosServicio).forma, FormaServicio.iatf);
    expect((ia.datos as DatosServicio).pajuela, 'Sindo');
  });

  test('vacunas que no son vacunas y desparasitación', () {
    expect(eventosDe(porNombre('R 10 (Luna)'), TipoEvento.vacuna), isEmpty);
    expect(eventosDe(porNombre('R 11'), TipoEvento.vacuna), hasLength(1));
    final diarrea = eventosDe(porNombre('T 5'), TipoEvento.tratamiento).single;
    expect((diarrea.datos as DatosTratamiento).problema, 'Diarrea');
    final parasitos =
        eventosDe(porNombre('R 11'), TipoEvento.tratamiento).single.datos
            as DatosTratamiento;
    expect(parasitos.problema, 'Parásitos');
    expect(parasitos.diasRetiro, 35);
    expect(revisiones(TipoRevision.reclasificado), hasLength(2));
  });

  test('pesos: la procedencia no es nota; el salto raro se avisa', () {
    final luna = porNombre('R 10 (Luna)');
    expect(eventosDe(luna, TipoEvento.pesaje), hasLength(2));
    final notas = [
      for (final e in eventosDe(luna, TipoEvento.nota))
        (e.datos as DatosNota).texto,
    ];
    expect(notas.where((n) => n.contains('Inventario')), isEmpty);
    expect(notas, contains('Mancha blanca · Arete color Rojo'));
    expect(
      revisiones(TipoRevision.pesoRaro).single.texto,
      contains('Subió 30'),
    );
  });

  test('venta de dos animales: kilos y plata por su último peso', () {
    final ventas = [
      for (final e in t.plan.eventos)
        if (e.datos is DatosVenta) e,
    ];
    expect([for (final v in ventas) (v.datos as DatosVenta).kg], [300, 200]);
    expect([for (final v in ventas) v.montoCentavos], [510000, 340000]);
    expect(ventas.first.grupoId, isNotNull);
    expect(ventas.first.grupoId, ventas.last.grupoId);
    expect(ventas.first.detallePlata, 'Venta de ganado · 17 Bs/kg');
    expect((ventas.first.datos as DatosVenta).comprador, 'Comprador X');
  });

  test('muerto: baja con su causa', () {
    final baja = eventosDe(
      porNombre('Ternero arete 14'),
      TipoEvento.baja,
    ).single;
    expect((baja.datos as DatosBaja).causa, CausaBaja.enfermedad);
    expect((baja.datos as DatosBaja).nota, 'Diarrea');
    expect(baja.fecha, dia(2026, 10, 15));
  });

  test('fotos y lo que no se carga', () {
    expect(t.plan.fotos.map((f) => f.archivo), [
      'fotos/foto1.jpg',
      'fotos/foto2.jpg',
    ]);
    expect(t.noSeCargan, {
      'Proveedores': 1,
      'Tareas': 1,
      'Listas de venta': 1,
      'Plan sanitario': 1,
      'Pastos': 1,
    });
  });

  test('informe: cuadra lo que cuadra y explica lo demás', () {
    final hoy = dia(2026, 12, 22);
    const reglas = ReglasFinca(edadDesteteMeses: 6);
    final eventos = [
      for (final e in t.plan.eventos)
        Evento(
          id: e.id,
          fincaId: 'f1',
          fecha: e.fecha,
          datos: e.datos,
          creadoPor: 'u1',
          creadoEn: DateTime.utc(2026, 12, 22),
          animalId: e.animalId,
          grupoId: e.grupoId,
        ),
    ];
    final rebano = calcularRebano(
      t.plan.animales,
      eventos,
      hoy: hoy,
      reglas: reglas,
    );
    final filas = {
      for (final f in compararConToborochi(
        t.referencia,
        rebano,
        reglas: reglas,
        nombres: t.nombres,
      ))
        f.titulo: f,
    };
    expect(filas['En el campo']!.cuadra, isTrue);
    expect(filas['Vendidos']!.muuva, 2);
    expect(filas['Muertos']!.muuva, 1);
    final servidas = filas['Servidas']!;
    expect((servidas.toborochi, servidas.muuva), (1, 2));
    expect(
      servidas.explicaciones.single,
      allOf(contains('R 11'), contains('un servicio después')),
    );
    final conCria = filas['Con cría']!;
    expect((conCria.toborochi, conCria.muuva), (2, 0));
    expect(
      conCria.explicaciones,
      contains(allOf(contains('R 10 (Luna)'), contains('más de 60 días'))),
    );
    expect(filas['Malparidas']!.explicaciones.single, contains('T 5'));
    expect(filas['Último peso igual']!.cuadra, isTrue);
  });

  test('saltos de peso', () {
    expect(
      saltosDePeso([
        (fecha: dia(2026, 1, 1), kg: 300),
        (fecha: dia(2026, 1, 11), kg: 310),
        (fecha: dia(2026, 1, 12), kg: 290),
        (fecha: dia(2026, 1, 12), kg: 295),
      ]),
      [
        'Bajó 20 kg en 1 día (310 → 290 kg, 11/01 → 12/01)',
        'Dos pesos distintos el mismo día (290 → 295 kg, 12/01 → 12/01)',
      ],
    );
  });
}
