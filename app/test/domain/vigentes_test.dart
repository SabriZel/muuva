import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

import 'ayudas.dart';

void main() {
  test('quita el evento anulado y la anulación', () {
    final pesaje = ev(const DatosPesaje(kg: 400), dia(2026, 12, 1));
    final otro = ev(const DatosPesaje(kg: 410), dia(2026, 12, 2));
    final anulacion = anular(pesaje, dia(2026, 12, 3));
    final vigentes = eventosVigentes([pesaje, otro, anulacion]);
    expect(vigentes, [otro]);
    expect(idsAnulados([pesaje, otro, anulacion]), {pesaje.id});
  });

  test('anular una anulación devuelve el evento original', () {
    final pesaje = ev(const DatosPesaje(kg: 400), dia(2026, 12, 1));
    final anulacion = anular(pesaje, dia(2026, 12, 2));
    final deshacer = anular(anulacion, dia(2026, 12, 3));
    expect(eventosVigentes([deshacer, anulacion, pesaje]), [pesaje]);
  });

  test('una anulación sin anula_id no hace nada', () {
    final pesaje = ev(const DatosPesaje(kg: 400), dia(2026, 12, 1));
    final suelta = ev(const DatosAnulacion(), dia(2026, 12, 2));
    expect(eventosVigentes([pesaje, suelta]), [pesaje]);
  });

  test('un ciclo de anulaciones no se cuelga', () {
    final a = ev(const DatosAnulacion(), hoy, id: 'x', anula: 'y');
    final b = ev(const DatosAnulacion(), hoy, id: 'y', anula: 'x');
    expect(() => idsAnulados([a, b]), returnsNormally);
  });

  test('ordena por fecha, después por cuándo se anotó, después por id', () {
    final tarde = ev(const DatosPesaje(kg: 1), dia(2026, 12, 2));
    final primeroDelDia = ev(const DatosPesaje(kg: 2), dia(2026, 12, 1));
    final segundoDelDia = ev(const DatosPesaje(kg: 3), dia(2026, 12, 1));
    expect(eventosVigentes([tarde, segundoDelDia, primeroDelDia]), [
      primeroDelDia,
      segundoDelDia,
      tarde,
    ]);

    final mismo = DateTime.utc(2026);
    Evento conId(String id) => Evento(
      id: id,
      fincaId: 'f1',
      fecha: hoy,
      datos: const DatosAparecio(),
      creadoPor: 'u1',
      creadoEn: mismo,
    );
    expect(eventosVigentes([conId('b'), conId('a')]).map((e) => e.id), [
      'a',
      'b',
    ]);
  });

  test('hastaElDia, ultimoDe y tiene', () {
    final viejo = ev(const DatosPesaje(kg: 1), dia(2026, 1, 1));
    final nuevo = ev(const DatosPesaje(kg: 2), dia(2026, 6, 1));
    final futuro = ev(const DatosPesaje(kg: 3), dia(2027, 1, 1));
    final lista = eventosVigentes([viejo, nuevo, futuro]);
    expect(hastaElDia(lista, hoy), [viejo, nuevo]);
    expect(ultimoDe(lista, TipoEvento.pesaje), futuro);
    expect(ultimoDe(lista, TipoEvento.parto), isNull);
    expect(tiene(lista, TipoEvento.pesaje), isTrue);
    expect(tiene(lista, TipoEvento.venta), isFalse);
  });
}
