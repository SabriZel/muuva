# 07 · Cargar animales desde Excel

La finca ya tiene datos en Excel.

> Pedido del dueño (ver `08-finca.md`): en la app se dice **Identificación de fierro**, no "Marca de fierro". La vista previa, los avisos y la plantilla usan "Identificación"; al leer planillas se siguen reconociendo los títulos viejos ("marca", "marca fierro"). La carga tiene que ser **a prueba de planillas desordenadas** y mostrar todo antes de guardar.

> Pendiente de la fase 0: revisar el Excel real de la finca y ajustar esta guía a sus columnas. Agrega aquí una sección "Columnas de la finca" cuando se conozcan.

## Pasos en la app

1. **Elegir archivo** (`.xlsx` o `.csv`). En computadora también arrastrar y soltar.
2. **Elegir la hoja** si hay varias. Detectar la fila de títulos (la primera fila con al menos 3 celdas de texto).
3. **Emparejar columnas.** La app adivina por el nombre del título y la persona confirma o cambia con listas desplegables:

| Dato de Muuva | Títulos que se reconocen (sin tildes ni mayúsculas) | Obligatorio |
|---|---|---|
| Número de la identificación | numero, nro, n°, identificacion, marca, caravana | Sí, salvo terneros/as (pueden venir sin número) |
| Sigla de la identificación | sigla, identificacion fierro, marca fierro, fierro, dueño, propietario | Si hay varias siglas (dueños) |
| Categoría | categoria, tipo, clase | Sí (o deducible del sexo y la edad) |
| Sexo | sexo, s, m/h | Si no sale de la categoría |
| Arete | arete, caravana, tag, chapa | No |
| Nombre | nombre | No |
| Fecha de nacimiento | nacimiento, fecha nac, f. nac | No |
| Edad | edad, años, meses | No (se usa si no hay fecha) |
| Raza | raza | No |
| Madre | madre, mama, nro madre | No |
| Lote | lote, grupo, potrero | No |
| Seña | seña, sena, señal, oreja | No |
| Peso | peso, kg | No (se guarda como pesaje con la fecha de carga) |
| Estado reproductivo | preñada, estado, tacto | No (se guarda como evento `prenez`) |

4. **Vista previa:** tabla con todas las filas y una columna "Revisar" con lo que encontró:
   - 🔴 **No se puede cargar:** falta el número (en un animal que no es ternero/a); categoría que no se entiende.
   - 🟠 **Revisar:** identificación repetida (sigla + número) (dentro del archivo o con lo que ya hay); la madre no existe en el archivo ni en la finca (se carga sin madre); fecha mal escrita; seña que no es sí/no.
   - Cada problema se puede arreglar en la misma tabla tocando la celda.
5. Botón **Cargar N animales** (los rojos quedan afuera y se pueden bajar como Excel para corregir).
6. Resultado: "Se cargaron 223 animales. 2 quedaron afuera." con botón **Ver los que quedaron afuera**.

## Reglas de limpieza

- Quitar espacios al principio y al final; mayúsculas en siglas (`ez` → `EZ`).
- Números: `"0457"` se guarda como texto para no perder los ceros.
- Fechas: aceptar `dd/mm/aaaa`, `dd-mm-aa`, `aaaa-mm-dd` y el número de serie de Excel. Si el día es mayor que 12 se resuelve solo; si es ambiguo (03/04/2020) se asume **día/mes** (Bolivia) y se avisa una vez.
- Edad: "3", "3 años", "18 meses", "3a" → fecha de nacimiento aproximada (`nacimiento_aproximado = true`).
- Categorías: vaca, vaquilla, vaquillona → vaquilla; ternero, ternera, becerro → ternero/a; torete, torillo, novillo, toro. Lo que no se reconoce va a 🔴.
- Seña: sí, si, s, x, 1, true → sí; no, n, 0, vacío → no.
- La madre se busca por **sigla + número** o solo **número** si la finca tiene una sola sigla. Se carga en dos pasadas: primero todos los animales, después las madres.
- Todo se guarda como animales con `origen = 'cargado'` y `fecha_registro = hoy`, más los eventos de peso y preñez que traiga. Todo en **una transacción**: o entra todo lo marcado o nada.

## Plantilla

La app ofrece **Bajar plantilla** (un `.xlsx` con las columnas de arriba, con los títulos "Identificación" y "Sigla de la identificación", y dos filas de ejemplo) para quien quiera ordenar su planilla antes.
