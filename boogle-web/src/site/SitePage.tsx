import { SiteProvider } from './context'
import { useSite } from './useSite'
import { GUIDE_IDS, LANGS, LANG_META, pathFor, type GuideId, type Lang, type LegalId, type PageId } from './routes'
import { content } from './content'
import { SiteShell } from './components/Shell'
import { HomePage } from './pages/HomePage'
import { LetrixaPage } from './pages/LetrixaPage'
import { GuidePage } from './pages/GuidePage'
import { LegalPage } from './pages/LegalPage'

function Body() {
  const { page } = useSite()
  if (page === 'home') return <HomePage />
  if (page === 'letrixa') return <LetrixaPage />
  if ((GUIDE_IDS as readonly string[]).includes(page)) return <GuidePage id={page as GuideId} />
  return <LegalPage id={page as LegalId} />
}

export function SitePage({ page, lang }: { page: PageId; lang: Lang }) {
  return (
    <SiteProvider value={{ page, lang, c: content[lang] }}>
      <SiteShell><Body /></SiteShell>
    </SiteProvider>
  )
}

/** 404 estático (inglés, con salida a la home de cada idioma). Vercel lo sirve con estado 404. */
export function NotFoundPage() {
  const c = content.en
  return (
    <SiteProvider value={{ page: 'home', lang: 'en', c }}>
      <SiteShell>
        <div className="wrap wrap--narrow notfound">
          <img src="/img/letri-happy-400.webp" alt="" width="400" height="600" />
          <p className="notfound__code">404</p>
          <h1>{c.ui.notFoundTitle}</h1>
          <p>{c.ui.notFoundDesc}</p>
          <a className="btn btn--primary" href="/">{c.ui.notFoundCta}</a>
          <ul className="langs">
            {LANGS.map((l) => (
              <li key={l}><a href={pathFor('home', l)} hrefLang={LANG_META[l].htmlLang} data-lang={l}>{LANG_META[l].name}</a></li>
            ))}
          </ul>
        </div>
      </SiteShell>
    </SiteProvider>
  )
}
