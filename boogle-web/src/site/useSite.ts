import { createContext, useContext } from 'react'
import type { Lang, PageId } from './routes'
import type { SiteContent } from './types'

export interface SiteCtx {
  lang: Lang
  page: PageId
  c: SiteContent
}

export const SiteContext = createContext<SiteCtx | null>(null)

/** Idioma, página y contenido de la página estática que se está pintando. */
export function useSite(): SiteCtx {
  const ctx = useContext(SiteContext)
  if (!ctx) throw new Error('useSite debe usarse dentro de <SiteProvider>')
  return ctx
}
