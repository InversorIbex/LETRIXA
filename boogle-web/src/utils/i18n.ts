import { useCallback } from 'react'
import { useAuthStore } from '../stores/authStore'
import type { Language } from '../types/game'

import es from '../i18n/es.json'
import en_US from '../i18n/en_US.json'
import en_GB from '../i18n/en_GB.json'
import fr from '../i18n/fr.json'
import de from '../i18n/de.json'
import pt_BR from '../i18n/pt_BR.json'
import pt_PT from '../i18n/pt_PT.json'

const translations: Record<Language, Record<string, string>> = {
  es,
  en_US,
  en_GB,
  fr,
  de,
  pt_BR,
  pt_PT,
}

/** Hook de traducción. Usa el idioma del jugador y re-renderiza al cambiar. */
export function useT() {
  const language = useAuthStore(state => (state.player?.language as Language) ?? 'es')

  const t = useCallback(
    (key: string, params?: Record<string, string | number>): string => {
      const dict = translations[language] ?? translations['es']
      let text: string = (dict as Record<string, string>)[key]
        ?? (translations['es'] as Record<string, string>)[key]
        ?? key

      if (params) {
        Object.entries(params).forEach(([k, v]) => {
          text = text.replace(new RegExp(`\\{\\{${k}\\}\\}`, 'g'), String(v))
        })
      }
      return text
    },
    [language],
  )

  return t
}

/** Hook para leer y cambiar idioma. */
export function useLanguage() {
  const language = useAuthStore(state => (state.player?.language as Language) ?? 'es')
  const setLanguage = useAuthStore(state => state.setLanguage)
  return { language, setLanguage }
}
