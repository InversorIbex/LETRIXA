import { create } from 'zustand'
import type { GameState, GameMode, BoardSize, Language, FoundWord } from '../types/game'
import { generateBoard } from '../utils/boardGenerator'
import { GAME_TIMES, getWordPoints } from '../utils/constants'

interface GameActions {
  startGame: (mode: GameMode, boardSize: BoardSize, language: Language) => void
  selectTile: (row: number, col: number) => void
  submitWord: (dictionary: Set<string>) => 'valid' | 'duplicate' | 'invalid' | 'short'
  clearPath: () => void
  tick: () => void
  endGame: () => void
  resetGame: () => void
}

const initialState: GameState = {
  mode: 'classic',
  status: 'idle',
  board: [],
  boardSize: 4,
  language: 'es',
  timeRemaining: 60,
  totalTime: 60,
  foundWords: [],
  currentPath: [],
  currentWord: '',
  score: 0,
  isValidating: false,
  isInvalidFlash: false,
}

export const useGameStore = create<GameState & GameActions>((set, get) => ({
  ...initialState,

  startGame: (mode, boardSize, language) => {
    const board = generateBoard(boardSize, language)
    const totalTime = GAME_TIMES[boardSize]
    set({
      mode,
      status: 'playing',
      board,
      boardSize,
      language,
      timeRemaining: totalTime,
      totalTime,
      foundWords: [],
      currentPath: [],
      currentWord: '',
      score: 0,
      isValidating: false,
      isInvalidFlash: false,
    })
  },

  selectTile: (row, col) => {
    const { currentPath, board } = get()

    // Check adjacency to last tile
    if (currentPath.length > 0) {
      const [lr, lc] = currentPath[currentPath.length - 1]
      if (Math.abs(lr - row) > 1 || Math.abs(lc - col) > 1) return
    }

    // Don't add if already in path (non-last tiles are ignored by the hook)
    if (currentPath.some(([r, c]) => r === row && c === col)) return

    const newPath: [number, number][] = [...currentPath, [row, col]]
    const newWord = newPath.map(([r, c]) => board[r][c]).join('')
    set({ currentPath: newPath, currentWord: newWord })
  },

  submitWord: (dictionary) => {
    const { currentWord, currentPath, foundWords } = get()
    const word = currentWord.toUpperCase()

    if (word.length < 3) {
      set({ currentPath: [], currentWord: '', isInvalidFlash: false })
      return 'short'
    }

    if (foundWords.some(fw => fw.word === word)) {
      set({ isInvalidFlash: true })
      return 'duplicate'
    }

    if (!dictionary.has(word)) {
      set({ isInvalidFlash: true })
      return 'invalid'
    }

    const points = getWordPoints(word.length)
    const newWord: FoundWord = {
      word,
      points,
      timestamp: Date.now(),
      path: [...currentPath],
    }

    set((state) => ({
      foundWords: [...state.foundWords, newWord],
      score: state.score + points,
      currentPath: [],
      currentWord: '',
      isInvalidFlash: false,
    }))
    return 'valid'
  },

  clearPath: () => set({ currentPath: [], currentWord: '', isInvalidFlash: false }),

  tick: () => {
    const { timeRemaining, mode } = get()
    if (mode === 'infinite') return
    if (timeRemaining <= 0) {
      set({ status: 'finished' })
      return
    }
    set({ timeRemaining: timeRemaining - 1 })
  },

  endGame: () => set({ status: 'finished' }),

  resetGame: () => set({ ...initialState }),
}))
