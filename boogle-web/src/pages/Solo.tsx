import { useState, useEffect, useRef } from 'react'
import { useNavigate } from 'react-router-dom'
import { Clock, Infinity as InfinityIcon, Search, ChevronRight } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { Board } from '../components/game/Board'
import { WordList } from '../components/game/WordList'
import { Timer } from '../components/game/Timer'
import { ScoreDisplay } from '../components/game/ScoreDisplay'
import { GameResult, type AchievementUnlock } from '../components/game/GameResult'
import { useGame } from '../hooks/useGame'
import { useDictionary } from '../hooks/useDictionary'
import { useAuthStore } from '../stores/authStore'
import { soundService } from '../services/soundService'
import { checkAndUpdateAll, ACH_LABELS } from '../services/achievementService'
import { LANGUAGE_FLAGS, LANGUAGE_NAMES } from '../utils/constants'
import type { Language, BoardSize, GameMode } from '../types/game'

const modes = [
  { id: 'classic',  label: 'Clásico',    desc: 'Con límite de tiempo',        Icon: Clock,          color: '#2ec4b6' },
  { id: 'infinite', label: 'Infinito',   desc: 'Sin límite de tiempo',        Icon: InfinityIcon,   color: '#06d6a0' },
  { id: 'explorer', label: 'Explorador', desc: 'Encuentra todas las palabras', Icon: Search,         color: '#ff9f1c' },
] as const

const languages: Language[] = ['es', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT']
const boardSizes: BoardSize[] = [4, 5, 6]

// ── FloatingScore — +X flotando hacia arriba ──────────────────────────────────
function FloatingScore({ points }: { points: number }) {
  return (
    <div style={{
      position: 'absolute',
      top: '50%', left: '50%',
      pointerEvents: 'none', zIndex: 30,
      fontFamily: 'Righteous, cursive', fontSize: 32,
      color: 'var(--c-cyan)',
      textShadow: '0 0 20px rgba(46,196,182,0.6)',
      animation: 'float-up 0.9s ease-out both',
      whiteSpace: 'nowrap',
    }}>
      +{points}
    </div>
  )
}

// Mini preview grid (decorative, non-interactive)
function BoardPreview({ size }: { size: BoardSize }) {
  const cells = Array.from({ length: size * size })
  const cellSize = size === 4 ? 52 : size === 5 ? 42 : 34
  return (
    <div style={{
      display: 'grid', gridTemplateColumns: `repeat(${size}, 1fr)`,
      gap: 5, padding: 16,
      background: 'rgba(18,18,40,0.7)', border: '1px solid rgba(255,255,255,0.07)',
      borderRadius: 16, backdropFilter: 'blur(12px)',
    }}>
      {cells.map((_, i) => (
        <div key={i} style={{
          width: cellSize, height: cellSize, borderRadius: 10,
          background: 'linear-gradient(145deg, rgba(30,30,65,0.9), rgba(18,18,45,0.95))',
          border: '1.5px solid rgba(255,255,255,0.08)',
          boxShadow: 'inset 0 1px 0 rgba(255,255,255,0.06)',
        }} />
      ))}
    </div>
  )
}

export default function Solo() {
  const navigate = useNavigate()
  const { player } = useAuthStore()
  const lang: Language = (player?.language as Language) || 'es'
  const [selectedMode, setSelectedMode] = useState<GameMode>('classic')
  const [selectedLang, setSelectedLang] = useState<Language>(lang)
  const [selectedSize, setSelectedSize] = useState<BoardSize>(4)
  const [countdown, setCountdown] = useState<number | null>(null)
  const game = useGame(selectedLang)
  const { isLoading: dictLoading } = useDictionary(selectedLang)

  // Floating score tracking
  const [floatingScores, setFloatingScores] = useState<{ id: number; points: number }[]>([])
  const prevWordsLengthRef = useRef(0)

  // Achievements unlocked this game
  const [newAchievements, setNewAchievements] = useState<AchievementUnlock[]>([])

  const handleStart = () => {
    if (dictLoading) return
    setNewAchievements([])
    setCountdown(3)
  }

  // Countdown sequence
  useEffect(() => {
    if (countdown === null) return
    if (countdown > 0) {
      soundService.playCountdown()
      const t = setTimeout(() => setCountdown(c => (c ?? 1) - 1), 900)
      return () => clearTimeout(t)
    }
    // countdown === 0: show "¡YA!" briefly then start
    soundService.playWordFound(4)
    const t = setTimeout(() => {
      setCountdown(null)
      game.startGame(selectedMode, selectedSize, selectedLang)
    }, 500)
    return () => clearTimeout(t)
  }, [countdown])

  // Floating +X when word found
  useEffect(() => {
    if (game.foundWords.length > prevWordsLengthRef.current) {
      const last = game.foundWords[game.foundWords.length - 1]
      const id = Date.now()
      setFloatingScores(prev => [...prev, { id, points: last.points }])
      setTimeout(() => setFloatingScores(prev => prev.filter(s => s.id !== id)), 1000)
    }
    prevWordsLengthRef.current = game.foundWords.length
  }, [game.foundWords.length])

  // Check achievements when game finishes
  useEffect(() => {
    if (game.status !== 'finished') return
    const words = game.foundWords
    const achieved = checkAndUpdateAll({
      totalWords: words.length,
      longWords6: words.filter(w => w.word.length >= 6).length,
      longWords7: words.filter(w => w.word.length >= 7).length,
      longWords8: words.filter(w => w.word.length >= 8).length,
      multiplayerWins: 0,
      dailyTotal: 0,
      dailyStreak: 0,
    })
    if (achieved.length > 0) {
      setNewAchievements(achieved.map(a => ({
        id: a.id,
        name: ACH_LABELS[a.id]?.title ?? a.id,
        icon: a.icon,
        points: a.points,
      })))
    }
  }, [game.status])

  const handleTileSelect = (row: number, col: number) => {
    game.selectTile(row, col)
  }

  const handleSubmit = () => {
    if (!game.hasDictionary) return
    game.submitWord()
  }

  const handlePlayAgain = () => {
    game.resetGame()
    setTimeout(() => handleStart(), 50)
  }

  const handleGoHome = () => {
    game.resetGame()
    navigate('/')
  }

  // ── Playing / Finished ────────────────────────────────────────────────────────
  if (game.status === 'playing' || game.status === 'finished' || countdown !== null) {
    return (
      <div style={{ height: 'calc(100dvh - 64px)', display: 'grid', gridTemplateColumns: '1fr 340px', overflow: 'hidden' }}>

        {/* Countdown overlay */}
        {countdown !== null && (
          <div style={{
            position: 'fixed', inset: 0, zIndex: 40,
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            background: 'rgba(7,7,20,0.8)', backdropFilter: 'blur(8px)',
            pointerEvents: 'none',
          }}>
            <div
              key={countdown}
              style={{
                fontFamily: 'Righteous, cursive',
                fontSize: 'clamp(80px, 15vw, 160px)',
                background: 'linear-gradient(135deg, #fff, var(--c-cyan))',
                WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent',
                backgroundClip: 'text',
                animation: 'scale-in 0.15s ease-out, fade-out 0.7s ease-in 0.25s both',
              }}
            >
              {countdown === 0 ? '¡YA!' : countdown}
            </div>
          </div>
        )}

        {/* GameResult overlay */}
        {game.status === 'finished' && (
          <GameResult
            score={game.score}
            foundWords={game.foundWords}
            mode={selectedMode}
            boardSize={game.boardSize}
            language={selectedLang}
            totalTime={game.totalTime}
            timeRemaining={game.timeRemaining}
            newAchievements={newAchievements}
            onPlayAgain={handlePlayAgain}
            onGoHome={handleGoHome}
          />
        )}

        {/* Board column */}
        <div style={{
          display: 'flex', flexDirection: 'column',
          alignItems: 'center', justifyContent: 'center',
          gap: 16, padding: '24px 32px',
          position: 'relative',
        }}>
          <div style={{ width: '100%', maxWidth: 420 }}>
            <Timer timeRemaining={game.timeRemaining} totalTime={game.totalTime} infinite={selectedMode === 'infinite'} />
          </div>
          <Board
            board={game.board}
            boardSize={game.boardSize}
            currentPath={game.currentPath}
            foundWordPaths={game.foundWords.map(fw => fw.path)}
            isInvalidFlash={game.isInvalidFlash}
            showFoundHighlight={selectedMode === 'explorer'}
            onSelectTile={handleTileSelect}
          />
          {/* Floating score indicators */}
          {floatingScores.map(fs => (
            <FloatingScore key={fs.id} points={fs.points} />
          ))}
          {/* Word input bar */}
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, width: '100%', maxWidth: 420 }}>
            <div style={{
              flex: 1,
              background: 'rgba(18,18,40,0.8)',
              border: `1px solid ${game.isInvalidFlash ? 'rgba(230,57,70,0.4)' : 'rgba(255,255,255,0.08)'}`,
              borderRadius: 14,
              padding: '10px 16px',
              fontFamily: 'Righteous, cursive',
              fontSize: 22,
              letterSpacing: '3px',
              color: game.isInvalidFlash ? 'var(--c-pink)' : 'var(--c-cyan)',
              minHeight: 52,
              textAlign: 'center',
              transition: 'color 0.2s, border-color 0.2s',
            }}>
              {game.currentWord || (
                <span style={{ fontSize: 14, color: 'var(--c-muted-2, rgba(238,240,248,0.25))', fontFamily: 'Nunito, sans-serif', letterSpacing: 0 }}>
                  Selecciona letras…
                </span>
              )}
            </div>
            <Button onClick={handleSubmit} disabled={game.currentWord.length < 3} size="sm">
              <ChevronRight size={18} />
            </Button>
          </div>
        </div>

        {/* Sidebar */}
        <div style={{
          borderLeft: '1px solid rgba(255,255,255,0.05)',
          display: 'flex', flexDirection: 'column', gap: 16,
          padding: '24px 20px', overflow: 'hidden',
        }}>
          <div style={{
            background: 'rgba(18,18,40,0.8)', border: '1px solid rgba(255,255,255,0.07)',
            borderRadius: 18, padding: '18px 20px',
            backdropFilter: 'blur(12px)', flexShrink: 0,
          }}>
            <ScoreDisplay score={game.score} wordsFound={game.foundWords.length} />
          </div>
          <div style={{
            background: 'rgba(18,18,40,0.8)', border: '1px solid rgba(255,255,255,0.07)',
            borderRadius: 18, padding: '16px 18px',
            flex: 1, minHeight: 0, overflowY: 'auto',
          }}>
            <WordList words={game.foundWords} totalScore={game.score} />
          </div>
          <Button variant="danger" size="sm" onClick={() => game.endGame()} style={{ flexShrink: 0 }}>
            Terminar partida
          </Button>
        </div>
      </div>
    )
  }

  // ── Setup ──────────────────────────────────────────────────────────────────────
  return (
    <div style={{ maxWidth: 900, margin: '0 auto', padding: '32px 16px', position: 'relative' }}>

      {/* Dictionary loading overlay */}
      {dictLoading && (
        <div style={{
          position: 'fixed', inset: 0, zIndex: 40,
          display: 'flex', flexDirection: 'column',
          alignItems: 'center', justifyContent: 'center',
          background: 'rgba(7,7,20,0.9)', backdropFilter: 'blur(12px)',
          pointerEvents: 'none',
        }}>
          <img src="/letri_happy.webp" className="animate-float"
               style={{ width: 100, marginBottom: 24 }} alt="Letri" />
          <div style={{ fontFamily: 'Righteous, cursive', fontSize: 20, marginBottom: 16, color: 'var(--c-cyan)' }}>
            Preparando diccionario...
          </div>
          <div style={{ width: 200, height: 3, borderRadius: 2, background: 'rgba(255,255,255,0.06)', overflow: 'hidden' }}>
            <div style={{
              height: '100%', borderRadius: 2,
              background: 'linear-gradient(90deg, transparent, var(--c-cyan), transparent)',
              animation: 'shimmer 1.5s ease-in-out infinite',
              backgroundSize: '200% 100%',
            }} />
          </div>
        </div>
      )}

      <h1 style={{
        fontFamily: 'Righteous, cursive', fontSize: 'clamp(24px, 4vw, 36px)',
        textAlign: 'center', marginBottom: 32,
        background: 'linear-gradient(135deg, var(--c-text), var(--c-blue))',
        WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent', backgroundClip: 'text',
      }}>
        Modo Individual
      </h1>

      <div style={{ display: 'flex', gap: 40, alignItems: 'flex-start' }}>
        {/* Options */}
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', gap: 24 }}>

          {/* Mode */}
          <div>
            <p style={{ fontSize: 12, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase', marginBottom: 10 }}>
              Modo de juego
            </p>
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 10 }}>
              {modes.map(({ id, label, desc, Icon, color }) => (
                <button
                  key={id}
                  onClick={() => setSelectedMode(id as GameMode)}
                  style={{
                    display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8,
                    padding: '14px 8px', borderRadius: 16,
                    border: `2px solid ${selectedMode === id ? color + '80' : 'rgba(255,255,255,0.08)'}`,
                    background: selectedMode === id ? `${color}12` : 'rgba(18,18,40,0.7)',
                    cursor: 'pointer', transition: 'all 0.2s',
                  }}
                >
                  <Icon size={22} color={selectedMode === id ? color : 'rgba(238,240,248,0.35)'} />
                  <span style={{ fontWeight: 700, fontSize: 13, color: selectedMode === id ? color : 'var(--c-text)' }}>{label}</span>
                  <span style={{ fontSize: 11, color: 'var(--c-muted)', textAlign: 'center', lineHeight: 1.3 }}>{desc}</span>
                </button>
              ))}
            </div>
          </div>

          {/* Language */}
          <div>
            <p style={{ fontSize: 12, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase', marginBottom: 10 }}>
              Idioma
            </p>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
              {languages.map(l => (
                <button
                  key={l}
                  onClick={() => setSelectedLang(l)}
                  style={{
                    display: 'flex', alignItems: 'center', gap: 6,
                    padding: '7px 14px', borderRadius: 12,
                    border: `1px solid ${selectedLang === l ? 'rgba(46,196,182,0.5)' : 'rgba(255,255,255,0.08)'}`,
                    background: selectedLang === l ? 'rgba(46,196,182,0.1)' : 'rgba(18,18,40,0.7)',
                    cursor: 'pointer', fontSize: 13, fontWeight: 600,
                    color: selectedLang === l ? 'var(--c-cyan)' : 'var(--c-muted)',
                    transition: 'all 0.2s',
                  }}
                >
                  <span>{LANGUAGE_FLAGS[l]}</span>
                  <span>{LANGUAGE_NAMES[l]}</span>
                </button>
              ))}
            </div>
          </div>

          {/* Board size */}
          <div>
            <p style={{ fontSize: 12, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase', marginBottom: 10 }}>
              Tamaño del tablero
            </p>
            <div style={{ display: 'flex', gap: 10 }}>
              {boardSizes.map(s => (
                <button
                  key={s}
                  onClick={() => setSelectedSize(s)}
                  style={{
                    flex: 1, padding: '12px 0', borderRadius: 14,
                    border: `2px solid ${selectedSize === s ? 'rgba(46,196,182,0.6)' : 'rgba(255,255,255,0.08)'}`,
                    background: selectedSize === s ? 'rgba(46,196,182,0.1)' : 'rgba(18,18,40,0.7)',
                    cursor: 'pointer', fontFamily: 'Righteous, cursive', fontSize: 18, fontWeight: 700,
                    color: selectedSize === s ? 'var(--c-cyan)' : 'var(--c-muted)',
                    transition: 'all 0.2s',
                  }}
                >
                  {s}×{s}
                </button>
              ))}
            </div>
          </div>

          <Button size="lg" onClick={handleStart} loading={dictLoading} style={{ width: '100%', marginTop: 8 }}>
            {dictLoading ? 'Cargando diccionario…' : '¡Jugar!'}
          </Button>
        </div>

        {/* Board preview */}
        <div style={{ flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
          <p style={{ fontSize: 12, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase' }}>
            Vista previa
          </p>
          <BoardPreview size={selectedSize} />
          <span style={{ fontSize: 11, color: 'var(--c-muted-2, rgba(238,240,248,0.25))' }}>
            Tablero {selectedSize}×{selectedSize}
          </span>
        </div>
      </div>
    </div>
  )
}
