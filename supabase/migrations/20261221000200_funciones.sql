-- Muuva · funciones de ayuda y triggers.
-- Todas las funciones security definer fijan search_path = '' y nombran cada
-- objeto con su esquema, para que nadie pueda colarles otra tabla.

-- ¿El usuario de la sesión es miembro activo de la finca f?
create function public.es_miembro(f uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.usuarios_finca u
    where u.finca_id = f
      and u.usuario_id = (select auth.uid())
      and u.activo
  );
$$;

-- Rol del usuario de la sesión en la finca f, o null si no es miembro activo.
create function public.rol_en(f uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select u.rol
  from public.usuarios_finca u
  where u.finca_id = f
    and u.usuario_id = (select auth.uid())
    and u.activo;
$$;

-- Tipo del evento e (para saber qué anula una anulación sin chocar con RLS).
create function public.tipo_de_evento(e uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select ev.tipo from public.eventos ev where ev.id = e;
$$;

-- Tipos que el veterinario puede ver (sanidad y reproducción) y anotar.
create function public.tipos_veterinario_ver()
returns text[]
language sql
immutable
set search_path = ''
as $$ select array['vacuna', 'tratamiento', 'servicio', 'prenez', 'parto'] $$;

create function public.tipos_veterinario_anotar()
returns text[]
language sql
immutable
set search_path = ''
as $$ select array['vacuna', 'tratamiento', 'servicio', 'prenez'] $$;

-- ---------------------------------------------------------------------------
-- seq: lo pone siempre el servidor, al crear y al editar. Así el celular baja
-- también las filas editadas.
-- Nota para la parte 12: una transacción lenta puede confirmar un seq menor
-- después de que otro celular ya bajó uno mayor. El sincronizador debe volver
-- a pedir con un pequeño margen hacia atrás (los upsert lo hacen inocuo).
create function public.poner_seq()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.seq := nextval('public.muuva_seq');
  return new;
end;
$$;

-- creado_por tiene que ser quien está conectado, y no cambia al editar.
-- (Sin sesión, como en los datos de prueba o el service_role, no se revisa.)
create function public.revisar_creado_por()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' then
    new.creado_por := old.creado_por;
    new.creado_en := old.creado_en;
  elsif (select auth.uid()) is not null
    and new.creado_por is distinct from (select auth.uid()) then
    raise exception 'creado_por tiene que ser el usuario conectado'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

-- "Cosas" editables: gana el cambio con actualizado_en más nuevo. Si llega
-- uno más viejo (un celular que estuvo sin señal), se ignora.
create function public.ganar_ultimo_cambio()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.actualizado_en < old.actualizado_en then
    return null;
  end if;
  return new;
end;
$$;

-- Los eventos, sus montos y el historial solo se agregan: ni editar ni
-- borrar, tampoco con service_role.
create function public.solo_agregar()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'En % no se edita ni se borra: anota una corrección', tg_table_name
    using errcode = '42501';
end;
$$;

-- Quien crea la finca queda como dueño.
create function public.dueno_al_crear_finca()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.usuarios_finca (finca_id, usuario_id, rol, puede_sanidad)
  values (new.id, new.creado_por, 'dueno', true)
  on conflict (finca_id, usuario_id) do nothing;
  return new;
end;
$$;

-- Cada usuario nuevo de auth tiene su perfil.
create function public.perfil_al_crear_usuario()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.perfiles (id, nombre, correo)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'),
    new.email
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- Acepta las invitaciones pendientes del correo de la sesión y devuelve las
-- fincas a las que entró. Lo llama la app al entrar (parte 6).
create function public.aceptar_invitaciones()
returns setof uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  yo uuid := (select auth.uid());
  mi_correo text := lower((select auth.jwt() ->> 'email'));
  inv record;
begin
  if yo is null or mi_correo is null then
    return;
  end if;
  for inv in
    select i.id, i.finca_id, i.rol
    from public.invitaciones i
    where lower(i.correo) = mi_correo and i.aceptada_en is null
    order by i.creado_en
  loop
    insert into public.usuarios_finca (finca_id, usuario_id, rol)
    values (inv.finca_id, yo, inv.rol)
    on conflict (finca_id, usuario_id) do update
      set rol = excluded.rol, activo = true;
    update public.invitaciones set aceptada_en = now() where id = inv.id;
    return next inv.finca_id;
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- Triggers. Se disparan en orden alfabético de nombre.

create trigger a_creado_por before insert or update on public.fincas
  for each row execute function public.revisar_creado_por();
create trigger a_creado_por before insert or update on public.invitaciones
  for each row execute function public.revisar_creado_por();
create trigger a_creado_por before insert or update on public.marcas
  for each row execute function public.revisar_creado_por();
create trigger a_creado_por before insert or update on public.lotes
  for each row execute function public.revisar_creado_por();
create trigger a_creado_por before insert or update on public.animales
  for each row execute function public.revisar_creado_por();
create trigger a_creado_por before insert on public.eventos
  for each row execute function public.revisar_creado_por();
create trigger a_creado_por before insert on public.eventos_plata
  for each row execute function public.revisar_creado_por();
create trigger a_creado_por before insert on public.cambios
  for each row execute function public.revisar_creado_por();

create trigger b_ultimo_cambio before update on public.fincas
  for each row execute function public.ganar_ultimo_cambio();
create trigger b_ultimo_cambio before update on public.marcas
  for each row execute function public.ganar_ultimo_cambio();
create trigger b_ultimo_cambio before update on public.lotes
  for each row execute function public.ganar_ultimo_cambio();
create trigger b_ultimo_cambio before update on public.animales
  for each row execute function public.ganar_ultimo_cambio();

create trigger c_solo_agregar before update or delete on public.eventos
  for each row execute function public.solo_agregar();
create trigger c_solo_agregar before update or delete on public.eventos_plata
  for each row execute function public.solo_agregar();
create trigger c_solo_agregar before update or delete on public.cambios
  for each row execute function public.solo_agregar();

create trigger z_seq before insert or update on public.fincas
  for each row execute function public.poner_seq();
create trigger z_seq before insert or update on public.usuarios_finca
  for each row execute function public.poner_seq();
create trigger z_seq before insert or update on public.invitaciones
  for each row execute function public.poner_seq();
create trigger z_seq before insert or update on public.marcas
  for each row execute function public.poner_seq();
create trigger z_seq before insert or update on public.lotes
  for each row execute function public.poner_seq();
create trigger z_seq before insert or update on public.animales
  for each row execute function public.poner_seq();
create trigger z_seq before insert on public.eventos
  for each row execute function public.poner_seq();
create trigger z_seq before insert on public.eventos_plata
  for each row execute function public.poner_seq();
create trigger z_seq before insert on public.cambios
  for each row execute function public.poner_seq();

create trigger dueno_al_crear after insert on public.fincas
  for each row execute function public.dueno_al_crear_finca();

create trigger perfil_al_crear after insert on auth.users
  for each row execute function public.perfil_al_crear_usuario();
