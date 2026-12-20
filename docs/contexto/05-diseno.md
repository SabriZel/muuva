# 05 · Diseño y marca

La app tiene que sentirse **tranquila, clara y del campo**: fondos claros, mucho aire, verde de marca para lo importante, colores suaves por tipo de evento, letra gruesa y grande. Nada de pantallas llenas de datos chiquitos.

Todo esto va en `app/lib/core/marca/` como `ThemeData` + una clase de tokens (`MuuvaColores`, `MuuvaTexto`, `MuuvaMedidas`). **Ninguna pantalla escribe un color o tamaño a mano**: siempre usa los tokens.

## Marca

- Nombre: **muuva**, en minúsculas. En textos corridos: "Muuva".
- Logotipo: `app/assets/marca/muuva-logo.svg` (dos verdes: "m" y "va" en verde bosque, "uu" en verde pasto). Se usa en Entrar, Bienvenida y la barra lateral de computadora. Nunca se redibuja con una fuente: siempre el SVG (`flutter_svg`).
- Símbolo: `muuva-simbolo.svg` (cabeza de vaca con ojos de píldora). En la barra lateral va blanco sobre un cuadro de 40 px verde bosque con radio 11.
- Ícono de la app: `muuva-icono-app-1024.png` (cabeza blanca asomando sobre degradado verde). Generar los íconos de Android, web y PWA con `flutter_launcher_icons`.
- Manual completo: `docs/marca/manual-de-marca.html`.
- Kit completo (todas las versiones en SVG y PNG, íconos web y favicon): `docs/marca/kit/`. En `app/assets/marca/` están las versiones que usa la app: logotipo, símbolo, horizontal y vertical, en color, negro, blanco y negativo.

## Colores

| Token | Hex | Uso |
|---|---|---|
| `primario` | `#1F5E3A` | Verde bosque. Botones principales, barra activa, enlaces, selección |
| `primarioPresionado` | `#17502D` | Botón principal presionado |
| `acento` | `#6DBA5F` | Verde pasto. Solo marca y detalles de éxito; nunca texto sobre blanco |
| `fondo` | `#F2F2F7` | Fondo de las pantallas |
| `superficie` | `#FFFFFF` | Tarjetas, campos, barras |
| `texto` | `#1C1C1E` | Texto principal |
| `textoSecundario` | `#6C6C70` | Subtítulos, detalles, ayudas |
| `textoTerciario` | `#8E8E93` | Marcadores, deshabilitado |
| `borde` | `#E5E5EA` | Bordes de campos, chips y tarjetas |
| `separador` | `#EEEEF1` | Líneas entre filas |
| `seleccionFondo` | `#EAF5EE` | Opción elegida (con borde `primario` de 2 px) |

Estados (fondo / tinta):

| Estado | Fondo | Tinta | Ejemplos |
|---|---|---|---|
| Bien | `#E6F4EA` | `#226B40` | Preñada, guardado, vacuna |
| Atención | `#FFF3DF` | `#8A4B00` | Por parir, por subir, vence pronto |
| Problema | `#FDE8E6` | `#B3261E` | Vacía, error, tratamiento |
| Información | `#E4EEFA` | `#1F6FB2` | Excel, compra |
| Neutro | `#EBEBF0` | `#3A3A3C` | Al pie, activo |

Colores por tipo de evento: ver la tabla de mosaicos en `02-pantallas.md` (Anotar). Los mismos colores se usan en el punto de la historia de la ficha.

Contraste mínimo 4,5:1 para texto. Nunca se transmite algo **solo** con color: la píldora siempre tiene palabra.

## Letra

- Fuente del sistema (San Francisco en iPhone, Roboto en Android). En **web**, Roboto **empaquetada** en `assets/fuentes/` para que funcione sin internet (Flutter web por defecto la baja de Google).
- Pesos gruesos: la app usa 700 y 800 para casi todo lo que se toca o se lee de un vistazo.

| Token | Tamaño / peso | Uso |
|---|---|---|
| `titulo` | 30 / 800, interlineado 1,15, espaciado −0,02 em | Título de pantalla ("Buenos días", "Mis animales") |
| `numeroGrande` | 30 / 800 | Contadores de Inicio |
| `subtitulo` | 21 / 800 | Títulos de sección |
| `tarjetaTitulo` | 18 / 800 | Título de tarjeta o fila |
| `cuerpo` | 16 / 500 | Texto normal. **Nunca menos de 16 en lo que hay que leer** |
| `etiqueta` | 15 / 700 | Etiquetas de campo, chips |
| `detalle` | 14 / 600 | Detalles bajo un título, píldoras (800) |
| `minimo` | 13 / 700 | Solo fechas y textos de barra de abajo. Subtítulos de opciones: 14 como mínimo |

**Letra grande** (Ajustes): multiplica todo por 1,3. Además se respeta el tamaño de letra del teléfono. Las pantallas deben aguantar ambos sin cortar textos (usar `Wrap`, `Flexible`, filas que crecen).

## Medidas

- Espacios: 4, 8, 12, 16, 20, 24, 32. Margen de pantalla en celular: **20**. En computadora: 32.
- Radios: campos y chips 14 · botones y filas 16 · tarjetas 18 · mosaicos de Anotar 18 · píldoras 12.
- Alto mínimo de lo que se toca: **48**. Botón principal: **56**. Mosaicos de Anotar: **86**. Filas de lista: **60**.
- Sombra: casi nada. Tarjetas sin sombra sobre `fondo`, o `0 1px 3px rgba(0,0,0,0.12)` si flotan.

## Componentes base (`core/widgets/`)

- `BotonPrincipal` (verde, 56 px, texto 18/700 blanco, ancho completo en celular), `BotonSecundario` (blanco con borde), `BotonTexto`.
- `OpcionGrande` (fila de 60 px con ícono en cuadro de color, título y subtítulo; elegida = `seleccionFondo` + borde verde 2 px). Es la de la Bienvenida.
- `ChipMuuva` (44 px, radio 22; activo = verde lleno con texto blanco).
- `Pildora` de estado (fondo + tinta de la tabla de estados).
- `CuadroMarca` (sigla + número, como "EZ 157"), presente en filas y fichas.
- `Campo` (50 px, etiqueta arriba 15/700, `*` si es obligatorio, ayuda abajo en `textoSecundario`).
- `Mosaico` de Anotar (86 px, fondo de color, ícono y palabra en la tinta).
- `TarjetaAviso` de Inicio (ícono, título, detalle, flecha).
- `EstadoGuardado` ("Todo guardado", "3 por subir", "Sin señal").
- `Vacio` (símbolo de Muuva en gris claro + frase + botón).
- `BarraAbajo` (4 botones iguales; el activo en verde) y `BarraLateral` (220 px, fondo blanco translúcido, logo arriba).

Íconos: trazo redondeado de 2,2 a 2,8 px, estilo Lucide (`lucide_icons_flutter`). Los del boceto ya son de ese estilo.

## Movimiento

- Al presionar: escala 0,97 durante 120 ms. Respuesta inmediata al tocar, no al soltar.
- Cambios de pantalla: deslizar suave (el estándar de cada plataforma).
- Respetar "reducir movimiento" del teléfono: sin escalas ni deslizamientos, solo fundidos cortos.

## Textos

- Español de Bolivia, tuteo, frases cortas. Palabras del campo: "Anotar", "Parió", "Se perdió", "Por parir", "Al pie", "Destete", "Lote", "Potrero", "Manga".
- Nunca: "registro", "entidad", "sincronizar datos", "error 500", "usuario no autorizado". En su lugar: "Se guardó", "No se pudo subir. Se intenta de nuevo solo.", "Esta parte la ve solo el dueño."
- Plata siempre "Bs 1.250". Fechas "19 dic". Pesos "420 kg".
