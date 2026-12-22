# 08 · La finca

Lo propio de la finca para la que se hace Muuva: cómo trabajan y lo que piden. Si algo de aquí choca con otro documento, manda esto.

## Pedidos

### Decir "Identificación de fierro", no "Marca de fierro" · 22 dic 2026

- **Quién lo pidió:** el dueño de la finca.
- **Qué:** en toda la app se dice **Identificación de fierro** donde antes decía "Marca de fierro", y "identificación" donde "marca" nombraba lo que lleva el animal (sigla + número, como EZ 157).
- **Dónde:** Agregar animal, Editar datos, ficha ("Identificación 157"), lista y tabla (columna "Identificación"), filtros ("Identificación EZ · Ernesto · 205"), buscador, aviso de repetido ("Ya hay un animal con la identificación EZ 157. ¿Es el mismo?"), descarga de Excel, y la carga y plantilla de Excel (`07-importar-excel.md`). Cuando se hagan Ajustes y las demás pantallas, siguen la misma palabra.
- **Lo que no cambia:** los nombres internos del código y de la base (`marca`, `marca_id`, `Marca`, tabla `marcas`). Al leer planillas de Excel se siguen reconociendo los títulos viejos ("marca", "marca fierro").
- **Hecho en:** Parte 8.

## Cómo trabaja la finca (aclaraciones del dueño · 22 dic 2026)

Para cargar sus datos desde Toborochi (`07-importar-excel.md`). Los nombres van como Dueño A… Dueño E.

- **El número del animal es la Identificación de fierro.** Dueño + número no se repite.
- **Dueños:** cinco (Dueño A a Dueño E). Solo tres tienen fierro propio (A, B y C); los otros dos son dueños de animales sin fierro (en Muuva, marcas "sin fierro"). Uno de ellos se llama "Doctor" en Toborochi: es un dueño, no el veterinario.
- **Siglas:** por ahora la inicial de cada dueño con fierro, y dos letras para los sin fierro. Se cambian en Ajustes cuando el dueño confirme las siglas reales.
- **Lotes:** la finca tiene tres grupos (el hato, los terneros y los animales de un dueño). Son lotes de Muuva y se tienen que poder editar.
- **"Marca" (SI/NO) en Toborochi** dice si el animal ya tiene puesto el fierro de su dueño. En Muuva es **Fierro puesto** (sí / no / no sé).
- **A los terneros no se los marca con fierro**, solo llevan arete. Todo ternero entra con "Fierro puesto: No" y sin identificación de fierro (su número va al arete). La identificación y "Fierro puesto: Sí" se ponen cuando lo marcan, más grande. Los terneros que en Toborochi dicen "Marca: SI" probablemente son un error: entran con "No" y se muestran en la vista previa para revisarlos. Inicio avisa "N animales destetados sin fierro" (`04-reglas.md` §7).
- **Destete:** a los 6 meses (ajuste de la finca).
- **Estado "Servida":** la finca usa este estado (servicio hecho y todavía sin tacto). Se agregó a las reglas (`04-reglas.md` §4).
- **Vacunas que no son vacunas:** en Toborochi se anotaron como vacuna una ecografía y dos tratamientos (una infección y una empachera); las desparasitaciones también eran tratamientos. Se traducen así.
- **Un adulto con identificación "0":** el dueño la corrige (en la vista previa o en Editar datos).
- **No se cargan:** proveedores, tareas, plan sanitario, pastos ni la lista de venta de una fecha.
