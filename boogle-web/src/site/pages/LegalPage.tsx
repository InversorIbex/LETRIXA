import { useSite } from '../useSite'
import type { LegalId } from '../routes'
import { Breadcrumbs } from '../components/Shell'
import { translations } from '../../i18n/translations'

/** Privacidad, términos y borrado de cuenta: los textos legales de siempre, ahora en HTML estático por idioma. */
export function LegalPage({ id }: { id: LegalId }) {
  const { c, lang } = useSite()
  const legal = translations[lang].legal
  const doc = legal[id]

  return (
    <div className="wrap wrap--narrow legal">
      <Breadcrumbs trail={[
        { page: 'home', label: c.ui.breadcrumbHome },
        { page: id, label: doc.title },
      ]} />
      <article className="prose">
        <h1>{doc.title}</h1>
        <p className="legal__meta">{id === 'deleteAccount' ? 'LETRIXA — com.letrixa.app' : legal.lastUpdated}</p>
        {doc.sections.map((s) => (
          <section key={s.title}>
            <h2>{s.title}</h2>
            <p className="legal__body">{s.body}</p>
          </section>
        ))}
      </article>
    </div>
  )
}
