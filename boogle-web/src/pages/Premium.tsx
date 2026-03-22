import { useState } from 'react'
import { motion, AnimatePresence } from 'framer-motion'
import { Cloud, Gamepad2, BanIcon, RefreshCw, Crown, ArrowLeft } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { Mascot } from '../components/mascot/Mascot'
import { useAuth } from '../hooks/useAuth'

type PremiumView = 'home' | 'email_input' | 'otp_input' | 'active'

const benefits = [
  { Icon: Cloud, title: 'Sincronización en la nube', desc: 'Guarda tu progreso en todos tus dispositivos' },
  { Icon: Gamepad2, title: 'Multijugador ilimitado', desc: 'Sin límite de partidas diarias' },
  { Icon: BanIcon, title: 'Sin anuncios', desc: 'Experiencia completamente limpia' },
  { Icon: RefreshCw, title: 'Restaura tu progreso', desc: 'Recupera tus stats al reinstalar' },
]

export default function Premium() {
  const [view, setView] = useState<PremiumView>('home')
  const [email, setEmail] = useState('')
  const [otp, setOtp] = useState(['', '', '', '', '', ''])
  const [promoCode, setPromoCode] = useState('')
  const [showPromo, setShowPromo] = useState(false)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [resendCooldown, setResendCooldown] = useState(0)
  const { signInWithGoogle, sendEmailOTP, verifyEmailOTP, activatePromoCode, player } = useAuth()

  if (player?.isPremium || view === 'active') {
    return (
      <div className="max-w-md mx-auto px-4 py-16 flex flex-col items-center gap-6 text-center">
        <Mascot variant="celebrating" size="lg" />
        <Crown className="w-16 h-16 text-brand-gold" />
        <h1 className="font-display text-3xl font-bold text-brand-gold">¡Ya eres PREMIUM!</h1>
        <p className="text-brand-muted">Disfruta de todas las ventajas sin límites.</p>
      </div>
    )
  }

  const handleSendOTP = async () => {
    if (!email.includes('@')) { setError('Email inválido'); return }
    setError(''); setLoading(true)
    try {
      await sendEmailOTP(email)
      setView('otp_input')
      setResendCooldown(60)
      const interval = setInterval(() => setResendCooldown(v => { if (v <= 1) { clearInterval(interval); return 0 } return v - 1 }), 1000)
    } catch { setError('Error al enviar código') } finally { setLoading(false) }
  }

  const handleVerifyOTP = async () => {
    const token = otp.join('')
    if (token.length < 6) { setError('Introduce los 6 dígitos'); return }
    setError(''); setLoading(true)
    try {
      const ok = await verifyEmailOTP(email, token)
      if (ok) { setView('active') } else { setError('Código incorrecto o expirado') }
    } catch { setError('Error al verificar código') } finally { setLoading(false) }
  }

  const handlePromo = () => {
    const ok = activatePromoCode(promoCode)
    if (ok) { setView('active') } else { setError('Código inválido') }
  }

  const handleOtpInput = (idx: number, val: string) => {
    if (!/^\d?$/.test(val)) return
    const next = [...otp]; next[idx] = val; setOtp(next)
    if (val && idx < 5) {
      const inputs = document.querySelectorAll('[data-otp-input]')
      ;(inputs[idx + 1] as HTMLInputElement)?.focus()
    }
  }

  return (
    <div className="max-w-lg mx-auto px-4 py-8">
      <AnimatePresence mode="wait">
        {view === 'home' && (
          <motion.div key="home" initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -20 }} className="flex flex-col gap-6">
            <div className="text-center flex flex-col items-center gap-3">
              <Mascot size="md" />
              <Crown className="w-10 h-10 text-brand-gold" />
              <h1 className="font-display text-3xl font-bold text-brand-gold">LETRIXA Premium</h1>
              <p className="text-brand-muted">Un pago único. Sin suscripciones.</p>
              <div className="text-4xl font-display font-bold text-brand-text">€4,99</div>
            </div>

            <div className="grid grid-cols-2 gap-3">
              {benefits.map(({ Icon, title, desc }) => (
                <div key={title} className="bg-brand-card border border-white/6 rounded-2xl p-4 flex flex-col gap-2">
                  <Icon className="w-6 h-6 text-brand-cyan" />
                  <p className="font-bold text-sm text-brand-text">{title}</p>
                  <p className="text-brand-muted text-xs">{desc}</p>
                </div>
              ))}
            </div>

            <div className="flex flex-col gap-3">
              <Button size="lg" className="w-full" onClick={() => signInWithGoogle()}>
                <svg className="w-5 h-5" viewBox="0 0 48 48"><path fill="#FFC107" d="M43.6 20.5H42V20H24v8h11.3C33.7 33 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.9 1.2 8 3.1l5.7-5.7C34.5 6.5 29.5 4 24 4 12.9 4 4 12.9 4 24s8.9 20 20 20 20-8.9 20-20c0-1.3-.1-2.6-.4-3.5z"/><path fill="#FF3D00" d="M6.3 14.7l6.6 4.8C14.6 16 19 13 24 13c3.1 0 5.9 1.2 8 3.1l5.7-5.7C34.5 6.5 29.5 4 24 4 16.3 4 9.7 8.3 6.3 14.7z"/><path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2C29.3 35.5 26.8 36.5 24 36.5c-5.1 0-9.6-3-11.3-7.4l-6.5 5C9.5 39.8 16.3 44 24 44z"/><path fill="#1976D2" d="M43.6 20.5H42V20H24v8h11.3c-.8 2.2-2.3 4.1-4.2 5.5l6.2 5.2c-.4.4 6.7-4.9 6.7-14.7 0-1.3-.1-2.6-.4-3.5z"/></svg>
                Continuar con Google
              </Button>
              <Button variant="secondary" size="lg" className="w-full" onClick={() => setView('email_input')}>
                Continuar con Email
              </Button>
            </div>

            {!showPromo ? (
              <button onClick={() => setShowPromo(true)} className="text-brand-muted text-sm text-center hover:text-brand-text transition-colors">
                ¿Tienes un código promocional?
              </button>
            ) : (
              <div className="flex gap-2">
                <input
                  value={promoCode}
                  onChange={e => setPromoCode(e.target.value.toUpperCase())}
                  placeholder="LETRIXA-DEV-2024"
                  className="flex-1 bg-brand-surface border border-white/10 rounded-xl px-4 py-2 text-brand-text text-sm focus:outline-none focus:border-brand-cyan"
                />
                <Button onClick={handlePromo}>Activar</Button>
              </div>
            )}
            {error && <p className="text-red-400 text-sm text-center">{error}</p>}
          </motion.div>
        )}

        {view === 'email_input' && (
          <motion.div key="email" initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -20 }} className="flex flex-col gap-6">
            <button onClick={() => setView('home')} className="flex items-center gap-2 text-brand-muted hover:text-brand-text text-sm w-fit">
              <ArrowLeft className="w-4 h-4" /> Volver
            </button>
            <h2 className="font-display text-2xl font-bold text-brand-text">Introduce tu email</h2>
            <p className="text-brand-muted text-sm">Te enviaremos un código de 6 dígitos para verificar tu cuenta.</p>
            <input
              type="email"
              value={email}
              onChange={e => setEmail(e.target.value)}
              placeholder="tu@email.com"
              className="w-full bg-brand-surface border border-white/10 rounded-xl px-4 py-3 text-brand-text focus:outline-none focus:border-brand-cyan"
              onKeyDown={e => { if (e.key === 'Enter') handleSendOTP() }}
            />
            {error && <p className="text-red-400 text-sm">{error}</p>}
            <Button size="lg" className="w-full" loading={loading} onClick={handleSendOTP}>Enviar código</Button>
          </motion.div>
        )}

        {view === 'otp_input' && (
          <motion.div key="otp" initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -20 }} className="flex flex-col gap-6">
            <button onClick={() => setView('email_input')} className="flex items-center gap-2 text-brand-muted hover:text-brand-text text-sm w-fit">
              <ArrowLeft className="w-4 h-4" /> Volver
            </button>
            <h2 className="font-display text-2xl font-bold text-brand-text">Verifica tu email</h2>
            <p className="text-brand-muted text-sm">Código enviado a <strong className="text-brand-text">{email}</strong></p>
            <div className="flex justify-center gap-2">
              {otp.map((digit, idx) => (
                <input
                  key={idx}
                  data-otp-input
                  type="text"
                  inputMode="numeric"
                  maxLength={1}
                  value={digit}
                  onChange={e => handleOtpInput(idx, e.target.value)}
                  className="w-12 h-14 text-center text-2xl font-bold bg-brand-surface border-2 border-white/10 rounded-xl text-brand-text focus:outline-none focus:border-brand-cyan"
                />
              ))}
            </div>
            {error && <p className="text-red-400 text-sm text-center">{error}</p>}
            <Button size="lg" className="w-full" loading={loading} onClick={handleVerifyOTP}>Verificar</Button>
            <button
              disabled={resendCooldown > 0}
              onClick={handleSendOTP}
              className="text-brand-muted text-sm text-center hover:text-brand-text transition-colors disabled:opacity-50"
            >
              {resendCooldown > 0 ? `Reenviar en ${resendCooldown}s` : 'Reenviar código'}
            </button>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  )
}
