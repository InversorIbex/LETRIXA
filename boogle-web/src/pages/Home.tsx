import { motion, useScroll, useTransform } from 'framer-motion'
import { useRef, useState } from 'react'
import {
  Trophy, Users2, Calendar, Globe2, Crown, Award, Sparkles,
  Zap, Heart, ChevronDown, Star, Smartphone, Bot, Swords,
} from 'lucide-react'

// ─── Configuración ────────────────────────────────────────────────────────────
const PLAY_URL = '#'   // TODO: cuando se publique → https://play.google.com/store/apps/details?id=com.letrixa.app
const RELEASE_SOON = true

const C = {
  bg:     '#0F172A',
  bgDeep: '#070714',
  cyan:   '#06B6D4',
  lime:   '#84CC16',
  purple: '#A855F7',
  pink:   '#EC4899',
  amber:  '#FBBF24',
  text:   '#E2E8F0',
  muted:  '#94A3B8',
}

// ═══════════════════════════════════════════════════════════════════════════════
//   HERO — pantalla completa estilo feature_graphic.html
// ═══════════════════════════════════════════════════════════════════════════════

function Hero() {
  const ref = useRef<HTMLDivElement>(null)
  const { scrollYProgress } = useScroll({ target: ref, offset: ['start start', 'end start'] })
  const y = useTransform(scrollYProgress, [0, 1], [0, 150])
  const opacity = useTransform(scrollYProgress, [0, 0.8], [1, 0])

  return (
    <section
      ref={ref}
      style={{
        position: 'relative',
        minHeight: '100dvh',
        display: 'flex', alignItems: 'center',
        overflow: 'hidden',
        background: `
          radial-gradient(circle at 20% 30%, rgba(168,85,247,0.45) 0%, transparent 55%),
          radial-gradient(circle at 80% 70%, rgba(6,182,212,0.45) 0%, transparent 55%),
          radial-gradient(circle at 60% 20%, rgba(132,204,22,0.20) 0%, transparent 55%),
          linear-gradient(135deg, #1E1B4B 0%, #0F172A 50%, #312E81 100%)
        `,
      }}
    >
      {/* Estrellas decorativas */}
      <Starfield />

      <motion.div
        style={{ y, opacity, width: '100%' }}
      >
        <div style={{
          maxWidth: 1280, margin: '0 auto',
          padding: '0 24px',
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(340px, 1fr))',
          alignItems: 'center',
          gap: 60,
          position: 'relative',
          zIndex: 2,
        }}>
          {/* IZQUIERDA: Tablero + Letri */}
          <div style={{
            position: 'relative',
            minHeight: 520,
            display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}>
            <HeroBoard />
            <motion.img
              src="/letri_champion.webp"
              alt=""
              animate={{ y: [0, -12, 0] }}
              transition={{ duration: 4, repeat: Infinity, ease: 'easeInOut' }}
              style={{
                position: 'absolute',
                right: 0, bottom: -10,
                width: 'clamp(140px, 18vw, 220px)',
                filter: 'drop-shadow(0 18px 32px rgba(168,85,247,0.55))',
                zIndex: 5,
              }}
            />
          </div>

          {/* DERECHA: Texto + CTAs */}
          <motion.div
            initial={{ opacity: 0, y: 24 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.7, ease: [0.16, 1, 0.3, 1] }}
          >
            <motion.div
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ delay: 0.2 }}
              style={{
                display: 'inline-flex', alignItems: 'center', gap: 8,
                padding: '8px 16px',
                borderRadius: 999,
                background: 'rgba(132,204,22,0.12)',
                border: '1px solid rgba(132,204,22,0.4)',
                color: '#BEF264',
                fontSize: 12, fontWeight: 800,
                letterSpacing: 2, textTransform: 'uppercase',
                marginBottom: 28,
              }}
            >
              <Sparkles size={14} />
              {RELEASE_SOON ? 'Próximamente en Google Play' : 'Disponible en Android'}
            </motion.div>

            <h1 style={{
              fontFamily: "'Righteous', 'Impact', sans-serif",
              fontSize: 'clamp(68px, 11vw, 130px)',
              fontWeight: 900,
              letterSpacing: 4,
              lineHeight: 0.92,
              background: `linear-gradient(135deg, ${C.cyan} 0%, ${C.lime} 50%, ${C.purple} 100%)`,
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
              backgroundClip: 'text',
              textShadow: '0 0 60px rgba(168,85,247,0.5)',
              margin: 0,
            }}>
              LETRIXA
            </h1>

            <p style={{
              fontFamily: "'Righteous', sans-serif",
              fontSize: 'clamp(24px, 3vw, 36px)',
              fontWeight: 400,
              color: C.text,
              lineHeight: 1.15,
              letterSpacing: 1,
              marginTop: 22,
              marginBottom: 18,
            }}>
              Encuentra palabras.<br />
              <span style={{
                background: `linear-gradient(135deg, ${C.lime}, ${C.cyan})`,
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
              }}>Compite con amigos.</span>
            </p>

            <p style={{
              fontSize: 18,
              color: C.muted,
              lineHeight: 1.6,
              marginBottom: 40,
              maxWidth: 520,
            }}>
              Juego de palabras estilo Boggle moderno con multijugador en tiempo real,
              duelos 1v1, modo contra bots, reto diario y ligas privadas. <strong style={{ color: C.text }}>7 idiomas</strong>,
              <strong style={{ color: C.text }}> 69 logros</strong>, ranking global.
            </p>

            <div style={{ display: 'flex', gap: 14, flexWrap: 'wrap' }}>
              <PlayStoreButton primary />
              <a
                href="#modos"
                style={{
                  display: 'inline-flex', alignItems: 'center', gap: 8,
                  padding: '16px 28px',
                  borderRadius: 14,
                  background: 'rgba(255,255,255,0.06)',
                  color: C.text,
                  border: '1px solid rgba(255,255,255,0.15)',
                  fontSize: 15, fontWeight: 700,
                  textDecoration: 'none',
                  backdropFilter: 'blur(8px)',
                  transition: 'all 0.2s',
                }}
                onMouseEnter={e => {
                  e.currentTarget.style.background = 'rgba(255,255,255,0.1)'
                  e.currentTarget.style.borderColor = 'rgba(255,255,255,0.25)'
                }}
                onMouseLeave={e => {
                  e.currentTarget.style.background = 'rgba(255,255,255,0.06)'
                  e.currentTarget.style.borderColor = 'rgba(255,255,255,0.15)'
                }}
              >
                Descubrir más
                <ChevronDown size={18} />
              </a>
            </div>
          </motion.div>
        </div>
      </motion.div>

      {/* Scroll cue */}
      <motion.div
        animate={{ y: [0, 8, 0] }}
        transition={{ duration: 2, repeat: Infinity }}
        style={{
          position: 'absolute',
          bottom: 24, left: '50%',
          transform: 'translateX(-50%)',
          color: 'rgba(226,232,240,0.4)',
          fontSize: 11, letterSpacing: 2, textTransform: 'uppercase',
          textAlign: 'center',
          zIndex: 2,
        }}
      >
        Desliza<br />
        <ChevronDown size={16} style={{ marginTop: 4 }} />
      </motion.div>
    </section>
  )
}

// Tablero del Hero — estilo feature_graphic
function HeroBoard() {
  type TileColor = 'cyan' | 'purple' | 'lime' | 'pink' | 'plain'
  const tiles: { letter: string; color: TileColor }[] = [
    { letter: 'L', color: 'cyan'   }, { letter: 'E', color: 'purple' }, { letter: 'T', color: 'plain'  },
    { letter: 'R', color: 'lime'   }, { letter: 'I', color: 'plain'  }, { letter: 'X', color: 'pink'   },
    { letter: 'A', color: 'purple' }, { letter: 'O', color: 'plain'  }, { letter: 'S', color: 'lime'   },
  ]
  const palette: Record<TileColor, string> = {
    cyan:   `linear-gradient(135deg, ${C.cyan}, #0891B2)`,
    purple: `linear-gradient(135deg, ${C.purple}, #7C3AED)`,
    lime:   `linear-gradient(135deg, ${C.lime}, #65A30D)`,
    pink:   `linear-gradient(135deg, ${C.pink}, #DB2777)`,
    plain:  `linear-gradient(135deg, ${C.cyan}, #0891B2)`,
  }
  const glow: Record<TileColor, string> = {
    cyan:   '0 12px 28px rgba(6,182,212,0.5)',
    purple: '0 12px 28px rgba(168,85,247,0.5)',
    lime:   '0 12px 28px rgba(132,204,22,0.5)',
    pink:   '0 12px 28px rgba(236,72,153,0.5)',
    plain:  '0 12px 28px rgba(6,182,212,0.35)',
  }

  return (
    <div style={{
      position: 'relative',
      width: 'clamp(280px, 38vw, 420px)',
      aspectRatio: '1 / 1',
      transform: 'rotate(-8deg)',
    }}>
      <div style={{
        display: 'grid',
        gridTemplateColumns: 'repeat(3, 1fr)',
        gridTemplateRows: 'repeat(3, 1fr)',
        gap: 'clamp(8px, 1vw, 14px)',
        width: '100%', height: '100%',
      }}>
        {tiles.map((t, i) => (
          <motion.div
            key={i}
            initial={{ opacity: 0, scale: 0.4, rotateX: -90 }}
            animate={{ opacity: 1, scale: 1, rotateX: 0 }}
            transition={{
              duration: 0.6,
              delay: 0.3 + i * 0.07,
              ease: [0.16, 1.2, 0.5, 1],
            }}
            style={{
              borderRadius: 18,
              background: palette[t.color],
              boxShadow: `${glow[t.color]}, inset 0 -4px 8px rgba(0,0,0,0.25)`,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              color: 'white',
              fontWeight: 900,
              fontSize: 'clamp(32px, 4.5vw, 56px)',
              fontFamily: "'Righteous', sans-serif",
              textShadow: '0 3px 8px rgba(0,0,0,0.4)',
            }}
          >
            {t.letter}
          </motion.div>
        ))}
      </div>

      {/* Path verde que dibuja "LETRI" */}
      <svg
        viewBox="0 0 360 360"
        style={{
          position: 'absolute', top: 0, left: 0,
          width: '100%', height: '100%',
          pointerEvents: 'none',
        }}
      >
        <motion.path
          d="M 60 60 L 180 60 L 300 60 L 60 180 L 180 180"
          stroke={C.lime} strokeWidth={16}
          fill="none" strokeLinecap="round" strokeLinejoin="round"
          style={{ filter: `drop-shadow(0 0 16px ${C.lime})` }}
          initial={{ pathLength: 0, opacity: 0 }}
          animate={{ pathLength: 1, opacity: 0.9 }}
          transition={{ duration: 1.4, delay: 1.2, ease: 'easeOut' }}
        />
      </svg>
    </div>
  )
}

// Botón Play Store reutilizable
function PlayStoreButton({ primary = false, size = 'md' }: { primary?: boolean; size?: 'md' | 'lg' }) {
  const big = size === 'lg'
  const disabled = RELEASE_SOON

  return (
    <a
      href={PLAY_URL}
      onClick={e => disabled && e.preventDefault()}
      target={disabled ? undefined : '_blank'}
      rel="noopener"
      style={{
        display: 'inline-flex', alignItems: 'center', gap: 14,
        padding: big ? '20px 36px' : '16px 30px',
        borderRadius: 16,
        background: primary
          ? `linear-gradient(135deg, ${C.lime}, ${C.cyan})`
          : 'rgba(255,255,255,0.08)',
        color: primary ? '#0F172A' : C.text,
        fontSize: big ? 18 : 16,
        fontWeight: 800,
        textDecoration: 'none',
        boxShadow: primary
          ? '0 16px 40px rgba(132,204,22,0.45), 0 0 60px rgba(6,182,212,0.2)'
          : '0 4px 16px rgba(0,0,0,0.25)',
        border: primary ? 'none' : '1px solid rgba(255,255,255,0.15)',
        cursor: disabled ? 'not-allowed' : 'pointer',
        opacity: disabled ? 0.85 : 1,
        transition: 'all 0.2s ease',
        position: 'relative',
      }}
      onMouseEnter={e => !disabled && (e.currentTarget.style.transform = 'translateY(-3px)')}
      onMouseLeave={e => !disabled && (e.currentTarget.style.transform = 'translateY(0)')}
    >
      <svg width={big ? 24 : 22} height={big ? 26 : 24} viewBox="0 0 512 512" fill="currentColor">
        <path d="M325.3 234.3 104.6 13l280.8 161.2-60.1 60.1zM47 0C34 6.8 25.3 19.2 25.3 35.3v441.3c0 16.1 8.7 28.5 21.7 35.3l256.6-256L47 0zm425.2 225.6-58.9-34.1-65.7 64.5 65.7 64.5 60.1-34.1c18-14.3 18-46.5-1.2-60.8zM104.6 499l280.8-161.2-60.1-60.1L104.6 499z"/>
      </svg>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-start', lineHeight: 1.1 }}>
        <span style={{ fontSize: 11, opacity: 0.75, fontWeight: 600 }}>
          {disabled ? 'PRÓXIMAMENTE EN' : 'DESCARGA EN'}
        </span>
        <span style={{ fontSize: big ? 20 : 17 }}>Google Play</span>
      </div>
    </a>
  )
}

// Estrellas de fondo animadas
function Starfield() {
  const stars = Array.from({ length: 40 }, (_, i) => ({
    id: i,
    x: Math.random() * 100,
    y: Math.random() * 100,
    size: Math.random() * 2 + 1,
    delay: Math.random() * 3,
  }))
  return (
    <div style={{ position: 'absolute', inset: 0, pointerEvents: 'none', zIndex: 1 }}>
      {stars.map(s => (
        <motion.div
          key={s.id}
          animate={{ opacity: [0.2, 0.8, 0.2] }}
          transition={{ duration: 3, delay: s.delay, repeat: Infinity }}
          style={{
            position: 'absolute',
            top: `${s.y}%`, left: `${s.x}%`,
            width: s.size, height: s.size,
            borderRadius: '50%',
            background: 'white',
            boxShadow: `0 0 ${s.size * 3}px rgba(255,255,255,0.8)`,
          }}
        />
      ))}
    </div>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   STATS BAR — Métricas rápidas
// ═══════════════════════════════════════════════════════════════════════════════

function StatsBar() {
  const stats = [
    { value: '7',   label: 'idiomas' },
    { value: '69',  label: 'logros' },
    { value: '15',  label: 'niveles' },
    { value: '∞',   label: 'palabras' },
  ]
  return (
    <section style={{
      borderTop: '1px solid rgba(255,255,255,0.06)',
      borderBottom: '1px solid rgba(255,255,255,0.06)',
      background: 'rgba(0,0,0,0.25)',
      padding: '32px 24px',
    }}>
      <div style={{
        maxWidth: 1100, margin: '0 auto',
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(140px, 1fr))',
        gap: 20,
        textAlign: 'center',
      }}>
        {stats.map((s, i) => (
          <motion.div
            key={s.label}
            initial={{ opacity: 0, y: 16 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ delay: i * 0.08 }}
          >
            <div style={{
              fontFamily: "'Righteous', sans-serif",
              fontSize: 'clamp(36px, 5vw, 56px)',
              fontWeight: 900,
              background: `linear-gradient(135deg, ${C.cyan}, ${C.lime})`,
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
              lineHeight: 1,
            }}>
              {s.value}
            </div>
            <div style={{
              fontSize: 12, fontWeight: 700,
              letterSpacing: 3, textTransform: 'uppercase',
              color: C.muted,
              marginTop: 8,
            }}>
              {s.label}
            </div>
          </motion.div>
        ))}
      </div>
    </section>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   MODES — Modos de juego
// ═══════════════════════════════════════════════════════════════════════════════

function Modes() {
  const modes = [
    {
      icon: <Users2 size={28} />,
      tag: 'Hasta 8 jugadores',
      title: 'Multijugador',
      desc: 'Crea una sala con código QR. Comparte con tus amigos y compite en 5 rondas con tablero compartido y ranking en vivo.',
      tint: C.cyan,
      img: '/letri_excited.webp',
      features: ['Salas privadas con QR', '5 rondas sincronizadas', 'Ranking en tiempo real'],
    },
    {
      icon: <Swords size={28} />,
      tag: 'Reto asíncrono 1v1',
      title: 'Duelo',
      desc: 'Desafía a un amigo: comparte un enlace, jugáis el mismo tablero cuando queráis y se comparan las puntuaciones.',
      tint: C.pink,
      img: '/letri_excited.webp',
      features: ['Comparte por enlace', 'Mismo tablero', 'Hasta 6 días para responder'],
    },
    {
      icon: <Bot size={28} />,
      tag: '17 rivales · 4 niveles',
      title: 'Modo Bot',
      desc: 'Juega en solitario contra 17 oponentes con personalidad propia, de Fácil a Experto. Sube de nivel (1 a 100) con cada bot ganando puntos.',
      tint: C.amber,
      img: '/letri_champion.webp',
      features: ['De Fácil a Experto', 'Progresión por nivel', 'Estrellas y logros'],
    },
    {
      icon: <Calendar size={28} />,
      tag: 'Una palabra al día',
      title: 'Reto diario',
      desc: 'Una palabra oculta de 7 letras. 5 intentos para acertarla. Mantén tu racha diaria y comparte tu resultado.',
      tint: C.purple,
      img: '/letri_thinking.webp',
      features: ['Mismo reto global', 'Racha diaria', 'Compartir resultado'],
    },
    {
      icon: <Trophy size={28} />,
      tag: 'Practica solo',
      title: 'Modo solitario',
      desc: 'Tableros de 4×4, 5×5 y 6×6 en modo clásico, infinito o explorador. A tu ritmo, mejora tus stats.',
      tint: C.lime,
      img: '/letri_happy.webp',
      features: ['3 modos · 3 tamaños', 'Sin presión de tiempo', 'Pistas y bonus words'],
    },
  ]

  return (
    <section id="modos" style={{
      padding: '120px 24px 100px',
      maxWidth: 1280, margin: '0 auto',
    }}>
      <SectionHeader
        kicker="Modos de juego"
        title={<>Cinco formas <span style={{
          background: `linear-gradient(135deg, ${C.cyan}, ${C.lime})`,
          WebkitBackgroundClip: 'text',
          WebkitTextFillColor: 'transparent',
        }}>de jugar</span></>}
        lead="Solo, contra bots, contra el reloj o contra tus amigos. Tú eliges cómo competir."
      />

      <div style={{
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))',
        gap: 28,
        marginTop: 64,
      }}>
        {modes.map((m, i) => (
          <motion.div
            key={m.title}
            initial={{ opacity: 0, y: 32 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, margin: '-80px' }}
            transition={{ duration: 0.6, delay: i * 0.1 }}
            whileHover={{ y: -8 }}
            style={{
              position: 'relative',
              background: `linear-gradient(180deg, rgba(30,41,59,0.7), rgba(15,23,42,0.7))`,
              border: `1px solid ${m.tint}33`,
              borderRadius: 28,
              padding: 32,
              backdropFilter: 'blur(16px)',
              overflow: 'hidden',
              transition: 'all 0.3s',
              boxShadow: `0 8px 32px rgba(0,0,0,0.35)`,
            }}
            onMouseEnter={e => {
              e.currentTarget.style.borderColor = `${m.tint}99`
              e.currentTarget.style.boxShadow = `0 16px 48px rgba(0,0,0,0.5), 0 0 60px ${m.tint}44`
            }}
            onMouseLeave={e => {
              e.currentTarget.style.borderColor = `${m.tint}33`
              e.currentTarget.style.boxShadow = `0 8px 32px rgba(0,0,0,0.35)`
            }}
          >
            <img
              src={m.img}
              alt=""
              style={{
                position: 'absolute',
                right: -30, top: -20,
                width: 160,
                opacity: 0.16,
                pointerEvents: 'none',
              }}
            />
            <div style={{
              width: 60, height: 60,
              borderRadius: 18,
              background: `${m.tint}22`,
              border: `1px solid ${m.tint}55`,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              color: m.tint,
              marginBottom: 22,
              boxShadow: `0 8px 24px ${m.tint}33`,
            }}>
              {m.icon}
            </div>
            <div style={{
              fontSize: 11, fontWeight: 800,
              letterSpacing: 2.5, textTransform: 'uppercase',
              color: m.tint,
              marginBottom: 8,
            }}>
              {m.tag}
            </div>
            <h3 style={{
              fontSize: 28, fontWeight: 900,
              color: C.text,
              marginBottom: 14,
              letterSpacing: 0.5,
            }}>
              {m.title}
            </h3>
            <p style={{ fontSize: 15, color: C.muted, lineHeight: 1.6, marginBottom: 24 }}>
              {m.desc}
            </p>
            <ul style={{ listStyle: 'none', padding: 0, margin: 0 }}>
              {m.features.map(f => (
                <li key={f} style={{
                  display: 'flex', alignItems: 'center', gap: 10,
                  fontSize: 14, color: C.text,
                  padding: '6px 0',
                }}>
                  <div style={{
                    width: 6, height: 6,
                    borderRadius: '50%',
                    background: m.tint,
                    boxShadow: `0 0 8px ${m.tint}`,
                    flexShrink: 0,
                  }} />
                  {f}
                </li>
              ))}
            </ul>
          </motion.div>
        ))}
      </div>
    </section>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   SHOWCASE — Mockup móvil + texto
// ═══════════════════════════════════════════════════════════════════════════════

function Showcase() {
  return (
    <section style={{
      padding: '80px 24px',
      maxWidth: 1280, margin: '0 auto',
    }}>
      <div style={{
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(360px, 1fr))',
        gap: 80,
        alignItems: 'center',
      }}>
        {/* Mockup */}
        <motion.div
          initial={{ opacity: 0, scale: 0.85 }}
          whileInView={{ opacity: 1, scale: 1 }}
          viewport={{ once: true, margin: '-80px' }}
          transition={{ duration: 0.8 }}
          style={{
            display: 'flex', justifyContent: 'center',
            position: 'relative',
          }}
        >
          <PhoneMockup />
        </motion.div>

        {/* Texto */}
        <motion.div
          initial={{ opacity: 0, x: 30 }}
          whileInView={{ opacity: 1, x: 0 }}
          viewport={{ once: true, margin: '-80px' }}
          transition={{ duration: 0.6 }}
        >
          <div style={{
            display: 'inline-flex', alignItems: 'center', gap: 8,
            padding: '6px 14px',
            borderRadius: 999,
            background: 'rgba(6,182,212,0.12)',
            border: '1px solid rgba(6,182,212,0.35)',
            color: '#67E8F9',
            fontSize: 11, fontWeight: 800,
            letterSpacing: 2, textTransform: 'uppercase',
            marginBottom: 20,
          }}>
            <Smartphone size={12} /> Diseñado para móvil
          </div>
          <h2 style={{
            fontSize: 'clamp(34px, 5vw, 52px)',
            fontWeight: 900,
            color: C.text,
            lineHeight: 1.1,
            letterSpacing: -0.5,
            marginBottom: 22,
          }}>
            Diseño moderno,<br />
            <span style={{
              background: `linear-gradient(135deg, ${C.cyan}, ${C.purple})`,
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
            }}>controles intuitivos</span>
          </h2>
          <p style={{
            fontSize: 17, color: C.muted, lineHeight: 1.65,
            marginBottom: 28, maxWidth: 480,
          }}>
            Arrastra para conectar letras o tócalas una a una. Mascota personalizada,
            efectos de sonido, hápticos, animaciones cuidadas. Una experiencia pulida
            que respeta tu tiempo.
          </p>

          <ul style={{ listStyle: 'none', padding: 0, margin: 0 }}>
            {[
              { icon: <Zap size={18} />, text: 'Tiempos de carga ultra rápidos' },
              { icon: <Heart size={18} />, text: 'Sin login obligatorio — empieza al instante' },
              { icon: <Star size={18} />, text: 'Pago único opcional para premium (no suscripción)' },
            ].map(item => (
              <li key={item.text} style={{
                display: 'flex', alignItems: 'center', gap: 14,
                padding: '12px 0',
                color: C.text, fontSize: 15,
              }}>
                <div style={{
                  width: 36, height: 36, borderRadius: 10,
                  background: `${C.cyan}22`,
                  border: `1px solid ${C.cyan}55`,
                  color: C.cyan,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  flexShrink: 0,
                }}>{item.icon}</div>
                {item.text}
              </li>
            ))}
          </ul>
        </motion.div>
      </div>
    </section>
  )
}

// Mockup de teléfono
function PhoneMockup() {
  type TileColor = 'cyan' | 'purple' | 'lime' | 'pink' | 'plain'
  const tiles: { letter: string; color: TileColor }[] = [
    { letter: 'C', color: 'cyan'   }, { letter: 'A', color: 'plain'  }, { letter: 'S', color: 'lime'   }, { letter: 'A', color: 'plain'  },
    { letter: 'P', color: 'purple' }, { letter: 'O', color: 'plain'  }, { letter: 'L', color: 'plain'  }, { letter: 'D', color: 'pink'   },
    { letter: 'I', color: 'plain'  }, { letter: 'E', color: 'lime'   }, { letter: 'A', color: 'plain'  }, { letter: 'O', color: 'plain'  },
    { letter: 'R', color: 'plain'  }, { letter: 'T', color: 'plain'  }, { letter: 'N', color: 'purple' }, { letter: 'E', color: 'cyan'   },
  ]
  const palette: Record<TileColor, string> = {
    cyan:   `linear-gradient(135deg, ${C.cyan}, #0891B2)`,
    purple: `linear-gradient(135deg, ${C.purple}, #7C3AED)`,
    lime:   `linear-gradient(135deg, ${C.lime}, #65A30D)`,
    pink:   `linear-gradient(135deg, ${C.pink}, #DB2777)`,
    plain:  `linear-gradient(135deg, rgba(99,102,241,0.5), rgba(67,56,202,0.5))`,
  }

  return (
    <div style={{
      position: 'relative',
      width: 280, height: 580,
    }}>
      {/* Glow detrás */}
      <div style={{
        position: 'absolute',
        inset: -40,
        background: `radial-gradient(circle, ${C.purple}44, transparent 60%)`,
        filter: 'blur(40px)',
        zIndex: 0,
      }} />

      {/* Marco */}
      <div style={{
        position: 'relative', zIndex: 2,
        width: '100%', height: '100%',
        borderRadius: 42,
        background: 'linear-gradient(135deg, #1E293B, #0F172A)',
        border: '8px solid #0F172A',
        boxShadow: '0 32px 80px rgba(0,0,0,0.6), inset 0 0 0 1px rgba(255,255,255,0.06)',
        padding: 6,
        overflow: 'hidden',
      }}>
        {/* Notch */}
        <div style={{
          position: 'absolute', top: 14, left: '50%',
          transform: 'translateX(-50%)',
          width: 90, height: 22,
          background: '#000',
          borderRadius: 12,
          zIndex: 10,
        }} />

        {/* Pantalla */}
        <div style={{
          width: '100%', height: '100%',
          borderRadius: 32,
          background: 'linear-gradient(180deg, #1E1B4B, #0F172A)',
          padding: '40px 20px 20px',
          display: 'flex', flexDirection: 'column',
        }}>
          {/* Header */}
          <div style={{
            display: 'flex', alignItems: 'center', justifyContent: 'space-between',
            marginBottom: 14,
            padding: '6px 4px',
          }}>
            <div style={{ fontSize: 12, color: C.muted, fontWeight: 700 }}>RONDA 2/5</div>
            <div style={{
              padding: '4px 12px',
              borderRadius: 999,
              background: `${C.lime}22`,
              border: `1px solid ${C.lime}55`,
              color: C.lime,
              fontSize: 13, fontWeight: 800,
              fontFamily: "'Righteous', sans-serif",
              letterSpacing: 1,
            }}>
              0:47
            </div>
          </div>

          {/* Scores */}
          <div style={{
            display: 'flex', gap: 6, marginBottom: 18,
          }}>
            {[
              { name: 'TÚ', pts: 124, color: C.cyan },
              { name: 'ANA', pts: 98, color: C.purple },
              { name: 'JM', pts: 87, color: C.pink },
            ].map(p => (
              <div key={p.name} style={{
                flex: 1,
                padding: '6px 8px',
                borderRadius: 10,
                background: `${p.color}1A`,
                border: `1px solid ${p.color}44`,
              }}>
                <div style={{ fontSize: 9, color: p.color, fontWeight: 800, letterSpacing: 1 }}>
                  {p.name}
                </div>
                <div style={{ fontSize: 14, color: C.text, fontWeight: 900, fontFamily: "'Righteous', sans-serif" }}>
                  {p.pts}
                </div>
              </div>
            ))}
          </div>

          {/* Tablero 4x4 */}
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(4, 1fr)',
            gap: 5,
            aspectRatio: '1 / 1',
            marginBottom: 14,
          }}>
            {tiles.map((t, i) => (
              <motion.div
                key={i}
                animate={{
                  scale: [1, 1.05, 1],
                }}
                transition={{
                  duration: 2, delay: i * 0.05,
                  repeat: Infinity, repeatDelay: 4,
                }}
                style={{
                  borderRadius: 8,
                  background: palette[t.color],
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  color: 'white',
                  fontWeight: 900,
                  fontSize: 22,
                  fontFamily: "'Righteous', sans-serif",
                  boxShadow: '0 4px 8px rgba(0,0,0,0.3), inset 0 -2px 4px rgba(0,0,0,0.2)',
                  textShadow: '0 1px 4px rgba(0,0,0,0.5)',
                }}
              >
                {t.letter}
              </motion.div>
            ))}
          </div>

          {/* Palabra actual */}
          <motion.div
            animate={{ opacity: [0.5, 1, 0.5] }}
            transition={{ duration: 2, repeat: Infinity }}
            style={{
              padding: '10px',
              borderRadius: 10,
              background: 'rgba(132,204,22,0.12)',
              border: '1px solid rgba(132,204,22,0.4)',
              textAlign: 'center',
              fontSize: 18, fontWeight: 900,
              color: C.lime,
              letterSpacing: 3,
              fontFamily: "'Righteous', sans-serif",
              marginBottom: 10,
            }}
          >
            CASA · +3
          </motion.div>

          {/* Lista palabras */}
          <div style={{
            display: 'flex', flexWrap: 'wrap', gap: 4,
            fontSize: 11, color: C.muted,
          }}>
            {['POLI', 'CALA', 'PALO', 'ORO'].map(w => (
              <span key={w} style={{
                padding: '3px 7px',
                borderRadius: 6,
                background: 'rgba(255,255,255,0.06)',
                color: C.text,
                fontWeight: 700,
              }}>{w}</span>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   FEATURES — Grid de características
// ═══════════════════════════════════════════════════════════════════════════════

function Features() {
  const features = [
    { icon: <Trophy size={22} />, title: 'Ranking global',     desc: 'Temporadas con ligas de bronce a maestro. Compite por la cima.',                           tint: C.lime },
    { icon: <Crown size={22} />,  title: 'Ligas privadas',     desc: 'Crea tu liga (premium) de 7, 14 o 30 días. Comparte el código con tu grupo.',          tint: C.purple },
    { icon: <Globe2 size={22} />, title: '7 idiomas',          desc: 'Español, inglés (US/UK), francés, alemán y portugués (BR/PT). Diccionarios reales.',     tint: C.cyan },
    { icon: <Award size={22} />,  title: '69 logros · 15 nv.', desc: 'Sistema de progresión que recompensa cada palabra encontrada.',                            tint: C.pink },
    { icon: <Zap size={22} />,    title: 'Sin login forzado',  desc: 'Empieza a jugar al instante. Crea cuenta solo si quieres sincronizar.',                   tint: C.amber },
    { icon: <Heart size={22} />,  title: 'Pago único premium', desc: 'No es suscripción. Un único pago elimina anuncios y desbloquea las ligas privadas.',     tint: C.cyan },
  ]
  return (
    <section style={{
      padding: '60px 24px 100px',
      maxWidth: 1280, margin: '0 auto',
    }}>
      <SectionHeader
        kicker="Características"
        title={<>Todo lo que necesitas<br />y nada de lo que sobra</>}
        lead="Sin tonterías. Sin trucos. Solo palabras, competición y diversión."
      />

      <div style={{
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
        gap: 18,
        marginTop: 56,
      }}>
        {features.map((f, i) => (
          <motion.div
            key={f.title}
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, margin: '-60px' }}
            transition={{ duration: 0.5, delay: i * 0.06 }}
            style={{
              padding: 26,
              borderRadius: 20,
              background: 'rgba(15,23,42,0.55)',
              border: '1px solid rgba(255,255,255,0.06)',
              display: 'flex', alignItems: 'flex-start', gap: 16,
              backdropFilter: 'blur(10px)',
              transition: 'all 0.3s',
            }}
            whileHover={{
              borderColor: `${f.tint}55`,
              y: -4,
              boxShadow: `0 12px 36px rgba(0,0,0,0.4), 0 0 32px ${f.tint}22`,
            }}
          >
            <div style={{
              width: 48, height: 48, borderRadius: 14,
              background: `${f.tint}22`,
              border: `1px solid ${f.tint}55`,
              color: f.tint,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              flexShrink: 0,
              boxShadow: `0 4px 12px ${f.tint}33`,
            }}>
              {f.icon}
            </div>
            <div>
              <div style={{ fontSize: 17, fontWeight: 800, color: C.text, marginBottom: 6 }}>
                {f.title}
              </div>
              <div style={{ fontSize: 14, color: C.muted, lineHeight: 1.55 }}>
                {f.desc}
              </div>
            </div>
          </motion.div>
        ))}
      </div>
    </section>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   PREMIUM CTA
// ═══════════════════════════════════════════════════════════════════════════════

function Premium() {
  return (
    <section style={{
      padding: '60px 24px 100px',
      maxWidth: 1100, margin: '0 auto',
    }}>
      <motion.div
        initial={{ opacity: 0, y: 32 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true, margin: '-80px' }}
        transition={{ duration: 0.7 }}
        style={{
          position: 'relative',
          padding: 'clamp(40px, 6vw, 64px) clamp(28px, 5vw, 56px)',
          borderRadius: 32,
          background: `
            radial-gradient(circle at 85% 15%, rgba(168,85,247,0.3), transparent 60%),
            radial-gradient(circle at 15% 85%, rgba(236,72,153,0.22), transparent 60%),
            linear-gradient(135deg, rgba(30,41,59,0.95), rgba(15,23,42,0.95))
          `,
          border: '1px solid rgba(168,85,247,0.35)',
          overflow: 'hidden',
          textAlign: 'center',
          boxShadow: '0 24px 64px rgba(0,0,0,0.45), 0 0 64px rgba(168,85,247,0.18)',
        }}
      >
        {/* Crown deco */}
        <motion.div
          animate={{ rotate: [0, 5, 0, -5, 0] }}
          transition={{ duration: 4, repeat: Infinity, ease: 'easeInOut' }}
          style={{
            display: 'inline-flex', alignItems: 'center', justifyContent: 'center',
            width: 72, height: 72,
            borderRadius: 20,
            background: 'linear-gradient(135deg, #FBBF24, #F59E0B)',
            color: '#0F172A',
            marginBottom: 24,
            boxShadow: '0 12px 32px rgba(251,191,36,0.4)',
          }}>
          <Crown size={36} />
        </motion.div>

        <div style={{
          display: 'inline-flex', alignItems: 'center', gap: 8,
          padding: '6px 14px',
          borderRadius: 999,
          background: 'rgba(251,191,36,0.14)',
          border: '1px solid rgba(251,191,36,0.4)',
          color: '#FBBF24',
          fontSize: 11, fontWeight: 800,
          letterSpacing: 2, textTransform: 'uppercase',
          marginBottom: 20,
        }}>
          Pago único · No es suscripción
        </div>

        <h2 style={{
          fontSize: 'clamp(32px, 5vw, 48px)',
          fontWeight: 900,
          color: C.text,
          lineHeight: 1.12,
          marginBottom: 18,
          letterSpacing: -0.5,
        }}>
          Sin anuncios.<br />Crea tus propias ligas.
        </h2>
        <p style={{
          fontSize: 17, color: C.muted, lineHeight: 1.6,
          maxWidth: 580, margin: '0 auto 36px',
        }}>
          Un único pago elimina los anuncios para siempre y desbloquea la creación de ligas privadas
          de 7, 14 o 30 días para retar a tu grupo de amigos.
        </p>

        <PlayStoreButton primary size="lg" />
      </motion.div>
    </section>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   FAQ
// ═══════════════════════════════════════════════════════════════════════════════

function FAQ() {
  const faqs = [
    {
      q: '¿Es gratis?',
      a: 'Sí. La app es gratis con anuncios. El plan premium es un único pago (no suscripción) y elimina los anuncios + desbloquea ligas privadas.',
    },
    {
      q: '¿Necesito crear cuenta?',
      a: 'No. Empieza a jugar al instante. Si quieres sincronizar tus stats entre dispositivos o subir al ranking global, puedes registrarte.',
    },
    {
      q: '¿En qué idiomas está?',
      a: 'Español, inglés (US y UK), francés, alemán y portugués (Brasil y Portugal). Cada idioma tiene su propio diccionario.',
    },
    {
      q: '¿Funciona sin internet?',
      a: 'El modo práctica, el reto diario y el modo contra bots funcionan offline una vez descargado el diccionario. El multijugador en tiempo real y los duelos requieren conexión.',
    },
    {
      q: '¿Tendrá versión para iPhone?',
      a: 'De momento solo Android. iOS está en evaluación para futuras versiones.',
    },
    {
      q: '¿Cómo se calcula la puntuación?',
      a: 'Cada palabra suma puntos según su longitud: 3 letras = 1 pt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 y 8 o más = 15 pts. Cuanto más larga, más puntúa.',
    },
  ]

  return (
    <section style={{
      padding: '60px 24px 100px',
      maxWidth: 900, margin: '0 auto',
    }}>
      <SectionHeader
        kicker="Preguntas"
        title="Preguntas frecuentes"
        lead="Si tienes alguna más, escríbenos."
      />

      <div style={{ marginTop: 48 }}>
        {faqs.map((f, i) => (
          <FaqItem key={f.q} q={f.q} a={f.a} index={i} />
        ))}
      </div>
    </section>
  )
}

function FaqItem({ q, a, index }: { q: string; a: string; index: number }) {
  const [open, setOpen] = useState(false)
  return (
    <motion.div
      initial={{ opacity: 0, y: 16 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true, margin: '-60px' }}
      transition={{ duration: 0.4, delay: index * 0.05 }}
      style={{
        marginBottom: 12,
        borderRadius: 16,
        background: 'rgba(15,23,42,0.5)',
        border: `1px solid ${open ? 'rgba(168,85,247,0.35)' : 'rgba(255,255,255,0.06)'}`,
        overflow: 'hidden',
        transition: 'all 0.25s',
      }}
    >
      <button
        onClick={() => setOpen(o => !o)}
        style={{
          width: '100%',
          padding: '20px 24px',
          background: 'transparent',
          border: 'none',
          color: C.text,
          fontSize: 16, fontWeight: 700,
          textAlign: 'left',
          cursor: 'pointer',
          display: 'flex', alignItems: 'center', justifyContent: 'space-between',
          gap: 16,
        }}
      >
        {q}
        <ChevronDown
          size={20}
          style={{
            transform: open ? 'rotate(180deg)' : 'rotate(0deg)',
            transition: 'transform 0.25s',
            color: open ? C.purple : C.muted,
            flexShrink: 0,
          }}
        />
      </button>
      <motion.div
        initial={false}
        animate={{ height: open ? 'auto' : 0, opacity: open ? 1 : 0 }}
        transition={{ duration: 0.3, ease: [0.16, 1, 0.3, 1] }}
        style={{ overflow: 'hidden' }}
      >
        <div style={{
          padding: '0 24px 22px',
          color: C.muted,
          fontSize: 15,
          lineHeight: 1.6,
        }}>
          {a}
        </div>
      </motion.div>
    </motion.div>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   FINAL CTA
// ═══════════════════════════════════════════════════════════════════════════════

function FinalCTA() {
  return (
    <section style={{
      position: 'relative',
      padding: '120px 24px 140px',
      overflow: 'hidden',
      background: `
        radial-gradient(circle at 50% 50%, rgba(132,204,22,0.18), transparent 70%),
        linear-gradient(180deg, transparent, rgba(6,182,212,0.06))
      `,
    }}>
      <div style={{
        maxWidth: 900, margin: '0 auto',
        textAlign: 'center',
        position: 'relative', zIndex: 2,
      }}>
        <motion.img
          src="/letri_champion.webp"
          alt=""
          initial={{ opacity: 0, scale: 0.8 }}
          whileInView={{ opacity: 1, scale: 1 }}
          viewport={{ once: true }}
          animate={{ y: [0, -12, 0] }}
          transition={{
            y: { duration: 4, repeat: Infinity, ease: 'easeInOut' },
            opacity: { duration: 0.6 },
            scale: { duration: 0.6 },
          }}
          style={{
            width: 160,
            marginBottom: 28,
            filter: 'drop-shadow(0 20px 40px rgba(168,85,247,0.5))',
          }}
        />

        <motion.h2
          initial={{ opacity: 0, y: 24 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          transition={{ duration: 0.6 }}
          style={{
            fontFamily: "'Righteous', sans-serif",
            fontSize: 'clamp(40px, 6.5vw, 80px)',
            fontWeight: 900,
            color: C.text,
            lineHeight: 1.05,
            letterSpacing: 1,
            marginBottom: 24,
          }}
        >
          ¿Listo para<br />
          <span style={{
            background: `linear-gradient(135deg, ${C.cyan} 0%, ${C.lime} 50%, ${C.purple} 100%)`,
            WebkitBackgroundClip: 'text',
            WebkitTextFillColor: 'transparent',
          }}>encontrar palabras?</span>
        </motion.h2>

        <motion.p
          initial={{ opacity: 0, y: 16 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          transition={{ duration: 0.6, delay: 0.1 }}
          style={{
            fontSize: 18, color: C.muted,
            lineHeight: 1.6,
            maxWidth: 560, margin: '0 auto 40px',
          }}
        >
          Descarga LETRIXA gratis en tu Android. Sin login, sin esperas, sin tonterías.
        </motion.p>

        <motion.div
          initial={{ opacity: 0, y: 16 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          transition={{ duration: 0.6, delay: 0.2 }}
          style={{ display: 'inline-flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}
        >
          <PlayStoreButton primary size="lg" />
          {RELEASE_SOON && (
            <p style={{ fontSize: 13, color: C.muted, marginTop: 8 }}>
              Lanzamiento muy pronto · Suscríbete a las novedades en{' '}
              <a href="mailto:letrixagame@gmail.com" style={{ color: C.cyan, textDecoration: 'none' }}>
                letrixagame@gmail.com
              </a>
            </p>
          )}
        </motion.div>
      </div>
    </section>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   HELPERS
// ═══════════════════════════════════════════════════════════════════════════════

function SectionHeader({
  kicker, title, lead,
}: { kicker: string; title: React.ReactNode; lead: string }) {
  return (
    <div style={{ textAlign: 'center', maxWidth: 720, margin: '0 auto' }}>
      <motion.div
        initial={{ opacity: 0, y: 12 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true }}
        transition={{ duration: 0.4 }}
        style={{
          display: 'inline-block',
          fontSize: 12, fontWeight: 800,
          letterSpacing: 3, textTransform: 'uppercase',
          color: C.lime,
          padding: '6px 12px',
          borderRadius: 999,
          background: 'rgba(132,204,22,0.1)',
          border: '1px solid rgba(132,204,22,0.3)',
          marginBottom: 18,
        }}
      >
        {kicker}
      </motion.div>
      <motion.h2
        initial={{ opacity: 0, y: 16 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true }}
        transition={{ duration: 0.5, delay: 0.1 }}
        style={{
          fontSize: 'clamp(34px, 5vw, 52px)',
          fontWeight: 900,
          color: C.text,
          lineHeight: 1.1,
          letterSpacing: -0.5,
          margin: 0,
        }}
      >
        {title}
      </motion.h2>
      <motion.p
        initial={{ opacity: 0, y: 12 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true }}
        transition={{ duration: 0.5, delay: 0.2 }}
        style={{
          fontSize: 17, color: C.muted,
          marginTop: 16,
          lineHeight: 1.55,
        }}
      >
        {lead}
      </motion.p>
    </div>
  )
}

// ═══════════════════════════════════════════════════════════════════════════════
//   PÁGINA
// ═══════════════════════════════════════════════════════════════════════════════

export default function Home() {
  return (
    <>
      <Hero />
      <StatsBar />
      <Modes />
      <Showcase />
      <Features />
      <Premium />
      <FAQ />
      <FinalCTA />
    </>
  )
}
