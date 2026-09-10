import { useLanguage } from '../i18n/LanguageContext'
import { pathFor } from '../site/routes'

// 404 dentro de la SPA (una ruta de app.html que no existe). El 404 general del
// sitio es dist/404.html, estático. El botón es un <a>: la home no es ruta React.
export default function NotFound() {
  const { t, locale } = useLanguage()

  return (
    <div style={{
      minHeight: 'calc(100dvh - 64px)',
      display: 'flex', flexDirection: 'column',
      alignItems: 'center', justifyContent: 'center',
      gap: 24, textAlign: 'center', padding: 32,
    }}>
      <img
        src="/letri_happy.webp"
        className="animate-float"
        style={{ width: 140, opacity: 0.7 }}
        alt="Letri"
      />
      <div style={{
        fontFamily: 'Righteous, cursive', fontSize: 80,
        color: 'var(--c-muted-2)', lineHeight: 1,
      }}>
        404
      </div>
      <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 28, margin: 0, color: 'var(--c-text)' }}>
        {t.notFound.title}
      </h1>
      <p style={{ color: 'var(--c-muted)', maxWidth: 360, margin: 0, fontSize: 15, lineHeight: 1.6 }}>
        {t.notFound.desc}
      </p>
      <a
        href={pathFor('home', locale.content)}
        style={{
          padding: '12px 32px',
          background: 'linear-gradient(135deg, var(--c-cyan), var(--c-cyan-d))',
          border: 'none', borderRadius: 14, cursor: 'pointer',
          fontFamily: 'Righteous, cursive', fontSize: 16, color: '#041a18',
          boxShadow: '0 4px 20px rgba(46,196,182,0.4)',
          textDecoration: 'none',
        }}
      >
        {t.notFound.button}
      </a>
    </div>
  )
}
