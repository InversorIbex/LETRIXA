import type { ReactNode } from 'react'
import { ChevronDown, Globe, Menu } from 'lucide-react'
import { useSite } from '../useSite'
import { GUIDE_IDS, LANGS, LANG_META, lexiblitzPath, pathFor, type PageId } from '../routes'
import { CONTACT_EMAIL, LETRIXA_PLAY_URL, LEXIBLITZ_IS_LIVE, LEXIBLITZ_PLAY_URL, SOCIAL } from '../config'
import { PlayBadge } from './Visuals'

/** Enlaces principales: los mismos en la barra de escritorio y en el menú móvil. */
function useNavLinks() {
  const { lang, page } = useSite()
  return [
    { href: pathFor('letrixa', lang), label: 'LETRIXA', current: page === 'letrixa' },
    { href: lexiblitzPath(lang), label: 'LexiBlitz', current: false },
  ]
}

/**
 * Un botón de descarga por juego. Mientras LexiBlitz siga en prueba cerrada su
 * ficha de Play no es pública, así que el botón lleva a la sección de su web
 * que explica cómo entrar en las pruebas (y lleva la etiqueta "Beta").
 */
function useDownloads() {
  const { c, lang } = useSite()
  const label = (app: string) => c.ui.downloadTpl.replace('{app}', app)
  return [
    { key: 'lx', href: LETRIXA_PLAY_URL, label: label('LETRIXA'), beta: false },
    {
      key: 'lexi',
      href: LEXIBLITZ_IS_LIVE ? LEXIBLITZ_PLAY_URL : `${lexiblitzPath(lang)}#pruebas`,
      label: label('LexiBlitz'),
      beta: !LEXIBLITZ_IS_LIVE,
    },
  ]
}

function LangMenu() {
  const { c, lang, page } = useSite()
  return (
    <details className="lang" data-close="">
      <summary className="lang__btn" aria-label={c.ui.language}>
        <Globe size={16} aria-hidden="true" />
        <span>{lang.toUpperCase()}</span>
        <ChevronDown size={14} aria-hidden="true" />
      </summary>
      <ul className="lang__list">
        {LANGS.map((l) => (
          <li key={l}>
            <a
              href={pathFor(page, l)}
              hrefLang={LANG_META[l].htmlLang}
              lang={LANG_META[l].htmlLang}
              data-lang={l}
              aria-current={l === lang ? 'true' : undefined}
            >
              {LANG_META[l].name}
            </a>
          </li>
        ))}
      </ul>
    </details>
  )
}

export function Header() {
  const { c, lang } = useSite()
  const links = useNavLinks()
  const downloads = useDownloads()
  return (
    <header className="hdr">
      <a className="skip" href="#main">{c.ui.skipToContent}</a>
      <div className="wrap hdr__in">
        <a className="brand" href={pathFor('home', lang)}>
          <img src="/img/letrixa-icon-96.webp" alt="" width="36" height="36" />
          <span className="brand__name">LETRIXA</span>
        </a>
        <nav className="hdr__nav" aria-label={c.ui.navGames}>
          <ul>
            {links.map((l) => (
              <li key={l.href}>
                <a href={l.href} aria-current={l.current ? 'page' : undefined}>{l.label}</a>
              </li>
            ))}
          </ul>
        </nav>
        <div className="hdr__actions">
          <LangMenu />
          {downloads.map((d) => (
            <a key={d.key} className={`btn btn--sm hdr__cta btn--${d.key}`} href={d.href} rel="noopener">
              {d.label}
              {d.beta && <span className="beta-tag">Beta</span>}
            </a>
          ))}
          <details className="menu" data-close="">
            <summary className="menu__btn" aria-label={c.ui.menu}>
              <Menu size={20} aria-hidden="true" />
            </summary>
            <div className="menu__panel">
              <ul>
                {links.map((l) => (
                  <li key={l.href}><a href={l.href}>{l.label}</a></li>
                ))}
                {downloads.map((d) => (
                  <li key={d.key}>
                    <a className={`menu__dl menu__dl--${d.key}`} href={d.href} rel="noopener">
                      {d.label}
                      {d.beta && <span className="beta-tag">Beta</span>}
                    </a>
                  </li>
                ))}
              </ul>
            </div>
          </details>
        </div>
      </div>
    </header>
  )
}

export function Footer() {
  const { c, lang, page } = useSite()
  const demoPath = lang === 'en' ? '/reto' : `/${lang}/reto`
  return (
    <footer className="ftr">
      <div className="wrap">
        <div className="ftr__grid">
          <div className="ftr__brand">
            <a className="brand" href={pathFor('home', lang)}>
              <img src="/img/letrixa-icon-96.webp" alt="" width="36" height="36" loading="lazy" />
              <span className="brand__name">LETRIXA</span>
            </a>
            <p>{c.ui.footerTagline}</p>
            <PlayBadge top={c.ui.playBadgeTop} href={LETRIXA_PLAY_URL} />
          </div>
          <nav className="ftr__col" aria-label={c.ui.footerGames}>
            <p className="ftr__title">{c.ui.footerGames}</p>
            <ul>
              <li><a href={pathFor('letrixa', lang)}>LETRIXA</a></li>
              <li><a href={lexiblitzPath(lang)}>LexiBlitz</a></li>
              <li><a href={demoPath}>{c.ui.browserDemo}</a></li>
            </ul>
          </nav>
          <nav className="ftr__col" aria-label={c.ui.footerGuides}>
            <p className="ftr__title">{c.ui.footerGuides}</p>
            <ul>
              {GUIDE_IDS.map((id) => (
                <li key={id}><a href={pathFor(id, lang)}>{c.guides[id].crumb}</a></li>
              ))}
              <li><a href={`${lexiblitzPath(lang)}#como-se-juega`}>{c.home.lexiGuides[0].title}</a></li>
            </ul>
          </nav>
          <nav className="ftr__col" aria-label={c.ui.footerLegal}>
            <p className="ftr__title">{c.ui.footerLegal}</p>
            <ul>
              <li><a href={pathFor('privacy', lang)}>{c.ui.privacy}</a></li>
              <li><a href={pathFor('terms', lang)}>{c.ui.terms}</a></li>
              <li><a href={pathFor('deleteAccount', lang)}>{c.ui.deleteAccount}</a></li>
              <li><a href={`mailto:${CONTACT_EMAIL}`}>{c.ui.contact}</a></li>
            </ul>
          </nav>
        </div>
        <ul className="ftr__langs" aria-label={c.ui.language}>
          {LANGS.map((l) => (
            <li key={l}>
              <a
                href={pathFor(page, l)}
                hrefLang={LANG_META[l].htmlLang}
                lang={LANG_META[l].htmlLang}
                data-lang={l}
                aria-current={l === lang ? 'true' : undefined}
              >
                {LANG_META[l].name}
              </a>
            </li>
          ))}
        </ul>
        <div className="ftr__bottom">
          <span>© {new Date().getFullYear()} LETRIXA · Manuel López · Ponferrada, España</span>
          <span className="ftr__social">
            <a href={SOCIAL.instagram} rel="noopener me">Instagram</a>
            <a href={SOCIAL.tiktok} rel="noopener me">TikTok</a>
          </span>
        </div>
      </div>
    </footer>
  )
}

/** Miga de pan visible; su equivalente BreadcrumbList va en el JSON-LD (head.ts). */
export function Breadcrumbs({ trail }: { trail: { page: PageId; label: string }[] }) {
  const { lang } = useSite()
  return (
    <nav className="crumbs" aria-label="Breadcrumb">
      <ol>
        {trail.map((t, i) => (
          <li key={t.page}>
            {i < trail.length - 1
              ? <a href={pathFor(t.page, lang)}>{t.label}</a>
              : <span aria-current="page">{t.label}</span>}
          </li>
        ))}
      </ol>
    </nav>
  )
}

export function SiteShell({ children }: { children: ReactNode }) {
  return (
    <>
      <Header />
      <main id="main">{children}</main>
      <Footer />
    </>
  )
}
