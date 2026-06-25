import { Link, useLocation } from 'react-router-dom'
import { useT } from '../../i18n/LanguageContext'
import { LanguageSelector } from '../LanguageSelector'

const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.letrixa.app'

export function Header() {
  const location = useLocation()
  const isLanding = location.pathname === '/'
  const t = useT()

  return (
    <header
      style={{
        position: 'sticky',
        top: 0,
        zIndex: 50,
        background: isLanding ? 'rgba(15,23,42,0.65)' : 'rgba(15,23,42,0.92)',
        backdropFilter: 'blur(20px)',
        WebkitBackdropFilter: 'blur(20px)',
        borderBottom: '1px solid rgba(168,85,247,0.12)',
      }}
    >
      <div
        style={{
          maxWidth: 1200, margin: '0 auto',
          padding: '0 24px',
          height: 64,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          gap: 24,
        }}
      >
        <Link to="/" style={{ display: 'flex', alignItems: 'center', gap: 10, textDecoration: 'none' }}>
          <img
            src="/icono_launch.png"
            alt=""
            style={{ width: 36, height: 36, borderRadius: 10, objectFit: 'cover' }}
          />
          <span
            style={{
              fontFamily: "'Righteous', 'Impact', sans-serif",
              fontSize: 24,
              letterSpacing: 3,
              background: 'linear-gradient(135deg, #06B6D4 0%, #84CC16 50%, #A855F7 100%)',
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
              backgroundClip: 'text',
            }}
          >
            LETRIXA
          </span>
        </Link>

        <nav style={{ display: 'flex', alignItems: 'center', gap: 18 }}>
          <Link
            to="/privacy"
            style={{
              fontSize: 13, fontWeight: 600,
              color: 'rgba(238,240,248,0.6)',
              textDecoration: 'none',
            }}
          >
            {t.nav.privacy}
          </Link>
          <Link
            to="/terms"
            style={{
              fontSize: 13, fontWeight: 600,
              color: 'rgba(238,240,248,0.6)',
              textDecoration: 'none',
            }}
          >
            {t.nav.terms}
          </Link>
          <LanguageSelector />
          <a
            href={PLAY_URL}
            target="_blank"
            rel="noopener"
            style={{
              fontSize: 13, fontWeight: 800,
              color: '#0F172A',
              padding: '9px 18px',
              borderRadius: 999,
              background: 'linear-gradient(135deg, #84CC16, #06B6D4)',
              textDecoration: 'none',
              boxShadow: '0 6px 20px rgba(132,204,22,0.35)',
              letterSpacing: 0.4,
            }}
          >
            {t.nav.download}
          </a>
        </nav>
      </div>
    </header>
  )
}
