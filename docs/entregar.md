# Entregar una versión de Muuva

Cada versión sale sola de GitHub: cuando se sube una **etiqueta** como `v0.1.0`, el flujo **Entregar** (`.github/workflows/entregar.yml`):

1. corre `flutter analyze` y `flutter test` (si algo falla, no se publica nada);
2. arma el **APK firmado** y lo publica en **GitHub Releases** (`muuva-0.1.0.apk`);
3. arma la **web** y la publica en **Cloudflare Pages** → `https://muuva-app.pages.dev`.

Además, el flujo **Revisar** (`.github/workflows/revisar.yml`) corre `analyze` y `test` en cada push a `dev`. No necesita nada tuyo.

> Las claves **nunca** se escriben en el chat ni en el repositorio. Van solo en los secretos de GitHub (y en `app/.env` de tu computadora, que no se sube).

---

## Lo que tienes que crear tú (una sola vez)

Son 4 cosas. Al final tienes que tener **6 secretos** en GitHub.

### 1 · La llave del APK

Android solo actualiza una app si la versión nueva viene firmada con **la misma llave**. Se crea una vez y se guarda para siempre.

1. Abre **PowerShell** y crea una carpeta **fuera del repositorio**:
   ```powershell
   New-Item -ItemType Directory -Force C:\dev\llave-muuva
   ```
2. Crea la llave. Te va a pedir **una contraseña** (inventa una larga, **solo con letras y números**, y anótala; mientras la escribes no se ve nada, es normal) y unos datos (nombre, organización, ciudad, país: puedes poner `Muuva`, `Santa Cruz`, `BO`). Al final escribe `si` o `yes`:
   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore C:\dev\llave-muuva\muuva.jks -keyalg RSA -keysize 2048 -validity 10000 -alias muuva
   ```
   Si pregunta una segunda contraseña "para la clave", aprieta Enter (usa la misma).
3. **Guarda una copia** de `C:\dev\llave-muuva\muuva.jks` y de su contraseña en un lugar seguro (un pendrive y tu gestor de contraseñas). **Si se pierde, nadie podrá actualizar Muuva en los celulares**: habría que desinstalarla y perder lo que no se subió.

### 2 · La cuenta de Cloudflare

1. Entra a <https://dash.cloudflare.com/sign-up> y crea una cuenta gratis (con tu correo).
2. **El ID de la cuenta:** en el panel, entra a **Workers & Pages**. A la derecha dice **Account ID**: ese número lo vas a copiar en GitHub (paso 4). Son 32 letras y números, y es lo mismo que aparece en la dirección del panel: `dash.cloudflare.com/<Account ID>/...`.
3. **El token:** arriba a la derecha, tu perfil → **My Profile → API Tokens → Create Token → Create Custom Token**:
   - Nombre: `Muuva GitHub`.
   - Permisos: **Account · Cloudflare Pages · Edit**.
   - Account Resources: **Include · tu cuenta**.
   - **Continue to summary → Create Token**. Cloudflare lo muestra **una sola vez**: déjalo abierto hasta pegarlo en GitHub (paso 4).

No hace falta crear el proyecto de Pages: la primera versión lo crea sola con el nombre `muuva-app`. (`muuva.pages.dev` ya es de otro negocio. Para usar otro nombre, cambia `PROYECTO_WEB` en `.github/workflows/entregar.yml` **antes** de la primera versión, y la dirección en esta guía y en `docs/guia-google.md`.)

### 3 · Supabase: poner al día las tablas y dejar entrar desde la web

**Las tablas.** Las migraciones de las partes 12 y 13 solo se aplicaron en el Supabase de tu computadora. Sin ellas en `muuva-prueba`, la app entregada no puede sincronizar bien. Sigue "Subir las migraciones a `muuva-prueba`" en `supabase/README.md`: primero `supabase db push --dry-run` (solo muestra) y después `supabase db push`.

**La entrada.** En el panel de Supabase de **muuva-prueba**:

1. **Authentication → URL Configuration**:
   - **Site URL:** `https://muuva-app.pages.dev`
   - **Redirect URLs → Add URL:** `https://muuva-app.pages.dev/**` y, para volver a la app del celular con Google, `bo.muuva.muuva://entrar`
2. Si usas **Entrar con Google**, sigue los pasos "más adelante" de `docs/guia-google.md` (agregar `https://muuva-app.pages.dev` en Google Cloud). El código por correo no necesita esto, pero mientras no haya SMTP propio (tarea en `docs/PLAN.md`) solo les llega a los miembros del equipo del proyecto en Supabase.

### 4 · Los 6 secretos de GitHub

En GitHub: el repositorio **muuva → Settings → Secrets and variables → Actions → New repository secret**. Uno por uno (el nombre exacto, en mayúsculas):

| Nombre | Qué pegar | De dónde sale |
|---|---|---|
| `SUPABASE_URL` | la URL del proyecto | Supabase → `muuva-prueba` → Project Settings → API. **No** la de `app/.env.local`, que es la de tu computadora |
| `SUPABASE_ANON_KEY` | la clave *publishable* o `anon` (pública) | Supabase → `muuva-prueba` → Project Settings → API Keys. **Nunca** la *secret* ni la `service_role` |
| `ANDROID_LLAVE` | la llave del APK, en texto | ver abajo |
| `ANDROID_LLAVE_CLAVE` | la contraseña de la llave | la que inventaste en el paso 1 |
| `CLOUDFLARE_API_TOKEN` | el token | paso 2.3 |
| `CLOUDFLARE_ACCOUNT_ID` | el ID de la cuenta | paso 2.2 |

**Para `ANDROID_LLAVE`:** en PowerShell, este comando copia la llave (convertida a texto) **directo al portapapeles**, sin mostrarla:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\dev\llave-muuva\muuva.jks")) | Set-Clipboard
```

Después, en GitHub, en el valor del secreto: **Ctrl+V** y **Add secret**.

Cuando estén los 6, la lista de secretos muestra sus nombres (nunca los valores).

---

## Sacar una versión

1. Todo lo que va en la versión tiene que estar unido a `dev` y subido.
2. Elige el número: `v0.1.0` la primera; después `v0.1.1` para arreglos y `v0.2.0` para cosas nuevas.
3. Crea la etiqueta y súbela (o pídeme que lo haga):
   ```powershell
   cd C:\dev\muuva
   git checkout dev
   git pull
   git tag v0.1.0
   git push origin v0.1.0
   ```
4. En GitHub → **Actions → Entregar** se ve cómo avanza (unos 10 a 15 minutos). Los tres pasos tienen que quedar en verde.
5. Listo:
   - **APK:** GitHub → **Releases → Muuva 0.1.0 → muuva-0.1.0.apk**. Ese enlace se puede mandar por WhatsApp.
   - **Web:** `https://muuva-app.pages.dev`.

### Instalar el APK en un celular

1. En el celular, abre el enlace de la versión y descarga `muuva-0.1.0.apk`.
2. Ábrelo. Si Android dice que no permite instalar apps de esa fuente, toca **Configuración → Permitir de esta fuente** y vuelve.
3. **Instalar.** Las versiones siguientes se instalan igual, encima, sin perder lo guardado.

> Si en ese celular había una Muuva de prueba (armada en la computadora), hay que desinstalarla una vez antes: esa estaba firmada con otra llave.

## Si algo sale mal

| Lo que ves en Actions | Qué hacer |
|---|---|
| **Falta el secreto X** | Agrégalo en Settings → Secrets (paso 4), con el nombre exacto. Después: Actions → la corrida → **Re-run all jobs**. |
| **La etiqueta tiene que ser como v0.1.0** | Borra la etiqueta mala (`git tag -d v1` y `git push origin :v1`) y crea una bien. |
| **Analizar y probar** en rojo | Hay una prueba que falla: no se publicó nada. Se arregla en `dev` y se saca la versión siguiente. |
| Falla **Armar el APK** con "keystore" o "password" | La llave o su contraseña no coinciden: vuelve a copiar `ANDROID_LLAVE` con el comando de arriba y revisa `ANDROID_LLAVE_CLAVE`. |
| Falla **Publicar en Cloudflare Pages** con "Could not route" o "object identifier is invalid" (7003) | `CLOUDFLARE_ACCOUNT_ID` está mal copiado: vuelve a cargarlo (paso 2.2). |
| Falla **Publicar en Cloudflare Pages** con "Authentication" | El token no tiene el permiso **Cloudflare Pages · Edit** o el Account ID no es el de esa cuenta. |
| La web abre pero no deja entrar con Google | Falta el paso 3 (Redirect URLs) o el de `docs/guia-google.md`. |

Para volver a publicar la misma versión (por ejemplo, después de agregar un secreto que faltaba): **Re-run all jobs**. El APK se reemplaza en la misma versión.
