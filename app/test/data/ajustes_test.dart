import 'dart:convert';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muuva/data/local/base_local.dart';
import 'package:muuva/data/repositorios/animales_repositorio.dart';
import 'package:muuva/data/repositorios/equipo_repositorio.dart';
import 'package:muuva/data/repositorios/eventos_repositorio.dart';
import 'package:muuva/data/repositorios/fincas_repositorio.dart';
import 'package:muuva/data/repositorios/repositorio.dart';
import 'package:muuva/data/sync/sincronizador.dart';
import 'package:muuva/domain/domain.dart';

import 'servidor_falso.dart';

const yoId = '00000000-0000-4000-8000-0000000000aa';
final hoy = dia(2026, 12, 20);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late BaseLocal db;
  late FincasRepositorio fincas;
  late Finca finca;

  Future<BaseLocal> celular() async {
    final b = BaseLocal(NativeDatabase.memory());
    addTearDown(b.close);
    await b.cambiarYo(const YoCompanion(usuarioId: Value(yoId)));
    return b;
  }

  Future<List<EntradaCola>> cola(BaseLocal b, String tabla) =>
      (b.select(b.colaPorSubir)..where((c) => c.tabla.equals(tabla))).get();

  setUp(() async {
    db = await celular();
    fincas = FincasRepositorio(db);
    finca = await fincas.crearFinca(
      nombre: 'El Rodeo',
      siglaMarca: 'EZ',
      duenoMarca: 'Ernesto',
    );
  });

  group('la finca', () {
    test('cambiar nombre, edades y nombres de categorías queda en la '
        'cola', () async {
      await fincas.cambiarFinca(
        finca.con(
          nombre: 'Estancia El Rodeo',
          edadDesteteMeses: 6,
          nombresCategorias: {Categoria.vaquilla: 'Vaquillona'},
        ),
      );
      final guardada = (await fincas.verFincaActiva().first)!;
      expect(guardada.nombre, 'Estancia El Rodeo');
      expect(guardada.edadDesteteMeses, 6);
      expect(guardada.nombresCategorias, {Categoria.vaquilla: 'Vaquillona'});

      final subir = (await cola(db, 'fincas')).last;
      expect(subir.operacion, 'update');
      final fila = jsonDecode(subir.payload) as Map<String, Object?>;
      expect(fila['nombres_categorias'], {'vaquilla': 'Vaquillona'});
      expect(fila['edad_destete_meses'], 6);
    });
  });

  group('marcas', () {
    test('se agrega una sin fierro y se edita la sigla', () async {
      final m = await fincas.agregarMarca(
        fincaId: finca.id,
        sigla: ' cr ',
        duenoNombre: 'Dueño C',
        conFierro: false,
      );
      expect(m.sigla, 'CR');
      expect(m.conFierro, isFalse);
      await fincas.editarMarca(m.con(sigla: 'cv', conFierro: true));
      final marcas = await fincas.verMarcas(finca.id).first;
      final editada = marcas.firstWhere((x) => x.id == m.id);
      expect(editada.sigla, 'CV');
      expect(editada.conFierro, isTrue);
      expect((await cola(db, 'marcas')).last.operacion, 'update');
    });

    test('no deja dos marcas con la misma sigla', () async {
      final m = await fincas.agregarMarca(
        fincaId: finca.id,
        sigla: 'CR',
        duenoNombre: 'Dueño C',
      );
      expect(
        () => fincas.editarMarca(m.con(sigla: 'EZ')),
        throwsA(isA<NoSePuedeGuardar>()),
      );
    });
  });

  group('lotes', () {
    test('se crea con para qué es, se renombra y se archiva', () async {
      final l = await fincas.agregarLote(
        fincaId: finca.id,
        nombre: ' Recría ',
        paraQue: ParaQueLote.recria,
      );
      expect(l.nombre, 'Recría');
      await fincas.editarLote(l.con(nombre: 'Recría machos'));
      var lotes = await fincas.verLotes(finca.id).first;
      expect(lotes.map((x) => x.nombre), contains('Recría machos'));
      expect(lotes.firstWhere((x) => x.id == l.id).paraQue, ParaQueLote.recria);

      await fincas.editarLote(l.con(nombre: 'Recría machos', activo: false));
      lotes = await fincas.verLotes(finca.id).first;
      expect(lotes.map((x) => x.id), isNot(contains(l.id)));
      final ultima = jsonDecode((await cola(db, 'lotes')).last.payload) as Map;
      expect(ultima['activo'], isFalse);
      expect(ultima['para_que'], 'recria');
    });
  });

  group('equipo', () {
    late ServidorFalso servidor;
    late EquipoRepositorio equipo;

    setUp(() {
      servidor = ServidorFalso();
      equipo = EquipoRepositorio(db, servidor: servidor);
    });

    test('quien creó la finca aparece como dueño', () async {
      await db
          .into(db.perfiles)
          .insert(
            PerfilesCompanion.insert(
              id: yoId,
              nombre: const Value('Ernesto'),
              correo: const Value('ernesto@finca.test'),
            ),
          );
      final miembros = await equipo.verEquipo(finca.id).first;
      expect(miembros.single.nombre, 'Ernesto');
      expect(miembros.single.rol, RolFinca.dueno);
    });

    test('invitar y retirar la invitación', () async {
      await equipo.invitar(
        fincaId: finca.id,
        correo: ' Mario@Finca.test ',
        rol: RolFinca.capataz,
      );
      final pendientes = await equipo.verInvitaciones(finca.id).first;
      expect(pendientes.single.correo, 'mario@finca.test');
      expect(pendientes.single.rol, RolFinca.capataz);
      expect(servidor.de('invitaciones'), hasLength(1));

      await equipo.retirarInvitacion(pendientes.single.id);
      expect(await equipo.verInvitaciones(finca.id).first, isEmpty);
    });

    test('quitar acceso: deja de aparecer en el equipo', () async {
      const mario = '00000000-0000-4000-8000-0000000000bb';
      await db
          .into(db.usuariosFinca)
          .insert(
            UsuariosFincaCompanion.insert(
              fincaId: finca.id,
              usuarioId: mario,
              rol: 'capataz',
              creadoEn: DateTime.utc(2026, 12),
            ),
          );
      servidor.agregar('usuarios_finca', {
        'id': '${finca.id}:$mario',
        'finca_id': finca.id,
        'usuario_id': mario,
        'rol': 'capataz',
        'activo': true,
        'creado_en': '2026-12-01T00:00:00Z',
      });
      expect(await equipo.verEquipo(finca.id).first, hasLength(2));
      await equipo.quitarAcceso(fincaId: finca.id, usuarioId: mario);
      expect((await equipo.verEquipo(finca.id).first).map((m) => m.usuarioId), [
        yoId,
      ]);
    });

    test('sin señal o sin permiso lo dice en palabras simples', () async {
      servidor.sinSenal = true;
      await expectLater(
        equipo.invitar(
          fincaId: finca.id,
          correo: 'juan@finca.test',
          rol: RolFinca.peon,
        ),
        throwsA(
          isA<NoSePuedeGuardar>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('Sin señal'),
          ),
        ),
      );
      servidor
        ..sinSenal = false
        ..equipoRechaza = true;
      await expectLater(
        equipo.invitar(
          fincaId: finca.id,
          correo: 'juan@finca.test',
          rol: RolFinca.peon,
        ),
        throwsA(
          isA<NoSePuedeGuardar>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('Solo el dueño'),
          ),
        ),
      );
      expect(
        () => EquipoRepositorio(db).invitar(
          fincaId: finca.id,
          correo: 'juan@finca.test',
          rol: RolFinca.peon,
        ),
        throwsA(isA<NoSePuedeGuardar>()),
      );
    });
  });

  group('identificación repetida', () {
    late ServidorFalso servidor;
    late BaseLocal otro;
    late Animal enOtro;
    late Animal enEste;

    Future<Animal> vaca(BaseLocal b, String numero) async {
      final marcas = await FincasRepositorio(b).verMarcas(finca.id).first;
      return EventosRepositorio(b).agregarAnimal(
        revisarNuevo(
          BorradorAnimal(tipo: TipoNuevo.vaca, numero: numero),
          fincaId: finca.id,
          hoy: hoy,
          marcas: marcas,
          existentes: const [],
        ).animal!,
      );
    }

    Future<void> pesar(BaseLocal b, String id, double kg) =>
        EventosRepositorio(b).anotarEventos(
          fincaId: finca.id,
          fecha: hoy,
          eventos: [EventoAnotado(id, DatosPesaje(kg: kg))],
        );

    /// Dos celulares cargan la EZ 157 sin señal; el otro sube primero.
    setUp(() async {
      servidor = ServidorFalso();
      await Sincronizador(db, servidor).subir();
      otro = await celular();
      await Sincronizador(otro, servidor).bajar(finca.id);

      enOtro = await vaca(otro, '157');
      await pesar(otro, enOtro.id, 400);
      await Sincronizador(otro, servidor).subir();

      enEste = await vaca(db, '157');
      await pesar(db, enEste.id, 420);
      await Sincronizador(db, servidor).subir();
    });

    Future<EntradaCola> repetida() async =>
        (await Sincronizador(db, servidor).verRechazadas().first).firstWhere(
          (e) => esAnimalRepetido(
            tabla: e.tabla,
            operacion: e.operacion,
            error: e.ultimoError,
          ),
        );

    test('queda en "no se pudo subir" como identificación repetida', () async {
      final e = await repetida();
      expect(e.filaId, enEste.id);
      expect(servidor.de('animales'), hasLength(1));
      expect(servidor.de('eventos'), hasLength(1));
    });

    test('"Es el mismo": lo anotado pasa al que ya estaba y sube', () async {
      final sync = Sincronizador(db, servidor);
      final queda = await sync.esElMismo((await repetida()).id);
      expect(queda, enOtro.id);

      final animales = await db.select(db.animales).get();
      expect(animales.map((a) => a.id), [enOtro.id]);
      expect(await sync.verCola().first, (porSubir: 2, conError: 0));

      await sync.subir();
      expect(servidor.de('animales'), hasLength(1));
      final pesajes = servidor
          .de('eventos')
          .where((e) => e['tipo'] == 'pesaje')
          .toList();
      expect(pesajes, hasLength(2));
      expect(pesajes.every((e) => e['animal_id'] == enOtro.id), isTrue);
      final nota = servidor
          .de('eventos')
          .firstWhere((e) => e['tipo'] == 'nota');
      expect(nota['animal_id'], enOtro.id);
      expect(jsonEncode(nota['datos']), contains('EZ 157'));

      await sync.bajar(finca.id);
      final rebano = await AnimalesRepositorio(db)
          .verAnimales(finca.id, hoy: hoy)
          .first;
      expect(rebano.single.animal.numero, '157');
    });

    test('"Es otro": con otro número sube como animal nuevo', () async {
      final sync = Sincronizador(db, servidor);
      final e = await repetida();
      await expectLater(sync.esOtro(e.id, '157'), throwsA(isA<NoSeResuelve>()));
      await sync.esOtro(e.id, ' 158 ');
      await sync.subir();
      expect(
        servidor.de('animales').map((a) => a['numero']),
        unorderedEquals(['157', '158']),
      );
      expect(servidor.de('eventos'), hasLength(2));
      expect(await sync.verRechazadas().first, isEmpty);
    });

    test('"Es el mismo" sin señal no cambia nada', () async {
      servidor.sinSenal = true;
      final e = await repetida();
      await expectLater(
        Sincronizador(db, servidor).esElMismo(e.id),
        throwsA(isA<NoSeResuelve>()),
      );
      expect((await db.select(db.animales).get()).map((a) => a.id), [
        enEste.id,
      ]);
    });
  });
}
