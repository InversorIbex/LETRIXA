// Los 12 idiomas/locales que ofrece LETRIXA, en el mismo orden que la app.
// `content` indica qué fichero de traducción se usa: en-US y en-GB comparten
// el inglés; pt-BR y pt-PT comparten el portugués.

export type ContentLang =
  | 'es' | 'en' | 'fr' | 'de' | 'it' | 'pt' | 'nl' | 'id' | 'tr' | 'pl'

export type LocaleCode =
  | 'es' | 'en-US' | 'en-GB' | 'fr' | 'de' | 'it'
  | 'pt-BR' | 'pt-PT' | 'nl' | 'id' | 'tr' | 'pl'

export interface LocaleDef {
  code: LocaleCode
  /** Nombre del idioma en su propio idioma. */
  name: string
  /** Bandera emoji. */
  flag: string
  /** Idioma de contenido (fichero de traducción) que usa este locale. */
  content: ContentLang
  /** Etiqueta BCP-47 para el atributo lang del documento. */
  htmlLang: string
}

export const LOCALES: LocaleDef[] = [
  { code: 'es',    name: 'Español',          flag: '🇪🇸', content: 'es', htmlLang: 'es' },
  { code: 'en-US', name: 'English (US)',     flag: '🇺🇸', content: 'en', htmlLang: 'en-US' },
  { code: 'en-GB', name: 'English (UK)',     flag: '🇬🇧', content: 'en', htmlLang: 'en-GB' },
  { code: 'fr',    name: 'Français',         flag: '🇫🇷', content: 'fr', htmlLang: 'fr' },
  { code: 'de',    name: 'Deutsch',          flag: '🇩🇪', content: 'de', htmlLang: 'de' },
  { code: 'it',    name: 'Italiano',         flag: '🇮🇹', content: 'it', htmlLang: 'it' },
  { code: 'pt-BR', name: 'Português (BR)',   flag: '🇧🇷', content: 'pt', htmlLang: 'pt-BR' },
  { code: 'pt-PT', name: 'Português (PT)',   flag: '🇵🇹', content: 'pt', htmlLang: 'pt-PT' },
  { code: 'nl',    name: 'Nederlands',       flag: '🇳🇱', content: 'nl', htmlLang: 'nl' },
  { code: 'id',    name: 'Bahasa Indonesia', flag: '🇮🇩', content: 'id', htmlLang: 'id' },
  { code: 'tr',    name: 'Türkçe',           flag: '🇹🇷', content: 'tr', htmlLang: 'tr' },
  { code: 'pl',    name: 'Polski',           flag: '🇵🇱', content: 'pl', htmlLang: 'pl' },
]

export const DEFAULT_LOCALE: LocaleCode = 'en-GB'
export const STORAGE_KEY = 'letrixa_locale'

/** Resuelve el locale a partir del idioma del navegador. */
export function detectLocale(): LocaleCode {
  if (typeof navigator === 'undefined') return DEFAULT_LOCALE
  const langs = navigator.languages && navigator.languages.length
    ? navigator.languages
    : [navigator.language]

  for (const raw of langs) {
    if (!raw) continue
    const lower = raw.toLowerCase()
    // Coincidencia exacta de locale (es, en-us, pt-br, ...)
    const exact = LOCALES.find((l) => l.code.toLowerCase() === lower)
    if (exact) return exact.code
    // Coincidencia por idioma base (en → en-GB, pt → pt-PT, ...)
    const base = lower.split('-')[0]
    if (base === 'en') return 'en-GB'
    if (base === 'pt') return 'pt-PT'
    const byBase = LOCALES.find((l) => l.content === base)
    if (byBase) return byBase.code
  }
  return DEFAULT_LOCALE
}

export function localeByCode(code: string): LocaleDef {
  return LOCALES.find((l) => l.code === code) ?? LOCALES.find((l) => l.code === DEFAULT_LOCALE)!
}

/**
 * Resuelve un locale desde el segmento de URL (p. ej. "es", "pt", "en-gb").
 * La web usa ya un segmento por idioma de contenido ("en", "pt"): se aceptan
 * también y se resuelven a su variante por defecto. Undefined si no es válido.
 */
export function localeByUrlPath(param: string): LocaleDef | undefined {
  const lower = param.toLowerCase()
  if (lower === 'en') return localeByCode('en-GB')
  if (lower === 'pt') return localeByCode('pt-PT')
  return LOCALES.find((l) => l.code.toLowerCase() === lower)
}
