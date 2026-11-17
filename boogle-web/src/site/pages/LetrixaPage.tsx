import { ArrowRight, Bot, CalendarDays, Crown, Swords, Timer, Users } from 'lucide-react'
import type { ReactNode } from 'react'
import { RichText } from '../context'
import { useSite } from '../useSite'
import { pathFor, type GuideId } from '../routes'
import { GAME_LANGUAGES, LETRIXA_PLAY_URL } from '../config'
import { Breadcrumbs } from '../components/Shell'
import { PromoSpotlight } from '../components/Promo'
import { LetrixaBoard, PlayBadge } from '../components/Visuals'
import { FaqList } from './shared'
import { GuideCards } from './HomePage'

const MODE_ICONS: Partial<Record<GuideId, ReactNode>> = {
  competitive: <Swords size={24} />,
  friends: <Users size={24} />,
  daily: <CalendarDays size={24} />,
  offline: <Bot size={24} />,
  howToPlay: <Timer size={24} />,
}

export function LetrixaPage() {
  const { c, lang } = useSite()
  const p = c.letrixa

  return (
    <>
      <section className="lx-hero">
        <div className="wrap">
          <Breadcrumbs trail={[
            { page: 'home', label: c.ui.breadcrumbHome },
            { page: 'letrixa', label: 'LETRIXA' },
          ]} />
          <div className="lx-hero__grid">
            <div>
              <p className="kicker kicker--lx">{p.eyebrow}</p>
              <h1>{p.h1}</h1>
              <p className="lead">{p.lead}</p>
              <div className="actions">
                <PlayBadge top={c.ui.playBadgeTop} href={LETRIXA_PLAY_URL} />
                <a className="btn btn--ghost-dark" href={pathFor('howToPlay', lang)}>
                  {c.ui.navHowToPlay} <ArrowRight size={18} aria-hidden="true" />
                </a>
              </div>
            </div>
            <div className="lx-hero__visual">
              <LetrixaBoard />
              <img
                className="lx-hero__mascot"
                src="/img/letri-champion-400.webp"
                alt="Letri"
                width="400"
                height="600"
                fetchPriority="high"
              />
            </div>
          </div>
          <ul className="stats">
            {p.stats.map((s) => (
              <li key={s.label}><strong>{s.value}</strong><span>{s.label}</span></li>
            ))}
          </ul>
        </div>
      </section>

      <PromoSpotlight />

      <section className="section">
        <div className="wrap">
          <div className="section__head">
            <h2>{p.howTitle}</h2>
            <p className="lead"><RichText text={p.howLead} /></p>
          </div>
          <ol className="steps">
            {p.howSteps.map((s) => (
              <li key={s.title}>
                <h3>{s.title}</h3>
                <p><RichText text={s.desc} /></p>
              </li>
            ))}
          </ol>
        </div>
      </section>

      <section className="section section--alt">
        <div className="wrap">
          <div className="section__head">
            <h2>{p.modesTitle}</h2>
            <p className="lead">{p.modesLead}</p>
          </div>
          <ul className="modes">
            {p.modes.map((m) => (
              <li key={m.title} className="mode">
                <span className="mode__icon">{MODE_ICONS[m.guide]}</span>
                <p className="mode__tag">{m.tag}</p>
                <h3>{m.title}</h3>
                <p><RichText text={m.desc} /></p>
                <a className="mode__link" href={pathFor(m.guide, lang)}>
                  {c.guides[m.guide].card.title} <ArrowRight size={16} aria-hidden="true" />
                </a>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="section">
        <div className="wrap">
          <div className="section__head"><h2>{p.featuresTitle}</h2></div>
          <ul className="features">
            {p.features.map((f) => (
              <li key={f.title} className="feature">
                <h3>{f.title}</h3>
                <p><RichText text={f.desc} /></p>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="section">
        <div className="wrap">
          <div className="premium">
            <span className="premium__icon"><Crown size={30} aria-hidden="true" /></span>
            <div>
              <h2>{p.premiumTitle}</h2>
              <p>{p.premiumDesc}</p>
              <ul className="checks">
                {p.premiumPoints.map((pt) => <li key={pt}>{pt}</li>)}
              </ul>
            </div>
          </div>
        </div>
      </section>

      <section className="section section--alt">
        <div className="wrap">
          <div className="section__head">
            <h2>{p.languagesTitle}</h2>
            <p className="lead">{p.languagesDesc}</p>
          </div>
          <ul className="langs">
            {GAME_LANGUAGES.map((l) => <li key={l}>{l}</li>)}
          </ul>
        </div>
      </section>

      <section className="section">
        <div className="wrap">
          <div className="section__head"><h2>{c.home.guidesTitle}</h2></div>
          <GuideCards />
        </div>
      </section>

      <section className="section section--alt">
        <div className="wrap wrap--narrow">
          <div className="section__head"><h2>{c.ui.faqTitle}</h2></div>
          <FaqList items={p.faq} />
        </div>
      </section>

      <section className="cta-band cta-band--lx">
        <div className="wrap cta-band__in">
          <div>
            <h2>{p.ctaTitle}</h2>
            <p>{p.ctaDesc}</p>
          </div>
          <PlayBadge top={c.ui.playBadgeTop} href={LETRIXA_PLAY_URL} />
        </div>
      </section>
    </>
  )
}
