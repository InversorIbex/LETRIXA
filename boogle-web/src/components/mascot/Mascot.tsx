import { motion } from 'framer-motion'
import type { Easing } from 'framer-motion'
import clsx from 'clsx'

interface MascotProps {
  variant?: 'happy' | 'celebrating' | 'thinking'
  size?: 'sm' | 'md' | 'lg'
  className?: string
}

const sizes = {
  sm: 'w-16 h-16',
  md: 'w-24 h-24',
  lg: 'w-40 h-40',
}

const animations = {
  happy: {
    animate: { y: [0, -8, 0] },
    transition: { duration: 3, repeat: Infinity, ease: 'easeInOut' as Easing },
  },
  celebrating: {
    animate: { y: [0, -16, 0], rotate: [0, 5, -5, 0] },
    transition: { duration: 0.6, repeat: Infinity },
  },
  thinking: {
    animate: { rotate: [0, 3, -3, 0] },
    transition: { duration: 2, repeat: Infinity },
  },
}

export function Mascot({ variant = 'happy', size = 'md', className }: MascotProps) {
  const anim = animations[variant]
  return (
    <motion.div
      className={clsx(sizes[size], 'flex items-center justify-center', className)}
      animate={anim.animate}
      transition={anim.transition}
    >
      <img
        src="/letri_happy.webp"
        alt="Letri mascota"
        className="w-full h-full object-contain"
        onError={(e) => {
          (e.target as HTMLImageElement).style.display = 'none'
        }}
      />
    </motion.div>
  )
}
