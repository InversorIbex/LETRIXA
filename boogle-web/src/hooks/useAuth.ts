import { useEffect } from 'react'
import { useAuthStore } from '../stores/authStore'
import { supabase } from '../services/supabase'
import { signInWithGoogle, sendEmailOTP, verifyEmailOTP, activatePromoCode, signOut, isPremium } from '../services/authService'

export function useAuth() {
  const { player, isLoading, loadPlayer, setPlayer, updatePlayer, activatePremium, logout } = useAuthStore()

  useEffect(() => {
    loadPlayer()
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      if (session?.user) {
        // Update player ID with Supabase Auth UUID
        const storedName = localStorage.getItem('player_name')
        if (storedName) {
          localStorage.setItem('player_id', session.user.id)
        }
      }
    })
    return () => subscription.unsubscribe()
  }, [loadPlayer])

  return {
    player,
    isLoading,
    isPremium: player?.isPremium ?? isPremium(),
    setPlayer,
    updatePlayer,
    activatePremium,
    signInWithGoogle,
    sendEmailOTP,
    verifyEmailOTP,
    activatePromoCode: (code: string) => {
      const ok = activatePromoCode(code)
      if (ok) activatePremium()
      return ok
    },
    logout: async () => {
      await signOut()
      logout()
    },
  }
}
