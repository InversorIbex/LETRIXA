import { Outlet, Link } from 'react-router-dom'
import { Header } from './Header'

export function Layout() {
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
          <Link to="/privacy" style={{ fontSize: 12, color: 'rgba(238,240,248,0.5)', textDecoration: 'none' }}>
            Política de privacidad
          </Link>
          <Link to="/terms" style={{ fontSize: 12, color: 'rgba(238,240,248,0.5)', textDecoration: 'none' }}>
            Términos
          </Link>
          <a
            href="mailto:letrixagame@gmail.com"
            style={{ fontSize: 12, color: 'rgba(238,240,248,0.5)', textDecoration: 'none' }}
          >
            Contacto
          </a>
        </div>
        <div style={{ fontSize: 11, color: 'rgba(238,240,248,0.25)' }}>
          © 2026 LETRIXA · Manuel López · Ponferrada, España
        </div>
      </footer>
    </div>
  )
}
