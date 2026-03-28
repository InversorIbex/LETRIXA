import { useEffect, useState } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { supabase } from '../services/supabase'
import { useAuthStore } from '../stores/authStore'
import { Board } from '../components/game/Board'
import { WordList } from '../components/game/WordList'
import { Timer } from '../components/game/Timer'
import { ScoreDisplay } from '../components/game/ScoreDisplay'
import { useDictionary } from '../hooks/useDictionary'
import type { Language, BoardSize } from '../types/game'
import type { FoundWord } from '../types/game'
import { getWordPoints } from '../utils/constants'
import toast from 'react-hot-toast'

interface RoomPlayer {
  player_id: string
  player_name: string
  player_avatar: string
  is_host: boolean
}

export default function GameRoom() {
  const { code } = useParams<{ code: string }>()
  const navigate = useNavigate()
  const { player } = useAuthStore()
  const [room, setRoom] = useState<{ language: Language; board_size: BoardSize; status: string; host_id: string } | null>(null)
  const [players, setPlayers] = useState<RoomPlayer[]>([])
  const [playerScores, setPlayerScores] = useState<Record<string, number>>({})
  const [board, setBoard] = useState<string[][]>([])
  const [timeRemaining, setTimeRemaining] = useState(60)
  const [totalTime, setTotalTime] = useState(60)
  const [gameActive, setGameActive] = useState(false)
  const [finished, setFinished] = useState(false)
  const [myWords, setMyWords] = useState<FoundWord[]>([])
  const [myScore, setMyScore] = useState(0)
  const [currentPath, setCurrentPath] = useState<[number, number][]>([])
  const [currentWord, setCurrentWord] = useState('')
  const [round, setRound] = useState(1)
  const lang: Language = room?.language || 'es'
  const size: BoardSize = room?.board_size || 4
  const { dictionary } = useDictionary(lang)

  const isHost = room?.host_id === player?.id

  useEffect(() => {
    if (!code || !player) return
    loadRoom()
    const ch = supabase.channel('gameroom-' + code)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'game_rooms', filter: `code=eq.${code}` }, (payload: any) => {
        const r = payload.new
        setRoom(r)
        if (r.status === 'finished') setFinished(true)
        if (r.status === 'playing' && !gameActive) loadCurrentRound()
      })
      .on('postgres_changes', { event: '*', schema: 'public', table: 'room_players', filter: `room_code=eq.${code}` }, () => loadPlayers())
      .on('postgres_changes', { event: '*', schema: 'public', table: 'player_words', filter: `room_code=eq.${code}` }, () => loadScores())
      .subscribe()
    return () => { supabase.removeChannel(ch) }
  }, [code, player?.id])

  // Timer
  useEffect(() => {
    if (!gameActive || finished) return
    const t = setInterval(() => {
      setTimeRemaining(prev => {
        if (prev <= 1) { clearInterval(t); setGameActive(false); return 0 }
        return prev - 1
      })
    }, 1000)
    return () => clearInterval(t)
  }, [gameActive, finished])

  async function loadRoom() {
    const { data } = await supabase.from('game_rooms').select().eq('code', code!).single()
    if (data) {
      setRoom(data)
      if (data.status === 'playing') loadCurrentRound()
      if (data.status === 'finished') setFinished(true)
    }
    loadPlayers()
  }

  async function loadPlayers() {
    const { data } = await supabase.from('room_players').select().eq('room_code', code!)
    if (data) setPlayers(data)
  }

  async function loadCurrentRound() {
    const { data } = await supabase.from('game_rounds').select().eq('room_code', code!).order('round_number', { ascending: false }).limit(1).maybeSingle()
    if (data) {
      setBoard(data.board)
      setRound(data.round_number)
      const total = { 4: 60, 5: 90, 6: 120 }[data.board.length as 4 | 5 | 6] || 60
      const elapsed = Math.floor((Date.now() - new Date(data.started_at).getTime()) / 1000)
      const remaining = Math.max(0, total - elapsed)
      setTotalTime(total)
      setTimeRemaining(remaining)
      setGameActive(remaining > 0)
    }
    loadScores()
  }

  async function loadScores() {
    const { data } = await supabase.from('player_words').select('player_id,word').eq('room_code', code!).eq('round_number', round)
    if (!data) return
    const scores: Record<string, number> = {}
    for (const row of data) {
      scores[row.player_id] = (scores[row.player_id] || 0) + getWordPoints(row.word.length)
    }
    setPlayerScores(scores)
  }

  async function startGame() {
    if (!isHost || !room || board.length > 0) return
    const { generateBoard } = await import('../utils/boardGenerator')
    const newBoard = generateBoard(size, lang)
    const now = new Date().toISOString()
    await supabase.from('game_rounds').insert({ room_code: code, round_number: 1, board: newBoard, started_at: now })
    await supabase.from('game_rooms').update({ status: 'playing' }).eq('code', code!)
    setBoard(newBoard)
    const total = { 4: 60, 5: 90, 6: 120 }[size] || 60
    setTotalTime(total)
    setTimeRemaining(total)
    setGameActive(true)
  }

  function handleTileSelect(row: number, col: number) {
    if (!gameActive || !board.length) return
    const alreadyIdx = currentPath.findIndex(([r, c]) => r === row && c === col)
    if (alreadyIdx !== -1) {
      const newPath = currentPath.slice(0, alreadyIdx)
      setCurrentPath(newPath)
      setCurrentWord(newPath.map(([r, c]) => board[r][c]).join(''))
      return
    }
    if (currentPath.length > 0) {
      const [lr, lc] = currentPath[currentPath.length - 1]
      if (Math.abs(lr - row) > 1 || Math.abs(lc - col) > 1) return
    }
    const newPath: [number, number][] = [...currentPath, [row, col]]
    setCurrentPath(newPath)
    setCurrentWord(newPath.map(([r, c]) => board[r][c]).join(''))
  }

  async function handleSubmit() {
    if (!dictionary || !currentWord || currentWord.length < 3) return
    const word = currentWord.toUpperCase()
    if (myWords.some(w => w.word === word)) { toast.error('Palabra ya encontrada'); setCurrentPath([]); setCurrentWord(''); return }
    if (!dictionary.has(word)) { toast.error('Palabra no válida'); setCurrentPath([]); setCurrentWord(''); return }
    const pts = getWordPoints(word.length)
    const fw: FoundWord = { word, points: pts, timestamp: Date.now(), path: currentPath }
    setMyWords(prev => [...prev, fw])
    setMyScore(prev => prev + pts)
    setCurrentPath([])
    setCurrentWord('')
    await supabase.from('player_words').insert({ room_code: code, round_number: round, player_id: player!.id, word, found_at: new Date().toISOString() })
    toast.success(`+${pts} pts`)
  }

  const sortedPlayers = [...players].sort((a, b) => (playerScores[b.player_id] || 0) - (playerScores[a.player_id] || 0))

  // ── Finished ─────────────────────────────────────────────────────────────────
  if (finished) {
    return (
      <div style={{
        minHeight: 'calc(100dvh - 64px)',
        display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center',
        gap: 24, padding: '40px 24px',
      }}>
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 36, color: 'var(--c-cyan)', margin: 0 }}>
          Partida finalizada
        </h1>
        <div style={{ width: '100%', maxWidth: 480, display: 'flex', flexDirection: 'column', gap: 10 }}>
          {sortedPlayers.map((p, i) => (
            <div key={p.player_id} style={{
              display: 'flex', alignItems: 'center', gap: 14,
              padding: '14px 20px', borderRadius: 16,
              background: i === 0 ? 'rgba(251,191,36,0.07)' : 'rgba(18,18,40,0.7)',
              border: `1px solid ${i === 0 ? 'rgba(251,191,36,0.25)' : 'rgba(255,255,255,0.06)'}`,
            }}>
              <span style={{ fontFamily: 'Righteous, cursive', fontSize: 18, color: 'var(--c-muted)', minWidth: 28 }}>
                {i === 0 ? '🥇' : i === 1 ? '🥈' : i === 2 ? '🥉' : `#${i + 1}`}
              </span>
              <span style={{ fontSize: 22 }}>{p.player_avatar}</span>
              <span style={{ fontWeight: 700, fontSize: 15, flex: 1 }}>{p.player_name}</span>
              <span style={{
                fontFamily: 'Righteous, cursive', fontSize: 20,
                color: i === 0 ? 'var(--c-gold)' : 'var(--c-cyan)',
              }}>
                {playerScores[p.player_id] || 0} pts
              </span>
            </div>
          ))}
        </div>
        <button onClick={() => navigate('/')} style={{
          padding: '12px 32px',
          background: 'linear-gradient(135deg, var(--c-cyan), var(--c-cyan-d))',
          border: 'none', borderRadius: 14, cursor: 'pointer',
          fontFamily: 'Righteous, cursive', fontSize: 16, color: '#041a18',
          boxShadow: '0 4px 20px rgba(46,196,182,0.4)',
        }}>
          Volver al inicio →
        </button>
      </div>
    )
  }

  // ── Sala de espera ────────────────────────────────────────────────────────────
  if (!room || board.length === 0) {
    return (
      <div style={{
        minHeight: 'calc(100dvh - 64px)',
        display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center',
        gap: 24, padding: '40px 24px',
      }}>
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 28, color: 'var(--c-text)', margin: 0 }}>
          Sala: <span style={{ color: 'var(--c-cyan)' }}>{code}</span>
        </h1>

        <div style={{ width: '100%', maxWidth: 400, display: 'flex', flexDirection: 'column', gap: 8 }}>
          {sortedPlayers.map(p => (
            <div key={p.player_id} style={{
              display: 'flex', alignItems: 'center', gap: 12,
              padding: '12px 16px', borderRadius: 14,
              background: p.is_host ? 'rgba(46,196,182,0.06)' : 'rgba(18,18,40,0.7)',
              border: `1px solid ${p.is_host ? 'rgba(46,196,182,0.2)' : 'rgba(255,255,255,0.06)'}`,
              animation: 'slide-right 0.3s ease-out both',
            }}>
              <span style={{ fontSize: 22 }}>{p.player_avatar}</span>
              <span style={{ fontWeight: 700, fontSize: 14, flex: 1 }}>{p.player_name}</span>
              {p.is_host && (
                <span style={{ fontSize: 11, color: 'var(--c-gold)', fontWeight: 700 }}>Host</span>
              )}
            </div>
          ))}
        </div>

        {isHost && players.length >= 2 && (
          <button onClick={startGame} style={{
            padding: '14px 40px',
            background: 'linear-gradient(135deg, #06d6a0, #059669)',
            border: 'none', borderRadius: 14, cursor: 'pointer',
            fontFamily: 'Righteous, cursive', fontSize: 18, color: '#fff',
            boxShadow: '0 4px 20px rgba(6,214,160,0.4)',
          }}>
            ¡Iniciar partida! →
          </button>
        )}
        {isHost && players.length < 2 && (
          <p style={{ color: 'var(--c-muted)', fontSize: 14, animation: 'pulse-glow 2s ease-in-out infinite' }}>
            Esperando más jugadores...
          </p>
        )}
        {!isHost && (
          <p style={{ color: 'var(--c-muted)', fontSize: 14, animation: 'pulse-glow 2s ease-in-out infinite' }}>
            Esperando que el host inicie...
          </p>
        )}
      </div>
    )
  }

  // ── Partida en curso ──────────────────────────────────────────────────────────
  return (
    <div style={{
      height: 'calc(100dvh - 64px)',
      display: 'grid',
      gridTemplateColumns: '1fr 320px',
      overflow: 'hidden',
    }}>

      {/* Columna izquierda — tablero */}
      <div style={{
        display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center',
        padding: 32, gap: 16,
        borderRight: '1px solid rgba(255,255,255,0.05)',
      }}>
        <div style={{ width: '100%', maxWidth: 420 }}>
          <Timer timeRemaining={timeRemaining} totalTime={totalTime} />
        </div>
        <Board
          board={board}
          boardSize={size}
          currentPath={currentPath}
          foundWordPaths={myWords.map(w => w.path)}
          onSelectTile={handleTileSelect}
        />
        {/* Word input */}
        <div style={{ display: 'flex', alignItems: 'center', gap: 10, width: '100%', maxWidth: 420 }}>
          <div style={{
            flex: 1, background: 'rgba(18,18,40,0.8)',
            border: '1px solid rgba(255,255,255,0.08)',
            borderRadius: 14, padding: '10px 16px',
            fontFamily: 'Righteous, cursive', fontSize: 22,
            letterSpacing: '3px', color: 'var(--c-cyan)',
            minHeight: 52, textAlign: 'center',
          }}>
            {currentWord || (
              <span style={{ fontSize: 14, color: 'rgba(238,240,248,0.25)', fontFamily: 'Nunito, sans-serif', letterSpacing: 0 }}>
                Selecciona letras...
              </span>
            )}
          </div>
          <button
            onClick={handleSubmit}
            disabled={currentWord.length < 3}
            style={{
              padding: '12px 18px', borderRadius: 12,
              background: currentWord.length >= 3 ? 'var(--c-cyan)' : 'rgba(255,255,255,0.05)',
              border: 'none', cursor: currentWord.length >= 3 ? 'pointer' : 'not-allowed',
              color: currentWord.length >= 3 ? '#041a18' : 'var(--c-muted)',
              fontFamily: 'Righteous, cursive', fontSize: 16,
              transition: 'all 0.15s',
            }}
          >
            OK
          </button>
        </div>
      </div>

      {/* Columna derecha — rankings */}
      <div style={{
        display: 'flex', flexDirection: 'column',
        background: 'rgba(12,12,28,0.9)',
        overflow: 'hidden',
      }}>
        {/* Header */}
        <div style={{ padding: '20px 20px 16px', borderBottom: '1px solid rgba(255,255,255,0.05)', flexShrink: 0 }}>
          <div style={{ fontFamily: 'Righteous, cursive', fontSize: 16, marginBottom: 4 }}>
            Rankings en vivo
          </div>
          <div style={{ fontSize: 12, color: 'var(--c-muted)' }}>
            {players.length} jugadores
          </div>
        </div>

        {/* Players ordenados por puntuación */}
        <div style={{ flex: 1, overflowY: 'auto', padding: '12px 16px', minHeight: 0 }}>
          {sortedPlayers.map((p, idx) => (
            <div key={p.player_id} style={{
              display: 'flex', alignItems: 'center', gap: 10,
              padding: '10px 12px', borderRadius: 12, marginBottom: 8,
              background: p.player_id === player?.id ? 'rgba(46,196,182,0.08)' : 'rgba(255,255,255,0.03)',
              border: `1px solid ${p.player_id === player?.id ? 'rgba(46,196,182,0.2)' : 'rgba(255,255,255,0.06)'}`,
              transition: 'all 0.3s ease',
            }}>
              <div style={{
                width: 26, height: 26, borderRadius: '50%', flexShrink: 0,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontFamily: 'Righteous, cursive', fontSize: 12,
                background: idx === 0 ? 'rgba(251,191,36,0.2)' : idx === 1 ? 'rgba(200,200,200,0.1)' : idx === 2 ? 'rgba(180,120,60,0.1)' : 'rgba(255,255,255,0.04)',
                color: idx === 0 ? 'var(--c-gold)' : idx === 1 ? '#a0a0b0' : idx === 2 ? '#cd7f32' : 'var(--c-muted)',
              }}>
                {idx + 1}
              </div>
              <span style={{ fontSize: 18, flexShrink: 0 }}>{p.player_avatar}</span>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontWeight: 700, fontSize: 13, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                  {p.player_name}
                  {p.player_id === player?.id && (
                    <span style={{ color: 'var(--c-cyan)', fontSize: 10, marginLeft: 5 }}>(tú)</span>
                  )}
                </div>
              </div>
              <div style={{ fontFamily: 'Righteous, cursive', fontSize: 18, color: idx === 0 ? 'var(--c-gold)' : 'var(--c-text)', flexShrink: 0 }}>
                {playerScores[p.player_id] || 0}
              </div>
            </div>
          ))}
        </div>

        {/* Palabras propias */}
        <div style={{
          borderTop: '1px solid rgba(255,255,255,0.05)',
          flexShrink: 0, maxHeight: 200, overflowY: 'auto',
          padding: '12px 16px',
        }}>
          <div style={{ fontSize: 11, color: 'var(--c-muted)', letterSpacing: '1.5px', textTransform: 'uppercase', marginBottom: 8 }}>
            Tus palabras
          </div>
          <ScoreDisplay score={myScore} wordsFound={myWords.length} />
          <div style={{ marginTop: 8 }}>
            <WordList words={myWords} totalScore={myScore} />
          </div>
        </div>
      </div>
    </div>
  )
}
