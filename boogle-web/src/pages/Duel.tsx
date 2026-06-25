import { useEffect, useState } from 'react'
import { useParams } from 'react-router-dom'
import { useT } from '../i18n/LanguageContext'

// Página de aterrizaje de un duelo: https://letrixa.vercel.app/duel/<id>
//
// En Android con la app instalada, el App Link verificado intercepta esta URL
// y abre LETRIXA directamente — esta página NO llega a renderizarse.
// Solo se ve si la app NO está instalada o se abre desde escritorio.
//   · Android sin la app  → redirige a Google Play.
//   · Escritorio / otro   → invita a abrir el reto desde la app.

const PLAY_URL =
  'https://play.google.com/store/apps/details?id=com.letrixa.app'

export default function Duel() {
  const { id } = useParams<{ id: string }>()
  const [isAndroid, setIsAndroid] = useState(false)
  const t = useT()

  useEffect(() => {
    const android = /android/i.test(navigator.userAgent)
    setIsAndroid(android)
    if (android) {
      // La app no está instalada (si lo estuviera, el App Link ya la habría
      // abierto). Llevar al usuario a la ficha de Google Play.
      const t = setTimeout(() => {
        window.location.href = PLAY_URL
      }, 1200)
      return () => clearTimeout(t)
    }
  }, [])

  return (
    <div className="flex min-h-[70vh] flex-col items-center justify-center px-6 text-center">
      <div className="mb-6 text-6xl">⚔️</div>
      <h1 className="mb-3 text-2xl font-bold text-white">
        {t.duel.title}
      </h1>
      <p className="mb-8 max-w-md text-white/70">
        {isAndroid ? t.duel.descAndroid : t.duel.descDesktop}
      </p>
      <a
        href={PLAY_URL}
        className="rounded-xl bg-purple-500 px-6 py-3 font-semibold text-white transition hover:bg-purple-400"
      >
        {t.duel.download}
      </a>
      {id && (
        <p className="mt-6 text-xs text-white/40">{t.duel.challengeLabel} {id}</p>
      )}
    </div>
  )
}
