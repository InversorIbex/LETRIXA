import { create } from 'zustand'
import type { Player } from '../types/user'
import type { Language } from '../types/game'

function getOrCreatePlayerId(): string {
  let id = localStorage.getItem('player_id')
  if (!id) {
    id = `player_${Date.now()}`
    localStorage.setItem('player_id', id)
  }
  return id
}

function loadPlayerFromStorage(): Player | null {
  const name = localStorage.getItem('player_name')
  if (!name) return null
  const id = getOrCreatePlayerId()
  const isPrem = localStorage.getItem('is_premium') === 'true'
  const exp = localStorage.getItem('premium_expires_at')
  const isActuallyPremium = isPrem && exp ? new Date(exp) > new Date() : false
  return {
    id,
    name,
    avatar: localStorage.getItem('player_avatar') || '🎮',
    language: (localStorage.getItem('player_language') as Language) || 'es',
    isPremium: isActuallyPremium,
    level: 1,
    totalPoints: 0,
    wins: 0,
    gamesPlayed: 0,
  }
}

interface AuthState {
  player: Player | null
  isLoading: boolean
  theme: 'dark' | 'light'
  toggleTheme: () => void
  loadPlayer: () => void
  setPlayer: (player: Player) => void
  updatePlayer: (updates: Partial<Player>) => void
  setLanguage: (lang: Language) => void
  activatePremium: () => void
  logout: () => void
}

export const useAuthStore = create<AuthState>((set) => ({
  player: null,
  isLoading: true,
  theme: (localStorage.getItem('theme') as 'dark' | 'light') || 'dark',

  toggleTheme: () => {
    set((state) => {
      const next = state.theme === 'dark' ? 'light' : 'dark'
      localStorage.setItem('theme', next)
      document.documentElement.setAttribute('data-theme', next)
      return { theme: next }
    })
  },

  loadPlayer: () => {
    const player = loadPlayerFromStorage()
    const theme = (localStorage.getItem('theme') as 'dark' | 'light') || 'dark'
    document.documentElement.setAttribute('data-theme', theme)
    set({ player, isLoading: false, theme })
  },

  setPlayer: (player) => {
    localStorage.setItem('player_name', player.name)
    localStorage.setItem('player_avatar', player.avatar)
    localStorage.setItem('player_language', player.language)
    set({ player })
  },

  updatePlayer: (updates) => {
    set((state) => {
      if (!state.player) return state
      const updated = { ...state.player, ...updates }
      if (updates.name) localStorage.setItem('player_name', updates.name)
      if (updates.avatar) localStorage.setItem('player_avatar', updates.avatar)
      if (updates.language) localStorage.setItem('player_language', updates.language)
      return { player: updated }
    })
  },

  setLanguage: (lang) => {
    localStorage.setItem('player_language', lang)
    set((state) => ({
      player: state.player ? { ...state.player, language: lang } : state.player,
    }))
  },

  activatePremium: () => {
    localStorage.setItem('is_premium', 'true')
    const expires = new Date()
    expires.setDate(expires.getDate() + 30)
    localStorage.setItem('premium_expires_at', expires.toISOString())
    set((state) => ({
      player: state.player ? { ...state.player, isPremium: true } : null,
    }))
  },

  logout: () => {
    localStorage.removeItem('is_premium')
    localStorage.removeItem('premium_expires_at')
    set((state) => ({
      player: state.player ? { ...state.player, isPremium: false } : null,
    }))
  },
}))
