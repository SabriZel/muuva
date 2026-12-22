# 07 · Cargar animales desde Excel

La finca ya tiene datos en Excel.

> Pedido del dueño (ver `08-finca.md`): en la app se dice **Identificación de fierro**, no "Marca de fierro". La vista previa, los avisos y la plantilla usan "Identificación"; al leer planillas se siguen reconociendo los títulos viejos ("marca", "marca fierro"). La carga tiene que ser **a prueba de planillas desordenadas** y mostrar todo antes de guardar.

> Hay dos formas de cargar: **una planilla cualquiera** (lo de abajo) y **una copia de Toborochi** (la app que usaba la finca; ver "Cargar desde Toborochi" al final). La finca carga desde la copia de Toborochi; su Excel sirve para comparar.

## Pasos en la app

1. **Elegir archivo** (`.xlsx` o `.csv`). En computadora también arrastrar y soltar.
2. **Elegir la hoja** si hay varias. Detectar la fila de títulos (la primera fila con al menos 3 celdas de texto).
3. **Emparejar columnas.** La app adivina por el nombre del título y la persona confirma o cambia con listas desplegables:

| Dato de Muuva | Títulos que se reconocen (sin tildes ni mayúsculas) | Obligatorio |
|---|---|---|
| Identificación de fierro | identificacion de fierro, identificacion, numero, nro, n°, marca, caravana (si no hay ninguna, se usa la columna "arete") | Sí, salvo terneros/as |
| Sigla de la identificación | sigla, dueño, propietario, identificacion fierro, marca fierro, fierro | Si hay varias siglas (dueños) |
| Categoría | categoria, que es, tipo, clase | Sí |
| Sexo | sexo, s, m/h | Si no sale de la categoría |
| Arete | arete, caravana, tag, chapa | No |
| Nombre | nombre | No |
| Fecha de nacimiento | nacimiento, fecha nac, f. nac | No |
| Edad | edad, años, meses | No (se usa si no hay fecha) |
| Raza | raza | No |
| Madre | madre, mama, nro madre | No |
| Lote | lote, grupo, serie, potrero | No |
| Seña | seña, sena, señal, oreja | No |
| Fierro puesto | fierro puesto, marcado, con fierro (y una columna "marca" que solo dice sí/no) | No |
| Peso | peso, ultimo peso, kg, kilos | No (se guarda como pesaje con la fecha del peso o la de carga) |
| Fecha del peso | fecha del peso, fecha de pesaje, pesado el | No |
| Estado reproductivo | preñada, estado, tacto | No (se guarda como evento `prenez`) |

4. **Vista previa:** tabla con todas las filas y una columna "Revisar" con lo que encontró:
   - 🔴 **No se puede cargar:** falta la identificación (en un animal que no es ternero/a); falta la sigla si hay varias; categoría que no se entiende o que no va con el sexo; **identificación repetida** (sigla + número, en el archivo o con lo que ya hay: la base no deja dos iguales).
   - 🟠 **Revisar:** la madre no existe en el archivo ni en la finca (se carga sin madre); fecha o edad mal escrita; seña que no es sí/no.
   - Cada problema se puede arreglar en la misma tabla tocando la celda.
5. Botón **Cargar N animales** (los rojos quedan afuera y se pueden bajar como Excel para corregir).
6. Resultado: "Se cargaron 223 animales. 2 quedaron afuera." con botón **Ver los que quedaron afuera**.

## Reglas de limpieza

- Quitar espacios al principio y al final; mayúsculas en siglas (`ez` → `EZ`).
- Números: `"0457"` se guarda como texto para no perder los ceros.
- Fechas: aceptar `dd/mm/aaaa`, `dd-mm-aa`, `aaaa-mm-dd` y el número de serie de Excel. Si el día es mayor que 12 se resuelve solo; si es ambiguo (03/04/2020) se asume **día/mes** (Bolivia) y se avisa una vez.
- Edad: "3", "3 años", "18 meses", "3a", "13-24" (meses), "<12", "más de 3 años", "1 a 2 años" → fecha de nacimiento aproximada (`nacimiento_aproximado = true`).
- Categorías: vaca; vaquilla, vaquillona, tambera → vaquilla; ternero, ternera, becerro → ternero/a; torete, torillo → torete; novillo; toro. Lo que no se reconoce va a 🔴.
- **Terneros:** no se marcan con fierro. Si traen número en la columna de la identificación, ese número va al **arete** y entran con "Fierro puesto: No".
- Seña: sí, si, s, x, 1, true → sí; no, n, 0, vacío → no.
- La madre se busca por **sigla + número**, o solo por **número** si la finca tiene una sola sigla o si ese número es de una sola hembra (o de una sola del mismo dueño que la cría).
- Si la columna de la sigla trae nombres ("DUEÑO A") en vez de siglas, cada nombre es un dueño: se propone su inicial como sigla y se cambia en la vista previa. Se carga en dos pasadas: primero todos los animales, después las madres.
- Todo se guarda como animales con `origen = 'cargado'` y `fecha_registro = hoy`, más los eventos de peso y preñez que traiga. Todo en **una transacción**: o entra todo lo marcado o nada.

## Plantilla

La app ofrece **Bajar plantilla** (un `.xlsx` con las columnas de arriba, con los títulos "Identificación de fierro", "Sigla de la identificación" y "Fierro puesto", y dos filas de ejemplo inventadas) para quien quiera ordenar su planilla antes.

Para leer `.xlsx` Muuva usa un lector propio (`data/carga/leer_xlsx.dart`): el paquete `excel` no abre archivos guardados por otros programas. El paquete se sigue usando para escribir.

Pruebas: `app/test/fixtures/` tiene tres planillas inventadas (limpia, desordenada, con errores) y `test/data/carga_test.dart` las carga.

## Cargar desde Toborochi

La copia de Toborochi es un `.zip` con `datos.json` (filas `{c, i, d}`: colección, id y datos) y `fotos/<id>.jpg`. **No cambiamos Muuva para parecerse a Toborochi: traducimos los datos a Muuva, y tienen que cuadrar.** La traducción está en `domain/carga/toborochi.dart` y sus pruebas usan una copia inventada.

### Animales

| Toborochi | Muuva |
|---|---|
| `dueno` (nombre) | Una **marca** por dueño. Sigla: la inicial; si el dueño no tiene fierro propio, dos letras ("Doctor" → DR). Se cambia en la vista previa, y después en Ajustes. Si la sigla ya es una marca de la finca, se usa esa. |
| (dueño sin fierro) | `marcas.con_fierro = false`. Toborochi no lo dice: el interruptor "Tiene fierro" viene **encendido solo si al menos 2 animales grandes del dueño dicen "Marca: SI" y son más de la mitad** de los suyos con ese dato; si no, viene apagado (un animal suelto marcado puede ser un error o un fierro ajeno). Se puede cambiar en la vista previa. |
| `serie` | **Lote** (si ya hay uno con ese nombre, se usa). |
| `cat` | VACA → vaca · TAMBERA → vaquilla · TORILLO → torete · TORO → toro · NOVILLO → novillo · TERNERO → ternero o ternera según el sexo. Si el sexo no va con la categoría, manda la categoría (🟠). |
| `arete` de un adulto | **Identificación de fierro** (sigla + número único). Repetida → 🔴; "0" → 🟠 para corregirla en la vista previa. |
| `arete` de un ternero | **Arete** (sin identificación de fierro). |
| `areteN` | Arete del adulto. |
| `marca` SI / NO / vacío | **Fierro puesto** sí / no / no se sabe. Terneros: siempre "No" (no se marcan); si Toborochi dice "SI" → 🟠 "Ternero con fierro". |
| `sena` | Seña. |
| `nac` | Fecha de nacimiento exacta (terneros). |
| `edadAprox` + `edadRef` | Nacimiento aproximado: `<12` → 6 meses antes de `edadRef`, `13-24` → 18, `25-36` → 30, `>36` → 48. |
| `madre` | Madre (`origen = nacido`). Si no se encuentra → 🟠. |
| `nombre` | Nombre. |
| `obs`, `areteColor`, `destino`, `areteAnt`, `tieneT`, `areteT` | Una **nota** en la historia ("Arete color …", "Destino: …", "Número anterior: …"). |
| `estado` vendido / muerto, `estadoF`, `estadoNota` | Venta (ver Plata) o **baja** con su causa ("Enfermedad – X" → causa enfermedad, nota X). |
| `edad`, `estado`, `repro`, kilos por día | **No se cargan:** Muuva los calcula. Se usan solo para el informe de comparación. |

`fecha_registro`: la más vieja entre `edadRef` y el primer evento del animal (nunca antes de su nacimiento).

### Eventos

| Toborochi | Muuva |
|---|---|
| `peso` | `pesaje`. Las notas que solo dicen de dónde vino ("Inventario", "Hoja de papel", "Planilla…") no se cargan; las demás, nota. |
| `parto` (`cria`, `sexo`, `vivo`) | `parto` con `cria_id` y `nacio_vivo`. |
| (ternero con madre y nacimiento, sin parto) | Se anota el **parto** de la madre en la fecha de nacimiento. Si la madre tiene un parto sin cría a 15 días o menos, la cría se une a ese (no se duplica). |
| `diagnostico` (Preñada / Vacía) | `prenez`. |
| nota de inventario con "Preñada" en la columna del ternero | `prenez` preñada (sin "revisó": ese campo es para la persona), salvo que ese día ya haya diagnóstico o que haya parido hace 45 días o menos (🟠, queda como nota "Inventario · Ternero al pie: Preñada"). |
| `servicio` y `insem` | `servicio`: inseminación → IATF con la pajuela; monta → toro. La inseminación repetida (mismo animal y día) no se duplica. |
| `vacuna` | `vacuna` solo si el producto es una vacuna de verdad (aftosa, rabia, carbunclo, brucelosis…). **Ecografía** → `prenez` si dice el resultado (más una nota "Ecografía", porque "revisó" es para la persona); si no, nota. Otros (infección, empachera…) → `tratamiento` con ese problema. Cada cambio → 🟠. |
| `desparasitacion` | `tratamiento` con problema "Parásitos", producto, dosis y `dias_retiro`. |
| `tratamiento` | `tratamiento`; su nota es el problema. |
| `aborto` | `aborto` ("Malparió"). |
| `nota` de inventario (`marcada`, `tieneT`, `edadT`, `obs`) | `nota` "Inventario · Ternero al pie: … · Edad del ternero: … · …". No repite lo que Muuva ya guarda en su lugar: "Fierro: SI/NO" está en Fierro puesto (solo queda "Se le puso el fierro" cuando dice "(hoy)") y "Preñada" entra como preñez. |

### Plata

- Cada venta de `movs` es una `venta` por animal con comprador y kilos, más su monto en `eventos_plata` (centavos, detalle "Venta de ganado · N Bs/kg" con el precio por kilo de Toborochi).
- Si una venta tiene varios animales, los kilos y la plata se reparten por el último peso de cada uno (o en partes iguales si alguno no tiene peso), con el mismo `grupo_id` (🟠 para revisar).
- Un animal vendido sin venta en `movs` lleva la venta sin monto (🟠).
- Solo el dueño guarda montos; si carga otro rol, las ventas entran sin monto y se avisa.

### Fotos

Se comprimen como las de Agregar animal (1.200 px y miniatura) y se guardan en `fotos_animal` con su fecha. La más nueva queda como foto del animal. Las que no se pueden leer se cuentan y se avisan.

### Lo que no se carga

Proveedores, tareas, plan sanitario, pastos y las "listas de venta" (`ventas`). La vista previa los nombra con su cantidad. La edad de destete de la configuración sí: pasa a la finca.

### Para revisar (vista previa)

Ternero con fierro, identificación rara ("0"), identificación repetida, madre que no se encuentra, evento que se cambió de tipo, preñez del inventario que no se cargó, venta de varios animales repartida, peso raro (sube más de 2 kg por día, baja más de 1 kg por día, o dos pesos distintos el mismo día). Nada de esto frena la carga salvo lo 🔴.

### Informe después de cargar

"Muuva y Toborochi" pone lado a lado: en el campo, preñadas, servidas, con cría, vacías, malparidas, vendidos, muertos y cuántos animales tienen el mismo último peso. Cada diferencia dice cuántos animales, cuáles y por qué. Las diferencias esperadas son de reglas, no de datos:
- **Con cría:** en Muuva "Con cría al pie" dura 60 días ⚙; Toborochi la muestra hasta el destete. Después de 60 días la vaca queda sin píldora y a los 4 meses sin tacto pasa a Vacía.
- **Vacías:** Toborochi marca "Vacía" a vaquillas sin ningún tacto; Muuva no supone nada sin tacto.
- **Malparidas:** Muuva no tiene ese estado; queda Vacía.
- **Preñadas:** si parió después de que Toborochi la marcó, en Muuva ya sale con cría.
