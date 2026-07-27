// scripts/prerender-seo.mjs
// Prerender de SEO: tras `vite build`, genera dist/<idioma>/index.html por cada
// uno de los 12 locales con el <head> Y EL CONTENIDO ya incrustados en el HTML.
//
// Por qué el contenido y no sólo el <head>: la home es un SPA, así que lo único
// que había en el HTML servido era `<div id="root"></div>`. Un rastreador que no
// ejecuta JavaScript veía una página vacía, y Google —aunque renderiza— lo hace
// en una segunda pasada y con menos confianza. Para pelear por términos como
// "juego de palabras" hay que servir el texto en el HTML inicial.
//
// El contenido sale de los MISMOS ficheros de traducción que usa React
// (src/i18n/translations), así que lo que ve el rastreador es exactamente lo que
// ve el usuario: nada de cloaking. React sustituye este bloque al montar.
//
// Node 22.18+ importa .ts directamente (type stripping), así que se leen los
// objetos reales en vez de sacarlos con expresiones regulares.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { LOCALES } from '../src/i18n/locales.ts'
// Uno a uno y con extensión: el barrel translations/index.ts usa imports sin
// extensión ("./es"), que Vite resuelve pero Node ESM no.
import { es } from '../src/i18n/translations/es.ts'
import { en } from '../src/i18n/translations/en.ts'
import { fr } from '../src/i18n/translations/fr.ts'
import { de } from '../src/i18n/translations/de.ts'
import { it } from '../src/i18n/translations/it.ts'
import { pt } from '../src/i18n/translations/pt.ts'
import { nl } from '../src/i18n/translations/nl.ts'
import { id } from '../src/i18n/translations/id.ts'
import { tr } from '../src/i18n/translations/tr.ts'
import { pl } from '../src/i18n/translations/pl.ts'

const translations = { es, en, fr, de, it, pt, nl, id, tr, pl }

const SITE = 'https://www.letrixa.app'
const PLAY = 'https://play.google.com/store/apps/details?id=com.letrixa.app'
const __dirname = dirname(fileURLToPath(import.meta.url))
const ROOT = join(__dirname, '..')
const DIST = join(ROOT, 'dist')

const esc = (s) =>
  String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;')
    .replace(/>/g, '&gt;').replace(/"/g, '&quot;')

/** Ruta pública de un locale: 'es' → /es, 'en-US' → /en-us. */
const pathOf = (code) => `/${code.toLowerCase()}`

// ── Contenido estático ────────────────────────────────────────────────────────
// Estilos en línea (no clases Tailwind): este HTML se genera después del build,
// así que el JIT de Tailwind nunca vería sus clases y saldría sin estilo durante
// el instante previo a que React monte.
const S = {
  wrap: 'max-width:1100px;margin:0 auto;padding:32px 20px;font-family:Nunito,system-ui,sans-serif;color:#e9e9f5;background:#070714',
  h1: 'font-family:Righteous,Impact,sans-serif;font-size:clamp(38px,9vw,96px);line-height:.95;letter-spacing:4px;margin:0 0 8px;color:#2ec4b6',
  tag: 'display:block;font-family:Righteous,sans-serif;font-size:clamp(22px,3vw,34px);font-weight:400;line-height:1.15;color:#e9e9f5;margin-top:18px',
  lead: 'font-size:18px;line-height:1.6;color:#a9a9c4;max-width:640px;margin:18px 0 28px',
  h2: 'font-size:clamp(28px,4vw,44px);font-weight:900;line-height:1.15;margin:56px 0 10px;color:#e9e9f5',
  h3: 'font-size:19px;font-weight:800;margin:22px 0 6px;color:#2ec4b6',
  p: 'font-size:16px;line-height:1.6;color:#a9a9c4;margin:0 0 10px',
  ul: 'margin:0 0 14px 20px;color:#a9a9c4;line-height:1.7',
  cta: 'display:inline-block;padding:14px 26px;border-radius:14px;background:#2ec4b6;color:#06121a;font-weight:800;text-decoration:none',
  nav: 'margin-top:48px;padding-top:20px;border-top:1px solid rgba(255,255,255,.08);color:#7d7da0;font-size:14px',
  a: 'color:#63c8ff',
}

function bodyFor(t, locale) {
  const p = pathOf(locale.code)
  const modes = t.modes.list.map((m) => `
      <article>
        <h3 style="${S.h3}">${esc(m.title)}</h3>
        <p style="${S.p}"><strong>${esc(m.tag)}</strong> — ${esc(m.desc)}</p>
        <ul style="${S.ul}">${m.features.map((f) => `<li>${esc(f)}</li>`).join('')}</ul>
      </article>`).join('')

  const feats = t.features.list.map((f) =>
    `<li><strong>${esc(f.title)}</strong> — ${esc(f.desc)}</li>`).join('')

  const faq = t.faq.items.map((i) => `
      <div>
        <h3 style="${S.h3}">${esc(i.q)}</h3>
        <p style="${S.p}">${esc(i.a)}</p>
      </div>`).join('')

  // Enlaces entre idiomas: dan a Google rutas de rastreo a las 12 versiones
  // sin depender de que ejecute el selector de idioma en JS.
  const langNav = LOCALES.filter((l) => l.code !== locale.code)
    .map((l) => `<a style="${S.a}" href="${pathOf(l.code)}" hreflang="${l.htmlLang}">${esc(l.name)}</a>`)
    .join(' · ')

  return `<div style="${S.wrap}">
    <h1 style="margin:0">
      <span style="${S.h1}">LETRIXA</span>
      <span style="${S.tag}">${esc(t.hero.titleLine1)}<br />${esc(t.hero.titleLine2)}</span>
    </h1>
    <p style="${S.lead}">${esc(t.hero.desc)}</p>
    <p><a style="${S.cta}" href="${PLAY}" rel="noopener">${esc(t.playStore.label)} ${esc(t.playStore.googlePlay)}</a></p>

    <h2 style="${S.h2}">${esc(t.modes.titleStart)}${esc(t.modes.titleHighlight)}</h2>
    <p style="${S.p}">${esc(t.modes.lead)}</p>
    ${modes}

    <h2 style="${S.h2}">${esc(t.showcase.titleStart)}${esc(t.showcase.titleHighlight)}</h2>
    <p style="${S.p}">${esc(t.showcase.desc)}</p>
    <ul style="${S.ul}">${t.showcase.items.map((i) => `<li>${esc(i)}</li>`).join('')}</ul>

    <h2 style="${S.h2}">${esc(t.features.titleLine1)} ${esc(t.features.titleLine2)}</h2>
    <p style="${S.p}">${esc(t.features.lead)}</p>
    <ul style="${S.ul}">${feats}</ul>

    <h2 style="${S.h2}">${esc(t.premium.titleLine1)} ${esc(t.premium.titleLine2)}</h2>
    <p style="${S.p}">${esc(t.premium.desc)}</p>

    <h2 style="${S.h2}">${esc(t.faq.title)}</h2>
    ${faq}

    <h2 style="${S.h2}">${esc(t.finalCta.titleStart)}${esc(t.finalCta.titleHighlight)}</h2>
    <p style="${S.p}">${esc(t.finalCta.desc)}</p>
    <p><a style="${S.cta}" href="${PLAY}" rel="noopener">${esc(t.nav.download)}</a></p>

    <nav style="${S.nav}">
      <p><a style="${S.a}" href="${p}/privacy">${esc(t.footer.privacy)}</a> · <a style="${S.a}" href="${p}/terms">${esc(t.footer.terms)}</a></p>
      <p style="margin-top:10px">${langNav}</p>
    </nav>
  </div>`
}

/** FAQPage: es el marcado que puede dar resultados enriquecidos en Google. */
function faqJsonLd(t, canonical) {
  return JSON.stringify({
    '@context': 'https://schema.org',
    '@type': 'FAQPage',
    '@id': `${canonical}#faq`,
    mainEntity: t.faq.items.map((i) => ({
      '@type': 'Question',
      name: i.q,
      acceptedAnswer: { '@type': 'Answer', text: i.a },
    })),
  })
}

// ── Generación ────────────────────────────────────────────────────────────────
const alternates =
  LOCALES.map((l) =>
    `  <link rel="alternate" hreflang="${l.htmlLang}" href="${SITE}${pathOf(l.code)}" />`
  ).join('\n') +
  `\n  <link rel="alternate" hreflang="x-default" href="${SITE}/" />`

const base = readFileSync(join(DIST, 'index.html'), 'utf8')

if (!base.includes('<div id="root"></div>')) {
  throw new Error('no se encuentra <div id="root"></div> en dist/index.html')
}

function build(html, { title, desc, canonical, htmlLang, ogLocale, t }) {
  let out = html
  out = out.replace(/<html lang="[^"]*"/, `<html lang="${htmlLang}"`)
  out = out.replace(/<title>[\s\S]*?<\/title>/, `<title>${esc(title)}</title>`)
  out = out.replace(/(<meta name="description" content=")[^"]*(")/, `$1${esc(desc)}$2`)
  out = out.replace(/(<meta name="keywords" content=")[^"]*(")/, `$1${esc(t.seo.keywords)}$2`)
  out = out.replace(/(<link rel="canonical" href=")[^"]*(")/, `$1${canonical}$2`)
  out = out.replace(/(<meta property="og:url" content=")[^"]*(")/, `$1${canonical}$2`)
  out = out.replace(/(<meta property="og:title" content=")[^"]*(")/, `$1${esc(title)}$2`)
  out = out.replace(/(<meta property="og:description" content=")[^"]*(")/, `$1${esc(desc)}$2`)
  out = out.replace(/(<meta property="og:locale" content=")[^"]*(")/, `$1${ogLocale}$2`)
  out = out.replace(/(<meta name="twitter:title" content=")[^"]*(")/, `$1${esc(title)}$2`)
  out = out.replace(/(<meta name="twitter:description" content=")[^"]*(")/, `$1${esc(desc)}$2`)
  // hreflang + FAQ justo detrás de la canónica.
  out = out.replace(
    /(<link rel="canonical"[^>]*>)/,
    `$1\n${alternates}\n  <script type="application/ld+json">${faqJsonLd(t, canonical)}</script>`
  )
  return out
}

let count = 0

// Raíz (x-default, contenido en inglés).
{
  const t = translations.en
  writeFileSync(
    join(DIST, 'index.html'),
    build(base, {
      title: t.seo.title, desc: t.seo.description,
      canonical: `${SITE}/`, htmlLang: 'en', ogLocale: 'en_GB', t,
    }).replace('<div id="root"></div>', `<div id="root">${bodyFor(t, LOCALES.find((l) => l.code === 'en-GB'))}</div>`)
  )
  count++
}

for (const locale of LOCALES) {
  const t = translations[locale.content]
  const canonical = `${SITE}${pathOf(locale.code)}`
  const html = build(base, {
    title: t.seo.title, desc: t.seo.description, canonical,
    htmlLang: locale.htmlLang, ogLocale: locale.htmlLang.replace('-', '_'), t,
  }).replace('<div id="root"></div>', `<div id="root">${bodyFor(t, locale)}</div>`)

  const dir = join(DIST, locale.code.toLowerCase())
  mkdirSync(dir, { recursive: true })
  writeFileSync(join(dir, 'index.html'), html)
  console.log(`  prerender → ${pathOf(locale.code)} (${(html.length / 1024).toFixed(0)} kB)`)
  count++
}

// ── Sitemap ───────────────────────────────────────────────────────────────────
// Se genera aquí para que el host y las rutas no se desincronicen nunca de
// LOCALES (antes era un XML a mano y apuntaba al ápex, que redirige a www).
{
  const today = new Date().toISOString().slice(0, 10)
  const xhtml = LOCALES.map((l) =>
    `    <xhtml:link rel="alternate" hreflang="${l.htmlLang}" href="${SITE}${pathOf(l.code)}"/>`
  ).join('\n') + `\n    <xhtml:link rel="alternate" hreflang="x-default" href="${SITE}/"/>`

  const url = (loc, priority, withAlts) =>
    `  <url>\n    <loc>${loc}</loc>\n    <lastmod>${today}</lastmod>\n` +
    (withAlts ? xhtml + '\n' : '') +
    `    <changefreq>weekly</changefreq>\n    <priority>${priority}</priority>\n  </url>`

  const urls = [
    url(`${SITE}/`, '1.0', true),
    ...LOCALES.map((l) => url(`${SITE}${pathOf(l.code)}`, '0.9', true)),
    url(`${SITE}/privacy`, '0.3', false),
    url(`${SITE}/terms`, '0.3', false),
  ]

  writeFileSync(
    join(DIST, 'sitemap.xml'),
    `<?xml version="1.0" encoding="UTF-8"?>\n` +
    `<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"\n` +
    `        xmlns:xhtml="http://www.w3.org/1999/xhtml">\n${urls.join('\n')}\n</urlset>\n`
  )
  console.log(`  sitemap.xml → ${urls.length} URLs`)
}

console.log(`✅ SEO prerender OK (${count} páginas)`)
