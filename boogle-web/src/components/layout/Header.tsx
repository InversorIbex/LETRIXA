import { Link, useLocation } from 'react-router-dom'
import { Menu, X, Moon, Sun, Volume2, VolumeX, ChevronDown } from 'lucide-react'
import { useState, useRef, useEffect } from 'react'
import { useAuthStore } from '../../stores/authStore'
import { soundService } from '../../services/soundService'
import { motion, AnimatePresence } from 'framer-motion'
import { useT, useLanguage } from '../../utils/i18n'
import { LANGUAGE_FLAGS, LANGUAGE_NAMES } from '../../utils/constants'
import { getAvatarUrl, DEFAULT_AVATAR } from '../../utils/avatars'
import type { Language } from '../../types/game'

const LANGUAGES: Language[] = ['es', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT']

function LanguageSelector() {
  const { language, setLanguage } = useLanguage()
  const [open, setOpen] = useState(false)
  const ref = useRef<HTMLDivElement>(null)

  useEffect(() => {
    const handler = (e: MouseEvent) => {
      if (ref.current && !ref.current.contains(e.target as Node)) setOpen(false)
    }
    document.addEventListener('mousedown', handler)
    return () => document.removeEventListener('mousedown', handler)
  }, [])

  return (
    <div ref={ref} style={{ position: 'relative' }}>
      <button
        onClick={() => setOpen(v => !v)}
        style={{
          display: 'flex', alignItems: 'center', gap: 4,
          background: 'rgba(255,255,255,0.05)',
          border: '1px solid rgba(255,255,255,0.1)',
          borderRadius: 8, padding: '4px 8px',
          cursor: 'pointer', color: 'rgba(232,232,240,0.8)',
          fontSize: 13, fontWeight: 600,
        }}
        title="Cambiar idioma"
      >
        <span>{LANGUAGE_FLAGS[language]}</span>
        <ChevronDown size={12} style={{ opacity: 0.6 }} />
      </button>
      <AnimatePresence>
        {open && (
          <motion.div
            initial={{ opacity: 0, y: -4, scale: 0.95 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: -4, scale: 0.95 }}
            transition={{ duration: 0.15 }}
            style={{
              position: 'absolute', top: 'calc(100% + 6px)', right: 0,
              background: 'rgba(12,12,28,0.98)',
              border: '1px solid rgba(255,255,255,0.1)',
              borderRadius: 12, padding: 6,
              minWidth: 160, zIndex: 200,
              backdropFilter: 'blur(20px)',
              boxShadow: '0 8px 32px rgba(0,0,0,0.6)',
            }}
          >
            {LANGUAGES.map(lang => (
              <button
                key={lang}
                onClick={() => { setLanguage(lang); setOpen(false) }}
                style={{
                  display: 'flex', alignItems: 'center', gap: 8,
                  width: '100%', padding: '7px 10px', borderRadius: 8,
                  background: lang === language ? 'rgba(46,196,182,0.1)' : 'transparent',
                  border: 'none', cursor: 'pointer',
                  fontSize: 13, fontWeight: lang === language ? 700 : 500,
                  color: lang === language ? '#2ec4b6' : 'rgba(232,232,240,0.75)',
                  transition: 'all 0.15s',
                }}
                onMouseEnter={e => {
                  if (lang !== language) (e.currentTarget as HTMLButtonElement).style.background = 'rgba(255,255,255,0.06)'
                }}
                onMouseLeave={e => {
                  if (lang !== language) (e.currentTarget as HTMLButtonElement).style.background = 'transparent'
                }}
              >
                <span style={{ fontSize: 16 }}>{LANGUAGE_FLAGS[lang]}</span>
                <span>{LANGUAGE_NAMES[lang]}</span>
              </button>
            ))}
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  )
}

export function Header() {
  const { player, theme, toggleTheme } = useAuthStore()
  const location = useLocation()
  const [menuOpen, setMenuOpen] = useState(false)
  const [soundOn, setSoundOn] = useState(soundService.enabled)
  const t = useT()

  const handleToggleSound = () => {
    const next = !soundOn
    soundService.setEnabled(next)
    setSoundOn(next)
  }

  const navLinks = [
    { to: '/', label: t('nav_home') },
    { to: '/achievements', label: t('nav_achievements') },
    { to: '/profile', label: t('nav_profile') },
  ]

  return (
    <header
      style={{
        position: 'sticky',
        top: 0,
        zIndex: 50,
        background: 'rgba(10,10,20,0.85)',
        backdropFilter: 'blur(20px)',
        WebkitBackdropFilter: 'blur(20px)',
        borderBottom: '1px solid rgba(255,255,255,0.06)',
        boxShadow: '0 1px 0 rgba(46,196,182,0.08)',
      }}
    >
      <div className="max-w-6xl mx-auto px-4 h-16 flex items-center justify-between">

        {/* Logo */}
        <Link to="/" className="flex items-center gap-2.5 shrink-0 no-underline">
          <img
            src="/icono_launch.png"
            alt="LETRIXA"
            style={{ width: 36, height: 36, borderRadius: 10, objectFit: 'cover' }}
            onError={(e) => { (e.target as HTMLImageElement).style.display = 'none' }}
          />
          <span
            className="font-display"
            style={{
              fontSize: 22,
              letterSpacing: 3,
              background: 'linear-gradient(90deg, #2ec4b6, #63c8ff)',
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
              backgroundClip: 'text',
              fontWeight: 400,
            }}
          >
            LETRIXA
          </span>
        </Link>

        {/* Desktop nav */}
        <nav className="hidden md:flex items-center gap-8">
          {navLinks.map(({ to, label }) => {
            const active = location.pathname === to
            return (
              <Link
                key={to}
                to={to}
                style={{
                  fontSize: 14,
                  fontWeight: 600,
                  color: active ? '#2ec4b6' : 'rgba(232,232,240,0.55)',
                  textDecoration: 'none',
                  position: 'relative',
                  paddingBottom: 2,
                  transition: 'color 0.2s',
                }}
                onMouseEnter={e => { if (!active) (e.currentTarget as HTMLElement).style.color = '#e8e8f0' }}
                onMouseLeave={e => { if (!active) (e.currentTarget as HTMLElement).style.color = 'rgba(232,232,240,0.55)' }}
              >
                {label}
                {active && (
                  <motion.div
                    layoutId="nav-underline"
                    style={{
                      position: 'absolute',
                      bottom: -2,
                      left: 0,
                      right: 0,
                      height: 2,
                      background: 'linear-gradient(90deg, #2ec4b6, #63c8ff)',
                      borderRadius: 2,
                    }}
                  />
                )}
              </Link>
            )
          })}
        </nav>

        {/* Right side */}
        <div className="flex items-center gap-3">
          {player ? (
            <Link to="/profile" className="flex items-center gap-2 no-underline">
              {/* Avatar */}
              <div
                style={{
                  width: 36,
                  height: 36,
                  borderRadius: '50%',
                  border: '2px solid rgba(46,196,182,0.5)',
                  overflow: 'hidden',
                  background: 'rgba(46,196,182,0.08)',
                  boxShadow: '0 0 12px rgba(46,196,182,0.2)',
                  flexShrink: 0,
                }}
              >
                {getAvatarUrl(player.avatar ?? DEFAULT_AVATAR) ? (
                  <img
                    src={getAvatarUrl(player.avatar ?? DEFAULT_AVATAR)!}
                    alt="avatar"
                    style={{ width: '100%', height: '100%', objectFit: 'contain' }}
                  />
                ) : (
                  <span style={{ fontSize: 18, display: 'flex', alignItems: 'center', justifyContent: 'center', width: '100%', height: '100%' }}>
                    {player.avatar}
                  </span>
                )}
              </div>
              <span className="hidden sm:block" style={{ fontSize: 14, fontWeight: 600, color: '#e8e8f0' }}>
                {player.name}
              </span>
              {player.isPremium ? (
                <span
                  style={{
                    fontSize: 11,
                    fontWeight: 700,
                    color: '#ffd700',
                    background: 'rgba(255,215,0,0.1)',
                    border: '1px solid rgba(255,215,0,0.3)',
                    borderRadius: 20,
                    padding: '2px 8px',
                    letterSpacing: 0.5,
                  }}
                >
                  ✦ Premium
                </span>
              ) : null}
            </Link>
          ) : (
            <Link
              to="/premium"
              style={{
                fontSize: 13,
                fontWeight: 700,
                color: '#ffffff',
                background: 'linear-gradient(135deg, #ff9f1c, #e63946)',
                borderRadius: 20,
                padding: '5px 14px',
                textDecoration: 'none',
                boxShadow: '0 2px 12px rgba(255,159,28,0.3)',
                letterSpacing: 0.3,
              }}
            >
              ✦ Premium
            </Link>
          )}

          {/* Language selector */}
          <LanguageSelector />

          {/* Sound toggle */}
          <button
            onClick={handleToggleSound}
            style={{ color: 'rgba(232,232,240,0.5)', background: 'none', border: 'none', cursor: 'pointer', padding: 4 }}
            title={soundOn ? 'Silenciar' : 'Activar sonido'}
          >
            {soundOn ? <Volume2 size={16} /> : <VolumeX size={16} />}
          </button>

          {/* Theme toggle */}
          <button
            onClick={toggleTheme}
            style={{ color: 'rgba(232,232,240,0.5)', background: 'none', border: 'none', cursor: 'pointer', padding: 4 }}
            title={theme === 'dark' ? 'Modo claro' : 'Modo oscuro'}
          >
            {theme === 'dark' ? <Sun size={16} /> : <Moon size={16} />}
          </button>

          {/* Mobile hamburger */}
          <button
            className="md:hidden"
            style={{ color: 'rgba(232,232,240,0.6)', background: 'none', border: 'none', cursor: 'pointer', padding: 4 }}
            onClick={() => setMenuOpen(v => !v)}
          >
            {menuOpen ? <X size={20} /> : <Menu size={20} />}
          </button>
        </div>
      </div>

      {/* Mobile menu */}
      <AnimatePresence>
        {menuOpen && (
          <motion.div
            initial={{ height: 0, opacity: 0 }}
            animate={{ height: 'auto', opacity: 1 }}
            exit={{ height: 0, opacity: 0 }}
            transition={{ duration: 0.2 }}
            style={{ borderTop: '1px solid rgba(255,255,255,0.06)', overflow: 'hidden' }}
          >
            <nav style={{ display: 'flex', flexDirection: 'column', padding: '16px', gap: 4 }}>
              {navLinks.map(({ to, label }) => (
                <Link
                  key={to}
                  to={to}
                  style={{
                    fontSize: 15,
                    fontWeight: 600,
                    color: location.pathname === to ? '#2ec4b6' : '#e8e8f0',
                    textDecoration: 'none',
                    padding: '10px 8px',
                    borderRadius: 10,
                    background: location.pathname === to ? 'rgba(46,196,182,0.08)' : 'transparent',
                  }}
                  onClick={() => setMenuOpen(false)}
                >
                  {label}
                </Link>
              ))}
            </nav>
          </motion.div>
        )}
      </AnimatePresence>
    </header>
  )
}
