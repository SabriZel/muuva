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
  // página anterior: en los dos casos se espera el cambio, que recarga.
  async function ponerVersionNueva() {
    const anterior = trabajadores.controller;
    if (!anterior) return;
    const registro = await trabajadores.getRegistration();
    const esperando = registro?.waiting;
    const cambiando =
      registro?.active?.state === 'activating' || anterior.state === 'redundant';
    if (!esperando && !cambiando) return;
    esperando?.postMessage('activar');
    // En un celular lento puede tardar: pasado este tiempo se abre igual.
    await new Promise((listo) => setTimeout(listo, 6000));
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
