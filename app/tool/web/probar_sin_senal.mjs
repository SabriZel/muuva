// Prueba que la web armada abre sin señal, en Chrome y en el motor de Safari:
//   1. abre con señal y espera a que la app quede guardada;
//   2. apaga el servidor, cierra la página y la abre de nuevo;
//   3. publica versiones nuevas y comprueba que cada una se pone en la apertura siguiente.
//   node probar_sin_senal.mjs <carpeta web armada> <carpeta de capturas>
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { appendFileSync, cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, statSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { dirname, extname, join, normalize, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium, webkit } from 'playwright';

const [origen, capturas] = [resolve(process.argv[2]), resolve(process.argv[3] ?? 'capturas')];
/** Cuántas veces se cambia de versión: el cambio depende de tiempos y una sola no alcanza. */
const CAMBIOS = Number(process.env.CAMBIOS ?? 5);
const aqui = dirname(fileURLToPath(import.meta.url));
mkdirSync(capturas, { recursive: true });

const tipos = {
  '.html': 'text/html; charset=utf-8', '.js': 'application/javascript', '.json': 'application/json',
  '.wasm': 'application/wasm', '.png': 'image/png', '.svg': 'image/svg+xml', '.ttf': 'font/ttf',
};

/** Servidor parecido a Cloudflare Pages: lo que no existe devuelve la página de entrada. */
function servidor(carpeta, puerto = 0) {
  const s = createServer((pedido, respuesta) => {
    const ruta = decodeURIComponent(new URL(pedido.url, 'http://x').pathname);
    if (ruta === '/index.html') return respuesta.writeHead(308, { location: '/' }).end();
    let archivo = join(carpeta, normalize(ruta));
    if (!existsSync(archivo) || statSync(archivo).isDirectory()) archivo = join(carpeta, 'index.html');
    respuesta.writeHead(200, {
      'content-type': tipos[extname(archivo)] ?? 'application/octet-stream',
      'cache-control': 'public, max-age=0, must-revalidate',
    });
    respuesta.end(readFileSync(archivo));
  });
  return new Promise((listo) => s.listen(puerto, '127.0.0.1', () => listo(s)));
}
const apagar = (s) => new Promise((listo) => { s.close(listo); s.closeAllConnections(); });

function exigir(condicion, mensaje) {
  if (!condicion) throw new Error(mensaje);
  console.log(`  bien: ${mensaje}`);
}

async function abrir(contexto, url) {
  const pagina = await contexto.newPage();
  pagina.on('console', (m) => ['error', 'warning'].includes(m.type()) && console.log(`  [${m.type()}] ${m.text()}`));
  pagina.on('pageerror', (e) => console.log(`  [falla] ${e.message}`));
  await pagina.goto(url, { waitUntil: 'commit', timeout: 20000 });
  await pagina.waitForFunction(() => window.primerCuadro === true, null, { timeout: 45000 });
  await pagina.waitForTimeout(2000); // que lea la base local y dibuje
  return pagina;
}

/**
 * Espera a que la versión nueva termine de bajar y quede lista para ponerse.
 * No sirve `waitForFunction`: no espera las promesas, las toma por un sí, y el
 * servidor se apagaba a veces con la versión a medio bajar.
 */
async function esperarVersion(pagina, esperada) {
  const limite = Date.now() + 30000;
  let lista;
  while (Date.now() < limite) {
    lista = await pagina.evaluate(async () => {
      const r = await navigator.serviceWorker.getRegistration();
      if (!r?.waiting) return null;
      return Promise.race([
        new Promise((listo) => {
          const canal = new MessageChannel();
          canal.port1.onmessage = (e) => listo(e.data);
          r.waiting.postMessage('version', [canal.port2]);
        }),
        new Promise((listo) => setTimeout(() => listo('no contesta'), 3000)),
      ]);
    });
    if (lista === esperada) return;
    await pagina.waitForTimeout(200);
  }
  throw new Error(`la versión nueva no terminó de bajar (en espera: ${lista})`);
}

async function probar(nombre, motor) {
  console.log(nombre);
  const carpeta = mkdtempSync(join(tmpdir(), 'muuva-web-'));
  cpSync(origen, carpeta, { recursive: true });
  let s = await servidor(carpeta);
  const puerto = s.address().port;
  const url = `http://127.0.0.1:${puerto}/`;
  const contexto = await motor.launchPersistentContext(mkdtempSync(join(tmpdir(), 'muuva-perfil-')), {
    viewport: { width: 390, height: 844 },
  });
  try {
    await contexto.addInitScript(() =>
      window.addEventListener('flutter-first-frame', () => (window.primerCuadro = true)));
    // Diario de cada apertura: qué service worker manda y cuándo cambia. Pasa
    // las recargas (sessionStorage) y se muestra si algo salió raro.
    await contexto.addInitScript(() => {
      const sw = navigator.serviceWorker;
      if (!sw) return;
      const anotar = async (que) => {
        const ms = Math.round(performance.now());
        const controla = sw.controller;
        const estado = controla?.state;
        const r = await sw.getRegistration();
        const linea = `${que}@${ms} controla=${estado} activo=${r?.active?.state}` +
          ` mismo=${r?.active === controla} espera=${r?.waiting?.state}`;
        sessionStorage.diario = `${sessionStorage.diario ?? ''}\n      ${linea}`;
      };
      anotar('inicio');
      sw.addEventListener('controllerchange', () => anotar('cambio'));
      window.addEventListener('flutter-first-frame', () => anotar('cuadro'));
      for (const ms of [50, 150, 400, 1000, 3000, 6500]) setTimeout(() => anotar('reloj'), ms);
    });

    let pagina = await abrir(contexto, url);
    await pagina.evaluate(() => navigator.serviceWorker.ready.then(() => true));
    await pagina.screenshot({ path: join(capturas, `${nombre}-1-con-senal.png`) });
    exigir(true, 'abre con señal y queda guardada');
    await pagina.close();

    await apagar(s);
    let cortado = false;
    await fetch(url).catch(() => (cortado = true));
    exigir(cortado, 'el servidor está apagado');
    pagina = await abrir(contexto, url);
    await pagina.screenshot({ path: join(capturas, `${nombre}-2-sin-senal.png`) });
    exigir(true, 'cerrada y abierta de nuevo sin señal');
    await pagina.close();
    pagina = await abrir(contexto, `${url}?code=prueba#/animales`);
    exigir(true, 'abre sin señal también desde otra dirección');
    await pagina.close();

    const version = () => pagina.evaluate(() => window.versionDePrueba ?? 1);
    for (let nueva = 2; nueva <= CAMBIOS + 1; nueva++) {
      appendFileSync(join(carpeta, 'main.dart.js'), `\nwindow.versionDePrueba = ${nueva};\n`);
      execFileSync(process.execPath, [join(aqui, 'armar_sin_senal.mjs'), carpeta], { stdio: 'inherit' });
      s = await servidor(carpeta, puerto);
      pagina = await abrir(contexto, url);
      exigir((await version()) === nueva - 1, `no cambia a la versión ${nueva} con la app abierta`);
      const esperada = createHash('sha256')
        .update(readFileSync(join(carpeta, 'main.dart.js'))).digest('base64');
      await esperarVersion(pagina, esperada);
      await pagina.close();
      await apagar(s);
      const inicio = Date.now();
      pagina = await abrir(contexto, url);
      console.log(`  ${nombre}: abrió en ${Date.now() - inicio} ms`);
      const tardo = Date.now() - inicio;
      const diario = await pagina.evaluate(() => sessionStorage.diario);
      if ((await version()) !== nueva || tardo > 6000 || diario.includes('mismo=false')) {
        const visto = await pagina.evaluate(async () => {
          const r = await navigator.serviceWorker.getRegistration();
          const preguntar = (w) => w && Promise.race([
            new Promise((listo) => {
              const canal = new MessageChannel();
              canal.port1.onmessage = (e) => listo(e.data);
              w.postMessage('version', [canal.port2]);
            }),
            new Promise((listo) => setTimeout(() => listo('no contesta'), 3000)),
          ]);
          const texto = await fetch('main.dart.js').then((x) => x.text(), (e) => `${e}`);
          const guardadas = (await (await caches.open('muuva-archivos')).keys())
            .map((p) => new URL(p.url)).filter((u) => u.pathname.endsWith('/main.dart.js'))
            .map((u) => u.searchParams.get('huella'));
          return {
            corre: window.versionDePrueba ?? 1, entrega: texto.slice(-30).trim(), guardadas,
            controla: await preguntar(navigator.serviceWorker.controller),
            activo: await preguntar(r?.active), espera: await preguntar(r?.waiting),
          };
        });
        console.log(`  diario de ${nombre}, versión ${nueva}:${diario}`);
        console.log(`  visto en ${nombre}: ${JSON.stringify({ esperada, ...visto })}`);
      }
      exigir((await version()) === nueva, `la versión ${nueva} se pone en la apertura siguiente, incluso sin señal`);
      await pagina.close();
    }
  } finally {
    await contexto.close();
    if (s.listening) await apagar(s);
  }
}

const resultados = await Promise.allSettled([probar('chrome', chromium), probar('safari', webkit)]);
for (const r of resultados) if (r.status === 'rejected') console.error(r.reason);
process.exit(resultados.some((r) => r.status === 'rejected') ? 1 : 0);
