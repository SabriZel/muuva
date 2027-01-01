# 06 · Sin señal y sincronización

El celular es donde se trabaja. El servidor es el respaldo y el lugar donde se juntan los datos de las 3 personas. **Ninguna pantalla espera a internet.**

## Flujo

```
Pantalla ──guardar──▶ Repositorio ──▶ Drift (SQLite) ──▶ cola_por_subir
                                         │
                              (la pantalla ya se actualizó)
                                         │
             Sincronizador (en segundo plano, cuando hay señal)
                 1. SUBIR: manda la cola en orden, de a 50
                 2. BAJAR: pide lo nuevo con seq > último visto
                 3. Guarda lo bajado en Drift → las pantallas se actualizan solas
```

## Guardar (siempre local)

1. El repositorio crea el id (UUID v4), `creado_en`, `creado_por`, `dispositivo_id`.
2. En **una sola transacción** de Drift: inserta la fila y agrega su entrada en `cola_por_subir`.
3. Las pantallas escuchan consultas de Drift (`watch`), así que se actualizan al instante.

## Subir

- Corre al abrir la app, al volver la señal (`connectivity_plus`), cada 2 minutos con la app abierta, y al tocar "Subir ahora" en el estado de guardado.
- Manda la cola **en orden de creación** con `upsert` por `id` (si un envío se corta y se repite, no se duplica):
  - `eventos`, `eventos_plata` y `cambios`: upsert **ignorando duplicados** (`ON CONFLICT DO NOTHING`; en supabase-dart `upsert(..., ignoreDuplicates: true)`). El servidor no da permiso de `update` en esas tablas, así que un upsert que actualiza fallaría.
  - Cosas editables (`fincas`, `marcas`, `lotes`, `animales`): upsert que actualiza, siempre con `actualizado_en` (ver Conflictos).
  - No hace falta mandar `seq`: lo pone el servidor. `creado_por` tiene que ser el usuario conectado o el servidor rechaza la fila.
- Orden de tablas en cada tanda: `fincas` → `marcas` → `lotes` → `animales` → `eventos` → `eventos_plata` → `cambios`, para no romper llaves foráneas.
- Antes de bajar se pregunta si la persona sigue en el equipo (`tengoAcceso`): el servidor no da error al que sacaron, solo deja de mandarle filas. Si ya no está, se borra lo de esa finca en el celular, también lo que no subió, y se cierra la sesión (o pasa a su otra finca). Sin señal no se borra nada, y una finca que todavía no subió no cuenta como "sin acceso".
- Si el servidor rechaza una fila por permisos o datos inválidos: se marca con `ultimo_error`, **no bloquea** al resto, y se muestra en Ajustes → "Cosas que no se pudieron subir" con palabras simples.
- Si falla la red: reintentar con espera creciente (5 s, 30 s, 2 min, 10 min).

## Bajar

- Por cada tabla: `select * where finca_id = actual and seq > ultimo_seq order by seq limit 500`, repetir hasta que no venga nada (en `fincas`, `id = actual`).
- `seq` sale de una sola secuencia del servidor y cambia también cuando se edita una fila, así que las ediciones bajan solas.
- Una transacción lenta en el servidor puede confirmar un `seq` menor después de que el celular ya bajó uno mayor. Para no perder esa fila, cada vez se pide desde un poco antes del último visto (por ejemplo, `ultimo_seq − 1000`): lo repetido se pisa sin daño con `insertOnConflictUpdate`.
- Guardar con `insertOnConflictUpdate` y actualizar `sync_estado.ultimo_seq`.
- RLS ya filtra lo que el rol no puede ver: el celular del capataz nunca recibe `eventos_plata`.
- La primera vez en un teléfono nuevo baja todo de su finca, con una pantalla de "Trayendo tus animales… 120 de 225".

## Conflictos

- **Eventos:** no hay conflictos, solo se agregan. Si dos personas pesan el mismo animal, quedan los dos pesajes.
- **Cosas editables** (nombre, arete, lote inicial, raza, seña): gana el cambio con `actualizado_en` más nuevo. El celular pone `actualizado_en` al editar (`creado_en` no cambia nunca). Lo hace cumplir el servidor: si llega un cambio con `actualizado_en` más viejo que el guardado (un celular que estuvo sin señal), lo ignora sin error, y al bajar el celular recibe la versión ganadora. Al bajar, el celular aplica la misma regla contra su copia local. Cada cambio, gane o pierda, queda en `cambios`, así se ve "Mario cambió el nombre a Pinta".
- **Marca + número repetidos** creados sin señal en dos teléfonos: el segundo falla por `unique`. Se muestra "Ya había un animal EZ 157 cargado por Juan. Revisa si es el mismo." con opciones **Es el mismo** (se unen: los eventos del duplicado pasan al original con un evento de corrección) y **Es otro** (cambiar el número).

## Estado de guardado (lo que ve la persona)

| Situación | Texto | Color |
|---|---|---|
| Cola vacía y hubo sincronización hace menos de 10 min | Todo guardado · sincronizado | Bien |
| Hay cosas en la cola y hay señal | Subiendo 3… | Atención |
| Hay cosas en la cola y no hay señal | Sin señal: 3 guardados en el celular | Neutro |
| Filas con error | 1 no se pudo subir · ver | Problema |

## Fotos

- Se comprimen **antes** de guardar (paquete `image`): 1.200 px de lado mayor, JPEG calidad 75 (≈150 KB) y miniatura de 300 px.
- Se guardan en el celular y entran a una cola aparte `fotos_por_subir`. Si "Subir fotos solo con wifi" está activo, esperan al wifi.
- Las listas usan la miniatura; la foto grande se baja solo al abrirla.

## Web

Drift en web usa SQLite WASM con almacenamiento OPFS o IndexedDB (lo elige Drift). La web también es instalable (PWA) y abre sin señal después de la primera carga con internet.

El service worker de Flutter ya no guarda nada (está en desuso), así que Muuva tiene el suyo: `sin_senal.js`. Después de `flutter build web --no-web-resources-cdn`, `tool/web/armar_sin_senal.mjs` lo arma con la lista de archivos y la huella de cada uno. Guarda solo la app, nunca datos de la finca ni del servidor. Si se corta la señal a mitad de la bajada, sigue la próxima vez; una versión nueva baja solo lo que cambió y se pone en la **apertura siguiente**, no mientras alguien anota. `tool/web/probar_sin_senal.mjs` lo prueba en GitHub con Chrome y el motor de Safari, con el servidor apagado.

En iPhone, el ícono de la pantalla de inicio guarda sus datos aparte de Safari: hay que abrirlo y entrar **una vez con internet** desde el ícono.

## Pruebas obligatorias

1. Modo avión → anotar 5 eventos → cerrar la app → abrirla → siguen ahí → quitar modo avión → se suben → en otro teléfono aparecen.
2. Cortar la señal a mitad de una subida → al volver no hay duplicados.
3. Dos teléfonos sin señal pesan el mismo animal → al sincronizar hay dos pesajes.
4. Capataz sincroniza → su base local no tiene ninguna fila de `eventos_plata`.

## Cómo quedó (Parte 12)

- **Reglas** en `domain/sync/reglas_sync.dart`: orden de tablas, tandas de 50 (cada fila va una vez, con su último dato), páginas de 500, `desdeSeq` (último − 1000), esperas de reintento, quién gana al bajar, mensajes de rechazo en palabras simples y el estado de guardado.
- **Sincronizador** en `data/sync/sincronizador.dart`: sube la cola en orden con upsert (ignorando duplicados en las tablas que solo se agregan). Si el servidor rechaza un grupo, prueba fila por fila y marca solo las malas con `ultimo_error`. Un error de red deja todo como estaba. Baja por `seq` tabla por tabla, guardando cada página en una transacción junto con `sync_estado` (clave `finca:tabla`). En las cosas editables no pisa una copia local más nueva. También sube la cola de fotos y baja una foto la primera vez que se abre.
- **Cuándo corre** (`data/sync/sincronizacion.dart`): al abrir la app con una finca, al volver la señal o el wifi, cada 2 minutos, 3 s después de anotar algo y con "Subir ahora" (que también reintenta lo rechazado). Sin claves en `app/.env` no hace nada y el estado dice "Guardado en este celular".
- **Estado de guardado:** abajo de la barra lateral en computadora. En celular es una franja arriba, que aparece solo cuando hay algo que contar (así Inicio queda como el boceto). Al tocarlo se abre **Lo guardado**: "Subir ahora", "Subir fotos solo con wifi" y "Cosas que no se pudieron subir". Esa lista se moverá a Ajustes en la Parte 13. Estado extra: con señal pero sin respuesta del servidor, "No se pudo subir. Se intenta de nuevo solo.".
- **Primera carga:** si la finca nunca bajó en este celular y no tiene animales, se ve "Trayendo tus animales… X de Y" encima de todo. Sin señal: "Probar de nuevo" o "Seguir sin ellos por ahora".
- **Fotos:** bucket privado `fotos` (migración `20261224000100_fotos_storage.sql`). Las ven los miembros de la finca (la primera carpeta de la ruta) y las suben dueño, capataz y peón. Nada para anon.
- **Pendiente:** "Es el mismo / Es otro" para marca y número repetidos. Por ahora queda en "Cosas que no se pudieron subir" con el mensaje "Ya había un animal con esa identificación en la finca. Revisa si es el mismo.".
- Cómo repetir las 4 pruebas: [pruebas-sin-senal.md](../pruebas-sin-senal.md).
