import { useState, useMemo, useCallback, useEffect } from 'react'
import { Trophy, Flame, ChevronRight, RotateCcw } from 'lucide-react'
import { motion, AnimatePresence } from 'framer-motion'
import { format, addDays, startOfDay } from 'date-fns'
import { Board } from '../components/game/Board'
import { Button } from '../components/ui/Button'
import { useAuthStore } from '../stores/authStore'
import { useDictionary } from '../hooks/useDictionary'
import { supabase } from '../services/supabase'
import { checkAndUpdateAll } from '../services/achievementService'
import {
  getDailyWord, getDailyBoard, evaluateAttempt, getChallengeNumber,
  loadDailyWordleState, saveDailyWordleState,
  WORD_LENGTH, DAILY_BOARD_SIZE, MAX_ATTEMPTS,
  type LetterResult, type DailyWordleState,
} from '../services/dailyChallengeService'
import { useT } from '../utils/i18n'
import toast from 'react-hot-toast'
import type { Language, BoardSize } from '../types/game'

// ── AttemptRow ────────────────────────────────────────────────────────────────
function AttemptRow({
  word,
  result,
  isActive,
}: {
  word?: string
  result?: LetterResult[]
  isActive?: boolean
}) {
  return (
    <div style={{ display: 'flex', gap: 6 }}>
      {Array.from({ length: WORD_LENGTH }, (_, i) => {
        const letter = word?.[i] ?? ''
        const res = result?.[i]
        const bg = res === 'correct' ? '#22c55e'
          : res === 'present' ? '#eab308'
          : res === 'absent'  ? 'rgba(255,255,255,0.06)'
          : isActive && letter ? 'rgba(46,196,182,0.14)'
          : 'rgba(255,255,255,0.03)'
        const border = res ? 'none'
          : isActive && letter ? '1.5px solid rgba(46,196,182,0.45)'
          : '1.5px solid rgba(255,255,255,0.09)'
        const shadow = res === 'correct' ? '0 0 12px rgba(34,197,94,0.35)'
          : res === 'present' ? '0 0 12px rgba(234,179,8,0.35)'
          : 'none'
        return (
          <motion.div
            key={i}
            animate={res ? { rotateY: [0, 90, 0], transition: { delay: i * 0.08, duration: 0.35 } } : {}}
            style={{
              width: 'clamp(44px, 5.5vw, 68px)',
              height: 'clamp(52px, 6.5vw, 76px)',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              background: bg, border, borderRadius: 10,
              fontFamily: 'Righteous, cursive',
              fontSize: 'clamp(20px, 2.5vw, 30px)',
              fontWeight: 700,
              color: res ? '#fff' : letter ? 'var(--c-text)' : 'rgba(238,240,248,0.2)',
              transition: 'background 0.2s, border-color 0.2s',
              boxShadow: shadow,
              userSelect: 'none',
            }}
          >
            {letter}
          </motion.div>
        )
      })}
    </div>
  )
}

// ── BoardPreview (non-interactive) ────────────────────────────────────────────
function BoardPreview({ board }: { board: string[][] }) {
  const size = board.length
  const tileSize = 34
  return (
    <div style={{
      display: 'grid',
      gridTemplateColumns: `repeat(${size}, 1fr)`,
      gap: 3, padding: 10,
      background: 'rgba(18,18,40,0.7)',
      border: '1px solid rgba(255,255,255,0.07)',
      borderRadius: 12,
    }}>
      {board.flat().map((letter, i) => (
        <div key={i} style={{
          width: tileSize, height: tileSize, borderRadius: 7,
          background: 'linear-gradient(145deg, rgba(30,30,65,0.9), rgba(18,18,45,0.95))',
          border: '1px solid rgba(255,255,255,0.07)',
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          fontSize: 11, fontWeight: 700, color: 'rgba(238,240,248,0.55)',
          fontFamily: 'Righteous, cursive', userSelect: 'none',
        }}>
          {letter}
        </div>
      ))}
    </div>
  )
}

// ── Countdown hasta medianoche ────────────────────────────────────────────────
function Countdown() {
  const [timeLeft, setTimeLeft] = useState('')
  useEffect(() => {
    const update = () => {
      const diff = startOfDay(addDays(new Date(), 1)).getTime() - Date.now()
      const h = Math.floor(diff / 3600000)
      const m = Math.floor((diff % 3600000) / 60000)
      const s = Math.floor((diff % 60000) / 1000)
      setTimeLeft(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`)
    }
    update()
    const t = setInterval(update, 1000)
    return () => clearInterval(t)
  }, [])
  return <span style={{ fontVariantNumeric: 'tabular-nums' }}>{timeLeft}</span>
}

// ── Ranking ───────────────────────────────────────────────────────────────────
function RankingSection({ ranking, loading }: { ranking: { player_name: string; score: number }[]; loading: boolean }) {
  return (
    <div style={{ width: '100%' }}>
      <p style={{ fontSize: 11, fontWeight: 700, color: 'var(--c-muted)', letterSpacing: '1.5px', textTransform: 'uppercase', marginBottom: 8 }}>
        Ranking del día
      </p>
      {loading ? (
        <div style={{ color: 'var(--c-muted)', fontSize: 13, textAlign: 'center', padding: '12px 0' }}>Cargando…</div>
      ) : ranking.length === 0 ? (
        <div style={{ color: 'var(--c-muted)', fontSize: 13, textAlign: 'center', padding: '12px 0' }}>Sé el primero en jugar hoy</div>
      ) : (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 5 }}>
          {ranking.map((entry, i) => (
            <div key={i} style={{
              display: 'flex', alignItems: 'center', gap: 10,
              padding: '7px 12px', borderRadius: 10,
              background: i === 0 ? 'rgba(251,191,36,0.07)' : 'rgba(18,18,40,0.5)',
              border: `1px solid ${i === 0 ? 'rgba(251,191,36,0.2)' : 'rgba(255,255,255,0.05)'}`,
            }}>
              <span style={{ fontSize: 15, width: 24, textAlign: 'center' }}>
                {i === 0 ? '🥇' : i === 1 ? '🥈' : i === 2 ? '🥉' : `${i + 1}.`}
              </span>
              <span style={{ flex: 1, fontSize: 14, fontWeight: 600, color: 'var(--c-text)' }}>{entry.player_name}</span>
              <span style={{ fontSize: 13, fontWeight: 700, color: i === 0 ? 'var(--c-gold)' : 'var(--c-cyan)' }}>
                {entry.score > 0 ? `${MAX_ATTEMPTS - Math.floor(entry.score / 100) + 1} intentos` : '✗'}
              </span>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

// ── Leyenda de colores ────────────────────────────────────────────────────────
function Legend() {
  return (
    <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap', justifyContent: 'center', fontSize: 12, color: 'var(--c-muted)' }}>
      {[
        { color: '#22c55e', label: 'Posición correcta' },
        { color: '#eab308', label: 'Existe, mal posición' },
        { color: 'rgba(255,255,255,0.12)', label: 'No existe', border: '1px solid rgba(255,255,255,0.2)' },
      ].map(({ color, label, border }) => (
        <div key={label} style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
          <div style={{ width: 16, height: 16, borderRadius: 4, background: color, border: border ?? 'none', flexShrink: 0 }} />
          <span>{label}</span>
        </div>
      ))}
    </div>
  )
}

// ── Componente principal ──────────────────────────────────────────────────────
export default function DailyChallenge() {
  const t = useT()
  const { player } = useAuthStore()
  const lang: Language = (player?.language as Language) || 'es'
  const today = format(new Date(), 'yyyy-MM-dd')

  const { dictionary, isLoading: dictLoading } = useDictionary(lang)

  // Compute daily word + board once dictionary is ready
  const dailyWord = useMemo(() => {
    if (!dictionary || dictLoading) return null
    return getDailyWord(lang, dictionary, new Date())
  }, [dictionary, dictLoading, lang])

  const dailyBoard = useMemo(() => {
    if (!dailyWord) return null
    return getDailyBoard(lang, dailyWord, new Date())
  }, [dailyWord, lang])

  const challengeNum = useMemo(() => getChallengeNumber(), [])

  // Load saved state
  const [savedState, setSavedState] = useState<DailyWordleState | null>(() => loadDailyWordleState())

  // Check if already played today in current language
  const alreadyPlayed = !!(savedState?.date === today && savedState?.language === lang &&
    (savedState.status === 'won' || savedState.status === 'lost'))

  // Live game state
  const existingAttempts = savedState?.date === today && savedState?.language === lang ? savedState.attempts : []
  const existingResults  = savedState?.date === today && savedState?.language === lang ? savedState.results : []
  const existingStatus   = savedState?.date === today && savedState?.language === lang ? savedState.status : 'playing' as const

  const [started, setStarted] = useState(false)
  const [attempts, setAttempts] = useState<string[]>(existingAttempts)
  const [results, setResults]   = useState<LetterResult[][]>(existingResults)
  const [status, setStatus]     = useState<'playing' | 'won' | 'lost'>(existingStatus)
  const [currentPath, setCurrentPath] = useState<[number, number][]>([])
  const [currentWord, setCurrentWord] = useState('')
  const [isInvalidFlash, setIsInvalidFlash] = useState(false)

  const [ranking, setRanking]           = useState<{ player_name: string; score: number }[]>([])
  const [rankingLoading, setRankingLoading] = useState(true)

  // Streak
  const streak = useMemo(() => {
    if (!savedState) return 0
    const yesterday = format(addDays(new Date(), -1), 'yyyy-MM-dd')
    if (savedState.lastPlayedDate === today || savedState.lastPlayedDate === yesterday) {
      return savedState.streak
    }
    return 0
  }, [savedState, today])

  // Load ranking from Supabase
  useEffect(() => {
    supabase
      .from('game_results')
      .select('player_name, score')
      .eq('room_code', `WORDLE-${today}`)
      .order('score', { ascending: false })
      .limit(10)
      .then(({ data, error }) => {
        if (!error && data) setRanking(data.map(r => ({ player_name: r.player_name, score: r.score ?? 0 })))
        setRankingLoading(false)
      })
  }, [today])

  const handleTileSelect = useCallback((row: number, col: number) => {
    if (!started || !dailyBoard || status !== 'playing') return
    const alreadyIdx = currentPath.findIndex(([r, c]) => r === row && c === col)
    if (alreadyIdx !== -1) {
      const np = currentPath.slice(0, alreadyIdx)
      setCurrentPath(np)
      setCurrentWord(np.map(([r, c]) => dailyBoard[r][c]).join(''))
      return
    }
    if (currentPath.length >= WORD_LENGTH) return
    if (currentPath.length > 0) {
      const [lr, lc] = currentPath[currentPath.length - 1]
      if (Math.abs(lr - row) > 1 || Math.abs(lc - col) > 1) return
    }
    const np: [number, number][] = [...currentPath, [row, col]]
    setCurrentPath(np)
    setCurrentWord(np.map(([r, c]) => dailyBoard[r][c]).join(''))
  }, [started, dailyBoard, currentPath, status])

  const finishAttempt = useCallback((word: string) => {
    if (!dailyWord || word.length !== WORD_LENGTH || status !== 'playing') return

    const upper = word.toUpperCase()
    const res   = evaluateAttempt(upper, dailyWord)
    const newAttempts = [...attempts, upper]
    const newResults  = [...results, res]
    const won  = res.every(r => r === 'correct')
    const lost = !won && newAttempts.length >= MAX_ATTEMPTS
    const newStatus: 'playing' | 'won' | 'lost' = won ? 'won' : lost ? 'lost' : 'playing'

    setAttempts(newAttempts)
    setResults(newResults)
    setStatus(newStatus)
    setCurrentPath([])
    setCurrentWord('')

    if (won)  toast.success('¡Correcto! 🎉', { duration: 3000 })
    if (lost) toast(`La palabra era: ${dailyWord}`, { duration: 6000 })

    if (won || lost) {
      const yesterday    = format(addDays(new Date(), -1), 'yyyy-MM-dd')
      const prevStreak   = savedState?.lastPlayedDate === yesterday ? (savedState?.streak ?? 0) : 0
      const newStreak    = won ? prevStreak + 1 : 0
      const newState: DailyWordleState = {
        date: today, language: lang,
        attempts: newAttempts, results: newResults, status: newStatus,
        streak: newStreak, lastPlayedDate: today,
        totalPlayed: (savedState?.totalPlayed ?? 0) + 1,
      }
      saveDailyWordleState(newState)
      setSavedState(newState)

      // Save to Supabase (score = (MAX-attempts+1)*100 if won, else 0)
      const score = won ? (MAX_ATTEMPTS - newAttempts.length + 1) * 100 : 0
      supabase.from('game_results').insert({
        room_code: `WORDLE-${today}`,
        player_id:   player?.id  ?? `anon_${Date.now()}`,
        player_name: player?.name ?? 'Anónimo',
        score, won,
      }).then(() => {
        setRanking(prev => {
          const updated = [...prev, { player_name: player?.name ?? 'Anónimo', score }]
          return updated.sort((a, b) => b.score - a.score).slice(0, 10)
        })
      })

      // Check achievements
      checkAndUpdateAll({
        totalWords: 0, longWords6: 0, longWords7: 0, longWords8: 0,
        multiplayerWins: 0,
        dailyTotal: (savedState?.totalPlayed ?? 0) + 1,
        dailyStreak: newStreak,
      }).forEach(ach => {
        toast(`🏆 ${ach.icon} +${ach.points} pts`, { duration: 3000 })
      })
    }
  }, [dailyWord, attempts, results, status, savedState, today, lang, player])

  const handleSubmit = useCallback(() => {
    if (currentWord.length !== WORD_LENGTH) {
      setIsInvalidFlash(true)
      setTimeout(() => setIsInvalidFlash(false), 600)
      return
    }
    finishAttempt(currentWord)
  }, [currentWord, finishAttempt])

  const handleClear = () => { setCurrentPath([]); setCurrentWord('') }

  // ── Loading ───────────────────────────────────────────────────────────────
  if (dictLoading || !dailyBoard || !dailyWord) {
    return (
      <div style={{ maxWidth: 480, margin: '0 auto', padding: '64px 16px', textAlign: 'center', color: 'var(--c-muted)' }}>
        <div style={{ fontFamily: 'Righteous, cursive', fontSize: 20 }}>Cargando reto…</div>
      </div>
    )
  }

  // ── Ya jugó hoy ───────────────────────────────────────────────────────────
  if (alreadyPlayed) {
    const won  = savedState!.status === 'won'
    const n    = savedState!.attempts.length
    const last = savedState!.results[savedState!.results.length - 1]
    return (
      <div style={{ maxWidth: 520, margin: '0 auto', padding: '32px 16px', display: 'flex', flexDirection: 'column', gap: 20 }}>
        <div style={{ textAlign: 'center' }}>
          <div style={{ fontSize: 44, marginBottom: 6 }}>{won ? '🎉' : '😔'}</div>
          <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 26, margin: 0, color: won ? 'var(--c-gold)' : 'var(--c-text)' }}>
            {t('daily_title')} · Reto #{challengeNum}
          </h1>
        </div>

        <div style={{ padding: 20, background: won ? 'rgba(34,197,94,0.07)' : 'rgba(230,57,70,0.07)',
          border: `1px solid ${won ? 'rgba(34,197,94,0.25)' : 'rgba(230,57,70,0.2)'}`, borderRadius: 18, textAlign: 'center' }}>
          {won ? (
            <p style={{ fontWeight: 700, fontSize: 16, color: '#22c55e', margin: '0 0 4px' }}>
              ¡Correcto en {n} intento{n === 1 ? '' : 's'}!
            </p>
          ) : (
            <>
              <p style={{ fontWeight: 700, fontSize: 15, color: 'rgba(230,57,70,0.9)', margin: '0 0 4px' }}>
                La palabra era:
              </p>
              <p style={{ fontFamily: 'Righteous, cursive', fontSize: 28, color: 'var(--c-text)', margin: '4px 0' }}>
                {dailyWord}
              </p>
            </>
          )}
          {last && (
            <div style={{ display: 'flex', justifyContent: 'center', gap: 6, marginTop: 12 }}>
              {last.map((r, i) => (
                <div key={i} style={{
                  width: 28, height: 28, borderRadius: 6,
                  background: r === 'correct' ? '#22c55e' : r === 'present' ? '#eab308' : 'rgba(255,255,255,0.12)',
                }} />
              ))}
            </div>
          )}
          {streak > 0 && (
            <div style={{ display: 'inline-flex', alignItems: 'center', gap: 6, marginTop: 12,
              padding: '5px 14px', borderRadius: 20, background: 'rgba(255,159,28,0.1)', border: '1px solid rgba(255,159,28,0.25)' }}>
              <Flame size={13} color="#ff9f1c" />
              <span style={{ fontSize: 13, color: '#ff9f1c', fontWeight: 700 }}>
                {t('daily_streak', { count: streak })}
              </span>
            </div>
          )}
        </div>

        <div style={{ textAlign: 'center', fontSize: 13, color: 'var(--c-muted)' }}>
          Próximo reto en <Countdown />
        </div>
        <RankingSection ranking={ranking} loading={rankingLoading} />
      </div>
    )
  }

  // ── Preview (antes de jugar) ──────────────────────────────────────────────
  if (!started) {
    return (
      <div style={{ maxWidth: 520, margin: '0 auto', padding: '32px 16px', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 20 }}>
        <motion.div initial={{ opacity: 0, y: -12 }} animate={{ opacity: 1, y: 0 }} style={{ textAlign: 'center' }}>
          <Trophy size={44} color="var(--c-amber)" style={{ marginBottom: 8 }} />
          <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 26, margin: 0, color: 'var(--c-text)' }}>
            {t('daily_title')}
          </h1>
          <p style={{ color: 'var(--c-muted)', fontSize: 13, margin: '4px 0 0' }}>
            Reto #{challengeNum} · {today}
          </p>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.08 }}
          style={{ width: '100%', padding: 24, borderRadius: 20,
            background: 'rgba(18,18,40,0.8)', border: '1px solid rgba(255,255,255,0.08)',
            display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 16 }}
        >
          <BoardPreview board={dailyBoard} />

          <div style={{ textAlign: 'center' }}>
            <p style={{ fontSize: 15, fontWeight: 700, color: 'var(--c-text)', margin: '0 0 4px' }}>
              Adivina la palabra de 7 letras
            </p>
            <p style={{ fontSize: 13, color: 'var(--c-muted)', margin: 0 }}>
              5 intentos · Sin límite de tiempo · Mismo reto para todos
            </p>
          </div>

          {streak > 0 && (
            <div style={{ display: 'flex', alignItems: 'center', gap: 6, padding: '6px 14px', borderRadius: 20,
              background: 'rgba(255,159,28,0.08)', border: '1px solid rgba(255,159,28,0.2)' }}>
              <Flame size={14} color="#ff9f1c" />
              <span style={{ fontSize: 13, color: '#ff9f1c', fontWeight: 700 }}>
                {t('daily_streak', { count: streak })}
              </span>
            </div>
          )}

          <Button size="lg" onClick={() => setStarted(true)} style={{ width: '100%' }}>
            ¡Jugar Hoy!
          </Button>
        </motion.div>

        <div style={{ fontSize: 13, color: 'rgba(255,159,28,0.7)' }}>
          Próximo reto en <Countdown />
        </div>
        <RankingSection ranking={ranking} loading={rankingLoading} />
      </div>
    )
  }

  // ── En juego ─────────────────────────────────────────────────────────────
  const currentAttemptIndex = attempts.length

  return (
    <div style={{ height: 'calc(100dvh - 64px)', display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>

      {/* Header bar */}
      <div style={{
        display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        padding: '14px 40px',
        borderBottom: '1px solid rgba(255,255,255,0.05)',
        flexShrink: 0,
      }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
          <Trophy size={20} color="var(--c-amber)" />
          <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 20, margin: 0, color: 'var(--c-text)' }}>
            {t('daily_title')}
          </h1>
          <span style={{ fontSize: 13, color: 'var(--c-muted)', fontFamily: 'Nunito, sans-serif' }}>
            Reto #{challengeNum}
          </span>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
          <span style={{ fontSize: 13, color: 'var(--c-muted)' }}>
            {MAX_ATTEMPTS - currentAttemptIndex} intentos restantes
          </span>
          <span style={{ fontSize: 13, color: 'var(--c-muted)' }}>{today}</span>
        </div>
      </div>

      {/* Two columns */}
      <div style={{ flex: 1, display: 'grid', gridTemplateColumns: '1fr 1fr', minHeight: 0 }}>

        {/* Panel izquierdo: tablero */}
        <div style={{
          borderRight: '1px solid rgba(255,255,255,0.05)',
          display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
          gap: 16, padding: '24px 40px',
        }}>
          <Board
            board={dailyBoard}
            boardSize={DAILY_BOARD_SIZE as BoardSize}
            currentPath={currentPath}
            foundWordPaths={[]}
            isInvalidFlash={isInvalidFlash}
            showFoundHighlight={false}
            onSelectTile={handleTileSelect}
          />

          {/* Palabra actual — 7 cajas individuales */}
          <div style={{ display: 'flex', gap: 6 }}>
            {Array.from({ length: WORD_LENGTH }, (_, i) => {
              const letter = currentWord[i] ?? ''
              return (
                <div key={i} style={{
                  width: 'clamp(38px, 4.5vw, 56px)',
                  height: 'clamp(46px, 5.5vw, 64px)',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  background: letter ? 'rgba(46,196,182,0.1)' : 'rgba(255,255,255,0.02)',
                  border: `1.5px solid ${letter ? 'rgba(46,196,182,0.4)' : 'rgba(255,255,255,0.08)'}`,
                  borderRadius: 10,
                  fontFamily: 'Righteous, cursive',
                  fontSize: 'clamp(16px, 2vw, 26px)',
                  fontWeight: 700,
                  color: letter ? 'var(--c-cyan)' : 'rgba(238,240,248,0.15)',
                  transition: 'all 0.15s',
                  boxShadow: letter ? '0 0 10px rgba(46,196,182,0.15)' : 'none',
                }}>
                  {letter}
                </div>
              )
            })}
          </div>

          {/* Botones */}
          <div style={{ display: 'flex', gap: 8 }}>
            <Button
              onClick={handleSubmit}
              disabled={currentWord.length !== WORD_LENGTH || status !== 'playing'}
              size="sm"
            >
              <ChevronRight size={16} /> Enviar
            </Button>
            <button
              onClick={handleClear}
              style={{
                padding: '8px 14px', borderRadius: 10, fontSize: 13,
                background: 'rgba(255,255,255,0.05)', border: '1px solid rgba(255,255,255,0.1)',
                color: 'var(--c-muted)', cursor: 'pointer',
                display: 'flex', alignItems: 'center', gap: 5,
              }}
            >
              <RotateCcw size={14} /> Borrar
            </button>
          </div>
        </div>

        {/* Panel derecho: intentos + leyenda + resultado */}
        <div style={{
          display: 'flex', flexDirection: 'column', gap: 16,
          padding: '28px 40px', overflowY: 'auto',
        }}>

          {/* Grid de intentos */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {Array.from({ length: MAX_ATTEMPTS }, (_, i) => {
              const isCurrentRow = i === currentAttemptIndex && status === 'playing'
              return (
                <div key={i}>
                  <AttemptRow
                    word={isCurrentRow ? currentWord : attempts[i]}
                    result={results[i]}
                    isActive={isCurrentRow}
                  />
                </div>
              )
            })}
          </div>

          {/* Leyenda */}
          <div>
            <Legend />
          </div>

          {/* Resultado si terminó */}
          <AnimatePresence>
            {(status === 'won' || status === 'lost') && (
              <motion.div
                initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}
                style={{
                  padding: 16, borderRadius: 14, textAlign: 'center',
                  background: status === 'won' ? 'rgba(34,197,94,0.08)' : 'rgba(230,57,70,0.08)',
                  border: `1px solid ${status === 'won' ? 'rgba(34,197,94,0.3)' : 'rgba(230,57,70,0.25)'}`,
                }}
              >
                {status === 'won' ? (
                  <p style={{ fontWeight: 700, fontSize: 15, color: '#22c55e', margin: 0 }}>
                    ¡Correcto en {attempts.length} intento{attempts.length === 1 ? '' : 's'}! 🎉
                  </p>
                ) : (
                  <>
                    <p style={{ fontWeight: 700, color: 'rgba(230,57,70,0.9)', margin: '0 0 4px' }}>La palabra era:</p>
                    <p style={{ fontFamily: 'Righteous, cursive', fontSize: 24, color: 'var(--c-text)', margin: 0 }}>{dailyWord}</p>
                  </>
                )}
                <p style={{ fontSize: 12, color: 'var(--c-muted)', margin: '8px 0 0' }}>
                  Próximo reto en <Countdown />
                </p>
              </motion.div>
            )}
          </AnimatePresence>

          {/* Ranking (si terminó) */}
          {(status === 'won' || status === 'lost') && (
            <RankingSection ranking={ranking} loading={rankingLoading} />
          )}
        </div>
      </div>
    </div>
  )
}
