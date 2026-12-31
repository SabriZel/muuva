// Arma build/web/sin_senal.js con la lista de archivos que hacen falta para
// abrir Muuva sin señal. Se corre después de `flutter build web`:
//   node tool/web/armar_sin_senal.mjs [build/web]
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const carpeta = process.argv[2] ?? 'build/web';
const aqui = dirname(fileURLToPath(import.meta.url));

const noHaceFalta = [
  /^sin_senal\.js$/,
  /^flutter_service_worker\.js$/,
  /^flutter\.js$/, // ya va dentro de flutter_bootstrap.js
  /^\./,
  /^_(headers|redirects)$/,
  /\.(symbols|map)$/,
  /^assets\/NOTICES$/,
  // De CanvasKit, solo el completo (ver web/flutter_bootstrap.js).
  /^canvaskit\/(?!canvaskit\.(js|wasm)$)/,
];

const rutas = readdirSync(carpeta, { recursive: true, withFileTypes: true })
  .filter((a) => a.isFile())
  .map((a) => relative(carpeta, join(a.parentPath, a.name)).split(sep).join('/'))
  .filter((r) => !noHaceFalta.some((n) => n.test(r)))
  .sort();

for (const ruta of [
  'index.html',
  'flutter_bootstrap.js',
  'main.dart.js',
  'sqlite3.wasm',
  'drift_worker.js',
  'canvaskit/canvaskit.js',
  'canvaskit/canvaskit.wasm',
]) {
  if (!rutas.includes(ruta)) throw new Error(`Falta ${ruta} en ${carpeta}`);
}
const arranque = readFileSync(join(carpeta, 'flutter_bootstrap.js'), 'utf8');
if (!/"useLocalCanvasKit":\s*true/.test(arranque)) {
  throw new Error('Arma la web con --no-web-resources-cdn: sin señal no se puede bajar CanvasKit.');
}

let bytes = 0;
const archivos = rutas.map((ruta) => {
  const datos = readFileSync(join(carpeta, ruta));
  bytes += datos.length;
  const huella = createHash('sha256').update(datos).digest('base64');
  // Cloudflare manda /index.html a /: se guarda la dirección final.
  return [ruta === 'index.html' ? '' : ruta, huella];
});

const plantilla = readFileSync(join(aqui, 'sin_senal.plantilla.js'), 'utf8');
if (!plantilla.includes('__ARCHIVOS__')) throw new Error('La plantilla no tiene __ARCHIVOS__');
const salida = join(carpeta, 'sin_senal.js');
const repetido = existsSync(salida) ? ' (reemplaza al anterior)' : '';
writeFileSync(salida, plantilla.replace('__ARCHIVOS__', () => JSON.stringify(archivos, null, 1)));
console.log(`sin_senal.js: ${archivos.length} archivos, ${(bytes / 1e6).toFixed(1)} MB${repetido}`);
