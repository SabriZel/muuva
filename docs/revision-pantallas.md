# Revisión de pantallas · Parte 15 · 31 dic 2026

Capturas de la app con la finca de ejemplo, comparadas con `docs/boceto/capturas/`. Tamaños: 360 px, 360 px con Letra grande, 390 px y 1440 px. Se sacan solas en GitHub (`.github/workflows/capturas.yml`) en cada push a una rama `parte/**`.

| Pantalla | Revisada | Qué se arregló |
|---|---|---|
| Entrar, código y Bienvenida | [x] | Nada |
| Inicio y Resumen | [x] | Avisos de un solo animal en singular |
| Mis animales | [x] | Texto del buscador, columnas de la tabla en computadora, botón "Mover a otro lote" |
| Ficha y Editar datos | [x] | "Madre" y "Lo que costó" no entraban a 360 px |
| Agregar animal | [x] | Orden de dueños, asterisco en rojo, "Elige tu archivo de Excel" |
| Cargar desde Excel | [x] | Columnas con Letra grande, resumen final y botones |
| Anotar (los 9 mosaicos) | [x] | Causas de baja con Letra grande, ayudas cortadas |
| Lo guardado y primera carga | [x] | Nada |
| Ajustes, Equipo, Marcas, Lotes, Categorías | [x] | Categorías con Letra grande, texto de Invitar |

Avisos de abajo en computadora: ya no cruzan toda la pantalla.

## Lo demás de la Parte 15

- [x] La web abre sin señal (Chrome y el motor de Safari en GitHub; probado en un iPhone 14).
- [x] `docs/guia-de-uso.md`.
- [x] `flutter analyze` y `flutter test` en verde en GitHub.
- [x] En el iPhone, en modo avión: anotar, cerrar, abrir y ver que sigue (31 dic 2026).
- [x] Con señal, lo anotado en el iPhone sube solo: un animal y un pesaje llegaron a `muuva-prueba` en segundos (31 dic 2026).
- [ ] Lo anotado en modo avión en el iPhone sube al volver la señal y aparece en la computadora.
- [ ] Arranque y desplazamiento en modo profile en un Android de gama baja (falta conseguir el celular).
- [ ] Instalar el APK en un Android de verdad.

## Queda igual, a propósito

- "Guardado en este celular" también se lee en computadora.
- Arrastrar el Excel en computadora todavía no se puede.
