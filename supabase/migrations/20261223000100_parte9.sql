-- Parte 9 · Cargar desde Excel y desde la exportación de otra app.
-- * animales.fierro_puesto: si ya tiene puesto el fierro de su dueño.
-- * marcas.con_fierro: dueños sin fierro propio (la sigla solo se muestra).
-- * eventos: tipos nuevos `aborto` ("Malparió") y `nota`.
-- * fotos_animal: varias fotos por animal; solo se agregan.

alter table public.animales add column fierro_puesto boolean;

alter table public.marcas add column con_fierro boolean not null default true;

alter table public.eventos drop constraint eventos_tipo_check;
alter table public.eventos add constraint eventos_tipo_check check (
  tipo in (
    'parto', 'destete', 'servicio', 'prenez', 'vacuna', 'tratamiento', 'pesaje',
    'movimiento', 'castracion', 'reproductor', 'compra', 'venta', 'baja',
    'aparecio', 'aborto', 'nota', 'anulacion'
  )
);

-- El veterinario también ve y anota abortos (es reproducción). Las notas no.
create or replace function public.tipos_veterinario_ver()
returns text[]
language sql
immutable
set search_path = ''
as $$ select array['vacuna', 'tratamiento', 'servicio', 'prenez', 'parto', 'aborto'] $$;

create or replace function public.tipos_veterinario_anotar()
returns text[]
language sql
immutable
set search_path = ''
as $$ select array['vacuna', 'tratamiento', 'servicio', 'prenez', 'aborto'] $$;

create table public.fotos_animal (
  id uuid primary key,
  finca_id uuid not null references public.fincas,
  animal_id uuid not null,
  -- Ruta en el bucket `fotos`: finca_id/animal_id/uuid.jpg
  ruta text not null check (length(btrim(ruta)) > 0),
  fecha date not null,
  creado_por uuid not null default auth.uid(),
  creado_en timestamptz not null default now(),
  seq bigint not null,
  unique (id, finca_id),
  foreign key (animal_id, finca_id) references public.animales (id, finca_id)
);
create index fotos_animal_animal on public.fotos_animal (animal_id);
create index fotos_animal_finca_seq on public.fotos_animal (finca_id, seq);

create trigger a_creado_por before insert on public.fotos_animal
  for each row execute function public.revisar_creado_por();
create trigger c_solo_agregar before update or delete on public.fotos_animal
  for each row execute function public.solo_agregar();
create trigger z_seq before insert on public.fotos_animal
  for each row execute function public.poner_seq();

alter table public.fotos_animal enable row level security;

-- Solo authenticated: ver y agregar. Nada para anon; nadie edita ni borra.
revoke all on public.fotos_animal from anon, authenticated;
grant select, insert on public.fotos_animal to authenticated;

-- Las ven los miembros; las agregan quienes pueden agregar animales.
create policy fotos_animal_ver on public.fotos_animal for select to authenticated
using (public.es_miembro(finca_id));
create policy fotos_animal_crear on public.fotos_animal for insert to authenticated
with check (
  creado_por = (select auth.uid())
  and public.rol_en(finca_id) in ('dueno', 'capataz', 'peon')
);
