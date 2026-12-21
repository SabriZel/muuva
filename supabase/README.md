# Servidor de Muuva (Supabase)

| Carpeta | Qué hay |
|---|---|
| `migrations/` | Tablas, funciones, triggers, permisos (RLS y grants). Se aplican en orden. |
| `tests/` | Pruebas de permisos con pgTAP (`supabase test db`). |
| `datos_prueba/finca_ejemplo.sql` | La "Estancia de ejemplo" del boceto. **No se edita a mano**: se genera con `cd app && dart run tool/generar_finca_ejemplo.dart`. |
| `config.jsonc` | Configuración del Supabase local (la CLI lo exige con ese nombre). |

## Probar en tu computadora (Docker)

```bash
supabase start -x vector,logflare   # la primera vez descarga imágenes (varios minutos)
supabase db reset                    # borra la base local, aplica migraciones y la finca de ejemplo
supabase test db                     # corre las pruebas de permisos
supabase stop                        # apaga los contenedores
```

- Studio local (ver las tablas): http://127.0.0.1:54323
- Correos de prueba (códigos de 6 dígitos): http://127.0.0.1:54324
- Usuarios de la finca de ejemplo, contraseña `muuva-local` (**solo existen en el Supabase local**):
  `ernesto@`, `carmen@`, `luis@` (dueños), `mario@` (capataz), `juan@` (peón), `rojas@` (veterinario), todos `@muuva.test`.

## Probar Entrar con el Supabase local

El correo con el código **no sale a internet**: cae en la bandeja local (Mailpit). La plantilla es `templates/codigo.html` y usa `{{ .Token }}`.

1. Arma las claves locales para la app (son las de prueba que trae la CLI, pero igual no se suben):
   ```bash
   supabase status -o env | grep -E "^(API_URL|PUBLISHABLE_KEY)=" \
     | sed -e 's/^API_URL=/SUPABASE_URL=/' -e 's/^PUBLISHABLE_KEY=/SUPABASE_ANON_KEY=/' -e 's/"//g' > app/.env.local
   ```
2. Corre la app en el puerto 3000 (el que está autorizado en `config.jsonc`):
   ```bash
   cd app && flutter run -d chrome --web-port 3000 --dart-define-from-file=.env.local
   ```
3. Escribe cualquier correo (por ejemplo `nueva@muuva.test`) y toca **Mandar código**.
4. Abre http://127.0.0.1:54324, abre el correo "Tu código para entrar a Muuva" y escribe los 6 números en la app.
5. Para entrar a la finca de ejemplo, usa `ernesto@muuva.test` (u otro de la lista de arriba): entra directo, sin Bienvenida.

Con servidor configurado, la app **no** carga la finca de ejemplo del celular: se entra de verdad.

Google en local es opcional; los pasos están en `docs/guia-google.md`.

## Subir las migraciones a `muuva-prueba`

Se hace desde la raíz del repositorio, en tu terminal (la contraseña de la base se escribe ahí, nunca en el repo ni en el chat):

```bash
supabase login            # abre el navegador para autorizar la CLI (una sola vez)
supabase link --project-ref <REFERENCIA>   # la referencia es lo que va en https://<REFERENCIA>.supabase.co
                                           # te pide la contraseña de la base: pégala ahí
supabase db push --dry-run   # muestra qué migraciones va a aplicar, sin aplicar nada
supabase db push             # las aplica
```

- `db push` **no** sube la finca de ejemplo ni los usuarios de prueba.
- `supabase link` guarda la referencia en `supabase/.temp/` (ignorada por git).
- Para comprobar los permisos en el servidor real, en Studio → SQL Editor se puede pegar `tests/permisos_test.sql` completo: termina con `rollback`, así que no deja nada. Necesita la extensión pgTAP (Database → Extensions → `pgtap`).

## Reglas que cuidan las migraciones

- `anon` no tiene acceso a ninguna tabla ni función; `authenticated` solo a lo justo (sin `delete`, y sin `update` en `eventos`, `eventos_plata` y `cambios`). El proyecto tiene apagado "Grant API access to new tables automatically": **cada tabla nueva necesita sus `grant` en su migración**.
- RLS en todas las tablas. El capataz, el peón y el veterinario reciben 0 filas de `eventos_plata`.
- `seq` lo pone siempre el servidor; `creado_por` tiene que ser el usuario conectado.
- Los eventos, sus montos y `cambios` no se editan ni se borran, ni siquiera con `service_role` (trigger `solo_agregar`).
- En las "cosas" (fincas, marcas, lotes, animales) gana el cambio con `actualizado_en` más nuevo.
