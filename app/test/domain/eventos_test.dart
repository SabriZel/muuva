import 'dart:convert';

import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('DatosEvento', () {
    test('parto con todo', () {
      final d = DatosEvento.desdeJson('parto', {
        'cria_id': 'c1',
        'sexo': 'H',
        'peso_nacer': 32,
        'nacio_vivo': false,
      });
      expect(d, isA<DatosParto>());
      d as DatosParto;
      expect(d.criaId, 'c1');
      expect(d.sexo, Sexo.hembra);
      expect(d.pesoNacer, 32);
      expect(d.nacioVivo, isFalse);
    });

    test('parto sin datos: nació vivo, sin sexo', () {
      final d = DatosEvento.desdeJson('parto', {}) as DatosParto;
      expect(d.nacioVivo, isTrue);
      expect(d.sexo, isNull);
      expect(d.aJson(), {'nacio_vivo': true});
    });

    test('números como texto con coma y booleanos como texto', () {
      final d = DatosEvento.desdeJson('destete', {'peso': '182,5'});
      expect((d as DatosDestete).peso, 182.5);
      final p = DatosEvento.desdeJson('parto', {'nacio_vivo': 'false'});
      expect((p as DatosParto).nacioVivo, isFalse);
      final t = DatosEvento.desdeJson('parto', {'nacio_vivo': 'quizás'});
      expect((t as DatosParto).nacioVivo, isTrue);
    });

    test('texto vacío cuenta como que no está; número como texto', () {
      final v = DatosEvento.desdeJson('vacuna', {
        'producto': ' Aftosa ',
        'dosis': 2,
        'proxima': '',
      });
      v as DatosVacuna;
      expect(v.producto, 'Aftosa');
      expect(v.dosis, '2');
      expect(v.proxima, isNull);
    });

    test('servicio: forma desconocida queda vacía', () {
      expect(
        (DatosEvento.desdeJson('servicio', {
          'forma': 'iatf',
        }) as DatosServicio).forma,
        FormaServicio.iatf,
      );
      expect(
        (DatosEvento.desdeJson('servicio', {
          'forma': 'x',
        }) as DatosServicio).forma,
        isNull,
      );
    });

    test('faltan datos obligatorios', () {
      expect(() => DatosEvento.desdeJson('pesaje', {}), throwsFormatException);
      expect(
        () => DatosEvento.desdeJson('vacuna', {'producto': ' '}),
        throwsFormatException,
      );
      expect(() => DatosEvento.desdeJson('prenez', {}), throwsFormatException);
      expect(
        () => DatosEvento.desdeJson('prenez', {'resultado': 'quizas'}),
        throwsFormatException,
      );
      expect(
        () => DatosEvento.desdeJson('movimiento', {}),
        throwsFormatException,
      );
      expect(() => DatosEvento.desdeJson('baja', {}), throwsFormatException);
    });

    test('baja con causa desconocida es "otra"', () {
      final b = DatosEvento.desdeJson('baja', {'causa': 'rayo'}) as DatosBaja;
      expect(b.causa, CausaBaja.otra);
      expect(CausaBaja.noAparece.codigo, 'no_aparece');
    });

    test('tipo de una fase siguiente se guarda tal cual', () {
      final d = DatosEvento.desdeJson('lluvia', {'mm': 30});
      expect(d, isA<DatosOtro>());
      expect(d.tipo, TipoEvento.otro);
      expect(d.codigoTipo, 'lluvia');
      expect(d.aJson(), {'mm': 30});
      expect(TipoEvento.desdeCodigo('otro'), TipoEvento.otro);
    });

    test('compra y venta llevan plata', () {
      expect(TipoEvento.compra.llevaPlata, isTrue);
      expect(TipoEvento.venta.llevaPlata, isTrue);
      expect(TipoEvento.pesaje.llevaPlata, isFalse);
    });

    final ejemplos = <DatosEvento>[
      const DatosParto(criaId: 'c1', sexo: Sexo.macho, pesoNacer: 30),
      const DatosDestete(peso: 182),
      const DatosServicio(
        forma: FormaServicio.monta,
        toroId: 't1',
        pajuela: 'Angus',
      ),
      const DatosPrenez(
        resultado: ResultadoPrenez.prenada,
        meses: 4,
        reviso: 'Dr. Rojas',
      ),
      const DatosPrenez(resultado: ResultadoPrenez.vacia),
      DatosVacuna(producto: 'Aftosa', dosis: '2 ml', proxima: dia(2027, 5, 10)),
      const DatosTratamiento(
        problema: 'Bichera',
        producto: 'Ivermectina',
        dosis: '5 ml',
      ),
      const DatosPesaje(kg: 420),
      const DatosMovimiento(loteNuevoId: 'l2'),
      const DatosCastracion(),
      const DatosReproductor(),
      const DatosCompra(vendedor: 'Don Juan', kg: 250),
      const DatosVenta(comprador: 'Frigorífico', kg: 192),
      const DatosBaja(
        causa: CausaBaja.noAparece,
        nota: 'Se fue al monte',
        fotoPath: 'f/a/1.jpg',
        lat: -17.8,
        lng: -63.1,
      ),
      const DatosAparecio(),
      const DatosAnulacion(motivo: 'Me equivoqué de vaca'),
    ];
    for (final d in ejemplos) {
      test('${d.codigoTipo}: ida y vuelta por JSON', () {
        final otra = DatosEvento.desdeJson(
          d.codigoTipo,
          jsonDecode(jsonEncode(d.aJson())) as Map<String, Object?>,
        );
        expect(otra.tipo, d.tipo);
        expect(otra.aJson(), d.aJson());
      });
    }
  });

  group('Evento', () {
    Map<String, Object?> fila() => {
      'id': 'e1',
      'finca_id': 'f1',
      'tipo': 'pesaje',
      'fecha': '2026-12-19',
      'animal_id': 'a1',
      'lote_id': null,
      'grupo_id': 'g1',
      'datos': '{"kg": 420}',
      'anula_id': null,
      'creado_por': 'u1',
      'dispositivo_id': 'cel-1',
      'creado_en': '2026-12-19T14:30:00-04:00',
      'seq': 7,
    };

    test('lee una fila con datos en texto JSON (Drift)', () {
      final e = Evento.desdeMapa(fila());
      expect(e.tipo, TipoEvento.pesaje);
      expect((e.datos as DatosPesaje).kg, 420);
      expect(e.fecha, dia(2026, 12, 19));
      expect(e.creadoEn, DateTime.utc(2026, 12, 19, 18, 30));
      expect(e.seq, 7);
      expect(e.grupoId, 'g1');
    });

    test('ida y vuelta por mapa (Supabase)', () {
      final e = Evento.desdeMapa(fila());
      final otra = Evento.desdeMapa(e.aMapa());
      expect(otra.aMapa(), e.aMapa());
      expect(e.aMapa()['datos'], {'kg': 420});
      expect(e.aMapa()['creado_en'], '2026-12-19T18:30:00.000Z');
    });

    test('datos vacíos o nulos', () {
      final sinDatos = fila()
        ..['tipo'] = 'castracion'
        ..['datos'] = null;
      expect(Evento.desdeMapa(sinDatos).datos, isA<DatosCastracion>());
      final vacio = fila()
        ..['tipo'] = 'aparecio'
        ..['datos'] = ' ';
      expect(Evento.desdeMapa(vacio).datos, isA<DatosAparecio>());
    });

    test('filas rotas', () {
      expect(
        () => Evento.desdeMapa(fila()..['datos'] = 5),
        throwsFormatException,
      );
      expect(
        () => Evento.desdeMapa(fila()..remove('id')),
        throwsFormatException,
      );
    });

    test('un tipo nuevo vuelve con su mismo código', () {
      final e = Evento.desdeMapa(
        fila()
          ..['tipo'] = 'lluvia'
          ..['datos'] = {'mm': 30},
      );
      expect(e.aMapa()['tipo'], 'lluvia');
    });
  });
}
