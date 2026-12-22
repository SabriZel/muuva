import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/domain/domain.dart';

import 'ayudas.dart';

const ez = Marca(id: 'm1', fincaId: 'f1', sigla: 'EZ', duenoNombre: 'Ernesto');
const cz = Marca(id: 'm2', fincaId: 'f1', sigla: 'CZ', duenoNombre: 'Carmen');

Animal conNumero(String id, String marca, String numero) => Animal(
  id: id,
  fincaId: 'f1',
  marcaId: marca,
  numero: numero,
  sexo: Sexo.hembra,
  categoriaAlRegistrar: Categoria.vaca,
  fechaRegistro: dia(2024, 1, 1),
  origen: OrigenAnimal.cargado,
  raza: 'Nelore',
);

void main() {
  final pinta = conNumero('pinta', 'm2', '157');
  final existentes = [pinta, conNumero('otra', 'm1', '088')];

  RevisionNuevo revisar(
    BorradorAnimal b, {
    List<Marca> marcas = const [ez, cz],
  }) => revisarNuevo(
    b,
    fincaId: 'f1',
    hoy: hoy,
    marcas: marcas,
    existentes: existentes,
  );

  group('Agregar animal', () {
    test('una vaca necesita número, marca y tipo', () {
      final r = revisar(const BorradorAnimal(tipo: TipoNuevo.vaca));
      expect(r.vale, isFalse);
      expect(r.errores[CampoNuevo.numero], MensajesNuevo.faltaNumero);
      expect(r.errores[CampoNuevo.marca], MensajesNuevo.faltaMarca);
      expect(
        revisar(const BorradorAnimal()).errores[CampoNuevo.tipo],
        MensajesNuevo.faltaTipo,
      );
    });

    test('el número es opcional solo para el ternero', () {
      final r = revisar(
        const BorradorAnimal(
          tipo: TipoNuevo.ternero,
          sexoCria: Sexo.macho,
          marcaId: 'm1',
        ),
      );
      expect(r.vale, isTrue);
      expect(r.animal!.numero, isNull);
      expect(r.animal!.categoriaAlRegistrar, Categoria.ternero);
      // A los terneros no se los marca con fierro.
      expect(r.animal!.fierroPuesto, isFalse);
      for (final t in [TipoNuevo.vaquilla, TipoNuevo.toro, TipoNuevo.torete]) {
        expect(
          revisar(BorradorAnimal(tipo: t, marcaId: 'm1')).errores,
          contains(CampoNuevo.numero),
          reason: t.texto,
        );
      }
    });

    test('al ternero hay que decirle macho o hembra', () {
      final r = revisar(
        const BorradorAnimal(tipo: TipoNuevo.ternero, marcaId: 'm1'),
      );
      expect(r.errores[CampoNuevo.sexo], MensajesNuevo.faltaSexo);
      final hembra = revisar(
        const BorradorAnimal(
          tipo: TipoNuevo.ternero,
          sexoCria: Sexo.hembra,
          marcaId: 'm1',
        ),
      );
      expect(hembra.animal!.categoriaAlRegistrar, Categoria.ternera);
      expect(hembra.animal!.sexo, Sexo.hembra);
    });

    test('marca + número repetido en la finca', () {
      final r = revisar(
        const BorradorAnimal(
          tipo: TipoNuevo.vaca,
          marcaId: 'm2',
          numero: ' 157 ',
        ),
      );
      expect(r.vale, isFalse);
      expect(
        r.errores[CampoNuevo.numero],
        'Ya hay un animal con la identificación CZ 157. ¿Es el mismo?',
      );
      expect(r.repetido?.id, 'pinta');
      // Con otra marca, el 157 está libre.
      expect(
        revisar(
          const BorradorAnimal(
            tipo: TipoNuevo.vaca,
            marcaId: 'm1',
            numero: '157',
          ),
        ).vale,
        isTrue,
      );
    });

    test('con una sola marca, va esa', () {
      final r = revisar(
        const BorradorAnimal(tipo: TipoNuevo.toro, numero: '4'),
        marcas: const [ez],
      );
      expect(r.animal!.marcaId, 'm1');
    });

    test('el ternero hereda el dueño y la raza de la madre', () {
      final b = BorradorAnimal(
        tipo: TipoNuevo.ternero,
        sexoCria: Sexo.macho,
        madre: pinta,
      );
      expect(marcaHeredada(b), 'm2');
      expect(
        marcaHeredada(BorradorAnimal(tipo: TipoNuevo.vaca, madre: pinta)),
        isNull,
      );
      final r = revisar(
        BorradorAnimal(
          tipo: TipoNuevo.ternero,
          sexoCria: Sexo.macho,
          madre: pinta,
          marcaId: marcaHeredada(b),
          fechaTexto: '01/12/2026',
        ),
      );
      final a = r.animal!;
      expect(a.marcaId, 'm2');
      expect(a.madreId, 'pinta');
      expect(a.raza, 'Nelore');
      expect(a.origen, OrigenAnimal.nacido);
      expect(r.conParto, isTrue);
    });

    test('sin fecha cierta no se anota el parto de la madre', () {
      final r = revisar(
        BorradorAnimal(
          tipo: TipoNuevo.ternero,
          sexoCria: Sexo.hembra,
          madre: pinta,
          marcaId: 'm2',
          edadTexto: '3',
          unidadEdad: UnidadEdad.meses,
        ),
      );
      expect(r.animal!.nacimientoAproximado, isTrue);
      expect(r.animal!.fechaNacimiento, dia(2026, 9, 20));
      expect(r.conParto, isFalse);
    });

    test('fecha, edad y peso', () {
      expect(leerFechaEscrita('12/03/2024'), dia(2024, 3, 12));
      expect(leerFechaEscrita('1-2-25'), dia(2025, 2, 1));
      expect(leerFechaEscrita('2024-03-12'), dia(2024, 3, 12));
      expect(leerFechaEscrita('31/02/2024'), isNull);
      expect(leerFechaEscrita('ayer'), isNull);
      expect(leerKilos('182,5'), 182.5);

      BorradorAnimal toro({
        String fecha = '',
        String edad = '',
        String peso = '',
      }) => BorradorAnimal(
        tipo: TipoNuevo.toro,
        numero: '4',
        marcaId: 'm1',
        fechaTexto: fecha,
        edadTexto: edad,
        pesoTexto: peso,
      );
      expect(
        revisar(toro(fecha: '1/1/2030')).errores[CampoNuevo.nacimiento],
        MensajesNuevo.fechaFutura,
      );
      expect(
        revisar(toro(fecha: '99/99')).errores[CampoNuevo.nacimiento],
        MensajesNuevo.fechaRara,
      );
      expect(
        revisar(toro(edad: 'mucho')).errores[CampoNuevo.edad],
        MensajesNuevo.edadRara,
      );
      expect(
        revisar(toro(peso: '0')).errores[CampoNuevo.peso],
        MensajesNuevo.pesoRaro,
      );
      final bien = revisar(toro(edad: '4', peso: '780'));
      expect(bien.animal!.fechaNacimiento, dia(2022, 12, 20));
      expect(bien.animal!.nacimientoAproximado, isTrue);
      expect(bien.pesoKg, 780);
      expect(bien.animal!.origen, OrigenAnimal.cargado);
    });

    test('número limpio', () {
      expect(limpiarNumero(' a 12 '), 'A12');
      expect(
        revisar(
          const BorradorAnimal(
            tipo: TipoNuevo.vaca,
            marcaId: 'm1',
            numero: '15#',
          ),
        ).errores[CampoNuevo.numero],
        MensajesNuevo.numeroRaro,
      );
    });
  });

  group('Historia de la madre', () {
    test('la cría agregada a mano sale como "Su cría"', () {
      final cria = Animal(
        id: 'cria',
        fincaId: 'f1',
        marcaId: 'm2',
        sexo: Sexo.macho,
        categoriaAlRegistrar: Categoria.ternero,
        fechaRegistro: hoy,
        fechaNacimiento: dia(2026, 11, 1),
        madreId: 'pinta',
        origen: OrigenAnimal.nacido,
      );
      final lineas = historiaDe(pinta, const [], anulados: {}, crias: [cria]);
      expect(lineas.first.titulo, 'Su cría');
      expect(lineas.first.detalle, 'Ternero · sin marcar');

      // Si ya hay un parto con esa cría, no se repite.
      final parto = ev(
        const DatosParto(criaId: 'cria', sexo: Sexo.macho),
        dia(2026, 11, 1),
        animal: 'pinta',
      );
      final conParto = historiaDe(pinta, [parto], anulados: {}, crias: [cria]);
      expect(conParto.where((l) => l.titulo == 'Su cría'), isEmpty);
      expect(conParto.first.titulo, 'Parió');
    });
  });
}
