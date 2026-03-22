import clsx from 'clsx'
import type { ReactNode, HTMLAttributes } from 'react'

interface CardProps extends HTMLAttributes<HTMLDivElement> {
  variant?: 'default' | 'elevated' | 'interactive'
  children: ReactNode
}

export function Card({ variant = 'default', children, className, ...props }: CardProps) {
  const base = 'rounded-2xl border'
  const variants = {
    default: 'bg-brand-card border-white/6 p-4',
    elevated: 'bg-brand-card border-white/10 p-5 shadow-lg shadow-black/20',
    interactive: 'bg-brand-card border-white/6 p-4 cursor-pointer hover:-translate-y-1 hover:border-brand-cyan/30 transition-all duration-200',
  }
  return (
    <div className={clsx(base, variants[variant], className)} {...props}>
      {children}
    </div>
  )
}
