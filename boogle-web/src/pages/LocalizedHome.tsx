import { useEffect } from 'react'
import { useParams } from 'react-router-dom'
import { useLanguage } from '../i18n/LanguageContext'
import { localeByUrlPath } from '../i18n/locales'
import Home from './Home'
import NotFound from './NotFound'

/**
 * Home servida en un idioma concreto por URL: /es, /it, /fr, /pt-br, ... (uno
 * por cada uno de los 12 locales). Fija el idioma según el segmento y renderiza
 * la home; así Google indexa una URL propia por idioma (con su hreflang y
 * canónica, ver Seo). Si el segmento no es un idioma válido, 404.
 */
export default function LocalizedHome() {
  const { lang } = useParams<{ lang: string }>()
  const { setLocale } = useLanguage()
  const match = lang ? localeByUrlPath(lang) : undefined

  useEffect(() => {
    if (match) setLocale(match.code)
  }, [match, setLocale])

  if (!match) return <NotFound />
  return <Home />
}
