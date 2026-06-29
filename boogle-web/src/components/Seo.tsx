import { useEffect } from 'react'
import { useLocation } from 'react-router-dom'
import { useLanguage } from '../i18n/LanguageContext'

const SITE_URL = 'https://letrixa.app'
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
 * Actualiza dinámicamente el <head> (título, descripción, keywords y Open
 * Graph) según el idioma activo y la página. Es una SPA de una sola URL por
 * idioma, así que el SEO base vive en index.html y esto lo adapta en runtime
 * para los visitantes y para los enlaces que se comparten.
 */
export function Seo() {
  const { t, locale } = useLanguage()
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
  }, [t, locale, pathname])

  return null
}
