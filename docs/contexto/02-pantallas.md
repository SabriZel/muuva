# 02 · Pantallas de la fase 1

Referencia visual: las capturas en `docs/boceto/capturas/` (por ejemplo `Animales.png`), y el código en `docs/boceto/`. Esta guía dice **qué hace** cada pantalla; el boceto dice **cómo se ve**. Si chocan, gana el comportamiento de esta guía y el aspecto del boceto.

## Navegación

- **Celular:** barra de abajo fija con 4 botones: **Inicio**, **Animales**, **Anotar** (mismo estilo que los demás, como en la captura; el activo va en verde) y **Resumen**. En la fase 1, Resumen muestra solo contadores simples; el resumen completo es de la fase 2.
- **Computadora (≥ 900 px):** barra lateral izquierda con el logo Muuva arriba, el nombre de la finca debajo ("Estancia [FINCA] ▾", toca para cambiar de finca), y el menú: Inicio, Mis animales, Anotar, Sanidad, Insumos, Potreros, Reproducción, Plata, Resumen. En la fase 1 los módulos que no existen se muestran con la etiqueta "Pronto" y no se pueden tocar.
- **Estado de guardado**, siempre visible (arriba en celular, abajo de la barra lateral en computadora): "Todo guardado · sincronizado" en verde, "3 por subir · se suben cuando haya señal" en ámbar, "Sin señal: se guarda en el celular" en gris.
- Cada pantalla interior tiene **botón de volver** arriba a la izquierda con el nombre de la pantalla anterior ("‹ Mis animales").

## 1 · Bienvenida (`Bienvenida.dc.html`) — solo la primera vez

Arriba el nombre **muuva** (logotipo, sin ícono). Título "Tu ganado, en orden y en tu bolsillo". Subtítulo "Tres preguntas y empiezas. Funciona aunque no tengas señal."

1. **¿Cómo se llama tu finca?** campo de texto (obligatorio).
2. **¿Cuántos animales tienes más o menos?** tres opciones: Hasta 100 · 100 a 200 · Más de 200. Solo sirve para ajustar consejos; no limita nada.
3. **¿Cómo quieres cargar tus animales?**
   - **Desde un Excel** — "Si ya tienes una planilla" → va a Cargar desde Excel.
   - **Uno por uno** — "De a poco, cuando tengas tiempo" → va a Agregar animal.
   - **Pasando por la manga** — "Escaneas los aretes uno tras otro" → en la fase 1 se muestra con la etiqueta "Pronto" y **no se puede elegir**.

En la fase 1 viene elegida **Desde un Excel** (la finca ya tiene sus datos en Excel), no la manga como en la captura.

Botón **Empezar** (56 px, verde). Antes de esta pantalla va **Entrar** (abajo).

Al tocar **Empezar** (Parte 6):
- Se crea la finca en el celular con una **marca a nombre de quien entró**. La sigla son sus iniciales: "Ernesto Zelada" → `EZ`; con una sola palabra, sus dos primeras letras. El nombre sale de Google o del correo.
- También se crea un lote **"Lote 1"**. Marca y lote se cambian en Ajustes.
- "¿Cuántos animales?" no viene elegida: es opcional. Tocar la elegida la quita.
- "Desde un Excel" va a Cargar desde Excel; "Uno por uno" va a Agregar animal.

### Entrar (no está en el boceto; diseñarla con el mismo estilo)

- Logotipo, una línea: "Entra con tu correo. Te mandamos un código."
- Campo de correo + botón **Mandar código**. Luego 6 casillas grandes para el código.
- Botón alterno **Entrar con Google**.
- Si la persona fue invitada a una finca, entra directo a esa finca y **no** ve la Bienvenida.
- La sesión queda abierta en el teléfono; no se pide volver a entrar salvo que cierre sesión.
- Cómo quedó (Parte 6):
  - Paso del código: título "Revisa tu correo", 6 casillas (se puede pegar el código entero) y entra solo al completar el sexto número. "Mandar otro código" se habilita a los 30 segundos; "Usar otro correo" vuelve atrás.
  - Errores en palabras simples: código mal escrito o vencido, sin señal ("para entrar la primera vez necesitas internet"), muchos códigos seguidos.
  - En computadora va en una columna de 440 px al centro, igual que la Bienvenida.
  - Si después de entrar no hay señal para bajar las fincas, sigue a la Bienvenida.

## 2 · Inicio (`Main.dc.html`, computadora `Escritorio-Panel.dc.html`)

- Arriba: "Estancia [nombre] ▾" y el saludo según la hora ("Buenos días", "Buenas tardes", "Buenas noches").
- **Tres contadores** grandes: Vacas, Terneros, Toros (calculados por categoría; vaquillas y toretes cuentan aparte en Mis animales).
- **Hoy tienes que hacer**: tarjetas calculadas desde los eventos (ver `04-reglas.md` → Avisos). En la fase 1:
  - *N vacas por parir* — "Esta semana" → abre Mis animales filtrado por "Por parir".
  - *Vacuna de [nombre]* — "Lote X · en N días", si hay una vacuna programada (evento `vacuna` con fecha futura o próxima dosis).
  - *N vacas vacías* — "Más de 4 meses sin preñarse".
  - *N terneros para destetar* — "Cumplieron [edad de destete]".
  - Si no hay nada: "Todo al día. Buen trabajo." con el símbolo de Muuva.
- Botón grande **Anotar algo**.
- Computadora: además, tabla "Por parir pronto" (marca, nombre, lote, fecha probable, falta) y gráfico "Nacimientos por mes" del año.

Cómo quedó (Parte 11):
- Cada aviso lleva su botón **Anotar** o **Ver** (ver `04-reglas.md` §7); no hay "Marcar hecho". Además de los de arriba: *N animales en retiro*, *N vacas servidas sin tacto*, *N toretes para decidir*, *N animales destetados sin fierro* y *N animales no aparecen*.
- "Ver" de un aviso sin filtro propio abre Mis animales solo con esos animales ("Del aviso: …" y "Ver todos" para quitarlo).
- Una finca sin animales muestra "Todavía no hay animales. Agrega el primero." con **Agregar animal**, en lugar de "Todo al día".
- Computadora: los tres contadores a la izquierda, "Hoy tienes que hacer" en la columna izquierda y, a la derecha, "Nacimientos por mes" (una barra por mes, con el número arriba; al tocar dice el mes) y "Por parir pronto" con las 5 primeras de los próximos 30 días y "Ver todas". Todavía no van el buscador, "Tareas del equipo" ni los cuadros de preñez y plata del boceto (fase 2).
- **Resumen** (fase 1): "En la finca: N animales", un contador por categoría, "Bajas de [año]" (vendidos, murieron, no aparecen, con "Ver quiénes") y "Nacimientos por mes". El resumen completo del boceto (preñez, plata, WhatsApp) es de la fase 2.

## 3 · Mis animales (`Animales.dc.html`, computadora `Escritorio-Animales.dc.html`)

- Título, total ("225 en total") y botón **+ Agregar**.
- Buscador: por identificación, arete o nombre, con resultado mientras se escribe.
- Filtros en chips: **Todas · Vacas · Terneros · Toros · Preñadas** (más Vaquillas, Toretes, Por parir y Vacías en un "Más ▾").
- Filtro **Dueño**: Todos o cada sigla ("Identificación EZ · Ernesto · 205"). Solo aparece si la finca tiene más de una marca.
- **Celular:** lista. Cada fila: cuadro con la identificación (`EZ`) y el número, nombre o "Sin nombre", detalle ("Vaca · Arete 0457") y una píldora de estado: Preñada (verde), Por parir (ámbar), Vacía (rojo), Al pie / Activo / Destetado (gris).
- **Computadora:** tabla con columnas Identificación, Dueño, Arete, Nombre, Tipo, Edad, Peso, Lote, Seña, Estado. Al tocar una fila se abre un panel a la derecha con el resumen y "Su historia"; botón **Ver ficha completa**. Botón **Descargar Excel**.
- Los animales dados de baja o vendidos **no** aparecen salvo con el filtro "Ya no están".
- Filtro **Lote** (Todos o cada lote).
- **Mover varios de lote:** en computadora, casillas para elegir filas y botón **Mover a otro lote**; en celular, mantener apretada una fila para empezar a elegir. Crea un evento `movimiento` por animal con el mismo `grupo_id`.

- Cómo quedó (Parte 7):
  - Orden de la lista: por número (75 antes que 157); las crías sin número al final, por el número de la madre. Al buscar, primero lo que coincide exacto ("157" trae a la 157 antes que a la 1157). El buscador entiende "EZ 157", el arete y el nombre, sin importar tildes ni mayúsculas.
  - "Preñadas" incluye las "Por parir". "Más ▾" tiene Vaquillas, Toretes, Por parir, Vacías y Ya no están. El lote es un chip "Lote ▾" en el celular y una fila de chips en la computadora.
  - Píldoras como en `04-reglas.md`; además: toretes "Destetado", novillos "Novillo", y los que ya no están "Vendida/o", "Murió", "Perdida/o" (gris) o "No aparece" (ámbar). Vacas y vaquillas sin datos, sin píldora.
  - Dueño: la marca con más animales va primero.
  - Celular: al elegir varios, la píldora baja debajo del detalle y aparece "Mover a otro lote" flotando sobre la barra. "Elegir todos" elige los que se ven.
  - Computadora: la columna Dueño se ve solo si la tabla es ancha (≥ 980 px); si no, alcanza la sigla junto al número. Un toque abre el panel, doble toque abre la ficha. "Descargar Excel" baja exactamente lo que se ve (con los filtros), con fecha y lote.
  - "Ya estaban todos en ese lote" si nadie cambia; los que ya están en el lote elegido no reciben movimiento.

## 4 · Ficha del animal (`Ficha.dc.html`, computadora `Escritorio-Ficha.dc.html`)

- Encabezado: nombre (o "Identificación 157"), identificación, arete, raza, edad, "Con seña" o "Sin seña", dueño con su sigla.
- Estado grande: "Preñada · pare aprox. 12 ene", "Vacía hace 5 meses", "Al pie de la 157", etc.
- Datos clave en tarjetas: partos (vacas), último peso con fecha, madre (identificación, toca para abrir su ficha), padre si se sabe.
- **Su historia:** lista de eventos del más nuevo al más viejo, con punto de color por tipo, título, detalle y fecha. Eventos anulados se ven tachados.
- Botones **+ Anotar algo** (abre Anotar con este animal ya elegido), **Cambiar de lote** (elige el lote nuevo; crea un evento `movimiento`, así queda en su historia "Pasó al Lote 3 · 19 dic") y **Editar datos** (número de la identificación, nombre, arete, raza, seña; cada cambio queda en el historial).
- "Lo que costó" se muestra solo al rol Dueño y en la fase 1 dice "Pronto".

- Cómo quedó (Parte 7):
  - Sin foto todavía: el cuadro grande muestra el número y la sigla con el color del tipo.
  - Tarjetas: Partos (solo vacas y vaquillas), Peso, Madre (toca para abrir su ficha) y Lote; en computadora, también la fecha del peso y el padre.
  - En el celular se ven las 5 líneas más nuevas de "Su historia" y "Ver toda la historia (N)". Al final va cómo llegó: "Nació · Hijo de la 157" o "Se cargó en Muuva".
  - Computadora: "Sus crías" en una tabla (toca para abrir). "Peso en el año" del boceto queda para la parte de pesajes.
  - "Anotar algo" abre `/anotar?animal=<id>` (la Parte 10 lo usa). "Lo que costó" solo para el Dueño, con "Pronto".
  - "Editar datos": nombre, arete, raza y seña (Sí / No / No sé); los campos vacíos se borran y cada cambio queda en `cambios`.
  - Después (Parte 8): también el **número de la identificación**, para ponérselo a un ternero cuando lo marcan. Avisa si está repetido y no deja dejar sin número a un animal que no se registró como cría.

## 5 · Agregar animal (`AgregarAnimal.dc.html`, computadora `Escritorio-AgregarAnimal.dc.html`)

- **Sacar foto** (opcional).
- **Identificación de fierro \*** (número; **opcional solo para Ternero/Ternera**, ver abajo) y la **sigla del dueño** en botones (EZ, CZ, LZ…). Si la finca tiene una sola marca, va elegida y no se muestra.
- **¿Qué es? \*** Vaca · Vaquilla · Ternero (con "macho o hembra") · Toro · Torete. Cada uno con su punto de color.
- **Nombre** (si quiere, como "Pinta"), **Arete** (si tiene), **Su madre** (identificación; busca entre las vacas de la finca), **¿Tiene seña?** Sí / No.
- **+ Raza, edad, peso y lote** (abre campos opcionales): raza, fecha de nacimiento **o** edad aproximada ("unos 3 años"), peso, lote.
- Si es Ternero y se elige madre, el dueño se completa solo: "Igual que su madre · Ernesto".
- Texto de ayuda: "Solo lo que tiene * es obligatorio. Lo demás lo puedes completar después."
- Botones: **Guardar animal** (celular); **Guardar** y **Guardar y agregar otro** (computadora).
- **Terneros sin número:** muchos terneros se marcan recién al destete. Si es Ternero o Ternera, el número puede quedar vacío: en las listas se muestra "—" en el cuadro de identificación (como en la captura de Animales) y se nombra "Ternero de la 157" (el número de la madre). Cuando lo marcan, se le pone el número con **Editar datos**. Al destetar, la app pregunta "¿Ya tiene número?" y avisa en Inicio si hay terneros destetados sin número.
- Valida: identificación repetida en la finca (sigla + número) → "Ya hay un animal con la identificación EZ 157. ¿Es el mismo?".
- Computadora: a la derecha, cuadro "¿Tienes muchos animales? Arrastra tu Excel aquí".

- Cómo quedó (Parte 8):
  - La identificación repetida se avisa mientras se escribe, con "Ver su ficha"; no deja guardar.
  - El número es obligatorio salvo para Ternero; al elegir Ternero dice "Si todavía no tiene número, déjalo vacío." y pregunta macho o hembra.
  - "Su madre" busca entre las vacas y vaquillas de la finca (número, arete o nombre). Si es Ternero, el dueño se completa con el de la madre ("Igual que su madre · Ernesto") y se puede cambiar. También toma el lote y la raza de la madre si no se eligen otros.
  - Si el ternero tiene madre y fecha de nacimiento exacta, se anota además el parto en la madre: así queda "Parió" en su historia y su estado se pone al día. Sin fecha, la madre lo muestra como "Su cría".
  - Sin parto doble: si la madre ya tiene un parto anotado a 15 días o menos de esa fecha, no se anota otro; la cría se une a ese parto (como los eventos no se editan, ese parto se anula con el motivo "Se le unió la cría agregada" y se anota igual con la cría). Si ese parto ya tiene su cría (mellizos) o la cría nació muerta, no se toca y la nueva sale como "Su cría".
  - Nombre (opcional) debajo de la identificación, en celular y computadora.
  - La foto se achica en el celular (1200 px y una miniatura de 300 px) y se guarda en la base local, para que también ande en la web; queda en `fotos_por_subir` para la sincronización.
  - Edad aproximada en años o meses (se toca "años" para cambiar). El peso deja un pesaje con la fecha de hoy. Opcionales también: lote y padre (busca toros; si no está, texto libre).
  - Celular: también "Guardar y agregar otro" (debajo de "Guardar animal"). Guardar lleva a la ficha nueva; "Guardar y agregar otro" deja la sigla y el tipo y avisa "Se guardó EZ 245.".
  - Computadora: los 5 tipos (con Torete) y "Edad aproximada" en la grilla de opcionales; "Varios desde Excel", el cuadro de Excel y "Descargar planilla de ejemplo" llevan a Cargar desde Excel (Parte 9). Arrastrar el archivo llega en la Parte 9.

## 6 · Cargar desde Excel

Ver `07-importar-excel.md`. Pasos: elegir archivo → emparejar columnas → vista previa con problemas marcados → **Cargar N animales**.

Cómo quedó (Parte 9; no hay boceto, sigue el estilo de Agregar animal):
- **¿Qué tienes?** dos opciones grandes: "Una planilla de Excel" (.xlsx o .csv) y "Una copia de Toborochi" (.zip). Abajo, "Bajar plantilla". Nada se guarda hasta tocar Cargar.
- **Planilla:** si hay varias hojas, chips para elegir. "¿Qué es cada columna?": cada título de la planilla con un ejemplo → el dato de Muuva (o "No cargar"); se cambia tocando la fila.
- **Vista previa de planilla:** tres cifras (Entran · Quedan afuera · Para revisar), aviso de fechas día/mes, "Dueños y siglas" (la sigla se toca para cambiarla), filtros "Para revisar" / "Todas" y una tarjeta por fila con sus problemas (🔴 "No entra", 🟠 "Revisar") y sus celdas: tocar una celda abre un cuadro para corregirla y la revisión se rehace al instante.
- **Vista previa de Toborochi:** "Lo que se va a cargar" en cifras (animales, pesajes, partos, tactos, servicios, vacunas, tratamientos, malparió, ventas, bajas, notas, fotos), el cambio de edad de destete, "Dueños y siglas" con interruptor "Tiene fierro", "Para revisar" agrupado por tipo (se abre y se cierra; la identificación rara tiene "Corregir") y "No se carga". En computadora, dueños a la izquierda y revisar a la derecha.
- **Cargando:** barra con "Preparando las fotos · 120 de 245" y después "Guardando todo junto…".
- **Listo:** "Se cargaron N animales, N eventos, N fotos." Para Toborochi, el cuadro **Muuva y Toborochi** (Toborochi · Muuva · ✓ o ⓘ, con la explicación de cada diferencia). Botones "Ver mis animales", "Bajar los que quedaron afuera" (planilla) y "Cargar otro archivo".
- Pendiente: arrastrar y soltar el archivo en computadora.

## 7 · Anotar rápido (`Anotar.dc.html`, computadora `Escritorio-Anotar.dc.html`)

Arriba "¿Qué pasó?" con una cuadrícula de mosaicos grandes (86 px de alto), cada uno con su color:

| Mosaico | Fondo / tinta | Abre |
|---|---|---|
| Parió | `#FCE7EF` / `#B83267` | ¿Qué vaca? · ¿Cuándo? · ¿El ternero es… Macho / Hembra? · arete y peso al nacer opcionales |
| Destete | `#FFF6D6` / `#9A6B00` | ¿Qué terneros? (uno o varios, o "todos los de [edad]") · peso al destete opcional |
| Vacuna | `#E6F4EA` / `#226B40` | ¿Qué vacuna? · ¿A quién? (un animal, un lote o varios) · próxima dosis opcional |
| Tratamiento | `#FDE8E6` / `#B3261E` | ¿Qué tiene y qué le pusiste? · animal |
| Pesaje | `#E0F3F7` / `#16788F` | Animal · peso en kg |
| Preñez | `#EFE9FB` / `#7048C2` | Vaca · Preñada / Vacía · meses de preñez si se sabe · quién revisó |
| Compra | `#E4EEFA` / `#1F6FB2` | Animales que llegaron (abre Agregar animal en modo varios) · precio solo para Dueño |
| Venta | `#FFF0DC` / `#C26A00` | Animales · peso · comprador · precio solo para Dueño |
| Murió / se perdió | `#EEEEF1` / `#5A5A60` | Animal · causa (Enfermedad, Parto, No aparece, Víbora o accidente, Robo, Otra) · foto opcional |

Reglas comunes:
- **¿Cuándo?** viene con **Hoy** elegido; también Ayer y "Otro día" (calendario). Nunca permite fechas futuras salvo para programar una vacuna.
- Elegir animal: buscador por identificación, arete o nombre; muestra los últimos usados.
- Debajo del formulario, una línea dice qué va a pasar: "Se crea su ficha solita, unida a la madre." / "Sale del stock." / "Suma a los kilos destetados por vaca."
- **Guardar** cierra, muestra un aviso abajo "Parto guardado · Deshacer" durante 5 segundos (deshacer = evento de anulación) y vuelve a donde estaba.
- Sin señal, el aviso dice "Guardado en el celular. Se sube cuando haya señal."
- Computadora: los mosaicos a la izquierda y el formulario a la derecha; casilla "Anotar a todo un lote".

Cómo quedó (Parte 10):
- **Parió** viene elegido. Un parto son 3 toques después de escribir el número: la vaca, Macho/Hembra y Guardar. En celular, arete, peso al nacer y nota quedan bajo "+ Arete, peso al nacer y nota"; en computadora se ven siempre. La nota va como evento `nota` con el mismo `grupo_id` del parto.
- **Elegir animal:** el buscador (identificación, arete o nombre) muestra solo los que sirven para ese mosaico. Parto y preñez: vacas y vaquillas. Destete: crías sin destete, con el atajo "Todos los de N meses o más". El resto: cualquiera en la finca. Debajo salen los **últimos usados**, que duran mientras la app está abierta. Destete, vacuna y venta aceptan varios.
- **Todo un lote:** en celular es un botón en Destete, Vacuna, Tratamiento y Venta; en computadora es la casilla "Anotar a todo un lote" de arriba. Se anota a los del lote que sirvan, un evento por animal con el mismo `grupo_id`.
- **Venta de varios:** el peso y el precio se escriben en total y se reparten por el último peso de cada uno, o en partes iguales si falta alguno. El precio solo lo ve el dueño.
- **Compra:** pide a quién y cuándo, y "Cargar los animales comprados" abre Agregar animal en modo compra. Cada animal entra con origen `comprado` en esa fecha, con su `compra` (vendedor y kilos) y su precio (solo el dueño), y todos con el mismo `grupo_id`.
- **Murió:** causas en botones grandes, foto opcional y nota. Con "No aparece" sale el recuadro ámbar de los días.
- **Deshacer** anula juntos todos los eventos recién guardados (ver "Lo que se deshizo" en `04-reglas.md` §3).
- **Pendiente:** el lector de caravana/QR del boceto (el botón junto a "¿Qué vaca?"), "Pesar un lote entero en la manga" y la ubicación de la baja (Parte 15 o fase 2).

## Lo que muestran las capturas y NO va en la fase 1

Las capturas son de la app completa. En la fase 1 se dejan **fuera** o con la etiqueta **"Pronto"**:
- Bienvenida: "Pasando por la manga" (con "Pronto", no elegible).
- Inicio: avisos de depósito ("Queda sal para 5 días", "Quedan 8 dosis de antiparasitario"); solo van los avisos de la sección 7 de `04-reglas.md`.
- Panel de computadora: el botón "Tareas del equipo" (fase 2), y "Lo que entró / Lo que se gastó" (plata, fase 3).
- "Marcar hecho" en los avisos: **no va**, porque los avisos se calculan solos. En su lugar cada aviso tiene un botón de acción (**Anotar**, **Ver**): el aviso desaparece cuando se anota lo que corresponde.
- Ficha: "Lo que costó" (fase 3, con "Pronto").

## 8 · Ajustes mínimos de la fase 1 (`Ajustes.dc.html`)

Solo: nombre de la finca, marcas y dueños (agregar sigla + nombre), **Lotes** (ver abajo), **edad de destete** (meses), **Letra grande** (sí/no), **Equipo**: invitar por correo con rol, y cerrar sesión. El resto aparece con "Pronto".

### Lotes (Ajustes → Lotes y potreros)

- Lista de lotes con cuántos animales tiene cada uno ("Lote 2 · 48 animales").
- **+ Lote**: nombre (obligatorio) y para qué es, opcional (cría, recría, engorde, toros, vacas secas).
- Tocar un lote: **cambiarle el nombre**, ver sus animales (abre Mis animales filtrado por ese lote) y **Mover a todos** a otro lote.
- **Archivar** un lote solo si está vacío; si tiene animales, pide moverlos primero. No se borra: deja de aparecer en las listas, y la historia de los animales sigue diciendo por dónde pasaron.
- Dueño y capataz pueden crear, renombrar y mover; el peón solo ve.
- Los potreros (campos con hectáreas y rotación) son de la fase 3; en la fase 1 el lote es solo un grupo de animales.

Cómo quedó (Parte 13):

- Se entra por el engranaje de Inicio (celular) o tocando el nombre de la finca en la barra lateral (computadora). Cada fila lleva su ícono de color, como el boceto.
- **MI FINCA**: nombre (lo cambia el dueño), **Marcas y dueños** (sigla de hasta 4 letras o números, nombre del dueño e interruptor "Tiene fierro"; sigla repetida no), **Lotes y potreros** (como arriba; "Mover a todos" anota un movimiento por animal), **Categorías y edades** (edad de destete y edad adulta con − y +, y "Cómo les dicen en la finca": cada finca puede cambiar el nombre que se ve de cada categoría, por ejemplo Vaquilla → Vaquillona; las reglas no cambian, y el nombre nuevo se ve en Mis animales, la ficha, Anotar, el Excel, Inicio y Resumen) y **Equipo y permisos**.
- **Equipo**: cada persona con su rol; al tocarla, qué puede hacer y, para el dueño, "Quitar acceso" (nunca a sí mismo ni al último dueño). A quien se lo quitan, la próxima vez que Muuva tenga señal se le borra lo guardado, se le cierra la sesión y Entrar le explica por qué. "Invitar a alguien": correo y rol (Dueño, Capataz, Peón, Veterinario), con lo que puede hacer cada uno. Las invitaciones sin aceptar se pueden retirar. Invitar, retirar y quitar acceso necesitan internet; sin señal lo dice.
- **PARA LEER MEJOR**: Letra grande (queda guardada en el celular).
- **DATOS**: **Lo guardado** (antes se abría desde el estado de guardado; ahora vive acá y vuelve a Ajustes), con "Subir fotos solo con wifi" y "Cosas que no se pudieron subir". Cuando el servidor rechaza un animal porque ya había otro con esa marca y número, la tarjeta tiene **Es el mismo** (se unen en uno con toda su historia, y queda una nota) y **Es otro** (pide la identificación nueva y vuelve a subir). Papeles y Excel dicen "Pronto".
- **AVISOS**: Recordatorios y WhatsApp, "Pronto".
- **Cerrar sesión**: si queda algo sin subir, avisa y ofrece "Subir primero" o "Salir igual".
- Dueño y capataz cambian marcas y lotes; el dueño, la finca, las edades, los nombres y el equipo; el peón y el veterinario solo ven.
- Fuera de la fase 1 (el boceto de Equipo las muestra): tareas, jornales y permisos sueltos por persona.
