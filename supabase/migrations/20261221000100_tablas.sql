-- Muuva · tablas de la fase 1 (ver docs/contexto/03-datos.md).
--
-- Reglas:
-- * Los id (uuid v4) se crean en el teléfono; por eso no hay default.
-- * Todo lo de una finca tiene finca_id. Las llaves foráneas compuestas
--   (id, finca_id) impiden mezclar filas de dos fincas.
-- * seq lo pone el servidor (trigger en 20261221000200_funciones.sql) con una
--   sola secuencia para todas las tablas. El celular baja "seq > último visto".
-- * actualizado_en (en las "cosas" editables) decide qué cambio gana.

create sequence public.muuva_seq;

-- Perfil de cada persona (1 a 1 con auth.users; lo crea un trigger).
create table public.perfiles (
  id uuid primary key references auth.users on delete cascade,
  nombre text,
  correo text
);

create table public.fincas (
  id uuid primary key,
  nombre text not null check (length(btrim(nombre)) > 0),
  ubicacion text,
  tamano_aprox text check (tamano_aprox in ('hasta_100', '100_200', 'mas_200')),
  edad_destete_meses int not null default 8 check (edad_destete_meses between 1 and 24),
  edad_adulto_meses int not null default 24 check (edad_adulto_meses between 6 and 60),
  creado_en timestamptz not null default now(),
  creado_por uuid not null default auth.uid(),
  actualizado_en timestamptz not null default now(),
  seq bigint not null
);

create table public.usuarios_finca (
  finca_id uuid not null references public.fincas,
  usuario_id uuid not null references auth.users,
  rol text not null check (rol in ('dueno', 'capataz', 'peon', 'veterinario')),
  puede_sanidad boolean not null default false,
  activo boolean not null default true,
  creado_en timestamptz not null default now(),
  seq bigint not null,
  primary key (finca_id, usuario_id)
);

create table public.invitaciones (
  id uuid primary key,
  finca_id uuid not null references public.fincas,
  correo text not null check (position('@' in correo) > 1),
  rol text not null check (rol in ('dueno', 'capataz', 'peon', 'veterinario')),
  creado_por uuid not null default auth.uid(),
  creado_en timestamptz not null default now(),
  aceptada_en timestamptz,
  seq bigint not null
);

create table public.marcas (
  id uuid primary key,
  finca_id uuid not null references public.fincas,
  sigla text not null check (length(btrim(sigla)) > 0),
  dueno_nombre text not null,
  dueno_usuario_id uuid references auth.users,
  foto_path text,
  creado_en timestamptz not null default now(),
  creado_por uuid not null default auth.uid(),
  actualizado_en timestamptz not null default now(),
  seq bigint not null,
  unique (finca_id, sigla),
  unique (id, finca_id)
);

create table public.lotes (
  id uuid primary key,
  finca_id uuid not null references public.fincas,
  nombre text not null check (length(btrim(nombre)) > 0),
  activo boolean not null default true,
  creado_en timestamptz not null default now(),
  creado_por uuid not null default auth.uid(),
  actualizado_en timestamptz not null default now(),
  seq bigint not null,
  unique (id, finca_id)
);

create table public.animales (
  id uuid primary key,
  finca_id uuid not null references public.fincas,
  marca_id uuid not null,
  numero text,
  arete text,
  nombre text,
  sexo text not null check (sexo in ('H', 'M')),
  raza text,
  fecha_nacimiento date,
  nacimiento_aproximado boolean not null default false,
  categoria_al_registrar text not null check (
    categoria_al_registrar in ('vaca', 'vaquilla', 'ternero', 'ternera', 'torete', 'toro', 'novillo')
  ),
  fecha_registro date not null,
  madre_id uuid,
  padre_id uuid,
  padre_texto text,
  lote_inicial_id uuid,
  tiene_sena boolean,
  foto_path text,
  origen text not null check (origen in ('nacido', 'comprado', 'cargado')),
  creado_en timestamptz not null default now(),
  creado_por uuid not null default auth.uid(),
  actualizado_en timestamptz not null default now(),
  seq bigint not null,
  -- El número solo puede faltar en terneros y terneras todavía sin marcar.
  check (numero is not null or categoria_al_registrar in ('ternero', 'ternera')),
  unique (finca_id, marca_id, numero),
  unique (id, finca_id),
  foreign key (marca_id, finca_id) references public.marcas (id, finca_id),
  foreign key (madre_id, finca_id) references public.animales (id, finca_id),
  foreign key (padre_id, finca_id) references public.animales (id, finca_id),
  foreign key (lote_inicial_id, finca_id) references public.lotes (id, finca_id)
);

create table public.eventos (
  id uuid primary key,
  finca_id uuid not null references public.fincas,
  tipo text not null check (
    tipo in (
      'parto', 'destete', 'servicio', 'prenez', 'vacuna', 'tratamiento', 'pesaje',
      'movimiento', 'castracion', 'reproductor', 'compra', 'venta', 'baja',
      'aparecio', 'anulacion'
    )
  ),
  fecha date not null,
  animal_id uuid,
  lote_id uuid,
  grupo_id uuid,
  datos jsonb not null default '{}' check (jsonb_typeof(datos) = 'object'),
  anula_id uuid,
  creado_por uuid not null default auth.uid(),
  dispositivo_id text,
  creado_en timestamptz not null,
  seq bigint not null,
  -- anula_id va solo (y siempre) en las anulaciones.
  check ((tipo = 'anulacion') = (anula_id is not null)),
  unique (id, finca_id),
  foreign key (animal_id, finca_id) references public.animales (id, finca_id),
  foreign key (lote_id, finca_id) references public.lotes (id, finca_id),
  foreign key (anula_id, finca_id) references public.eventos (id, finca_id)
);

-- Montos aparte para que RLS los esconda a quien no debe verlos.
create table public.eventos_plata (
  evento_id uuid primary key,
  finca_id uuid not null references public.fincas,
  monto_centavos bigint not null check (monto_centavos >= 0),
  moneda text not null default 'BOB',
  detalle text,
  creado_por uuid not null default auth.uid(),
  creado_en timestamptz not null default now(),
  seq bigint not null,
  foreign key (evento_id, finca_id) references public.eventos (id, finca_id)
);

-- Historial de ediciones de "cosas".
create table public.cambios (
  id uuid primary key,
  finca_id uuid not null references public.fincas,
  tabla text not null check (tabla in ('fincas', 'marcas', 'lotes', 'animales')),
  fila_id uuid not null,
  campo text not null,
  antes jsonb,
  despues jsonb,
  creado_por uuid not null default auth.uid(),
  creado_en timestamptz not null,
  seq bigint not null
);

-- Para bajar "lo nuevo de mi finca" ordenado por seq.
create index fincas_seq on public.fincas (seq);
create index usuarios_finca_seq on public.usuarios_finca (finca_id, seq);
create index usuarios_finca_usuario on public.usuarios_finca (usuario_id) where activo;
create index invitaciones_seq on public.invitaciones (finca_id, seq);
create index invitaciones_correo on public.invitaciones (lower(correo)) where aceptada_en is null;
create index marcas_seq on public.marcas (finca_id, seq);
create index lotes_seq on public.lotes (finca_id, seq);
create index animales_seq on public.animales (finca_id, seq);
create index animales_madre on public.animales (madre_id);
create index eventos_seq on public.eventos (finca_id, seq);
create index eventos_animal on public.eventos (animal_id, fecha);
create index eventos_anula on public.eventos (anula_id) where anula_id is not null;
create index eventos_plata_seq on public.eventos_plata (finca_id, seq);
create index cambios_seq on public.cambios (finca_id, seq);
