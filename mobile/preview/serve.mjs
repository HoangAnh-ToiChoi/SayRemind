// Phục vụ mobile/build/web ở máy mình để xem thử giao diện. Chạy: node mobile/preview/serve.mjs
import { createReadStream } from 'node:fs';
import { stat } from 'node:fs/promises';
import { createServer } from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const HOST = '127.0.0.1';
const PORT = 5173;
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../build/web');

const TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff2': 'font/woff2',
};

/** Đường dẫn file ứng với URL; null nếu URL hỏng hoặc thoát ra ngoài ROOT. */
function resolveInRoot(url) {
  let pathname;
  try {
    pathname = decodeURIComponent(url.split(/[?#]/)[0]);
  } catch {
    return null;
  }
  if (pathname.includes('\0')) return null;
  const file = path.join(ROOT, pathname);
  const relative = path.relative(ROOT, file);
  const escaped = relative === '..' || relative.startsWith(`..${path.sep}`) || path.isAbsolute(relative);
  return escaped ? null : file;
}

async function isFile(file) {
  try {
    return (await stat(file)).isFile();
  } catch {
    return false;
  }
}

function reply(res, status, message) {
  res.writeHead(status, { 'Content-Type': 'text/plain; charset=utf-8' });
  res.end(message);
}

async function handle(req, res) {
  if (req.method !== 'GET' && req.method !== 'HEAD') return reply(res, 405, 'Chỉ nhận GET');
  const requested = resolveInRoot(req.url);
  if (!requested) return reply(res, 400, 'Đường dẫn không hợp lệ');

  // Đường dẫn của app (không phải file) thì trả index.html
  const file = (await isFile(requested)) ? requested : path.join(ROOT, 'index.html');
  if (!(await isFile(file))) {
    return reply(res, 404, 'Chưa build: trong mobile/ chạy flutter build web -t preview/main_preview.dart');
  }

  res.writeHead(200, {
    'Content-Type': TYPES[path.extname(file)] ?? 'application/octet-stream',
    'Cache-Control': 'no-store',
  });
  if (req.method === 'HEAD') return res.end();
  createReadStream(file).on('error', () => res.destroy()).pipe(res);
}

createServer((req, res) => {
  handle(req, res).catch(() => res.destroy());
}).listen(PORT, HOST, () => {
  process.stdout.write(`Xem thử: http://${HOST}:${PORT}/\n`);
});
