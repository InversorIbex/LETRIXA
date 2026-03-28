interface TimerProps {
  timeRemaining: number
  totalTime: number
  infinite?: boolean
}

export function Timer({ timeRemaining, totalTime, infinite }: TimerProps) {
  const pct = infinite ? 100 : Math.max(0, (timeRemaining / totalTime) * 100)
  const mins = Math.floor(timeRemaining / 60)
  const secs = timeRemaining % 60
  const timeStr = `${mins}:${secs.toString().padStart(2, '0')}`
  const isLow = !infinite && timeRemaining <= 10
  const isMed = !infinite && timeRemaining <= 30 && timeRemaining > 10

  const timeColor = isLow ? 'var(--c-pink)' : isMed ? 'var(--c-amber)' : 'var(--c-cyan)'

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: '100%' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <span style={{ fontSize: 11, color: 'var(--c-muted)', fontWeight: 600, letterSpacing: '1px', textTransform: 'uppercase' }}>
          Tiempo
        </span>
        <span
          style={{
            fontFamily: 'Righteous, cursive',
            fontSize: 28,
            fontWeight: 700,
            color: timeColor,
            fontVariantNumeric: 'tabular-nums',
            animation: isLow ? 'timer-pulse 0.6s ease-in-out infinite' : isMed ? 'timer-pulse 1.2s ease-in-out infinite' : 'none',
            textShadow: isLow ? `0 0 20px rgba(230,57,70,0.6)` : isMed ? `0 0 16px rgba(255,159,28,0.4)` : 'none',
            transition: 'color 0.5s',
          }}
        >
          {infinite ? '∞' : timeStr}
        </span>
      </div>

      {/* Progress bar */}
      <div style={{
        height: 6,
        background: 'rgba(255,255,255,0.06)',
        borderRadius: 3,
        overflow: 'hidden',
        position: 'relative',
      }}>
        <div
          style={{
            height: '100%',
            width: `${pct}%`,
            borderRadius: 3,
            backgroundImage: 'linear-gradient(90deg, var(--c-pink), var(--c-amber), var(--c-cyan))',
            backgroundSize: '200% 100%',
            backgroundPosition: `${100 - pct}% 0`,
            transition: 'width 1s linear',
            boxShadow: isLow ? '0 0 8px rgba(230,57,70,0.6)' : '0 0 6px rgba(46,196,182,0.3)',
          }}
        />
      </div>
    </div>
  )
}
