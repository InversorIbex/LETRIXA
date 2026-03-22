import type { BoardSize, Language } from '../types/game'
import { LETTER_DISTRIBUTIONS } from './constants'

function buildWeightedPool(distribution: Record<string, number>): string[] {
  const pool: string[] = []
  for (const [letter, weight] of Object.entries(distribution)) {
    for (let i = 0; i < weight; i++) {
      pool.push(letter)
    }
  }
  return pool
}

function seededRandom(seed: number): () => number {
  let s = seed
  return () => {
    s = (s * 1664525 + 1013904223) & 0xffffffff
    return (s >>> 0) / 0xffffffff
  }
}

export function generateBoard(size: BoardSize, language: Language, seed?: number): string[][] {
  const distribution = LETTER_DISTRIBUTIONS[language]
  const pool = buildWeightedPool(distribution)
  const rng = seed !== undefined ? seededRandom(seed) : Math.random
  const board: string[][] = []
  for (let r = 0; r < size; r++) {
    const row: string[] = []
    for (let c = 0; c < size; c++) {
      const idx = Math.floor((seed !== undefined ? rng() : Math.random()) * pool.length)
      row.push(pool[idx])
    }
    board.push(row)
  }
  return board
}

export function generateDailyBoard(size: BoardSize, language: Language, date: string): string[][] {
  // Create a deterministic seed from date + language
  let seed = 0
  const str = date + language
  for (let i = 0; i < str.length; i++) {
    seed = (seed * 31 + str.charCodeAt(i)) & 0x7fffffff
  }
  return generateBoard(size, language, seed)
}
