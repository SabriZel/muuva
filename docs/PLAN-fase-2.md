# Plan parte por parte · Fase 2 (Versión 1)

Igual que la fase 1: cada parte es un pedido para Claude Code, se hacen **en orden y de a una**, y al terminar se marca con `[x]`, la fecha y una línea de lo que quedó. La numeración sigue la de la fase 1 (empieza en la Parte 17).

Cómo pedir la siguiente: **`/siguiente`**. Para revisar sin programar: **`/revisar`**.

**Puerta de la fase 2:** la finca la sigue usando después del mes de prueba y pagaría por ella.

---

## Antes de empezar

- La fase 1 se entrega a la finca con las Partes 15 y 16 (`docs/PLAN.md`). Se puede programar la fase 2 mientras la finca prueba la fase 1, pero **lo que la finca pida en el mes de prueba tiene prioridad** sobre este plan: se anota en `docs/contexto/08-finca.md` y se acomoda en la parte que corresponda.
- **Mantener la estructura de Muuva.** Lo que haga falta se agrega a las tablas y reglas de Muuva; nunca se copia la forma de otra app.
- Cada parte con pantallas empieza igual: Claude Code mira las capturas del boceto, **escribe en `docs/contexto/02-pantallas.md` (sección "Fase 2") qué hace cada pantalla** y espera el OK antes de programar.

## Qué entra y qué no

| Entra en la fase 2 | Queda para la fase 3 o 4 |
|---|---|
| Sanidad: plan sanitario, lo que toca, retiro, historial | Costos, "Lo que costó", plata perdida |
| Modo manga para vacunar o tratar un lote | Pesaje en la manga y balanza (fase 3 y 4) |
| Reproducción: preñez, próximos partos, toros | Embudo de cría e indicadores completos (fase 4) |
| IATF: programa, inseminar en la manga, seguimiento, termo | Potreros, rotación, mezclas y raciones (fase 3) |
| Vacas para revisar | Jornales y lo que se le debe a cada uno (fase 3) |
| Depósito: productos, llegó / usé, alcanza hasta, proveedores | Deudas con proveedores, gastos y caja común (fase 3) |
| Equipo: tareas y tareas del día, permisos finos | Varias fincas, papeles y PDF (fase 3) |
| Contar un lote y bajas del año | Lector de caravanas con cámara, si no tiene código (fase 4) |
| Resumen completo, más avisos y recordatorios en el celular | Lo que entró y lo que se gastó (fase 3) |

Lo que es de una fase posterior se muestra con "Pronto" o se esconde, como en la fase 1.

## Lo que ya se sabe de la finca para esta fase

- Usan IATF con un técnico ("Doctor Angus") y pajuela de un toro ("Sindi").
- Tienen un **plan sanitario** en Toborochi: aftosa cada 180 días, rabia, clostridiosis, IBR + BVD y leptospirosis cada 365, brucelosis una vez (terneras de 3 a 8 meses), desparasitación cada 90, vitaminas. Se carga como plan de la finca.
- Usan **días de retiro** (35 días con ivermectina).
- Tienen **5 proveedores** y **5 tareas** en Toborochi que todavía no se cargaron.
- Todo esto está en `datos_privados/`, en la exportación de Toborochi. Nunca va al repositorio.

---

## Ciclo 5 · Cimientos de la fase 2

- [ ] **Parte 17 · Reglas de la fase 2**
  > Lee CLAUDE.md, este plan, docs/contexto/03-datos.md, 04-reglas.md y 08-finca.md, y mira las capturas Sanidad, Manga, Reproduccion, IATF, Inseminar, Seguimiento, Termo, Revisar, Deposito, Producto, Proveedores, TareasCapataz, NuevaTarea, ContarLote, Bajas y Resumen. Antes de programar, escribe en 04-reglas.md una sección por cada regla nueva y espera mi OK:
  > - **Plan sanitario:** qué dosis toca a cada animal o lote según el plan de la finca (cada cuántos días, para qué categoría o edad, una sola vez), qué está atrasado y qué toca esta semana.
  > - **Días de retiro:** hasta cuándo un animal no se puede vender ni faenar, y el aviso al intentar venderlo.
  > - **Depósito:** cuánto hay de cada producto, cuánto se usa por día (más en época seca, julio a octubre ⚙), hasta qué fecha alcanza y qué hay que comprar.
  > - **IATF:** fechas del protocolo a partir del día 0 (los pasos los define el veterinario), fecha del diagnóstico, y qué hacer con las vacías (repasar con toro u otra IATF).
  > - **Termo:** pajuelas por toro y cuándo toca recargar nitrógeno (cada 2 meses ⚙).
  > - **Reproducción:** porcentaje de preñez, meses entre partos, vacas por revisar preñez, próximos partos, y por toro: crías y porcentaje de preñez.
  > - **Vacas para revisar:** más de 14 meses sin parir ⚙ (ya está en 04-reglas §4) y la decisión que se toma (al veterinario o para venta).
  > - **Tareas:** atrasadas, de hoy y que se repiten.
  > - **Conteo de un lote:** cuántos deberían estar y quiénes pueden faltar (los vistos hace más tiempo).
  > - **Bajas del año:** cuántas, por qué causa y qué porcentaje del hato.
  > - **Resumen del año:** preñez contra la meta ⚙ 85 %, terneros nacidos, vacías y bajas.
  > Después programa todo en `domain/` como funciones puras con pruebas, incluidos los casos raros. Terminado: `flutter test` en verde y cobertura de lo nuevo mayor a 90 %.

- [ ] **Parte 18 · Servidor y base del celular para la fase 2**
  > Lee 03-datos.md y 06-sin-senal.md. Propón primero las tablas y tipos de evento nuevos y espera mi OK. Lo esperado: productos del depósito y sus movimientos (llegó / usé, con lote), proveedores, plan sanitario de la finca, programas de IATF con sus pasos, pajuelas del termo y recargas, tareas, y conteos de lote. Reglas:
  > - Los **precios** (de productos, pajuelas o compras) van separados, como `eventos_plata`, para que RLS los muestre **solo al dueño**. El capataz ve el depósito sin precios.
  > - Permisos por rol según 01-producto.md. El interruptor **puede_sanidad** del capataz empieza a usarse ahora.
  > - Lo que pasa en el campo sigue siendo evento: no se edita ni se borra.
  > Escribe las migraciones con GRANT para `authenticated` y pruebas pgTAP por rol, sube la base del celular de versión, agrega las tablas nuevas a la sincronización en el orden correcto y amplía la finca de ejemplo con datos de la fase 2. Además, agrega a la carga desde Toborochi el plan sanitario, los 5 proveedores y las 5 tareas, sin datos reales en el repositorio. Terminado: `supabase db reset` y `supabase test db` pasan, y las pruebas de sincronización siguen en verde. Dime qué migraciones tengo que subir a muuva-prueba.

## Ciclo 6 · Sanidad y reproducción

- [ ] **Parte 19 · Sanidad**
  > Mira Sanidad y Escritorio-Sanidad. Escribe primero en 02-pantallas.md qué hace y espera mi OK. Haz la pantalla Sanidad: lo que toca hoy, esta semana y lo atrasado (por lote y por animal), animales con retiro activo, historial sanitario, y el botón "Empezar en la manga". En Ajustes, agrega **Plan sanitario** para editar las vacunas y cada cuánto se ponen. El veterinario y el capataz con puede_sanidad pueden usarla. Terminado: con la finca de ejemplo, lo que toca coincide con las reglas, y un animal con retiro no se puede vender sin aviso.

- [ ] **Parte 20 · Modo manga**
  > Mira Manga. Escribe primero en 02-pantallas.md cómo funciona y espera mi OK. Haz una sesión de manga para un lote y un producto (vacuna o tratamiento): teclado grande para escribir la identificación o el arete, "Hecho" con un toque, contador de hechos y faltantes, Deshacer, y al terminar un resumen con quién faltó. Cada animal se guarda al instante, **también sin señal**, y descuenta la dosis del depósito. La cámara para leer el arete queda opcional: solo si el arete trae código de barras o QR; si no, teclado. Terminado: vacunar 48 animales toma menos de 3 segundos por animal y nada se pierde en modo avión.

- [ ] **Parte 21 · Reproducción y vacas para revisar**
  > Mira Reproduccion, Escritorio-Reproduccion, Revisar y Escritorio-Revisar. Escribe primero en 02-pantallas.md y espera mi OK. Haz Reproducción (porcentaje de preñez, meses entre partos, por revisar preñez, próximos partos y toros con sus crías y porcentaje) y Vacas para revisar (las que llevan más de 14 meses sin parir, con la decisión "Al veterinario" o "Para venta", que queda en su historia). Lo que cuesta mantenerlas queda con "Pronto" (fase 3). Terminado: los números coinciden con las reglas en la finca de ejemplo y en la carga de la finca real (en local).

- [ ] **Parte 22 · IATF y termo**
  > Mira IATF, Escritorio-IATF, Inseminar, Seguimiento y Termo. Escribe primero en 02-pantallas.md y espera mi OK. Haz: programa de IATF por lote (día 0, pasos y productos que define el veterinario, técnico y pajuela), **inseminar en la manga** (como el modo manga, con contador de pajuelas), seguimiento del diagnóstico (preñada, vacía → repasar con toro u otra IATF) y Mi termo (pajuelas por toro, "llegaron pajuelas", recarga de nitrógeno). Lo que cobra el técnico y el precio de las pajuelas solo lo ve el dueño. Terminado: un programa completo en la finca de ejemplo, desde el día 0 hasta el diagnóstico, deja a cada vaca preñada, vacía o servida según las reglas.

## Ciclo 7 · Depósito y equipo

- [ ] **Parte 23 · Depósito y proveedores**
  > Mira Deposito, Producto, Proveedores y Escritorio-Insumos. Escribe primero en 02-pantallas.md y espera mi OK. Haz Mi depósito (productos con cuánto hay y hasta cuándo alcanza, aviso de época seca), la ficha de cada producto ("− Usé / repartí", "+ Llegó", últimas llegadas), **lista de compras** que se manda por WhatsApp como texto, y Proveedores (qué venden, dónde, cuánto tardan, Llamar y WhatsApp). Precios solo para el dueño. Las deudas con proveedores quedan con "Pronto" (fase 3). Terminado: usar sal en un lote baja el stock, cambia el "alcanza hasta" y, si baja de 7 días ⚙, aparece el aviso en Inicio.

- [ ] **Parte 24 · Equipo y tareas**
  > Mira Equipo, Escritorio-Equipo, NuevaTarea y TareasCapataz. Escribe primero en 02-pantallas.md y espera mi OK. Haz: nueva tarea (qué hay que hacer, lote, quién, cuándo, repetir), **Tareas del día** para el capataz y el peón (marcar hecha, sin ver precios), y en Equipo los permisos finos por persona (por ejemplo, puede_sanidad). Una tarea hecha queda en la historia de la finca. Los jornales quedan con "Pronto" (fase 3). Terminado: el dueño manda una tarea al capataz, el capataz la ve en su celular sin señal, la marca hecha y al sincronizar el dueño la ve hecha.

## Ciclo 8 · Contar, resumir y entregar

- [ ] **Parte 25 · Contar un lote y bajas del año**
  > Mira ContarLote, AnotarBaja, Bajas y Escritorio-Bajas. Escribe primero en 02-pantallas.md y espera mi OK. Haz: contar un lote (cuántos deberían ser, + y −, y quiénes pueden faltar), que al faltar alguno lleve a anotar la baja ("No aparece") con foto y **ubicación** opcionales, y Bajas del año (cuántas, por causa, porcentaje del hato y las últimas). La plata perdida queda con "Pronto" (fase 3). Terminado: un conteo con 2 de menos muestra los posibles faltantes y permite anotarlos.

- [ ] **Parte 26 · Resumen completo, más avisos y recordatorios**
  > Mira Resumen y Escritorio-Resumen. Escribe primero en 02-pantallas.md y espera mi OK. Completa Resumen (preñez contra la meta, terneros nacidos, vacías, bajas, nacimientos por mes) con **"Enviar por WhatsApp"** como texto o imagen. Lo que entró y lo que se gastó queda con "Pronto" (fase 3). Suma a Inicio los avisos nuevos: dosis del plan sanitario, retiro, stock bajo, recarga del termo, pasos de IATF y diagnóstico, tareas del día y conteos pendientes, cada uno con su botón Anotar o Ver. Agrega **recordatorios en el celular** (notificación local cada mañana con lo de hoy, que se puede apagar en Ajustes). Terminado: con una fecha fija de prueba, los avisos y el resumen coinciden con las reglas.

- [ ] **Parte 27 · Pulir y entregar la versión 0.2**
  > Revisa toda la fase 2 contra el boceto y "Terminado significa", en 360 px, 1440 px y con letra grande, y en un Android de gama baja. Actualiza docs/guia-de-uso.md con Sanidad, manga, IATF, depósito y tareas. Recuérdame qué migraciones subir a muuva-prueba y a muuva-real, y saca la versión v0.2.0. Agrega a docs/seguimiento.md lo que hay que preguntarle a la finca sobre la fase 2.

---

## Progreso

| Parte | Fecha | Qué quedó |
|---|---|---|
| — | — | — |
