'use client'

import { useEffect, useState } from 'react'
import { Trophy, Globe, Calendar } from 'lucide-react'
import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL || '',
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || ''
)

interface Player {
  id: string
  name: string
  avatar: string
  total_points: number
  wins: number
  country?: string
}

export default function RankingsPage() {
  const [players, setPlayers] = useState<Player[]>([])
  const [weeklyPlayers, setWeeklyPlayers] = useState<Player[]>([])
  const [loading, setLoading] = useState(true)
  const [view, setView] = useState<'global' | 'weekly'>('global')

  useEffect(() => {
    loadRankings()
  }, [])

  const loadRankings = async () => {
    try {
      // Ranking global
      const { data: globalData } = await supabase
        .from('profiles')
        .select('*')
        .order('total_points', { ascending: false })
        .limit(100)

      if (globalData) {
        setPlayers(globalData as Player[])
      }

      // Ranking semanal (últimos 7 días)
      const weekAgo = new Date()
      weekAgo.setDate(weekAgo.getDate() - 7)

      const { data: weeklyData } = await supabase
        .from('game_results')
        .select('player_id, points, profiles(*)')
        .gte('created_at', weekAgo.toISOString())

      if (weeklyData) {
        // Agrupar por jugador y sumar puntos
        const weeklyMap = new Map<string, { player: Player; points: number }>()
        
        weeklyData.forEach((result: any) => {
          const playerId = result.player_id
          const points = result.points || 0
          
          if (weeklyMap.has(playerId)) {
            weeklyMap.get(playerId)!.points += points
          } else {
            weeklyMap.set(playerId, {
              player: result.profiles,
              points: points,
            })
          }
        })

        const weekly = Array.from(weeklyMap.values())
          .map(item => ({
            ...item.player,
            weekly_points: item.points,
          }))
          .sort((a, b) => (b.weekly_points || 0) - (a.weekly_points || 0))
          .slice(0, 100) as Player[]

        setWeeklyPlayers(weekly)
      }
    } catch (error) {
      console.error('Error loading rankings:', error)
    } finally {
      setLoading(false)
    }
  }

  const displayPlayers = view === 'global' ? players : weeklyPlayers

  return (
    <div className="min-h-screen bg-gradient-to-br from-primary via-secondary to-accent">
      <div className="container mx-auto px-4 py-12">
        <h1 className="text-5xl font-bold text-white text-center mb-8">
          Rankings
        </h1>

        {/* Toggle View */}
        <div className="flex justify-center gap-4 mb-8">
          <button
            onClick={() => setView('global')}
            className={`px-6 py-3 rounded-lg font-bold transition ${
              view === 'global'
                ? 'bg-white text-primary'
                : 'bg-white/20 text-white hover:bg-white/30'
            }`}
          >
            <Globe className="inline mr-2" />
            Global
          </button>
          <button
            onClick={() => setView('weekly')}
            className={`px-6 py-3 rounded-lg font-bold transition ${
              view === 'weekly'
                ? 'bg-white text-primary'
                : 'bg-white/20 text-white hover:bg-white/30'
            }`}
          >
            <Calendar className="inline mr-2" />
            Semanal
          </button>
        </div>

        {loading ? (
          <div className="text-center text-white">
            <p>Cargando rankings...</p>
          </div>
        ) : (
          <div className="max-w-4xl mx-auto">
            {displayPlayers.map((player, index) => (
              <div
                key={player.id}
                className={`bg-white/10 backdrop-blur rounded-lg p-6 mb-4 flex items-center ${
                  index < 3 ? 'border-2 border-yellow-400' : ''
                }`}
              >
                <div className="flex items-center gap-4 flex-1">
                  <div className="text-3xl font-bold text-white w-12">
                    {index === 0 ? '🥇' : index === 1 ? '🥈' : index === 2 ? '🥉' : `#${index + 1}`}
                  </div>
                  <div className="text-4xl">{player.avatar}</div>
                  <div className="flex-1">
                    <h3 className="text-xl font-bold text-white">{player.name}</h3>
                    {player.country && (
                      <p className="text-white/60 text-sm">{player.country}</p>
                    )}
                  </div>
                  <div className="text-right">
                    <div className="text-2xl font-bold text-white">
                      {view === 'global' ? player.total_points : (player as any).weekly_points || 0}
                    </div>
                    <div className="text-white/60 text-sm">puntos</div>
                    {view === 'global' && (
                      <div className="text-white/60 text-sm mt-1">
                        {player.wins} victorias
                      </div>
                    )}
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}






