// scripts/build-site.mjs
// Último paso del build. Antes corren:
//   vite build                                   → dist/ (SPA de los enlaces de la app)
//   vite build --ssr src/entry-server.tsx ...    → dist-ssr/entry-server.js
//
// Este script:
//   1. guarda la SPA como dist/app.html (noindex): la usan /duel, /join, /friend
//      y /reto vía rewrite en vercel.json;
//   2. publica la hoja de estilos del sitio con hash;
//   3. escribe un HTML estático por página e idioma (+ 404.html y el alias
//      /eliminar-cuenta) y el sitemap.
// Si el contenido no pasa la auditoría (títulos repetidos, enlaces rotos...),
// el build falla a propósito.
import { readFileSync, writeFileSync, mkdirSync, rmSync, existsSync } from 'node:fs'
import { createHash } from 'node:crypto'
import { execSync } from 'node:child_process'
import { dirname, join } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..')
const DIST = join(ROOT, 'dist')
const SSR = join(ROOT, 'dist-ssr')

// ── 1. SPA ────────────────────────────────────────────────────────────────────
const spa = readFileSync(join(DIST, 'index.html'), 'utf8')
if (!spa.includes('<div id="root"></div>')) throw new Error('dist/index.html no parece la SPA de Vite')
writeFileSync(
  join(DIST, 'app.html'),
  spa.replace('<head>', '<head>\n  <meta name="robots" content="noindex, follow" />'),
)

// ── 2. CSS ────────────────────────────────────────────────────────────────────
// CSS escrito a mano, sin imports: basta con quitar comentarios y espacios.
const css = readFileSync(join(ROOT, 'src/site/site.css'), 'utf8')
  .replace(/\/\*[\s\S]*?\*\//g, '')
  .replace(/\s+/g, ' ')
  .replace(/\s*([{}:;,>])\s*/g, '$1')
  .replace(/;}/g, '}')
  .trim()
const hash = createHash('sha256').update(css).digest('hex').slice(0, 10)
const cssHref = `/assets/site-${hash}.css`
writeFileSync(join(DIST, cssHref), css)

// ── 3. Páginas ────────────────────────────────────────────────────────────────
const { buildPages, buildSitemap, auditContent } = await import(pathToFileURL(join(SSR, 'entry-server.js')).href)

const problems = auditContent()
if (problems.length) {
  throw new Error(`El contenido no pasa la auditoría SEO:\n  - ${problems.join('\n  - ')}`)
}

const pages = buildPages({
  cssHref,
  fontPreloads: ['/fonts/fredoka-latin.woff2', '/fonts/nunito-latin.woff2'],
})

for (const { path, html } of pages) {
  const file = path === '/' ? join(DIST, 'index.html')
    : path === '/404' ? join(DIST, '404.html')
    : join(DIST, path, 'index.html')
  mkdirSync(dirname(file), { recursive: true })
  writeFileSync(file, html)
}
console.log(`  site → ${pages.length} páginas estáticas`)

// ── 4. Sitemap ────────────────────────────────────────────────────────────────
// lastmod = último commit que tocó el contenido del sitio. Si ese contenido
// tiene cambios sin commitear (build local), la fecha del commit sería anterior
// al contenido real, así que se usa hoy. Sin git, se omite: un lastmod que
// cambia en cada build sin que cambie nada es peor que ninguno.
let lastmod
try {
  const git = (cmd) => execSync(cmd, { cwd: ROOT, stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim()
  const dirty = git('git status --porcelain -- src/site src/i18n') !== ''
  lastmod = dirty ? new Date().toISOString().slice(0, 10) : git('git log -1 --format=%cs -- src/site src/i18n') || undefined
} catch { /* sin git */ }
writeFileSync(join(DIST, 'sitemap.xml'), buildSitemap(lastmod))

if (existsSync(SSR)) rmSync(SSR, { recursive: true, force: true })
console.log('✅ sitio estático generado')
