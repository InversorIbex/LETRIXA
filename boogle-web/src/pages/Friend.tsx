import { useEffect, useState } from 'react'
import { useParams } from 'react-router-dom'
import { useT } from '../i18n/LanguageContext'

// Página de aterrizaje del enlace de amistad: https://www.letrixa.app/friend/<código>
//
// Igual que /join: con la app instalada, el App Link verificado intercepta la
// URL y esta página NO se renderiza (la app abre el diálogo de "¿aceptas la
// amistad?"). Solo se ve sin la app o desde escritorio.
//
// El texto deja claro de qué va el enlace: es una solicitud de AMISTAD, no una
// invitación a una partida. Quien lo abre tiene que saber qué va a aceptar.

const PLAY_URL =
  'https://play.google.com/store/apps/details?id=com.letrixa.app'

export default function Friend() {
  const { code } = useParams<{ code: string }>()
  const [isAndroid, setIsAndroid] = useState(false)
  const t = useT()

  useEffect(() => {
    const android = /android/i.test(navigator.userAgent)
    setIsAndroid(android)
    if (android && code) {
      // Intentar abrir la app directamente aunque el App Link verificado no
      // haya interceptado la URL (típico al abrir el enlace desde el navegador
      // interno de WhatsApp/Instagram, que no honra los App Links). El intent
      // explícito por `package` abre LETRIXA si está instalada; si no lo está,
      // Android navega solo a `browser_fallback_url` (Google Play).
      const intentUrl =
        `intent://www.letrixa.app/friend/${encodeURIComponent(code)}` +
        `#Intent;scheme=https;package=com.letrixa.app;` +
        `S.browser_fallback_url=${encodeURIComponent(PLAY_URL)};end`
      const timer = setTimeout(() => {
        window.location.href = intentUrl
      }, 800)
      return () => clearTimeout(timer)
    }
  }, [code])

  return (
    <div className="flex min-h-[70vh] flex-col items-center justify-center px-6 text-center">
      <div className="mb-6 text-6xl">🤝</div>
      <h1 className="mb-3 text-2xl font-bold text-white">{t.friend.title}</h1>
      <p className="mb-8 max-w-md text-white/70">
        {isAndroid ? t.friend.descAndroid : t.friend.descDesktop}
      </p>
      {code && (
        <p className="mb-8 rounded-xl border border-white/10 bg-white/5 px-6 py-3 font-mono text-2xl tracking-[0.3em] text-white">
          {code.toUpperCase()}
        </p>
      )}
      <a
        href={PLAY_URL}
        className="rounded-xl bg-purple-500 px-6 py-3 font-semibold text-white transition hover:bg-purple-400"
      >
        {t.friend.download}
      </a>
    </div>
  )
}
