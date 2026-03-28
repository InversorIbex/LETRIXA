import { useState, useMemo } from 'react'
import { Edit2, LogOut, Crown, ChevronRight, X } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { useAuthStore } from '../stores/authStore'
import { LANGUAGE_FLAGS, LANGUAGE_NAMES } from '../utils/constants'
import { AVATARS, DEFAULT_AVATAR, getAvatarUrl } from '../utils/avatars'
import { loadAchievements, getTotalPoints, ACH_LABELS } from '../services/achievementService'
import { loadDailyWordleState } from '../services/dailyChallengeService'
import { useNavigate, Link } from 'react-router-dom'
import { motion } from 'framer-motion'
import type { Language } from '../types/game'
import toast from 'react-hot-toast'

const languages: Language[] = ['es', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT']

const LEVEL_THRESHOLDS = [0, 50, 150, 300, 500, 750, 1000, 1500, 2000, 3000, 5000]

function getLevelInfo(pts: number) {
  let level = 1
  for (let i = 1; i < LEVEL_THRESHOLDS.length; i++) {
    if (pts >= LEVEL_THRESHOLDS[i]) level = i + 1
    else break
  }
  const cap = Math.min(level, LEVEL_THRESHOLDS.length - 1)
  const prevAt = LEVEL_THRESHOLDS[cap - 1] ?? 0
  const nextAt = LEVEL_THRESHOLDS[cap] ?? LEVEL_THRESHOLDS[LEVEL_THRESHOLDS.length - 1]
  const current = pts - prevAt
  const needed  = nextAt - prevAt
  return { level, current, needed, isMax: level >= LEVEL_THRESHOLDS.length }
}

function AvatarImg({ avatar, size = 64 }: { avatar: string; size?: number }) {
  const url = getAvatarUrl(avatar)
  if (url) {
    return (
      <img
        src={url} alt="avatar"
        style={{ width: size, height: size, objectFit: 'contain', display: 'block' }}
        onError={e => { (e.target as HTMLImageElement).style.display = 'none' }}
      />
    )
  }
  return <span style={{ fontSize: size * 0.55, lineHeight: 1 }}>{avatar}</span>
}

// ── Modal selector de avatar ──────────────────────────────────────────────────
function AvatarModal({ current, onSelect, onClose }: {
  current: string
  onSelect: (filename: string) => void
  onClose: () => void
}) {
  return (
    <div style={{
      position: 'fixed', inset: 0, zIndex: 300,
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      padding: 16,
    }}>
      <div
        style={{ position: 'absolute', inset: 0, background: 'rgba(0,0,0,0.75)', backdropFilter: 'blur(6px)' }}
        onClick={onClose}
      />
      <motion.div
        initial={{ opacity: 0, scale: 0.9 }}
        animate={{ opacity: 1, scale: 1 }}
        style={{
          position: 'relative', zIndex: 1,
          background: 'rgba(14,14,32,0.98)',
          border: '1px solid rgba(255,255,255,0.1)',
          borderRadius: 24, padding: 24,
          width: '100%', maxWidth: 420,
          boxShadow: '0 24px 64px rgba(0,0,0,0.7)',
        }}
      >
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
          <h3 style={{ fontFamily: 'Righteous, cursive', fontSize: 18, margin: 0, color: 'var(--c-text)' }}>
            Elige tu avatar
          </h3>
          <button onClick={onClose} style={{ background: 'none', border: 'none', color: 'var(--c-muted)', cursor: 'pointer', padding: 4 }}>
            <X size={18} />
          </button>
        </div>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(5, 1fr)', gap: 10 }}>
          {AVATARS.map(filename => {
            const selected = current === filename
            return (
              <button
                key={filename}
                onClick={() => { onSelect(filename); onClose() }}
                style={{
                  width: '100%', aspectRatio: '1',
                  borderRadius: 16, padding: 5,
                  border: `2px solid ${selected ? 'var(--c-cyan)' : 'rgba(255,255,255,0.08)'}`,
                  background: selected ? 'rgba(46,196,182,0.14)' : 'rgba(255,255,255,0.03)',
                  cursor: 'pointer', overflow: 'hidden',
                  boxShadow: selected ? '0 0 16px rgba(46,196,182,0.3)' : 'none',
                  transition: 'all 0.15s ease',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                }}
              >
                <img
                  src={`/avatars/${filename}`} alt={filename}
                  style={{ width: '100%', height: '100%', objectFit: 'contain' }}
                />
              </button>
            )
          })}
        </div>
      </motion.div>
    </div>
  )
}

// ── Componente principal ──────────────────────────────────────────────────────
export default function Profile() {
  const { player, setPlayer, updatePlayer, logout } = useAuthStore()
  const navigate = useNavigate()
  const [editing, setEditing]         = useState(!player?.name)
  const [showAvatarModal, setShowAvatarModal] = useState(false)
  const [name, setName]               = useState(player?.name || '')
  const [lang, setLang]               = useState<Language>((player?.language as Language) || 'es')
  const [showDanger, setShowDanger]   = useState(false)

  // Stats computed from local services
  const achievements = useMemo(() => loadAchievements(), [])
  const totalPts     = useMemo(() => getTotalPoints(), [])
  const dailyState   = useMemo(() => loadDailyWordleState(), [])
  const levelInfo    = useMemo(() => getLevelInfo(totalPts), [totalPts])

  const totalUnlocked    = achievements.filter(a => a.isUnlocked).length
  const recentAchievements = useMemo(() =>
    achievements.filter(a => a.isUnlocked).slice(-3).reverse(),
    [achievements]
  )

  const dailyStreak  = dailyState?.streak ?? 0
  const dailyPlayed  = dailyState?.totalPlayed ?? 0

  const handleSave = () => {
    if (name.trim().length < 2) { toast.error('El nombre debe tener al menos 2 caracteres'); return }
    setPlayer({
      id: player?.id || `player_${Date.now()}`,
      name: name.trim(),
      avatar: player?.avatar || DEFAULT_AVATAR,
      language: lang,
      isPremium: player?.isPremium || false,
      level: player?.level || 1,
      totalPoints: player?.totalPoints || 0,
      wins: player?.wins || 0,
      gamesPlayed: player?.gamesPlayed || 0,
    })
    setEditing(false)
    toast.success('Perfil guardado')
  }

  const handleSelectAvatar = (filename: string) => {
    updatePlayer({ avatar: filename })
    toast.success('Avatar actualizado')
  }

  const handleLogout = async () => {
    await logout()
    toast.success('Sesión cerrada')
    navigate('/')
  }

  // ── Vista edición ─────────────────────────────────────────────────────────
  if (!player || editing) {
    return (
      <div style={{ maxWidth: 480, margin: '0 auto', padding: '32px 16px', display: 'flex', flexDirection: 'column', gap: 24 }}>
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 26, textAlign: 'center', margin: 0,
          background: 'linear-gradient(135deg, var(--c-text), var(--c-cyan))',
          WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent', backgroundClip: 'text' }}>
          {player ? 'Editar perfil' : 'Configura tu perfil'}
        </h1>

        {/* Nombre */}
        <div>
          <p style={{ fontSize: 12, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase', marginBottom: 8 }}>Tu nombre</p>
          <input
            value={name} onChange={e => setName(e.target.value)}
            placeholder="Ej: Manu" maxLength={20}
            style={{ width: '100%', boxSizing: 'border-box', background: 'rgba(30,30,65,0.6)',
              border: '1px solid rgba(255,255,255,0.1)', borderRadius: 12, padding: '12px 16px',
              color: 'var(--c-text)', fontSize: 15, outline: 'none' }}
            onFocus={e => { e.target.style.borderColor = 'rgba(46,196,182,0.5)' }}
            onBlur={e => { e.target.style.borderColor = 'rgba(255,255,255,0.1)' }}
          />
        </div>

        {/* Avatar */}
        <div>
          <p style={{ fontSize: 12, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase', marginBottom: 8 }}>Avatar</p>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(5, 1fr)', gap: 10 }}>
            {AVATARS.map(filename => {
              const sel = (player?.avatar || DEFAULT_AVATAR) === filename
              return (
                <button key={filename} onClick={() => handleSelectAvatar(filename)} style={{
                  width: '100%', aspectRatio: '1', borderRadius: 16, padding: 6,
                  border: `2px solid ${sel ? 'var(--c-cyan)' : 'rgba(255,255,255,0.08)'}`,
                  background: sel ? 'rgba(46,196,182,0.12)' : 'rgba(255,255,255,0.03)',
                  cursor: 'pointer', overflow: 'hidden',
                  boxShadow: sel ? '0 0 16px rgba(46,196,182,0.3)' : 'none',
                  transition: 'all 0.2s ease',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                }}>
                  <img src={`/avatars/${filename}`} alt={filename}
                    style={{ width: '100%', height: '100%', objectFit: 'contain' }} />
                </button>
              )
            })}
          </div>
        </div>

        {/* Idioma */}
        <div>
          <p style={{ fontSize: 12, color: 'var(--c-muted)', fontWeight: 700, letterSpacing: '1px', textTransform: 'uppercase', marginBottom: 8 }}>Idioma preferido</p>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
            {languages.map(l => {
              const active = lang === l
              return (
                <button key={l} onClick={() => setLang(l)} style={{
                  display: 'flex', alignItems: 'center', gap: 6,
                  padding: '7px 12px', borderRadius: 12,
                  border: `1px solid ${active ? 'rgba(46,196,182,0.5)' : 'rgba(255,255,255,0.08)'}`,
                  background: active ? 'rgba(46,196,182,0.1)' : 'rgba(18,18,40,0.7)',
                  color: active ? 'var(--c-cyan)' : 'var(--c-muted)',
                  fontSize: 13, fontWeight: active ? 700 : 500, cursor: 'pointer', transition: 'all 0.2s',
                }}>
                  <span>{LANGUAGE_FLAGS[l]}</span>
                  <span>{LANGUAGE_NAMES[l]}</span>
                </button>
              )
            })}
          </div>
        </div>

        <Button size="lg" onClick={handleSave} style={{ width: '100%' }}>Guardar</Button>
        {player && <Button variant="ghost" onClick={() => setEditing(false)}>Cancelar</Button>}
      </div>
    )
  }

  const playerLang = player.language as Language

  // ── Vista perfil ──────────────────────────────────────────────────────────
  return (
    <div style={{
      minHeight: 'calc(100dvh - 64px)',
      display: 'grid',
      gridTemplateColumns: '320px 1fr',
    }}>

      {/* ── SIDEBAR IZQUIERDA ─────────────────────────────── */}
      <div style={{
        padding: '40px 32px',
        borderRight: '1px solid rgba(255,255,255,0.05)',
        display: 'flex',
        flexDirection: 'column',
        gap: 20,
      }}>

        {/* HERO: avatar + nombre + badges */}
        <motion.div initial={{ opacity: 0, y: -10 }} animate={{ opacity: 1, y: 0 }}
          style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 14, textAlign: 'center' }}>

          <button
            onClick={() => setShowAvatarModal(true)}
            style={{ background: 'none', border: 'none', cursor: 'pointer', padding: 0, position: 'relative', flexShrink: 0 }}
            title="Cambiar avatar"
          >
            <div style={{ width: 96, height: 96, borderRadius: 24,
              border: '2px solid rgba(46,196,182,0.45)',
              overflow: 'hidden', background: 'rgba(255,255,255,0.04)',
              boxShadow: '0 0 32px rgba(46,196,182,0.2)',
              display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <AvatarImg avatar={player.avatar} size={96} />
            </div>
            <div style={{ position: 'absolute', bottom: 0, right: 0,
              width: 26, height: 26, borderRadius: '50%',
              background: 'var(--c-cyan)', display: 'flex', alignItems: 'center', justifyContent: 'center',
              boxShadow: '0 2px 8px rgba(0,0,0,0.5)' }}>
              <Edit2 size={13} color="#041a18" />
            </div>
          </button>

          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8, justifyContent: 'center', marginBottom: 4 }}>
              <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 22, color: 'var(--c-text)', margin: 0 }}>
                {player.name}
              </h1>
              {player.isPremium && <Crown size={16} color="#ffd700" />}
              <button onClick={() => setEditing(true)} style={{ background: 'none', border: 'none', color: 'var(--c-muted)', cursor: 'pointer', padding: 2 }}>
                <Edit2 size={13} />
              </button>
            </div>
            <p style={{ fontSize: 13, color: 'var(--c-muted)', margin: '0 0 8px' }}>
              {LANGUAGE_FLAGS[playerLang]} {LANGUAGE_NAMES[playerLang]}
            </p>
            <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap', justifyContent: 'center' }}>
              <span style={{ fontSize: 12, fontWeight: 700, padding: '3px 10px', borderRadius: 20,
                background: 'rgba(167,139,250,0.12)', border: '1px solid rgba(167,139,250,0.25)',
                color: 'var(--c-purple)' }}>
                ⚡ Nivel {levelInfo.level}
              </span>
              {player.isPremium && (
                <span style={{ fontSize: 12, fontWeight: 700, padding: '3px 10px', borderRadius: 20,
                  background: 'rgba(255,215,0,0.1)', border: '1px solid rgba(255,215,0,0.3)',
                  color: '#ffd700' }}>
                  ✦ Premium
                </span>
              )}
            </div>
          </div>
        </motion.div>

        {/* BARRA XP */}
        <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.08 }}
          style={{ padding: '14px 18px', background: 'rgba(18,18,40,0.8)',
            border: '1px solid rgba(255,255,255,0.07)', borderRadius: 16 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 8, fontSize: 12 }}>
            <span style={{ color: 'var(--c-muted)', fontWeight: 700 }}>
              {levelInfo.isMax ? '¡Nivel máximo!' : `Nv ${levelInfo.level} → ${levelInfo.level + 1}`}
            </span>
            <span style={{ color: 'var(--c-text)', fontWeight: 700 }}>{totalPts} pts</span>
          </div>
          <div style={{ height: 8, borderRadius: 4, background: 'rgba(255,255,255,0.06)', overflow: 'hidden' }}>
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: levelInfo.isMax ? '100%' : `${Math.min(100, (levelInfo.current / levelInfo.needed) * 100)}%` }}
              transition={{ duration: 1.2, ease: 'easeOut', delay: 0.2 }}
              style={{ height: '100%', borderRadius: 4, background: 'linear-gradient(90deg, var(--c-cyan), var(--c-purple))' }}
            />
          </div>
          {!levelInfo.isMax && (
            <div style={{ fontSize: 11, color: 'var(--c-muted)', marginTop: 5, textAlign: 'right' }}>
              {levelInfo.current} / {levelInfo.needed} pts
            </div>
          )}
        </motion.div>

        {/* STATS GRID 3x2 */}
        <motion.div initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.12 }}
          style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 8 }}>
          {[
            { icon: '⭐', label: 'Pts',      value: totalPts,           color: 'var(--c-gold)'   },
            { icon: '🏅', label: 'Logros',   value: `${totalUnlocked}`, color: 'var(--c-cyan)'   },
            { icon: '🔥', label: 'Racha',    value: dailyStreak,        color: '#ff9f1c'         },
            { icon: '🎮', label: 'Partidas', value: player.gamesPlayed, color: 'var(--c-blue)'   },
            { icon: '🏆', label: 'Victorias',value: player.wins,        color: 'var(--c-green)'  },
            { icon: '📅', label: 'Retos',    value: dailyPlayed,        color: 'var(--c-purple)' },
          ].map(({ icon, label, value, color }, idx) => (
            <motion.div key={label}
              initial={{ opacity: 0, scale: 0.9 }} animate={{ opacity: 1, scale: 1 }}
              transition={{ delay: 0.14 + idx * 0.04 }}
              style={{ padding: '12px 8px', borderRadius: 12, textAlign: 'center',
                background: 'rgba(18,18,40,0.75)', border: '1px solid rgba(255,255,255,0.07)' }}>
              <div style={{ fontSize: 16, marginBottom: 3 }}>{icon}</div>
              <div style={{ fontFamily: 'Righteous, cursive', fontSize: 20, color, lineHeight: 1 }}>{value}</div>
              <div style={{ fontSize: 10, color: 'var(--c-muted)', marginTop: 2 }}>{label}</div>
            </motion.div>
          ))}
        </motion.div>

        {/* Spacer */}
        <div style={{ flex: 1 }} />

        {/* ZONA DE PELIGRO */}
        <div style={{ borderRadius: 14, border: '1px solid rgba(255,255,255,0.06)', overflow: 'hidden' }}>
          <button
            onClick={() => setShowDanger(v => !v)}
            style={{ width: '100%', background: 'rgba(18,18,40,0.6)', border: 'none', cursor: 'pointer',
              padding: '12px 16px', display: 'flex', justifyContent: 'space-between', alignItems: 'center',
              color: 'var(--c-muted)', fontSize: 13, fontWeight: 600 }}
          >
            Zona de peligro
            <ChevronRight size={14} style={{ transform: showDanger ? 'rotate(90deg)' : 'none', transition: 'transform 0.2s' }} />
          </button>
          {showDanger && (
            <div style={{ padding: '12px 16px', borderTop: '1px solid rgba(255,255,255,0.05)', background: 'rgba(10,10,24,0.6)' }}>
              <Button
                variant="ghost"
                onClick={handleLogout}
                style={{ display: 'flex', alignItems: 'center', gap: 8, color: 'rgba(230,57,70,0.7)', width: '100%' }}
              >
                <LogOut size={15} /> Cerrar sesión
              </Button>
            </div>
          )}
        </div>
      </div>

      {/* ── CONTENIDO PRINCIPAL ───────────────────────────── */}
      <div style={{ padding: '40px 48px', overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: 20 }}>

        {/* LOGROS RECIENTES */}
        {recentAchievements.length > 0 && (
          <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.2 }}
            style={{ padding: '20px 22px', background: 'rgba(18,18,40,0.75)',
              border: '1px solid rgba(255,255,255,0.07)', borderRadius: 18 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 14 }}>
              <p style={{ fontSize: 12, fontWeight: 700, color: 'var(--c-muted)', letterSpacing: '1.5px', textTransform: 'uppercase', margin: 0 }}>
                Logros recientes
              </p>
              <Link to="/achievements" style={{ fontSize: 12, color: 'var(--c-cyan)', textDecoration: 'none',
                display: 'flex', alignItems: 'center', gap: 3 }}>
                Ver todos <ChevronRight size={12} />
              </Link>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
              {recentAchievements.map(ach => {
                const label = ACH_LABELS[ach.id]
                return (
                  <div key={ach.id} style={{ display: 'flex', alignItems: 'center', gap: 14,
                    padding: '10px 14px', borderRadius: 12,
                    background: 'linear-gradient(135deg, rgba(251,191,36,0.07), rgba(46,196,182,0.04))',
                    border: '1px solid rgba(251,191,36,0.15)' }}>
                    <span style={{ fontSize: 24 }}>{ach.icon}</span>
                    <div style={{ flex: 1 }}>
                      <div style={{ fontSize: 14, fontWeight: 700, color: 'var(--c-text)' }}>{label?.title ?? ach.id}</div>
                      <div style={{ fontSize: 12, color: 'var(--c-gold)' }}>+{ach.points} pts</div>
                    </div>
                  </div>
                )
              })}
            </div>
          </motion.div>
        )}

        {/* BANNER PREMIUM */}
        {!player.isPremium && (
          <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.25 }}
            style={{ padding: '20px 22px', borderRadius: 18,
              background: 'linear-gradient(135deg, rgba(255,215,0,0.06), rgba(255,159,28,0.03))',
              border: '1px solid rgba(255,215,0,0.2)',
              display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div>
              <p style={{ fontWeight: 700, color: '#ffd700', margin: '0 0 4px', fontSize: 16 }}>¡Hazte Premium!</p>
              <p style={{ color: 'var(--c-muted)', fontSize: 13, margin: 0 }}>Multijugador ilimitado · Sin anuncios · Sincronización</p>
            </div>
            <Button onClick={() => navigate('/premium')}>
              <Crown size={14} /> Ver planes
            </Button>
          </motion.div>
        )}

        {/* INFO PARTIDAS */}
        <motion.div initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.3 }}
          style={{ padding: '20px 22px', background: 'rgba(18,18,40,0.75)',
            border: '1px solid rgba(255,255,255,0.07)', borderRadius: 18 }}>
          <p style={{ fontSize: 12, fontWeight: 700, color: 'var(--c-muted)', letterSpacing: '1.5px', textTransform: 'uppercase', margin: '0 0 14px' }}>
            Estadísticas detalladas
          </p>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 12 }}>
            {[
              { label: 'Puntos de logros', value: totalPts, color: 'var(--c-gold)' },
              { label: 'Logros desbloqueados', value: totalUnlocked, color: 'var(--c-cyan)' },
              { label: 'Racha diaria', value: `${dailyStreak} días`, color: '#ff9f1c' },
              { label: 'Retos completados', value: dailyPlayed, color: 'var(--c-purple)' },
              { label: 'Partidas jugadas', value: player.gamesPlayed, color: 'var(--c-blue)' },
              { label: 'Victorias', value: player.wins, color: 'var(--c-green)' },
            ].map(({ label, value, color }) => (
              <div key={label} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center',
                padding: '10px 14px', borderRadius: 10, background: 'rgba(255,255,255,0.02)',
                border: '1px solid rgba(255,255,255,0.05)' }}>
                <span style={{ fontSize: 13, color: 'var(--c-muted)' }}>{label}</span>
                <span style={{ fontFamily: 'Righteous, cursive', fontSize: 18, color }}>{value}</span>
              </div>
            ))}
          </div>
        </motion.div>
      </div>

      {/* Modal de avatar */}
      {showAvatarModal && (
        <AvatarModal
          current={player.avatar || DEFAULT_AVATAR}
          onSelect={handleSelectAvatar}
          onClose={() => setShowAvatarModal(false)}
        />
      )}
    </div>
  )
}
