import { useEffect, useRef, useCallback } from 'react'
import { useGameStore } from '../stores/gameStore'
import { useDictionary } from './useDictionary'
import type { GameMode, BoardSize, Language } from '../types/game'

export function useGame(language: Language) {
  const store = useGameStore()
  const { dictionary } = useDictionary(language)
  const timerRef = useRef<ReturnType<typeof setInterval> | null>(null)

  useEffect(() => {
    if (store.status === 'playing' && store.mode !== 'infinite') {
      timerRef.current = setInterval(() => store.tick(), 1000)
    } else {
      if (timerRef.current) clearInterval(timerRef.current)
    }
    return () => {
      if (timerRef.current) clearInterval(timerRef.current)
    }
  }, [store.status, store.mode])

  const startGame = useCallback((mode: GameMode, boardSize: BoardSize, lang: Language) => {
    store.startGame(mode, boardSize, lang)
  }, [])

  const submitWord = useCallback(() => {
    if (!dictionary) return 'invalid' as const
    return store.submitWord(dictionary)
  }, [dictionary, store])

  return {
    ...store,
    startGame,
    submitWord,
    hasDictionary: !!dictionary,
  }
}
