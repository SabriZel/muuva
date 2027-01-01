// Guarda Muuva en el celular para que abra sin señal.
// Lo arma tool/web/armar_sin_senal.mjs: no se edita en build/web.
//
// - Solo guarda los archivos de la app. Los datos de la finca están en la base
//   local (Drift) y lo del servidor (Supabase) nunca pasa por acá.
// - Cada archivo se guarda con su huella: una versión nueva baja solo lo que
//   cambió, y si la señal se corta, la próxima vez sigue donde quedó.
'use strict';

const CAJON = 'muuva-archivos';
/** ruta → huella SHA-256 (base64). La página de entrada es ''. */
const ARCHIVOS = new Map(__ARCHIVOS__);
const BASE = new URL('./', self.location.href);

const direccion = (ruta) =>
  new URL(ruta.split('/').map(encodeURIComponent).join('/'), BASE).href;
const llave = (ruta) =>
  `${direccion(ruta)}?huella=${encodeURIComponent(ARCHIVOS.get(ruta))}`;

async function bajar(cajon, ruta) {
  if (await cajon.match(llave(ruta))) return;
  const huella = ARCHIVOS.get(ruta);
  // La huella evita guardar un archivo de otra versión o una página de error.
  const respuesta = await fetch(direccion(ruta), {
    cache: 'no-cache',
    integrity: `sha256-${huella}`,
  });
  if (!respuesta.ok) throw new Error(`${ruta}: ${respuesta.status}`);
  await cajon.put(llave(ruta), respuesta);
}

async function guardarTodo() {
  const cajon = await caches.open(CAJON);
  const faltan = [...ARCHIVOS.keys()];
  const fila = async () => {
    while (faltan.length > 0) await bajar(cajon, faltan.shift());
  };
  await Promise.all([fila(), fila(), fila(), fila()]);
}

async function botarLoViejo() {
  const cajon = await caches.open(CAJON);
  const sirven = new Set([...ARCHIVOS.keys()].map(llave));
  for (const pedido of await cajon.keys()) {
    if (!sirven.has(pedido.url)) await cajon.delete(pedido);
  }
}

async function responder(ruta, pedido) {
  const cajon = await caches.open(CAJON);
  return (await cajon.match(llave(ruta))) ?? fetch(pedido);
}

self.addEventListener('install', (evento) => evento.waitUntil(guardarTodo()));

self.addEventListener('activate', (evento) =>
  evento.waitUntil(botarLoViejo().then(() => self.clients.claim())),
);

self.addEventListener('message', (evento) => {
  if (evento.data === 'activar') self.skipWaiting();
  // Qué versión de la app guarda este service worker (lo usa la prueba).
  if (evento.data === 'version') evento.ports[0]?.postMessage(ARCHIVOS.get('main.dart.js'));
});

self.addEventListener('fetch', (evento) => {
  const pedido = evento.request;
  if (pedido.method !== 'GET') return;
  const url = new URL(pedido.url);
  if (url.origin !== BASE.origin || !url.pathname.startsWith(BASE.pathname)) return;
  if (pedido.mode === 'navigate') {
    evento.respondWith(responder('', pedido));
    return;
  }
  const ruta = decodeURIComponent(url.pathname.slice(BASE.pathname.length));
  if (ARCHIVOS.has(ruta)) evento.respondWith(responder(ruta, pedido));
});
