import { useEffect, useState } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { supabase } from '../services/supabase'
import { useAuthStore } from '../stores/authStore'
import { Board } from '../components/game/Board'
import { WordList } from '../components/game/WordList'
import { Timer } from '../components/game/Timer'
import { ScoreDisplay } from '../components/game/ScoreDisplay'
import { Button } from '../components/ui/Button'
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
      const total = { 4: 60, 5: 90, 6: 120 }[data.board.length as 4|5|6] || 60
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

  if (finished) {
    return (
      <div className="max-w-lg mx-auto px-4 py-12 flex flex-col gap-6">
        <h1 className="font-display text-3xl font-bold text-center text-brand-cyan">Partida finalizada</h1>
        <div className="flex flex-col gap-2">
          {sortedPlayers.map((p, i) => (
            <div key={p.player_id} className="flex items-center gap-3 bg-brand-card border border-white/6 rounded-xl px-4 py-3">
              <span className="text-brand-muted font-bold w-6">#{i + 1}</span>
              <span className="text-xl">{p.player_avatar}</span>
              <span className="font-semibold text-brand-text flex-1">{p.player_name}</span>
              <span className="font-bold text-brand-cyan">{playerScores[p.player_id] || 0} pts</span>
            </div>
          ))}
        </div>
        <Button onClick={() => navigate('/')}>Volver al inicio</Button>
      </div>
    )
  }

  if (!room || board.length === 0) {
    return (
      <div className="max-w-lg mx-auto px-4 py-12 flex flex-col items-center gap-6">
        <h1 className="font-display text-2xl font-bold text-brand-text">Sala: {code}</h1>
        <div className="flex flex-col gap-2 w-full">
          {sortedPlayers.map((p) => (
            <div key={p.player_id} className="flex items-center gap-3 bg-brand-card border border-white/6 rounded-xl px-4 py-3">
              <span className="text-xl">{p.player_avatar}</span>
              <span className="font-semibold text-brand-text">{p.player_name}</span>
              {p.is_host && <span className="text-xs text-brand-gold ml-auto">Host</span>}
            </div>
          ))}
        </div>
        {isHost && players.length >= 2 && (
          <Button size="lg" className="w-full" onClick={startGame}>¡Iniciar partida!</Button>
        )}
        {isHost && players.length < 2 && <p className="text-brand-muted text-sm">Esperando más jugadores...</p>}
        {!isHost && <p className="text-brand-muted text-sm">Esperando que el host inicie...</p>}
      </div>
    )
  }

  return (
    <div className="max-w-6xl mx-auto px-4 py-6">
      <div className="flex flex-col lg:flex-row gap-6">
        <div className="flex-1 flex flex-col items-center gap-4">
          <Timer timeRemaining={timeRemaining} totalTime={totalTime} />
          <Board board={board} boardSize={size} currentPath={currentPath} foundWordPaths={myWords.map(w => w.path)} onSelectTile={handleTileSelect} />
          <div className="flex items-center gap-2 w-full max-w-md">
            <div className="flex-1 bg-brand-surface border border-white/10 rounded-xl px-4 py-2 font-display text-2xl tracking-widest text-brand-cyan min-h-[48px] text-center">
              {currentWord || <span className="text-brand-muted text-base">Selecciona letras...</span>}
            </div>
            <Button onClick={handleSubmit} disabled={currentWord.length < 3}>OK</Button>
          </div>
        </div>
        <div className="w-full lg:w-64 flex flex-col gap-4">
          <ScoreDisplay score={myScore} wordsFound={myWords.length} />
          <div className="bg-brand-card border border-white/6 rounded-2xl p-4">
            <p className="text-brand-muted text-xs mb-2">Rankings</p>
            {sortedPlayers.map((p, i) => (
              <div key={p.player_id} className="flex items-center gap-2 py-1.5">
                <span className="text-brand-muted text-xs w-4">#{i+1}</span>
                <span>{p.player_avatar}</span>
                <span className="text-sm font-semibold text-brand-text flex-1 truncate">{p.player_name}</span>
                <span className="text-brand-cyan font-bold text-sm">{playerScores[p.player_id] || 0}</span>
              </div>
            ))}
          </div>
          <WordList words={myWords} totalScore={myScore} />
        </div>
      </div>
    </div>
  )
}
