import { motion } from 'framer-motion'
import { Loader2 } from 'lucide-react'
import clsx from 'clsx'
import type { ReactNode, ButtonHTMLAttributes } from 'react'

type SafeButtonHTMLAttributes = Omit<
  ButtonHTMLAttributes<HTMLButtonElement>,
  'onDrag' | 'onDragEnd' | 'onDragEnter' | 'onDragExit' | 'onDragLeave' |
  'onDragOver' | 'onDragStart' | 'onDrop' | 'onAnimationStart'
>

interface ButtonProps extends SafeButtonHTMLAttributes {
  variant?: 'primary' | 'secondary' | 'danger' | 'ghost' | 'premium'
  size?: 'sm' | 'md' | 'lg'
  loading?: boolean
  children: ReactNode
}

const styles: Record<string, React.CSSProperties> = {
  primary: {
    background: 'linear-gradient(135deg, #2ec4b6 0%, #1a9e93 100%)',
    boxShadow: '0 4px 20px rgba(46,196,182,0.35), 0 0 0 1px rgba(46,196,182,0.2)',
  },
  secondary: {
    background: 'transparent',
    border: '1px solid rgba(46,196,182,0.5)',
    color: '#2ec4b6',
  },
  danger: {
    background: 'linear-gradient(135deg, #e63946 0%, #c1121f 100%)',
    boxShadow: '0 4px 20px rgba(230,57,70,0.3)',
  },
  ghost: {
    background: 'transparent',
    color: 'rgba(232,232,240,0.7)',
  },
  premium: {
    background: 'linear-gradient(135deg, #ff9f1c 0%, #e63946 100%)',
    boxShadow: '0 4px 20px rgba(255,159,28,0.35), 0 0 0 1px rgba(255,159,28,0.2)',
  },
}


const textColor: Record<string, string> = {
  primary: '#000000',
  secondary: '#2ec4b6',
  danger: '#ffffff',
  ghost: 'rgba(232,232,240,0.8)',
  premium: '#ffffff',
}

const sizes = {
  sm: { padding: '6px 14px', fontSize: '13px', borderRadius: '10px', fontWeight: 700 },
  md: { padding: '10px 22px', fontSize: '15px', borderRadius: '12px', fontWeight: 700 },
  lg: { padding: '14px 30px', fontSize: '17px', borderRadius: '14px', fontWeight: 700 },
}

export function Button({
  variant = 'primary',
  size = 'md',
  loading,
  children,
  className,
  disabled,
  style,
  ...props
}: ButtonProps) {
  const isDisabled = disabled || loading

  return (
    <motion.button
      whileHover={!isDisabled ? { y: -1 } : {}}
      whileTap={!isDisabled ? { scale: 0.97 } : {}}
      transition={{ duration: 0.15 }}
      style={{
        ...styles[variant],
        ...sizes[size],
        color: textColor[variant],
        letterSpacing: '0.3px',
        display: 'inline-flex',
        alignItems: 'center',
        justifyContent: 'center',
        gap: '8px',
        border: variant === 'secondary' ? '1px solid rgba(46,196,182,0.5)' : 'none',
        cursor: isDisabled ? 'not-allowed' : 'pointer',
        opacity: isDisabled ? 0.4 : 1,
        transition: 'all 0.2s ease',
        outline: 'none',
        ...style,
      }}
      className={clsx('font-bold', className)}
      disabled={isDisabled}
      {...props}
    >
      {loading && <Loader2 size={16} style={{ animation: 'spin 1s linear infinite' }} />}
      {children}
    </motion.button>
  )
}
