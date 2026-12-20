import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('fechas', () {
    test('soloDia quita la hora', () {
      expect(soloDia(DateTime(2026, 12, 19, 23, 59)), dia(2026, 12, 19));
    });

    test('diasEntre cruza meses y años', () {
      expect(diasEntre(dia(2026, 12, 19), dia(2027, 1, 1)), 13);
      expect(diasEntre(dia(2027, 1, 1), dia(2026, 12, 19)), -13);
    });

    test('sumarMeses usa el último día si el día no existe', () {
      expect(sumarMeses(dia(2026, 1, 31), 1), dia(2026, 2, 28));
      expect(sumarMeses(dia(2024, 1, 31), 1), dia(2024, 2, 29));
      expect(sumarMeses(dia(2026, 11, 15), 3), dia(2027, 2, 15));
      expect(sumarMeses(dia(2026, 3, 10), -15), dia(2024, 12, 10));
    });

    test('mesesCumplidos', () {
      expect(mesesCumplidos(dia(2026, 1, 15), dia(2026, 2, 14)), 0);
      expect(mesesCumplidos(dia(2026, 1, 15), dia(2026, 2, 15)), 1);
      expect(mesesCumplidos(dia(2026, 1, 31), dia(2026, 2, 28)), 1);
      expect(mesesCumplidos(dia(2020, 12, 1), dia(2026, 12, 20)), 72);
      expect(mesesCumplidos(dia(2026, 3, 1), dia(2026, 1, 1)), -2);
    });

    test('sumarDias y noDespues', () {
      expect(sumarDias(dia(2026, 12, 30), 3), dia(2027, 1, 2));
      expect(noDespues(dia(2026, 1, 1), dia(2026, 1, 1)), isTrue);
      expect(noDespues(dia(2026, 1, 2), dia(2026, 1, 1)), isFalse);
    });

    test('leer y escribir días', () {
      expect(leerDia('2026-12-19'), dia(2026, 12, 19));
      expect(leerDia(' 2026-12-19T10:00:00Z '), dia(2026, 12, 19));
      expect(escribirDia(dia(2026, 1, 5)), '2026-01-05');
    });
  });

  group('modelos', () {
    test('TamanoFinca por código', () {
      expect(TamanoFinca.desdeCodigo('100_200'), TamanoFinca.de100a200);
      expect(TamanoFinca.desdeCodigo('otro'), isNull);
      expect(TamanoFinca.desdeCodigo(null), isNull);
    });

    test('Sexo por código', () {
      expect(Sexo.desdeCodigo('h'), Sexo.hembra);
      expect(Sexo.desdeCodigo(' M'), Sexo.macho);
      expect(() => Sexo.desdeCodigo('X'), throwsFormatException);
    });

    test('Categoria por código, nivel y crías', () {
      expect(Categoria.desdeCodigo(' Vaca '), Categoria.vaca);
      expect(() => Categoria.desdeCodigo('vaquillona'), throwsFormatException);
      expect(Categoria.ternera.esCria, isTrue);
      expect(Categoria.torete.esCria, isFalse);
      expect(Categoria.novillo.sexo, Sexo.macho);
      expect(Categoria.vaca.nombre, 'Vaca');
    });

    test('OrigenAnimal por código', () {
      expect(OrigenAnimal.desdeCodigo('nacido'), OrigenAnimal.nacido);
      expect(OrigenAnimal.comprado.codigo, 'comprado');
      expect(() => OrigenAnimal.desdeCodigo('x'), throwsFormatException);
    });

    test('ReglasFinca toma las edades de la finca', () {
      const finca = Finca(
        id: 'f1',
        nombre: 'Estancia de ejemplo',
        edadDesteteMeses: 7,
        edadAdultoMeses: 20,
      );
      final r = ReglasFinca.de(finca);
      expect(r.edadDesteteMeses, 7);
      expect(r.edadAdultoMeses, 20);
      expect(r.mesesVaciaTrasParto, 4);
      expect(const Finca(id: 'f', nombre: 'x').edadDesteteMeses, 8);
    });

    test('Marca, Lote y EventoPlata guardan sus datos', () {
      const m = Marca(
        id: 'm1',
        fincaId: 'f1',
        sigla: 'EZ',
        duenoNombre: 'Ernesto',
      );
      const l = Lote(id: 'l1', fincaId: 'f1', nombre: 'Lote 2');
      const p = EventoPlata(
        eventoId: 'e1',
        fincaId: 'f1',
        montoCentavos: 125000,
      );
      expect(m.sigla, 'EZ');
      expect(l.activo, isTrue);
      expect(p.moneda, 'BOB');
    });
  });
}
