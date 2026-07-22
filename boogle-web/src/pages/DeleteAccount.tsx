import { Link } from 'react-router-dom'
import { useT } from '../i18n/LanguageContext'

// Página pública de solicitud de borrado de cuenta (RGPD art. 17 + requisito
// obligatorio de Google Play: URL web accesible para pedir el borrado, además
// de la ruta in-app). Traducida a los 12 idiomas vía i18n (t.legal.deleteAccount).

const sectionStyle: React.CSSProperties = { marginBottom: 28 }
const h2Style: React.CSSProperties = {
  fontFamily: 'Righteous, cursive', fontSize: 22, color: 'var(--c-text)', margin: '0 0 10px',
}
const pStyle: React.CSSProperties = {
  color: 'var(--c-muted)', lineHeight: 1.7, fontSize: 15, whiteSpace: 'pre-wrap',
}

function Section({ title, body }: { title: string; body: string }) {
  return (
    <section style={sectionStyle}>
      <h2 style={h2Style}>{title}</h2>
      <p style={pStyle}>{body}</p>
    </section>
  )
}

export default function DeleteAccount() {
  const t = useT()
  const page = t.legal.deleteAccount

  return (
    <article style={{ maxWidth: 820, margin: '0 auto', padding: '32px 24px 80px', color: 'var(--c-text)' }}>
      <header style={{ marginBottom: 32 }}>
        <Link to="/" style={{ color: 'var(--c-muted-2)', fontSize: 14, textDecoration: 'none' }}>
          {t.legal.back}
        </Link>
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 36, margin: '12px 0 6px' }}>
          {page.title}
        </h1>
        <div style={{ color: 'var(--c-muted-2)', fontSize: 13 }}>LETRIXA — com.letrixa.app</div>
      </header>

      {page.sections.map((s) => (
        <Section key={s.title} title={s.title} body={s.body} />
      ))}
    </article>
  )
}
