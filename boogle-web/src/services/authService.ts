import { supabase } from './supabase'
import { PROMO_CODE } from '../utils/constants'

export async function signInWithGoogle(): Promise<void> {
  await supabase.auth.signInWithOAuth({
    provider: 'google',
    options: {
      redirectTo: window.location.origin + '/auth/callback',
    },
  })
}

export async function sendEmailOTP(email: string): Promise<void> {
  const { error } = await supabase.auth.signInWithOtp({
    email,
    options: { shouldCreateUser: true },
  })
  if (error) throw error
}

export async function verifyEmailOTP(email: string, token: string): Promise<boolean> {
  const { data, error } = await supabase.auth.verifyOtp({
    email,
    token,
    type: 'email',
  })
  if (error) return false
  return !!data.session
}

export function activatePromoCode(code: string): boolean {
  if (code.trim().toUpperCase() !== PROMO_CODE) return false
  const expires = new Date()
  expires.setDate(expires.getDate() + 30)
  localStorage.setItem('is_premium', 'true')
  localStorage.setItem('premium_expires_at', expires.toISOString())
  localStorage.setItem('premium_transaction_id', `TEST-${Date.now()}`)
  return true
}

export async function signOut(): Promise<void> {
  await supabase.auth.signOut()
  localStorage.removeItem('is_premium')
  localStorage.removeItem('premium_expires_at')
  localStorage.removeItem('premium_transaction_id')
}

export function isPremium(): boolean {
  if (localStorage.getItem('is_premium') !== 'true') return false
  const exp = localStorage.getItem('premium_expires_at')
  if (!exp) return false
  return new Date(exp) > new Date()
}

export function getSession() {
  return supabase.auth.getSession()
}
