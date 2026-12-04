import { ArrowRight, BookOpen, CalendarDays, CircleHelp, Grid3x3, Hammer, Layers, Puzzle, Sparkles, Swords, Users, WifiOff } from 'lucide-react'
import type { ReactNode } from 'react'
import { RichText } from '../context'
import { useSite } from '../useSite'
import { LETRIXA_GUIDE_IDS, WEXEL_GUIDES, lexiblitzUrl, pathFor, wexelUrl, type GuideId, type WexelGuide } from '../routes'
import { LETRIXA_PLAY_URL, LEXIBLITZ_IS_LIVE, LEXIBLITZ_PLAY_URL, WEXEL_PLAY_URL } from '../config'
import { LetrixaBoard, LexiDemo, PlayBadge, WexelArt } from '../components/Visuals'
import { FaqList } from './shared'
import { PromoSpotlight } from '../components/Promo'

const GUIDE_ICONS: Record<GuideId, ReactNode> = {
  howToPlay: <BookOpen size={22} />,
  friends: <Users size={22} />,
  competitive: <Swords size={22} />,
  daily: <CalendarDays size={22} />,
  offline: <WifiOff size={22} />,
  wordPuzzles: <Puzzle size={22} />,
}

/** Tarjetas-enlace a las guías. El título es el texto del enlace: descriptivo, no "leer más". */
export function GuideCards({ ids = [...LETRIXA_GUIDE_IDS] }: { ids?: GuideId[] }) {
  const { c, lang } = useSite()
  return (
    <ul className="cards">
      {ids.map((id) => (
        <li key={id}>
          <a className="card-link" href={pathFor(id, lang)}>
            <span className="card-link__icon">{GUIDE_ICONS[id]}</span>
            <span className="card-link__title">{c.guides[id].card.title}</span>
            <span className="card-link__desc">{c.guides[id].card.desc}</span>
            <ArrowRight className="card-link__arrow" size={18} aria-hidden="true" />
          </a>
        </li>
      ))}
    </ul>
  )
}

// Secciones de la web de LexiBlitz a las que enlazan sus tarjetas (ids de sus <section>).
const LEXI_SECTIONS = [
  { anchor: 'como-se-juega', icon: <BookOpen size={22} /> },
  { anchor: 'modos', icon: <Layers size={22} /> },
  { anchor: 'faq', icon: <CircleHelp size={22} /> },
]

/** Tarjetas de LexiBlitz: sus guías viven en su propia web (lexiblitz.onrender.com). */
function LexiCards() {
  const { c, lang } = useSite()
  return (
    <ul className="cards">
      {c.home.lexiGuides.map((g, i) => (
        <li key={LEXI_SECTIONS[i].anchor}>
          <a className="card-link card-link--lexi" href={`${lexiblitzUrl(lang)}#${LEXI_SECTIONS[i].anchor}`}>
            <span className="card-link__icon">{LEXI_SECTIONS[i].icon}</span>
            <span className="card-link__title">{g.title}</span>
            <span className="card-link__desc">{g.desc}</span>
            <ArrowRight className="card-link__arrow" size={18} aria-hidden="true" />
          </a>
        </li>
      ))}
    </ul>
  )
}

const WEXEL_ICONS: Record<WexelGuide, ReactNode> = {
  crosswords: <Grid3x3 size={22} />,
  daily: <CalendarDays size={22} />,
  forge: <Hammer size={22} />,
}

/**
 * Tarjetas de Wexel: sus guías viven en su propia web (wexelwordgame.app). La
 * primera es la página de crucigramas y rueda de letras de letrixa.app.
 */
function WexelCards() {
  const { c, lang } = useSite()
  const hub = c.guides.wordPuzzles.card
  return (
    <ul className="cards">
      <li>
        <a className="card-link card-link--wx" href={pathFor('wordPuzzles', lang)}>
          <span className="card-link__icon"><Puzzle size={22} /></span>
          <span className="card-link__title">{hub.title}</span>
          <span className="card-link__desc">{hub.desc}</span>
          <ArrowRight className="card-link__arrow" size={18} aria-hidden="true" />
        </a>
      </li>
      {WEXEL_GUIDES.map((id, i) => (
        <li key={id}>
          <a className="card-link card-link--wx" href={wexelUrl(lang, id)}>
            <span className="card-link__icon">{WEXEL_ICONS[id]}</span>
            <span className="card-link__title">{c.home.wexelGuides[i].title}</span>
            <span className="card-link__desc">{c.home.wexelGuides[i].desc}</span>
            <ArrowRight className="card-link__arrow" size={18} aria-hidden="true" />
          </a>
        </li>
      ))}
    </ul>
  )
}

/**
 * Wexel es el lanzamiento destacado: tarjeta ancha encima de las otras dos, con
 * más texto, su ilustración grande y el chip "Nuevo".
 */
function WexelPortal() {
  const { c, lang } = useSite()
  const w = c.home.wexel
  return (
    <article className="portal portal--wx">
      <div className="portal--wx__body">
        <div className="portal__top">
          <img className="portal__logo" src="/img/wexel-icon-96.png" alt="" width="56" height="56" />
          <span className="chip chip--wx">{c.ui.statusNew}</span>
        </div>
        <h2 className="portal__name portal__name--wx">
          Wexel <span className="portal__kind">{w.kind}</span>
        </h2>
        <p className="portal__tagline">{w.tagline}</p>
        <p className="portal__desc">{w.desc}</p>
        <ul className="portal__points">
          {w.points.map((p) => <li key={p}>{p}</li>)}
        </ul>
        <div className="portal__actions">
          <a className="btn btn--wx" href={wexelUrl(lang)}>
            {c.ui.discoverTpl.replace('{app}', 'Wexel')} <ArrowRight size={18} aria-hidden="true" />
          </a>
          <PlayBadge top={c.ui.playBadgeTop} href={WEXEL_PLAY_URL} />
        </div>
      </div>
      <div className="portal__visual portal--wx__visual"><WexelArt /></div>
    </article>
  )
}

export function HomePage() {
  const { c, lang } = useSite()
  const h = c.home
  const discover = (app: string) => c.ui.discoverTpl.replace('{app}', app)
  const lexiHref = lexiblitzUrl(lang)

  return (
    <>
      <section className="hub-hero">
        <div className="hub-hero__tiles" aria-hidden="true">
          {['W', 'O', 'R', 'D', 'L', 'X'].map((ch, i) => <span key={i}>{ch}</span>)}
        </div>
        <div className="wrap">
          <div className="hub-hero__head">
            <p className="kicker"><Sparkles size={14} aria-hidden="true" /> {h.eyebrow}</p>
            <h1>{h.h1}</h1>
            <p className="lead">{h.lead}</p>
          </div>

          <WexelPortal />

          <div className="portals">
            <article className="portal portal--lx" id="letrixa">
              <div className="portal__top">
                <img className="portal__logo" src="/img/letrixa-icon-96.webp" alt="" width="56" height="56" />
                <span className="chip chip--free">{c.ui.statusFree}</span>
              </div>
              <h2 className="portal__name portal__name--lx">LETRIXA</h2>
              <p className="portal__tagline">{h.letrixa.tagline}</p>
              <div className="portal__visual"><LetrixaBoard /></div>
              <p className="portal__desc">{h.letrixa.desc}</p>
              <ul className="portal__points">
                {h.letrixa.points.map((p) => <li key={p}>{p}</li>)}
              </ul>
              <div className="portal__actions">
                <a className="btn btn--lx" href={pathFor('letrixa', lang)}>
                  {discover('LETRIXA')} <ArrowRight size={18} aria-hidden="true" />
                </a>
                <PlayBadge top={c.ui.playBadgeTop} href={LETRIXA_PLAY_URL} />
              </div>
            </article>

            <article className="portal portal--lexi">
              <div className="portal__top">
                <img className="portal__logo" src="/img/lexiblitz-icon-96.webp" alt="" width="56" height="56" />
                <span className="chip chip--lexi">{LEXIBLITZ_IS_LIVE ? c.ui.statusFree : c.ui.statusBeta}</span>
              </div>
              <h2 className="portal__name portal__name--lexi">LexiBlitz</h2>
              <p className="portal__tagline">{h.lexiblitz.tagline}</p>
              <div className="portal__visual"><LexiDemo /></div>
              <p className="portal__desc">{h.lexiblitz.desc}</p>
              <ul className="portal__points">
                {h.lexiblitz.points.map((p) => <li key={p}>{p}</li>)}
              </ul>
              <div className="portal__actions">
                <a className="btn btn--lexi" href={lexiHref}>
                  {discover('LexiBlitz')} <ArrowRight size={18} aria-hidden="true" />
                </a>
                {LEXIBLITZ_IS_LIVE
                  ? <PlayBadge top={c.ui.playBadgeTop} href={LEXIBLITZ_PLAY_URL} tone="light" />
                  : <a className="btn btn--ghost" href={`${lexiHref}#waitlist`}>{c.ui.joinWaitlist}</a>}
              </div>
            </article>
          </div>
        </div>
      </section>

      <PromoSpotlight />

      <section className="section">
        <div className="wrap">
          <div className="section__head">
            <h2>{h.compareTitle}</h2>
            <p className="lead">{h.compareLead}</p>
          </div>
          <div className="table-scroll">
            <table className="cmp">
              <thead>
                <tr>
                  <td />
                  <th scope="col" className="cmp__wx">Wexel</th>
                  <th scope="col" className="cmp__lx">LETRIXA</th>
                  <th scope="col" className="cmp__lexi">LexiBlitz</th>
                </tr>
              </thead>
              <tbody>
                {h.compareRows.map((r) => (
                  <tr key={r.label}>
                    <th scope="row">{r.label}</th>
                    <td className="cmp__wx-cell">{r.wexel}</td>
                    <td>{r.letrixa}</td>
                    <td>{r.lexiblitz}</td>
                  </tr>
                ))}
                <tr>
                  <th scope="row">{h.compareAvailability}</th>
                  <td className="cmp__wx-cell">{c.ui.statusFree}</td>
                  <td>{c.ui.statusFree}</td>
                  <td>{LEXIBLITZ_IS_LIVE ? c.ui.statusFree : c.ui.statusBeta}</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </section>

      <section className="section section--alt">
        <div className="wrap">
          <div className="section__head">
            <h2>{h.learnTitle}</h2>
            <p className="lead">{h.learnLead}</p>
          </div>
          <div className="learn-group">
            <h3 className="learn-group__title learn-group__title--wx">Wexel</h3>
            <WexelCards />
          </div>
          <div className="learn-group">
            <h3 className="learn-group__title learn-group__title--lx">LETRIXA</h3>
            <GuideCards />
          </div>
          <div className="learn-group">
            <h3 className="learn-group__title learn-group__title--lexi">LexiBlitz</h3>
            <LexiCards />
          </div>
        </div>
      </section>

      <section className="section">
        <div className="wrap">
          <div className="section__head"><h2>{h.whyTitle}</h2></div>
          <ul className="features">
            {h.why.map((w) => (
              <li key={w.title} className="feature">
                <h3>{w.title}</h3>
                <p><RichText text={w.desc} /></p>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="section section--alt">
        <div className="wrap wrap--narrow">
          <div className="section__head"><h2>{c.ui.faqTitle}</h2></div>
          <FaqList items={h.faq} />
        </div>
      </section>

      <section className="cta-band">
        <div className="wrap cta-band__in">
          <div>
            <h2>{h.ctaTitle}</h2>
            <p>{h.ctaDesc}</p>
          </div>
          <div className="cta-band__actions">
            <a className="btn btn--wx" href={wexelUrl(lang)}>{discover('Wexel')}</a>
            <a className="btn btn--lx" href={pathFor('letrixa', lang)}>{discover('LETRIXA')}</a>
            <a className="btn btn--lexi" href={lexiHref}>{discover('LexiBlitz')}</a>
          </div>
        </div>
      </section>
    </>
  )
}
