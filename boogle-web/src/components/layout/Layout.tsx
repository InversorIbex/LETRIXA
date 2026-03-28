import { Outlet } from 'react-router-dom'
import { Header } from './Header'
import { useAuthStore } from '../../stores/authStore'

export function Layout() {
  const { player } = useAuthStore()
  const showAd = player && !player.isPremium

  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column' }}>
      <Header />
      <main style={{ flex: 1, display: 'flex', flexDirection: 'column' }}>
        <Outlet />
      </main>

      {/* Footer */}
      <footer
        style={{
          borderTop: '1px solid rgba(255,255,255,0.05)',
          padding: '12px 16px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          flexWrap: 'wrap',
          gap: 8,
        }}
      >
        {showAd ? (
          <p style={{ fontSize: 11, color: 'rgba(232,232,240,0.3)', margin: 0 }}>
            Publicidad ·{' '}
            <a href="/premium" style={{ color: '#2ec4b6', textDecoration: 'none' }}>
              Eliminar con Premium
            </a>
          </p>
        ) : (
          <span />
        )}
        <p style={{ fontSize: 11, color: 'rgba(232,232,240,0.2)', margin: 0, marginLeft: 'auto' }}>
          LETRIXA v1.0.0
        </p>
      </footer>
    </div>
  )
}
