{{flutter_js}}
{{flutter_build_config}}

// Arranque de Muuva en la web.
//
// "sin_senal.js" guarda la app entera en el celular para que abra sin internet
// (el service worker de Flutter ya no lo hace). Lo arma, después de
// `flutter build web`, `tool/web/armar_sin_senal.mjs`. Con `flutter run` no
// existe: el registro falla y la app abre igual.
(() => {
  const trabajadores = navigator.serviceWorker;

  function guardarParaSinSenal() {
    trabajadores
      .register('sin_senal.js', { updateViaCache: 'none' })
      .catch((e) => console.info('Muuva: esta vez no se guardó para abrir sin señal.', e));
  }

  // Cambiar de versión es cambiar de service worker. Si pasa antes de que se
  // vea la app, se recarga: así nunca queda abierta la anterior. Con la app ya
  // a la vista no se toca nada (alguien puede estar anotando). La primera vez
  // no hay versión anterior, y no se recarga.
  let abierta = false;
  window.addEventListener('flutter-first-frame', () => (abierta = true), { once: true });
  if (trabajadores?.controller) {
    trabajadores.addEventListener('controllerchange', () => {
      if (!abierta) location.reload();
    }, { once: true });
  }

  // Si la vez pasada se terminó de bajar una versión nueva, se pone ahora.
  // Puede estar esperando, o haber empezado a ponerse sola al cerrarse la
  // página anterior: en los dos casos se espera el cambio y se recarga.
  async function ponerVersionNueva() {
    const anterior = trabajadores.controller;
    if (!anterior) return;
    const registro = await trabajadores.getRegistration();
    // Si la página ya la maneja la versión activa no hay nada que esperar,
    // aunque Safari la deje como "activating" para siempre.
    const cambiando = !!registro?.active && registro.active !== anterior;
    if (!registro?.waiting && !cambiando) return;
    // Safari a veces no avisa del cambio (o pierde el pedido): se mira cada
    // medio segundo cómo va y se vuelve a pedir, sin depender del aviso.
    for (let vez = 0; vez < 12; vez++) {
      registro.waiting?.postMessage('activar');
      await new Promise((listo) => setTimeout(listo, 500));
      if (!registro.waiting && registro.active !== anterior) {
        location.reload();
        await new Promise(() => {}); // se está recargando: no abrir la anterior
      }
    }
    // En un celular lento puede tardar más: pasados 6 segundos se abre igual.
  }

  async function abrir() {
    if (trabajadores) await ponerVersionNueva().catch(() => {});
    await _flutter.loader.load({
      // Un solo CanvasKit para todos: es el que queda guardado en el celular.
      config: { canvasKitVariant: 'full' },
    });
    if (trabajadores) {
      guardarParaSinSenal();
      // Si se cortó la señal a mitad de la bajada, sigue cuando vuelve.
      window.addEventListener('online', guardarParaSinSenal);
    }
  }

  abrir();
})();
