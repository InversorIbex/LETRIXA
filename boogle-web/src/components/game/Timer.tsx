import clsx from 'clsx'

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

  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex justify-between items-center">
        <span className="text-brand-muted text-xs">Tiempo</span>
        <span className={clsx(
          'font-display text-xl font-bold',
          isLow ? 'text-red-400 animate-pulse' : isMed ? 'text-brand-amber' : 'text-brand-text'
        )}>
          {infinite ? '∞' : timeStr}
        </span>
      </div>
      <div className="h-2 bg-brand-surface rounded-full overflow-hidden">
        <div
          className={clsx(
            'h-full rounded-full transition-all duration-1000',
            isLow ? 'bg-red-500' : isMed ? 'bg-brand-amber' : 'bg-brand-cyan'
          )}
          style={{ width: `${pct}%` }}
        />
      </div>
    </div>
  )
}
