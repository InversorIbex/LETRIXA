import { useEffect } from 'react'
import { useLocation } from 'react-router-dom'
import { useLanguage } from '../i18n/LanguageContext'
import { localeByUrlPath, type LocaleDef } from '../i18n/locales'

// Con www: el ápex letrixa.app responde 308 hacia www, así que una canónica al
// ápex apuntaría siempre a una URL que redirige.
const SITE_URL = 'https://www.letrixa.app'
const OG_IMAGE = `${SITE_URL}/letrixa_logo.png`

/** Crea o actualiza una <meta> por name o property. */
function setMeta(attr: 'name' | 'property', key: string, content: string) {
  let el = document.head.querySelector<HTMLMetaElement>(`meta[${attr}="${key}"]`)
  if (!el) {
    el = document.createElement('meta')
    el.setAttribute(attr, key)
    document.head.appendChild(el)
  }
  el.setAttribute('content', content)
}

/** Crea o actualiza el <link rel="canonical">. */
function setCanonical(href: string) {
  let el = document.head.querySelector<HTMLLinkElement>('link[rel="canonical"]')
  if (!el) {
    el = document.createElement('link')
    el.setAttribute('rel', 'canonical')
    document.head.appendChild(el)
  }
  el.setAttribute('href', href)
}

/**
 * Publica los <link rel="alternate" hreflang> de la HOME: una URL por idioma
 * (/es, /en-us, ...) + x-default. Es lo que le dice a Google que hay una versión
 * por idioma y cuál servir a cada usuario. Solo en las páginas home; en el resto
 * se limpian. Se marcan con data-hreflang para poder retirarlos al cambiar de
 * página.
 */
function setAlternates(locales: LocaleDef[], enabled: boolean) {
  document.head
    .querySelectorAll('link[data-hreflang]')
    .forEach((el) => el.remove())
  if (!enabled) return
  const add = (hreflang: string, href: string) => {
    const el = document.createElement('link')
    el.setAttribute('rel', 'alternate')
    el.setAttribute('hreflang', hreflang)
    el.setAttribute('href', href)
    el.setAttribute('data-hreflang', '1')
    document.head.appendChild(el)
  }
  for (const l of locales) {
    add(l.htmlLang, `${SITE_URL}/${l.code.toLowerCase()}`)
  }
  add('x-default', `${SITE_URL}/`)
}

/**
 * Actualiza dinámicamente el <head> (título, descripción, keywords y Open
 * Graph) según el idioma activo y la página. Es una SPA de una sola URL por
 * idioma, así que el SEO base vive en index.html y esto lo adapta en runtime
 * para los visitantes y para los enlaces que se comparten.
 */
export function Seo() {
  const { t, locale, locales } = useLanguage()
  const { pathname } = useLocation()

  useEffect(() => {
    const base = t.seo
    let title = base.title
    let description = base.description

    if (pathname.startsWith('/privacy')) {
      title = `${t.legal.privacy.title} · LETRIXA`
    } else if (pathname.startsWith('/terms')) {
      title = `${t.legal.terms.title} · LETRIXA`
    } else if (pathname.startsWith('/duel')) {
      title = `${t.duel.title} · LETRIXA`
      description = t.duel.descAndroid
    }

    const url = `${SITE_URL}${pathname === '/' ? '' : pathname}`

    document.title = title
    document.documentElement.lang = locale.htmlLang

    setMeta('name', 'description', description)
    setMeta('name', 'keywords', base.keywords)

    setMeta('property', 'og:title', title)
    setMeta('property', 'og:description', description)
    setMeta('property', 'og:url', url)
    setMeta('property', 'og:image', OG_IMAGE)
    setMeta('property', 'og:type', 'website')
    setMeta('property', 'og:site_name', 'LETRIXA')
    setMeta('property', 'og:locale', locale.htmlLang.replace('-', '_'))

    setMeta('name', 'twitter:card', 'summary_large_image')
    setMeta('name', 'twitter:title', title)
    setMeta('name', 'twitter:description', description)
    setMeta('name', 'twitter:image', OG_IMAGE)

    setCanonical(url)

    // hreflang solo en las páginas home (/ y /es, /it, ...): son las que tienen
    // versión por idioma indexable.
    const seg = pathname.replace(/^\//, '')
    const isHome = pathname === '/' || !!localeByUrlPath(seg)
    setAlternates(locales, isHome)
  }, [t, locale, locales, pathname])

  return null
}
