import { useState } from 'react'

interface TutorialStep {
  icon: string
  title: string
  description: string
}

interface TutorialMode {
  title: string
  icon: string
  color: string
  steps: TutorialStep[]
}

const TUTORIALS: Record<string, TutorialMode> = {
  individual: {
    title: 'Modo Individual',
    icon: '⚔️',
    color: '#2ec4b6',
    steps: [
      {
        icon: '🎯',
        title: 'Objetivo',
        description: 'Encuentra todas las palabras que puedas conectando letras adyacentes en el tablero. Las letras pueden conectarse horizontal, vertical o diagonalmente.',
      },
      {
        icon: '⏱️',
        title: 'Modo Clásico',
        description: 'Tienes tiempo limitado para encontrar el máximo de palabras. El tablero es de 4×4, 5×5 o 6×6 según elijas. Cuantas más letras tenga la palabra, más puntos obtienes.',
      },
      {
        icon: '∞',
        title: 'Modo Infinito',
        description: 'Sin límite de tiempo. Juega a tu ritmo, cambia de tablero cuando quieras y acumula puntos sin presión.',
      },
      {
        icon: '🔍',
        title: 'Modo Explorador',
        description: 'Tu misión es encontrar TODAS las palabras posibles del tablero. Al pulsar "Finalizar" verás cuáles encontraste y cuáles te faltaron.',
      },
      {
        icon: '📏',
        title: 'Puntuación',
        description: '3 letras = 1 pt · 4 letras = 2 pts · 5 letras = 4 pts · 6 letras = 7 pts · 7 letras = 11 pts · 8+ letras = 16 pts',
      },
    ],
  },

  multiplayer: {
    title: 'Multijugador',
    icon: '🏆',
    color: '#06d6a0',
    steps: [
      {
        icon: '🎯',
        title: 'Objetivo',
        description: 'Compite en tiempo real contra otros jugadores. Todos ven el mismo tablero. Gana quien más puntos acumule antes de que termine el tiempo.',
      },
      {
        icon: '🏠',
        title: 'Crear sala',
        description: 'Crea una sala y comparte el código de 6 caracteres con tus amigos. También puedes compartir el enlace directo. Puedes jugar con hasta 4 jugadores.',
      },
      {
        icon: '🚪',
        title: 'Unirse a sala',
        description: 'Introduce el código de 6 caracteres que te comparta el anfitrión, o usa el enlace directo para entrar automáticamente.',
      },
      {
        icon: '⚡',
        title: 'Durante la partida',
        description: 'El ranking se actualiza en tiempo real. Todos ven las puntuaciones de los demás mientras juegan. ¡La presión es parte del juego!',
      },
      {
        icon: '🎁',
        title: 'Usuarios gratuitos',
        description: 'Los usuarios gratuitos pueden crear hasta 10 partidas multijugador por día. Los usuarios Premium tienen partidas ilimitadas.',
      },
    ],
  },

  daily: {
    title: 'Reto Diario',
    icon: '📅',
    color: '#ff9f1c',
    steps: [
      {
        icon: '🎯',
        title: 'Objetivo',
        description: 'Adivina la palabra secreta de 7 letras del día. Cada día hay una palabra diferente, y es la misma para todos los jugadores del mundo.',
      },
      {
        icon: '🎲',
        title: 'Cómo jugar',
        description: 'Selecciona 7 letras adyacentes del tablero para formar tu intento. Las letras deben estar conectadas (horizontal, vertical o diagonal).',
      },
      {
        icon: '🟩🟨⬜',
        title: 'Código de colores',
        description: '🟩 Verde: letra correcta en posición correcta · 🟨 Amarillo: letra existe pero en otra posición · ⬜ Gris: la letra no está en la palabra.',
      },
      {
        icon: '5️⃣',
        title: 'Intentos',
        description: 'Tienes 5 intentos para adivinar la palabra. No hay límite de tiempo. Piensa bien cada intento usando las pistas de los colores anteriores.',
      },
      {
        icon: '🔥',
        title: 'Racha diaria',
        description: 'Juega cada día para mantener tu racha. Si te saltas un día, la racha se rompe. ¡Los jugadores con más racha son los más constantes!',
      },
    ],
  },
}

export function TutorialModal({
  mode,
  onClose,
}: {
  mode: 'individual' | 'multiplayer' | 'daily' | null
  onClose: () => void
}) {
  const [step, setStep] = useState(0)

  // Reset step when mode changes
  if (!mode) return null
  const tutorial = TUTORIALS[mode]
  const currentStep = tutorial.steps[step]
  const isLast = step === tutorial.steps.length - 1

  return (
    <div
      style={{
        position: 'fixed', inset: 0, zIndex: 100,
        background: 'rgba(7,7,20,0.88)',
        backdropFilter: 'blur(16px)',
        display: 'flex', alignItems: 'center', justifyContent: 'center',
        padding: 24,
      }}
      onClick={e => { if (e.target === e.currentTarget) onClose() }}
    >
      <div style={{
        maxWidth: 480, width: '100%',
        background: 'rgba(18,18,40,0.97)',
        border: `1px solid ${tutorial.color}30`,
        borderRadius: 28,
        boxShadow: `0 32px 80px rgba(0,0,0,0.6), 0 0 0 1px ${tutorial.color}15`,
        overflow: 'hidden',
        animation: 'scale-in 0.3s cubic-bezier(0.34,1.56,0.64,1) both',
      }}>
        {/* Header */}
        <div style={{
          padding: '28px 32px 24px',
          background: `linear-gradient(135deg, ${tutorial.color}10, transparent)`,
          borderBottom: '1px solid rgba(255,255,255,0.05)',
          display: 'flex', alignItems: 'center', gap: 16,
        }}>
          <div style={{
            width: 56, height: 56, borderRadius: 16, flexShrink: 0,
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontSize: 28,
            background: `${tutorial.color}15`,
            border: `1px solid ${tutorial.color}30`,
          }}>
            {tutorial.icon}
          </div>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: 'Righteous, cursive', fontSize: 22, color: 'var(--c-text)' }}>
              {tutorial.title}
            </div>
            <div style={{ fontSize: 13, color: 'var(--c-muted)', marginTop: 2 }}>
              Paso {step + 1} de {tutorial.steps.length}
            </div>
          </div>
          <button onClick={onClose} style={{
            width: 36, height: 36, borderRadius: 10,
            background: 'rgba(255,255,255,0.05)',
            border: '1px solid rgba(255,255,255,0.08)',
            color: 'var(--c-muted)', fontSize: 20, cursor: 'pointer',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            lineHeight: 1,
          }}>
            ×
          </button>
        </div>

        {/* Barra de progreso por pasos */}
        <div style={{ display: 'flex', gap: 4, padding: '16px 32px 0' }}>
          {tutorial.steps.map((_, i) => (
            <div
              key={i}
              onClick={() => setStep(i)}
              style={{
                flex: 1, height: 3, borderRadius: 2, cursor: 'pointer',
                background: i <= step ? tutorial.color : 'rgba(255,255,255,0.08)',
                transition: 'background 0.3s ease',
              }}
            />
          ))}
        </div>

        {/* Contenido del paso — key re-anima al cambiar paso */}
        <div
          key={step}
          style={{
            padding: '32px',
            minHeight: 220,
            animation: 'fade-in 0.3s ease-out both',
          }}
        >
          <div style={{ fontSize: 48, marginBottom: 20, textAlign: 'center' }}>
            {currentStep.icon}
          </div>
          <h3 style={{
            fontFamily: 'Righteous, cursive', fontSize: 22,
            color: tutorial.color, marginBottom: 14, textAlign: 'center',
          }}>
            {currentStep.title}
          </h3>
          <p style={{
            fontSize: 16, color: 'var(--c-muted)', lineHeight: 1.7,
            textAlign: 'center', margin: 0,
          }}>
            {currentStep.description}
          </p>
        </div>

        {/* Footer — navegación */}
        <div style={{
          padding: '0 32px 28px',
          display: 'flex', gap: 12, alignItems: 'center',
        }}>
          <button
            onClick={() => setStep(s => Math.max(0, s - 1))}
            disabled={step === 0}
            style={{
              padding: '12px 20px',
              background: 'rgba(255,255,255,0.05)',
              border: '1px solid rgba(255,255,255,0.08)',
              borderRadius: 12,
              color: step === 0 ? 'var(--c-muted-2)' : 'var(--c-muted)',
              fontSize: 15, cursor: step === 0 ? 'default' : 'pointer',
              transition: 'all 0.2s ease',
            }}
          >
            ← Anterior
          </button>

          <div style={{ flex: 1 }} />

          {isLast ? (
            <button onClick={onClose} style={{
              padding: '12px 28px',
              background: `linear-gradient(135deg, ${tutorial.color}, ${tutorial.color}cc)`,
              border: 'none', borderRadius: 12,
              fontFamily: 'Righteous, cursive', fontSize: 16,
              color: tutorial.color === '#2ec4b6' ? '#041a18' : '#fff',
              cursor: 'pointer',
              boxShadow: `0 4px 16px ${tutorial.color}40`,
            }}>
              ¡Entendido! 🎮
            </button>
          ) : (
            <button onClick={() => setStep(s => s + 1)} style={{
              padding: '12px 28px',
              background: `${tutorial.color}15`,
              border: `1px solid ${tutorial.color}30`,
              borderRadius: 12, fontSize: 15,
              color: tutorial.color, cursor: 'pointer',
              transition: 'all 0.2s ease',
            }}>
              Siguiente →
            </button>
          )}
        </div>
      </div>
    </div>
  )
}
