import { useState, useEffect } from 'react'
import { motion, AnimatePresence } from 'framer-motion'
import { Clock, Infinity as InfinityIcon, Search, ChevronRight } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { Board } from '../components/game/Board'
import { WordList } from '../components/game/WordList'
import { Timer } from '../components/game/Timer'
import { ScoreDisplay } from '../components/game/ScoreDisplay'
import { useGame } from '../hooks/useGame'
import { useDictionary } from '../hooks/useDictionary'
import { useAuthStore } from '../stores/authStore'
import { LANGUAGE_FLAGS, LANGUAGE_NAMES } from '../utils/constants'
import type { Language, BoardSize, GameMode } from '../types/game'

const modes = [
  { id: 'classic', label: 'Clásico', desc: 'Con límite de tiempo', Icon: Clock, color: 'brand-cyan' },
  { id: 'infinite', label: 'Infinito', desc: 'Sin límite de tiempo', Icon: InfinityIcon, color: 'green-400' },
  { id: 'explorer', label: 'Explorador', desc: 'Encuentra todas las palabras', Icon: Search, color: 'brand-amber' },
] as const

const languages: Language[] = ['es', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT']
const boardSizes: BoardSize[] = [4, 5, 6]

export default function Solo() {
  const { player } = useAuthStore()
  const lang: Language = (player?.language as Language) || 'es'
  const [selectedMode, setSelectedMode] = useState<GameMode>('classic')
  const [selectedLang, setSelectedLang] = useState<Language>(lang)
  const [selectedSize, setSelectedSize] = useState<BoardSize>(4)
  const [countdown, setCountdown] = useState<number | null>(null)
  const game = useGame(selectedLang)
  const { isLoading: dictLoading } = useDictionary(selectedLang)

  const handleStart = () => {
    if (dictLoading) return
    setCountdown(3)
  }

  useEffect(() => {
    if (countdown === null) return
    if (countdown === 0) {
      setCountdown(null)
      game.startGame(selectedMode, selectedSize, selectedLang)
      return
    }
    const t = setTimeout(() => setCountdown(c => (c ?? 0) - 1), 1000)
    return () => clearTimeout(t)
  }, [countdown])

  const handleTileSelect = (row: number, col: number) => {
    if (game.status !== 'playing') return
    game.selectTile(row, col)
  }

  const handleSubmit = () => {
    if (!game.hasDictionary) return
    game.submitWord()
  }

  // Finished state
  if (game.status === 'finished') {
    return (
      <div className="max-w-2xl mx-auto px-4 py-12 flex flex-col items-center gap-6 text-center">
        <h1 className="font-display text-4xl font-bold text-brand-cyan">¡Tiempo!</h1>
        <p className="text-brand-muted">Has encontrado {game.foundWords.length} palabras</p>
        <div className="text-6xl font-display font-bold text-brand-text">{game.score} <span className="text-brand-muted text-2xl">pts</span></div>
        <WordList words={game.foundWords} totalScore={game.score} />
        <div className="flex gap-3 mt-4">
          <Button onClick={() => game.resetGame()}>Volver al menú</Button>
          <Button variant="secondary" onClick={() => { game.resetGame(); setTimeout(() => handleStart(), 100) }}>Jugar de nuevo</Button>
        </div>
      </div>
    )
  }

  // Playing state
  if (game.status === 'playing' || countdown !== null) {
    return (
      <div className="max-w-6xl mx-auto px-4 py-6">
        <AnimatePresence>
          {countdown !== null && (
            <motion.div
              initial={{ opacity: 0, scale: 2 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0 }}
              className="fixed inset-0 z-50 flex items-center justify-center bg-black/80"
            >
              <span className="font-display text-9xl font-bold text-brand-cyan">{countdown || '¡Ya!'}</span>
            </motion.div>
          )}
        </AnimatePresence>

        <div className="flex flex-col lg:flex-row gap-6 items-start">
          {/* Board */}
          <div className="flex-1 flex flex-col items-center gap-4">
            <Timer timeRemaining={game.timeRemaining} totalTime={game.totalTime} infinite={selectedMode === 'infinite'} />
            <Board
              board={game.board}
              boardSize={game.boardSize}
              currentPath={game.currentPath}
              foundWordPaths={game.foundWords.map(fw => fw.path)}
              onSelectTile={handleTileSelect}
            />
            <div className="flex items-center gap-2 w-full max-w-md">
              <div className="flex-1 bg-brand-surface border border-white/10 rounded-xl px-4 py-2 font-display text-2xl tracking-widest text-brand-cyan min-h-[48px] text-center">
                {game.currentWord || <span className="text-brand-muted text-base">Selecciona letras...</span>}
              </div>
              <Button onClick={handleSubmit} disabled={game.currentWord.length < 3}>
                <ChevronRight className="w-5 h-5" />
              </Button>
            </div>
          </div>

          {/* Sidebar */}
          <div className="w-full lg:w-72 flex flex-col gap-4">
            <ScoreDisplay score={game.score} wordsFound={game.foundWords.length} />
            <WordList words={game.foundWords} totalScore={game.score} />
            <Button variant="danger" size="sm" onClick={() => game.endGame()}>Terminar</Button>
          </div>
        </div>
      </div>
    )
  }

  // Setup state
  return (
    <div className="max-w-2xl mx-auto px-4 py-8 flex flex-col gap-6">
      <h1 className="font-display text-3xl font-bold text-brand-text text-center">Modo Individual</h1>

      {/* Mode selection */}
      <div>
        <p className="text-brand-muted text-sm mb-3">Modo de juego</p>
        <div className="grid grid-cols-3 gap-3">
          {modes.map(({ id, label, desc, Icon }) => (
            <button
              key={id}
              onClick={() => setSelectedMode(id as GameMode)}
              className={`flex flex-col items-center gap-2 p-4 rounded-2xl border-2 transition-all ${selectedMode === id ? 'border-brand-cyan bg-brand-cyan/10' : 'border-white/10 bg-brand-card hover:border-white/20'}`}
            >
              <Icon className={`w-6 h-6 ${selectedMode === id ? 'text-brand-cyan' : 'text-brand-muted'}`} />
              <span className={`font-bold text-sm ${selectedMode === id ? 'text-brand-cyan' : 'text-brand-text'}`}>{label}</span>
              <span className="text-brand-muted text-xs text-center leading-tight">{desc}</span>
            </button>
          ))}
        </div>
      </div>

      {/* Language selection */}
      <div>
        <p className="text-brand-muted text-sm mb-3">Idioma</p>
        <div className="flex flex-wrap gap-2">
          {languages.map(l => (
            <button
              key={l}
              onClick={() => setSelectedLang(l)}
              className={`flex items-center gap-1.5 px-3 py-2 rounded-xl border text-sm font-semibold transition-all ${selectedLang === l ? 'border-brand-cyan bg-brand-cyan/10 text-brand-cyan' : 'border-white/10 bg-brand-card text-brand-muted hover:border-white/20'}`}
            >
              <span>{LANGUAGE_FLAGS[l]}</span>
              <span className="hidden sm:inline">{LANGUAGE_NAMES[l]}</span>
            </button>
          ))}
        </div>
      </div>

      {/* Board size */}
      <div>
        <p className="text-brand-muted text-sm mb-3">Tamaño del tablero</p>
        <div className="flex gap-3">
          {boardSizes.map(s => (
            <button
              key={s}
              onClick={() => setSelectedSize(s)}
              className={`flex-1 py-3 rounded-xl border-2 font-bold text-lg transition-all ${selectedSize === s ? 'border-brand-cyan bg-brand-cyan/10 text-brand-cyan' : 'border-white/10 bg-brand-card text-brand-muted hover:border-white/20'}`}
            >
              {s}×{s}
            </button>
          ))}
        </div>
      </div>

      <Button size="lg" onClick={handleStart} loading={dictLoading} className="w-full mt-2">
        {dictLoading ? 'Cargando diccionario...' : '¡Jugar!'}
      </Button>
    </div>
  )
}
