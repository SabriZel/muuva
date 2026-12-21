-- Muuva · permisos (ver la tabla de permisos de docs/contexto/03-datos.md y
-- los roles de 01-producto.md).
--
-- El proyecto tiene apagado "Grant API access to new tables automatically",
-- así que acá se da a mano lo justo:
-- * anon: nada (ni tablas ni funciones). Solo puede usar Auth para entrar.
-- * authenticated: select/insert en todo lo suyo, update en las "cosas",
--   nunca delete; update en eventos, eventos_plata y cambios tampoco.
-- * service_role: todo (para tareas de administración del servidor).
-- Después RLS decide qué filas.

-- Por si el entorno (por ejemplo, el Supabase local) da permisos por defecto.
alter default privileges for role postgres in schema public
  revoke all on tables from anon, authenticated;
alter default privileges for role postgres in schema public
  revoke all on sequences from anon, authenticated;
alter default privileges for role postgres in schema public
  revoke execute on functions from public, anon, authenticated;

revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;
revoke execute on all functions in schema public from public, anon, authenticated;

grant usage on schema public to authenticated;

grant select, insert, update on public.perfiles to authenticated;
grant select, insert, update on public.fincas to authenticated;
grant select, insert, update on public.usuarios_finca to authenticated;
grant select, insert, update on public.invitaciones to authenticated;
grant select, insert, update on public.marcas to authenticated;
grant select, insert, update on public.lotes to authenticated;
grant select, insert, update on public.animales to authenticated;
grant select, insert on public.eventos to authenticated;
grant select, insert on public.eventos_plata to authenticated;
grant select, insert on public.cambios to authenticated;

-- Las que usan las políticas y la app.
grant execute on function public.es_miembro(uuid) to authenticated;
grant execute on function public.rol_en(uuid) to authenticated;
grant execute on function public.tipo_de_evento(uuid) to authenticated;
grant execute on function public.tipos_veterinario_ver() to authenticated;
grant execute on function public.tipos_veterinario_anotar() to authenticated;
grant execute on function public.aceptar_invitaciones() to authenticated;

grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant execute on all functions in schema public to service_role;

-- ---------------------------------------------------------------------------
-- RLS en todas las tablas (el proyecto ya lo enciende solo; acá queda escrito).
alter table public.perfiles enable row level security;
alter table public.fincas enable row level security;
alter table public.usuarios_finca enable row level security;
alter table public.invitaciones enable row level security;
alter table public.marcas enable row level security;
alter table public.lotes enable row level security;
alter table public.animales enable row level security;
alter table public.eventos enable row level security;
alter table public.eventos_plata enable row level security;
alter table public.cambios enable row level security;

-- perfiles: el propio y los de la gente de mis fincas (para ver nombres).
create policy perfiles_ver on public.perfiles for select to authenticated
using (
  id = (select auth.uid())
  or exists (
    select 1
    from public.usuarios_finca otro
    where otro.usuario_id = perfiles.id and public.es_miembro(otro.finca_id)
  )
);
create policy perfiles_crear on public.perfiles for insert to authenticated
with check (id = (select auth.uid()));
create policy perfiles_editar on public.perfiles for update to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

-- fincas: la ven sus miembros (y quien la creó, para que funcione el
-- "insert ... returning" antes de que el trigger lo haga dueño).
create policy fincas_ver on public.fincas for select to authenticated
using (public.es_miembro(id) or creado_por = (select auth.uid()));
create policy fincas_crear on public.fincas for insert to authenticated
with check (creado_por = (select auth.uid()));
create policy fincas_editar on public.fincas for update to authenticated
using (public.rol_en(id) = 'dueno')
with check (public.rol_en(id) = 'dueno');

-- usuarios_finca: la ven los miembros; la maneja el dueño (nadie borra: se
-- desactiva con activo = false).
create policy usuarios_finca_ver on public.usuarios_finca for select to authenticated
using (public.es_miembro(finca_id));
create policy usuarios_finca_crear on public.usuarios_finca for insert to authenticated
with check (public.rol_en(finca_id) = 'dueno');
create policy usuarios_finca_editar on public.usuarios_finca for update to authenticated
using (public.rol_en(finca_id) = 'dueno')
with check (public.rol_en(finca_id) = 'dueno');

-- invitaciones: las maneja el dueño; el invitado ve las suyas.
create policy invitaciones_ver on public.invitaciones for select to authenticated
using (
  public.rol_en(finca_id) = 'dueno'
  or lower(correo) = lower((select auth.jwt() ->> 'email'))
);
create policy invitaciones_crear on public.invitaciones for insert to authenticated
with check (public.rol_en(finca_id) = 'dueno');
create policy invitaciones_editar on public.invitaciones for update to authenticated
using (public.rol_en(finca_id) = 'dueno')
with check (public.rol_en(finca_id) = 'dueno');

-- marcas y lotes: los ven los miembros; los crean y editan dueño y capataz.
create policy marcas_ver on public.marcas for select to authenticated
using (public.es_miembro(finca_id));
create policy marcas_crear on public.marcas for insert to authenticated
with check (public.rol_en(finca_id) in ('dueno', 'capataz'));
create policy marcas_editar on public.marcas for update to authenticated
using (public.rol_en(finca_id) in ('dueno', 'capataz'))
with check (public.rol_en(finca_id) in ('dueno', 'capataz'));

create policy lotes_ver on public.lotes for select to authenticated
using (public.es_miembro(finca_id));
create policy lotes_crear on public.lotes for insert to authenticated
with check (public.rol_en(finca_id) in ('dueno', 'capataz'));
create policy lotes_editar on public.lotes for update to authenticated
using (public.rol_en(finca_id) in ('dueno', 'capataz'))
with check (public.rol_en(finca_id) in ('dueno', 'capataz'));

-- animales: los ven los miembros; los crean dueño, capataz y peón; los
-- editan dueño y capataz.
create policy animales_ver on public.animales for select to authenticated
using (public.es_miembro(finca_id));
create policy animales_crear on public.animales for insert to authenticated
with check (public.rol_en(finca_id) in ('dueno', 'capataz', 'peon'));
create policy animales_editar on public.animales for update to authenticated
using (public.rol_en(finca_id) in ('dueno', 'capataz'))
with check (public.rol_en(finca_id) in ('dueno', 'capataz'));

-- eventos: los ven los miembros; el veterinario solo sanidad y reproducción
-- (y las anulaciones de esos). Se crean según el rol:
-- * dueño y capataz: todos;
-- * peón: todos menos compra, venta y movimiento (no mueve lotes);
-- * veterinario: vacuna, tratamiento, servicio y preñez (y sus anulaciones).
-- Nadie edita ni borra (no hay grant ni política, y además un trigger).
create policy eventos_ver on public.eventos for select to authenticated
using (
  case public.rol_en(finca_id)
    when 'veterinario' then
      tipo = any (public.tipos_veterinario_ver())
      or (tipo = 'anulacion' and public.tipo_de_evento(anula_id) = any (public.tipos_veterinario_ver()))
    else public.es_miembro(finca_id)
  end
);
create policy eventos_crear on public.eventos for insert to authenticated
with check (
  creado_por = (select auth.uid())
  and case public.rol_en(finca_id)
    when 'dueno' then true
    when 'capataz' then true
    when 'peon' then
      tipo not in ('compra', 'venta', 'movimiento')
      and (tipo <> 'anulacion' or public.tipo_de_evento(anula_id) not in ('compra', 'venta', 'movimiento'))
    when 'veterinario' then
      tipo = any (public.tipos_veterinario_anotar())
      or (tipo = 'anulacion' and public.tipo_de_evento(anula_id) = any (public.tipos_veterinario_anotar()))
    else false
  end
);

-- eventos_plata: solo el dueño la ve y la crea, y solo para compra o venta.
create policy eventos_plata_ver on public.eventos_plata for select to authenticated
using (public.rol_en(finca_id) = 'dueno');
create policy eventos_plata_crear on public.eventos_plata for insert to authenticated
with check (
  public.rol_en(finca_id) = 'dueno'
  and creado_por = (select auth.uid())
  and public.tipo_de_evento(evento_id) in ('compra', 'venta')
);

-- cambios: los ven y los crean los miembros.
create policy cambios_ver on public.cambios for select to authenticated
using (public.es_miembro(finca_id));
create policy cambios_crear on public.cambios for insert to authenticated
with check (public.es_miembro(finca_id) and creado_por = (select auth.uid()));
