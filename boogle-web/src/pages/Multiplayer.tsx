import { useState, useEffect, useRef } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { LogIn, Plus } from 'lucide-react'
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
  const [lang, setLang] = useState<Language>('es')
  const [boardSize, setBoardSize] = useState<BoardSize>(4)
  const [joinCode, setJoinCode] = useState(urlCode || '')
  const [joinChars, setJoinChars] = useState<string[]>(
    urlCode ? Array.from(urlCode.padEnd(6, '').slice(0, 6)) : ['', '', '', '', '', '']
  )
  const joinRefs = useRef<(HTMLInputElement | null)[]>([])
  const [loading, setLoading] = useState(false)
  const [createdRoom, setCreatedRoom] = useState<{ code: string } | null>(null)
  const [players, setPlayers] = useState<{ player_name: string; player_avatar: string; is_host: boolean }[]>([])
  const [dailyStatus, setDailyStatus] = useState({ used: 0, remaining: 10 })

  useEffect(() => { loadPlayer() }, [])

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
        event: '*', schema: 'public', table: 'room_players',
        filter: `room_code=eq.${createdRoom.code}`,
      }, () => {
        supabase.from('room_players').select('player_name,player_avatar,is_host')
          .eq('room_code', createdRoom.code)
          .then(({ data }) => { if (data) setPlayers(data) })
      })
      .subscribe()

    supabase.from('room_players').select('player_name,player_avatar,is_host')
      .eq('room_code', createdRoom.code)
      .then(({ data }) => { if (data) setPlayers(data) })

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

  const handleJoin = async (codeOverride?: string) => {
    if (!ensurePlayer()) return
    const code = (codeOverride ?? joinCode).trim()
    if (!code) { toast.error('Introduce un código'); return }
    setLoading(true)
    try {
      await joinRoom(code.toUpperCase(), player!.id, player!.name, player!.avatar || '🎮')
      navigate('/room/' + code.toUpperCase())
    } catch (e: any) {
      toast.error(e.message || 'Sala no encontrada')
    } finally {
      setLoading(false)
    }
  }

  const handleJoinCharInput = (idx: number, val: string) => {
    const char = val.toUpperCase().replace(/[^A-Z0-9]/g, '').slice(-1)
    const next = [...joinChars]
    next[idx] = char
    setJoinChars(next)
    const code = next.join('')
    setJoinCode(code)
    if (char && idx < 5) joinRefs.current[idx + 1]?.focus()
    if (next.every(c => c !== '') && next.join('').length === 6) {
      setTimeout(() => handleJoin(next.join('')), 80)
    }
  }

  const handleJoinCharKeyDown = (idx: number, e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Backspace' && !joinChars[idx] && idx > 0) joinRefs.current[idx - 1]?.focus()
    if (e.key === 'Enter') handleJoin()
  }

  const copyCode = () => {
    if (!createdRoom) return
    navigator.clipboard.writeText(createdRoom.code)
    toast.success('Código copiado')
  }

  const copyLink = () => {
    if (!createdRoom) return
    const url = `${window.location.origin}/join/${createdRoom.code}`
    if (navigator.share) {
      navigator.share({ title: 'LETRIXA', text: `¡Únete a mi partida! Código: ${createdRoom.code}`, url })
    } else {
      navigator.clipboard.writeText(url)
      toast.success('Enlace copiado')
    }
  }

  return (
    <div style={{
      minHeight: 'calc(100dvh - 64px)',
      display: 'grid',
      gridTemplateColumns: '1fr 1px 1fr',
    }}>

      {/* ── COLUMNA IZQUIERDA — Crear / Sala de espera ──────── */}
      <div style={{
        padding: '60px 64px',
        display: 'flex', flexDirection: 'column',
        justifyContent: 'center', gap: 28,
      }}>
        {!createdRoom ? (
          /* ── Estado: opciones de creación ── */
          <>
            <div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 6 }}>
                <Plus style={{ width: 22, height: 22, color: 'var(--c-cyan)' }} />
                <h2 style={{ fontFamily: 'Righteous, cursive', fontSize: 36, color: 'var(--c-text)', margin: 0 }}>
                  Crear sala
                </h2>
              </div>
              <p style={{ color: 'var(--c-muted)', fontSize: 15, margin: 0 }}>
                Comparte el código con tus amigos
              </p>
              {!player?.isPremium && (
                <p style={{ fontSize: 13, color: 'var(--c-muted)', marginTop: 4 }}>
                  Partidas hoy: <strong style={{ color: 'var(--c-text)' }}>{dailyStatus.used}/10</strong>
                </p>
              )}
            </div>

            {/* Idioma */}
            <div>
              <p style={{ fontSize: 11, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase', marginBottom: 10 }}>
                Idioma
              </p>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
                {languages.map(l => (
                  <button key={l} onClick={() => setLang(l)} style={{
                    display: 'flex', alignItems: 'center', gap: 6,
                    padding: '7px 14px', borderRadius: 12,
                    border: `1px solid ${lang === l ? 'rgba(46,196,182,0.5)' : 'rgba(255,255,255,0.1)'}`,
                    background: lang === l ? 'rgba(46,196,182,0.1)' : 'rgba(18,18,40,0.7)',
                    color: lang === l ? 'var(--c-cyan)' : 'var(--c-muted)',
                    fontSize: 13, fontWeight: lang === l ? 700 : 500,
                    cursor: 'pointer', transition: 'all 0.15s',
                  }}>
                    <span>{LANGUAGE_FLAGS[l]}</span>
                    <span>{LANGUAGE_NAMES[l]}</span>
                  </button>
                ))}
              </div>
            </div>

            {/* Tamaño */}
            <div>
              <p style={{ fontSize: 11, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase', marginBottom: 10 }}>
                Tamaño del tablero
              </p>
              <div style={{ display: 'flex', gap: 12 }}>
                {boardSizes.map(s => (
                  <button key={s} onClick={() => setBoardSize(s)} style={{
                    flex: 1, padding: '14px 0', borderRadius: 14,
                    border: `2px solid ${boardSize === s ? 'rgba(46,196,182,0.6)' : 'rgba(255,255,255,0.1)'}`,
                    background: boardSize === s ? 'rgba(46,196,182,0.1)' : 'rgba(18,18,40,0.7)',
                    fontFamily: 'Righteous, cursive', fontSize: 20, fontWeight: 700,
                    color: boardSize === s ? 'var(--c-cyan)' : 'var(--c-muted)',
                    cursor: 'pointer', transition: 'all 0.15s',
                  }}>
                    {s}×{s}
                  </button>
                ))}
              </div>
            </div>

            <button onClick={handleCreate} disabled={loading} style={{
              padding: '16px',
              background: loading ? 'rgba(255,255,255,0.05)' : 'linear-gradient(135deg, var(--c-cyan), var(--c-cyan-d))',
              border: 'none', borderRadius: 16,
              fontFamily: 'Righteous, cursive', fontSize: 18,
              color: loading ? 'var(--c-muted)' : '#041a18',
              cursor: loading ? 'not-allowed' : 'pointer',
              boxShadow: loading ? 'none' : '0 6px 24px rgba(46,196,182,0.4)',
              transition: 'all 0.2s',
            }}>
              {loading ? 'Creando…' : 'Crear sala →'}
            </button>
          </>
        ) : (
          /* ── Estado: sala de espera ── */
          <>
            <div>
              <h2 style={{ fontFamily: 'Righteous, cursive', fontSize: 28, color: 'var(--c-text)', margin: '0 0 4px' }}>
                Sala creada
              </h2>
              <p style={{ color: 'var(--c-muted)', fontSize: 14, margin: 0 }}>
                Comparte el código para que se unan
              </p>
            </div>

            {/* Código grande */}
            <div style={{
              padding: '28px 32px', borderRadius: 20, textAlign: 'center',
              background: 'rgba(46,196,182,0.06)',
              border: '2px dashed rgba(46,196,182,0.3)',
            }}>
              <p style={{ fontSize: 11, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '3px', textTransform: 'uppercase', marginBottom: 12 }}>
                Código de sala
              </p>
              <div style={{
                fontFamily: 'Righteous, cursive', fontSize: 52,
                letterSpacing: '14px', paddingLeft: '14px',
                color: 'var(--c-cyan)',
                textShadow: '0 0 30px rgba(46,196,182,0.4)',
                lineHeight: 1,
              }}>
                {createdRoom.code}
              </div>
              <div style={{ display: 'flex', gap: 10, marginTop: 16, justifyContent: 'center' }}>
                <button onClick={copyCode} style={{
                  flex: 1, padding: '10px',
                  background: 'rgba(255,255,255,0.05)', border: '1px solid rgba(255,255,255,0.1)',
                  borderRadius: 10, color: 'var(--c-muted)', fontSize: 14, cursor: 'pointer',
                }}>
                  📋 Copiar código
                </button>
                <button onClick={copyLink} style={{
                  flex: 1, padding: '10px',
                  background: 'rgba(255,255,255,0.05)', border: '1px solid rgba(255,255,255,0.1)',
                  borderRadius: 10, color: 'var(--c-muted)', fontSize: 14, cursor: 'pointer',
                }}>
                  🔗 Copiar enlace
                </button>
              </div>
            </div>

            {/* Jugadores en sala */}
            <div>
              <p style={{ fontSize: 12, color: 'var(--c-muted)', letterSpacing: '1.5px', textTransform: 'uppercase', marginBottom: 12 }}>
                Jugadores ({players.length}/4)
              </p>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                {players.map((p, i) => (
                  <div key={i} style={{
                    display: 'flex', alignItems: 'center', gap: 12,
                    padding: '10px 14px', borderRadius: 12,
                    background: p.is_host ? 'rgba(46,196,182,0.06)' : 'rgba(255,255,255,0.03)',
                    border: `1px solid ${p.is_host ? 'rgba(46,196,182,0.2)' : 'rgba(255,255,255,0.06)'}`,
                    animation: 'slide-right 0.3s ease-out both',
                  }}>
                    <span style={{ fontSize: 22 }}>{p.player_avatar || '🎮'}</span>
                    <span style={{ fontWeight: 700, fontSize: 14, flex: 1 }}>{p.player_name}</span>
                    {p.is_host && (
                      <span style={{
                        fontSize: 11, fontWeight: 700, color: 'var(--c-cyan)',
                        background: 'rgba(46,196,182,0.1)', padding: '2px 8px',
                        borderRadius: 6, letterSpacing: '1px', textTransform: 'uppercase',
                      }}>
                        Host
                      </span>
                    )}
                  </div>
                ))}
                {players.length < 2 && (
                  <p style={{
                    textAlign: 'center', color: 'var(--c-muted)', fontSize: 13,
                    padding: '12px 0', animation: 'pulse-glow 2s ease-in-out infinite',
                  }}>
                    Esperando jugadores...
                  </p>
                )}
              </div>
            </div>

            {players.length >= 2 && (
              <button onClick={() => navigate('/room/' + createdRoom.code)} style={{
                width: '100%', padding: '14px',
                background: 'linear-gradient(135deg, #06d6a0, #059669)',
                border: 'none', borderRadius: 14,
                fontFamily: 'Righteous, cursive', fontSize: 16, color: '#fff',
                cursor: 'pointer',
                boxShadow: '0 4px 20px rgba(6,214,160,0.4)',
                animation: 'fade-up 0.3s ease-out both',
              }}>
                ¡Ir a la sala! →
              </button>
            )}
          </>
        )}
      </div>

      {/* ── SEPARADOR VERTICAL ──────────────────────────────── */}
      <div style={{ background: 'rgba(255,255,255,0.05)' }} />

      {/* ── COLUMNA DERECHA — Unirse a sala ─────────────────── */}
      <div style={{
        padding: '60px 64px',
        display: 'flex', flexDirection: 'column',
        justifyContent: 'center', gap: 32,
      }}>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 8 }}>
            <LogIn style={{ width: 22, height: 22, color: 'var(--c-green)' }} />
            <h2 style={{ fontFamily: 'Righteous, cursive', fontSize: 36, color: 'var(--c-text)', margin: 0 }}>
              Unirse a sala
            </h2>
          </div>
          <p style={{ color: 'var(--c-muted)', fontSize: 15, margin: 0 }}>
            Introduce el código de 6 caracteres
          </p>
        </div>

        {/* 6 inputs de código */}
        <div style={{ display: 'flex', gap: 10, justifyContent: 'center' }}>
          {joinChars.map((char, idx) => (
            <input
              key={idx}
              ref={el => { joinRefs.current[idx] = el }}
              type="text"
              inputMode="text"
              maxLength={1}
              value={char}
              onChange={e => handleJoinCharInput(idx, e.target.value)}
              onKeyDown={e => handleJoinCharKeyDown(idx, e)}
              onFocus={e => e.target.select()}
              style={{
                width: 56, height: 68,
                textAlign: 'center',
                fontFamily: 'Righteous, cursive', fontSize: 28,
                background: char ? 'rgba(46,196,182,0.1)' : 'rgba(255,255,255,0.03)',
                border: `2px solid ${char ? 'rgba(46,196,182,0.5)' : 'rgba(255,255,255,0.1)'}`,
                borderRadius: 14, color: 'var(--c-cyan)',
                outline: 'none', textTransform: 'uppercase',
                transition: 'all 0.15s ease',
                boxShadow: char ? '0 0 12px rgba(46,196,182,0.15)' : 'none',
              }}
            />
          ))}
        </div>

        <button
          onClick={() => handleJoin()}
          disabled={joinCode.length < 6 || loading}
          style={{
            padding: '16px',
            background: joinCode.length === 6 && !loading
              ? 'linear-gradient(135deg, var(--c-purple), #7c3aed)'
              : 'rgba(255,255,255,0.05)',
            border: 'none', borderRadius: 16,
            fontFamily: 'Righteous, cursive', fontSize: 18,
            color: joinCode.length === 6 && !loading ? '#fff' : 'var(--c-muted)',
            cursor: joinCode.length === 6 && !loading ? 'pointer' : 'not-allowed',
            boxShadow: joinCode.length === 6 && !loading ? '0 6px 24px rgba(167,139,250,0.4)' : 'none',
            transition: 'all 0.2s ease',
          }}
        >
          {loading ? 'Uniéndose…' : 'Unirse →'}
        </button>

        <p style={{ fontSize: 12, color: 'var(--c-muted)', textAlign: 'center' }}>
          Al unirte se descontará una partida del límite diario
        </p>
      </div>
    </div>
  )
}
