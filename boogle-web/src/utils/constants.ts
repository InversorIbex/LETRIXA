import type { Language, BoardSize } from '../types/game'

export const LETTER_DISTRIBUTIONS: Record<Language, Record<string, number>> = {
  es: {
    'A': 12, 'E': 14, 'I': 10, 'O': 9, 'U': 7, 'S': 6, 'N': 5, 'R': 5,
    'L': 4, 'T': 4, 'D': 4, 'C': 4, 'M': 3, 'P': 2, 'B': 2, 'G': 2,
    'F': 2, 'V': 2, 'Y': 1, 'J': 1, 'H': 1, 'Ñ': 1, 'Q': 1, 'X': 1,
    'Z': 1, 'K': 1, 'W': 1,
  },
  en_US: {
    'E': 14, 'T': 11, 'A': 10, 'O': 9, 'I': 9, 'N': 8, 'S': 7, 'H': 7,
    'R': 7, 'D': 5, 'L': 5, 'C': 4, 'U': 4, 'M': 3, 'W': 3, 'F': 3,
    'G': 3, 'Y': 3, 'P': 3, 'B': 2, 'V': 2, 'K': 1, 'J': 1, 'X': 1,
    'Q': 1, 'Z': 1,
  },
  en_GB: {
    'E': 14, 'T': 11, 'A': 10, 'O': 9, 'I': 9, 'N': 8, 'S': 7, 'H': 7,
    'R': 7, 'D': 5, 'L': 5, 'C': 4, 'U': 4, 'M': 3, 'W': 3, 'F': 3,
    'G': 3, 'Y': 3, 'P': 3, 'B': 2, 'V': 2, 'K': 1, 'J': 1, 'X': 1,
    'Q': 1, 'Z': 1,
  },
  fr: {
    'E': 17, 'A': 9, 'S': 8, 'I': 8, 'T': 7, 'N': 7, 'R': 7, 'U': 6,
    'L': 6, 'O': 6, 'D': 4, 'C': 4, 'M': 3, 'P': 3, 'V': 2, 'H': 2,
    'F': 2, 'G': 2, 'B': 1, 'J': 1, 'Q': 1, 'X': 1, 'Z': 1,
  },
  de: {
    'E': 17, 'N': 10, 'S': 8, 'I': 8, 'R': 8, 'A': 7, 'T': 7, 'D': 6,
    'H': 5, 'U': 5, 'L': 5, 'C': 4, 'G': 4, 'M': 4, 'O': 4, 'B': 2,
    'W': 2, 'F': 2, 'K': 2, 'Z': 2, 'V': 1, 'P': 1, 'J': 1, 'Y': 1,
    'Ü': 1, 'Ö': 1, 'Ä': 1,
  },
  pt_BR: {
    'A': 15, 'E': 13, 'O': 11, 'S': 8, 'I': 7, 'R': 7, 'N': 6, 'T': 6,
    'M': 5, 'D': 5, 'U': 5, 'L': 4, 'C': 4, 'P': 3, 'V': 2, 'F': 2,
    'Ã': 2, 'Ç': 1, 'Õ': 1, 'H': 1, 'G': 1, 'B': 1, 'J': 1, 'Z': 1,
    'Q': 1,
  },
  pt_PT: {
    'A': 15, 'E': 13, 'O': 11, 'S': 8, 'I': 7, 'R': 7, 'N': 6, 'T': 6,
    'M': 5, 'D': 5, 'U': 5, 'L': 4, 'C': 4, 'P': 3, 'V': 2, 'F': 2,
    'Ã': 2, 'Ç': 1, 'Õ': 1, 'H': 1, 'G': 1, 'B': 1, 'J': 1, 'Z': 1,
    'Q': 1,
  },
}

export const BOARD_SIZES: BoardSize[] = [4, 5, 6]

export const GAME_TIMES: Record<BoardSize, number> = {
  4: 60,
  5: 90,
  6: 120,
}

export const WORD_POINTS: Record<number, number> = {
  3: 1,
  4: 2,
  5: 3,
  6: 4,
  7: 5,
  8: 6,
}

export function getWordPoints(length: number): number {
  if (length <= 3) return 1
  if (length >= 8) return length - 2
  return WORD_POINTS[length] ?? 1
}

export const MIN_WORD_LENGTH = 3
export const FREE_DAILY_MULTIPLAYER_LIMIT = 10
export const PROMO_CODE = import.meta.env.VITE_TEST_PROMO_CODE || 'LETRIXA-DEV-2024'

export const LANGUAGE_NAMES: Record<Language, string> = {
  es: 'Español',
  en_US: 'English (US)',
  en_GB: 'English (UK)',
  fr: 'Français',
  de: 'Deutsch',
  pt_BR: 'Português (BR)',
  pt_PT: 'Português (PT)',
}

export const LANGUAGE_FLAGS: Record<Language, string> = {
  es: '🇪🇸',
  en_US: '🇺🇸',
  en_GB: '🇬🇧',
  fr: '🇫🇷',
  de: '🇩🇪',
  pt_BR: '🇧🇷',
  pt_PT: '🇵🇹',
}

export const DICTIONARY_FILES: Record<Language, string> = {
  es: '/dictionaries/spanish_words.json',
  en_US: '/dictionaries/english_words.json',
  en_GB: '/dictionaries/english_words.json',
  fr: '/dictionaries/french_words.json',
  de: '/dictionaries/german_words.json',
  pt_BR: '/dictionaries/portuguese_words.json',
  pt_PT: '/dictionaries/portuguese_words.json',
}
