import { useEffect, useRef, useState } from 'react'
import { Globe, Check, ChevronDown } from 'lucide-react'
import { useLanguage } from '../i18n/LanguageContext'

/**
 * Selector de idioma para los 12 locales de LETRIXA.
 * Botón con bandera + menú desplegable. Persiste la elección y actualiza
 * el idioma del documento a través de LanguageProvider.
 */
export function LanguageSelector() {
  const { locale, setLocale, locales } = useLanguage()
  const [open, setOpen] = useState(false)
  const ref = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!open) return
    function onDocClick(e: MouseEvent) {
      if (ref.current && !ref.current.contains(e.target as Node)) setOpen(false)
    }
    function onKey(e: KeyboardEvent) {
      if (e.key === 'Escape') setOpen(false)
    }
    document.addEventListener('mousedown', onDocClick)
    document.addEventListener('keydown', onKey)
    return () => {
      document.removeEventListener('mousedown', onDocClick)
      document.removeEventListener('keydown', onKey)
    }
  }, [open])

  return (
    <div ref={ref} style={{ position: 'relative' }}>
      <button
        type="button"
        aria-label="Language"
        aria-haspopup="listbox"
        aria-expanded={open}
        onClick={() => setOpen((o) => !o)}
        style={{
          display: 'inline-flex', alignItems: 'center', gap: 6,
          padding: '7px 10px',
          borderRadius: 999,
          background: 'rgba(255,255,255,0.06)',
          border: '1px solid rgba(255,255,255,0.15)',
          color: 'rgba(238,240,248,0.85)',
          fontSize: 13, fontWeight: 700,
          cursor: 'pointer',
          lineHeight: 1,
        }}
      >
        <Globe size={15} style={{ opacity: 0.7 }} />
        <span style={{ fontSize: 16 }}>{locale.flag}</span>
        <ChevronDown
          size={14}
          style={{ transform: open ? 'rotate(180deg)' : 'none', transition: 'transform 0.2s', opacity: 0.6 }}
        />
      </button>

      {open && (
        <ul
          role="listbox"
          style={{
            position: 'absolute',
            top: 'calc(100% + 8px)',
            right: 0,
            zIndex: 100,
            minWidth: 210,
            maxHeight: 360,
            overflowY: 'auto',
            margin: 0,
            padding: 6,
            listStyle: 'none',
            borderRadius: 14,
            background: 'rgba(15,23,42,0.98)',
            border: '1px solid rgba(168,85,247,0.25)',
            boxShadow: '0 18px 48px rgba(0,0,0,0.5)',
            backdropFilter: 'blur(12px)',
          }}
        >
          {locales.map((l) => {
            const active = l.code === locale.code
            return (
              <li key={l.code} role="option" aria-selected={active}>
                <button
                  type="button"
                  onClick={() => { setLocale(l.code); setOpen(false) }}
                  style={{
                    width: '100%',
                    display: 'flex', alignItems: 'center', gap: 12,
                    padding: '10px 12px',
                    borderRadius: 10,
                    background: active ? 'rgba(132,204,22,0.12)' : 'transparent',
                    border: 'none',
                    color: active ? '#BEF264' : 'rgba(238,240,248,0.85)',
                    fontSize: 14, fontWeight: active ? 700 : 500,
                    cursor: 'pointer',
                    textAlign: 'left',
                  }}
                  onMouseEnter={(e) => { if (!active) e.currentTarget.style.background = 'rgba(255,255,255,0.06)' }}
                  onMouseLeave={(e) => { if (!active) e.currentTarget.style.background = 'transparent' }}
                >
                  <span style={{ fontSize: 20, width: 24, textAlign: 'center' }}>{l.flag}</span>
                  <span style={{ flex: 1 }}>{l.name}</span>
                  {active && <Check size={16} />}
                </button>
              </li>
            )
          })}
        </ul>
      )}
    </div>
  )
}
