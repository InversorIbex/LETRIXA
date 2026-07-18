// scripts/prerender-seo.mjs
// Prerender "de cabecera": tras `vite build`, genera dist/<idioma>/index.html por
// cada uno de los 12 locales, con el <title>, description, canonical, hreflang,
// <html lang> y Open Graph YA incrustados en el HTML. Así los crawlers que NO
// ejecutan JS (y herramientas como technicalseo) ven una URL indexable por
// idioma con su canónica propia, en vez de todas apuntando a "/".
//
// El cuerpo sigue siendo el SPA (React lo renderiza); lo que se prerenderiza es
// el <head>, que es lo crítico para SEO. Vercel sirve dist/<lang>/index.html de
// forma estática (los ficheros ganan a los rewrites), así que /es, /it, ...
// devuelven cada uno su HTML.
//
// A prueba de fallos: si algo va mal, avisa pero NO rompe el build (exit 0).
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const SITE = 'https://letrixa.app'
const __dirname = dirname(fileURLToPath(import.meta.url))
const ROOT = join(__dirname, '..')
const DIST = join(ROOT, 'dist')

// [code URL, htmlLang, fichero de contenido] — igual que src/i18n/locales.ts.
const LOCALES = [
  ['es', 'es', 'es'], ['en-US', 'en-US', 'en'], ['en-GB', 'en-GB', 'en'],
  ['fr', 'fr', 'fr'], ['de', 'de', 'de'], ['it', 'it', 'it'],
  ['pt-BR', 'pt-BR', 'pt'], ['pt-PT', 'pt-PT', 'pt'], ['nl', 'nl', 'nl'],
  ['id', 'id', 'id'], ['tr', 'tr', 'tr'], ['pl', 'pl', 'pl'],
]

function esc(s) {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;')
    .replace(/>/g, '&gt;').replace(/"/g, '&quot;')
}

function seoOf(content) {
  const src = readFileSync(join(ROOT, 'src/i18n/translations', `${content}.ts`), 'utf8')
  const block = src.match(/seo:\s*\{([\s\S]*?)\}/)[1]
  const grab = (k) => block.match(new RegExp(`${k}:\\s*'((?:[^'\\\\]|\\\\.)*)'`))[1]
    .replace(/\\'/g, "'")
  return { title: grab('title'), desc: grab('description') }
}

try {
  const alternates =
    LOCALES.map(([code, hl]) =>
      `  <link rel="alternate" hreflang="${hl}" href="${SITE}/${code.toLowerCase()}" />`
    ).join('\n') +
    `\n  <link rel="alternate" hreflang="x-default" href="${SITE}/" />`

  const base = readFileSync(join(DIST, 'index.html'), 'utf8')

  const withAlternates = (html) =>
    html.replace(/(<link rel="canonical"[^>]*>)/, `$1\n${alternates}`)

  // Raíz: mantiene canonical "/" y añade los hreflang.
  writeFileSync(join(DIST, 'index.html'), withAlternates(base))

  for (const [code, hl, content] of LOCALES) {
    const { title, desc } = seoOf(content)
    const canonical = `${SITE}/${code.toLowerCase()}`
    let html = base
    html = html.replace(/<html lang="[^"]*"/, `<html lang="${hl}"`)
    html = html.replace(/<title>[\s\S]*?<\/title>/, `<title>${esc(title)}</title>`)
    html = html.replace(/(<meta name="description" content=")[^"]*(")/, `$1${esc(desc)}$2`)
    html = html.replace(/(<link rel="canonical" href=")[^"]*(")/, `$1${canonical}$2`)
    html = html.replace(/(<meta property="og:url" content=")[^"]*(")/, `$1${canonical}$2`)
    html = html.replace(/(<meta property="og:title" content=")[^"]*(")/, `$1${esc(title)}$2`)
    html = html.replace(/(<meta property="og:description" content=")[^"]*(")/, `$1${esc(desc)}$2`)
    html = html.replace(/(<meta property="og:locale" content=")[^"]*(")/, `$1${hl.replace('-', '_')}$2`)
    html = withAlternates(html)

    const dir = join(DIST, code.toLowerCase())
    mkdirSync(dir, { recursive: true })
    writeFileSync(join(dir, 'index.html'), html)
    console.log(`  prerender SEO → /${code.toLowerCase()}`)
  }
  console.log('✅ SEO prerender OK')
} catch (e) {
  console.warn('⚠️  prerender-seo falló (no bloquea el build):', e.message)
}
