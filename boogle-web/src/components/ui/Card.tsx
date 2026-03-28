import type { ReactNode, HTMLAttributes } from 'react'
import clsx from 'clsx'

type AccentColor = 'cyan' | 'green' | 'amber' | 'pink' | 'gold' | 'none'

interface CardProps extends HTMLAttributes<HTMLDivElement> {
  variant?: 'default' | 'elevated' | 'interactive'
  accentColor?: AccentColor
  children: ReactNode
}

const accentBorderTop: Record<AccentColor, string> = {
  cyan:  '2px solid rgba(46,196,182,0.5)',
  green: '2px solid rgba(6,214,160,0.5)',
  amber: '2px solid rgba(255,159,28,0.5)',
  pink:  '2px solid rgba(230,57,70,0.5)',
  gold:  '2px solid rgba(255,215,0,0.5)',
  none:  'none',
}

const accentShadow: Record<AccentColor, string> = {
  cyan:  '0 0 30px rgba(46,196,182,0.06)',
  green: '0 0 30px rgba(6,214,160,0.06)',
  amber: '0 0 30px rgba(255,159,28,0.06)',
  pink:  '0 0 30px rgba(230,57,70,0.06)',
  gold:  '0 0 30px rgba(255,215,0,0.06)',
  none:  '',
}

export function Card({
  variant = 'default',
  accentColor = 'none',
  children,
  className,
  style,
  ...props
}: CardProps) {
  const baseStyle: React.CSSProperties = {
    background: 'rgba(22,22,42,0.8)',
    border: '1px solid rgba(255,255,255,0.06)',
    borderRadius: '20px',
    backdropFilter: 'blur(12px)',
    WebkitBackdropFilter: 'blur(12px)',
    boxShadow: `0 4px 24px rgba(0,0,0,0.4), inset 0 1px 0 rgba(255,255,255,0.05)${accentColor !== 'none' ? ', ' + accentShadow[accentColor] : ''}`,
    padding: '24px',
  }

  if (accentColor !== 'none') {
    baseStyle.borderTop = accentBorderTop[accentColor]
  }

  if (variant === 'elevated') {
    baseStyle.boxShadow = `0 8px 32px rgba(0,0,0,0.5), inset 0 1px 0 rgba(255,255,255,0.08)${accentColor !== 'none' ? ', ' + accentShadow[accentColor] : ''}`
  }

  const isInteractive = variant === 'interactive'

  return (
    <div
      className={clsx(isInteractive && 'card-interactive', className)}
      style={{
        ...baseStyle,
        ...(isInteractive ? { cursor: 'pointer', transition: 'all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1)' } : {}),
        ...style,
      }}
      {...props}
    >
      {children}
    </div>
  )
}
