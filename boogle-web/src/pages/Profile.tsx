import { useState } from 'react'
import { Edit2, LogOut, Crown, BarChart2 } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { useAuth } from '../hooks/useAuth'
import { LANGUAGE_FLAGS, LANGUAGE_NAMES } from '../utils/constants'
import { useNavigate } from 'react-router-dom'
import type { Language } from '../types/game'
import toast from 'react-hot-toast'

const avatarOptions = ['🎮', '🦁', '🐯', '🦊', '🐺', '🦅', '🐉', '⚡', '🔥', '💎', '🌟', '🎯']
const languages: Language[] = ['es', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT']

export default function Profile() {
  const { player, setPlayer, logout } = useAuth()
  const navigate = useNavigate()
  const [editing, setEditing] = useState(!player?.name)
  const [name, setName] = useState(player?.name || '')
  const [avatar, setAvatar] = useState(player?.avatar || '🎮')
  const [lang, setLang] = useState<Language>((player?.language as Language) || 'es')

  const handleSave = () => {
    if (name.trim().length < 2) { toast.error('El nombre debe tener al menos 2 caracteres'); return }
    setPlayer({ id: player?.id || `player_${Date.now()}`, name: name.trim(), avatar, language: lang, isPremium: player?.isPremium || false, level: player?.level || 1, totalPoints: 0, wins: 0, gamesPlayed: 0 })
    setEditing(false)
    toast.success('Perfil guardado')
  }

  const handleLogout = async () => {
    await logout()
    toast.success('Sesión cerrada')
    navigate('/')
  }

  if (!player || editing) {
    return (
      <div className="max-w-md mx-auto px-4 py-8 flex flex-col gap-6">
        <h1 className="font-display text-2xl font-bold text-brand-text text-center">{player ? 'Editar perfil' : 'Configura tu perfil'}</h1>

        <div>
          <p className="text-brand-muted text-sm mb-2">Tu nombre</p>
          <input
            value={name}
            onChange={e => setName(e.target.value)}
            placeholder="Ej: Manu"
            className="w-full bg-brand-surface border border-white/10 rounded-xl px-4 py-3 text-brand-text focus:outline-none focus:border-brand-cyan"
            maxLength={20}
          />
        </div>

        <div>
          <p className="text-brand-muted text-sm mb-2">Avatar</p>
          <div className="grid grid-cols-6 gap-2">
            {avatarOptions.map(a => (
              <button key={a} onClick={() => setAvatar(a)} className={`text-2xl p-2 rounded-xl border-2 transition-all ${avatar === a ? 'border-brand-cyan bg-brand-cyan/10' : 'border-white/10 bg-brand-card hover:border-white/20'}`}>
                {a}
              </button>
            ))}
          </div>
        </div>

        <div>
          <p className="text-brand-muted text-sm mb-2">Idioma preferido</p>
          <div className="flex flex-wrap gap-2">
            {languages.map(l => (
              <button key={l} onClick={() => setLang(l)} className={`flex items-center gap-1.5 px-3 py-2 rounded-xl border text-sm font-semibold transition-all ${lang === l ? 'border-brand-cyan bg-brand-cyan/10 text-brand-cyan' : 'border-white/10 bg-brand-card text-brand-muted'}`}>
                {LANGUAGE_FLAGS[l]} <span className="hidden sm:inline">{LANGUAGE_NAMES[l]}</span>
              </button>
            ))}
          </div>
        </div>

        <Button size="lg" className="w-full" onClick={handleSave}>Guardar</Button>
        {player && <Button variant="ghost" onClick={() => setEditing(false)}>Cancelar</Button>}
      </div>
    )
  }

  return (
    <div className="max-w-md mx-auto px-4 py-8 flex flex-col gap-6">
      <div className="flex items-center gap-4">
        <span className="text-5xl">{player.avatar}</span>
        <div className="flex-1">
          <div className="flex items-center gap-2">
            <h1 className="font-display text-2xl font-bold text-brand-text">{player.name}</h1>
            {player.isPremium && <Crown className="w-5 h-5 text-brand-gold" />}
          </div>
          <p className="text-brand-muted text-sm">{LANGUAGE_FLAGS[player.language]} {LANGUAGE_NAMES[player.language]}</p>
        </div>
        <button onClick={() => setEditing(true)} className="text-brand-muted hover:text-brand-text">
          <Edit2 className="w-5 h-5" />
        </button>
      </div>

      {!player.isPremium && (
        <div className="bg-brand-gold/10 border border-brand-gold/30 rounded-2xl p-4 flex justify-between items-center">
          <div>
            <p className="font-bold text-brand-gold">¡Hazte Premium!</p>
            <p className="text-brand-muted text-sm">Desbloquea todas las funciones</p>
          </div>
          <Button size="sm" onClick={() => navigate('/premium')}>
            <Crown className="w-4 h-4" /> Ver
          </Button>
        </div>
      )}

      <div className="bg-brand-card border border-white/6 rounded-2xl p-4 flex flex-col gap-3">
        <p className="text-brand-muted text-sm font-semibold flex items-center gap-2"><BarChart2 className="w-4 h-4" /> Estadísticas</p>
        <div className="grid grid-cols-3 gap-3 text-center">
          <div><div className="font-display text-2xl font-bold text-brand-cyan">{player.gamesPlayed}</div><div className="text-brand-muted text-xs">Partidas</div></div>
          <div><div className="font-display text-2xl font-bold text-brand-text">{player.wins}</div><div className="text-brand-muted text-xs">Victorias</div></div>
          <div><div className="font-display text-2xl font-bold text-brand-text">{player.level}</div><div className="text-brand-muted text-xs">Nivel</div></div>
        </div>
      </div>

      <Button variant="ghost" onClick={handleLogout} className="flex items-center gap-2 text-red-400 hover:text-red-300">
        <LogOut className="w-4 h-4" /> Cerrar sesión
      </Button>
    </div>
  )
}
