import { ArrowRight } from 'lucide-react'
import type { ReactNode } from 'react'
import { RichText } from '../context'
import { useSite } from '../useSite'
import { GUIDE_IDS, pathFor, type GuideId } from '../routes'
import { LETRIXA_PLAY_URL } from '../config'
import { Breadcrumbs } from '../components/Shell'
import { DailyGrid, EloCard, LetrixaBoard, OfflineVisual, PlayBadge, RoomCard } from '../components/Visuals'
import { FaqList } from './shared'
import { GuideCards } from './HomePage'

const VISUALS: Record<GuideId, ReactNode> = {
  howToPlay: <LetrixaBoard />,
  friends: <RoomCard />,
  competitive: <EloCard />,
  daily: <DailyGrid />,
  offline: <OfflineVisual />,
}

export function GuidePage({ id }: { id: GuideId }) {
  const { c, lang } = useSite()
  const g = c.guides[id]
  // Tres guías relacionadas: las siguientes en el orden del sitio, dando la vuelta.
  const at = GUIDE_IDS.indexOf(id)
  const related = [1, 2, 3].map((k) => GUIDE_IDS[(at + k) % GUIDE_IDS.length])

  return (
    <>
      <section className="g-hero">
        <div className="wrap">
          <Breadcrumbs trail={[
            { page: 'home', label: c.ui.breadcrumbHome },
            { page: 'letrixa', label: 'LETRIXA' },
            { page: id, label: g.crumb },
          ]} />
          <div className="g-hero__grid">
            <div>
              <p className="kicker">{g.eyebrow}</p>
              <h1>{g.h1}</h1>
              <p className="lead"><RichText text={g.lead} /></p>
              <div className="actions">
                <PlayBadge top={c.ui.playBadgeTop} href={LETRIXA_PLAY_URL} />
                <a className="btn btn--ghost" href={pathFor('letrixa', lang)}>
                  {c.ui.discoverTpl.replace('{app}', 'LETRIXA')} <ArrowRight size={18} aria-hidden="true" />
                </a>
              </div>
            </div>
            <div className={`g-hero__visual g-hero__visual--${id}`}>{VISUALS[id]}</div>
          </div>
        </div>
      </section>

      <div className="wrap g-layout">
        <aside className="toc">
          <p className="toc__title">{c.ui.onThisPage}</p>
          <ol>
            {g.sections.map((s) => <li key={s.id}><a href={`#${s.id}`}>{s.h2}</a></li>)}
            <li><a href="#faq">{c.ui.faqTitle}</a></li>
          </ol>
        </aside>

        <article className="prose">
          {g.sections.map((s) => {
            const List = s.ordered ? 'ol' : 'ul'
            return (
              <section key={s.id} id={s.id}>
                <h2>{s.h2}</h2>
                {s.body?.map((para, i) => <p key={i}><RichText text={para} /></p>)}
                {s.list && (
                  <List>{s.list.map((li) => <li key={li}><RichText text={li} /></li>)}</List>
                )}
                {s.table && (
                  <div className="table-scroll">
                    <table>
                      <thead><tr><th scope="col">{s.table.head[0]}</th><th scope="col">{s.table.head[1]}</th></tr></thead>
                      <tbody>
                        {s.table.rows.map(([a, b]) => <tr key={a}><th scope="row">{a}</th><td>{b}</td></tr>)}
                      </tbody>
                    </table>
                  </div>
                )}
              </section>
            )
          })}

          <section id="faq">
            <h2>{c.ui.faqTitle}</h2>
            <FaqList items={g.faq} />
          </section>

          {g.note && <p className="note">{g.note}</p>}
        </article>
      </div>

      <section className="section section--alt">
        <div className="wrap">
          <div className="section__head"><h2>{c.ui.relatedTitle}</h2></div>
          <GuideCards ids={related} />
        </div>
      </section>

      <section className="cta-band cta-band--lx">
        <div className="wrap cta-band__in">
          <div>
            <h2>{c.letrixa.ctaTitle}</h2>
            <p>{c.letrixa.ctaDesc}</p>
          </div>
          <PlayBadge top={c.ui.playBadgeTop} href={LETRIXA_PLAY_URL} />
        </div>
      </section>
    </>
  )
}
