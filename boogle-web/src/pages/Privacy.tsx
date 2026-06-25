import { Link } from 'react-router-dom'
import { useT } from '../i18n/LanguageContext'

const sectionStyle: React.CSSProperties = {
  marginBottom: 28,
}
const h2Style: React.CSSProperties = {
  fontFamily: 'Righteous, cursive',
  fontSize: 22,
  color: 'var(--c-text)',
  margin: '0 0 10px',
}
const pStyle: React.CSSProperties = {
  color: 'var(--c-muted)',
  lineHeight: 1.7,
  fontSize: 15,
  whiteSpace: 'pre-wrap',
}

function Section({ title, body }: { title: string; body: string }) {
  return (
    <section style={sectionStyle}>
      <h2 style={h2Style}>{title}</h2>
      <p style={pStyle}>{body}</p>
    </section>
  )
}

export default function Privacy() {
  const t = useT()
  const page = t.legal.privacy

  return (
    <article style={{
      maxWidth: 820, margin: '0 auto', padding: '32px 24px 80px', color: 'var(--c-text)',
    }}>
      <header style={{ marginBottom: 32 }}>
        <Link to="/" style={{ color: 'var(--c-muted-2)', fontSize: 14, textDecoration: 'none' }}>
          {t.legal.back}
        </Link>
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 36, margin: '12px 0 6px' }}>
          {page.title}
        </h1>
        <div style={{ color: 'var(--c-muted-2)', fontSize: 13 }}>
          {t.legal.lastUpdated}
        </div>
      </header>

      {page.sections.map((s) => (
        <Section key={s.title} title={s.title} body={s.body} />
      ))}
    </article>
  )
}
