import { useState, useEffect } from 'react'
import type { Language } from '../types/game'
import { loadDictionary } from '../services/wordService'

export function useDictionary(language: Language) {
  const [dictionary, setDictionary] = useState<Set<string> | null>(null)
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    let cancelled = false
    setIsLoading(true)
    setError(null)
    loadDictionary(language)
      .then(dict => {
        if (!cancelled) {
          setDictionary(dict)
          setIsLoading(false)
        }
      })
      .catch(err => {
        if (!cancelled) {
          setError(err.message)
          setIsLoading(false)
        }
      })
    return () => { cancelled = true }
  }, [language])

  return { dictionary, isLoading, error }
}
