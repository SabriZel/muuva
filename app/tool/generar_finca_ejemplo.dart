// Genera supabase/datos_prueba/finca_ejemplo.sql a partir de la finca de
// ejemplo de lib/data/ejemplo/finca_ejemplo.dart.
//
// Uso (desde app/):  dart run tool/generar_finca_ejemplo.dart
//
// Antes de escribir, calcula la finca con las reglas de lib/domain/ en la
// fecha del boceto (19 dic 2026) y se detiene con error si los números no
// cuadran: 142 vacas, 58 terneros, 4 toros y 21 vaquillas y toretes.
//
// Los usuarios de prueba (contraseña "muuva-local") existen solo en el
// Supabase local: `supabase db push` no sube este archivo.

import 'dart:convert';
import 'dart:io';

import 'package:muuva/data/ejemplo/finca_ejemplo.dart';
import 'package:muuva/domain/domain.dart';

void main() {
  final f = generarFincaEjemplo();
  verificar(f);
  escribirSql(f);
}

void verificar(FincaEjemplo f) {
  const reglas = ReglasFinca();
  final hoy = hoyEjemplo;
  final rebano = calcularRebano(
    f.animales,
    f.eventos,
    hoy: hoy,
    reglas: reglas,
  );
  final enFinca = rebano.where((a) => a.enFinca.estado.esta).toList();
  int contar(bool Function(AnimalCalculado) cumple) =>
      enFinca.where(cumple).length;

  final vacas = contar((a) => a.categoria == Categoria.vaca);
  final terneros = contar((a) => a.categoria.esCria);
  final toros = contar((a) => a.categoria == Categoria.toro);
  final recria = contar(
    (a) => a.categoria == Categoria.vaquilla || a.categoria == Categoria.torete,
  );
  final avisos = avisosDeHoy(rebano, hoy, reglas);
  String nombreDe(String id) {
    final a = f.animales.firstWhere((x) => x.id == id);
    return a.nombre ?? a.numero ?? '—';
  }

  stdout
    ..writeln('Estancia de ejemplo al ${escribirDia(hoy)}:')
    ..writeln(
      '  En la finca: ${enFinca.length} '
      '(vacas $vacas, terneros $terneros, toros $toros, '
      'vaquillas y toretes $recria)',
    )
    ..writeln(
      '  Animales en total: ${f.animales.length}, '
      'eventos: ${f.eventos.length}, montos: ${f.plata.length}',
    );
  for (final m in f.marcas) {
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
    if (toros != 4) 'toros: $toros (tienen que ser 4)',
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

String q(Object? v) => switch (v) {
  null => 'null',
  final bool b => b ? 'true' : 'false',
  final num n => '$n',
  final DateTime d => "'${escribirDia(d)}'",
  _ => "'${v.toString().replaceAll("'", "''")}'",
};

void escribirSql(FincaEjemplo f) {
  final fincaId = f.finca.id;
  final creador = f.creador;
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
    sql
      ..writeln(
        'insert into auth.users (instance_id, id, aud, role, email, encrypted_password, '
        'email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, '
        'confirmation_token, recovery_token, email_change_token_new, email_change) values ('
        "'00000000-0000-0000-0000-000000000000', ${q(p.id)}, 'authenticated', 'authenticated', "
        "${q(p.correo)}, extensions.crypt('muuva-local', extensions.gen_salt('bf')), now(), "
        "'{\"provider\":\"email\",\"providers\":[\"email\"]}', "
        "${q(jsonEncode({'full_name': p.nombre}))}, now(), now(), '', '', '', '');",
      )
      ..writeln(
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
      'values (${q(fincaId)}, ${q(f.finca.nombre)}, ${q(f.finca.ubicacion)}, '
      "${q(f.finca.tamanoAprox?.codigo)}, ${q(creador.id)}, '2025-01-10T12:00:00Z');",
    )
    ..writeln(
      '-- ${creador.nombre} queda como dueño por el trigger; los demás:',
    )
    ..writeln(
      'insert into public.usuarios_finca (finca_id, usuario_id, rol, puede_sanidad) values',
    )
    ..writeln(
      [
        for (final p in personas.where((p) => p != creador))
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
        for (final m in f.marcas)
          '  (${q(m.id)}, ${q(fincaId)}, ${q(m.sigla)}, ${q(m.duenoNombre)}, '
              '${q(f.duenoDe(m).id)}, ${q(creador.id)}, \'2025-01-10T12:00:00Z\')',
      ].join(',\n'),
    )
    ..writeln(';')
    ..writeln(
      'insert into public.lotes (id, finca_id, nombre, creado_por, creado_en) values',
    )
    ..writeln(
      [
        for (final l in f.lotes)
          "  (${q(l.id)}, ${q(fincaId)}, ${q(l.nombre)}, ${q(creador.id)}, '2025-01-10T12:00:00Z')",
      ].join(',\n'),
    )
    ..writeln(';')
    ..writeln();

  void enTandas<T>(String encabezado, List<T> filas, String Function(T) fila) {
    for (var i = 0; i < filas.length; i += 200) {
      sql
        ..writeln(encabezado)
        ..writeln(
          filas.skip(i).take(200).map((x) => '  ${fila(x)}').join(',\n'),
        )
        ..writeln(';');
    }
  }

  enTandas(
    'insert into public.animales (id, finca_id, marca_id, numero, arete, nombre, sexo, raza, '
    'fecha_nacimiento, nacimiento_aproximado, categoria_al_registrar, fecha_registro, madre_id, '
    'padre_id, padre_texto, lote_inicial_id, tiene_sena, origen, creado_por, creado_en, actualizado_en) values',
    f.animales,
    (a) =>
        '(${q(a.id)}, ${q(fincaId)}, ${q(a.marcaId)}, ${q(a.numero)}, ${q(a.arete)}, '
        '${q(a.nombre)}, ${q(a.sexo.codigo)}, ${q(a.raza)}, ${q(a.fechaNacimiento)}, '
        '${q(a.nacimientoAproximado)}, ${q(a.categoriaAlRegistrar.codigo)}, ${q(a.fechaRegistro)}, '
        '${q(a.madreId)}, ${q(a.padreId)}, ${q(a.padreTexto)}, ${q(a.loteInicialId)}, '
        '${q(a.tieneSena)}, ${q(a.origen.codigo)}, ${q(f.creadoPorAnimal[a.id])}, '
        "'${escribirDia(a.fechaRegistro)}T12:00:00Z', '${escribirDia(a.fechaRegistro)}T12:00:00Z')",
  );
  sql.writeln();

  final ordenados = [...f.eventos]..sort(compararEventos);
  enTandas(
    'insert into public.eventos (id, finca_id, tipo, fecha, animal_id, lote_id, grupo_id, '
    'datos, anula_id, creado_por, dispositivo_id, creado_en) values',
    ordenados,
    (e) {
      final m = e.aMapa();
      return '(${q(e.id)}, ${q(fincaId)}, ${q(m['tipo'])}, ${q(e.fecha)}, ${q(e.animalId)}, '
          '${q(e.loteId)}, ${q(e.grupoId)}, ${q(jsonEncode(m['datos']))}, '
          '${q(e.anulaId)}, ${q(e.creadoPor)}, ${q(e.dispositivoId)}, ${q(m['creado_en'])})';
    },
  );
  sql.writeln();
  enTandas(
    'insert into public.eventos_plata (evento_id, finca_id, monto_centavos, creado_por) values',
    f.plata,
    (p) =>
        '(${q(p.eventoId)}, ${q(fincaId)}, ${p.montoCentavos}, ${q(creador.id)})',
  );
  sql.writeln();
  for (final c in f.cambios) {
    sql.writeln(
      'insert into public.cambios (id, finca_id, tabla, fila_id, campo, antes, despues, creado_por, creado_en) values '
      "(${q(c.id)}, ${q(fincaId)}, 'animales', ${q(c.filaId)}, ${q(c.campo)}, "
      '${q(jsonEncode(c.antes))}, ${q(jsonEncode(c.despues))}, ${q(c.creadoPor)}, '
      '${q(c.creadoEn.toIso8601String())});',
    );
  }
  sql
    ..writeln()
    ..writeln(
      "update public.perfiles p set nombre = u.raw_user_meta_data ->> 'full_name' "
      'from auth.users u where u.id = p.id;',
    )
    ..writeln()
    ..writeln('commit;');

  final destino = File('../supabase/datos_prueba/finca_ejemplo.sql');
  destino.writeAsStringSync(sql.toString());
  stdout.writeln('Escrito ${destino.path} (${sql.length ~/ 1024} KB)');
}
