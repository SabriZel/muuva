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

  // Si la vez pasada se terminó de bajar una versión nueva, se pone ahora,
  // antes de abrir la app, y nunca mientras alguien está anotando.
  async function ponerVersionNueva() {
    const registro = await trabajadores.getRegistration();
    if (!registro || !registro.waiting || !trabajadores.controller) return false;
    return new Promise((listo) => {
      let abierta = false;
      window.addEventListener('flutter-first-frame', () => (abierta = true), { once: true });
      // En un celular lento el cambio puede tardar: se abre igual, y si llega
      // antes de que se vea la app, se recarga con la versión nueva.
      let tarde = false;
      const espera = setTimeout(() => {
        tarde = true;
        listo(false);
      }, 6000);
      trabajadores.addEventListener(
        'controllerchange',
        () => {
          clearTimeout(espera);
          if (!tarde) listo(true);
          else if (!abierta) location.reload();
        },
        { once: true },
      );
      registro.waiting.postMessage('activar');
    });
  }

  async function abrir() {
    if (trabajadores) {
      const cambio = await ponerVersionNueva().catch(() => false);
      if (cambio) {
        location.reload();
        return;
      }
    }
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
