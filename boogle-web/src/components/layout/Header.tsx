import { Link } from 'react-router-dom'
import { useLanguage } from '../../i18n/LanguageContext'
import { LanguageSelector } from '../LanguageSelector'
import { useIsMobile } from '../../hooks/useMediaQuery'
import { pathFor } from '../../site/routes'
import { LETRIXA_PLAY_URL } from '../../site/config'

const navLinkStyle = {
  fontSize: 13, fontWeight: 600,
  color: 'rgba(238,240,248,0.6)',
  textDecoration: 'none',
}

// Cabecera de la SPA. Solo /reto es una ruta React (<Link>); la home y las
// legales son páginas estáticas y se enlazan con <a> para cargarlas enteras.
export function Header() {
  const { t, locale } = useLanguage()
  const isMobile = useIsMobile()
  const lang = locale.content

  return (
    <header
      style={{
        position: 'sticky',
        top: 0,
        zIndex: 50,
        background: 'rgba(15,23,42,0.92)',
        backdropFilter: 'blur(20px)',
        WebkitBackdropFilter: 'blur(20px)',
        borderBottom: '1px solid rgba(168,85,247,0.12)',
      }}
    >
      <div
        style={{
          maxWidth: 1200, margin: '0 auto',
          padding: isMobile ? '0 14px' : '0 24px',
          height: 64,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          gap: isMobile ? 10 : 24,
          position: 'relative',
        }}
      >
        {/* Reto diario web: centrado de verdad (absoluto), para que no lo
            desplacen el logo ni los botones de la derecha. Oculto en móvil
            porque ahí no cabe junto al selector de idioma y Descargar. */}
        {!isMobile && (
          <Link
            to={lang === 'en' ? '/reto' : `/${lang}/reto`}
            style={{
              position: 'absolute',
              left: '50%',
              transform: 'translateX(-50%)',
              display: 'inline-flex',
              alignItems: 'center',
              gap: 8,
              padding: '9px 20px',
              borderRadius: 999,
              background: 'linear-gradient(135deg, rgba(251,191,36,0.22), rgba(251,191,36,0.10))',
              border: '1px solid rgba(251,191,36,0.55)',
              boxShadow: '0 0 24px rgba(251,191,36,0.22)',
              color: '#fcd34d',
              fontSize: 13.5,
              fontWeight: 800,
              letterSpacing: 0.3,
              textDecoration: 'none',
              whiteSpace: 'nowrap',
            }}
          >
            <span aria-hidden="true">🎯</span>
            {t.daily.navCta}
          </Link>
        )}
        <a href={pathFor('home', lang)} style={{ display: 'flex', alignItems: 'center', gap: 10, textDecoration: 'none' }}>
          <img
            src="/img/letrixa-icon-96.webp"
            alt=""
            width={36}
            height={36}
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
        </a>

        <nav style={{ display: 'flex', alignItems: 'center', gap: isMobile ? 10 : 18 }}>
          {!isMobile && (
            <>
              <a href={pathFor('privacy', lang)} style={navLinkStyle}>{t.nav.privacy}</a>
              <a href={pathFor('terms', lang)} style={navLinkStyle}>{t.nav.terms}</a>
            </>
          )}
          <LanguageSelector />
          <a
            href={LETRIXA_PLAY_URL}
            target="_blank"
            rel="noopener"
            style={{
              fontSize: 13, fontWeight: 800,
              color: '#0F172A',
              padding: isMobile ? '8px 14px' : '9px 18px',
              borderRadius: 999,
              background: 'linear-gradient(135deg, #84CC16, #06B6D4)',
              textDecoration: 'none',
              boxShadow: '0 6px 20px rgba(132,204,22,0.35)',
              letterSpacing: 0.4,
              whiteSpace: 'nowrap',
            }}
          >
            {t.nav.download}
          </a>
        </nav>
      </div>
    </header>
  )
}
