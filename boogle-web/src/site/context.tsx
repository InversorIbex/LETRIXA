import type { ReactNode } from 'react'
import { pathFor, type PageId } from './routes'
import { TOKEN } from './text'
import { SiteContext, useSite, type SiteCtx } from './useSite'

export function SiteProvider({ value, children }: { value: SiteCtx; children: ReactNode }) {
  return <SiteContext.Provider value={value}>{children}</SiteContext.Provider>
}

/**
 * Texto con **negrita** y [enlaces](page:id) a otras páginas del sitio en el
 * mismo idioma. Todo lo demás se escapa como texto normal.
 */
export function RichText({ text }: { text: string }) {
  const { lang } = useSite()
  const out: ReactNode[] = []
  let last = 0
  for (const m of text.matchAll(TOKEN)) {
    const at = m.index ?? 0
    if (at > last) out.push(text.slice(last, at))
    if (m[1] !== undefined) {
      out.push(<strong key={at}>{m[1]}</strong>)
    } else {
      out.push(<a key={at} href={pathFor(m[3] as PageId, lang)}>{m[2]}</a>)
    }
    last = at + m[0].length
  }
  if (last < text.length) out.push(text.slice(last))
  return <>{out}</>
}
