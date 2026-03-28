import { useState, useEffect } from 'react'
import type { FoundWord, GameMode, BoardSize, Language } from '../../types/game'
import { LANGUAGE_NAMES, LANGUAGE_FLAGS } from '../../utils/constants'
import toast from 'react-hot-toast'

const MODE_LABELS: Record<string, string> = {
  classic: 'Clásico',
  infinite: 'Infinito',
  explorer: 'Explorador',
}

function formatTime(seconds: number): string {
  const m = Math.floor(seconds / 60)
  const s = seconds % 60
  return m > 0 ? `${m}m ${s}s` : `${s}s`
}

function AnimatedCounter({ value, duration }: { value: number; duration: number }) {
  const [display, setDisplay] = useState(0)
  useEffect(() => {
    if (value === 0) { setDisplay(0); return }
    const start = Date.now()
    const tick = () => {
      const elapsed = Date.now() - start
      const progress = Math.min(elapsed / duration, 1)
      const eased = 1 - Math.pow(1 - progress, 3)
      setDisplay(Math.floor(eased * value))
      if (progress < 1) requestAnimationFrame(tick)
    }
    requestAnimationFrame(tick)
  }, [value, duration])
  return <>{display.toLocaleString()}</>
}

export interface AchievementUnlock {
  id: string
  name: string
  icon?: string
  points: number
}

interface GameResultProps {
  score: number
  foundWords: FoundWord[]
  mode: GameMode
  boardSize: BoardSize
  language: Language
  totalTime: number
  timeRemaining: number
  newAchievements?: AchievementUnlock[]
  onPlayAgain: () => void
  onGoHome: () => void
}

export function GameResult({
  score, foundWords, mode, boardSize, language,
  totalTime, timeRemaining, newAchievements = [],
  onPlayAgain, onGoHome,
}: GameResultProps) {
  const modeLabel = MODE_LABELS[mode] ?? mode
  const sizeLabel = `${boardSize}×${boardSize}`
  const timeUsed = totalTime - timeRemaining
  const longestWord = foundWords.reduce((best, fw) => fw.word.length > best.length ? fw.word : best, '')

  const shareResult = () => {
    const text =
      `¡Conseguí ${score} puntos en LETRIXA! 🎮\n` +
      `Modo: ${modeLabel} ${sizeLabel} · ${LANGUAGE_NAMES[language]}\n` +
      `Palabras: ${foundWords.length}${longestWord ? ` · Mejor: ${longestWord}` : ''}\n` +
      `¡Juega en letrixa.app!`
    if (navigator.share) {
      navigator.share({ text })
    } else {
      navigator.clipboard.writeText(text)
      toast.success('Resultado copiado al portapapeles')
    }
  }

  return (
    <div style={{
      position: 'fixed', inset: 0, zIndex: 50,
      background: 'rgba(7,7,20,0.92)',
      backdropFilter: 'blur(20px)',
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      padding: 24,
    }}>
      <div style={{
        maxWidth: 560, width: '100%',
        background: 'rgba(18,18,40,0.95)',
        border: '1px solid rgba(255,255,255,0.08)',
        borderRadius: 28,
        padding: '40px 48px',
        boxShadow: '0 32px 80px rgba(0,0,0,0.6), 0 0 0 1px rgba(255,255,255,0.04)',
        animation: 'scale-in 0.4s cubic-bezier(0.34,1.56,0.64,1) both',
        maxHeight: '90vh',
        overflowY: 'auto',
      }}>

        {/* Header con modo */}
        <div style={{ textAlign: 'center', marginBottom: 28 }}>
          <div style={{
            display: 'inline-flex', alignItems: 'center', gap: 8,
            padding: '6px 16px', borderRadius: 20, marginBottom: 16,
            background: 'rgba(46,196,182,0.1)',
            border: '1px solid rgba(46,196,182,0.2)',
            fontSize: 13, color: 'var(--c-cyan)', fontWeight: 700,
            letterSpacing: '1.5px', textTransform: 'uppercase',
          }}>
            {modeLabel} · {sizeLabel} · {LANGUAGE_FLAGS[language]} {LANGUAGE_NAMES[language]}
          </div>
          <div style={{
            fontFamily: 'Righteous, cursive', fontSize: 72, lineHeight: 1,
            background: 'linear-gradient(135deg, #fff 0%, var(--c-cyan) 60%, var(--c-purple) 100%)',
            WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent',
            backgroundClip: 'text', marginBottom: 8,
          }}>
            <AnimatedCounter value={score} duration={1500} />
          </div>
          <div style={{ color: 'var(--c-muted)', fontSize: 14, letterSpacing: '2px', textTransform: 'uppercase' }}>
            puntos
          </div>
        </div>

        <div className="separator" style={{ marginBottom: 24 }} />

        {/* Stats 2×2 */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, marginBottom: 24 }}>
          {[
            { icon: '📝', label: 'Palabras',   value: String(foundWords.length), color: 'var(--c-cyan)'   },
            { icon: '🔤', label: 'Más larga',  value: longestWord || '—',         color: 'var(--c-purple)' },
            { icon: '⏱️', label: 'Tiempo',     value: formatTime(timeUsed),        color: 'var(--c-amber)'  },
            { icon: '🏆', label: 'Modo',        value: modeLabel.toUpperCase(),    color: 'var(--c-gold)'   },
          ].map(({ icon, label, value, color }) => (
            <div key={label} style={{
              padding: '16px 20px',
              background: 'rgba(255,255,255,0.03)',
              border: '1px solid rgba(255,255,255,0.06)',
              borderRadius: 16, textAlign: 'center',
            }}>
              <div style={{ fontSize: 24, marginBottom: 6 }}>{icon}</div>
              <div style={{ fontFamily: 'Righteous, cursive', fontSize: 20, color, marginBottom: 4 }}>
                {value}
              </div>
              <div style={{ fontSize: 11, color: 'var(--c-muted)', letterSpacing: '1.5px', textTransform: 'uppercase' }}>
                {label}
              </div>
            </div>
          ))}
        </div>

        {/* Distribución de palabras por longitud */}
        {foundWords.length > 0 && (
          <div style={{ marginBottom: 24 }}>
            <div style={{ fontSize: 11, color: 'var(--c-muted)', letterSpacing: '1.5px', textTransform: 'uppercase', marginBottom: 12 }}>
              Palabras encontradas
            </div>
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              {[3, 4, 5, 6, 7, 8].map(len => {
                const count = foundWords.filter(w => w.word.length === len).length
                if (count === 0) return null
                return (
                  <div key={len} style={{
                    padding: '6px 14px', borderRadius: 20,
                    background: 'rgba(46,196,182,0.08)',
                    border: '1px solid rgba(46,196,182,0.15)',
                    fontSize: 13, fontWeight: 700,
                  }}>
                    <span style={{ color: 'var(--c-cyan)' }}>{len}L</span>
                    <span style={{ color: 'var(--c-muted)', marginLeft: 6 }}>×{count}</span>
                  </div>
                )
              })}
            </div>
          </div>
        )}

        {/* Logros desbloqueados */}
        {newAchievements.length > 0 && (
          <div style={{
            padding: '16px 20px', borderRadius: 16, marginBottom: 24,
            background: 'linear-gradient(135deg, rgba(251,191,36,0.08), rgba(255,159,28,0.05))',
            border: '1px solid rgba(251,191,36,0.2)',
          }}>
            <div style={{ fontSize: 12, color: 'var(--c-gold)', fontWeight: 700,
                          letterSpacing: '1.5px', textTransform: 'uppercase', marginBottom: 10 }}>
              🏆 Logros desbloqueados
            </div>
            {newAchievements.map(a => (
              <div key={a.id} style={{ display: 'flex', alignItems: 'center', gap: 10, padding: '6px 0' }}>
                <span style={{ fontSize: 20 }}>{a.icon ?? '⭐'}</span>
                <span style={{ fontWeight: 700, fontSize: 14 }}>{a.name}</span>
                <span style={{ marginLeft: 'auto', color: 'var(--c-gold)', fontSize: 13, fontWeight: 700 }}>
                  +{a.points} pts
                </span>
              </div>
            ))}
          </div>
        )}

        {/* Botones */}
        <div style={{ display: 'flex', gap: 12 }}>
          <button onClick={onPlayAgain} style={{
            flex: 1, padding: '14px',
            background: 'linear-gradient(135deg, var(--c-cyan), var(--c-cyan-d))',
            border: 'none', borderRadius: 14,
            color: '#041a18', fontFamily: 'Righteous, cursive', fontSize: 16,
            cursor: 'pointer',
            boxShadow: '0 4px 20px rgba(46,196,182,0.4)',
            transition: 'opacity 0.2s',
          }}>
            🔄 Jugar otra vez
          </button>
          <button onClick={shareResult} style={{
            padding: '14px 20px',
            background: 'rgba(255,255,255,0.05)',
            border: '1px solid rgba(255,255,255,0.1)',
            borderRadius: 14, color: 'var(--c-muted)',
            fontSize: 20, cursor: 'pointer',
          }} title="Compartir">
            📤
          </button>
          <button onClick={onGoHome} style={{
            padding: '14px 20px',
            background: 'rgba(255,255,255,0.05)',
            border: '1px solid rgba(255,255,255,0.1)',
            borderRadius: 14, color: 'var(--c-muted)',
            fontSize: 20, cursor: 'pointer',
          }} title="Inicio">
            🏠
          </button>
        </div>
      </div>
    </div>
  )
}
