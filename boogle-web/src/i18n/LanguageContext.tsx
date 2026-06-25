import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react'
import type { ReactNode } from 'react'
import {
  DEFAULT_LOCALE, LOCALES, STORAGE_KEY, detectLocale, localeByCode,
  type LocaleCode, type LocaleDef,
} from './locales'
import { translations } from './translations'
import type { Translations } from './types'

interface LanguageContextValue {
  locale: LocaleDef
  setLocale: (code: LocaleCode) => void
  t: Translations
  locales: LocaleDef[]
}

const LanguageContext = createContext<LanguageContextValue | null>(null)

function initialLocale(): LocaleCode {
  if (typeof window === 'undefined') return DEFAULT_LOCALE
  const saved = window.localStorage.getItem(STORAGE_KEY)
  if (saved && LOCALES.some((l) => l.code === saved)) return saved as LocaleCode
  return detectLocale()
}

export function LanguageProvider({ children }: { children: ReactNode }) {
  const [code, setCode] = useState<LocaleCode>(initialLocale)

  const locale = useMemo(() => localeByCode(code), [code])

  useEffect(() => {
    if (typeof document !== 'undefined') {
      document.documentElement.lang = locale.htmlLang
    }
  }, [locale])

  const setLocale = useCallback((next: LocaleCode) => {
    setCode(next)
    try {
      window.localStorage.setItem(STORAGE_KEY, next)
    } catch {
      /* localStorage no disponible: ignorar */
    }
  }, [])

  const value = useMemo<LanguageContextValue>(() => ({
    locale,
    setLocale,
    t: translations[locale.content],
    locales: LOCALES,
  }), [locale, setLocale])

  return (
    <LanguageContext.Provider value={value}>
      {children}
    </LanguageContext.Provider>
  )
}

export function useLanguage(): LanguageContextValue {
  const ctx = useContext(LanguageContext)
  if (!ctx) throw new Error('useLanguage debe usarse dentro de <LanguageProvider>')
  return ctx
}

/** Atajo para obtener solo el diccionario del idioma actual. */
export function useT(): Translations {
  return useLanguage().t
}
