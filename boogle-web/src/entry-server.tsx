// Generación estática del sitio (SSG). `vite build --ssr` compila este fichero
// y scripts/build-site.mjs lo ejecuta para escribir un HTML por página e idioma.
//
// Las páginas de marketing NO llevan JavaScript: React solo se usa como motor
// de plantillas en el build. Lo que recibe Google es exactamente lo que ve la
// persona, el contenido está en el HTML inicial y no hay hidratación que mueva
// el layout.

import { renderToStaticMarkup } from 'react-dom/server'
import { NotFoundPage, SitePage } from './site/SitePage'
import { pageMeta, renderHead, type HeadOptions } from './site/head'
import { ALL_PAGES, LANGS, LANG_META, pathFor, urlFor, type Lang, type PageId } from './site/routes'
import { content } from './site/content'

// Único script de las páginas estáticas (≈400 bytes):
//  - al elegir idioma guarda la preferencia en una cookie, que vercel.json usa
//    para no redirigir la raíz según el navegador a quien eligió otro idioma;
//  - cierra el menú de idioma / menú móvil al pulsar fuera.
const INLINE_SCRIPT =
  "document.addEventListener('click',function(e){var t=e.target,a=t.closest&&t.closest('a[data-lang]');" +
  "if(a)document.cookie='lx_lang='+a.getAttribute('data-lang')+';path=/;max-age=31536000;samesite=lax';" +
  "document.querySelectorAll('details[data-close][open]').forEach(function(d){if(!d.contains(t))d.removeAttribute('open')})});"

function documentHtml(lang: Lang, head: string, body: string): string {
  return `<!DOCTYPE html>
<html lang="${LANG_META[lang].htmlLang}">
<head>
${head}
</head>
<body class="site">
${body}
<script>${INLINE_SCRIPT}</script>
</body>
</html>
`
}

export interface BuiltPage {
  /** Ruta pública ("/", "/es/letrixa", "/404"). */
  path: string
  html: string
}

type AssetOptions = Pick<HeadOptions, 'cssHref' | 'fontPreloads'>

export function buildPages(assets: AssetOptions): BuiltPage[] {
  const pages: BuiltPage[] = []

  for (const lang of LANGS) {
    for (const page of ALL_PAGES) {
      const body = renderToStaticMarkup(<SitePage page={page} lang={lang} />)
      pages.push({ path: pathFor(page, lang), html: documentHtml(lang, renderHead(page, lang, assets), body) })
    }
  }

  // /eliminar-cuenta es la URL declarada en la ficha de Play (seguridad de los
  // datos). Se sirve con 200 y el mismo texto, pero la canónica apunta a la
  // versión española para no duplicar.
  pages.push({
    path: '/eliminar-cuenta',
    html: documentHtml('es', renderHead('deleteAccount', 'es', {
      ...assets, canonicalOverride: urlFor('deleteAccount', 'es'),
    }), renderToStaticMarkup(<SitePage page="deleteAccount" lang="es" />)),
  })

  const nf = content.en.ui
  pages.push({
    path: '/404',
    html: documentHtml('en', renderHead('home', 'en', {
      ...assets, noindex: true,
      meta: { title: `${nf.notFoundTitle} · LETRIXA`, description: nf.notFoundDesc },
    }), renderToStaticMarkup(<NotFoundPage />)),
  })

  return pages
}

/** Sitemap con las URL canónicas indexables y sus alternativas por idioma. */
export function buildSitemap(lastmod?: string): string {
  const urls: string[] = []
  for (const page of ALL_PAGES) {
    const alternates = [
      ...LANGS.map((l) => `    <xhtml:link rel="alternate" hreflang="${LANG_META[l].htmlLang}" href="${urlFor(page, l)}"/>`),
      `    <xhtml:link rel="alternate" hreflang="x-default" href="${urlFor(page, 'en')}"/>`,
    ].join('\n')
    for (const lang of LANGS) {
      urls.push(
        `  <url>\n    <loc>${urlFor(page, lang)}</loc>\n` +
        (lastmod ? `    <lastmod>${lastmod}</lastmod>\n` : '') +
        `${alternates}\n  </url>`,
      )
    }
  }
  return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"
        xmlns:xhtml="http://www.w3.org/1999/xhtml">
${urls.join('\n')}
</urlset>
`
}

/**
 * Comprobaciones que rompen el build: títulos o descripciones repetidos entre
 * páginas, longitudes fuera de rango y enlaces [..](page:x) a páginas que no existen.
 */
export function auditContent(): string[] {
  const problems: string[] = []
  const seenTitle = new Map<string, string>()
  const seenDesc = new Map<string, string>()

  for (const lang of LANGS) {
    for (const page of ALL_PAGES) {
      const where = `${lang}:${page}`
      const { title, description } = pageMeta(page, lang)
      if (seenTitle.has(title)) problems.push(`título repetido en ${where} y ${seenTitle.get(title)}: "${title}"`)
      if (seenDesc.has(description)) problems.push(`descripción repetida en ${where} y ${seenDesc.get(description)}`)
      seenTitle.set(title, where)
      seenDesc.set(description, where)
      if (title.length > 70) problems.push(`título largo (${title.length}) en ${where}: "${title}"`)
      if (description.length < 70 || description.length > 170) {
        problems.push(`descripción de ${description.length} caracteres en ${where}`)
      }
    }
    const raw = JSON.stringify(content[lang])
    for (const m of raw.matchAll(/\]\(page:([a-zA-Z]+)\)/g)) {
      if (!ALL_PAGES.includes(m[1] as PageId)) problems.push(`enlace a página inexistente "${m[1]}" en ${lang}`)
    }
    for (const m of raw.matchAll(/\]\(wexel:([a-zA-Z]+)\)/g)) {
      if (!['home', 'crosswords', 'daily', 'forge'].includes(m[1])) problems.push(`enlace a Wexel inexistente "${m[1]}" en ${lang}`)
    }
  }
  return problems
}
