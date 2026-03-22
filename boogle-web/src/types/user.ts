import type { Language } from './game'

export interface Player {
  id: string
  name: string
  avatar: string
  language: Language
  isPremium: boolean
  level: number
  totalPoints: number
  wins: number
  gamesPlayed: number
  premiumExpiresAt?: string
}

export interface Achievement {
  id: string
  category: 'words' | 'social' | 'dailyChallenge' | 'general' | 'streaks'
  title: string
  description: string
  currentValue: number
  targetValue: number
  isUnlocked: boolean
  unlockedAt?: string
  points: number
  icon: string
}
