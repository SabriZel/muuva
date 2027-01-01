# Entregar Muuva a la finca

Lista para pasar de `muuva-prueba` al ambiente real. Se hace en este orden. **Este repositorio es público:** acá no van nombres, correos, precios ni claves.

## 1 · Crear el ambiente real

- [x] En supabase.com, crear el proyecto `muuva-real` (plan gratis, región São Paulo). La contraseña de la base se guarda en un lugar seguro, nunca en el repositorio ni en el chat.
- [x] Aplicar las 6 migraciones de `supabase/migrations/` y comprobar que estén todas (31 dic 2026: tablas, políticas, permisos y disparadores iguales a `muuva-prueba`).
- [ ] **No** cargar la finca de ejemplo.
- [x] Correo, igual que en `muuva-prueba`: SMTP propio, código de 6 números y las dos plantillas (`supabase/templates/codigo.html`).
- [ ] *URL Configuration*: `https://muuva-app.pages.dev` y `bo.muuva.muuva://entrar`.
- [ ] Probar que el código le llegue a un correo que no sea del equipo de Supabase.

## 2 · Pasar la app al ambiente real

- [x] En cada celular y computadora donde se probó: esperar a que no quede nada por subir y **Cerrar sesión** en Ajustes. Lo de prueba no pasa al real.
- [x] Cambiar en GitHub los secretos `SUPABASE_URL` y `SUPABASE_ANON_KEY` por los de `muuva-real` (la clave *publishable*, nunca la *secret* ni la `service_role`).
- [x] Sacar una versión nueva (v0.2.0) y entrar: el código de 6 números llega y la finca quedó creada en `muuva-real` (1 ene 2027).
- [ ] Entrar también en la computadora y ver la misma finca.

Desde ese momento, la web y el APK publicados usan los datos reales. Para probar cambios queda `muuva-prueba` en la computadora, con `app/.env`.

- [ ] **Antes de cargar los animales:** en modo avión, cambiar el nombre de la finca, esperar unos minutos y volver a la señal. Tiene que subir solo y verse en la computadora.

## 3 · Cargar los animales

Lo hace el dueño de la finca, en la computadora, desde **Cargar desde Excel → Una copia de Toborochi**.

- [ ] Sacar de Toborochi una copia **del mismo día**. Desde ahí se anota solo en Muuva.
- [ ] Confirmar con la finca: siglas de los dueños, el adulto con identificación "0" y los terneros que decían "Marca: SI".
- [ ] Revisar la vista previa y cargar.
- [ ] Mirar el informe "Muuva y Toborochi": cada diferencia tiene que tener explicación.
- [ ] Esperar a que no quede nada por subir (las fotos tardan más).
- [ ] Contar en el campo un lote y compararlo con Muuva.

## 4 · Invitar al equipo

- [ ] Decidir el rol de cada persona. **Dueño** ve la plata; **Capataz**, **Peón** y **Veterinario** no ven precios.
- [ ] Ajustes → Equipo → Invitar, con el correo de cada uno, y avisarles: Muuva no manda ese aviso.
- [ ] Instalar la app con cada persona al lado, siguiendo la [guía de uso](guia-de-uso.md).
- [ ] Que cada una anote algo en modo avión y lo vea en otro celular al volver la señal.
- [ ] En un Android: anotar cuánto tarda en abrir y si la lista se mueve bien (cierra la Parte 15).

## 5 · El primer mes

- [ ] Anotar cada semana en [seguimiento](seguimiento.md).
- [ ] Cada semana, en la computadora: Mis animales → **Descargar Excel**, y guardarlo. El plan gratis de Supabase no hace copias de seguridad. Ese Excel trae la lista de animales, no toda su historia.
