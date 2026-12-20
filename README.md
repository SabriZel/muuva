# Muuva

App de control ganadero para productores de cría (100 a 200 vacas) en Bolivia. Funciona en celular, computadora y web, y sin señal.

**Para desarrollar con Claude Code:** abre esta carpeta, y Claude Code lee [`CLAUDE.md`](CLAUDE.md) solo. El orden de trabajo está en [`docs/PLAN.md`](docs/PLAN.md); escribe `/siguiente` para avanzar una parte. El contexto del producto está en [`docs/contexto/`](docs/contexto/) y el boceto en [`docs/boceto/`](docs/boceto/).

## Estructura

```
muuva/
├─ app/          Flutter: celular, computadora y web con un solo código
│  └─ lib/
│     ├─ core/       marca, widgets comunes, rutas y permisos
│     ├─ data/       base local (SQLite + Drift), sincronización y Supabase
│     ├─ domain/     modelos, eventos y cálculos del negocio
│     └─ features/   un módulo por cada parte del boceto
├─ supabase/     migrations (tablas + RLS), tests, functions y datos de prueba
├─ analitica/    Python: predicciones (fase 4)
└─ docs/         plan, contexto, boceto, marca y tareas
```

## Fases

| Fase | Qué se construye | Puerta |
| --- | --- | --- |
| 0 · Preparación | Conversar con la finca, datos de Excel, GitHub, Supabase, base con la marca | La finca acepta probar un mes |
| 1 · Prototipo | Animales, carga desde Excel, anotar rápido, sin señal, APK y web | La finca lo usa un mes en vez del cuaderno |
| 2 · Versión 1 | Sanidad y manga, reproducción e IATF, depósito, equipo y avisos | Los primeros productores pagan |
| 3 · Gestión | Potreros, mezclas, pesajes, plata, varios dueños y fincas, PDF, tiendas | El costo por animal cuadra con lo real |
| 4 · Datos | Indicadores, lluvia, predicciones, voz y balanza | 1 a 2 años de datos |

El plan parte por parte de las fases 0 y 1 está en [`docs/PLAN.md`](docs/PLAN.md) (resumen en [`docs/tareas-fase-0-y-1.csv`](docs/tareas-fase-0-y-1.csv)).

## Cómo se trabaja

- Ciclos de 2 semanas en GitHub Projects.
- Ramas: `main` es lo que usan los productores, `dev` lo que se prueba, y una rama por pantalla nueva.
- Supabase con dos ambientes: prueba (finca de ejemplo) y real.
- Entrega en la etapa 1: APK para Android y versión web instalable para iPhone y computadora.
