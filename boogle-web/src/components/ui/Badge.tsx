import clsx from 'clsx'
import type { ReactNode } from 'react'

interface BadgeProps {
  children: ReactNode
  variant?: 'default' | 'premium' | 'success' | 'warning'
  size?: 'sm' | 'md'
}

export function Badge({ children, variant = 'default', size = 'md' }: BadgeProps) {
  const variants = {
    default: 'bg-brand-surface text-brand-muted border-white/10',
    premium: 'bg-brand-gold/20 text-brand-gold border-brand-gold/30',
    success: 'bg-green-500/20 text-green-400 border-green-500/30',
    warning: 'bg-brand-amber/20 text-brand-amber border-brand-amber/30',
  }
  const sizes = {
    sm: 'text-xs px-2 py-0.5',
    md: 'text-sm px-3 py-1',
  }
  return (
    <span className={clsx('inline-flex items-center gap-1 rounded-full border font-semibold', variants[variant], sizes[size])}>
      {children}
    </span>
  )
}
