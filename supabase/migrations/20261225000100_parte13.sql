-- Muuva · Parte 13: Ajustes y equipo.
-- * lotes.para_que: para qué es el lote (opcional).
-- * fincas.nombres_categorias: cómo llama la finca a cada categoría
--   ({"vaquilla": "Vaquillona"}). Solo cambia lo que se ve; los códigos y
--   las reglas son los de Muuva.
-- * invitaciones.anulada_en: el dueño puede retirar una invitación que
--   todavía nadie aceptó.
-- * Una finca nunca queda sin dueño activo.

alter table public.lotes add column para_que text
  check (para_que in ('cria', 'recria', 'engorde', 'toros', 'vacas_secas'));

alter table public.fincas add column nombres_categorias jsonb not null default '{}'::jsonb
  check (jsonb_typeof(nombres_categorias) = 'object');

alter table public.invitaciones add column anulada_en timestamptz;

-- Acepta solo las invitaciones pendientes que no se retiraron.
create or replace function public.aceptar_invitaciones()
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
    where lower(i.correo) = mi_correo
      and i.aceptada_en is null
      and i.anulada_en is null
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

-- No deja la finca sin ningún dueño activo (al quitar acceso o cambiar rol).
create function public.no_dejar_sin_dueno()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if old.rol = 'dueno' and old.activo
     and (new.rol <> 'dueno' or not new.activo)
     and not exists (
       select 1 from public.usuarios_finca u
       where u.finca_id = old.finca_id
         and u.usuario_id <> old.usuario_id
         and u.rol = 'dueno'
         and u.activo
     ) then
    raise exception 'La finca tiene que tener al menos un dueño'
      using errcode = '23514';
  end if;
  return new;
end;
$$;

revoke all on function public.no_dejar_sin_dueno() from public, anon, authenticated;

create trigger b_no_dejar_sin_dueno before update on public.usuarios_finca
for each row execute function public.no_dejar_sin_dueno();
