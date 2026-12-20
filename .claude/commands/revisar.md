---
description: Revisa la última parte hecha contra el boceto y las reglas, sin programar
---
Lee `CLAUDE.md`, `docs/PLAN.md` y los documentos de `docs/contexto/` que tocan la última parte marcada como hecha. Sin cambiar código, revisa:

1. Que cumpla cada punto de "Terminado significa".
2. Que las pantallas tengan los mismos textos, orden, colores y tamaños que las capturas en `docs/boceto/capturas/` (mira las imágenes).
3. Que las reglas de `docs/contexto/04-reglas.md` estén bien aplicadas y tengan pruebas, incluidos los casos raros.
4. Que nada llame a Supabase desde una pantalla y que `domain/` no importe Flutter.
5. Que ningún monto pueda llegar a un rol que no es Dueño.

Dame una lista corta: qué está bien, qué hay que arreglar (con archivo y línea) y qué está en duda. Pregúntame antes de arreglar.
