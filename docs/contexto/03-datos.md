# 03 · Datos

Pocas tablas de "cosas" (fincas, marcas, lotes, animales) y **una tabla grande de eventos**. Las mismas tablas existen en Supabase (Postgres) y en el celular (Drift), con los mismos nombres de columna.

## Reglas generales

- Todas las tablas tienen `id uuid` creado **en el teléfono** (UUID v4), así se puede crear sin señal.
- Todo lo que pertenece a una finca tiene `finca_id`.
- Columnas de control en todas las tablas sincronizadas:
  - `creado_en timestamptz` — cuándo se creó en el teléfono. No cambia al editar.
  - `creado_por uuid` — usuario autor. El servidor rechaza un `creado_por` distinto del usuario conectado, y no cambia al editar. (`usuarios_finca` no lo tiene.)
  - `seq bigint` — **solo lo pone el servidor**, con una sola secuencia global (`muuva_seq`) para todas las tablas, al crear **y al editar** una fila. El celular baja "todo lo que tenga `seq` mayor al último que vi". Evita problemas con relojes de celulares mal puestos.
  - `actualizado_en timestamptz` — solo en las cosas editables (`fincas`, `marcas`, `lotes`, `animales`): cuándo se hizo el último cambio en el teléfono. Decide qué cambio gana.
- **Eventos:** solo se insertan. Nunca `update` ni `delete` (no hay permiso, no hay política y además un trigger lo impide, incluso para el administrador). Lo mismo para `eventos_plata` y `cambios`.
- **Cosas** (animales, lotes, marcas, fincas): se pueden editar; gana el cambio con `actualizado_en` más nuevo (el servidor ignora uno más viejo) y cada cambio deja una fila en `cambios`.
- Las llaves foráneas son compuestas con `finca_id` (por ejemplo `(animal_id, finca_id)`): un evento no puede apuntar a un animal de otra finca.

## Tablas (fase 1)

```sql
-- Perfil de cada persona (1 a 1 con auth.users)
perfiles (
  id uuid primary key references auth.users,
  nombre text,
  correo text
)

fincas (
  id uuid primary key,
  nombre text not null,
  ubicacion text,
  tamano_aprox text,                 -- 'hasta_100' | '100_200' | 'mas_200'
  edad_destete_meses int not null default 8,
  edad_adulto_meses int not null default 24,   -- vaquilla→revisar, torete→decidir toro o novillo
  nombres_categorias jsonb not null default '{}', -- cómo les dicen en la finca: {"vaquilla": "Vaquillona"}. Solo cambia lo que se ve; códigos y reglas siguen iguales
  creado_en timestamptz, creado_por uuid, actualizado_en timestamptz, seq bigint
)

usuarios_finca (
  finca_id uuid references fincas,
  usuario_id uuid references auth.users,
  rol text not null,                 -- 'dueno' | 'capataz' | 'peon' | 'veterinario'
  puede_sanidad boolean default false, -- fase 2: el dueño lo activa para el capataz (módulo Sanidad). En la fase 1 no se usa.
  activo boolean default true,
  creado_en timestamptz, seq bigint,
  primary key (finca_id, usuario_id)
)

invitaciones (
  id uuid primary key,
  finca_id uuid references fincas,
  correo text not null,
  rol text not null,
  creado_por uuid,
  creado_en timestamptz,
  aceptada_en timestamptz,
  anulada_en timestamptz,            -- el dueño la retiró: ya no se acepta
  seq bigint
)

marcas (
  id uuid primary key,
  finca_id uuid references fincas,
  sigla text not null,               -- 'EZ'
  dueno_nombre text not null,        -- 'Ernesto'
  dueno_usuario_id uuid null,        -- si el dueño usa la app
  foto_path text null,               -- foto del registro de marca
  con_fierro boolean default true,   -- false: dueño sin fierro propio (la sigla solo se muestra)
  creado_en timestamptz, creado_por uuid, actualizado_en timestamptz, seq bigint,
  unique (finca_id, sigla)
)

lotes (
  id uuid primary key,
  finca_id uuid references fincas,
  nombre text not null,              -- 'Lote 2', 'Vacas de cría'
  para_que text null,                -- 'cria' | 'recria' | 'engorde' | 'toros' | 'vacas_secas'
  activo boolean default true,       -- false: archivado (solo si está vacío)
  creado_en timestamptz, creado_por uuid, actualizado_en timestamptz, seq bigint
)

animales (
  id uuid primary key,
  finca_id uuid references fincas,
  marca_id uuid references marcas,   -- define el dueño
  numero text null,                  -- '157'. Puede ser null SOLO en terneros/as todavía sin marcar
  arete text null,                   -- '0457'
  nombre text null,                  -- 'Pinta'
  sexo text not null,                -- 'H' | 'M'
  raza text null,
  fecha_nacimiento date null,
  nacimiento_aproximado boolean default false,  -- true si se cargó "unos 3 años"
  categoria_al_registrar text not null,         -- lo que se dijo al cargarlo: 'vaca','vaquilla','ternero','ternera','torete','toro','novillo'
  fecha_registro date not null,
  madre_id uuid null references animales,
  padre_id uuid null references animales,
  padre_texto text null,             -- 'Toro Bravo' o 'pajuela Angus' si no está en la finca
  lote_inicial_id uuid null references lotes,
  tiene_sena boolean null,
  fierro_puesto boolean null,        -- ya lleva el fierro de su dueño (null = no se sabe; terneros: false)
  foto_path text null,               -- la foto más nueva de fotos_animal
  origen text not null,              -- 'nacido' | 'comprado' | 'cargado'
  creado_en timestamptz, creado_por uuid, actualizado_en timestamptz, seq bigint,
  unique (finca_id, marca_id, numero)
)

eventos (
  id uuid primary key,
  finca_id uuid references fincas,
  tipo text not null,                -- ver lista abajo
  fecha date not null,               -- el día en que pasó (en el campo)
  animal_id uuid null references animales,
  lote_id uuid null references lotes,
  grupo_id uuid null,                -- une los eventos anotados juntos (vacuna a un lote)
  datos jsonb not null default '{}',
  anula_id uuid null references eventos,   -- solo en tipo 'anulacion'
  creado_por uuid not null,
  dispositivo_id text,
  creado_en timestamptz not null,
  seq bigint                         -- lo pone el servidor
)

-- Montos de plata separados para que RLS los esconda a quien no debe verlos
eventos_plata (
  evento_id uuid primary key references eventos,
  finca_id uuid references fincas,
  monto_centavos bigint not null,    -- Bs 1.250,00 → 125000
  moneda text default 'BOB',
  detalle text null,
  creado_por uuid, creado_en timestamptz, seq bigint
)

-- Todas las fotos de un animal (solo agregar); la más nueva queda en animales.foto_path
fotos_animal (
  id uuid primary key,
  finca_id uuid references fincas,
  animal_id uuid,                    -- (animal_id, finca_id) references animales
  ruta text not null,                -- finca_id/animal_id/uuid.jpg en el bucket fotos
  fecha date not null,               -- el día en que se sacó
  creado_por uuid, creado_en timestamptz, seq bigint
)

-- Historial de ediciones de "cosas"
cambios (
  id uuid primary key,
  finca_id uuid, tabla text, fila_id uuid,
  campo text, antes jsonb, despues jsonb,
  creado_por uuid, creado_en timestamptz, seq bigint
)
```

Fotos: Supabase Storage, bucket privado `fotos`, ruta `finca_id/animal_id/uuid.jpg`. Se comprimen en el celular a 1.200 px de lado mayor y unos 150 KB, más una miniatura de 300 px. Subir fotos solo con wifi es una opción de Ajustes.

## Tipos de evento

Uno por animal. Cuando se anota a un lote entero, se crea un evento por animal con el mismo `grupo_id`.

| tipo | animal_id es | `datos` | Efecto calculado |
|---|---|---|---|
| `parto` | la madre | `{ "cria_id": uuid, "sexo": "M"/"H", "peso_nacer": 32, "nacio_vivo": true }` | Se crea la cría en `animales` (origen `nacido`, `fecha_nacimiento = fecha`, `madre_id`, misma `marca_id` que la madre). La madre deja de estar preñada. |
| `destete` | el ternero | `{ "peso": 182 }` | Ternero → torete / ternera → vaquilla. Suma a kilos destetados. |
| `servicio` | la vaca | `{ "forma": "monta"/"iatf", "toro_id": uuid?, "pajuela": "texto"? }` | Fecha base para el parto si después se confirma preñez (fase 2, pero el tipo existe). |
| `prenez` | la vaca | `{ "resultado": "prenada"/"vacia", "meses": 4?, "reviso": "Dr. Rojas"? }` | Estado reproductivo y fecha probable de parto. |
| `vacuna` | el animal | `{ "producto": "Aftosa", "dosis": "2 ml"?, "proxima": "2027-05-10"?, "dias_retiro": 35? }` | Historial sanitario; `proxima` alimenta los avisos. |
| `tratamiento` | el animal | `{ "problema": "Bichera", "producto": "Ivermectina", "dosis": "5 ml"?, "dias_retiro": 35? }` | Historial sanitario. |
| `pesaje` | el animal | `{ "kg": 420 }` | Último peso, ganancia diaria. |
| `movimiento` | el animal | `{ "lote_nuevo_id": uuid }` | Lote actual = el del último movimiento, o `lote_inicial_id`. |
| `castracion` | el torete | `{}` | Pasa a novillo. |
| `reproductor` | el torete | `{}` | Pasa a toro. |
| `compra` | el animal comprado | `{ "vendedor": "texto"?, "kg": 250? }` + fila en `eventos_plata` | El animal entra al stock (además se crea en `animales` con origen `comprado`). |
| `venta` | el animal | `{ "comprador": "texto"?, "kg": 192? }` + fila en `eventos_plata` | Sale del stock. |
| `baja` | el animal | `{ "causa": "enfermedad"/"parto"/"no_aparece"/"accidente"/"robo"/"otra", "nota": "texto"?, "foto_path": "..."?, "lat": -17.8?, "lng": -63.1? }` | Sale del stock. `no_aparece` se puede revertir con un evento `aparecio`. |
| `aparecio` | el animal | `{}` | Vuelve al stock después de un `no_aparece`. |
| `aborto` | la vaca | `{ "nota": "texto"? }` | "Malparió": la preñez se perdió; queda Vacía hasta el próximo servicio o tacto. El veterinario lo ve. |
| `nota` | el animal | `{ "texto": "..." }` | Solo se muestra en la historia ("Nota"). Guarda lo que otra app tenía y Muuva no (observaciones, color del arete, destino, número anterior). El veterinario no la ve. |
| `anulacion` | igual que el anulado | `{ "motivo": "texto"? }` y `anula_id` | El evento anulado deja de contar (se muestra tachado en la historia). |

Fases siguientes agregan: `racion`, `mezcla`, `conteo`, `lluvia`, `aguada`, `jornal`, `gasto`, `aporte`, `traslado` (entre fincas), `iatf`.

**Corregir un dato:** se anula el evento equivocado y se anota uno nuevo. Nunca se edita.

## Permisos por fila (RLS)

Funciones de ayuda en Postgres (`security definer`, `stable`):

```sql
es_miembro(f uuid) returns boolean   -- existe fila activa en usuarios_finca para auth.uid()
rol_en(f uuid) returns text          -- 'dueno' | 'capataz' | 'peon' | 'veterinario' | null
tipo_de_evento(e uuid) returns text  -- para saber qué anula una anulación
aceptar_invitaciones() returns setof uuid  -- la llama la app al entrar: acepta las invitaciones del correo de la sesión
```

| Tabla | Ver (select) | Crear (insert) | Editar (update) | Borrar |
|---|---|---|---|---|
| `perfiles` | el propio y los de la gente de mis fincas | el propio (lo crea un trigger) | el propio | nadie |
| `fincas` | miembros (y quien la creó) | cualquier usuario con sesión (queda como dueño por trigger) | dueño | nadie |
| `usuarios_finca` | miembros | dueño | dueño | nadie (se desactiva) |
| `invitaciones` | dueño; el invitado ve las de su correo | dueño | dueño | nadie |
| `marcas`, `lotes` | miembros | dueño, capataz | dueño, capataz | nadie |
| `animales` | miembros | dueño, capataz, peón | dueño, capataz | nadie |
| `eventos` | miembros; el veterinario solo `vacuna`, `tratamiento`, `servicio`, `prenez` y `parto` (y sus anulaciones) | dueño y capataz: todos. Peón: todos menos `compra`, `venta` y `movimiento` (no mueve lotes). Veterinario: `vacuna`, `tratamiento`, `servicio` y `prenez`. Una anulación sigue la regla del evento que anula | **nadie** | **nadie** |
| `eventos_plata` | **solo dueño** | solo dueño, y solo para eventos `compra` o `venta` | nadie | nadie |
| `cambios` | miembros | miembros | nadie | nadie |

Grants (el proyecto tiene apagado "Grant API access to new tables automatically", así que cada tabla nueva necesita los suyos en su migración):
- `anon`: nada. Solo usa Auth para entrar.
- `authenticated`: `select` e `insert` en todas; `update` solo en `perfiles`, `fincas`, `usuarios_finca`, `invitaciones`, `marcas`, `lotes` y `animales`; `delete` en ninguna.

Además:
- Un trigger al crear `fincas` inserta al creador en `usuarios_finca` como `dueno`.
- Un trigger en `usuarios_finca` no deja una finca sin ningún dueño activo (error 23514).
- Un trigger al crear un usuario en `auth.users` crea su fila en `perfiles`.
- Triggers en todas las tablas sincronizadas: ponen `seq` y rechazan `creado_por` distinto de `auth.uid()`.
- Triggers en `eventos`, `eventos_plata` y `cambios` rechazan `update` y `delete`; en las cosas editables ignoran un cambio con `actualizado_en` más viejo que el guardado.
- `puede_sanidad` queda para la fase 2 (módulo Sanidad); en la fase 1 el capataz anota vacunas y tratamientos sin necesitarlo.
- Prueba obligatoria de cada migración: con un usuario capataz, `select * from eventos_plata` devuelve **0 filas** (`supabase/tests/permisos_test.sql`).

## En el celular (Drift)

Las mismas tablas, más:

```
cola_por_subir (id, tabla, fila_id, operacion 'insert'|'update', payload json, intentos int, ultimo_error text, creado_en)
fotos_por_subir (id, ruta_local, ruta_servidor, intentos int, ultimo_error text, creado_en)
sync_estado (tabla, ultimo_seq)
yo (usuario_id, finca_activa_id, letra_grande bool, solo_wifi_fotos bool, datos_de)
```

`datos_de` es de quién son los datos guardados en el celular. Al salir se guardan; si después entra **otra** persona, se borran antes de bajar los suyos (así nadie ve la finca de otro en un celular prestado).

Detalle de la sincronización en `06-sin-senal.md`.
