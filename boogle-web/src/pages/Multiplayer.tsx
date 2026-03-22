import { useState, useEffect } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { Copy, Share2, LogIn, Plus } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { useAuthStore } from '../stores/authStore'
import { createRoom, joinRoom, checkDailyLimit, incrementDailyCount } from '../services/gameService'
import { supabase } from '../services/supabase'
import type { Language, BoardSize } from '../types/game'
import { LANGUAGE_FLAGS, LANGUAGE_NAMES } from '../utils/constants'
import toast from 'react-hot-toast'

const languages: Language[] = ['es', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT']
const boardSizes: BoardSize[] = [4, 5, 6]

export default function Multiplayer() {
  const navigate = useNavigate()
  const { code: urlCode } = useParams<{ code: string }>()
  const { player, loadPlayer } = useAuthStore()
  const [tab, setTab] = useState<'create' | 'join'>(urlCode ? 'join' : 'create')
  const [lang, setLang] = useState<Language>('es')
  const [boardSize, setBoardSize] = useState<BoardSize>(4)
  const [joinCode, setJoinCode] = useState(urlCode || '')
  const [loading, setLoading] = useState(false)
  const [createdRoom, setCreatedRoom] = useState<{ code: string } | null>(null)
  const [players, setPlayers] = useState<{ player_name: string; player_avatar: string; is_host: boolean }[]>([])
  const [dailyStatus, setDailyStatus] = useState({ used: 0, remaining: 10 })

  useEffect(() => {
    loadPlayer()
  }, [])

  useEffect(() => {
    if (player?.id) {
      checkDailyLimit(player.id).then(({ used, remaining }) => setDailyStatus({ used, remaining }))
    }
  }, [player?.id])

  // Subscribe to room player updates once room is created
  useEffect(() => {
    if (!createdRoom) return
    const channel = supabase
      .channel('waiting-' + createdRoom.code)
      .on('postgres_changes', {
        event: '*',
        schema: 'public',
        table: 'room_players',
        filter: `room_code=eq.${createdRoom.code}`,
      }, () => {
        supabase.from('room_players').select('player_name,player_avatar,is_host').eq('room_code', createdRoom.code).then(({ data }) => {
          if (data) setPlayers(data)
        })
      })
      .subscribe()

    // Initial load
    supabase.from('room_players').select('player_name,player_avatar,is_host').eq('room_code', createdRoom.code).then(({ data }) => {
      if (data) setPlayers(data)
    })

    return () => { supabase.removeChannel(channel) }
  }, [createdRoom])

  const ensurePlayer = () => {
    if (!player?.name) {
      toast.error('Configura tu nombre en Perfil primero')
      navigate('/profile')
      return false
    }
    return true
  }

  const handleCreate = async () => {
    if (!ensurePlayer()) return
    if (!player!.isPremium && dailyStatus.remaining <= 0) {
      toast.error('Límite diario alcanzado. ¡Hazte Premium!')
      navigate('/premium')
      return
    }
    setLoading(true)
    try {
      const room = await createRoom(player!.id, player!.name, player!.avatar || '🎮', boardSize, lang)
      await incrementDailyCount(player!.id)
      setCreatedRoom({ code: room.code })
    } catch (e: any) {
      toast.error(e.message || 'Error al crear sala')
    } finally {
      setLoading(false)
    }
  }

  const handleJoin = async () => {
    if (!ensurePlayer()) return
    if (!joinCode.trim()) { toast.error('Introduce un código'); return }
    setLoading(true)
    try {
      await joinRoom(joinCode.toUpperCase(), player!.id, player!.name, player!.avatar || '🎮')
      navigate('/room/' + joinCode.toUpperCase())
    } catch (e: any) {
      toast.error(e.message || 'Sala no encontrada')
    } finally {
      setLoading(false)
    }
  }

  const copyCode = () => {
    if (!createdRoom) return
    navigator.clipboard.writeText(createdRoom.code)
    toast.success('Código copiado')
  }

  const shareCode = () => {
    if (!createdRoom) return
    const url = `${window.location.origin}/join/${createdRoom.code}`
    if (navigator.share) {
      navigator.share({ title: 'LETRIXA', text: `¡Únete a mi partida! Código: ${createdRoom.code}`, url })
    } else {
      navigator.clipboard.writeText(url)
      toast.success('Enlace copiado')
    }
  }

  if (createdRoom) {
    return (
      <div className="max-w-md mx-auto px-4 py-8 flex flex-col gap-6">
        <h1 className="font-display text-2xl font-bold text-brand-text text-center">Sala creada</h1>
        <div className="bg-brand-card border border-white/10 rounded-2xl p-6 flex flex-col items-center gap-4">
          <p className="text-brand-muted text-sm">Código de sala</p>
          <div className="font-display text-5xl font-bold text-brand-cyan tracking-widest">{createdRoom.code}</div>
          <div className="flex gap-3">
            <Button variant="secondary" size="sm" onClick={copyCode}><Copy className="w-4 h-4" /> Copiar</Button>
            <Button variant="secondary" size="sm" onClick={shareCode}><Share2 className="w-4 h-4" /> Compartir</Button>
          </div>
        </div>

        <div className="bg-brand-card border border-white/6 rounded-2xl p-4">
          <p className="text-brand-muted text-sm mb-3">Jugadores en sala ({players.length})</p>
          <div className="flex flex-col gap-2">
            {players.map((p, i) => (
              <div key={i} className="flex items-center gap-3">
                <span className="text-xl">{p.player_avatar || '🎮'}</span>
                <span className="text-brand-text font-semibold">{p.player_name}</span>
                {p.is_host && <span className="text-xs text-brand-gold ml-auto">Host</span>}
              </div>
            ))}
          </div>
        </div>

        {players.length >= 2 && (
          <Button size="lg" className="w-full" onClick={() => navigate('/room/' + createdRoom.code)}>
            Ir a la sala
          </Button>
        )}
        <p className="text-brand-muted text-xs text-center">Esperando jugadores... (mínimo 2)</p>
      </div>
    )
  }

  return (
    <div className="max-w-md mx-auto px-4 py-8 flex flex-col gap-6">
      <h1 className="font-display text-3xl font-bold text-brand-text text-center">Multijugador</h1>

      {!player?.isPremium && (
        <div className="bg-brand-surface border border-white/6 rounded-xl px-4 py-3 flex justify-between items-center text-sm">
          <span className="text-brand-muted">Partidas hoy</span>
          <span className="font-bold text-brand-text">{dailyStatus.used}/10</span>
        </div>
      )}

      {/* Tabs */}
      <div className="flex bg-brand-surface rounded-xl p-1">
        <button onClick={() => setTab('create')} className={`flex-1 flex items-center justify-center gap-2 py-2 rounded-lg text-sm font-semibold transition-all ${tab === 'create' ? 'bg-brand-card text-brand-text' : 'text-brand-muted'}`}>
          <Plus className="w-4 h-4" /> Crear sala
        </button>
        <button onClick={() => setTab('join')} className={`flex-1 flex items-center justify-center gap-2 py-2 rounded-lg text-sm font-semibold transition-all ${tab === 'join' ? 'bg-brand-card text-brand-text' : 'text-brand-muted'}`}>
          <LogIn className="w-4 h-4" /> Unirse
        </button>
      </div>

      {tab === 'create' && (
        <div className="flex flex-col gap-5">
          <div>
            <p className="text-brand-muted text-sm mb-2">Idioma</p>
            <div className="flex flex-wrap gap-2">
              {languages.map(l => (
                <button key={l} onClick={() => setLang(l)} className={`flex items-center gap-1.5 px-3 py-2 rounded-xl border text-sm font-semibold transition-all ${lang === l ? 'border-brand-cyan bg-brand-cyan/10 text-brand-cyan' : 'border-white/10 bg-brand-card text-brand-muted'}`}>
                  <span>{LANGUAGE_FLAGS[l]}</span><span className="hidden sm:inline">{LANGUAGE_NAMES[l]}</span>
                </button>
              ))}
            </div>
          </div>
          <div>
            <p className="text-brand-muted text-sm mb-2">Tamaño del tablero</p>
            <div className="flex gap-3">
              {boardSizes.map(s => (
                <button key={s} onClick={() => setBoardSize(s)} className={`flex-1 py-3 rounded-xl border-2 font-bold text-lg transition-all ${boardSize === s ? 'border-brand-cyan bg-brand-cyan/10 text-brand-cyan' : 'border-white/10 bg-brand-card text-brand-muted'}`}>
                  {s}×{s}
                </button>
              ))}
            </div>
          </div>
          <Button size="lg" className="w-full" loading={loading} onClick={handleCreate}>Crear sala</Button>
        </div>
      )}

      {tab === 'join' && (
        <div className="flex flex-col gap-5">
          <p className="text-brand-muted text-sm">Pide el código al creador de la sala</p>
          <input
            value={joinCode}
            onChange={e => setJoinCode(e.target.value.toUpperCase())}
            placeholder="XXXXXX"
            maxLength={6}
            className="w-full bg-brand-surface border border-white/10 rounded-xl px-4 py-4 text-brand-cyan font-display text-3xl tracking-widest text-center uppercase focus:outline-none focus:border-brand-cyan"
            onKeyDown={e => { if (e.key === 'Enter') handleJoin() }}
          />
          <Button size="lg" className="w-full" loading={loading} onClick={handleJoin}>Unirse a la sala</Button>
        </div>
      )}
    </div>
  )
}
