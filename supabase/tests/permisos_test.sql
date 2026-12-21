-- Pruebas de permisos (RLS, grants y triggers). Corren con `supabase test db`.
-- Todo pasa dentro de una transacción que se deshace al final.
begin;
create extension if not exists pgtap with schema extensions;
set search_path = public, extensions;

select plan(50);

-- Personas: dueño, capataz, peón, veterinario, un extraño y un invitado.
insert into auth.users (id, email, aud, role) values
  ('10000000-0000-4000-8000-000000000001', 'dueno@prueba.test', 'authenticated', 'authenticated'),
  ('10000000-0000-4000-8000-000000000002', 'capataz@prueba.test', 'authenticated', 'authenticated'),
  ('10000000-0000-4000-8000-000000000003', 'peon@prueba.test', 'authenticated', 'authenticated'),
  ('10000000-0000-4000-8000-000000000004', 'vete@prueba.test', 'authenticated', 'authenticated'),
  ('10000000-0000-4000-8000-000000000005', 'extrano@prueba.test', 'authenticated', 'authenticated'),
  ('10000000-0000-4000-8000-000000000006', 'Invitado@Prueba.test', 'authenticated', 'authenticated');

-- Entra como [usuario] (llamar con el rol postgres; después `set local role authenticated`).
create function pg_temp.como(usuario uuid) returns void language sql as $$
  select set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', usuario,
      'role', 'authenticated',
      'email', (select email from auth.users where id = usuario)
    )::text,
    true
  );
$$;

-- ---------------------------------------------------------------------------
-- El dueño crea la finca y arma todo.
select pg_temp.como('10000000-0000-4000-8000-000000000001');
set local role authenticated;

insert into fincas (id, nombre) values ('20000000-0000-4000-8000-000000000001', 'Finca de prueba');
select is(rol_en('20000000-0000-4000-8000-000000000001'), 'dueno', 'quien crea la finca queda como dueño');

insert into usuarios_finca (finca_id, usuario_id, rol) values
  ('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000002', 'capataz'),
  ('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000003', 'peon'),
  ('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000004', 'veterinario');
insert into marcas (id, finca_id, sigla, dueno_nombre) values
  ('30000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'EZ', 'Ernesto');
insert into lotes (id, finca_id, nombre) values
  ('40000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'Lote 1'),
  ('40000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000001', 'Lote 2');
insert into animales (id, finca_id, marca_id, numero, nombre, sexo, categoria_al_registrar, fecha_registro, origen) values
  ('50000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001',
   '30000000-0000-4000-8000-000000000001', '157', 'Pinta', 'H', 'vaca', '2025-01-10', 'cargado');
insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
  ('60000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'vacuna', '2026-12-01',
   '50000000-0000-4000-8000-000000000001', '{"producto": "Aftosa"}', '10000000-0000-4000-8000-000000000001', now()),
  ('60000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000001', 'pesaje', '2026-12-02',
   '50000000-0000-4000-8000-000000000001', '{"kg": 420}', '10000000-0000-4000-8000-000000000001', now()),
  ('60000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000001', 'venta', '2026-12-03',
   '50000000-0000-4000-8000-000000000001', '{"kg": 430}', '10000000-0000-4000-8000-000000000001', now());
insert into eventos_plata (evento_id, finca_id, monto_centavos) values
  ('60000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000001', 473000);

select is((select count(*)::int from eventos_plata), 1, 'dueño: ve el monto de la venta');
select throws_ok(
  $$ insert into eventos_plata (evento_id, finca_id, monto_centavos) values
     ('60000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000001', 100) $$,
  '42501', null, 'dueño: no se pone monto a un evento que no es compra ni venta'
);
select throws_ok(
  $$ update eventos set fecha = fecha $$,
  '42501', null, 'dueño: no puede editar eventos'
);
select throws_ok(
  $$ delete from eventos $$,
  '42501', null, 'dueño: no puede borrar eventos'
);
select throws_ok(
  $$ delete from animales $$,
  '42501', null, 'dueño: no puede borrar animales'
);
select throws_ok(
  $$ update eventos_plata set monto_centavos = 1 $$,
  '42501', null, 'dueño: no puede editar montos'
);
select throws_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000009', '20000000-0000-4000-8000-000000000001', 'pesaje', '2026-12-04',
      '50000000-0000-4000-8000-000000000001', '{"kg": 1}', '10000000-0000-4000-8000-000000000002', now()) $$,
  '42501', null, 'nadie anota a nombre de otro (creado_por)'
);
select lives_ok(
  $$ update fincas set nombre = 'Estancia de prueba', actualizado_en = now() + interval '1 second'
     where id = '20000000-0000-4000-8000-000000000001' $$,
  'dueño: edita la finca'
);

-- "Gana el último cambio": un cambio más viejo se ignora; uno nuevo sube el seq.
reset role;
create temp table seq_antes as select seq from animales where id = '50000000-0000-4000-8000-000000000001';
grant select on seq_antes to authenticated;
select pg_temp.como('10000000-0000-4000-8000-000000000001');
set local role authenticated;
update animales set nombre = 'Pintada', actualizado_en = now() - interval '1 day'
  where id = '50000000-0000-4000-8000-000000000001';
select is(
  (select nombre from animales where id = '50000000-0000-4000-8000-000000000001'), 'Pinta',
  'un cambio más viejo que el guardado no gana'
);
update animales set arete = '0457', actualizado_en = now() + interval '1 minute'
  where id = '50000000-0000-4000-8000-000000000001';
select cmp_ok(
  (select seq from animales where id = '50000000-0000-4000-8000-000000000001'), '>',
  (select seq from seq_antes),
  'editar un animal le da un seq nuevo (para que los celulares lo bajen)'
);

-- ---------------------------------------------------------------------------
-- Capataz.
reset role;
select pg_temp.como('10000000-0000-4000-8000-000000000002');
set local role authenticated;

select is((select count(*)::int from eventos_plata), 0, 'capataz: recibe 0 filas de eventos_plata');
select is((select count(*)::int from eventos), 3, 'capataz: ve todos los eventos');
select is((select count(*)::int from perfiles), 4, 'capataz: ve los perfiles de su equipo');
select throws_ok(
  $$ insert into eventos_plata (evento_id, finca_id, monto_centavos, creado_por) values
     ('60000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000001', 1,
      '10000000-0000-4000-8000-000000000002') $$,
  '42501', null, 'capataz: no puede poner montos'
);
select lives_ok(
  $$ insert into lotes (id, finca_id, nombre) values
     ('40000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000001', 'Lote 3') $$,
  'capataz: crea lotes'
);
select lives_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000010', '20000000-0000-4000-8000-000000000001', 'movimiento', '2026-12-05',
      '50000000-0000-4000-8000-000000000001', '{"lote_nuevo_id": "40000000-0000-4000-8000-000000000002"}',
      '10000000-0000-4000-8000-000000000002', now()) $$,
  'capataz: mueve de lote'
);
update fincas set nombre = 'Me la quedo', actualizado_en = now() + interval '1 hour';
select is(
  (select nombre from fincas where id = '20000000-0000-4000-8000-000000000001'), 'Estancia de prueba',
  'capataz: no puede editar la finca'
);
select throws_ok(
  $$ insert into usuarios_finca (finca_id, usuario_id, rol) values
     ('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000005', 'dueno') $$,
  '42501', null, 'capataz: no puede sumar gente'
);

-- ---------------------------------------------------------------------------
-- Peón.
reset role;
select pg_temp.como('10000000-0000-4000-8000-000000000003');
set local role authenticated;

select is((select count(*)::int from eventos_plata), 0, 'peón: recibe 0 filas de eventos_plata');
select lives_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000020', '20000000-0000-4000-8000-000000000001', 'pesaje', '2026-12-06',
      '50000000-0000-4000-8000-000000000001', '{"kg": 1820}', '10000000-0000-4000-8000-000000000003', now()) $$,
  'peón: anota un pesaje'
);
select lives_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, anula_id, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000021', '20000000-0000-4000-8000-000000000001', 'anulacion', '2026-12-06',
      '50000000-0000-4000-8000-000000000001', '{}', '60000000-0000-4000-8000-000000000020',
      '10000000-0000-4000-8000-000000000003', now()) $$,
  'peón: anula su pesaje equivocado'
);
select throws_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000022', '20000000-0000-4000-8000-000000000001', 'venta', '2026-12-06',
      '50000000-0000-4000-8000-000000000001', '{}', '10000000-0000-4000-8000-000000000003', now()) $$,
  '42501', null, 'peón: no puede anotar ventas'
);
select throws_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000023', '20000000-0000-4000-8000-000000000001', 'compra', '2026-12-06',
      '50000000-0000-4000-8000-000000000001', '{}', '10000000-0000-4000-8000-000000000003', now()) $$,
  '42501', null, 'peón: no puede anotar compras'
);
select throws_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000024', '20000000-0000-4000-8000-000000000001', 'movimiento', '2026-12-06',
      '50000000-0000-4000-8000-000000000001', '{"lote_nuevo_id": "40000000-0000-4000-8000-000000000001"}',
      '10000000-0000-4000-8000-000000000003', now()) $$,
  '42501', null, 'peón: no mueve lotes'
);
select throws_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, anula_id, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000025', '20000000-0000-4000-8000-000000000001', 'anulacion', '2026-12-06',
      '50000000-0000-4000-8000-000000000001', '{}', '60000000-0000-4000-8000-000000000003',
      '10000000-0000-4000-8000-000000000003', now()) $$,
  '42501', null, 'peón: no puede anular una venta'
);
select lives_ok(
  $$ insert into animales (id, finca_id, marca_id, sexo, categoria_al_registrar, fecha_registro, origen) values
     ('50000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000001',
      '30000000-0000-4000-8000-000000000001', 'M', 'ternero', '2026-12-06', 'nacido') $$,
  'peón: agrega un ternero sin número'
);
select throws_ok(
  $$ insert into animales (id, finca_id, marca_id, sexo, categoria_al_registrar, fecha_registro, origen) values
     ('50000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000001',
      '30000000-0000-4000-8000-000000000001', 'H', 'vaca', '2026-12-06', 'cargado') $$,
  '23514', null, 'una vaca sin número no se puede cargar'
);
update animales set nombre = 'Otra', actualizado_en = now() + interval '2 hours';
select throws_ok(
  $$ insert into lotes (id, finca_id, nombre) values
     ('40000000-0000-4000-8000-000000000004', '20000000-0000-4000-8000-000000000001', 'Lote 4') $$,
  '42501', null, 'peón: no crea lotes'
);

-- ---------------------------------------------------------------------------
-- Veterinario.
reset role;
select is(
  (select nombre from animales where id = '50000000-0000-4000-8000-000000000001'), 'Pinta',
  'peón: no puede editar animales'
);
select pg_temp.como('10000000-0000-4000-8000-000000000004');
set local role authenticated;

select is((select count(*)::int from eventos_plata), 0, 'veterinario: recibe 0 filas de eventos_plata');
select results_eq(
  $$ select tipo from eventos order by tipo $$,
  $$ values ('vacuna') $$,
  'veterinario: solo ve sanidad y reproducción (ni pesajes, ni ventas, ni sus anulaciones)'
);
select lives_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000030', '20000000-0000-4000-8000-000000000001', 'prenez', '2026-12-07',
      '50000000-0000-4000-8000-000000000001', '{"resultado": "prenada", "meses": 4}',
      '10000000-0000-4000-8000-000000000004', now()) $$,
  'veterinario: anota un tacto'
);
select lives_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, anula_id, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000031', '20000000-0000-4000-8000-000000000001', 'anulacion', '2026-12-07',
      '50000000-0000-4000-8000-000000000001', '{}', '60000000-0000-4000-8000-000000000030',
      '10000000-0000-4000-8000-000000000004', now()) $$,
  'veterinario: anula su tacto'
);
select is((select count(*)::int from eventos), 3, 'veterinario: ve su tacto y la anulación');
select throws_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000032', '20000000-0000-4000-8000-000000000001', 'pesaje', '2026-12-07',
      '50000000-0000-4000-8000-000000000001', '{"kg": 400}', '10000000-0000-4000-8000-000000000004', now()) $$,
  '42501', null, 'veterinario: no anota pesajes'
);
select throws_ok(
  $$ insert into animales (id, finca_id, marca_id, numero, sexo, categoria_al_registrar, fecha_registro, origen) values
     ('50000000-0000-4000-8000-000000000004', '20000000-0000-4000-8000-000000000001',
      '30000000-0000-4000-8000-000000000001', '999', 'H', 'vaca', '2026-12-07', 'cargado') $$,
  '42501', null, 'veterinario: no agrega animales'
);

-- ---------------------------------------------------------------------------
-- Extraño (sin finca en común).
reset role;
select pg_temp.como('10000000-0000-4000-8000-000000000005');
set local role authenticated;

select is((select count(*)::int from fincas), 0, 'extraño: no ve la finca');
select is((select count(*)::int from animales), 0, 'extraño: no ve los animales');
select is((select count(*)::int from eventos), 0, 'extraño: no ve los eventos');
select is((select count(*)::int from perfiles), 1, 'extraño: solo ve su propio perfil');
select throws_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000040', '20000000-0000-4000-8000-000000000001', 'pesaje', '2026-12-08',
      '50000000-0000-4000-8000-000000000001', '{"kg": 1}', '10000000-0000-4000-8000-000000000005', now()) $$,
  '42501', null, 'extraño: no anota en una finca ajena'
);
insert into fincas (id, nombre) values ('20000000-0000-4000-8000-000000000002', 'Mi finca');
insert into lotes (id, finca_id, nombre) values
  ('40000000-0000-4000-8000-000000000010', '20000000-0000-4000-8000-000000000002', 'Lote 1');
select throws_ok(
  $$ insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
     ('60000000-0000-4000-8000-000000000041', '20000000-0000-4000-8000-000000000002', 'pesaje', '2026-12-08',
      '50000000-0000-4000-8000-000000000001', '{"kg": 1}', '10000000-0000-4000-8000-000000000005', now()) $$,
  '23503', null, 'no se puede anotar en mi finca un animal de otra finca'
);

-- ---------------------------------------------------------------------------
-- Invitación: el dueño invita por correo; el invitado entra como capataz.
reset role;
select pg_temp.como('10000000-0000-4000-8000-000000000001');
set local role authenticated;
insert into invitaciones (id, finca_id, correo, rol) values
  ('70000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'invitado@prueba.test', 'capataz');

reset role;
select pg_temp.como('10000000-0000-4000-8000-000000000006');
set local role authenticated;
select is((select count(*)::int from invitaciones), 1, 'invitado: ve su invitación');
select results_eq(
  $$ select * from aceptar_invitaciones() $$,
  $$ values ('20000000-0000-4000-8000-000000000001'::uuid) $$,
  'invitado: al aceptar entra a la finca'
);
select is(rol_en('20000000-0000-4000-8000-000000000001'), 'capataz', 'invitado: queda como capataz');
select is((select count(*)::int from eventos_plata), 0, 'invitado capataz: recibe 0 filas de eventos_plata');

-- ---------------------------------------------------------------------------
-- Sin sesión (anon) no hay nada; y los eventos no se tocan ni con el
-- usuario postgres.
reset role;
set local role anon;
select throws_ok($$ select count(*) from eventos $$, '42501', null, 'anon: sin acceso a eventos');
select throws_ok($$ select count(*) from fincas $$, '42501', null, 'anon: sin acceso a fincas');
reset role;
select throws_ok(
  $$ delete from eventos where id = '60000000-0000-4000-8000-000000000001' $$,
  '42501', null, 'ni el administrador borra eventos'
);

select * from finish();
rollback;
