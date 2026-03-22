import { Outlet } from 'react-router-dom'
import { Header } from './Header'
import { useAuthStore } from '../../stores/authStore'

export function Layout() {
  const { player } = useAuthStore()
  const showAd = player && !player.isPremium

  return (
    <div className="min-h-screen bg-brand-bg flex flex-col">
      <Header />
      <main className="flex-1">
        <Outlet />
      </main>
      {showAd && (
        <div className="border-t border-white/6 bg-brand-surface/50 py-2 text-center">
          <p className="text-brand-muted text-xs">
            Publicidad • <a href="/premium" className="text-brand-cyan hover:underline">Eliminar con Premium</a>
          </p>
        </div>
      )}
    </div>
  )
}
