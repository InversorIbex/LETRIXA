// Servidor estático local que imita el orden de resolución de Vercel
// (vercel.json) para probar `dist/` antes de desplegar:
//   1) redirecciones de idiomas antiguos y barra final → 308
//   2) fichero exacto            → /favicon.ico, /assets/x.css
//   3) directorio con index.html → /es, /es/letrixa   (páginas estáticas)
//   4) rewrites de la SPA        → /duel/..., /join/..., /friend/..., /reto → app.html
//   5) nada de lo anterior       → 404.html con estado 404
//
// No emula la redirección por Accept-Language de la raíz ni el proxy de
// /lexiblitz (otro proyecto). Uso: node scripts/serve-like-vercel.mjs [puerto]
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
  '.txt': 'text/plain; charset=utf-8', '.map': 'application/json', '.woff2': 'font/woff2',
}

const SPA = /^\/(duel|join|friend)\/.+|^\/((es|fr|de|it|pt|nl|id|tr|pl)\/)?reto$/

function redirectFor(url) {
  if (url.length > 1 && url.endsWith('/')) return url.replace(/\/+$/, '')
  const m = url.match(/^\/(en|en-us|en-gb|pt-br|pt-pt)(\/.*)?$/)
  if (m) return (m[1].startsWith('pt') ? '/pt' : '') + (m[2] ?? '') || '/'
  return null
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
  const url = decodeURIComponent((req.url ?? '/').split('?')[0])

  const to = redirectFor(url)
  if (to) {
    res.writeHead(308, { Location: to })
    return res.end()
  }

  // Sin `..` fuera de dist.
  const target = join(DIST, normalize(url).replace(/^(\.\.[/\\])+/, ''))
  let file = await tryFile(target)
  let status = 200
  if (!file && SPA.test(url)) file = join(DIST, 'app.html')
  if (!file) {
    file = join(DIST, '404.html')
    status = 404
  }

  try {
    const body = await readFile(file)
    res.writeHead(status, {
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
