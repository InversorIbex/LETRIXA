export type Language = 'es' | 'en_US' | 'en_GB' | 'fr' | 'de' | 'pt_BR' | 'pt_PT'
export type GameMode = 'classic' | 'infinite' | 'explorer' | 'daily' | 'multiplayer'
export type BoardSize = 4 | 5 | 6
export type TileState = 'normal' | 'selected' | 'path' | 'found' | 'invalid'
export type GameStatus = 'idle' | 'countdown' | 'playing' | 'finished' | 'results'

export interface Tile {
  letter: string
  row: number
  col: number
  state: TileState
}

export interface FoundWord {
  word: string
  points: number
  timestamp: number
  path: [number, number][]
}

export interface GameState {
  mode: GameMode
  status: GameStatus
  board: string[][]
  boardSize: BoardSize
  language: Language
  timeRemaining: number
  totalTime: number
  foundWords: FoundWord[]
  currentPath: [number, number][]
  currentWord: string
  score: number
  isValidating: boolean
  isInvalidFlash: boolean
}

export interface GameRoom {
  id?: string
  code: string
  hostId: string
  boardSize: BoardSize
  language: Language
  status: 'waiting' | 'playing' | 'finished'
  createdAt?: string
  board?: string[][]
}

export interface RoomPlayer {
  playerId: string
  playerName: string
  playerAvatar: string
  isHost: boolean
  score: number
  wordsFound: string[]
  joinedAt: string
}

export interface GameResult {
  playerId: string
  playerName: string
  playerAvatar: string
  points: number
  wordsFound: number
  longestWord: string
  position: number
}
