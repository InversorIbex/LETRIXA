import { useEffect } from 'react'
import { Link } from 'react-router-dom'
import { motion } from 'framer-motion'
import { Swords, Users, Trophy, Star, Crown } from 'lucide-react'
import { useAuthStore } from '../stores/authStore'
import { Mascot } from '../components/mascot/Mascot'
import { useState } from 'react'
import { checkDailyLimit } from '../services/gameService'

export default function Home() {
  const { player, loadPlayer } = useAuthStore()
  const [dailyUsed, setDailyUsed] = useState(0)

  useEffect(() => {
    loadPlayer()
  }, [])

  useEffect(() => {
    if (player?.id) {
      checkDailyLimit(player.id).then(({ used }) => setDailyUsed(used))
    }
  }, [player?.id])

  const remaining = Math.max(0, 10 - dailyUsed)

  return (
    <div className="max-w-6xl mx-auto px-4 py-8">
      {/* Layout: two columns on desktop */}
      <div className="flex flex-col lg:flex-row gap-8">

        {/* LEFT COLUMN */}
        <div className="lg:w-2/5 flex flex-col items-center lg:items-start justify-center gap-4">
          <Mascot variant="happy" size="lg" className="mx-auto lg:mx-0" />
          <div className="text-center lg:text-left">
            <h1 className="font-display text-4xl font-bold text-brand-cyan mb-1">
              {player ? `¡Hola, ${player.name}!` : '¡Hola!'}
            </h1>
            <p className="text-brand-muted">Ejercita tu mente mientras juegas</p>
          </div>
          {player && (
            <div className="flex flex-col gap-2 w-full">
              <div className="flex items-center gap-2 bg-brand-card border border-white/6 rounded-xl px-4 py-3">
                <Star className="w-4 h-4 text-brand-gold" />
                <span className="text-sm text-brand-muted">Nivel</span>
                <span className="font-bold text-brand-text ml-auto">{player.level}</span>
              </div>
              {player.isPremium && (
                <div className="flex items-center gap-2 bg-brand-gold/10 border border-brand-gold/30 rounded-xl px-4 py-3">
                  <Crown className="w-4 h-4 text-brand-gold" />
                  <span className="text-sm font-bold text-brand-gold">PREMIUM activo</span>
                </div>
              )}
            </div>
          )}
        </div>

        {/* RIGHT COLUMN */}
        <div className="lg:w-3/5 flex flex-col gap-4">
          {/* Individual + Multiplayer row */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            {/* Individual */}
            <motion.div
              whileHover={{ y: -2 }}
              className="relative overflow-hidden rounded-2xl border border-brand-cyan/30 bg-gradient-to-br from-brand-cyan/20 to-brand-accent p-6 flex flex-col gap-3"
            >
              <Swords className="w-8 h-8 text-brand-cyan" />
              <div>
                <h2 className="font-bold text-lg text-brand-text">Individual</h2>
                <p className="text-brand-muted text-sm">Practica solo y mejora tus habilidades</p>
              </div>
              <Link
                to="/solo"
                className="mt-auto inline-flex items-center justify-center px-4 py-2 bg-brand-cyan text-black rounded-xl font-bold text-sm hover:bg-teal-400 transition-colors"
              >
                Jugar
              </Link>
            </motion.div>

            {/* Multiplayer */}
            <motion.div
              whileHover={{ y: -2 }}
              className="relative overflow-hidden rounded-2xl border border-green-500/30 bg-gradient-to-br from-green-500/20 to-brand-accent p-6 flex flex-col gap-3"
            >
              <Users className="w-8 h-8 text-green-400" />
              <div>
                <h2 className="font-bold text-lg text-brand-text">Multijugador</h2>
                <p className="text-brand-muted text-sm">Compite con otros jugadores</p>
              </div>
              {!player?.isPremium && (
                <p className="text-xs text-brand-muted">
                  {remaining}/10 partidas hoy
                </p>
              )}
              <Link
                to="/multiplayer"
                className="mt-auto inline-flex items-center justify-center px-4 py-2 bg-green-500 text-black rounded-xl font-bold text-sm hover:bg-green-400 transition-colors"
              >
                {remaining === 0 && !player?.isPremium ? 'Ver Premium' : 'Jugar'}
              </Link>
            </motion.div>
          </div>

          {/* Daily Challenge */}
          <motion.div
            whileHover={{ y: -2 }}
            className="relative overflow-hidden rounded-2xl border border-brand-amber/30 bg-gradient-to-br from-brand-amber/20 to-brand-pink/20 p-6 flex flex-col sm:flex-row gap-4 items-start sm:items-center"
          >
            <div className="flex-1">
              <Trophy className="w-8 h-8 text-brand-amber mb-2" />
              <h2 className="font-bold text-lg text-brand-text">Reto Diario</h2>
              <p className="text-brand-muted text-sm">Un nuevo reto cada día a medianoche</p>
            </div>
            <Link
              to="/daily"
              className="inline-flex items-center justify-center px-5 py-2.5 bg-brand-amber text-black rounded-xl font-bold hover:opacity-90 transition-opacity whitespace-nowrap"
            >
              Jugar hoy
            </Link>
          </motion.div>

          {/* Quick links */}
          <div className="flex gap-3">
            <Link to="/achievements" className="flex-1 flex items-center gap-2 bg-brand-card border border-white/6 rounded-xl px-4 py-3 hover:border-brand-cyan/30 transition-colors">
              <Star className="w-4 h-4 text-brand-gold" />
              <span className="text-sm font-semibold text-brand-text">Logros</span>
            </Link>
            <Link to="/premium" className="flex-1 flex items-center gap-2 bg-brand-card border border-white/6 rounded-xl px-4 py-3 hover:border-brand-gold/30 transition-colors">
              <Crown className="w-4 h-4 text-brand-gold" />
              <span className="text-sm font-semibold text-brand-text">Premium</span>
            </Link>
          </div>
        </div>
      </div>
    </div>
  )
}
