-- Pruebas de la Parte 13: para qué es el lote, nombres de categorías,
-- invitaciones retiradas y que la finca no quede sin dueño. Corren con
-- `supabase test db` (solo local).
begin;
create extension if not exists pgtap with schema extensions;
set search_path = public, extensions;

select plan(10);

insert into auth.users (id, email, aud, role) values
  ('1d000000-0000-4000-8000-000000000001', 'dueno13@prueba.test', 'authenticated', 'authenticated'),
  ('1d000000-0000-4000-8000-000000000002', 'capataz13@prueba.test', 'authenticated', 'authenticated'),
  ('1d000000-0000-4000-8000-000000000003', 'retirado13@prueba.test', 'authenticated', 'authenticated');

create function pg_temp.como(usuario uuid) returns void language sql as $$
  select set_config(
    'request.jwt.claims',
    json_build_object('sub', usuario, 'role', 'authenticated',
      'email', (select email from auth.users where id = usuario))::text,
    true
  );
$$;

select pg_temp.como('1d000000-0000-4000-8000-000000000001');
set local role authenticated;
insert into fincas (id, nombre) values ('2d000000-0000-4000-8000-000000000001', 'Finca 13');
insert into usuarios_finca (finca_id, usuario_id, rol) values
  ('2d000000-0000-4000-8000-000000000001', '1d000000-0000-4000-8000-000000000002', 'capataz');

select lives_ok($$
  insert into lotes (id, finca_id, nombre, para_que) values
    ('3d000000-0000-4000-8000-000000000001', '2d000000-0000-4000-8000-000000000001', 'Recría', 'recria')
$$, 'un lote puede decir para qué es');

select throws_ok($$
  insert into lotes (id, finca_id, nombre, para_que) values
    ('3d000000-0000-4000-8000-000000000002', '2d000000-0000-4000-8000-000000000001', 'Otro', 'lecheria')
$$, '23514', null, 'para qué es: solo los valores de Muuva');

select is(
  (select nombres_categorias from fincas where id = '2d000000-0000-4000-8000-000000000001'),
  '{}'::jsonb, 'sin nombres propios, la finca usa los de Muuva');

update fincas set nombres_categorias = '{"vaquilla": "Vaquillona"}'
where id = '2d000000-0000-4000-8000-000000000001';
select is(
  (select nombres_categorias ->> 'vaquilla' from fincas where id = '2d000000-0000-4000-8000-000000000001'),
  'Vaquillona', 'el dueño cambia cómo se llama una categoría');

select throws_ok($$
  update fincas set nombres_categorias = '["Vaca"]'
  where id = '2d000000-0000-4000-8000-000000000001'
$$, '23514', null, 'los nombres van como objeto');

-- El capataz no cambia la finca (la fila no se toca).
reset role;
select pg_temp.como('1d000000-0000-4000-8000-000000000002');
set local role authenticated;
update fincas set edad_destete_meses = 3 where id = '2d000000-0000-4000-8000-000000000001';
reset role;
select pg_temp.como('1d000000-0000-4000-8000-000000000001');
set local role authenticated;
select is(
  (select edad_destete_meses from fincas where id = '2d000000-0000-4000-8000-000000000001'),
  8, 'el capataz no cambia la edad de destete');

-- La finca nunca queda sin dueño.
select throws_ok($$
  update usuarios_finca set activo = false
  where finca_id = '2d000000-0000-4000-8000-000000000001'
    and usuario_id = '1d000000-0000-4000-8000-000000000001'
$$, '23514', null, 'el único dueño no se puede quitar');

select lives_ok($$
  update usuarios_finca set activo = false
  where finca_id = '2d000000-0000-4000-8000-000000000001'
    and usuario_id = '1d000000-0000-4000-8000-000000000002'
$$, 'el dueño le quita el acceso al capataz');

-- Una invitación retirada ya no sirve.
insert into invitaciones (id, finca_id, correo, rol) values
  ('4d000000-0000-4000-8000-000000000001', '2d000000-0000-4000-8000-000000000001',
   'retirado13@prueba.test', 'peon');
update invitaciones set anulada_en = now() where id = '4d000000-0000-4000-8000-000000000001';

reset role;
select pg_temp.como('1d000000-0000-4000-8000-000000000003');
set local role authenticated;
select is(
  (select count(*)::int from aceptar_invitaciones()),
  0, 'una invitación retirada no se acepta');
select is(
  (select count(*)::int from fincas where id = '2d000000-0000-4000-8000-000000000001'),
  0, 'y esa persona no ve la finca');

select * from finish();
rollback;
