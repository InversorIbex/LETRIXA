import { Outlet } from 'react-router-dom'
import { Header } from './Header'
import { useLanguage } from '../../i18n/LanguageContext'
import { pathFor } from '../../site/routes'

const linkStyle = { fontSize: 12, color: 'rgba(238,240,248,0.5)', textDecoration: 'none' }

// Marco de la SPA (/duel, /join, /friend, /reto). Los enlaces a privacidad y
// términos son <a> y no <Link>: esas páginas son HTML estático, no rutas React.
export function Layout() {
  const { t, locale } = useLanguage()
  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column' }}>
      <Header />
      <main style={{ flex: 1, display: 'flex', flexDirection: 'column' }}>
        <Outlet />
      </main>

      <footer
        style={{
          borderTop: '1px solid rgba(168,85,247,0.1)',
          padding: '24px 24px 32px',
          textAlign: 'center',
        }}
      >
        <div style={{ display: 'flex', justifyContent: 'center', gap: 24, marginBottom: 12, flexWrap: 'wrap' }}>
          <a href={pathFor('privacy', locale.content)} style={linkStyle}>
            {t.footer.privacy}
          </a>
          <a href={pathFor('terms', locale.content)} style={linkStyle}>
            {t.footer.terms}
          </a>
          <a href="mailto:letrixagame@gmail.com" style={linkStyle}>
            {t.footer.contact}
          </a>
        </div>
        <div style={{ display: 'flex', justifyContent: 'center', gap: 20, marginBottom: 14, flexWrap: 'wrap' }}>
          <a
            href="https://www.instagram.com/letrixaapp/"
            target="_blank"
            rel="noopener noreferrer"
            aria-label="Instagram"
            style={{ fontSize: 13, color: 'rgba(238,240,248,0.6)', textDecoration: 'none', fontWeight: 600 }}
          >
            Instagram
          </a>
          <a
            href="https://www.tiktok.com/@letrixaapp"
            target="_blank"
            rel="noopener noreferrer"
            aria-label="TikTok"
            style={{ fontSize: 13, color: 'rgba(238,240,248,0.6)', textDecoration: 'none', fontWeight: 600 }}
          >
            TikTok
          </a>
        </div>
        <div style={{ fontSize: 11, color: 'rgba(238,240,248,0.25)' }}>
          © 2026 LETRIXA · Manuel López · Ponferrada, España
        </div>
      </footer>
    </div>
  )
}
