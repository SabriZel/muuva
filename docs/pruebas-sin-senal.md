# Pruebas sin señal

Las 4 pruebas obligatorias de [06-sin-senal](contexto/06-sin-senal.md) se pueden hacer de dos formas:

1. **Solas, en la computadora**, contra el Supabase local (así se prueban en cada parte).
2. **A mano, en dos teléfonos**, para ver lo mismo con modo avión de verdad.

## 1 · En la computadora (automáticas)

Necesitas Docker abierto y el Supabase local andando, con la finca de ejemplo cargada.

```
cd C:\dev\muuva
supabase start
supabase migration up
```

Si la finca de ejemplo no está, cárgala con `supabase/datos_prueba/finca_ejemplo.sql` (usuarios con contraseña `muuva-local`).

Después, desde `app/`:

```
flutter test tool/sync/pruebas_sin_senal_test.dart
```

La prueba lee la dirección y la clave del Supabase local con `supabase status`. No hay que escribirlas en ningún lado, y si la dirección no es `127.0.0.1` o `localhost`, la prueba no corre: nunca toca muuva-prueba.

Cada "teléfono" es una base propia con su sesión. El modo avión y el corte de señal se hacen por dentro: la subida llega al servidor y la respuesta se pierde. Las pruebas 1 a 3 crean cada vez una finca nueva de Dueño A ("Prueba sin señal …"). La 4 usa la finca de ejemplo con el capataz. Hay una quinta prueba para las fotos.

| Prueba | Qué revisa |
|---|---|
| 1 · Modo avión | Se anotan 5 pesajes en modo avión. Subir falla sin marcar errores. Se cierra y se abre la base y los 5 siguen ahí. Sin modo avión suben los 5, y otro teléfono los baja y ve el último peso. |
| 2 · Corte a mitad | Los 5 llegan al servidor, pero el teléfono no se entera y siguen en su cola. Al volver la señal se mandan otra vez: el servidor sigue con 5 y no hay nada rechazado. |
| 3 · Mismo animal | Dos teléfonos sin señal pesan la misma vaca. Al sincronizar hay 2 pesajes en el servidor y en los dos teléfonos. |
| 4 · Capataz | El capataz baja la finca de ejemplo: tiene animales y eventos, pero ninguna fila de `eventos_plata` (el dueño sí ve plata en el servidor). |
| Fotos | Una foto sube al bucket privado `fotos`. Repetir la subida no es un error. Otro teléfono de la finca la baja, y alguien de otra finca no puede. |

## 2 · A mano, en dos teléfonos

### Antes

- Los dos teléfonos tienen que hablar con el **mismo servidor**. Puede ser el Supabase local, con los teléfonos en el mismo wifi que la computadora: en `app/.env` va la dirección de la computadora en la red (por ejemplo `http://192.168.1.20:54321`) y la clave anon de `supabase status`. Nunca subas `.env` al repositorio.
- Instala la app en los dos teléfonos con `flutter run --dart-define-from-file=.env`, o arma un APK.
- Teléfono 1: entra como Dueño A. Teléfono 2: Dueño A también (o alguien invitado a la finca).
- Arriba, en celular, la franja del estado de guardado aparece solo cuando hay algo que contar. Al tocarla se abre **Lo guardado**, con "Subir ahora", "Subir fotos solo con wifi" y "Cosas que no se pudieron subir".

### Prueba 1 · Modo avión

1. Teléfono 1: modo avión.
2. Anota 5 pesajes (Anotar → Pesaje, a cinco animales distintos o al mismo).
3. Arriba dice "Sin señal: 5 guardados en el celular".
4. Cierra la app del todo (quítala de las recientes) y ábrela: los 5 pesajes siguen en la ficha y la franja dice lo mismo.
5. Quita el modo avión. En unos segundos dice "Subiendo 5…" y después la franja se va.
6. Teléfono 2: espera hasta 2 minutos (o toca la franja → "Subir ahora"). Los 5 pesajes aparecen en la ficha.

### Prueba 2 · Cortar la señal a mitad de una subida

1. Teléfono 1: modo avión y anota 20 o 30 cosas (un pesaje a todo un lote sirve).
2. Quita el modo avión y, apenas diga "Subiendo…", vuelve a ponerlo.
3. Quita el modo avión otra vez y espera a que la franja se vaya.
4. Teléfono 2: "Subir ahora". Cada animal tiene **un** pesaje de esa fecha, no dos.

### Prueba 3 · Dos teléfonos pesan el mismo animal

1. Los dos teléfonos en modo avión.
2. Teléfono 1 pesa la vaca 157 con 420 kg. Teléfono 2 pesa la misma vaca con 425 kg.
3. Quita el modo avión en los dos y espera (o "Subir ahora" en cada uno).
4. En los dos teléfonos, la historia de la 157 tiene **los dos** pesajes.

### Prueba 4 · El capataz no recibe la plata

1. Teléfono 2: sal y entra como el capataz de la finca (invítalo antes desde el dueño).
2. Espera la primera carga ("Trayendo tus animales… X de Y").
3. El capataz ve animales y eventos, y en ninguna parte aparecen montos.
4. Para comprobarlo en la base del teléfono hace falta un teléfono de prueba con depuración: la tabla `eventos_plata` tiene 0 filas. La prueba automática 4 revisa justo eso.

### Si algo no sube

- "1 no se pudo subir · ver": toca la franja. En "Cosas que no se pudieron subir" está qué era y por qué, en palabras simples. Lo demás siguió subiendo.
- "No se pudo subir. Se intenta de nuevo solo.": hay señal pero el servidor no responde. Se vuelve a probar a los 5 s, 30 s, 2 min y después cada 10 min. "Subir ahora" prueba en el momento.
