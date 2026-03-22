import { Link, useLocation } from 'react-router-dom'
import { Crown, Menu, X } from 'lucide-react'
import { useState } from 'react'
import { useAuthStore } from '../../stores/authStore'
import { motion, AnimatePresence } from 'framer-motion'

export function Header() {
  const { player } = useAuthStore()
  const location = useLocation()
  const [menuOpen, setMenuOpen] = useState(false)

  const navLinks = [
    { to: '/', label: 'Inicio' },
    { to: '/achievements', label: 'Logros' },
    { to: '/profile', label: 'Perfil' },
  ]

  return (
    <header className="sticky top-0 z-40 bg-brand-bg/90 backdrop-blur-md border-b border-white/6">
      <div className="max-w-6xl mx-auto px-4 h-16 flex items-center justify-between">
        {/* Logo */}
        <Link to="/" className="flex items-center gap-2 shrink-0">
          <img src="/icono_launch.png" alt="LETRIXA" className="w-8 h-8 rounded-lg" onError={(e) => { (e.target as HTMLImageElement).style.display = 'none' }} />
          <span className="font-display text-xl font-bold text-brand-cyan">LETRIXA</span>
        </Link>

        {/* Desktop nav */}
        <nav className="hidden md:flex items-center gap-6">
          {navLinks.map(({ to, label }) => (
            <Link
              key={to}
              to={to}
              className={`text-sm font-semibold transition-colors ${location.pathname === to ? 'text-brand-cyan' : 'text-brand-muted hover:text-brand-text'}`}
            >
              {label}
            </Link>
          ))}
        </nav>

        {/* Right: player info */}
        <div className="flex items-center gap-3">
          {player ? (
            <Link to="/profile" className="flex items-center gap-2">
              <span className="text-xl">{player.avatar}</span>
              <span className="hidden sm:block text-sm font-semibold text-brand-text">{player.name}</span>
              {player.isPremium && <Crown className="w-4 h-4 text-brand-gold" />}
            </Link>
          ) : (
            <Link to="/premium" className="text-sm font-semibold text-brand-cyan border border-brand-cyan/30 rounded-lg px-3 py-1 hover:bg-brand-cyan/10 transition-colors">
              Premium
            </Link>
          )}
          {/* Mobile hamburger */}
          <button className="md:hidden text-brand-muted" onClick={() => setMenuOpen(v => !v)}>
            {menuOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
          </button>
        </div>
      </div>

      {/* Mobile menu */}
      <AnimatePresence>
        {menuOpen && (
          <motion.div
            initial={{ height: 0, opacity: 0 }}
            animate={{ height: 'auto', opacity: 1 }}
            exit={{ height: 0, opacity: 0 }}
            className="md:hidden border-t border-white/6 overflow-hidden"
          >
            <nav className="flex flex-col p-4 gap-3">
              {navLinks.map(({ to, label }) => (
                <Link
                  key={to}
                  to={to}
                  className="text-sm font-semibold text-brand-text py-2"
                  onClick={() => setMenuOpen(false)}
                >
                  {label}
                </Link>
              ))}
            </nav>
          </motion.div>
        )}
      </AnimatePresence>
    </header>
  )
}
