-- Muuva · Parte 12: el lugar de las fotos en Storage.
--
-- Bucket privado `fotos`. Cada foto va en `<finca_id>/<animal_id>/<id>.jpg`:
-- la primera carpeta dice de qué finca es y con eso se decide quién la ve.
-- Las fotos solo se agregan (como fotos_animal): nadie las cambia ni las borra
-- desde la app.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', false, 5242880, array['image/jpeg'])
on conflict (id) do nothing;

-- La finca de una ruta de foto, o null si la ruta no empieza con un uuid.
create function public.finca_de_foto(ruta text)
returns uuid
language sql
immutable
set search_path = ''
as $$
  select case
    when split_part(ruta, '/', 1) ~ '^[0-9a-fA-F-]{36}$'
      then split_part(ruta, '/', 1)::uuid
  end
$$;

revoke all on function public.finca_de_foto(text) from public, anon;
grant execute on function public.finca_de_foto(text) to authenticated;

-- Solo authenticated; nada para anon. Ver: los miembros de la finca.
create policy fotos_ver on storage.objects for select to authenticated
using (
  bucket_id = 'fotos'
  and public.es_miembro(public.finca_de_foto(name))
);

-- Subir: quienes pueden agregar animales (dueño, capataz, peón).
create policy fotos_subir on storage.objects for insert to authenticated
with check (
  bucket_id = 'fotos'
  and public.rol_en(public.finca_de_foto(name)) in ('dueno', 'capataz', 'peon')
);
