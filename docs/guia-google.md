# Entrar con Google: cómo configurarlo

Muuva abre Google en el navegador, la persona elige su cuenta y vuelve a la app ya adentro. Lo hace Supabase: la app nunca ve la contraseña de Google.

Hace falta configurar dos lugares: **Google Cloud** (que Google sepa quién es Muuva) y **Supabase** (que Supabase pueda hablar con Google). Se hace una vez por proyecto de Supabase: primero `muuva-prueba` y, al entregar, el proyecto real.

> **Las claves.** Google te da un *ID de cliente* y un *secreto de cliente*. El secreto se pega **solo** en Supabase (y, para probar en local, en `supabase/.env`). Nunca en el repositorio ni en el chat.

---

## 1 · Google Cloud: el proyecto y la pantalla de permiso

1. Entra a <https://console.cloud.google.com> con la cuenta de Google que va a administrar Muuva.
2. Arriba, en el selector de proyectos: **Proyecto nuevo** → nombre `Muuva` → **Crear**. Déjalo elegido.
3. Menú ☰ → **Google Auth Platform** (o *APIs y servicios → Pantalla de consentimiento de OAuth*) → **Comenzar**:
   - **Información de la app:** nombre `Muuva`, correo de asistencia: el tuyo.
   - **Público:** **Externos**.
   - **Información de contacto:** tu correo.
   - Acepta la política y **Crear**.
4. En **Acceso a los datos** → **Agregar o quitar permisos**: marca `openid`, `.../auth/userinfo.email` y `.../auth/userinfo.profile`. Guarda. Son permisos básicos: Google no pide revisión.
5. En **Público**:
   - Mientras la app esté en *Prueba*, solo entran los correos que agregues en **Usuarios de prueba** (hasta 100). Agrega el tuyo y los de la finca.
   - Cuando la vayan a usar todos, toca **Publicar la app** → *En producción*. Con estos permisos básicos no hace falta verificación.
6. En **Desarrolladores / Dominios autorizados** (en *Información de la marca*), agrega `supabase.co`. Más adelante, al publicar la web, agrega también `muuva-app.pages.dev`.

## 2 · Google Cloud: el cliente OAuth

1. **Google Auth Platform → Clientes → Crear cliente**.
2. **Tipo de aplicación:** *Aplicación web*. Nombre: `Muuva Supabase`.
   - Aunque Muuva también es app de Android, alcanza con este cliente web: la app abre Google en el navegador y Supabase hace el resto. No hace falta cliente de Android ni huella SHA-1.
3. **Orígenes de JavaScript autorizados:**
   - `http://localhost:3000` (la web en tu computadora)
   - más adelante: `https://muuva-app.pages.dev`
4. **URI de redireccionamiento autorizados.** Es la dirección de Supabase que recibe la respuesta de Google:
   - `https://vtitpebtaiwgqqitozum.supabase.co/auth/v1/callback` (`muuva-prueba`; Supabase la muestra en el paso 3.2 para copiarla)
   - `http://127.0.0.1:54321/auth/v1/callback` (Supabase local, solo si vas a probar en local)
   - Para el proyecto real se agrega su propia dirección `https://<ref-real>.supabase.co/auth/v1/callback`.
5. **Crear**. Aparecen el **ID de cliente** (termina en `.apps.googleusercontent.com`) y el **Secreto del cliente**.
   - Copia los dos directo al paso 3. Si cierras la ventana, el secreto se puede volver a ver o crear en *Clientes → Muuva Supabase*.

## 3 · Supabase (`muuva-prueba`)

1. Entra a <https://supabase.com/dashboard> → proyecto `muuva-prueba`.
2. **Authentication → Sign In / Providers → Google**:
   - Activa **Enable Sign in with Google**.
   - **Client IDs:** pega el ID de cliente.
   - **Client Secret (for OAuth):** pega el secreto.
   - Debajo está el **Callback URL** (`https://vtitpebtaiwgqqitozum.supabase.co/auth/v1/callback`). Tiene que ser el mismo que pusiste en el paso 2.4.
   - **Save**.
3. **Authentication → URL Configuration**:
   - **Site URL:** `http://localhost:3000` mientras pruebas. Al publicar la web, cámbiala a `https://muuva-app.pages.dev`.
   - **Redirect URLs → Add URL**, una por una:
     - `http://localhost:3000/**`
     - `bo.muuva.muuva://entrar` (la vuelta a la app de Android e iPhone)
     - más adelante: `https://muuva-app.pages.dev/**`

## 4 · La app apuntando a `muuva-prueba`

En `app/.env` (no se sube a GitHub) van la dirección y la clave pública del proyecto:

```
SUPABASE_URL=https://vtitpebtaiwgqqitozum.supabase.co
SUPABASE_ANON_KEY=<la clave publishable o anon>
```

La clave está en Supabase → **Project Settings → API Keys**. Sirve la *Publishable key* (`sb_publishable_…`) o la *anon* de la pestaña *Legacy*. **Nunca** la *secret* ni la *service_role*.

## 5 · Probar

**En la computadora (web):**

```
cd app
flutter run -d chrome --web-port 3000 --dart-define-from-file=.env
```

1. Toca **Entrar con Google**.
2. Elige tu cuenta. Tiene que estar en *Usuarios de prueba* si la app de Google sigue en modo *Prueba*.
3. Vuelve a Muuva y aparece la Bienvenida (o tu finca, si ya tenías una).

El puerto **3000** es importante: es el que está autorizado en Google y en Supabase.

**En el celular Android:** conecta el teléfono y corre `flutter run --dart-define-from-file=.env`. Al tocar **Entrar con Google** se abre el navegador. Al elegir la cuenta, vuelve a Muuva por `bo.muuva.muuva://entrar`.

## 6 · Opcional: Google en el Supabase local

Solo si quieres probar Google sin tocar `muuva-prueba`:

1. Crea `supabase/.env` (no se sube) con:
   ```
   SUPABASE_AUTH_EXTERNAL_GOOGLE_CLIENT_ID=<ID de cliente>
   SUPABASE_AUTH_EXTERNAL_GOOGLE_SECRET=<secreto>
   ```
2. En `supabase/config.jsonc`, en `auth.external.google`, cambia `"enabled": false` a `true`. **No subas ese cambio**: sin las claves, el Supabase local de otra persona no arranca.
3. `supabase stop` y `supabase start`.
4. Corre la app con las claves locales (ver `supabase/README.md`).

## Si algo falla

| Lo que ves | Qué es |
|---|---|
| Google dice **"Error 400: redirect_uri_mismatch"** | La dirección del paso 2.4 no es exactamente la *Callback URL* de Supabase. Revisa `https`, el ref y `/auth/v1/callback`. |
| Google dice **"Acceso bloqueado: Muuva no completó el proceso de verificación"** | La app de Google está en *Prueba* y ese correo no está en *Usuarios de prueba*. |
| Supabase muestra **"Unsupported provider: provider is not enabled"** | Falta activar Google en el paso 3.2 (o, en local, `enabled: true`). |
| Vuelve a la web pero queda en Entrar | La dirección de vuelta no está en *Redirect URLs* (paso 3.3), o la app no corrió en el puerto 3000. |
| En Android se queda en el navegador | Falta `bo.muuva.muuva://entrar` en *Redirect URLs*. |
