// achievementService.ts — Port completo de achievement_service.dart

const STORAGE_KEY = 'letrixa_achievements'

export type AchievementCategory = 'words' | 'social' | 'dailyChallenge' | 'streaks'

export interface AchievementDef {
  id: string
  icon: string
  category: AchievementCategory
  titleKey: string
  descKey: string
  targetValue: number
  points: number
}

export interface AchievementProgress extends AchievementDef {
  currentValue: number
  isUnlocked: boolean
  unlockedAt?: string
}

// ── Títulos y descripciones (en español, fallback universal) ─────────────────
export const ACH_LABELS: Record<string, { title: string; desc: string }> = {
  first_word:           { title: '¡Primera Palabra!',       desc: 'Encuentra tu primera palabra' },
  word_collector_10:    { title: 'Coleccionista',            desc: 'Encuentra 10 palabras' },
  word_collector_50:    { title: 'Lector Ávido',             desc: 'Encuentra 50 palabras' },
  word_collector_100:   { title: 'Graduado',                 desc: 'Encuentra 100 palabras' },
  word_collector_250:   { title: 'Investigador',             desc: 'Encuentra 250 palabras' },
  word_collector_500:   { title: 'Colección Real',           desc: 'Encuentra 500 palabras' },
  word_collector_1000:  { title: 'Relámpago',                desc: 'Encuentra 1.000 palabras' },
  word_collector_2500:  { title: 'Superestrella',            desc: 'Encuentra 2.500 palabras' },
  word_collector_5000:  { title: 'Diamante',                 desc: 'Encuentra 5.000 palabras' },
  word_collector_7500:  { title: 'Leyenda',                  desc: 'Encuentra 7.500 palabras' },
  word_collector_10000: { title: 'Rey de Palabras',          desc: 'Encuentra 10.000 palabras' },
  long_word_6:          { title: 'Palabra Larga',            desc: 'Encuentra una palabra de 6+ letras' },
  long_words_10_6:      { title: 'Vocabulario Rico',         desc: '10 palabras de 6+ letras' },
  long_words_50_6:      { title: 'Erudito',                  desc: '50 palabras de 6+ letras' },
  long_word_7:          { title: 'Siete Letras',             desc: 'Encuentra una palabra de 7+ letras' },
  long_words_10_7:      { title: 'Maestro Verboso',          desc: '10 palabras de 7+ letras' },
  long_words_25_7:      { title: 'Gran Orador',              desc: '25 palabras de 7+ letras' },
  long_word_8:          { title: 'Octosílabo',               desc: 'Encuentra una palabra de 8+ letras' },
  long_words_5_8:       { title: 'Polísílabo',               desc: '5 palabras de 8+ letras' },
  long_words_10_8:      { title: 'Experto Lingüístico',      desc: '10 palabras de 8+ letras' },
  multiplayer_first:    { title: 'Primer Multijugador',      desc: 'Juega tu primera partida multijugador' },
  multiplayer_win:      { title: 'Primera Victoria',         desc: 'Gana una partida multijugador' },
  multiplayer_wins_5:   { title: 'Ganador Habitual',         desc: 'Gana 5 partidas multijugador' },
  multiplayer_wins_10:  { title: 'Campeón',                  desc: 'Gana 10 partidas multijugador' },
  multiplayer_wins_25:  { title: 'Maestro',                  desc: 'Gana 25 partidas multijugador' },
  multiplayer_wins_50:  { title: 'Rey del Tablero',          desc: 'Gana 50 partidas multijugador' },
  daily_first:          { title: 'Primer Reto',              desc: 'Completa tu primer reto diario' },
  daily_streak_3:       { title: 'Racha de 3 Días',          desc: '3 retos diarios seguidos' },
  daily_streak_7:       { title: 'Semana Perfecta',          desc: '7 retos diarios seguidos' },
  daily_streak_14:      { title: 'Dos Semanas',              desc: '14 retos diarios seguidos' },
  daily_streak_30:      { title: 'Mes Completo',             desc: '30 retos diarios seguidos' },
  daily_streak_60:      { title: 'Dos Meses',                desc: '60 retos diarios seguidos' },
  daily_streak_100:     { title: 'Centenario',               desc: '100 retos diarios seguidos' },
  daily_total_10:       { title: '10 Retos',                 desc: 'Completa 10 retos diarios' },
  daily_total_25:       { title: '25 Retos',                 desc: 'Completa 25 retos diarios' },
  daily_total_50:       { title: '50 Retos',                 desc: 'Completa 50 retos diarios' },
  daily_total_100:      { title: '100 Retos',                desc: 'Completa 100 retos diarios' },
}

// ── Definición completa de todos los logros ──────────────────────────────────
export const ALL_ACHIEVEMENTS: AchievementDef[] = [
  // Palabras encontradas
  { id: 'first_word',           icon: '🎯', category: 'words',          titleKey: 'first_word',           descKey: 'first_word',           targetValue: 1,     points: 10  },
  { id: 'word_collector_10',    icon: '📚', category: 'words',          titleKey: 'word_collector_10',    descKey: 'word_collector_10',    targetValue: 10,    points: 20  },
  { id: 'word_collector_50',    icon: '📖', category: 'words',          titleKey: 'word_collector_50',    descKey: 'word_collector_50',    targetValue: 50,    points: 50  },
  { id: 'word_collector_100',   icon: '🎓', category: 'words',          titleKey: 'word_collector_100',   descKey: 'word_collector_100',   targetValue: 100,   points: 100 },
  { id: 'word_collector_250',   icon: '🔍', category: 'words',          titleKey: 'word_collector_250',   descKey: 'word_collector_250',   targetValue: 250,   points: 150 },
  { id: 'word_collector_500',   icon: '👑', category: 'words',          titleKey: 'word_collector_500',   descKey: 'word_collector_500',   targetValue: 500,   points: 250 },
  { id: 'word_collector_1000',  icon: '⚡', category: 'words',          titleKey: 'word_collector_1000',  descKey: 'word_collector_1000',  targetValue: 1000,  points: 500 },
  { id: 'word_collector_2500',  icon: '🌟', category: 'words',          titleKey: 'word_collector_2500',  descKey: 'word_collector_2500',  targetValue: 2500,  points: 750 },
  { id: 'word_collector_5000',  icon: '💎', category: 'words',          titleKey: 'word_collector_5000',  descKey: 'word_collector_5000',  targetValue: 5000,  points: 1000 },
  { id: 'word_collector_7500',  icon: '🏆', category: 'words',          titleKey: 'word_collector_7500',  descKey: 'word_collector_7500',  targetValue: 7500,  points: 1500 },
  { id: 'word_collector_10000', icon: '👑', category: 'words',          titleKey: 'word_collector_10000', descKey: 'word_collector_10000', targetValue: 10000, points: 2000 },
  // Palabras largas 6+
  { id: 'long_word_6',          icon: '📏', category: 'words',          titleKey: 'long_word_6',          descKey: 'long_word_6',          targetValue: 1,  points: 30  },
  { id: 'long_words_10_6',      icon: '📐', category: 'words',          titleKey: 'long_words_10_6',      descKey: 'long_words_10_6',      targetValue: 10, points: 50  },
  { id: 'long_words_50_6',      icon: '📊', category: 'words',          titleKey: 'long_words_50_6',      descKey: 'long_words_50_6',      targetValue: 50, points: 100 },
  // Palabras largas 7+
  { id: 'long_word_7',          icon: '🎪', category: 'words',          titleKey: 'long_word_7',          descKey: 'long_word_7',          targetValue: 1,  points: 50  },
  { id: 'long_words_10_7',      icon: '🎭', category: 'words',          titleKey: 'long_words_10_7',      descKey: 'long_words_10_7',      targetValue: 10, points: 100 },
  { id: 'long_words_25_7',      icon: '🎨', category: 'words',          titleKey: 'long_words_25_7',      descKey: 'long_words_25_7',      targetValue: 25, points: 200 },
  // Palabras largas 8+
  { id: 'long_word_8',          icon: '🚀', category: 'words',          titleKey: 'long_word_8',          descKey: 'long_word_8',          targetValue: 1,  points: 100 },
  { id: 'long_words_5_8',       icon: '🛸', category: 'words',          titleKey: 'long_words_5_8',       descKey: 'long_words_5_8',       targetValue: 5,  points: 200 },
  { id: 'long_words_10_8',      icon: '🌠', category: 'words',          titleKey: 'long_words_10_8',      descKey: 'long_words_10_8',      targetValue: 10, points: 400 },
  // Multijugador
  { id: 'multiplayer_first',    icon: '👥', category: 'social',         titleKey: 'multiplayer_first',    descKey: 'multiplayer_first',    targetValue: 1,  points: 20  },
  { id: 'multiplayer_win',      icon: '🏅', category: 'social',         titleKey: 'multiplayer_win',      descKey: 'multiplayer_win',      targetValue: 1,  points: 30  },
  { id: 'multiplayer_wins_5',   icon: '🎖️', category: 'social',         titleKey: 'multiplayer_wins_5',   descKey: 'multiplayer_wins_5',   targetValue: 5,  points: 100 },
  { id: 'multiplayer_wins_10',  icon: '🏆', category: 'social',         titleKey: 'multiplayer_wins_10',  descKey: 'multiplayer_wins_10',  targetValue: 10, points: 200 },
  { id: 'multiplayer_wins_25',  icon: '🥇', category: 'social',         titleKey: 'multiplayer_wins_25',  descKey: 'multiplayer_wins_25',  targetValue: 25, points: 500 },
  { id: 'multiplayer_wins_50',  icon: '👑', category: 'social',         titleKey: 'multiplayer_wins_50',  descKey: 'multiplayer_wins_50',  targetValue: 50, points: 1000 },
  // Reto diario - total
  { id: 'daily_first',          icon: '📅', category: 'dailyChallenge', titleKey: 'daily_first',          descKey: 'daily_first',          targetValue: 1,   points: 15  },
  { id: 'daily_total_10',       icon: '📆', category: 'dailyChallenge', titleKey: 'daily_total_10',       descKey: 'daily_total_10',       targetValue: 10,  points: 100 },
  { id: 'daily_total_25',       icon: '🗓️', category: 'dailyChallenge', titleKey: 'daily_total_25',       descKey: 'daily_total_25',       targetValue: 25,  points: 250 },
  { id: 'daily_total_50',       icon: '📋', category: 'dailyChallenge', titleKey: 'daily_total_50',       descKey: 'daily_total_50',       targetValue: 50,  points: 500 },
  { id: 'daily_total_100',      icon: '📊', category: 'dailyChallenge', titleKey: 'daily_total_100',      descKey: 'daily_total_100',      targetValue: 100, points: 1000 },
  // Rachas diarias
  { id: 'daily_streak_3',       icon: '🔥', category: 'streaks',        titleKey: 'daily_streak_3',       descKey: 'daily_streak_3',       targetValue: 3,   points: 40  },
  { id: 'daily_streak_7',       icon: '🌟', category: 'streaks',        titleKey: 'daily_streak_7',       descKey: 'daily_streak_7',       targetValue: 7,   points: 100 },
  { id: 'daily_streak_14',      icon: '💫', category: 'streaks',        titleKey: 'daily_streak_14',      descKey: 'daily_streak_14',      targetValue: 14,  points: 200 },
  { id: 'daily_streak_30',      icon: '👑', category: 'streaks',        titleKey: 'daily_streak_30',      descKey: 'daily_streak_30',      targetValue: 30,  points: 500 },
  { id: 'daily_streak_60',      icon: '💎', category: 'streaks',        titleKey: 'daily_streak_60',      descKey: 'daily_streak_60',      targetValue: 60,  points: 1000 },
  { id: 'daily_streak_100',     icon: '🏆', category: 'streaks',        titleKey: 'daily_streak_100',     descKey: 'daily_streak_100',     targetValue: 100, points: 2000 },
]

// ── Persistencia ─────────────────────────────────────────────────────────────

type SavedProgress = Record<string, { currentValue: number; isUnlocked: boolean; unlockedAt?: string }>

function loadSaved(): SavedProgress {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    return raw ? JSON.parse(raw) : {}
  } catch {
    return {}
  }
}

function saveAll(data: SavedProgress): void {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(data))
}

/** Carga todos los logros con su progreso actual desde localStorage. */
export function loadAchievements(): AchievementProgress[] {
  const saved = loadSaved()
  return ALL_ACHIEVEMENTS.map(def => {
    const s = saved[def.id]
    return {
      ...def,
      currentValue: s?.currentValue ?? 0,
      isUnlocked:   s?.isUnlocked   ?? false,
      unlockedAt:   s?.unlockedAt,
    }
  })
}

/** Establece el progreso exacto de un logro y retorna los recién desbloqueados. */
export function setProgress(achievementId: string, value: number): AchievementProgress | null {
  const saved = loadSaved()
  const def = ALL_ACHIEVEMENTS.find(a => a.id === achievementId)
  if (!def) return null

  const existing = saved[achievementId]
  if (existing?.isUnlocked) return null   // ya estaba desbloqueado

  const newValue = Math.min(value, def.targetValue)
  const wasUnlocked = newValue >= def.targetValue

  saved[achievementId] = {
    currentValue: newValue,
    isUnlocked: wasUnlocked,
    unlockedAt: wasUnlocked ? new Date().toISOString() : existing?.unlockedAt,
  }
  saveAll(saved)

  if (wasUnlocked && !existing?.isUnlocked) {
    return { ...def, ...saved[achievementId] }
  }
  return null
}

/** Verifica y actualiza todos los logros. Retorna los recién desbloqueados. */
export function checkAndUpdateAll(stats: {
  totalWords: number
  longWords6: number
  longWords7: number
  longWords8: number
  multiplayerWins: number
  dailyTotal: number
  dailyStreak: number
}): AchievementProgress[] {
  const unlocked: AchievementProgress[] = []

  const check = (id: string, value: number) => {
    const result = setProgress(id, value)
    if (result) unlocked.push(result)
  }

  const { totalWords, longWords6, longWords7, longWords8, multiplayerWins, dailyTotal, dailyStreak } = stats

  // Palabras totales
  check('first_word',           totalWords >= 1 ? 1 : 0)
  check('word_collector_10',    Math.min(totalWords, 10))
  check('word_collector_50',    Math.min(totalWords, 50))
  check('word_collector_100',   Math.min(totalWords, 100))
  check('word_collector_250',   Math.min(totalWords, 250))
  check('word_collector_500',   Math.min(totalWords, 500))
  check('word_collector_1000',  Math.min(totalWords, 1000))
  check('word_collector_2500',  Math.min(totalWords, 2500))
  check('word_collector_5000',  Math.min(totalWords, 5000))
  check('word_collector_7500',  Math.min(totalWords, 7500))
  check('word_collector_10000', Math.min(totalWords, 10000))

  // Palabras largas
  check('long_word_6',    longWords6 >= 1 ? 1 : 0)
  check('long_words_10_6', Math.min(longWords6, 10))
  check('long_words_50_6', Math.min(longWords6, 50))
  check('long_word_7',    longWords7 >= 1 ? 1 : 0)
  check('long_words_10_7', Math.min(longWords7, 10))
  check('long_words_25_7', Math.min(longWords7, 25))
  check('long_word_8',    longWords8 >= 1 ? 1 : 0)
  check('long_words_5_8',  Math.min(longWords8, 5))
  check('long_words_10_8', Math.min(longWords8, 10))

  // Multijugador
  check('multiplayer_first',   multiplayerWins >= 1 ? 1 : 0)
  check('multiplayer_win',     multiplayerWins >= 1 ? 1 : 0)
  check('multiplayer_wins_5',  Math.min(multiplayerWins, 5))
  check('multiplayer_wins_10', Math.min(multiplayerWins, 10))
  check('multiplayer_wins_25', Math.min(multiplayerWins, 25))
  check('multiplayer_wins_50', Math.min(multiplayerWins, 50))

  // Reto diario - total
  check('daily_first',     dailyTotal >= 1 ? 1 : 0)
  check('daily_total_10',  Math.min(dailyTotal, 10))
  check('daily_total_25',  Math.min(dailyTotal, 25))
  check('daily_total_50',  Math.min(dailyTotal, 50))
  check('daily_total_100', Math.min(dailyTotal, 100))

  // Rachas
  check('daily_streak_3',   Math.min(dailyStreak, 3))
  check('daily_streak_7',   Math.min(dailyStreak, 7))
  check('daily_streak_14',  Math.min(dailyStreak, 14))
  check('daily_streak_30',  Math.min(dailyStreak, 30))
  check('daily_streak_60',  Math.min(dailyStreak, 60))
  check('daily_streak_100', Math.min(dailyStreak, 100))

  return unlocked
}

/** Puntos totales de logros desbloqueados. */
export function getTotalPoints(): number {
  return loadAchievements()
    .filter(a => a.isUnlocked)
    .reduce((sum, a) => sum + a.points, 0)
}

/** Stats de palabras guardadas en localStorage (usadas para logros). */
export function getWordStats(): { total: number; long6: number; long7: number; long8: number } {
  try {
    const raw = localStorage.getItem('letrixa_words_history')
    const words: string[] = raw ? JSON.parse(raw) : []
    return {
      total: words.length,
      long6: words.filter(w => w.length >= 6).length,
      long7: words.filter(w => w.length >= 7).length,
      long8: words.filter(w => w.length >= 8).length,
    }
  } catch {
    return { total: 0, long6: 0, long7: 0, long8: 0 }
  }
}

/** Guarda las palabras de una partida en el historial acumulado. */
export function saveWordsToHistory(words: string[]): void {
  try {
    const raw = localStorage.getItem('letrixa_words_history')
    const existing: string[] = raw ? JSON.parse(raw) : []
    const updated = [...existing, ...words]
    // Limitar a 50.000 palabras para no abusar de localStorage
    const trimmed = updated.slice(-50000)
    localStorage.setItem('letrixa_words_history', JSON.stringify(trimmed))
  } catch {
    // silencioso
  }
}
