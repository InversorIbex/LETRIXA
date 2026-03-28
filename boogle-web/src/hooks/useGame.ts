import { useEffect, useRef, useCallback } from 'react'
import { useGameStore } from '../stores/gameStore'
import { useDictionary } from './useDictionary'
import { soundService } from '../services/soundService'
import type { GameMode, BoardSize, Language } from '../types/game'

export function useGame(language: Language) {
  const store = useGameStore()
  const { dictionary } = useDictionary(language)
  const timerRef = useRef<ReturnType<typeof setInterval> | null>(null)
  const warningPlayedRef = useRef(false)

  // Timer
  useEffect(() => {
    if (store.status === 'playing' && store.mode !== 'infinite') {
      warningPlayedRef.current = false
      timerRef.current = setInterval(() => {
        store.tick()
        const { timeRemaining } = useGameStore.getState()
        if (timeRemaining === 10 && !warningPlayedRef.current) {
          soundService.playTimeWarning()
          warningPlayedRef.current = true
        }
      }, 1000)
    } else {
      if (timerRef.current) clearInterval(timerRef.current)
    }
    return () => {
      if (timerRef.current) clearInterval(timerRef.current)
    }
  }, [store.status, store.mode])

  // Game end sound
  useEffect(() => {
    if (store.status === 'finished') {
      soundService.playGameEnd()
    }
  }, [store.status])

  const startGame = useCallback((mode: GameMode, boardSize: BoardSize, lang: Language) => {
    store.startGame(mode, boardSize, lang)
  }, [])

  const doSubmit = useCallback(() => {
    if (!dictionary) return
    const { currentWord, isInvalidFlash } = useGameStore.getState()
    if (isInvalidFlash) return
    const word = currentWord
    if (word.length < 3) {
      store.clearPath()
      return
    }
    const result = store.submitWord(dictionary)
    if (result === 'valid') {
      soundService.playWordFound(word.length)
    } else if (result === 'invalid' || result === 'duplicate') {
      soundService.playInvalid()
      setTimeout(() => store.clearPath(), 500)
    }
  }, [dictionary, store])

  const selectTile = useCallback((row: number, col: number) => {
    const { status, isInvalidFlash, currentPath } = useGameStore.getState()
    if (status !== 'playing') return
    if (isInvalidFlash) return

    // Click on the last tile in path → submit
    if (currentPath.length > 0) {
      const [lr, lc] = currentPath[currentPath.length - 1]
      if (lr === row && lc === col) {
        doSubmit()
        return
      }
      // Click on a non-last tile already in path → ignore
      if (currentPath.some(([r, c]) => r === row && c === col)) return
    }

    store.selectTile(row, col)
    soundService.playTileSelect()
  }, [doSubmit, store])

  const submitWord = useCallback(() => {
    doSubmit()
  }, [doSubmit])

  return {
    ...store,
    selectTile,
    startGame,
    submitWord,
    hasDictionary: !!dictionary,
  }
}
