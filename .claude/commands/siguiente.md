---
description: Toma la siguiente parte sin hacer del plan y la programa
---
1. Lee `CLAUDE.md`, `docs/PLAN.md` y `docs/PLAN-fase-2.md`.
2. Busca la **primera parte sin marcar** (`- [ ]`) de la Fase 1. Si la usuaria pidió trabajar en la fase 2, o la fase 1 ya está completa, busca la primera sin marcar de `docs/PLAN-fase-2.md`. Si todavía hay tareas de la Fase 0 sin marcar que esa parte necesita (por ejemplo, Supabase creado o Flutter instalado), dime cuáles faltan y detente.
3. Dime en 3 líneas qué vas a hacer, qué documentos vas a leer y qué capturas de `docs/boceto/capturas/` vas a mirar (míralas de verdad, son imágenes). Si te falta un dato del negocio, pregúntame antes de empezar.
4. Crea la rama `parte/<numero>-<nombre-corto>` desde `dev` (crea `dev` desde `main` si no existe).
5. Haz la parte siguiendo "Cómo se trabaja" de CLAUDE.md: primero `domain/` con pruebas, después `data/`, después las pantallas.
6. Corre `flutter analyze` y `flutter test`. Si hay pantallas nuevas, ejecuta la app, toma capturas y compáralas con las del boceto; muéstrame las dos lado a lado.
7. Revisa la lista "Terminado significa" de CLAUDE.md y dime qué cumple y qué no.
8. Marca la parte en su plan (`docs/PLAN.md` o `docs/PLAN-fase-2.md`) con `[x]` y agrega una fila en la tabla de Progreso de ese plan.
9. Haz commit en español y dime cómo probarlo yo misma en 3 pasos. No unas a `dev` hasta que yo te diga que está bien.
