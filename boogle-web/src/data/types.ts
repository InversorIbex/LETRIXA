export interface DailyBoard {
  board: string[][]
  hidden: string
  path: [number, number][]
  solutions: string[]
  maxScore: number
}

export type BoardLang = 'es' | 'en' | 'fr' | 'de' | 'it' | 'pt' | 'nl' | 'id' | 'tr' | 'pl'
