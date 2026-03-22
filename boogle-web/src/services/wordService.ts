import type { Language } from '../types/game'
import { DICTIONARY_FILES, MIN_WORD_LENGTH } from '../utils/constants'

const dictionaryCache: Map<Language, Set<string>> = new Map()
const loadingPromises: Map<Language, Promise<Set<string>>> = new Map()

export async function loadDictionary(language: Language): Promise<Set<string>> {
  if (dictionaryCache.has(language)) {
    return dictionaryCache.get(language)!
  }
  if (loadingPromises.has(language)) {
    return loadingPromises.get(language)!
  }

  const promise = (async () => {
    const url = DICTIONARY_FILES[language]
    const res = await fetch(url)
    const data = await res.json()
    const wordSet = new Set<string>()
    if (Array.isArray(data)) {
      for (const w of data) {
        if (typeof w === 'string' && w.length >= MIN_WORD_LENGTH) {
          wordSet.add(w.toUpperCase())
        }
      }
    } else if (data.words && Array.isArray(data.words)) {
      for (const w of data.words) {
        if (typeof w === 'string' && w.length >= MIN_WORD_LENGTH) {
          wordSet.add(w.toUpperCase())
        }
      }
    }
    dictionaryCache.set(language, wordSet)
    loadingPromises.delete(language)
    return wordSet
  })()

  loadingPromises.set(language, promise)
  return promise
}

export function isAdjacentCell(
  r1: number, c1: number,
  r2: number, c2: number
): boolean {
  return Math.abs(r1 - r2) <= 1 && Math.abs(c1 - c2) <= 1 && !(r1 === r2 && c1 === c2)
}

export function isValidPath(board: string[][], path: [number, number][]): boolean {
  if (path.length < MIN_WORD_LENGTH) return false
  const visited = new Set<string>()
  for (let i = 0; i < path.length; i++) {
    const [r, c] = path[i]
    const key = `${r},${c}`
    if (visited.has(key)) return false
    visited.add(key)
    if (r < 0 || r >= board.length || c < 0 || c >= board[0].length) return false
    if (i > 0) {
      const [pr, pc] = path[i - 1]
      if (!isAdjacentCell(pr, pc, r, c)) return false
    }
  }
  return true
}

export function pathToWord(board: string[][], path: [number, number][]): string {
  return path.map(([r, c]) => board[r][c]).join('')
}

export function findWordPath(word: string, board: string[][]): [number, number][] | null {
  const size = board.length
  const upper = word.toUpperCase()

  function dfs(
    idx: number,
    path: [number, number][],
    visited: Set<string>
  ): [number, number][] | null {
    if (idx === upper.length) return path
    const [pr, pc] = path[path.length - 1]
    for (let dr = -1; dr <= 1; dr++) {
      for (let dc = -1; dc <= 1; dc++) {
        if (dr === 0 && dc === 0) continue
        const nr = pr + dr
        const nc = pc + dc
        const key = `${nr},${nc}`
        if (nr < 0 || nr >= size || nc < 0 || nc >= size) continue
        if (visited.has(key)) continue
        if (board[nr][nc] !== upper[idx]) continue
        visited.add(key)
        const result = dfs(idx + 1, [...path, [nr, nc]], visited)
        if (result) return result
        visited.delete(key)
      }
    }
    return null
  }

  for (let r = 0; r < size; r++) {
    for (let c = 0; c < size; c++) {
      if (board[r][c] === upper[0]) {
        const visited = new Set<string>([`${r},${c}`])
        const result = dfs(1, [[r, c]], visited)
        if (result) return result
      }
    }
  }
  return null
}

export function validateWord(
  word: string,
  board: string[][],
  dictionary: Set<string>
): boolean {
  const upper = word.toUpperCase()
  if (upper.length < MIN_WORD_LENGTH) return false
  if (!dictionary.has(upper)) return false
  return findWordPath(upper, board) !== null
}

export async function findAllWords(
  board: string[][],
  language: Language,
  maxWords = 500
): Promise<string[]> {
  const dictionary = await loadDictionary(language)
  const size = board.length
  const found = new Set<string>()

  function dfs(
    path: [number, number][],
    visited: Set<string>,
    word: string
  ) {
    if (word.length >= MIN_WORD_LENGTH && dictionary.has(word)) {
      found.add(word)
      if (found.size >= maxWords) return
    }
    if (word.length >= 8) return
    if (found.size >= maxWords) return
    const [r, c] = path[path.length - 1]
    for (let dr = -1; dr <= 1; dr++) {
      for (let dc = -1; dc <= 1; dc++) {
        if (dr === 0 && dc === 0) continue
        const nr = r + dr
        const nc = c + dc
        if (nr < 0 || nr >= size || nc < 0 || nc >= size) continue
        const key = `${nr},${nc}`
        if (visited.has(key)) continue
        visited.add(key)
        dfs([...path, [nr, nc]], visited, word + board[nr][nc])
        visited.delete(key)
      }
    }
  }

  for (let r = 0; r < size && found.size < maxWords; r++) {
    for (let c = 0; c < size && found.size < maxWords; c++) {
      const visited = new Set<string>([`${r},${c}`])
      dfs([[r, c]], visited, board[r][c])
    }
  }

  return Array.from(found).sort((a, b) => b.length - a.length || a.localeCompare(b))
}
