// <head> de cada página estática: título, descripción, canónica, hreflang,
// Open Graph, Twitter y datos estructurados. Todo sale del mismo contenido que
// se pinta en la página, así que lo que declara el JSON-LD es visible.

import { plainText } from './text'
import { content } from './content'
import { LETRIXA_PLAY_URL, SOCIAL, WEXEL_PLAY_URL } from './config'
import { translations } from '../i18n/translations'
import {
  GUIDE_IDS, LANGS, LANG_META, SITE_URL, WEXEL_PAGES, lexiblitzUrl, urlFor, wexelLangOf, wexelUrl,
  type GuideId, type Lang, type LegalId, type PageId,
} from './routes'
import type { Faq } from './types'

const esc = (s: string) =>
  s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;')

const isGuide = (p: PageId): p is GuideId => (GUIDE_IDS as readonly string[]).includes(p)

export function pageMeta(page: PageId, lang: Lang): { title: string; description: string } {
  const c = content[lang]
  if (page === 'home') return c.home
  if (page === 'letrixa') return c.letrixa
  if (isGuide(page)) return c.guides[page]
  const legal = translations[lang].legal[page as LegalId]
  return { title: `${legal.title} · LETRIXA`, description: c.ui.legalDesc[page as LegalId] }
}

function pageName(page: PageId, lang: Lang): string {
  const c = content[lang]
  if (page === 'home') return c.ui.breadcrumbHome
  if (page === 'letrixa') return 'LETRIXA'
  if (isGuide(page)) return c.guides[page].crumb
  return translations[lang].legal[page as LegalId].title
}

function faqOf(page: PageId, lang: Lang): Faq[] {
  const c = content[lang]
  if (page === 'home') return c.home.faq
  if (page === 'letrixa') return c.letrixa.faq
  if (isGuide(page)) return c.guides[page].faq
  return []
}

const ORG_ID = `${SITE_URL}/#organization`
const WEBSITE_ID = `${SITE_URL}/#website`

export function jsonLd(page: PageId, lang: Lang): object {
  const c = content[lang]
  const url = urlFor(page, lang)
  // Un @id por idioma: la ficha de la app tiene URL y descripción propias en cada uno.
  const APP_ID = `${urlFor('letrixa', lang)}#app`
  const { title, description } = pageMeta(page, lang)
  const inLanguage = LANG_META[lang].htmlLang

  const graph: object[] = [
    {
      '@type': 'Organization',
      '@id': ORG_ID,
      name: 'LETRIXA',
      url: `${SITE_URL}/`,
      logo: `${SITE_URL}/icon-512.png`,
      email: 'letrixagame@gmail.com',
      founder: { '@type': 'Person', name: 'Manuel López' },
      sameAs: [SOCIAL.instagram, SOCIAL.tiktok, LETRIXA_PLAY_URL],
    },
    {
      '@type': 'WebSite',
      '@id': WEBSITE_ID,
      name: 'LETRIXA',
      url: `${SITE_URL}/`,
      publisher: { '@id': ORG_ID },
      inLanguage: LANGS.map((l) => LANG_META[l].htmlLang),
    },
  ]

  const webPage: Record<string, unknown> = {
    '@type': 'WebPage',
    '@id': `${url}#webpage`,
    url,
    name: title,
    description,
    inLanguage,
    isPartOf: { '@id': WEBSITE_ID },
    publisher: { '@id': ORG_ID },
  }

  if (page === 'home') {
    // La home presenta los tres juegos: una lista con los tres, sin inventar datos
    // de Wexel ni de LexiBlitz (su ficha estructurada vive en su propia web).
    webPage.mainEntity = {
      '@type': 'ItemList',
      itemListElement: [
        { '@type': 'ListItem', position: 1, name: 'Wexel', url: wexelUrl(lang) },
        { '@type': 'ListItem', position: 2, name: 'LETRIXA', url: urlFor('letrixa', lang) },
        { '@type': 'ListItem', position: 3, name: 'LexiBlitz', url: lexiblitzUrl(lang) },
      ],
    }
  } else {
    webPage.about = page === 'letrixa' || (isGuide(page) && page !== 'wordPuzzles') ? { '@id': APP_ID } : undefined
    // La página de crucigramas cuelga de la home, no de LETRIXA: habla sobre todo de Wexel.
    const trail: PageId[] = page === 'letrixa' || page === 'wordPuzzles' || !isGuide(page) ? ['home', page] : ['home', 'letrixa', page]
    graph.push({
      '@type': 'BreadcrumbList',
      '@id': `${url}#breadcrumb`,
      itemListElement: trail.map((p, i) => ({
        '@type': 'ListItem', position: i + 1, name: pageName(p, lang), item: urlFor(p, lang),
      })),
    })
    webPage.breadcrumb = { '@id': `${url}#breadcrumb` }
  }
  if (page === 'wordPuzzles') {
    // La página de crucigramas trata de Wexel: se declara como su tema, con lo
    // mínimo que se ve en la propia página (nombre, web, ficha de Play), y sus
    // enlaces a la web de Wexel como enlaces destacados.
    webPage.about = {
      '@type': 'MobileApplication',
      name: 'Wexel',
      url: wexelUrl(lang),
      sameAs: [WEXEL_PLAY_URL],
      operatingSystem: 'Android',
      applicationCategory: 'GameApplication',
      applicationSubCategory: 'Crossword',
      offers: { '@type': 'Offer', price: '0', priceCurrency: 'EUR' },
    }
    if (wexelLangOf(lang)) webPage.significantLink = WEXEL_PAGES.map((p) => wexelUrl(lang, p))
  }
  graph.push(webPage)

  if (page === 'letrixa') {
    graph.push({
      '@type': 'MobileApplication',
      '@id': APP_ID,
      name: 'LETRIXA',
      url: urlFor('letrixa', lang),
      description: c.letrixa.description,
      image: `${SITE_URL}/icon-512.png`,
      operatingSystem: 'Android',
      applicationCategory: 'GameApplication',
      applicationSubCategory: 'Word game',
      inLanguage: ['es', 'en-US', 'en-GB', 'fr', 'de', 'it', 'pt-BR', 'pt-PT', 'nl', 'id', 'tr', 'pl'],
      installUrl: LETRIXA_PLAY_URL,
      offers: { '@type': 'Offer', price: '0', priceCurrency: 'EUR' },
      author: { '@type': 'Person', name: 'Manuel López' },
      publisher: { '@id': ORG_ID },
      featureList: c.letrixa.modes.map((m) => m.title),
    })
  }

  const faq = faqOf(page, lang)
  if (faq.length) {
    graph.push({
      '@type': 'FAQPage',
      '@id': `${url}#faq`,
      inLanguage,
      mainEntity: faq.map((f) => ({
        '@type': 'Question',
        name: f.q,
        acceptedAnswer: { '@type': 'Answer', text: plainText(f.a) },
      })),
    })
  }

  // JSON.stringify descarta las claves undefined.
  return { '@context': 'https://schema.org', '@graph': graph }
}

export interface HeadOptions {
  cssHref: string
  fontPreloads: string[]
  /** Para páginas alias (p. ej. /eliminar-cuenta): canónica a otra URL y sin hreflang propio. */
  canonicalOverride?: string
  noindex?: boolean
  /** Título y descripción propios (el 404). */
  meta?: { title: string; description: string }
}

export function renderHead(page: PageId, lang: Lang, opts: HeadOptions): string {
  const { title, description } = opts.meta ?? pageMeta(page, lang)
  const canonical = opts.canonicalOverride ?? urlFor(page, lang)
  const ogImage = `${SITE_URL}/og/${page === 'home' ? 'home' : 'letrixa'}.png`
  const altImage = page === 'home' ? 'LETRIXA & LexiBlitz' : 'LETRIXA — word game' // la imagen OG de la home aún no incluye Wexel

  const tags: string[] = [
    `<meta charset="UTF-8" />`,
    `<meta name="viewport" content="width=device-width, initial-scale=1" />`,
    `<title>${esc(title)}</title>`,
    `<meta name="description" content="${esc(description)}" />`,
    `<meta name="robots" content="${opts.noindex ? 'noindex, follow' : 'index, follow, max-image-preview:large, max-snippet:-1'}" />`,
  ]

  if (!opts.noindex) {
    tags.push(`<link rel="canonical" href="${canonical}" />`)
    if (!opts.canonicalOverride) {
      for (const l of LANGS) {
        tags.push(`<link rel="alternate" hreflang="${LANG_META[l].htmlLang}" href="${urlFor(page, l)}" />`)
      }
      tags.push(`<link rel="alternate" hreflang="x-default" href="${urlFor(page, 'en')}" />`)
    }
  }

  tags.push(
    `<meta property="og:type" content="website" />`,
    `<meta property="og:site_name" content="LETRIXA" />`,
    `<meta property="og:title" content="${esc(title)}" />`,
    `<meta property="og:description" content="${esc(description)}" />`,
    `<meta property="og:url" content="${canonical}" />`,
    `<meta property="og:image" content="${ogImage}" />`,
    `<meta property="og:image:width" content="1200" />`,
    `<meta property="og:image:height" content="630" />`,
    `<meta property="og:image:alt" content="${esc(altImage)}" />`,
    `<meta property="og:locale" content="${LANG_META[lang].ogLocale}" />`,
    ...LANGS.filter((l) => l !== lang).map((l) => `<meta property="og:locale:alternate" content="${LANG_META[l].ogLocale}" />`),
    `<meta name="twitter:card" content="summary_large_image" />`,
    `<meta name="twitter:title" content="${esc(title)}" />`,
    `<meta name="twitter:description" content="${esc(description)}" />`,
    `<meta name="twitter:image" content="${ogImage}" />`,
    `<meta name="theme-color" content="#F6F2FB" />`,
    `<link rel="icon" href="/favicon.ico?v=3" sizes="any" />`,
    `<link rel="icon" type="image/png" sizes="48x48" href="/favicon-48.png?v=3" />`,
    `<link rel="icon" type="image/png" sizes="96x96" href="/favicon-96.png?v=3" />`,
    `<link rel="icon" type="image/svg+xml" href="/favicon.svg?v=3" />`,
    `<link rel="apple-touch-icon" sizes="180x180" href="/apple-touch-icon.png?v=3" />`,
    `<link rel="manifest" href="/manifest.json" />`,
    ...opts.fontPreloads.map((f) => `<link rel="preload" href="${f}" as="font" type="font/woff2" crossorigin />`),
    `<link rel="stylesheet" href="${opts.cssHref}" />`,
  )

  if (!opts.noindex) {
    const ld = JSON.stringify(jsonLd(page, lang)).replace(/</g, '\\u003c')
    tags.push(`<script type="application/ld+json">${ld}</script>`)
  }

  return tags.map((t) => `  ${t}`).join('\n')
}
