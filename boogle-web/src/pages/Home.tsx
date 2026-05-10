import { useEffect, useState } from 'react'
import { useNavigate, Link } from 'react-router-dom'
import { motion } from 'framer-motion'
import { Swords, Users2, Trophy, ChevronRight } from 'lucide-react'
import { useAuthStore } from '../stores/authStore'
import { checkDailyLimit } from '../services/gameService'
import { getDailyMessage } from '../utils/dailyMessages'
import { TutorialModal } from '../components/ui/TutorialModal'

// ─── Cuenta atrás hasta medianoche ───────────────────────────────────────────
function MidnightCountdown() {
  const [timeLeft, setTimeLeft] = useState('')
  useEffect(() => {
    const update = () => {
      const now = new Date()
      const midnight = new Date(now)
      midnight.setHours(24, 0, 0, 0)
      const diff = midnight.getTime() - now.getTime()
      const h = Math.floor(diff / 3600000)
      const m = Math.floor((diff % 3600000) / 60000)
      const s = Math.floor((diff % 60000) / 1000)
      setTimeLeft(`${String(h).padStart(2,'0')}:${String(m).padStart(2,'0')}:${String(s).padStart(2,'0')}`)
    }
    update()
    const t = setInterval(update, 1000)
    return () => clearInterval(t)
  }, [])
  return (
    <span style={{ fontSize: 12, color: 'rgba(255,159,28,0.7)', fontVariantNumeric: 'tabular-nums' }}>
      Próximo reto en {timeLeft}
    </span>
  )
}

// ─── Componente principal ─────────────────────────────────────────────────────
export default function Home() {
  const navigate = useNavigate()
  const { player, loadPlayer } = useAuthStore()
  const [dailyUsed, setDailyUsed] = useState(0)
  const [streak, setStreak] = useState(0)
  const [unlockedCount, setUnlockedCount] = useState(0)
  const [totalAchievementPoints, setTotalAchievementPoints] = useState(0)
  const [tutorialMode, setTutorialMode] = useState<'individual' | 'multiplayer' | 'daily' | null>(null)
  const [dailyHovered, setDailyHovered] = useState(false)

  useEffect(() => { loadPlayer() }, [])

  useEffect(() => {
    if (player?.id) {
      checkDailyLimit(player.id).then(({ used }) => setDailyUsed(used))
    }
    try {
      const dailyRaw = localStorage.getItem('letrixa_daily_state')
      if (dailyRaw) setStreak(JSON.parse(dailyRaw).streak ?? 0)

      const achRaw = localStorage.getItem('letrixa_achievements')
      if (achRaw) {
        const ach = JSON.parse(achRaw) as Record<string, { unlocked?: boolean; points?: number }>
        const values = Object.values(ach)
        const unlocked = values.filter(v => v?.unlocked)
        setUnlockedCount(unlocked.length)
        setTotalAchievementPoints(unlocked.reduce((sum, v) => sum + (v.points ?? 0), 0))
      }
    } catch { /* ignore */ }
  }, [player?.id])

  const limitReached = !player?.isPremium && dailyUsed >= 10
  const used = dailyUsed
  const limit = 10
  const isPremium = player?.isPremium ?? false

  return (
    <>
      <TutorialModal mode={tutorialMode} onClose={() => setTutorialMode(null)} />

      {/* Glows de fondo */}
      <div style={{
        position: 'fixed', top: '8%', left: '3%', width: 480, height: 480,
        background: 'radial-gradient(circle, rgba(46,196,182,0.05) 0%, transparent 70%)',
        borderRadius: '50%', pointerEvents: 'none', zIndex: 0,
        animation: 'glow-pulse 4s ease-in-out infinite',
      }} />
      <div style={{
        position: 'fixed', bottom: '10%', right: '2%', width: 360, height: 360,
        background: 'radial-gradient(circle, rgba(99,200,255,0.04) 0%, transparent 70%)',
        borderRadius: '50%', pointerEvents: 'none', zIndex: 0,
        animation: 'glow-pulse 4s ease-in-out infinite 2s',
      }} />

      {/* ── ROOT GRID ───────────────────────────────────────────────────────── */}
      <div className="home-layout">

        {/* ── PANEL IZQUIERDO ─────────────────────────────────────────────── */}
        <div className="home-left" style={{
          position: 'sticky', top: 64,
          borderRight: '1px solid rgba(255,255,255,0.04)',
          zIndex: 1,
        }}>
          <div style={{
            display: 'flex', flexDirection: 'column',
            alignItems: 'center', justifyContent: 'center',
            padding: '24px 40px',
            height: '100%',
            position: 'relative',
          }}>
            {/* Glow decorativo detrás */}
            <div style={{
              position: 'absolute',
              width: '80%', height: '60%',
              background: 'radial-gradient(ellipse, rgba(109,40,217,0.12) 0%, transparent 70%)',
              filter: 'blur(40px)',
              pointerEvents: 'none', top: '20%',
            }} />

            {/* Mascota GRANDE */}
            <motion.img
              src="/letri_happy.webp"
              alt="Letri"
              initial={{ opacity: 0, scale: 0.85 }}
              animate={{ opacity: 1, scale: 1 }}
              transition={{ duration: 0.6, ease: 'easeOut' }}
              className="animate-float home-mascot-main"
              style={{
                width: 'clamp(120px, 14vw, 180px)',
                filter: 'drop-shadow(0 24px 60px rgba(109,40,217,0.45)) drop-shadow(0 8px 20px rgba(46,196,182,0.3))',
                position: 'relative', zIndex: 1,
                marginBottom: 8,
              }}
            />

            {/* Título */}
            <motion.h1
              initial={{ opacity: 0, y: 14 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5, delay: 0.15 }}
              style={{
                fontFamily: 'Righteous, cursive',
                fontSize: 'clamp(32px, 4vw, 52px)',
                lineHeight: 1.1, textAlign: 'center',
                margin: '12px 0 6px',
                background: 'linear-gradient(135deg, #ffffff 0%, #a78bfa 40%, #63c8ff 100%)',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                backgroundClip: 'text',
              }}
            >
              {player?.name ? `¡Hola, ${player.name}!` : '¡Bienvenido!'}
            </motion.h1>

            {/* Subtítulo */}
            <motion.p
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5, delay: 0.2 }}
              style={{
                fontSize: 'clamp(13px, 1.3vw, 16px)',
                color: 'var(--c-muted)', textAlign: 'center',
                lineHeight: 1.5, maxWidth: 280,
                margin: '0 0 16px',
              }}
            >
              Ejercita tu mente mientras juegas
            </motion.p>

            {/* Separador decorativo */}
            <div style={{
              width: 80, height: 1,
              background: 'linear-gradient(90deg, transparent, rgba(167,139,250,0.4), transparent)',
              marginBottom: 16,
            }} />

            {/* Stats pills */}
            {player && (
              <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.5, delay: 0.28 }}
                style={{ display: 'flex', gap: 8, flexWrap: 'wrap', justifyContent: 'center' }}
              >
                {[
                  { icon: '⚡', label: `Nv. ${player.level ?? 1}`, color: '#2ec4b6' },
                  { icon: '★', label: `${(player.totalPoints ?? 0).toLocaleString()} pts`, color: '#fbbf24' },
                  { icon: '🔥', label: `${streak ?? 0} días`, color: '#ff9f1c' },
                ].map(({ icon, label, color }) => (
                  <div key={label} style={{
                    display: 'inline-flex', alignItems: 'center', gap: 6,
                    padding: '7px 14px', borderRadius: 24,
                    background: 'rgba(255,255,255,0.04)',
                    border: '1px solid rgba(255,255,255,0.08)',
                    fontSize: 13, fontWeight: 700, color,
                    boxShadow: 'inset 0 1px 0 rgba(255,255,255,0.05)',
                  }}>
                    {icon} {label}
                  </div>
                ))}
              </motion.div>
            )}
          </div>
        </div>

        {/* ── PANEL DERECHO ─────────────────────────────────────────────────── */}
        <div className="home-right" style={{ zIndex: 1 }}>

          {/* Hero mobile — solo visible en mobile */}
          <div className="home-hero-mobile">
            <img
              src="/letri_happy.webp"
              alt="Letri"
              style={{
                width: 64, height: 64, flexShrink: 0,
                filter: 'drop-shadow(0 4px 12px rgba(109,40,217,0.4))',
              }}
              onError={e => { (e.target as HTMLImageElement).style.display = 'none' }}
            />
            <div>
              <h1 style={{
                fontFamily: 'Righteous, cursive', fontSize: 26, margin: 0,
                background: 'linear-gradient(135deg, #fff, #a78bfa, #63c8ff)',
                WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent', backgroundClip: 'text',
              }}>
                {player?.name ? `¡Hola, ${player.name}!` : '¡Bienvenido!'}
              </h1>
              {player && (
                <div style={{ display: 'flex', gap: 8, marginTop: 6 }}>
                  <span style={{ fontSize: 12, color: 'var(--c-cyan)', fontWeight: 700 }}>⚡ Nv.{player.level ?? 1}</span>
                  <span style={{ fontSize: 12, color: 'var(--c-gold)', fontWeight: 700 }}>★ {(player.totalPoints ?? 0).toLocaleString()}pts</span>
                  <span style={{ fontSize: 12, color: 'var(--c-amber)', fontWeight: 700 }}>🔥 {streak}d</span>
                </div>
              )}
            </div>
          </div>

          {/* Fila 1: Individual + Multijugador */}
          <div className="home-cards-top">

            {/* ── CARD INDIVIDUAL ─────────────────────────────────────────── */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5, delay: 0.1, ease: 'easeOut' }}
              className="game-card-large"
              style={{
                display: 'flex', flexDirection: 'column',
                padding: '16px 20px', gap: 0,
                position: 'relative', overflow: 'hidden',
                background: 'linear-gradient(150deg, rgba(46,196,182,0.07) 0%, rgba(14,14,36,0.9) 60%)',
                backdropFilter: 'blur(14px)',
                border: '1px solid rgba(255,255,255,0.07)',
                borderRadius: 20,
                boxShadow: '0 4px 20px rgba(0,0,0,0.4)',
                cursor: 'pointer',
                transition: 'all 0.25s cubic-bezier(0.34,1.56,0.64,1)',
              }}
              whileHover={{
                y: -3,
                borderColor: 'rgba(46,196,182,0.35)',
                boxShadow: '0 8px 28px rgba(0,0,0,0.5), 0 0 20px rgba(46,196,182,0.1)',
              }}
            >
              {/* Línea acento */}
              <div style={{
                position: 'absolute', top: 0, left: 0, right: 0, height: 2,
                background: 'linear-gradient(90deg, transparent, #2ec4b6, transparent)',
              }} />

              {/* Header */}
              <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 6 }}>
                <div style={{
                  width: 40, height: 40, borderRadius: 12, flexShrink: 0,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  background: 'rgba(46,196,182,0.12)', border: '1px solid rgba(46,196,182,0.2)',
                }}>
                  <Swords size={20} color="#2ec4b6" />
                </div>
                <div>
                  <h3 style={{ fontFamily: 'Righteous, cursive', fontSize: 22, margin: 0, lineHeight: 1.2, color: 'var(--c-text)' }}>
                    Individual
                  </h3>
                  <p style={{ fontSize: 13, color: 'var(--c-muted)', margin: 0 }}>Practica solo y mejora</p>
                </div>
              </div>

              {/* Mascota con tiles */}
              <div style={{
                flex: 1,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                position: 'relative', minHeight: 0,
                background: 'radial-gradient(ellipse 80% 70% at 50% 60%, rgba(46,196,182,0.06) 0%, transparent 70%)',
                borderRadius: 16, margin: '4px -4px', padding: '4px 0',
              }}>
                <div style={{ position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  {([
                    { letter: 'L', top: -10, left: -40, delay: '0s' },
                    { letter: 'E', top: -20, right: -20, delay: '0.3s' },
                    { letter: 'T', bottom: 10, left: -50, delay: '0.6s' },
                    { letter: 'R', bottom: -10, right: -35, delay: '0.9s' },
                  ] as { letter: string; top?: number; left?: number; right?: number; bottom?: number; delay: string }[]).map(({ letter, top, left, right, bottom, delay }) => (
                    <div key={letter} className="card-tiles-decoration" style={{
                      position: 'absolute', top, left, right, bottom,
                      width: 26, height: 26, borderRadius: 8,
                      display: 'flex', alignItems: 'center', justifyContent: 'center',
                      background: 'rgba(46,196,182,0.1)', border: '1px solid rgba(46,196,182,0.2)',
                      fontFamily: 'Righteous, cursive', fontSize: 12, color: '#2ec4b6',
                      opacity: 0.6, animation: 'float 3s ease-in-out infinite', animationDelay: delay,
                    }}>{letter}</div>
                  ))}
                  <img
                    src="/letri_happy.webp" alt="Letri"
                    className="card-mascot"
                    style={{
                      height: 'clamp(70px, 8vh, 110px)',
                      filter: 'drop-shadow(0 8px 24px rgba(46,196,182,0.3))',
                      animation: 'float 4s ease-in-out infinite', animationDelay: '1.5s',
                    }}
                    onError={e => { (e.target as HTMLImageElement).style.display = 'none' }}
                  />
                </div>
              </div>

              {/* Frase */}
              <p style={{
                fontSize: 12, color: 'rgba(238,240,248,0.55)',
                lineHeight: 1.4, fontStyle: 'italic',
                borderLeft: '2px solid rgba(46,196,182,0.3)',
                paddingLeft: 10, margin: '6px 0',
              }}>
                {getDailyMessage('individual')}
              </p>

              {/* Pills */}
              <div style={{ display: 'flex', gap: 5, flexWrap: 'wrap', marginBottom: 10 }}>
                {['⏱️ Clásico', '∞ Infinito', '🔍 Explorador'].map(label => (
                  <span key={label} style={{
                    padding: '3px 10px', borderRadius: 20,
                    fontSize: 11, fontWeight: 600,
                    background: 'rgba(46,196,182,0.08)', border: '1px solid rgba(46,196,182,0.18)',
                    color: 'rgba(238,240,248,0.7)',
                  }}>{label}</span>
                ))}
              </div>

              {/* Botones */}
              <div style={{ display: 'flex', gap: 8 }}>
                <button onClick={() => navigate('/solo')} style={{
                  flex: 1, padding: '11px 0',
                  background: 'linear-gradient(135deg, #2ec4b6, #1a9e93)',
                  border: 'none', borderRadius: 12,
                  fontFamily: 'Righteous, cursive', fontSize: 16, color: '#041a18',
                  cursor: 'pointer', boxShadow: '0 4px 18px rgba(46,196,182,0.4)',
                  transition: 'all 0.2s ease',
                }}>
                  Jugar →
                </button>
                <button onClick={() => setTutorialMode('individual')} style={{
                  width: 44, height: 44, flexShrink: 0,
                  background: 'rgba(255,255,255,0.05)', border: '1px solid rgba(255,255,255,0.1)',
                  borderRadius: 12, cursor: 'pointer',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  fontFamily: 'Righteous, cursive', fontSize: 16, color: 'var(--c-muted)',
                  transition: 'all 0.2s ease',
                }}>
                  ?
                </button>
              </div>
            </motion.div>

            {/* ── CARD MULTIJUGADOR ────────────────────────────────────────── */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5, delay: 0.2, ease: 'easeOut' }}
              className="game-card-large"
              style={{
                display: 'flex', flexDirection: 'column',
                padding: '16px 20px', gap: 0,
                position: 'relative', overflow: 'hidden',
                background: 'linear-gradient(150deg, rgba(6,214,160,0.07) 0%, rgba(14,14,36,0.9) 60%)',
                backdropFilter: 'blur(14px)',
                border: '1px solid rgba(255,255,255,0.07)',
                borderRadius: 20,
                boxShadow: '0 4px 20px rgba(0,0,0,0.4)',
                cursor: 'pointer',
                transition: 'all 0.25s cubic-bezier(0.34,1.56,0.64,1)',
              }}
              whileHover={{
                y: -3,
                borderColor: 'rgba(6,214,160,0.35)',
                boxShadow: '0 8px 28px rgba(0,0,0,0.5), 0 0 20px rgba(6,214,160,0.1)',
              }}
            >
              {/* Línea acento */}
              <div style={{
                position: 'absolute', top: 0, left: 0, right: 0, height: 2,
                background: 'linear-gradient(90deg, transparent, #06d6a0, transparent)',
              }} />

              {/* Header */}
              <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 6 }}>
                <div style={{
                  width: 40, height: 40, borderRadius: 12, flexShrink: 0,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  background: 'rgba(6,214,160,0.12)', border: '1px solid rgba(6,214,160,0.2)',
                }}>
                  <Users2 size={20} color="#06d6a0" />
                </div>
                <div>
                  <h3 style={{ fontFamily: 'Righteous, cursive', fontSize: 22, margin: 0, lineHeight: 1.2, color: 'var(--c-text)' }}>
                    Multijugador
                  </h3>
                  <p style={{ fontSize: 13, color: 'var(--c-muted)', margin: 0 }}>Compite en tiempo real</p>
                </div>
              </div>

              {/* Mascota con tiles */}
              <div style={{
                flex: 1,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                position: 'relative', minHeight: 0,
                background: 'radial-gradient(ellipse 80% 70% at 50% 60%, rgba(6,214,160,0.06) 0%, transparent 70%)',
                borderRadius: 16, margin: '4px -4px', padding: '4px 0',
              }}>
                <div style={{ position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  {([
                    { letter: 'M', top: -10, left: -40, delay: '0.2s' },
                    { letter: 'U', top: -20, right: -20, delay: '0.5s' },
                    { letter: 'L', bottom: 10, left: -50, delay: '0.8s' },
                    { letter: 'T', bottom: -10, right: -35, delay: '1.1s' },
                  ] as { letter: string; top?: number; left?: number; right?: number; bottom?: number; delay: string }[]).map(({ letter, top, left, right, bottom, delay }) => (
                    <div key={letter} className="card-tiles-decoration" style={{
                      position: 'absolute', top, left, right, bottom,
                      width: 26, height: 26, borderRadius: 8,
                      display: 'flex', alignItems: 'center', justifyContent: 'center',
                      background: 'rgba(6,214,160,0.1)', border: '1px solid rgba(6,214,160,0.2)',
                      fontFamily: 'Righteous, cursive', fontSize: 12, color: '#06d6a0',
                      opacity: 0.6, animation: 'float 3s ease-in-out infinite', animationDelay: delay,
                    }}>{letter}</div>
                  ))}
                  <img
                    src="/letri_happy.webp" alt="Letri"
                    className="card-mascot"
                    style={{
                      height: 'clamp(70px, 8vh, 110px)',
                      filter: 'drop-shadow(0 8px 24px rgba(6,214,160,0.3))',
                      animation: 'float 4s ease-in-out infinite', animationDelay: '0.8s',
                    }}
                    onError={e => { (e.target as HTMLImageElement).style.display = 'none' }}
                  />
                </div>
              </div>

              {/* Frase */}
              <p style={{
                fontSize: 12, color: 'rgba(238,240,248,0.55)',
                lineHeight: 1.4, fontStyle: 'italic',
                borderLeft: '2px solid rgba(6,214,160,0.3)',
                paddingLeft: 10, margin: '6px 0',
              }}>
                {getDailyMessage('multiplayer')}
              </p>

              {/* Pills */}
              <div style={{ display: 'flex', gap: 5, flexWrap: 'wrap', marginBottom: 6 }}>
                {['🔴 En vivo', '👥 Hasta 4 jugadores'].map(label => (
                  <span key={label} style={{
                    padding: '3px 10px', borderRadius: 20,
                    fontSize: 11, fontWeight: 600,
                    background: 'rgba(6,214,160,0.08)', border: '1px solid rgba(6,214,160,0.18)',
                    color: 'rgba(238,240,248,0.7)',
                  }}>{label}</span>
                ))}
              </div>

              {/* Contador partidas */}
              <div style={{
                padding: '8px 12px', borderRadius: 10, marginBottom: 10,
                background: used >= limit ? 'rgba(230,57,70,0.08)' : 'rgba(6,214,160,0.06)',
                border: `1px solid ${used >= limit ? 'rgba(230,57,70,0.2)' : 'rgba(6,214,160,0.15)'}`,
              }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 12, marginBottom: 4 }}>
                  <span style={{ color: 'var(--c-muted)' }}>Partidas hoy</span>
                  <span style={{ fontWeight: 700, color: used >= limit ? 'var(--c-pink)' : 'var(--c-green)' }}>
                    {used}/{limit}
                  </span>
                </div>
                <div style={{ height: 3, borderRadius: 2, background: 'rgba(255,255,255,0.06)' }}>
                  <div style={{
                    height: '100%', borderRadius: 2,
                    width: `${Math.min(100, (used / limit) * 100)}%`,
                    background: used >= limit ? 'var(--c-pink)' : 'var(--c-green)',
                    transition: 'width 0.5s ease',
                  }} />
                </div>
              </div>

              {/* Botones */}
              <div style={{ display: 'flex', gap: 8 }}>
                <button onClick={() => navigate(limitReached ? '/premium' : '/multiplayer')} style={{
                  flex: 1, padding: '11px 0',
                  background: 'linear-gradient(135deg, #06d6a0, #04a87e)',
                  border: 'none', borderRadius: 12,
                  fontFamily: 'Righteous, cursive', fontSize: 16, color: '#041a18',
                  cursor: 'pointer', boxShadow: '0 4px 18px rgba(6,214,160,0.4)',
                  transition: 'all 0.2s ease',
                }}>
                  {limitReached ? 'Ver Premium →' : 'Jugar →'}
                </button>
                <button onClick={() => setTutorialMode('multiplayer')} style={{
                  width: 44, height: 44, flexShrink: 0,
                  background: 'rgba(255,255,255,0.05)', border: '1px solid rgba(255,255,255,0.1)',
                  borderRadius: 12, cursor: 'pointer',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  fontFamily: 'Righteous, cursive', fontSize: 16, color: 'var(--c-muted)',
                  transition: 'all 0.2s ease',
                }}>
                  ?
                </button>
              </div>
            </motion.div>
          </div>

          {/* Fila 2: Reto Diario */}
          <motion.div
            initial={{ opacity: 0, y: 16 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.5, delay: 0.3, ease: 'easeOut' }}
            onMouseEnter={() => setDailyHovered(true)}
            onMouseLeave={() => setDailyHovered(false)}
            style={{
              position: 'relative', overflow: 'hidden',
              display: 'flex', flexDirection: 'row',
              alignItems: 'center', gap: 16,
              padding: '12px 20px',
              background: dailyHovered
                ? 'linear-gradient(135deg, rgba(255,159,28,0.1) 0%, rgba(14,14,36,0.95) 60%)'
                : 'linear-gradient(135deg, rgba(255,159,28,0.06) 0%, rgba(14,14,36,0.9) 65%)',
              border: `1px solid ${dailyHovered ? 'rgba(255,159,28,0.32)' : 'rgba(255,255,255,0.07)'}`,
              borderRadius: 20,
              transform: dailyHovered ? 'translateY(-2px)' : 'translateY(0)',
              transition: 'all 0.25s cubic-bezier(0.34,1.56,0.64,1)',
              boxShadow: dailyHovered
                ? '0 8px 28px rgba(0,0,0,0.5), 0 0 20px rgba(255,159,28,0.1)'
                : '0 4px 20px rgba(0,0,0,0.4)',
              cursor: 'pointer',
            }}
          >
            <div style={{
              position: 'absolute', top: 0, left: 0, right: 0, height: 2,
              background: 'linear-gradient(90deg, transparent, #ff9f1c, transparent)',
            }} />

            <div style={{
              width: 46, height: 46, borderRadius: 14, flexShrink: 0,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              background: 'rgba(255,159,28,0.12)', border: '1px solid rgba(255,159,28,0.25)',
            }}>
              <Trophy size={22} color="#ff9f1c" />
            </div>

            <div style={{ flex: 1, minWidth: 0 }}>
              <h3 style={{ fontFamily: 'Righteous, cursive', fontSize: 18, margin: '0 0 1px', color: 'var(--c-text)' }}>
                Reto Diario
              </h3>
              <p style={{ fontSize: 12, color: 'var(--c-muted)', margin: '0 0 2px' }}>
                Un tablero único para todos los jugadores del mundo
              </p>
              <MidnightCountdown />
            </div>

            <div style={{ display: 'flex', gap: 8, alignItems: 'center', flexShrink: 0 }}>
              <button
                onClick={e => { e.stopPropagation(); setTutorialMode('daily') }}
                title="¿Cómo se juega?"
                style={{
                  width: 36, height: 36,
                  background: 'rgba(255,255,255,0.05)', border: '1px solid rgba(255,255,255,0.1)',
                  borderRadius: 10, cursor: 'pointer',
                  display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 14,
                }}
              >
                ℹ️
              </button>
              <Link
                to="/daily"
                style={{
                  display: 'inline-flex', alignItems: 'center', gap: 6,
                  fontSize: 13, fontWeight: 700, color: '#041a18',
                  background: 'linear-gradient(135deg, #ff9f1c, #e8880a)',
                  borderRadius: 12, padding: '9px 16px',
                  textDecoration: 'none', boxShadow: '0 4px 18px rgba(255,159,28,0.4)',
                  whiteSpace: 'nowrap', transition: 'all 0.2s',
                }}
              >
                Jugar hoy <ChevronRight size={14} />
              </Link>
            </div>
          </motion.div>

          {/* Fila 3: Logros + Premium */}
          <div className="home-cards-bottom">

            {/* Card Logros */}
            <motion.div
              initial={{ opacity: 0, y: 14 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.4, delay: 0.38 }}
              onClick={() => navigate('/achievements')}
              style={{
                display: 'flex', alignItems: 'center', gap: 12,
                padding: '12px 16px', cursor: 'pointer',
                height: '100%',
                background: 'rgba(18,18,40,0.7)',
                border: '1px solid rgba(255,255,255,0.06)',
                borderRadius: 20, transition: 'all 0.25s ease',
              }}
              whileHover={{
                y: -2,
                borderColor: 'rgba(251,191,36,0.3)',
                boxShadow: '0 6px 24px rgba(0,0,0,0.4), 0 0 20px rgba(251,191,36,0.08)',
              }}
            >
              <div style={{
                width: 40, height: 40, borderRadius: 12, flexShrink: 0,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                background: 'rgba(251,191,36,0.12)', border: '1px solid rgba(251,191,36,0.2)',
                fontSize: 20,
              }}>
                ⭐
              </div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontFamily: 'Righteous, cursive', fontSize: 16, color: 'var(--c-text)' }}>Logros</div>
                <div style={{ fontSize: 12, color: 'var(--c-muted)', marginTop: 2, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                  {unlockedCount} desbloqueados · {totalAchievementPoints} pts
                </div>
              </div>
              <ChevronRight size={18} color="var(--c-muted)" style={{ flexShrink: 0 }} />
            </motion.div>

            {/* Card Premium */}
            <motion.div
              initial={{ opacity: 0, y: 14 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.4, delay: 0.44 }}
              onClick={() => navigate('/premium')}
              style={{
                display: 'flex', alignItems: 'center', gap: 12,
                padding: '12px 16px', cursor: 'pointer',
                height: '100%',
                background: isPremium
                  ? 'linear-gradient(135deg, rgba(251,191,36,0.08), rgba(255,159,28,0.05))'
                  : 'rgba(18,18,40,0.7)',
                border: `1px solid ${isPremium ? 'rgba(251,191,36,0.2)' : 'rgba(255,255,255,0.06)'}`,
                borderRadius: 20, transition: 'all 0.25s ease',
              }}
              whileHover={{ y: -2, boxShadow: '0 6px 24px rgba(0,0,0,0.4)' }}
            >
              <div style={{
                width: 40, height: 40, borderRadius: 12, flexShrink: 0,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                background: 'rgba(251,191,36,0.12)', border: '1px solid rgba(251,191,36,0.2)',
                fontSize: 20,
              }}>
                👑
              </div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontFamily: 'Righteous, cursive', fontSize: 16, color: isPremium ? '#fbbf24' : 'var(--c-text)' }}>
                  {isPremium ? 'Premium activo' : 'Hazte Premium'}
                </div>
                <div style={{ fontSize: 12, color: 'var(--c-muted)', marginTop: 2, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                  {isPremium
                    ? '✓ Sin anuncios · Ilimitado'
                    : 'Sin anuncios · Ilimitado · €4.99'}
                </div>
              </div>
              {isPremium
                ? <span style={{ fontSize: 13, color: '#fbbf24', fontWeight: 700, flexShrink: 0 }}>✓</span>
                : <ChevronRight size={18} color="var(--c-muted)" style={{ flexShrink: 0 }} />
              }
            </motion.div>

          </div>
        </div>
      </div>
    </>
  )
}
