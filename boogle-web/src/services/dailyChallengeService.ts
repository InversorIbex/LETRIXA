import type { Language } from '../types/game'
import { LETTER_DISTRIBUTIONS } from '../utils/constants'

export type LetterResult = 'correct' | 'present' | 'absent'

export interface DailyWordleState {
  date: string
  language: string
  attempts: string[]
  results: LetterResult[][]
  status: 'playing' | 'won' | 'lost'
  streak: number
  lastPlayedDate: string
  totalPlayed: number
}

const DAILY_KEY = 'letrixa_daily_wordle'
export const DAILY_BOARD_SIZE = 6 as const
export const WORD_LENGTH = 7
export const MAX_ATTEMPTS = 5

const FALLBACK_WORDS: Record<Language, string[]> = {
  es:    ['EJEMPLO', 'TABLERO', 'JUGADOR', 'PARTIDA', 'PALABRA', 'IDIOMAS', 'PRIMERO'],
  en_US: ['EXAMPLE', 'LETTERS', 'PLAYERS', 'WINNERS', 'KINGDOM', 'FIGHTER', 'PATTERN'],
  en_GB: ['EXAMPLE', 'LETTERS', 'PLAYERS', 'WINNERS', 'KINGDOM', 'FIGHTER', 'PATTERN'],
  fr:    ['EXEMPLE', 'TABLEAU', 'JOUEURS', 'GAGNANT', 'COMBATS', 'LETTRES', 'PREMIER'],
  de:    ['SPIELER', 'TABELLE', 'ABSTAND', 'RICHTIG', 'EINFACH', 'KLEINER', 'GROSSER'],
  pt_BR: ['EXEMPLO', 'JOGADOR', 'PARTIDA', 'PALAVRA', 'VITORIA', 'COMBATE', 'LETRIXA'],
  pt_PT: ['EXEMPLO', 'JOGADOR', 'PARTIDA', 'PALAVRA', 'VITORIA', 'COMBATE', 'LETRIXA'],
}

function getDailySeed(date: Date, language: Language): number {
  const dateNum = date.getFullYear() * 10000 + (date.getMonth() + 1) * 100 + date.getDate()
  const langCode = language.charCodeAt(0) + language.charCodeAt(1)
  return (dateNum + langCode * 1000) >>> 0
}

function seededRandom(seed: number) {
  let s = seed | 0
  return (): number => {
    s = (Math.imul(1664525, s) + 1013904223) | 0
    return (s >>> 0) / 4294967296
  }
}

function buildLetterPool(dist: Record<string, number>): string[] {
  return Object.entries(dist).flatMap(([letter, count]) =>
    Array(Math.max(1, Math.floor(count))).fill(letter)
  )
}

function generateAdjacentPath(size: number, length: number, rng: () => number): [number, number][] {
  for (let attempt = 0; attempt < 1000; attempt++) {
    const path: [number, number][] = []
    const visited = new Set<string>()
    let r = Math.floor(rng() * size)
    let c = Math.floor(rng() * size)
    path.push([r, c])
    visited.add(`${r},${c}`)
    let ok = true
    for (let i = 1; i < length; i++) {
      const neighbors: [number, number][] = []
      for (let dr = -1; dr <= 1; dr++) {
        for (let dc = -1; dc <= 1; dc++) {
          if (dr === 0 && dc === 0) continue
          const nr = r + dr, nc = c + dc
          if (nr >= 0 && nr < size && nc >= 0 && nc < size && !visited.has(`${nr},${nc}`)) {
            neighbors.push([nr, nc])
          }
        }
      }
      if (!neighbors.length) { ok = false; break }
      const pick = neighbors[Math.floor(rng() * neighbors.length)]
      path.push(pick)
      visited.add(`${pick[0]},${pick[1]}`)
      r = pick[0]; c = pick[1]
    }
    if (ok) return path
  }
  return Array.from({ length }, (_, i) => [Math.min(i, size - 1), i % size] as [number, number])
}

export function getDailyWord(language: Language, dictionary: Set<string>, date = new Date()): string {
  const seed = getDailySeed(date, language)
  const rng = seededRandom(seed)
  const sevenLetterWords = Array.from(dictionary)
    .map(w => w.toUpperCase())
    .filter(w => w.length === WORD_LENGTH)
  if (!sevenLetterWords.length) {
    const fallbacks = FALLBACK_WORDS[language] ?? FALLBACK_WORDS['es']
    return fallbacks[Math.floor(rng() * fallbacks.length)]
  }
  return sevenLetterWords[Math.floor(rng() * sevenLetterWords.length)]
}

export function getDailyBoard(language: Language, word: string, date = new Date()): string[][] {
  const seed = getDailySeed(date, language) + 7777
  const rng = seededRandom(seed)
  const board: string[][] = Array.from({ length: DAILY_BOARD_SIZE }, () =>
    Array(DAILY_BOARD_SIZE).fill('')
  )
  const path = generateAdjacentPath(DAILY_BOARD_SIZE, word.length, rng)
  word.split('').forEach((letter, i) => {
    board[path[i][0]][path[i][1]] = letter
  })
  const dist = LETTER_DISTRIBUTIONS[language] ?? LETTER_DISTRIBUTIONS['es']
  const pool = buildLetterPool(dist)
  for (let r = 0; r < DAILY_BOARD_SIZE; r++) {
    for (let c = 0; c < DAILY_BOARD_SIZE; c++) {
      if (!board[r][c]) board[r][c] = pool[Math.floor(rng() * pool.length)]
    }
  }
  return board
}

export function evaluateAttempt(attempt: string, target: string): LetterResult[] {
  const result: LetterResult[] = Array(WORD_LENGTH).fill('absent')
  const targetArr = target.split('')
  const used = Array(WORD_LENGTH).fill(false)
  attempt.split('').forEach((l, i) => {
    if (l === targetArr[i]) { result[i] = 'correct'; used[i] = true }
  })
  attempt.split('').forEach((l, i) => {
    if (result[i] === 'correct') return
    const j = targetArr.findIndex((t, idx) => t === l && !used[idx])
    if (j !== -1) { result[i] = 'present'; used[j] = true }
  })
  return result
}

export function getChallengeNumber(date = new Date()): number {
  const start = new Date(2026, 0, 1)
  return Math.max(1, Math.floor((date.getTime() - start.getTime()) / 86400000) + 1)
}

export function loadDailyWordleState(): DailyWordleState | null {
  try {
    const raw = localStorage.getItem(DAILY_KEY)
    return raw ? (JSON.parse(raw) as DailyWordleState) : null
  } catch { return null }
}

export function saveDailyWordleState(state: DailyWordleState): void {
  localStorage.setItem(DAILY_KEY, JSON.stringify(state))
}
