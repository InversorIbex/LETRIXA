import { useEffect } from 'react'
import { useNavigate } from 'react-router-dom'
import { supabase } from '../services/supabase'
import { useAuthStore } from '../stores/authStore'
import { Loader2 } from 'lucide-react'

export default function AuthCallback() {
  const navigate = useNavigate()
  const { activatePremium } = useAuthStore()

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      if (session) {
        localStorage.setItem('player_id', session.user.id)
        activatePremium()
        navigate('/premium', { replace: true, state: { view: 'active' } })
      } else {
        navigate('/', { replace: true })
      }
    })
  }, [])

  return (
    <div className="min-h-screen flex items-center justify-center">
      <div className="flex flex-col items-center gap-4">
        <Loader2 className="w-8 h-8 animate-spin text-brand-cyan" />
        <p className="text-brand-muted">Verificando sesión...</p>
      </div>
    </div>
  )
}
