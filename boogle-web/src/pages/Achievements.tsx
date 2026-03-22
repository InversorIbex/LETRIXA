import { useState } from 'react'
import { Star, Users, Calendar, Zap } from 'lucide-react'

const categories = [
  { id: 'words', label: 'Palabras', Icon: Star },
  { id: 'social', label: 'Social', Icon: Users },
  { id: 'dailyChallenge', label: 'Reto Diario', Icon: Calendar },
  { id: 'streaks', label: 'Rachas', Icon: Zap },
]

const sampleAchievements = [
  { id: 'first_word', category: 'words', title: '¡Primera Palabra!', desc: 'Encuentra tu primera palabra', targetValue: 1, currentValue: 0, isUnlocked: false, points: 10, icon: '⭐' },
  { id: 'word_10', category: 'words', title: 'Coleccionista', desc: 'Encuentra 10 palabras', targetValue: 10, currentValue: 0, isUnlocked: false, points: 20, icon: '📚' },
  { id: 'word_100', category: 'words', title: 'Experto', desc: 'Encuentra 100 palabras', targetValue: 100, currentValue: 0, isUnlocked: false, points: 50, icon: '🏆' },
  { id: 'multiplayer_1', category: 'social', title: 'Social', desc: 'Juega tu primera partida multijugador', targetValue: 1, currentValue: 0, isUnlocked: false, points: 15, icon: '👥' },
  { id: 'multiplayer_win', category: 'social', title: 'Campeón', desc: 'Gana una partida multijugador', targetValue: 1, currentValue: 0, isUnlocked: false, points: 30, icon: '🥇' },
  { id: 'daily_1', category: 'dailyChallenge', title: 'Primer Reto', desc: 'Completa tu primer reto diario', targetValue: 1, currentValue: 0, isUnlocked: false, points: 10, icon: '📅' },
  { id: 'streak_3', category: 'streaks', title: 'Racha de 3 días', desc: '3 retos diarios seguidos', targetValue: 3, currentValue: 0, isUnlocked: false, points: 25, icon: '🔥' },
  { id: 'streak_7', category: 'streaks', title: 'Semana perfecta', desc: '7 retos diarios seguidos', targetValue: 7, currentValue: 0, isUnlocked: false, points: 60, icon: '⚡' },
]

export default function Achievements() {
  const [activeCategory, setActiveCategory] = useState('words')
  const filtered = sampleAchievements.filter(a => a.category === activeCategory)
  const totalUnlocked = sampleAchievements.filter(a => a.isUnlocked).length

  return (
    <div className="max-w-2xl mx-auto px-4 py-8 flex flex-col gap-6">
      <div className="flex justify-between items-center">
        <h1 className="font-display text-3xl font-bold text-brand-text">Logros</h1>
        <div className="text-sm text-brand-muted">{totalUnlocked}/{sampleAchievements.length} desbloqueados</div>
      </div>

      {/* Progress bar */}
      <div className="h-2 bg-brand-surface rounded-full overflow-hidden">
        <div className="h-full bg-brand-cyan rounded-full transition-all" style={{ width: `${(totalUnlocked / sampleAchievements.length) * 100}%` }} />
      </div>

      {/* Category tabs */}
      <div className="flex gap-2 overflow-x-auto pb-1">
        {categories.map(({ id, label, Icon }) => (
          <button
            key={id}
            onClick={() => setActiveCategory(id)}
            className={`flex items-center gap-1.5 px-4 py-2 rounded-xl border whitespace-nowrap text-sm font-semibold transition-all ${activeCategory === id ? 'border-brand-cyan bg-brand-cyan/10 text-brand-cyan' : 'border-white/10 bg-brand-card text-brand-muted hover:border-white/20'}`}
          >
            <Icon className="w-4 h-4" />{label}
          </button>
        ))}
      </div>

      {/* Achievements grid */}
      <div className="flex flex-col gap-3">
        {filtered.map(a => (
          <div key={a.id} className={`bg-brand-card border rounded-2xl p-4 flex items-start gap-4 ${a.isUnlocked ? 'border-brand-gold/30' : 'border-white/6'}`}>
            <div className={`text-3xl ${!a.isUnlocked && 'opacity-40'}`}>{a.isUnlocked ? a.icon : '🔒'}</div>
            <div className="flex-1 min-w-0">
              <div className="flex justify-between items-start gap-2">
                <p className={`font-bold text-sm ${a.isUnlocked ? 'text-brand-text' : 'text-brand-muted'}`}>{a.title}</p>
                <span className="text-brand-gold text-xs font-bold shrink-0">+{a.points} pts</span>
              </div>
              <p className="text-brand-muted text-xs mt-0.5">{a.desc}</p>
              {!a.isUnlocked && (
                <div className="mt-2">
                  <div className="h-1.5 bg-brand-surface rounded-full overflow-hidden">
                    <div className="h-full bg-brand-cyan/40 rounded-full" style={{ width: `${(a.currentValue / a.targetValue) * 100}%` }} />
                  </div>
                  <p className="text-brand-muted text-xs mt-1">{a.currentValue}/{a.targetValue}</p>
                </div>
              )}
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}
