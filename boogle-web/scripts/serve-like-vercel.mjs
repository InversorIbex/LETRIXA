// Servidor estático local que imita el orden de resolución de Vercel:
//   1) fichero exacto            → /favicon.ico, /assets/x.js
//   2) directorio con index.html → /es, /pl        (las páginas prerenderizadas)
//   3) fallback a /index.html    → /es/reto, /duel/... (rutas del SPA)
//
// `npx serve dist` falla en el paso 3 y `npx serve dist -s` se salta el 2, así
// que ninguno de los dos refleja lo que hará producción. Uso:
//   node scripts/serve-like-vercel.mjs [puerto]
import { createServer } from 'node:http'
import { readFile, stat } from 'node:fs/promises'
import { join, extname, normalize } from 'node:path'
import { fileURLToPath } from 'node:url'

const DIST = join(fileURLToPath(new URL('..', import.meta.url)), 'dist')
const PORT = Number(process.argv[2] ?? 4321)

const TYPES = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8', '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml', '.png': 'image/png', '.jpg': 'image/jpeg',
  '.webp': 'image/webp', '.ico': 'image/x-icon', '.xml': 'application/xml; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8', '.map': 'application/json',
}

async function tryFile(p) {
  try {
    const s = await stat(p)
    if (s.isFile()) return p
    if (s.isDirectory()) {
      const idx = join(p, 'index.html')
      if ((await stat(idx)).isFile()) return idx
    }
  } catch { /* no existe */ }
  return null
}

createServer(async (req, res) => {
  // Sin `..` fuera de dist.
  const url = decodeURIComponent((req.url ?? '/').split('?')[0])
  const target = join(DIST, normalize(url).replace(/^(\.\.[/\\])+/, ''))

  const file = (await tryFile(target)) ?? join(DIST, 'index.html')
  try {
    const body = await readFile(file)
    res.writeHead(200, {
      'Content-Type': TYPES[extname(file)] ?? 'application/octet-stream',
      'Cache-Control': 'no-store',
    })
    res.end(body)
  } catch {
    res.writeHead(404, { 'Content-Type': 'text/plain' })
    res.end('404')
  }
}).listen(PORT, '0.0.0.0', () => {
  console.log(`dist/ servido como en Vercel → http://localhost:${PORT}`)
})
