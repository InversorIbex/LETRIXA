import { useState } from 'react'
import { motion, AnimatePresence } from 'framer-motion'
import { Crown, ArrowLeft, Check } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { Mascot } from '../components/mascot/Mascot'
import { useAuth } from '../hooks/useAuth'

type PremiumView = 'home' | 'email_input' | 'otp_input' | 'active'

const benefits = [
  'Multijugador ilimitado · Sin límite de partidas diarias',
  'Sincronización en la nube · Progreso en todos tus dispositivos',
  'Sin anuncios · Experiencia completamente limpia',
  'Restaura tu progreso · Recupera tus stats al reinstalar',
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
      <div style={{ maxWidth: 480, margin: '0 auto', padding: '64px 16px', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 24, textAlign: 'center' }}>
        <Mascot variant="celebrating" size="lg" />
        <Crown style={{ width: 64, height: 64, color: '#fbbf24' }} />
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 32, color: '#fbbf24', margin: 0 }}>¡Ya eres PREMIUM!</h1>
        <p style={{ color: 'var(--c-muted)', fontSize: 16 }}>Disfruta de todas las ventajas sin límites.</p>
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
    <div style={{
      minHeight: 'calc(100dvh - 64px)',
      display: 'grid',
      gridTemplateColumns: '1fr 1fr',
    }}>

      {/* ── COLUMNA IZQUIERDA — Hero + beneficios ───────────────────── */}
      <div style={{
        padding: '60px 64px',
        background: 'linear-gradient(135deg, rgba(109,40,217,0.08), rgba(46,196,182,0.04))',
        borderRight: '1px solid rgba(255,255,255,0.05)',
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'center',
        gap: 32,
      }}>
        {/* Hero */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <Mascot size="md" />
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <Crown style={{ width: 32, height: 32, color: '#fbbf24' }} />
            <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 40, color: '#fbbf24', margin: 0, lineHeight: 1 }}>
              LETRIXA<br/>Premium
            </h1>
          </div>
        </div>

        {/* Precio */}
        <div style={{
          background: 'linear-gradient(135deg, rgba(251,191,36,0.08), rgba(239,68,68,0.05))',
          border: '1px solid rgba(251,191,36,0.25)',
          borderRadius: 20,
          padding: '20px 24px',
          display: 'flex',
          flexDirection: 'column',
          gap: 4,
        }}>
          <p style={{ fontSize: 12, color: 'var(--c-muted)', margin: 0, fontWeight: 700, letterSpacing: '0.5px' }}>
            UN PAGO ÚNICO · SIN SUSCRIPCIONES
          </p>
          <div style={{
            fontFamily: 'Righteous, cursive',
            fontSize: 48,
            color: '#fbbf24',
            lineHeight: 1,
            textShadow: '0 0 40px rgba(251,191,36,0.4)',
          }}>
            €4,99
          </div>
          <p style={{ fontSize: 12, color: 'rgba(251,191,36,0.6)', margin: 0 }}>para siempre</p>
        </div>

        {/* Beneficios */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
          {benefits.map((b, i) => {
            const [title, desc] = b.split(' · ')
            return (
              <div key={i} style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
                <div style={{
                  width: 22, height: 22, borderRadius: '50%',
                  background: 'rgba(34,197,94,0.15)',
                  border: '1px solid rgba(34,197,94,0.4)',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  flexShrink: 0, marginTop: 1,
                }}>
                  <Check style={{ width: 12, height: 12, color: '#22c55e' }} />
                </div>
                <div>
                  <p style={{ fontSize: 14, fontWeight: 700, color: 'var(--c-text)', margin: 0 }}>{title}</p>
                  {desc && <p style={{ fontSize: 12, color: 'var(--c-muted)', margin: '2px 0 0' }}>{desc}</p>}
                </div>
              </div>
            )
          })}
        </div>
      </div>

      {/* ── COLUMNA DERECHA — Flujo auth ────────────────────────────── */}
      <div style={{
        padding: '60px 64px',
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'center',
        gap: 24,
      }}>
        <AnimatePresence mode="wait">
          {view === 'home' && (
            <motion.div key="home" initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -20 }}
              style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
              <div>
                <h2 style={{ fontFamily: 'Righteous, cursive', fontSize: 28, color: 'var(--c-text)', margin: '0 0 6px' }}>
                  Activa Premium
                </h2>
                <p style={{ fontSize: 14, color: 'var(--c-muted)', margin: 0 }}>
                  Inicia sesión para activar tu cuenta premium.
                </p>
              </div>

              <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
                <Button size="lg" style={{ width: '100%' }} onClick={() => signInWithGoogle()}>
                  <svg style={{ width: 18, height: 18 }} viewBox="0 0 48 48">
                    <path fill="#FFC107" d="M43.6 20.5H42V20H24v8h11.3C33.7 33 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.9 1.2 8 3.1l5.7-5.7C34.5 6.5 29.5 4 24 4 12.9 4 4 12.9 4 24s8.9 20 20 20 20-8.9 20-20c0-1.3-.1-2.6-.4-3.5z"/>
                    <path fill="#FF3D00" d="M6.3 14.7l6.6 4.8C14.6 16 19 13 24 13c3.1 0 5.9 1.2 8 3.1l5.7-5.7C34.5 6.5 29.5 4 24 4 16.3 4 9.7 8.3 6.3 14.7z"/>
                    <path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2C29.3 35.5 26.8 36.5 24 36.5c-5.1 0-9.6-3-11.3-7.4l-6.5 5C9.5 39.8 16.3 44 24 44z"/>
                    <path fill="#1976D2" d="M43.6 20.5H42V20H24v8h11.3c-.8 2.2-2.3 4.1-4.2 5.5l6.2 5.2c-.4.4 6.7-4.9 6.7-14.7 0-1.3-.1-2.6-.4-3.5z"/>
                  </svg>
                  Continuar con Google
                </Button>
                <Button variant="secondary" size="lg" style={{ width: '100%' }} onClick={() => setView('email_input')}>
                  Continuar con Email
                </Button>
              </div>

              {!showPromo ? (
                <button onClick={() => setShowPromo(true)} style={{ color: 'var(--c-muted)', fontSize: 13, textAlign: 'center', background: 'none', border: 'none', cursor: 'pointer' }}>
                  ¿Tienes un código promocional?
                </button>
              ) : (
                <div style={{ display: 'flex', gap: 8 }}>
                  <input
                    value={promoCode}
                    onChange={e => setPromoCode(e.target.value.toUpperCase())}
                    placeholder="LETRIXA-DEV-2024"
                    style={{
                      flex: 1,
                      background: 'rgba(18,18,40,0.8)',
                      border: '1px solid rgba(255,255,255,0.1)',
                      borderRadius: 12,
                      padding: '8px 14px',
                      color: 'var(--c-text)',
                      fontSize: 14,
                      outline: 'none',
                    }}
                  />
                  <Button onClick={handlePromo}>Activar</Button>
                </div>
              )}
              {error && <p style={{ color: '#f87171', fontSize: 13, textAlign: 'center', margin: 0 }}>{error}</p>}
            </motion.div>
          )}

          {view === 'email_input' && (
            <motion.div key="email" initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -20 }}
              style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
              <button onClick={() => setView('home')} style={{ display: 'flex', alignItems: 'center', gap: 6, color: 'var(--c-muted)', fontSize: 13, background: 'none', border: 'none', cursor: 'pointer', width: 'fit-content', padding: 0 }}>
                <ArrowLeft style={{ width: 16, height: 16 }} /> Volver
              </button>
              <div>
                <h2 style={{ fontFamily: 'Righteous, cursive', fontSize: 28, color: 'var(--c-text)', margin: '0 0 6px' }}>Introduce tu email</h2>
                <p style={{ fontSize: 14, color: 'var(--c-muted)', margin: 0 }}>Te enviaremos un código de 6 dígitos para verificar tu cuenta.</p>
              </div>
              <input
                type="email"
                value={email}
                onChange={e => setEmail(e.target.value)}
                placeholder="tu@email.com"
                onKeyDown={e => { if (e.key === 'Enter') handleSendOTP() }}
                style={{
                  width: '100%', boxSizing: 'border-box',
                  background: 'rgba(18,18,40,0.8)',
                  border: '1px solid rgba(255,255,255,0.1)',
                  borderRadius: 14, padding: '12px 16px',
                  color: 'var(--c-text)', fontSize: 15, outline: 'none',
                }}
              />
              {error && <p style={{ color: '#f87171', fontSize: 13, margin: 0 }}>{error}</p>}
              <Button size="lg" style={{ width: '100%' }} loading={loading} onClick={handleSendOTP}>Enviar código</Button>
            </motion.div>
          )}

          {view === 'otp_input' && (
            <motion.div key="otp" initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -20 }}
              style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
              <button onClick={() => setView('email_input')} style={{ display: 'flex', alignItems: 'center', gap: 6, color: 'var(--c-muted)', fontSize: 13, background: 'none', border: 'none', cursor: 'pointer', width: 'fit-content', padding: 0 }}>
                <ArrowLeft style={{ width: 16, height: 16 }} /> Volver
              </button>
              <div>
                <h2 style={{ fontFamily: 'Righteous, cursive', fontSize: 28, color: 'var(--c-text)', margin: '0 0 6px' }}>Verifica tu email</h2>
                <p style={{ fontSize: 14, color: 'var(--c-muted)', margin: 0 }}>
                  Código enviado a <strong style={{ color: 'var(--c-text)' }}>{email}</strong>
                </p>
              </div>
              <div style={{ display: 'flex', justifyContent: 'center', gap: 8 }}>
                {otp.map((digit, idx) => (
                  <input
                    key={idx}
                    data-otp-input
                    type="text"
                    inputMode="numeric"
                    maxLength={1}
                    value={digit}
                    onChange={e => handleOtpInput(idx, e.target.value)}
                    style={{
                      width: 52, height: 62,
                      textAlign: 'center',
                      fontFamily: 'Righteous, cursive',
                      fontSize: 28,
                      background: 'rgba(18,18,40,0.8)',
                      border: `2px solid ${digit ? 'rgba(46,196,182,0.5)' : 'rgba(255,255,255,0.12)'}`,
                      borderRadius: 14,
                      color: 'var(--c-cyan)',
                      outline: 'none',
                    }}
                  />
                ))}
              </div>
              {error && <p style={{ color: '#f87171', fontSize: 13, textAlign: 'center', margin: 0 }}>{error}</p>}
              <Button size="lg" style={{ width: '100%' }} loading={loading} onClick={handleVerifyOTP}>Verificar</Button>
              <button
                disabled={resendCooldown > 0}
                onClick={handleSendOTP}
                style={{ color: 'var(--c-muted)', fontSize: 13, textAlign: 'center', background: 'none', border: 'none', cursor: resendCooldown > 0 ? 'not-allowed' : 'pointer', opacity: resendCooldown > 0 ? 0.5 : 1 }}
              >
                {resendCooldown > 0 ? `Reenviar en ${resendCooldown}s` : 'Reenviar código'}
              </button>
            </motion.div>
          )}
        </AnimatePresence>
      </div>
    </div>
  )
}
