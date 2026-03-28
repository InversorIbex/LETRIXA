import { useState, useEffect } from 'react'
import { motion } from 'framer-motion'
import {
  loadAchievements,
  getTotalPoints,
  ALL_ACHIEVEMENTS,
  ACH_LABELS,
  type AchievementProgress,
  type AchievementCategory,
} from '../services/achievementService'
import { useT } from '../utils/i18n'

type Tab = AchievementCategory

const TABS: { id: Tab; labelKey: string }[] = [
  { id: 'words',          labelKey: 'ach_cat_words'   },
  { id: 'social',         labelKey: 'ach_cat_social'  },
  { id: 'dailyChallenge', labelKey: 'ach_cat_daily'   },
  { id: 'streaks',        labelKey: 'ach_cat_streaks' },
]

function AchievementCard({ ach, delay }: { ach: AchievementProgress; delay: number }) {
  const label = ACH_LABELS[ach.id]
  const pct = Math.min(100, (ach.currentValue / ach.targetValue) * 100)

  return (
    <motion.div
      initial={{ opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.3, delay }}
      style={{
        padding: '16px 20px',
        background: ach.isUnlocked
          ? 'linear-gradient(135deg, rgba(251,191,36,0.08), rgba(46,196,182,0.05))'
          : 'rgba(18,18,40,0.6)',
        border: `1px solid ${ach.isUnlocked ? 'rgba(251,191,36,0.25)' : 'rgba(255,255,255,0.06)'}`,
        borderRadius: 16,
        display: 'flex', alignItems: 'center', gap: 16,
        filter: ach.isUnlocked ? 'none' : 'grayscale(0.3)',
        transition: 'all 0.3s ease',
      }}
    >
      {/* Icono */}
      <div style={{
        width: 52, height: 52, borderRadius: 14, flexShrink: 0,
        display: 'flex', alignItems: 'center', justifyContent: 'center',
        fontSize: 26,
        background: ach.isUnlocked
          ? 'linear-gradient(135deg, rgba(251,191,36,0.2), rgba(255,159,28,0.1))'
          : 'rgba(255,255,255,0.04)',
        border: `1px solid ${ach.isUnlocked ? 'rgba(251,191,36,0.3)' : 'rgba(255,255,255,0.06)'}`,
        boxShadow: ach.isUnlocked ? '0 0 20px rgba(251,191,36,0.15)' : 'none',
      }}>
        {ach.isUnlocked ? ach.icon : '🔒'}
      </div>

      {/* Info */}
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontWeight: 800, fontSize: 14, marginBottom: 3,
                      color: ach.isUnlocked ? 'var(--c-text)' : 'var(--c-muted)' }}>
          {label?.title ?? ach.id}
        </div>
        <div style={{ fontSize: 12, color: 'var(--c-muted)', marginBottom: ach.isUnlocked ? 0 : 8 }}>
          {label?.desc ?? ''}
        </div>

        {!ach.isUnlocked && (
          <div>
            <div style={{ height: 4, borderRadius: 2, background: 'rgba(255,255,255,0.06)', overflow: 'hidden' }}>
              <div style={{
                height: '100%', borderRadius: 2,
                width: `${pct}%`,
                background: 'linear-gradient(90deg, var(--c-cyan), var(--c-purple))',
                transition: 'width 1s cubic-bezier(0.16,1,0.3,1)',
              }} />
            </div>
            <div style={{ fontSize: 11, color: 'var(--c-muted-2, rgba(238,240,248,0.25))', marginTop: 4 }}>
              {ach.currentValue.toLocaleString()} / {ach.targetValue.toLocaleString()}
            </div>
          </div>
        )}

        {ach.isUnlocked && (
          <div style={{ fontSize: 12, color: 'var(--c-gold)', fontWeight: 700 }}>
            ✓ Desbloqueado · +{ach.points} pts
          </div>
        )}
      </div>

      {/* Badge de puntos */}
      <div style={{
        flexShrink: 0, padding: '4px 10px', borderRadius: 20,
        background: ach.isUnlocked ? 'rgba(251,191,36,0.12)' : 'rgba(255,255,255,0.04)',
        border: `1px solid ${ach.isUnlocked ? 'rgba(251,191,36,0.25)' : 'rgba(255,255,255,0.06)'}`,
        fontSize: 13, fontWeight: 800,
        color: ach.isUnlocked ? 'var(--c-gold)' : 'var(--c-muted)',
      }}>
        {ach.points} pts
      </div>
    </motion.div>
  )
}

export default function Achievements() {
  const t = useT()
  const [activeTab, setActiveTab] = useState<Tab>('words')
  const [achievements, setAchievements] = useState<AchievementProgress[]>([])

  useEffect(() => {
    setAchievements(loadAchievements())
  }, [])

  const totalUnlocked = achievements.filter(a => a.isUnlocked).length
  const totalCount    = ALL_ACHIEVEMENTS.length
  const totalPts      = getTotalPoints()
  const inProgress    = achievements.filter(a => !a.isUnlocked && a.currentValue > 0).length
  const progressPct   = totalCount > 0 ? (totalUnlocked / totalCount) * 100 : 0

  const filtered = achievements
    .filter(a => a.category === activeTab)
    .sort((a, b) => {
      if (a.isUnlocked && !b.isUnlocked) return -1
      if (!a.isUnlocked && b.isUnlocked) return 1
      return 0
    })

  return (
    <div style={{
      height: 'calc(100dvh - 64px)',
      display: 'flex',
      flexDirection: 'column',
      padding: '28px 48px',
      gap: 20,
      overflow: 'hidden',
      boxSizing: 'border-box',
    }}>

      {/* Header + stats — fila superior fija */}
      <div style={{ flexShrink: 0 }}>
        <div style={{ display: 'flex', alignItems: 'baseline', gap: 16, marginBottom: 16 }}>
          <h1 style={{
            fontFamily: 'Righteous, cursive',
            fontSize: 'clamp(24px, 3vw, 36px)',
            margin: 0,
            background: 'linear-gradient(135deg, var(--c-text), var(--c-gold))',
            WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent', backgroundClip: 'text',
          }}>
            {t('achievements_title')}
          </h1>
          <p style={{ fontSize: 14, color: 'var(--c-muted)', margin: 0 }}>
            {t('achievements_unlocked_count', { count: totalUnlocked, total: totalCount })}
          </p>
        </div>

        {/* Stats 4 cols */}
        <motion.div
          initial={{ opacity: 0, y: 8 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.05 }}
          style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 12, marginBottom: 16 }}
        >
          {[
            { label: t('ach_total_pts'),      value: totalPts.toLocaleString(),       color: 'var(--c-gold)'   },
            { label: t('ach_unlocked_label'), value: `${totalUnlocked}/${totalCount}`, color: 'var(--c-cyan)'   },
            { label: t('ach_in_progress'),    value: String(inProgress),              color: 'var(--c-purple)' },
            { label: t('ach_global_progress'),value: `${progressPct.toFixed(1)}%`,    color: 'var(--c-green)'  },
          ].map(({ label, value, color }) => (
            <div key={label} style={{
              padding: '14px 16px', borderRadius: 14,
              background: 'rgba(18,18,40,0.7)',
              border: '1px solid rgba(255,255,255,0.07)',
              textAlign: 'center',
            }}>
              <div style={{ fontFamily: 'Righteous, cursive', fontSize: 22, color }}>{value}</div>
              <div style={{ fontSize: 11, color: 'var(--c-muted)', marginTop: 2, letterSpacing: '0.5px' }}>{label}</div>
            </div>
          ))}
        </motion.div>

        {/* Barra de progreso global */}
        <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.1 }}
          style={{ marginBottom: 16 }}>
          <div style={{ height: 5, borderRadius: 3, background: 'rgba(255,255,255,0.06)', overflow: 'hidden' }}>
            <motion.div
              initial={{ width: 0 }}
              animate={{ width: `${progressPct}%` }}
              transition={{ duration: 1.2, ease: 'easeOut', delay: 0.2 }}
              style={{ height: '100%', borderRadius: 3, background: 'linear-gradient(90deg, var(--c-cyan), var(--c-purple))' }}
            />
          </div>
        </motion.div>

        {/* Tabs */}
        <div style={{ display: 'flex', gap: 8, overflowX: 'auto', paddingBottom: 2 }}>
          {TABS.map(({ id, labelKey }) => {
            const active = activeTab === id
            return (
              <button
                key={id}
                onClick={() => setActiveTab(id)}
                style={{
                  padding: '8px 18px', borderRadius: 20, whiteSpace: 'nowrap',
                  border: `1px solid ${active ? 'rgba(46,196,182,0.5)' : 'rgba(255,255,255,0.08)'}`,
                  background: active ? 'rgba(46,196,182,0.1)' : 'transparent',
                  color: active ? 'var(--c-cyan)' : 'var(--c-muted)',
                  fontSize: 13, fontWeight: active ? 700 : 500,
                  cursor: 'pointer', transition: 'all 0.2s',
                }}
              >
                {t(labelKey)}
              </button>
            )
          })}
        </div>
      </div>

      {/* Grid de logros — 3 columnas, scroll interno */}
      <div style={{
        flex: 1,
        display: 'grid',
        gridTemplateColumns: 'repeat(3, 1fr)',
        gap: 14,
        alignContent: 'start',
        overflowY: 'auto',
        paddingRight: 4,
        paddingBottom: 8,
      }}>
        {filtered.length === 0 ? (
          <div style={{ gridColumn: '1 / -1', textAlign: 'center', padding: '48px 0', color: 'var(--c-muted)' }}>
            Sin logros en esta categoría
          </div>
        ) : (
          filtered.map((ach, i) => (
            <AchievementCard key={ach.id} ach={ach} delay={i * 0.03} />
          ))
        )}
      </div>
    </div>
  )
}
