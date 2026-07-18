import { Outlet, Link } from 'react-router-dom'
import { Header } from './Header'
import { Seo } from '../Seo'
import { useT } from '../../i18n/LanguageContext'

export function Layout() {
  const t = useT()
  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column' }}>
      <Seo />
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
          <Link to="/privacy" style={{ fontSize: 12, color: 'rgba(238,240,248,0.5)', textDecoration: 'none' }}>
            {t.footer.privacy}
          </Link>
          <Link to="/terms" style={{ fontSize: 12, color: 'rgba(238,240,248,0.5)', textDecoration: 'none' }}>
            {t.footer.terms}
          </Link>
          <a
            href="mailto:letrixagame@gmail.com"
            style={{ fontSize: 12, color: 'rgba(238,240,248,0.5)', textDecoration: 'none' }}
          >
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
