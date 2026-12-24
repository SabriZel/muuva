import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/domain/domain.dart';

void main() {
  group('nombres de categorías', () {
    test('sin nombres propios usa los de Muuva', () {
      const n = NombresCategorias();
      expect(n.nombre(Categoria.vaquilla), 'Vaquilla');
      expect(n.plural(Categoria.torete), 'Toretes');
    });

    test('con un nombre propio cambia el nombre y el plural', () {
      const n = NombresCategorias({
        Categoria.vaquilla: 'Vaquillona',
        Categoria.torete: 'Torito',
        Categoria.novillo: 'Buey',
      });
      expect(n.nombre(Categoria.vaquilla), 'Vaquillona');
      expect(n.plural(Categoria.vaquilla), 'Vaquillonas');
      expect(n.plural(Categoria.torete), 'Toritos');
      expect(n.plural(Categoria.novillo), 'Bueyes');
      expect(n.nombre(Categoria.vaca), 'Vaca');
    });

    test('plural simple', () {
      expect(pluralizar('Reproductor'), 'Reproductores');
      expect(pluralizar('Lombriz'), 'Lombrices');
      expect(pluralizar('Torito'), 'Toritos');
    });

    test('se guardan solo los que cambian y se leen de vuelta', () {
      final guardar = nombresParaGuardar({
        Categoria.vaquilla: ' Vaquillona ',
        Categoria.vaca: 'Vaca',
        Categoria.toro: '',
      });
      expect(guardar, {'vaquilla': 'Vaquillona'});
      expect(leerNombresCategorias('{"vaquilla":"Vaquillona","otra":"X"}'), {
        Categoria.vaquilla: 'Vaquillona',
      });
      expect(leerNombresCategorias('no es json'), isEmpty);
      expect(leerNombresCategorias(null), isEmpty);
    });

    test('dos categorías no pueden llamarse igual', () {
      expect(
        revisarNombreCategoria(Categoria.vaquilla, 'vaca', const {}),
        contains('Vaca'),
      );
      expect(
        revisarNombreCategoria(Categoria.vaquilla, 'Vaquillona', const {}),
        isNull,
      );
      expect(revisarNombreCategoria(Categoria.vaquilla, '', const {}), isNull);
    });
  });

  test('edades de la finca', () {
    expect(revisarEdades(destete: 6, adulto: 24), isNull);
    expect(revisarEdades(destete: 0, adulto: 24), isNotNull);
    expect(revisarEdades(destete: 12, adulto: 10), contains('mayor'));
  });

  group('lotes', () {
    const lotes = [
      Lote(id: 'l1', fincaId: 'f', nombre: 'Lote 1'),
      Lote(
        id: 'l2',
        fincaId: 'f',
        nombre: 'Recría',
        paraQue: ParaQueLote.recria,
      ),
    ];

    test('nombre obligatorio y sin repetir', () {
      expect(revisarNombreLote('  ', lotes), isNotNull);
      expect(revisarNombreLote('lote 1', lotes), contains('Ya hay'));
      expect(revisarNombreLote('Lote 1', lotes, excepto: 'l1'), isNull);
      expect(revisarNombreLote('Engorde', lotes), isNull);
    });

    test('detalle y archivar', () {
      expect(detalleDeLote(lotes[0], 48), '48 animales');
      expect(detalleDeLote(lotes[1], 1), 'Recría · 1 animal');
      expect(revisarArchivar(0), isNull);
      expect(revisarArchivar(3), contains('Muévelos'));
    });
  });

  test('marcas: sigla limpia, corta y sin repetir', () {
    const marcas = [
      Marca(id: 'm1', fincaId: 'f', sigla: 'EZ', duenoNombre: 'A'),
    ];
    expect(limpiarSigla(' e z '), 'EZ');
    expect(
      revisarMarca(sigla: 'ez', dueno: 'B', marcas: marcas),
      contains('Ya hay'),
    );
    expect(
      revisarMarca(sigla: 'EZ', dueno: 'A', marcas: marcas, excepto: 'm1'),
      isNull,
    );
    expect(revisarMarca(sigla: 'ABCDE', dueno: 'B', marcas: marcas), isNotNull);
    expect(revisarMarca(sigla: 'A-B', dueno: 'B', marcas: marcas), isNotNull);
    expect(revisarMarca(sigla: 'CR', dueno: ' ', marcas: marcas), isNotNull);
    expect(revisarMarca(sigla: 'CR', dueno: 'Dueño C', marcas: marcas), isNull);
  });

  group('equipo', () {
    test('qué puede cada rol', () {
      expect(RolFinca.dueno.manejaElEquipo, isTrue);
      expect(RolFinca.capataz.manejaElEquipo, isFalse);
      expect(RolFinca.capataz.manejaLotesYMarcas, isTrue);
      expect(RolFinca.peon.manejaLotesYMarcas, isFalse);
      expect(RolFinca.desdeCodigo('veterinario'), RolFinca.veterinario);
    });

    test('invitar: correo bien escrito y una sola vez', () {
      String? revisar(String c) => revisarInvitacion(
        correo: c,
        correosDelEquipo: const ['a@finca.test'],
        invitados: const ['b@finca.test'],
      );
      expect(revisar('mal'), isNotNull);
      expect(revisar(' A@finca.test'), contains('ya está'));
      expect(revisar('b@finca.test'), contains('Ya la invitaste'));
      expect(revisar('c@finca.test'), isNull);
    });

    test('quitar acceso: ni a uno mismo ni al último dueño', () {
      expect(
        revisarQuitar(
          quien: 'a',
          a: 'a',
          rolDeA: RolFinca.dueno,
          duenosActivos: 2,
        ),
        isNotNull,
      );
      expect(
        revisarQuitar(
          quien: 'a',
          a: 'b',
          rolDeA: RolFinca.dueno,
          duenosActivos: 1,
        ),
        contains('al menos un dueño'),
      );
      expect(
        revisarQuitar(
          quien: 'a',
          a: 'b',
          rolDeA: RolFinca.capataz,
          duenosActivos: 1,
        ),
        isNull,
      );
    });
  });
}
