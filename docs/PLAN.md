# Plan parte por parte · Fases 0 y 1

Cada parte es un pedido para Claude Code. Se hacen **en orden y de a una**. Al terminar una, Claude Code la marca con `[x]`, pone la fecha y una línea de lo que quedó.

Cómo pedir la siguiente: en Claude Code escribe **`/siguiente`** (o pega el pedido de la parte). Para revisar sin programar: **`/revisar`**.

---

## Fase 0 · Preparación (lo haces tú, sin código)

- [ ] **0.A Instalar herramientas.** Git, [Flutter](https://docs.flutter.dev/get-started/install) (canal estable), Android Studio (para el SDK de Android y un emulador), VS Code con la extensión de Flutter, Chrome, y Claude Code. Comprobar con `flutter doctor` (todo en verde salvo Xcode si no usas Mac). Opcional para probar el servidor en tu computadora: Docker Desktop y la [CLI de Supabase](https://supabase.com/docs/guides/local-development/cli/getting-started).
- [ ] **0.B Crear Supabase.** En supabase.com, plan gratis, dos proyectos: `muuva-prueba` y `muuva-real` (región São Paulo, la más cercana). En cada uno: *Authentication → Providers*: activar **Email** (con código de 6 dígitos: en *Email Templates* usar `{{ .Token }}`) y **Google** (necesita crear credenciales OAuth en Google Cloud; se puede dejar para la parte 6). Copiar *Project URL* y *anon key* de `muuva-prueba` a `app/.env` (ver parte 1). La clave `service_role` **nunca** va en la app ni en el repositorio.
- [ ] **0.C Conversar con la finca.** Con las 3 personas, usando la guía de entrevista. Confirmar y anotar en `docs/contexto/08-finca.md` (lo crea Claude Code con tus notas):
  - quiénes son, qué rol tendría cada uno y si todos pueden ver la plata;
  - qué celular usa cada uno (Android o iPhone) y si hay señal en la casa o en el campo;
  - cómo identifican a los animales (marca, número, arete, nombre) y cuántas marcas/dueños hay;
  - nombres que usan para cada categoría (¿torete o torillo? ¿vaquilla o vaquillona?);
  - a qué edad destetan, cuándo es la temporada de servicio, si hacen IATF;
  - ¿a qué edad entran a servicio las vaquillas? (Muuva usa 24 meses hasta confirmarlo);
  - qué vacunas ponen y cuándo (aftosa, rabia, carbunco, brucelosis…);
  - qué anotan hoy en el cuaderno y qué les cuesta más.
- [ ] **0.D Revisar el Excel.** Ponerlo en `datos_privados/` (esa carpeta está en `.gitignore`: **los datos reales no se suben a GitHub**). Pedir a Claude Code: *"Lee el Excel de datos_privados/, dime qué columnas tiene, cómo se emparejan con docs/contexto/07-importar-excel.md y qué hay que limpiar. No lo subas al repo."*
- [ ] **0.E Tablero.** En GitHub: *Projects → New project → Board* con columnas Por hacer, En curso, Hecho. Una tarjeta por parte de este plan.

**Puerta de la fase 0:** la finca acepta usar Muuva un mes.

---

## Fase 1 · Prototipo (con Claude Code)

### Ciclo 1 · Cimientos (semanas 3 y 4)

- [x] **Parte 1 · App base** · 20 dic 2026
  > Lee CLAUDE.md. Crea la app Flutter dentro de `app/` (org `bo.muuva`, nombre `muuva`, plataformas android, ios, web y windows) sin borrar las carpetas que ya existen en `lib/`. Agrega los paquetes de la lista de Tecnología, `flutter_lints` estricto y `build_runner`. Arma `main.dart` con Riverpod y `go_router` con rutas vacías para: entrar, bienvenida, inicio, animales, ficha/:id, agregar, importar, anotar, resumen, ajustes. Lee `SUPABASE_URL` y `SUPABASE_ANON_KEY` con `--dart-define-from-file=.env` y deja un `app/.env.ejemplo`. Agrega `datos_privados/` y `app/.env` al `.gitignore`. Terminado: `flutter analyze` limpio, `flutter test` con una prueba de humo y `flutter run -d chrome` abre una pantalla con "Muuva".

- [x] **Parte 2 · Marca y componentes** · 20 dic 2026
  > Lee CLAUDE.md y docs/contexto/05-diseno.md, y mira docs/boceto/Bienvenida.dc.html, Main.dc.html, Animales.dc.html y Escritorio-Panel.dc.html. Crea en `core/marca/` el tema y los tokens, y en `core/widgets/` todos los componentes base de la lista. Agrega `BarraAbajo` para celular y `BarraLateral` para computadora (corte 900 px) con el logo SVG. Genera los íconos de la app con `flutter_launcher_icons` desde `assets/marca/muuva-icono-app-1024.png`, el manifest de la web (nombre Muuva, color #1F5E3A) y empaqueta Roboto para web. Crea una ruta `/catalogo` (solo en modo debug) que muestre cada componente en sus estados. Terminado: el catálogo se ve como el boceto en 360 px y en 1440 px, y con Letra grande no se corta nada. Muéstrame capturas.

- [x] **Parte 3 · Reglas del negocio** · 20 dic 2026
  > Lee docs/contexto/03-datos.md y 04-reglas.md. En `domain/` crea los modelos (Finca, Marca, Lote, Animal, Evento con sus datos por tipo como clases selladas) y las funciones puras de las secciones 0 a 8 de 04-reglas.md: eventos vigentes, categoría, edad, estado, estado reproductivo y fecha probable de parto, dueño, último peso y ganancia diaria, UA, avisos de Inicio e indicadores de cría. Todo recibe `hoy` como parámetro (nada de `DateTime.now()` adentro). Escribe pruebas con casos normales y raros (sin fecha de nacimiento, evento anulado, madre desconocida, parto sin preñez registrada, dos pesajes el mismo día). Terminado: `flutter test` en verde y cobertura de `domain/` mayor a 90 %.

- [x] **Parte 4 · Servidor Supabase** · 21 dic 2026
  > Lee docs/contexto/03-datos.md. En `supabase/` inicializa la configuración de la CLI y escribe las migraciones en `supabase/migrations/` (la CLI exige ese nombre): tablas, índices, funciones `es_miembro` y `rol_en`, triggers (`seq`, dueño al crear finca, `creado_por = auth.uid()`), y todas las políticas RLS de la tabla de permisos. Escribe pruebas SQL en `supabase/tests/` (pgTAP) que comprueben, con usuarios dueño, capataz, peón y veterinario, quién ve y quién puede insertar qué; sobre todo que el capataz recibe 0 filas de `eventos_plata` y que nadie puede hacer update ni delete de `eventos`. Crea `supabase/datos_prueba/finca_ejemplo.sql` con un script generador (Dart o Python, guardado en el repo) que arme la finca de ejemplo del boceto: "Estancia de ejemplo", marcas EZ Ernesto, CZ Carmen y LZ Luis, 4 lotes, unos 225 animales (142 vacas, 58 terneros, 4 toros, el resto vaquillas y toretes) con eventos de los últimos 2 años coherentes con las reglas (partos, tactos, vacunas, pesajes, algunas ventas y bajas), incluidas Pinta (EZ 157), Mora, Canela y el toro Bravo. Terminado: `supabase db reset` y `supabase test db` pasan; explícame cómo aplicar las migraciones a `muuva-prueba` con `supabase link` y `supabase db push`.

- [x] **Parte 5 · Base en el celular** · 21 dic 2026
  > Lee docs/contexto/03-datos.md y 06-sin-senal.md. En `data/local/` crea la base Drift con las mismas tablas más `cola_por_subir`, `fotos_por_subir`, `sync_estado` y `yo`, con soporte web (WASM). En `data/` crea repositorios (`AnimalesRepositorio`, `EventosRepositorio`, `FincasRepositorio`) que guardan local y encolan en una sola transacción, y exponen `Stream`s que ya devuelven los cálculos de `domain/` (por ejemplo, la lista de animales con su categoría y estado). Carga la finca de ejemplo localmente en modo debug para probar sin servidor. Terminado: pruebas de los repositorios con base en memoria, incluida la de que guardar un parto crea la cría y deja 2 entradas en la cola.

### Ciclo 2 · Entrar y los animales (semanas 5 y 6)

- [x] **Parte 6 · Entrar, Bienvenida y crear la finca** · 21 dic 2026
  > Lee docs/contexto/02-pantallas.md (Entrar y Bienvenida) y mira docs/boceto/Bienvenida.dc.html. Haz la pantalla Entrar (correo con código de 6 dígitos y Google con Supabase Auth) y la Bienvenida con sus tres preguntas. Al tocar Empezar se crea la finca local (y se encola), con la marca y el lote por defecto, y se va al camino elegido. Si la persona tiene una invitación pendiente, entra directo a esa finca. Guía paso a paso para configurar Google en Supabase si falta. Terminado: alguien nuevo entra, crea su finca y llega a Inicio; al cerrar y abrir la app sigue adentro.

- [x] **Parte 7 · Mis animales y la ficha** · 22 dic 2026
  > Lee 02-pantallas.md (secciones 3 y 4) y mira Animales, Escritorio-Animales, Ficha y Escritorio-Ficha del boceto. Haz la lista del celular y la tabla de la computadora con buscador, chips de filtro, filtro por dueño y panel lateral; y la ficha con su historia. Todo leído de los repositorios y calculado con `domain/`. Agrega "Descargar Excel" de la lista visible. Terminado: con la finca de ejemplo, buscar "157" encuentra a Pinta, el filtro Preñadas cuadra con las reglas, y la lista de 225 animales se desplaza fluida en un celular de gama baja.

- [x] **Parte 8 · Agregar animal** · 22 dic 2026
  > Lee 02-pantallas.md (sección 5) y mira AgregarAnimal y Escritorio-AgregarAnimal. Haz el formulario con validación de marca repetida, madre buscable, dueño heredado de la madre, foto comprimida y campos opcionales plegables. "Guardar y agregar otro" deja la marca y el tipo elegidos. Terminado: agregar un ternero con madre lo muestra en la historia de la madre y con su mismo dueño.

- [ ] **Parte 9 · Cargar desde Excel**
  > Lee docs/contexto/07-importar-excel.md (y la sección de columnas de la finca si ya existe). Haz el flujo completo: elegir archivo, hoja, emparejar columnas, vista previa con problemas editables, carga en una transacción, resultado y "Bajar plantilla". Crea 3 archivos de prueba en `app/test/fixtures/` (uno limpio, uno desordenado, uno con errores) y pruebas para la limpieza. Terminado: el archivo desordenado carga bien lo que se puede y explica lo que no.

### Ciclo 3 · Anotar y lo de hoy (semanas 7 y 8)

- [ ] **Parte 10 · Anotar rápido**
  > Lee 02-pantallas.md (sección 7) y 03-datos.md (tipos de evento), y mira Anotar y Escritorio-Anotar. Haz los 9 mosaicos con sus formularios, el elegir animal o lote, "¿Cuándo?" con Hoy por defecto, la línea de qué va a pasar, el aviso con Deshacer (anulación) y "Anotar a todo un lote" en computadora. Los montos de compra y venta solo aparecen para el rol Dueño y van a `eventos_plata`. Desde la ficha, "Anotar algo" abre con el animal ya elegido. Terminado: anotar un parto toma menos de 20 segundos y 5 toques; el ternero aparece en Mis animales al instante, también en modo avión.

- [ ] **Parte 11 · Inicio con lo de hoy**
  > Lee 02-pantallas.md (sección 2) y 04-reglas.md (sección 7), y mira Main y Escritorio-Panel. Haz Inicio con saludo, contadores, avisos de "Hoy tienes que hacer" (cada uno abre su destino con el filtro o los animales ya elegidos), estado vacío "Todo al día", y en computadora la tabla Por parir pronto y el gráfico de nacimientos por mes. Haz también Resumen simple (contadores por categoría y bajas del año). Terminado: con la finca de ejemplo y una fecha fija de prueba, los avisos coinciden con las reglas; hay pruebas de widget para Inicio.

- [ ] **Parte 12 · Sincronizar**
  > Lee docs/contexto/06-sin-senal.md completo. Haz el sincronizador (subir en orden con upsert, bajar por `seq`, reintentos, errores que no bloquean), la cola de fotos con la opción de solo wifi, el estado de guardado en todas las pantallas y la pantalla de primera carga. Haz las 4 pruebas obligatorias contra el Supabase local y escribe en `docs/pruebas-sin-senal.md` cómo repetirlas a mano en dos teléfonos. Terminado: las 4 pruebas pasan.

### Ciclo 4 · Entregar (semanas 9 y 10)

- [ ] **Parte 13 · Ajustes y equipo**
  > Lee 02-pantallas.md (sección 8) y mira Ajustes y Equipo. Haz los ajustes mínimos de la fase 1: nombre de la finca, marcas y dueños, lotes, edad de destete y edad adulta, Letra grande, solo wifi para fotos, invitar por correo con rol, quitar acceso, "Cosas que no se pudieron subir" y cerrar sesión. Terminado: el dueño invita a un capataz por correo; el capataz entra, ve la finca, anota, y no ve ningún precio.

- [ ] **Parte 14 · Armar el APK y la web solos**
  > Crea `.github/workflows/`: en cada push a `dev` corre analyze y test; en cada etiqueta `v*` arma el APK firmado (la llave va en los secretos de GitHub; explícame cómo crearla) y lo sube a GitHub Releases, y arma la web y la publica en Cloudflare Pages (`muuva`), con las claves de Supabase como secretos. Escribe `docs/entregar.md` con los pasos para sacar una versión. Terminado: la etiqueta `v0.1.0` deja un APK descargable y la web en `muuva.pages.dev`.

- [ ] **Parte 15 · Pulir y probar en el campo**
  > Revisa toda la app contra el boceto y la lista "Terminado significa" de CLAUDE.md, pantalla por pantalla, en 360 px, 1440 px y con Letra grande. Arregla textos, espacios, estados vacíos y errores. Mide el arranque y el desplazamiento en modo profile en un Android de gama baja. Prueba la web en Safari de iPhone instalada en la pantalla de inicio. Escribe `docs/guia-de-uso.md`: una página con capturas para la gente de la finca (cómo instalar en Android, cómo agregar a inicio en iPhone, cómo anotar un parto, qué significa "por subir"). Terminado: lista de lo revisado con todo marcado.

- [ ] **Tarea · Configurar SMTP propio en Supabase (Gmail con contraseña de aplicación o Brevo) y la plantilla con el código**
  > Por qué: en el plan gratis, el correo de Supabase solo envía a los miembros del equipo del proyecto (2 por hora) y no deja cambiar la plantilla sin SMTP propio. Sin esto, la gente de la finca no recibe el código de 6 números. Hacerlo en el proyecto real antes de la Parte 16 (y en `muuva-prueba` si se quiere probar con correos de verdad).
  > 1. **Elegir el envío.** *Gmail* (simple, hasta ~500 correos por día): en la cuenta de Google que va a mandar los correos, activar la verificación en dos pasos y crear una **contraseña de aplicación** en <https://myaccount.google.com/apppasswords> (16 letras; se ve una sola vez). *Brevo* (gratis hasta 300 por día y mejor para que no caiga en Spam): crear cuenta en <https://www.brevo.com>, verificar el remitente y, en *SMTP & API → SMTP*, crear una clave SMTP.
  > 2. **Poner el SMTP en Supabase.** *Project Settings → Authentication → SMTP Settings → Enable custom SMTP*. Gmail: host `smtp.gmail.com`, puerto `465`, usuario = el correo completo, contraseña = la de aplicación. Brevo: host `smtp-relay.brevo.com`, puerto `587`, usuario = el "login" que muestra Brevo, contraseña = la clave SMTP. Remitente: el mismo correo (o el verificado en Brevo), nombre "Muuva". La contraseña se escribe solo ahí: nunca en el repositorio ni en el chat.
  > 3. **Subir el límite.** *Authentication → Rate Limits*: "Rate limit for sending emails" de 2 a 30 por hora (o lo que permita el proveedor).
  > 4. **Plantillas con el código.** *Authentication → Emails → Templates*: en **Confirm signup** y en **Magic Link** poner el asunto "Tu código para entrar a Muuva" y pegar el contenido de `supabase/templates/codigo.html` (usa `{{ .Token }}`, no el enlace). Guardar las dos.
  > 5. **Probar.** Entrar en la app con un correo que no sea del equipo de Supabase: llega el correo con 6 números, se escribe y entra. Mirar que no caiga en Spam (si cae, Brevo con el dominio verificado lo arregla).
  > Terminado: un correo de afuera del equipo recibe el código en menos de un minuto y entra.

- [ ] **Parte 16 · Entregar a la finca y seguir el uso**
  > Ayúdame a preparar la entrega: cargar el Excel real limpio en el ambiente real, crear las cuentas e invitaciones de las 3 personas, y una planilla `docs/seguimiento.md` para anotar cada semana qué usan, qué no, qué piden y qué errores aparecen.

**Puerta de la fase 1:** la finca usa Muuva un mes en vez del cuaderno.

---

## Progreso

| Parte | Fecha | Qué quedó |
|---|---|---|
| 1 · App base | 20 dic 2026 | App Flutter en `app/` (android, ios, web, windows) con Riverpod, go_router y las 10 rutas vacías; claves de Supabase por `.env`; lints estrictos; 2 pruebas de humo. `flutter_launcher_icons` va como herramienta global por choque de versiones con `flutter_svg`. |
| 2 · Marca y componentes | 20 dic 2026 | Tema y tokens en `core/marca/` (colores, letra, medidas, Letra grande ×1,3); 14 componentes en `core/widgets/` (más `FilaAnimal` y `ArmazonMuuva`); barra de abajo y lateral con corte en 900 px; íconos de la app, manifest web y Roboto 500–800 empaquetada; `/catalogo` en debug. 16 pruebas. |
| 3 · Reglas del negocio | 20 dic 2026 | Modelos en `domain/` (Finca, Marca, Lote, Animal y Evento con sus datos por tipo como clase sellada, que se leen y escriben como filas) y funciones puras de las secciones 0 a 8: eventos vigentes, categoría, edad, estado en la finca, estado reproductivo y fecha probable de parto, dueño, lote actual, pesos, ganancia diaria, UA, avisos de Inicio e indicadores de cría. Todo recibe `hoy`. 113 pruebas nuevas; cobertura de `domain/` 99,2 %. A confirmar con la finca: quiénes cuentan como "vacas en servicio" y las ventanas de tacto y parición (`calculos/indicadores.dart`). |
| 4 · Servidor Supabase | 21 dic 2026 | CLI 3.7 con `config.jsonc`. 3 migraciones: tablas con llaves compuestas por finca, `seq` global puesto por el servidor, `actualizado_en` para que gane el último cambio; `es_miembro`, `rol_en`, `aceptar_invitaciones` y triggers (seq, dueño al crear finca, perfil, `creado_por`, eventos que no se editan ni borran); RLS en todo y grants explícitos (nada para `anon`, nada de `delete`). 50 pruebas pgTAP en verde. Finca de ejemplo generada con `app/tool/generar_finca_ejemplo.dart` (317 animales en 2 años, 225 en la finca, 1.679 eventos), verificada con las reglas de `domain/`. Peón no mueve lotes (01-producto); `puede_sanidad` queda para la fase 2. |
| 5 · Base en el celular | 21 dic 2026 | Base Drift en `data/local/` con las 10 tablas del servidor más `cola_por_subir`, `fotos_por_subir`, `sync_estado` y `yo`; en web usa `sqlite3.wasm` y `drift_worker.js` (de drift 2.36.0, en `app/web/`). `FincasRepositorio`, `AnimalesRepositorio` y `EventosRepositorio` guardan y encolan en una transacción (el payload ya va con la forma del servidor); los `Stream` devuelven los animales calculados con `domain/`. Editar un animal deja un cambio por campo. Monto de compra o venta solo para el dueño. La finca de ejemplo se genera en Dart (`data/ejemplo/`) y se carga en modo debug sin encolar nada (se apaga con `--dart-define=SIN_EJEMPLO=true`); el SQL de Supabase sale del mismo generador (317 animales, 1.677 eventos, 102 montos; verificado con `supabase start` y las 50 pruebas pgTAP). 12 pruebas nuevas con base en memoria (147 en total). Supabase local quedó con Postgres 17.12.0.009 (las versiones por defecto de la CLI) y no con 17.12.0.010 como muuva-prueba, porque esa imagen se descargaba pero no terminaba de extraerse en Docker; se movieron los archivos de versión de `supabase/.temp/` (`postgres-version`, `gotrue-version`, `rest-version`, `storage-version`). Para volver a las versiones del servidor: `supabase link` (los vuelve a escribir), después `supabase stop --no-backup` y `supabase start`; si la descarga se traba, reiniciar Docker Desktop o bajarla antes con `docker pull`. |
| 6 · Entrar, Bienvenida y crear la finca | 21 dic 2026 | Entrar con correo y código de 6 números (6 casillas, entra solo al completar, "Mandar otro código" a los 30 s) o con Google (Supabase Auth en el navegador; vuelve por `bo.muuva.muuva://entrar` en el celular). Bienvenida como el boceto: al tocar Empezar crea la finca en el celular y la encola, con una marca con las iniciales de quien entró y el "Lote 1", y va a Cargar desde Excel o a Agregar animal. Al entrar se aceptan las invitaciones y se bajan las fincas: el invitado, o quien ya tenía finca, entra directo. La sesión queda en `yo`: al abrir sin señal sigue adentro. Las rutas eligen Entrar, Bienvenida o la app según `yo`. Supabase local con la plantilla del código (`supabase/templates/codigo.html`) y los correos en Mailpit; probado de punta a punta (código bueno y malo, cuenta nueva, Ernesto entra a su finca, invitación aceptada). Con servidor configurado ya no se carga la finca de ejemplo. Guía de Google en `docs/guia-google.md`; tarea de SMTP propio agregada antes de la Parte 16. 22 pruebas nuevas (169 en total); capturas con `tool/capturas/`. |
| 7 · Mis animales y la ficha | 22 dic 2026 | Reglas de la lista en `domain/calculos/lista_animales.dart` (nombre, píldora, buscador, chips, dueño, lote, orden, planilla para Excel) y de la ficha en `historia.dart` (estado grande, "Su historia"). Mis animales: lista en el celular (mantener apretado para elegir varios y "Mover a otro lote") y tabla con casillas y panel en la computadora; filtros por tipo, estado, dueño, lote y "Ya no están"; "Descargar Excel" de lo que se ve (`data/exportar/`). Ficha: encabezado, estado grande, tarjetas, historia con anulados tachados, "Cambiar de lote" (un `movimiento`; varios con el mismo `grupo_id`), "Editar datos" (queda en `cambios`), "Anotar algo" con el animal elegido y "Lo que costó" (Pronto, solo Dueño). Con la finca de ejemplo: buscar "157" trae a Pinta y Preñadas cuadra con las reglas (probado). La lista se arma una vez por cambio de datos y se dibuja por partes; falta medirla en un celular de gama baja. 28 pruebas nuevas (197 en total); capturas con `tool/capturas/capturas_animales_test.dart`. |
| 8 · Agregar animal | 22 dic 2026 | Reglas del formulario en `domain/calculos/nuevo_animal.dart` (número obligatorio salvo ternero, marca repetida, dueño heredado de la madre, fecha escrita o edad aproximada, peso). Pantalla en `features/agregar/` para celular y computadora como el boceto, con madre y padre buscables, opcionales plegables, "Guardar y agregar otro" (deja marca y tipo) y aviso de marca repetida con "Ver su ficha". `EventosRepositorio.agregarAnimal` guarda en una transacción el animal, la foto comprimida (tabla nueva `fotos_locales`, base local v2), el pesaje y, si es ternero con madre y fecha cierta, el parto de la madre. Las crías agregadas sin parto salen en la historia de la madre como "Su cría". Probado: un ternero con madre queda con el dueño de la madre y sale en su historia. 17 pruebas nuevas (214 en total); capturas con `tool/capturas/capturas_agregar_test.dart`. |
