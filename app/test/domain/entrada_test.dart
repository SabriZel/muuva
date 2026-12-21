import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/domain/domain.dart';

void main() {
  group('correo', () {
    test('se limpia y se valida', () {
      expect(limpiarCorreo('  Ernesto@Gmail.COM '), 'ernesto@gmail.com');
      expect(correoValido('ernesto@gmail.com'), isTrue);
      expect(correoValido(' ernesto@gmail.com '), isTrue);
      expect(correoValido('ernesto@gmail'), isFalse);
      expect(correoValido('ernesto gmail.com'), isFalse);
      expect(correoValido('@gmail.com'), isFalse);
      expect(correoValido(''), isFalse);
    });
  });

  group('código', () {
    test('solo cuentan los dígitos y tienen que ser 6', () {
      expect(soloDigitos('123 456'), '123456');
      expect(soloDigitos('Código: 12-34'), '1234');
      expect(codigoCompleto('123456'), isTrue);
      expect(codigoCompleto('12345'), isFalse);
      expect(codigoCompleto('1234567'), isFalse);
      expect(codigoCompleto('12345a'), isFalse);
    });
  });

  group('nombre para mostrar', () {
    test('usa el de Google si hay', () {
      expect(
        nombreParaMostrar(correo: 'x@y.com', nombre: ' Ernesto Zelada '),
        'Ernesto Zelada',
      );
    });

    test('si no, lo arma desde el correo', () {
      expect(
        nombreParaMostrar(correo: 'ernesto.zelada@gmail.com'),
        'Ernesto Zelada',
      );
      expect(nombreParaMostrar(correo: 'carmen_77@gmail.com'), 'Carmen');
      expect(nombreParaMostrar(correo: 'x@y.com', nombre: '  '), 'X');
      expect(nombreParaMostrar(correo: '1234@y.com'), '1234');
    });
  });

  group('sigla de la primera marca', () {
    test('iniciales de las dos primeras palabras', () {
      expect(siglaInicial('Ernesto Zelada'), 'EZ');
      expect(siglaInicial('carmen zelada rojas'), 'CZ');
    });

    test('una sola palabra: sus dos primeras letras', () {
      expect(siglaInicial('Ernesto'), 'ER');
      expect(siglaInicial('J'), 'J');
    });

    test('sin tildes, la ñ se queda y sin nombre queda M', () {
      expect(siglaInicial('Óscar Ávila'), 'OA');
      expect(siglaInicial('Ñusta'), 'ÑU');
      expect(siglaInicial('  123 '), 'M');
    });
  });
}
