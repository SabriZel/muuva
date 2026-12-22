# 04 · Reglas del negocio

Todo esto vive en `app/lib/domain/calculos/` como **funciones puras**: reciben el animal, sus eventos, la fecha de hoy y los ajustes de la finca, y devuelven un resultado. Nada se guarda. Cada regla tiene pruebas en `app/test/domain/`.

> Los números marcados con ⚙ son **ajustes de la finca** (tabla `fincas`) y se confirman con la gente de la finca en la fase 0. Los valores de aquí son el punto de partida.

## 0 · Primero, los eventos vigentes

Antes de cualquier cálculo: quitar los eventos anulados (los que tienen un evento `anulacion` que los apunta) y ordenar por `fecha`, y a igual fecha por `creado_en`. Toda regla trabaja sobre esa lista.

## 1 · Categoría del animal

La categoría sale del **sexo**, la **edad** y los **eventos**. Nunca se escribe a mano después del registro.

**Hembras**
| Categoría | Cuándo |
|---|---|
| Ternera | Desde que nace hasta el destete |
| Vaquilla | Tiene `destete`, **o** cumplió la edad de destete ⚙ (8 meses) |
| Vaca | Tiene al menos un `parto` |

**Machos**
| Categoría | Cuándo |
|---|---|
| Ternero | Desde que nace hasta el destete |
| Torete | Tiene `destete`, **o** cumplió la edad de destete ⚙ |
| Toro | Tiene evento `reproductor` |
| Novillo | Tiene evento `castracion` |

Notas:
- La categoría avanza, nunca retrocede: si se cargó como "vaca", sigue siendo vaca aunque no tenga partos registrados.
- Si se cargó **sin fecha de nacimiento**, se usa `categoria_al_registrar` y la edad se estima así: ternero/a = la mitad de la edad de destete a la fecha de registro; vaquilla/torete = 15 meses; vaca/toro/novillo = desconocida ("adulta"). Se muestra "edad aprox.".
- En la pantalla, "Terneros" agrupa ternero y ternera; "Toros" incluye solo toros.

**Pasar de categoría por edad (aviso, no automático):**
- Terneros que cumplieron la edad de destete sin evento `destete` → aviso "N terneros para destetar". Al confirmar se crean los eventos `destete` (con peso opcional).
- Toretes que cumplieron la edad adulta ⚙ (24 meses) → aviso "N toretes: ¿quedan como toros o se castran?".

Por edad sola, la categoría cambia (ternero → torete) aunque nadie confirme; el aviso es para que quede el **registro** del destete.

## 2 · Edad

- Con `fecha_nacimiento`: meses cumplidos. Se muestra "5 meses", "1 año y 3 meses", "6 años".
- Con `nacimiento_aproximado = true`: "unos 3 años".
- Sin fecha: "edad aprox." según la nota de arriba, o "adulta".

## 3 · Estado (en la finca o no)

| Estado | Cuándo |
|---|---|
| En la finca | Ningún `venta` ni `baja` vigente |
| Vendido | Tiene `venta` |
| Murió / se perdió | Tiene `baja` con causa distinta de `no_aparece` |
| No aparece | Tiene `baja` con causa `no_aparece` y ningún `aparecio` posterior. Se sigue contando aparte durante 30 días ⚙ y después pasa a perdido |

Los contadores de Inicio y Mis animales cuentan solo los animales **En la finca**.

**Lo que se deshizo ya no existe.** Un animal que entró por un evento que después se anuló (el "Deshacer" de Anotar) deja de contar en todas partes, porque los animales no se borran:
- la **cría de un parto anulado**, si ningún parto vigente la nombra (si el parto se volvió a anotar con la cría, sigue contando);
- el **animal comprado** cuya `compra` se anuló y no tiene otra vigente.

## 4 · Estado reproductivo (vacas y vaquillas)

Se mira el último `parto` (o `aborto`), el último `servicio` y el último `prenez`. Solo cuenta lo que pasó **después del último parto o aborto**.

| Estado | Regla | Píldora |
|---|---|---|
| Preñada | Último `prenez` = preñada, posterior al último parto | verde "Preñada" |
| Por parir | Preñada y la fecha probable de parto cae en los próximos 30 días | ámbar "Por parir" |
| Servida | Tiene un `servicio` de hace menos de 283 días y todavía **no tiene tacto (`prenez`) posterior** a ese servicio. Manda sobre las demás: una vaca servida no se muestra como vacía ni como recién parida. | gris "Servida" ("Servida hace 4 días") |
| Recién parida | Parto hace menos de 60 días | gris "Con cría al pie" |
| Vacía | Último `prenez` = vacía, **o** malparió (`aborto`) y no tiene servicio ni tacto después, **o** es vaca con último parto hace más de 4 meses ⚙ y sin preñez confirmada después | rojo "Vacía" |
| Sin datos | Ninguna de las anteriores | sin píldora |

**Fecha probable de parto**
- Si hay `servicio` y luego `prenez` preñada: fecha del servicio + **283 días**.
- Si solo hay `prenez` con `meses`: fecha del tacto + (283 − meses × 30,4) días.
- Si solo hay `prenez` preñada sin meses: no se calcula; se muestra "Preñada (fecha sin calcular)".
- Se muestra como "pare aprox. 12 ene".

El orden con que se decide: Servida → tacto (Preñada / Por parir / Vacía) → malparió (Vacía) → Recién parida → Vacía por parto viejo → Sin datos. Muuva no tiene un estado "Malparida": el `aborto` ("Malparió" en la historia) deja a la vaca Vacía hasta el próximo servicio o tacto.

**Vacas para revisar** (fase 2, la regla ya se deja hecha): vaca con más de 14 meses ⚙ sin parir.

## 5 · Dueño

- El dueño de un animal es el de su `marca`. No hay campo `dueno` en `animales`.
- Una marca puede ser **sin fierro** (`marcas.con_fierro = false`): el dueño tiene animales pero no un fierro propio; la sigla solo sirve para mostrar (ver `08-finca.md`).
- **Fierro puesto** (`animales.fierro_puesto`: sí / no / no se sabe) dice si el animal ya lleva el fierro de su dueño. Los terneros **no se marcan**: entran con "No" y sin identificación de fierro (su número va al arete). La identificación y "Fierro puesto: Sí" se ponen en Editar datos cuando lo marcan, más grande.
- La cría de un `parto` recibe la `marca_id` de su madre.
- Si se cambia el dueño de una marca, cambia para todos sus animales.

## 6 · Pesos

- **Último peso:** el `pesaje` vigente más reciente (o el peso del `destete`, `compra` o `venta` si es más nuevo).
- **Ganancia diaria:** (peso nuevo − peso anterior) / días entre los dos. Solo si hay al menos 14 días entre pesajes. Se muestra "0,66 kg/día".
- **UA (unidad animal):** peso / 450 kg. Si no hay peso, por categoría: vaca 1,0 · toro 1,3 · vaquilla 0,7 · torete/novillo 0,7 · ternero/a 0,3. (Fase 3, potreros.)

## 7 · Avisos de "Hoy tienes que hacer" (fase 1)

Se calculan cada vez que se abre Inicio, con la fecha de hoy. Orden: lo atrasado primero, después lo de hoy, después lo de la semana.

Cada tarjeta tiene un botón: **Anotar** abre Anotar con los animales (y el producto) ya elegidos; **Ver** abre la lista. No hay "Marcar hecho": el aviso se va solo cuando se anota lo que corresponde.

| Aviso | Regla | Botón y destino |
|---|---|---|
| N vacas por parir | Preñadas con fecha probable en los próximos 7 días (y atrasadas hasta 15 días) | Ver → Mis animales → Por parir |
| Vacuna de X | Algún `vacuna` con `proxima` en los próximos 7 días o vencida (la última dosis de cada producto) | Anotar → Anotar vacuna con el producto y los animales ya elegidos |
| N animales en retiro | Animales en la finca con una `vacuna` o un `tratamiento` cuyos `dias_retiro` todavía no pasaron (el día que se cumplen ya se pueden vender). Dice hasta cuándo: el último día de retiro del grupo. Al anotar una venta de uno de ellos, Anotar lo avisa | Ver → lista de esos animales |
| N vacas vacías | Estado Vacía | Ver → Mis animales → Vacías |
| N vacas servidas sin tacto | Estado Servida con el servicio hace 45 días o más ⚙ (ya se puede saber si quedó preñada) | Ver → lista de esas vacas |
| N terneros para destetar | Nacieron como ternero/a, sin `destete`, y cumplieron la edad de destete **de la finca** ⚙ (en la finca de ejemplo 8 meses; cada finca pone la suya, por ejemplo 6) | Anotar → Anotar destete con esos terneros |
| N toretes para decidir | Toretes que cumplieron la edad adulta | Ver → lista de esos toretes |
| N animales destetados sin fierro | Animales en la finca con "Fierro puesto: No", ya destetados (tienen `destete` o cumplieron la edad de destete ⚙), de una marca **con fierro** | Ver → lista de esos animales (para marcarlos y ponerles la identificación) |
| N animales no aparecen | Baja `no_aparece` sin `aparecio` (todavía dentro de los días de "no aparece") | Ver → lista de esos animales; en su ficha, el botón **Apareció** anota `aparecio` |

A igual urgencia se muestran en el orden de la tabla.

Fases siguientes suman: sal que alcanza para menos de 7 días, lote que lleva más días de lo planificado en un potrero, papel que vence, conteo con animales de menos, tarea atrasada.

## 8 · Indicadores de cría (pantalla en la fase 4; las funciones se dejan hechas en la parte 3)

Por temporada de servicio ⚙ (por ejemplo, nov a feb):
- **Vacas en servicio** = hembras en la finca al empezar la temporada que ya son vacas, o vaquillas que cumplieron la **edad mínima para entrar a servicio ⚙ (24 meses)**, o cualquier hembra con un `servicio` anotado en la temporada.
- **Preñez %** = vacas preñadas / vacas en servicio. Meta ⚙ 85 %.
- **Destete %** = terneros destetados / vacas en servicio. Meta ⚙ 75 %.
- **Kilos destetados por vaca** = suma de pesos al destete / vacas en servicio. **El número clave.** Meta ⚙ 140 kg.
- **Intervalo entre partos** = promedio de meses entre partos consecutivos de cada vaca. Meta 12 a 13 meses.
- **Embudo:** vacas en servicio → preñadas → parieron → llegaron al destete, con la pérdida en cada paso.

## 9 · Plata (fase 3)

- Montos en centavos, en `eventos_plata`, visibles solo para el rol Dueño.
- **Lo que lleva costando un animal** = su parte de los gastos comunes (por UA-día, por cabeza o en partes iguales, según la regla de reparto) + sus gastos propios (tratamientos, IATF) + la parte del mantenimiento de su madre hasta el destete.
- **Precio mínimo para no perder** = costo total / peso actual.
