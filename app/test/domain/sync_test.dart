import 'package:muuva/domain/domain.dart';
import 'package:test/test.dart';

EntradaParaSubir e(
  int id,
  String tabla,
  String fila, [
  Map<String, Object?>? p,
]) => EntradaParaSubir(
  id: id,
  tabla: tabla,
  filaId: fila,
  payload: p ?? {'id': fila},
);

void main() {
  group('tandas', () {
    test('ordena por tabla para no romper llaves y deja el orden de '
        'creación dentro de cada tabla', () {
      final grupos = armarGrupos([
        e(1, 'eventos', 'ev1'),
        e(2, 'animales', 'a1'),
        e(3, 'eventos_plata', 'ev1'),
        e(4, 'cambios', 'c1'),
        e(5, 'fincas', 'f1'),
        e(6, 'eventos', 'ev2'),
        e(7, 'marcas', 'm1'),
        e(8, 'lotes', 'l1'),
        e(9, 'fotos_animal', 'fo1'),
      ]);
      expect(grupos.map((g) => g.tabla), [
        'fincas',
        'marcas',
        'lotes',
        'animales',
        'fotos_animal',
        'eventos',
        'eventos_plata',
        'cambios',
      ]);
      final eventos = grupos.firstWhere((g) => g.tabla == 'eventos');
      expect(eventos.filas.map((f) => f['id']), ['ev1', 'ev2']);
      expect(eventos.entradas, [
        [1],
        [6],
      ]);
      expect(eventos.soloAgregar, isTrue);
      expect(grupos.first.soloAgregar, isFalse);
    });

    test('una cosa editada dos veces sube una vez, con la última versión, '
        'y se borran las dos entradas', () {
      final grupos = armarGrupos([
        e(3, 'animales', 'a1', {'id': 'a1', 'nombre': 'Pinta'}),
        e(1, 'animales', 'a1', {'id': 'a1', 'nombre': null}),
        e(2, 'animales', 'a2'),
      ]);
      final animales = grupos.single;
      expect(animales.filas, [
        {'id': 'a1', 'nombre': 'Pinta'},
        {'id': 'a2'},
      ]);
      expect(animales.entradas, [
        [1, 3],
        [2],
      ]);
    });

    test('una tabla desconocida va al final', () {
      final grupos = armarGrupos([e(1, 'otra', 'x'), e(2, 'eventos', 'y')]);
      expect(grupos.map((g) => g.tabla), ['eventos', 'otra']);
    });

    test('sin entradas, sin grupos', () {
      expect(armarGrupos(const []), isEmpty);
    });
  });

  test('reintentos con espera creciente: 5 s, 30 s, 2 min, 10 min', () {
    expect(
      [for (var i = 1; i <= 6; i++) esperaReintento(i)],
      const [
        Duration(seconds: 5),
        Duration(seconds: 30),
        Duration(minutes: 2),
        Duration(minutes: 10),
        Duration(minutes: 10),
        Duration(minutes: 10),
      ],
    );
  });

  test('se baja desde un poco antes del último visto', () {
    expect(desdeSeq(0), 0);
    expect(desdeSeq(800), 0);
    expect(desdeSeq(5000), 4000);
  });

  test('gana el cambio más nuevo; con empate, el del servidor', () {
    final antes = DateTime.utc(2026, 11, 30);
    final despues = DateTime.utc(2026, 12, 2);
    expect(ganaElServidor(servidor: antes), isTrue);
    expect(ganaElServidor(local: antes, servidor: despues), isTrue);
    expect(ganaElServidor(local: despues, servidor: antes), isFalse);
    expect(ganaElServidor(local: antes, servidor: antes), isTrue);
  });

  test('columna que identifica cada tabla', () {
    expect(columnaId('eventos_plata'), 'evento_id');
    expect(columnaId('animales'), 'id');
  });

  test('mensajes simples cuando el servidor no acepta algo', () {
    expect(
      mensajeDeRechazo('23505', 'animales'),
      startsWith('Ya había un animal con esa identificación'),
    );
    expect(
      mensajeDeRechazo('42501', 'eventos'),
      'No tienes permiso para anotar esto en esta finca.',
    );
    expect(mensajeDeRechazo('23503', 'eventos'), startsWith('Falta algo'));
    expect(
      mensajeDeRechazo('22P02', 'animales'),
      'El servidor no acepta un dato de este animal.',
    );
    expect(mensajeDeRechazo(null, 'lotes'), 'El servidor no aceptó este lote.');
  });

  group('estado de guardado', () {
    EstadoDeGuardado estado({
      int porSubir = 0,
      int conError = 0,
      bool senal = true,
      bool servidor = true,
      bool falla = false,
    }) => estadoDeGuardado(
      porSubir: porSubir,
      conError: conError,
      haySenal: senal,
      hayServidor: servidor,
      fallaLaRed: falla,
    );

    test('cola vacía con señal: todo guardado', () {
      expect(estado(), (situacion: SituacionGuardado.todoGuardado, cuantas: 0));
    });
    test('con cosas en la cola y señal: subiendo', () {
      expect(estado(porSubir: 3), (
        situacion: SituacionGuardado.subiendo,
        cuantas: 3,
      ));
    });
    test('con señal pero la red falla: se reintenta solo', () {
      expect(estado(porSubir: 3, falla: true), (
        situacion: SituacionGuardado.reintentando,
        cuantas: 3,
      ));
      expect(estado(falla: true).situacion, SituacionGuardado.todoGuardado);
    });
    test('sin señal: cuántas quedan en el celular', () {
      expect(estado(porSubir: 3, senal: false), (
        situacion: SituacionGuardado.sinSenal,
        cuantas: 3,
      ));
    });
    test('los errores mandan', () {
      expect(estado(porSubir: 3, conError: 1, senal: false), (
        situacion: SituacionGuardado.conError,
        cuantas: 1,
      ));
    });
    test('sin servidor: solo en el celular', () {
      expect(estado(porSubir: 2, conError: 1, servidor: false), (
        situacion: SituacionGuardado.soloCelular,
        cuantas: 2,
      ));
    });
  });

  test('qué es cada fila de la cola, en palabras', () {
    expect(queEsLaFila('animales', {'numero': '157'}), 'El animal 157');
    expect(queEsLaFila('animales', {'nombre': 'Pinta'}), 'El animal Pinta');
    expect(queEsLaFila('animales', {}), 'Un animal');
    expect(queEsLaFila('lotes', {'nombre': 'Destete'}), 'El lote Destete');
    expect(queEsLaFila('eventos', {'tipo': 'pesaje'}), 'Algo anotado');
    expect(queEsLaFila('otra', {}), 'Un dato');
  });
}
