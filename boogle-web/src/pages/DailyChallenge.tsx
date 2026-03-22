import { useState } from 'react'
import { Trophy, Clock } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { Board } from '../components/game/Board'
import { useAuthStore } from '../stores/authStore'
import { generateDailyBoard } from '../utils/boardGenerator'
import { useDictionary } from '../hooks/useDictionary'
import { validateWord, findWordPath } from '../services/wordService'
import { getWordPoints } from '../utils/constants'
import type { Language, BoardSize } from '../types/game'
import type { FoundWord } from '../types/game'
import toast from 'react-hot-toast'
import { format, addDays, startOfDay } from 'date-fns'

const DAILY_SIZE: BoardSize = 5
const DAILY_TIME = 180

export default function DailyChallenge() {
  const { player } = useAuthStore()
  const lang: Language = (player?.language as Language) || 'es'
  const today = format(new Date(), 'yyyy-MM-dd')
  const board = generateDailyBoard(DAILY_SIZE, lang, today)
  const { dictionary, isLoading } = useDictionary(lang)

  const [started, setStarted] = useState(false)
  const [timeRemaining, setTimeRemaining] = useState(DAILY_TIME)
  const [finished, setFinished] = useState(false)
  const [currentPath, setCurrentPath] = useState<[number, number][]>([])
  const [currentWord, setCurrentWord] = useState('')
  const [foundWords, setFoundWords] = useState<FoundWord[]>([])
  const [score, setScore] = useState(0)

  const msUntilMidnight = startOfDay(addDays(new Date(), 1)).getTime() - Date.now()
  const hours = Math.floor(msUntilMidnight / 3600000)
  const mins = Math.floor((msUntilMidnight % 3600000) / 60000)

  const handleStart = () => {
    setStarted(true)
    const t = setInterval(() => {
      setTimeRemaining(prev => {
        if (prev <= 1) { clearInterval(t); setFinished(true); return 0 }
        return prev - 1
      })
    }, 1000)
  }

  const handleTileSelect = (row: number, col: number) => {
    if (!started || finished) return
    const alreadyIdx = currentPath.findIndex(([r, c]) => r === row && c === col)
    if (alreadyIdx !== -1) {
      const np = currentPath.slice(0, alreadyIdx)
      setCurrentPath(np); setCurrentWord(np.map(([r, c]) => board[r][c]).join(''))
      return
    }
    if (currentPath.length > 0) {
      const [lr, lc] = currentPath[currentPath.length - 1]
      if (Math.abs(lr - row) > 1 || Math.abs(lc - col) > 1) return
    }
    const np: [number, number][] = [...currentPath, [row, col]]
    setCurrentPath(np); setCurrentWord(np.map(([r, c]) => board[r][c]).join(''))
  }

  const handleSubmit = () => {
    if (!dictionary || currentWord.length < 3) return
    const word = currentWord.toUpperCase()
    if (foundWords.some(w => w.word === word)) { toast.error('Ya encontrada'); setCurrentPath([]); setCurrentWord(''); return }
    if (!validateWord(word, board, dictionary)) { toast.error('No válida'); setCurrentPath([]); setCurrentWord(''); return }
    const path = findWordPath(word, board) || currentPath
    const pts = getWordPoints(word.length)
    setFoundWords(prev => [...prev, { word, points: pts, timestamp: Date.now(), path }])
    setScore(prev => prev + pts)
    setCurrentPath([]); setCurrentWord('')
    toast.success(`${word} +${pts}`)
  }

  if (!started && !finished) {
    return (
      <div className="max-w-md mx-auto px-4 py-12 flex flex-col items-center gap-6 text-center">
        <Trophy className="w-16 h-16 text-brand-amber" />
        <h1 className="font-display text-3xl font-bold text-brand-text">Reto Diario</h1>
        <p className="text-brand-muted">Tablero {DAILY_SIZE}×{DAILY_SIZE} · {Math.floor(DAILY_TIME/60)} min · {today}</p>
        <div className="flex items-center gap-2 text-brand-muted text-sm">
          <Clock className="w-4 h-4" />
          <span>Nuevo reto en {hours}h {mins}m</span>
        </div>
        <Button size="lg" onClick={handleStart} loading={isLoading} className="w-full">
          {isLoading ? 'Cargando...' : '¡Empezar!'}
        </Button>
      </div>
    )
  }

  if (finished) {
    return (
      <div className="max-w-md mx-auto px-4 py-12 flex flex-col items-center gap-6 text-center">
        <Trophy className="w-16 h-16 text-brand-gold" />
        <h1 className="font-display text-3xl font-bold text-brand-cyan">Reto completado</h1>
        <div className="text-6xl font-display font-bold text-brand-text">{score}<span className="text-brand-muted text-2xl"> pts</span></div>
        <p className="text-brand-muted">{foundWords.length} palabras encontradas</p>
        <div className="flex flex-wrap gap-2 justify-center">
          {foundWords.map(w => (
            <span key={w.word} className="bg-brand-surface border border-white/6 rounded-lg px-2 py-1 text-sm font-semibold text-brand-text">
              {w.word} <span className="text-brand-cyan">+{w.points}</span>
            </span>
          ))}
        </div>
        <p className="text-brand-muted text-sm">Vuelve mañana para un nuevo reto</p>
      </div>
    )
  }

  return (
    <div className="max-w-6xl mx-auto px-4 py-6 flex flex-col lg:flex-row gap-6 items-start">
      <div className="flex-1 flex flex-col items-center gap-4">
        <div className="flex justify-between items-center w-full max-w-md">
          <span className="text-brand-muted text-sm">Reto Diario · {today}</span>
          <span className={`font-display text-xl font-bold ${timeRemaining <= 30 ? 'text-red-400' : 'text-brand-text'}`}>
            {Math.floor(timeRemaining/60)}:{(timeRemaining%60).toString().padStart(2,'0')}
          </span>
        </div>
        <Board board={board} boardSize={DAILY_SIZE} currentPath={currentPath} foundWordPaths={foundWords.map(w => w.path)} onSelectTile={handleTileSelect} />
        <div className="flex items-center gap-2 w-full max-w-md">
          <div className="flex-1 bg-brand-surface border border-white/10 rounded-xl px-4 py-2 font-display text-2xl tracking-widest text-brand-cyan min-h-[48px] text-center">
            {currentWord || <span className="text-brand-muted text-base">Selecciona letras...</span>}
          </div>
          <Button onClick={handleSubmit} disabled={currentWord.length < 3}>OK</Button>
        </div>
      </div>
      <div className="w-full lg:w-72">
        <div className="text-brand-muted text-xs mb-2">{foundWords.length} palabras · {score} pts</div>
        <div className="flex flex-col gap-1 max-h-96 overflow-y-auto">
          {[...foundWords].sort((a, b) => b.points - a.points).map(fw => (
            <div key={fw.word} className="flex justify-between bg-brand-surface rounded-lg px-3 py-1.5">
              <span className="text-sm font-semibold text-brand-text">{fw.word}</span>
              <span className="text-brand-cyan text-xs font-bold">+{fw.points}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}
