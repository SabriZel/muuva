-- Pruebas de la Parte 9: fierro puesto, dueños sin fierro, eventos `aborto`
-- y `nota`, y fotos_animal. Corren con `supabase test db` (solo local).
begin;
create extension if not exists pgtap with schema extensions;
set search_path = public, extensions;

select plan(14);

insert into auth.users (id, email, aud, role) values
  ('19000000-0000-4000-8000-000000000001', 'dueno9@prueba.test', 'authenticated', 'authenticated'),
  ('19000000-0000-4000-8000-000000000002', 'peon9@prueba.test', 'authenticated', 'authenticated'),
  ('19000000-0000-4000-8000-000000000003', 'vete9@prueba.test', 'authenticated', 'authenticated'),
  ('19000000-0000-4000-8000-000000000004', 'extrano9@prueba.test', 'authenticated', 'authenticated');

create function pg_temp.como(usuario uuid) returns void language sql as $$
  select set_config(
    'request.jwt.claims',
    json_build_object('sub', usuario, 'role', 'authenticated',
      'email', (select email from auth.users where id = usuario))::text,
    true
  );
$$;

-- El dueño arma la finca.
select pg_temp.como('19000000-0000-4000-8000-000000000001');
set local role authenticated;
insert into fincas (id, nombre) values ('29000000-0000-4000-8000-000000000001', 'Finca 9');
insert into usuarios_finca (finca_id, usuario_id, rol) values
  ('29000000-0000-4000-8000-000000000001', '19000000-0000-4000-8000-000000000002', 'peon'),
  ('29000000-0000-4000-8000-000000000001', '19000000-0000-4000-8000-000000000003', 'veterinario');
insert into marcas (id, finca_id, sigla, dueno_nombre) values
  ('39000000-0000-4000-8000-000000000001', '29000000-0000-4000-8000-000000000001', 'A', 'Dueño A');
insert into marcas (id, finca_id, sigla, dueno_nombre, con_fierro) values
  ('39000000-0000-4000-8000-000000000002', '29000000-0000-4000-8000-000000000001', 'DR', 'Dueño D', false);

select is(
  (select con_fierro from marcas where id = '39000000-0000-4000-8000-000000000001'),
  true, 'una marca tiene fierro si no se dice otra cosa');
select is(
  (select con_fierro from marcas where id = '39000000-0000-4000-8000-000000000002'),
  false, 'un dueño puede quedar sin fierro');

-- Un ternero sin identificación y con "fierro puesto: no".
insert into animales (id, finca_id, marca_id, arete, sexo, categoria_al_registrar,
  fecha_registro, origen, fierro_puesto) values
  ('59000000-0000-4000-8000-000000000001', '29000000-0000-4000-8000-000000000001',
   '39000000-0000-4000-8000-000000000001', '88', 'M', 'ternero', '2026-12-20', 'cargado', false),
  ('59000000-0000-4000-8000-000000000002', '29000000-0000-4000-8000-000000000001',
   '39000000-0000-4000-8000-000000000001', null, 'H', 'ternera', '2026-12-20', 'cargado', null);
update animales set numero = '1', fierro_puesto = true where id = '59000000-0000-4000-8000-000000000002';
select is(
  (select fierro_puesto from animales where id = '59000000-0000-4000-8000-000000000001'),
  false, 'el ternero entra con fierro puesto: no');

select lives_ok($$
  insert into eventos (id, finca_id, tipo, fecha, animal_id, datos, creado_por, creado_en) values
    ('69000000-0000-4000-8000-000000000001', '29000000-0000-4000-8000-000000000001', 'aborto',
     '2026-10-13', '59000000-0000-4000-8000-000000000002', '{"nota": "malparió"}',
     '19000000-0000-4000-8000-000000000001', now()),
    ('69000000-0000-4000-8000-000000000002', '29000000-0000-4000-8000-000000000001', 'nota',
     '2026-10-13', '59000000-0000-4000-8000-000000000002', '{"texto": "Arete naranja"}',
     '19000000-0000-4000-8000-000000000001', now())
$$, 'se anotan los tipos nuevos aborto y nota');

select throws_ok($$
  insert into eventos (id, finca_id, tipo, fecha, animal_id, creado_por, creado_en) values
    ('69000000-0000-4000-8000-000000000003', '29000000-0000-4000-8000-000000000001', 'lluvia',
     '2026-10-13', null, '19000000-0000-4000-8000-000000000001', now())
$$, '23514', null, 'un tipo que no existe no entra');

select lives_ok($$
  insert into fotos_animal (id, finca_id, animal_id, ruta, fecha) values
    ('79000000-0000-4000-8000-000000000001', '29000000-0000-4000-8000-000000000001',
     '59000000-0000-4000-8000-000000000001',
     '29000000-0000-4000-8000-000000000001/59000000-0000-4000-8000-000000000001/a.jpg', '2026-11-03')
$$, 'el dueño agrega una foto');
select isnt((select seq from fotos_animal where id = '79000000-0000-4000-8000-000000000001'),
  null, 'la foto recibe seq');
select throws_ok($$
  update fotos_animal set fecha = '2026-01-01' where id = '79000000-0000-4000-8000-000000000001'
$$, '42501', null, 'las fotos no se editan');

-- El peón agrega fotos; el veterinario no.
reset role;
select pg_temp.como('19000000-0000-4000-8000-000000000002');
set local role authenticated;
select lives_ok($$
  insert into fotos_animal (id, finca_id, animal_id, ruta, fecha) values
    ('79000000-0000-4000-8000-000000000002', '29000000-0000-4000-8000-000000000001',
     '59000000-0000-4000-8000-000000000001', 'x/y/b.jpg', '2026-11-04')
$$, 'el peón agrega una foto');

reset role;
select pg_temp.como('19000000-0000-4000-8000-000000000003');
set local role authenticated;
select throws_ok($$
  insert into fotos_animal (id, finca_id, animal_id, ruta, fecha) values
    ('79000000-0000-4000-8000-000000000003', '29000000-0000-4000-8000-000000000001',
     '59000000-0000-4000-8000-000000000001', 'x/y/c.jpg', '2026-11-04')
$$, '42501', null, 'el veterinario no agrega fotos');
select is((select count(*)::int from eventos where tipo = 'aborto'), 1,
  'el veterinario ve los abortos');
select is((select count(*)::int from eventos where tipo = 'nota'), 0,
  'el veterinario no ve las notas');

-- Un extraño no ve nada.
reset role;
select pg_temp.como('19000000-0000-4000-8000-000000000004');
set local role authenticated;
select is((select count(*)::int from fotos_animal), 0, 'un extraño no ve las fotos');

reset role;
select ok(
  not has_table_privilege('anon', 'public.fotos_animal', 'select')
  and not has_table_privilege('anon', 'public.fotos_animal', 'insert'),
  'anon no tiene nada en fotos_animal');

select * from finish();
rollback;
