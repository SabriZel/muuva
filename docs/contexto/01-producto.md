# 01 · Producto

## Qué es Muuva

Una app para que un productor de cría deje el cuaderno: anota en el campo lo que pasa con sus animales y la app le dice **qué tiene que hacer hoy**, **cómo va la cría** y **cuánto le cuesta cada animal**.

Lema de la bienvenida: *"Tu ganado, en orden y en tu bolsillo"*.

## Para quién

- Productores de **cría de carne** en Bolivia, de **100 a 200 vacas**, con campo natural o cultivado, suplementación en **época seca** (julio a octubre) y venta de terneros (fuerte en mayo y diciembre).
- Usuarios con **poca experiencia en tecnología**, celulares Android baratos y algunos iPhone, señal mala o nula en el campo.
- **Etapa 1:** una sola finca real, manejada por **unas 3 personas**. Si sale bien, se crece a más fincas y se vende.

## Cómo identifican a los animales

- Sobre todo por la **marca de fierro** del dueño (sigla, por ejemplo `EZ`) y un **número** (`157`).
- A veces por **arete** (número `0457`), a veces por **nombre** (las vacas: "Pinta", "Mora").
- Se registra si tiene **seña** (cortes en la oreja): sí o no.
- En una misma finca puede haber **varios dueños**, cada uno con su marca. Los animales andan juntos y se distinguen solo por la marca.

## Roles

| Rol | Anota en el campo | Mueve lotes | Sanidad e IATF | Ve depósito | Ve la plata |
|---|---|---|---|---|---|
| Dueño | Sí | Sí | Sí | Sí | Sí |
| Capataz | Sí | Sí | Si el dueño lo activa | Sí, sin precios | No |
| Peón | Sí | No | No | No | No |
| Veterinario o técnico IATF | Solo sanidad y reproducción | No | Sí | No | No |

Si las 3 personas de la finca de prueba son de confianza entre sí, en la fase 1 todos pueden ser **Dueño**. La base de permisos se construye igual desde el principio para no rehacerla.

## Varios dueños

- El dueño de un animal sale de su **marca**. Un ternero **hereda la marca de su madre** al nacer.
- Los gastos comunes (comida, sal, vacunas de todo el hato, capataz) se anotan para todo el hato. El reparto entre dueños (por kilos, por cabeza o en partes iguales) es un cálculo aparte (fase 3).
- Los dueños ponen plata en una **caja común** hasta que el hato se pague solo (fase 3).

## Qué entra en cada fase

| Fase | Qué se construye | Puerta para pasar |
|---|---|---|
| **0 · Preparación** | Repo, Supabase, app base, marca, finca de ejemplo, conversar con la finca, revisar el Excel | La finca acepta probar un mes |
| **1 · Prototipo** | Bienvenida, crear finca, entrar con correo o Google, Mis animales, Ficha, Agregar animal, Cargar desde Excel, Anotar rápido con los 9 mosaicos (parió, destete, vacuna, tratamiento, pesaje, preñez, compra, venta, murió), Inicio con lo de hoy, sin señal y sincronización, APK y web | **La finca lo usa un mes en vez del cuaderno** |
| **2 · Versión 1** | Sanidad y modo manga, Reproducción e IATF con termo, Vacas para revisar, Depósito e insumos con proveedores, Equipo, tareas y permisos completos, contar un lote y bajas del año, más avisos y recordatorios, Resumen completo. Plan: `docs/PLAN-fase-2.md` | La finca la sigue usando y pagaría |
| **3 · Gestión** | Potreros y rotación, mezclas, pesajes y ganancia (también en la manga), plata y costos, jornales, deudas con proveedores, dueños y caja común, varias fincas, papeles y PDF, tiendas | El costo por animal cuadra con lo real |
| **4 · Datos** | Indicadores y embudo de cría, lluvia, predicciones, voz y balanza | 1 a 2 años de datos |

Lo que **no** entra en la fase 1 se deja afuera aunque sea tentador. Si una pantalla de la fase 1 tiene un botón hacia algo de una fase posterior, se muestra deshabilitado con "Pronto" o se esconde.

## Medida del éxito de la fase 1

- Las 3 personas anotan los partos, vacunas, pesajes, ventas y bajas **en la app y no en el cuaderno** durante un mes.
- Anotar un parto toma **menos de 20 segundos**.
- No se pierde ningún dato aunque se anote sin señal.
- La pantalla de Inicio muestra correctamente las vacas por parir y las vacunas próximas.
