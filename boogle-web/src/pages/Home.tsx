import { motion } from 'framer-motion'
import { Trophy, Users2, Calendar, Globe2, Crown, Award, Sparkles } from 'lucide-react'

const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.letrixa.app'

const COLORS = {
  bg:    '#0F172A',
  cyan:  '#06B6D4',
  lime:  '#84CC16',
  purple:'#A855F7',
  pink:  '#EC4899',
  text:  '#E2E8F0',
  muted: '#94A3B8',
}

// ─── Hero ─────────────────────────────────────────────────────────────────────
function Hero() {
  return (
    <section
      style={{
        position: 'relative',
        minHeight: 'calc(100dvh - 64px)',
        display: 'grid',
        gridTemplateColumns: '1fr 1fr',
        alignItems: 'center',
        gap: 60,
        padding: '80px 24px',
        maxWidth: 1200,
        margin: '0 auto',
        overflow: 'hidden',
      }}
    >
      <div style={{
        position: 'absolute', top: '5%', left: '-15%',
        width: 500, height: 500,
        background: 'radial-gradient(circle, rgba(168,85,247,0.35), transparent 60%)',
        pointerEvents: 'none',
      }} />
      <div style={{
        position: 'absolute', bottom: '-10%', right: '-15%',
        width: 600, height: 600,
        background: 'radial-gradient(circle, rgba(6,182,212,0.3), transparent 60%)',
        pointerEvents: 'none',
      }} />

      <motion.div
        initial={{ opacity: 0, y: 24 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6, ease: [0.16, 1, 0.3, 1] }}
        style={{ position: 'relative', zIndex: 2 }}
      >
        <div style={{
          display: 'inline-flex', alignItems: 'center', gap: 8,
          padding: '6px 14px',
          borderRadius: 999,
          background: 'rgba(132,204,22,0.12)',
          border: '1px solid rgba(132,204,22,0.35)',
          color: '#BEF264',
          fontSize: 12, fontWeight: 700,
          letterSpacing: 1.5, textTransform: 'uppercase',
          marginBottom: 24,
        }}>
          <Sparkles size={14} /> Disponible en Android
        </div>
        <h1 style={{
          fontFamily: "'Righteous', 'Impact', sans-serif",
          fontSize: 'clamp(60px, 9vw, 110px)',
          fontWeight: 900,
          letterSpacing: 4,
          lineHeight: 0.95,
          background: `linear-gradient(135deg, ${COLORS.cyan} 0%, ${COLORS.lime} 50%, ${COLORS.purple} 100%)`,
          WebkitBackgroundClip: 'text',
          WebkitTextFillColor: 'transparent',
          backgroundClip: 'text',
          textShadow: '0 0 40px rgba(168,85,247,0.4)',
          margin: 0,
        }}>
          LETRIXA
        </h1>
        <p style={{
          fontSize: 'clamp(20px, 2.4vw, 28px)',
          fontWeight: 700,
          color: COLORS.text,
          lineHeight: 1.25,
          marginTop: 18,
          marginBottom: 16,
        }}>
          Encuentra palabras.<br />Compite con amigos.
        </p>
        <p style={{
          fontSize: 17,
          color: COLORS.muted,
          lineHeight: 1.55,
          marginBottom: 36,
          maxWidth: 480,
        }}>
          Juego de palabras estilo Boggle moderno con multijugador en tiempo real,
          reto diario, ranking global y ligas privadas. En 7 idiomas.
        </p>

        <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap' }}>
          <a
            href={PLAY_URL}
            target="_blank"
            rel="noopener"
            style={{
              display: 'inline-flex', alignItems: 'center', gap: 12,
              padding: '14px 28px',
              borderRadius: 14,
              background: `linear-gradient(135deg, ${COLORS.lime}, ${COLORS.cyan})`,
              color: '#0F172A',
              fontSize: 16, fontWeight: 800,
              textDecoration: 'none',
              boxShadow: '0 12px 32px rgba(132,204,22,0.4)',
              transition: 'transform 0.2s ease',
            }}
            onMouseEnter={e => (e.currentTarget.style.transform = 'translateY(-2px)')}
            onMouseLeave={e => (e.currentTarget.style.transform = 'translateY(0)')}
          >
            <svg width="20" height="22" viewBox="0 0 512 512" fill="currentColor">
              <path d="M325.3 234.3 104.6 13l280.8 161.2-60.1 60.1zM47 0C34 6.8 25.3 19.2 25.3 35.3v441.3c0 16.1 8.7 28.5 21.7 35.3l256.6-256L47 0zm425.2 225.6-58.9-34.1-65.7 64.5 65.7 64.5 60.1-34.1c18-14.3 18-46.5-1.2-60.8zM104.6 499l280.8-161.2-60.1-60.1L104.6 499z"/>
            </svg>
            Descargar en Google Play
          </a>
          <a
            href="#modos"
            style={{
              display: 'inline-flex', alignItems: 'center',
              padding: '14px 28px',
              borderRadius: 14,
              background: 'rgba(255,255,255,0.06)',
              color: COLORS.text,
              border: '1px solid rgba(255,255,255,0.12)',
              fontSize: 16, fontWeight: 700,
              textDecoration: 'none',
            }}
          >
            Ver modos de juego
          </a>
        </div>
      </motion.div>

      <motion.div
        initial={{ opacity: 0, scale: 0.92 }}
        animate={{ opacity: 1, scale: 1 }}
        transition={{ duration: 0.8, delay: 0.15, ease: [0.16, 1, 0.3, 1] }}
        style={{ position: 'relative', minHeight: 500, zIndex: 2 }}
      >
        <BoardPreview />
      </motion.div>
    </section>
  )
}

// ─── Tablero decorativo del hero ──────────────────────────────────────────────
function BoardPreview() {
  type TileColor = 'cyan' | 'purple' | 'lime' | 'pink' | 'plain'
  const tiles: { letter: string; color: TileColor }[] = [
    { letter: 'L', color: 'cyan'   }, { letter: 'E', color: 'purple' }, { letter: 'T', color: 'plain'  },
    { letter: 'R', color: 'lime'   }, { letter: 'I', color: 'plain'  }, { letter: 'X', color: 'pink'   },
    { letter: 'A', color: 'purple' }, { letter: 'O', color: 'plain'  }, { letter: 'S', color: 'lime'   },
  ]
  const palette: Record<TileColor, string> = {
    cyan:   `linear-gradient(135deg, ${COLORS.cyan}, #0891B2)`,
    purple: `linear-gradient(135deg, ${COLORS.purple}, #7C3AED)`,
    lime:   `linear-gradient(135deg, ${COLORS.lime}, #65A30D)`,
    pink:   `linear-gradient(135deg, ${COLORS.pink}, #DB2777)`,
    plain:  `linear-gradient(135deg, ${COLORS.cyan}, #0891B2)`,
  }
  const glow: Record<TileColor, string> = {
    cyan:   '0 8px 24px rgba(6,182,212,0.45)',
    purple: '0 8px 24px rgba(168,85,247,0.45)',
    lime:   '0 8px 24px rgba(132,204,22,0.45)',
    pink:   '0 8px 24px rgba(236,72,153,0.45)',
    plain:  '0 8px 24px rgba(6,182,212,0.35)',
  }
  return (
    <div style={{
      position: 'absolute',
      inset: 0,
      display: 'flex', alignItems: 'center', justifyContent: 'center',
    }}>
      <div style={{
        position: 'relative',
        width: 360, height: 360,
        transform: 'rotate(-6deg)',
      }}>
        <div style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(3, 100px)',
          gridTemplateRows: 'repeat(3, 100px)',
          gap: 12,
        }}>
          {tiles.map((t, i) => (
            <motion.div
              key={i}
              initial={{ opacity: 0, scale: 0.6 }}
              animate={{ opacity: 1, scale: 1 }}
              transition={{ duration: 0.4, delay: 0.3 + i * 0.05 }}
              style={{
                width: 100, height: 100,
                borderRadius: 18,
                background: palette[t.color],
                boxShadow: `${glow[t.color]}, inset 0 -4px 8px rgba(0,0,0,0.2)`,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                color: 'white',
                fontWeight: 800, fontSize: 48,
                fontFamily: "'Righteous', sans-serif",
                textShadow: '0 2px 8px rgba(0,0,0,0.4)',
              }}
            >
              {t.letter}
            </motion.div>
          ))}
        </div>

        <svg
          width="360" height="360"
          viewBox="0 0 360 360"
          style={{ position: 'absolute', top: 0, left: 0, pointerEvents: 'none' }}
        >
          <motion.path
            d="M 50 50 L 162 50 L 274 50 L 50 162 L 162 162"
            stroke={COLORS.lime} strokeWidth={14}
            fill="none" strokeLinecap="round" strokeLinejoin="round"
            style={{ filter: `drop-shadow(0 0 12px ${COLORS.lime})` }}
            initial={{ pathLength: 0, opacity: 0 }}
            animate={{ pathLength: 1, opacity: 0.85 }}
            transition={{ duration: 1.2, delay: 0.8, ease: 'easeOut' }}
          />
        </svg>
      </div>

      <motion.img
        src="/letri_champion.webp"
        alt=""
        animate={{ y: [0, -10, 0] }}
        transition={{ duration: 4, repeat: Infinity, ease: 'easeInOut' }}
        style={{
          position: 'absolute',
          right: '5%', bottom: '5%',
          width: 160, height: 'auto',
          filter: 'drop-shadow(0 12px 24px rgba(168,85,247,0.5))',
          zIndex: 5,
        }}
      />
    </div>
  )
}

// ─── Modos ────────────────────────────────────────────────────────────────────
function Modes() {
  const modes = [
    {
      icon: <Users2 size={32} />,
      title: 'Multijugador',
      sub: 'Hasta 8 jugadores',
      desc: 'Crea una sala con código QR, comparte con tus amigos y compite en 5 rondas con tablero compartido y ranking en vivo.',
      tint: COLORS.cyan,
      img: '/letri_excited.webp',
    },
    {
      icon: <Calendar size={32} />,
      title: 'Reto diario',
      sub: 'Una palabra cada día',
      desc: 'Una palabra de 7 letras al día. 5 intentos para acertarla. Mantén tu racha y comparte tu resultado en redes.',
      tint: COLORS.purple,
      img: '/letri_thinking.webp',
    },
    {
      icon: <Trophy size={32} />,
      title: 'Práctica solo',
      sub: 'Sin presión',
      desc: 'Tableros de 4×4, 5×5 y 6×6 en modo clásico, infinito o explorador. Practica a tu ritmo y mejora tus stats.',
      tint: COLORS.lime,
      img: '/letri_happy.webp',
    },
  ]

  return (
    <section
      id="modos"
      style={{
        padding: '80px 24px',
        maxWidth: 1200,
        margin: '0 auto',
      }}
    >
      <h2 style={sectionTitle}>Tres formas de jugar</h2>
      <p style={sectionLead}>
        Solo, contra el reloj o contra tus amigos.
      </p>

      <div style={{
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
        gap: 24,
        marginTop: 56,
      }}>
        {modes.map((m, i) => (
          <motion.div
            key={m.title}
            initial={{ opacity: 0, y: 24 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, margin: '-80px' }}
            transition={{ duration: 0.5, delay: i * 0.08 }}
            style={{
              background: 'rgba(30,41,59,0.6)',
              border: `1px solid ${m.tint}33`,
              borderRadius: 24,
              padding: 28,
              backdropFilter: 'blur(16px)',
              boxShadow: `0 4px 24px rgba(0,0,0,0.3), inset 0 1px 0 rgba(255,255,255,0.04)`,
              position: 'relative',
              overflow: 'hidden',
            }}
          >
            <img
              src={m.img}
              alt=""
              style={{
                position: 'absolute',
                right: -20, top: -20,
                width: 130,
                opacity: 0.18,
                pointerEvents: 'none',
              }}
            />
            <div style={{
              width: 56, height: 56,
              borderRadius: 16,
              background: `${m.tint}22`,
              border: `1px solid ${m.tint}55`,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              color: m.tint,
              marginBottom: 20,
            }}>
              {m.icon}
            </div>
            <div style={{ fontSize: 12, fontWeight: 700, letterSpacing: 2, textTransform: 'uppercase', color: m.tint, marginBottom: 6 }}>
              {m.sub}
            </div>
            <h3 style={{ fontSize: 24, fontWeight: 800, color: COLORS.text, marginBottom: 12 }}>
              {m.title}
            </h3>
            <p style={{ fontSize: 15, color: COLORS.muted, lineHeight: 1.55 }}>
              {m.desc}
            </p>
          </motion.div>
        ))}
      </div>
    </section>
  )
}

// ─── Features ─────────────────────────────────────────────────────────────────
function Features() {
  const features = [
    { icon: <Trophy size={22} />,  title: 'Ranking global',     desc: 'Temporadas con badges de oro, plata y bronce.', tint: COLORS.lime },
    { icon: <Crown size={22} />,   title: 'Ligas privadas',     desc: 'Crea tu liga (premium), comparte el código y compite con tu grupo.', tint: COLORS.purple },
    { icon: <Globe2 size={22} />,  title: '7 idiomas',          desc: 'Español, inglés (US/UK), francés, alemán y portugués (BR/PT).', tint: COLORS.cyan },
    { icon: <Award size={22} />,   title: '58 logros',          desc: 'Sistema de niveles 1-15 basado en tu progreso.', tint: COLORS.pink },
  ]
  return (
    <section style={{
      padding: '20px 24px 80px',
      maxWidth: 1200,
      margin: '0 auto',
    }}>
      <div style={{
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))',
        gap: 16,
      }}>
        {features.map((f, i) => (
          <motion.div
            key={f.title}
            initial={{ opacity: 0, y: 16 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, margin: '-60px' }}
            transition={{ duration: 0.4, delay: i * 0.06 }}
            style={{
              background: 'rgba(15,23,42,0.5)',
              border: '1px solid rgba(255,255,255,0.06)',
              borderRadius: 18,
              padding: 22,
              display: 'flex', alignItems: 'flex-start', gap: 14,
            }}
          >
            <div style={{
              width: 40, height: 40,
              borderRadius: 12,
              background: `${f.tint}22`,
              border: `1px solid ${f.tint}44`,
              color: f.tint,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              flexShrink: 0,
            }}>
              {f.icon}
            </div>
            <div>
              <div style={{ fontSize: 15, fontWeight: 800, color: COLORS.text, marginBottom: 4 }}>
                {f.title}
              </div>
              <div style={{ fontSize: 13, color: COLORS.muted, lineHeight: 1.45 }}>
                {f.desc}
              </div>
            </div>
          </motion.div>
        ))}
      </div>
    </section>
  )
}

// ─── Premium CTA ──────────────────────────────────────────────────────────────
function Premium() {
  return (
    <section style={{
      padding: '60px 24px 100px',
      maxWidth: 1000,
      margin: '0 auto',
    }}>
      <motion.div
        initial={{ opacity: 0, y: 24 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true, margin: '-80px' }}
        transition={{ duration: 0.6 }}
        style={{
          position: 'relative',
          padding: '48px 40px',
          borderRadius: 28,
          background: `
            radial-gradient(circle at 80% 20%, rgba(168,85,247,0.25), transparent 60%),
            radial-gradient(circle at 20% 80%, rgba(236,72,153,0.18), transparent 60%),
            linear-gradient(135deg, rgba(30,41,59,0.95), rgba(15,23,42,0.95))
          `,
          border: '1px solid rgba(168,85,247,0.3)',
          overflow: 'hidden',
          textAlign: 'center',
        }}
      >
        <div style={{
          display: 'inline-flex', alignItems: 'center', gap: 8,
          padding: '6px 14px',
          borderRadius: 999,
          background: 'rgba(251,191,36,0.12)',
          border: '1px solid rgba(251,191,36,0.4)',
          color: '#FBBF24',
          fontSize: 12, fontWeight: 800,
          letterSpacing: 1.5, textTransform: 'uppercase',
          marginBottom: 20,
        }}>
          <Crown size={14} /> Premium
        </div>
        <h2 style={{ fontSize: 'clamp(28px, 4vw, 40px)', fontWeight: 900, color: COLORS.text, lineHeight: 1.15, marginBottom: 14 }}>
          Sin anuncios. Crea tus propias ligas.
        </h2>
        <p style={{ fontSize: 17, color: COLORS.muted, lineHeight: 1.55, maxWidth: 580, margin: '0 auto 28px' }}>
          Pago único — no es suscripción. Elimina los anuncios y desbloquea la creación de ligas privadas
          de 7, 14 o 30 días para retar a tu grupo.
        </p>
        <a
          href={PLAY_URL}
          target="_blank"
          rel="noopener"
          style={{
            display: 'inline-flex', alignItems: 'center', gap: 10,
            padding: '14px 28px',
            borderRadius: 14,
            background: 'linear-gradient(135deg, #FBBF24, #F59E0B)',
            color: '#0F172A',
            fontSize: 15, fontWeight: 800,
            textDecoration: 'none',
            boxShadow: '0 12px 32px rgba(251,191,36,0.35)',
          }}
        >
          <Crown size={18} /> Ver premium en la app
        </a>
      </motion.div>
    </section>
  )
}

// ─── Estilos auxiliares ───────────────────────────────────────────────────────
const sectionTitle: React.CSSProperties = {
  fontFamily: "'Righteous', sans-serif",
  fontSize: 'clamp(32px, 5vw, 48px)',
  fontWeight: 900,
  color: COLORS.text,
  textAlign: 'center',
  letterSpacing: 1,
  margin: 0,
}
const sectionLead: React.CSSProperties = {
  fontSize: 18,
  color: COLORS.muted,
  textAlign: 'center',
  marginTop: 12,
}

// ─── Página ───────────────────────────────────────────────────────────────────
export default function Home() {
  return (
    <>
      <Hero />
      <Modes />
      <Features />
      <Premium />
    </>
  )
}
