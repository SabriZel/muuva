# Muuva · guía para Claude Code

Muuva es una app de control ganadero para **productores de cría de carne en Bolivia** (100 a 200 vacas). La usan personas que **no saben mucho de tecnología**, en el campo, muchas veces **sin señal**. Funciona en celular (Android y iPhone), computadora y web con **un solo código en Flutter**.

La meta de cada pantalla: **funcional, estética y útil**. Si algo no cumple las tres, no está terminado.

## Antes de programar, lee

| Documento | Para qué |
|---|---|
| `docs/PLAN.md` | El orden de trabajo de las fases 0 y 1, parte por parte, y el progreso. **Empieza aquí.** |
| `docs/PLAN-fase-2.md` | El plan de la fase 2 (Partes 17 a 27). Se usa cuando la usuaria lo pide o cuando la fase 1 está completa |
| `docs/contexto/01-producto.md` | Qué es Muuva, quién la usa, roles, qué entra en cada fase |
| `docs/contexto/02-pantallas.md` | Qué muestra y qué hace cada pantalla de la fase 1 |
| `docs/contexto/03-datos.md` | Tablas, tipos de evento y sus datos, permisos por fila |
| `docs/contexto/04-reglas.md` | Reglas del negocio: categorías, cálculos, avisos, dueños |
| `docs/contexto/05-diseno.md` | Marca, colores, letra, tamaños, componentes, accesibilidad |
| `docs/contexto/06-sin-senal.md` | Guardar en el celular, cola por subir, sincronizar |
| `docs/contexto/07-importar-excel.md` | Cómo se cargan animales desde Excel |
| `docs/contexto/08-finca.md` | Lo que dijo la finca real (cuando exista). **Si contradice algo, gana la finca** |
| `docs/boceto/capturas/` | **Imagen de cada una de las 76 pantallas del boceto. Mírala antes de hacer una pantalla:** la app tiene que verse así |
| `docs/boceto/*.dc.html` | El código de esas pantallas: medidas, colores y textos exactos |
| `docs/marca/manual-de-marca.html` | Manual de marca: logo, ícono, colores |

Lee solo lo que la parte actual necesita, pero **siempre** respeta los principios de abajo.

## Principios que no se rompen

1. **Sin señal primero.** Todo se guarda primero en el celular (SQLite con Drift) y la pantalla responde al instante. El servidor es respaldo y punto de encuentro. Las pantallas nunca esperan a internet.
2. **Todo es un evento.** Parto, vacuna, pesaje, venta, baja, lluvia: cada cosa que pasa es una fila en `eventos` con id creado en el teléfono (UUID v4), fecha, autor y finca. **Los eventos no se editan ni se borran**: una corrección es un evento nuevo (`correccion` o `anulacion`) que apunta al original.
3. **Se calcula, no se guarda.** Categoría del animal, edad, estado reproductivo, stock, costos, indicadores y avisos salen de los eventos con funciones puras en `domain/`. Nunca guardes un número que se pueda calcular.
4. **Permisos en el servidor.** Row Level Security de Postgres decide qué filas recibe cada rol. El capataz no ve la plata porque el servidor no se la manda, no porque la pantalla la esconda.
5. **Fácil para gente de campo.** Palabras de campo, no de sistema ("Anotar", "Mis animales", "Se perdió"), botones grandes, pocas preguntas por pantalla, lo obligatorio marcado con `*` y todo lo demás opcional.
6. **Todo vive en una finca.** Animales, lotes, eventos, equipo: todo tiene `finca_id`. El dueño de un animal sale de su **marca de fierro**, no de un campo suelto.

## Tecnología

- **App:** Flutter (canal estable), Dart con null safety.
- **Estado:** Riverpod (`flutter_riverpod` + `riverpod_annotation`).
- **Rutas:** `go_router`.
- **Base local:** Drift (SQLite). En web, Drift con WASM (`sqlite3.wasm` + `drift_worker.js` en `web/`).
- **Servidor:** Supabase (Postgres + Auth + Storage). Entrada por **correo con código de 6 dígitos o Google**. Sin SMS.
- **Sincronización:** cola propia "por subir" (ver `06-sin-senal.md`). PowerSync queda como alternativa si la cola propia se complica.
- **Excel:** paquete `excel` para leer y escribir `.xlsx`; `file_picker` para elegir archivos.
- **Otros:** `uuid` (ids), `intl` (fechas y Bs en español), `flutter_svg` (logo), `lucide_icons_flutter` (íconos), `image` e `image_picker` (fotos), `connectivity_plus` (señal), `flutter_launcher_icons` (íconos de la app).
- **Pruebas:** `flutter_test` para widgets y `test` para `domain/`.
- **Entrega etapa 1:** APK por GitHub Releases y web en Cloudflare Pages (`muuva-app.pages.dev`). Sin tiendas.

Si quieres agregar un paquete que no está en esta lista, explica por qué en el mensaje del commit.

## Estructura

```
muuva/
├── app/                    App Flutter
│   ├── lib/
│   │   ├── core/           marca (tema), widgets comunes, rutas, permisos
│   │   ├── data/           local (Drift), remoto (Supabase), sync (cola)
│   │   ├── domain/         modelos, eventos, calculos  ← sin Flutter, solo Dart
│   │   └── features/       una carpeta por módulo del boceto
│   ├── assets/marca/       logo, símbolo, ícono
│   └── test/               espejo de lib/
├── supabase/
│   ├── migrations/         SQL numerado (nombre que exige la CLI de Supabase)
│   ├── functions/          Edge Functions (más adelante)
│   ├── tests/              pruebas SQL de permisos (pgTAP)
│   └── datos_prueba/       la finca de ejemplo
├── datos_privados/         el Excel real de la finca: NUNCA se sube (está en .gitignore)
├── analitica/              Python (fase 4)
└── docs/
```

Reglas de capas:
- `features/` solo habla con `domain/` y con repositorios de `data/` a través de providers. **Una pantalla nunca llama a Supabase directo.**
- `domain/` es Dart puro: sin `import 'package:flutter/...'`, sin Drift, sin Supabase. Así se prueba solo.
- Cada módulo de `features/x/` tiene `x_celular.dart` y `x_computadora.dart` cuando la pantalla cambia mucho, o una sola pantalla adaptable cuando alcanza. El corte es **900 px** de ancho.

## Convenciones

- **Idioma:** textos de la app en español de Bolivia, tuteo ("Anota", "Tu finca"). Nombres del dominio en español sin tildes en el código (`Animal`, `Evento`, `finca`, `fechaNacimiento`). Términos técnicos en inglés cuando son del framework (`Provider`, `Repository`, `build`).
- **Plata:** bolivianos, `Bs 1.250` (punto para miles, coma para decimales). Guarda montos como enteros en centavos.
- **Fechas:** se muestran como `19 dic` o `19 dic 2026`; se guardan en UTC ISO 8601. Para eventos del campo importa el **día** (columna `fecha` tipo date) además del momento en que se anotó (`creado_en`).
- **Pesos:** kilos enteros o con un decimal (`420 kg`, `0,66 kg/día`).
- **Textos visibles:** todos en `lib/core/textos.dart` o junto al módulo, nunca en inglés.
- **Formato:** `dart format` y `flutter analyze` sin advertencias antes de cada commit.

## Cómo se trabaja

1. Abre `docs/PLAN.md` (o `docs/PLAN-fase-2.md` si se trabaja en la fase 2) y toma **la primera parte sin marcar**. Una parte por vez.
2. Lee los documentos que esa parte indica y **mira las capturas** (`docs/boceto/capturas/`) de las pantallas que nombra.
3. Programa primero `domain/` con pruebas, después `data/`, después la pantalla.
4. Corre `flutter analyze` y `flutter test`. Si toca pantallas, corre la app (`flutter run -d chrome` o en el celular) y míralo.
5. Revisa la lista "Terminado significa" de abajo.
6. Marca la parte como hecha en su plan con la fecha y una línea de lo que quedó.
7. Commit en español, corto y claro: `Fase 1 · Mis animales: lista y filtro por dueño`. Trabaja en una rama `parte/<nombre>` y une a `dev`; `main` solo recibe versiones probadas.

Si algo del plan no tiene sentido o falta un dato del negocio, **pregunta** en vez de inventar. Los datos de la finca real (edades de destete, nombres de categorías, vacunas) se confirman con la gente de la finca.

## Terminado significa

- [ ] Hace lo que pide la parte, con datos de la finca de ejemplo.
- [ ] Funciona **en modo avión**: se anota, se ve y no se pierde nada.
- [ ] Se ve como la captura del boceto (textos, orden, colores, tamaños) en celular de 360 px de ancho y en computadora. Toma una captura de la app y compárala lado a lado.
- [ ] Botones de al menos 48 px de alto (56 px los principales), letra base de 16 px.
- [ ] Funciona con "Letra grande" (escala de texto 1,3) sin cortar textos.
- [ ] Estados vacíos, de carga y de error escritos en palabras simples ("Todavía no hay animales. Agrega el primero.").
- [ ] Pruebas de `domain/` para cada cálculo nuevo, incluidos los casos raros (animal sin fecha de nacimiento, madre desconocida).
- [ ] `flutter analyze` sin advertencias y `flutter test` en verde.
- [ ] Ningún precio ni monto llega a un usuario sin permiso (revisar la política RLS).

## Comandos

```bash
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Drift y Riverpod
flutter analyze
flutter test
flutter run -d chrome          # web
flutter run                    # celular conectado
flutter build apk --release
flutter build web --release

# Supabase (desde la raíz)
supabase start                 # local con Docker
supabase db reset              # aplica migraciones y datos de prueba
```

Comandos propios de este proyecto en Claude Code: `/siguiente` (programa la próxima parte del plan), `/revisar` (revisa la última parte sin tocar código) y `/finca <notas>` (ordena lo conversado con la finca).

Las claves de Supabase van en `app/.env` (en `.gitignore`) y se leen con `--dart-define-from-file=.env`. **Nunca** subas claves al repositorio. La clave `service_role` jamás va en la app.
