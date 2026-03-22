import clsx from 'clsx'
import { motion } from 'framer-motion'
import type { TileState, BoardSize } from '../../types/game'

interface TileProps {
  letter: string
  row: number
  col: number
  state: TileState
  boardSize: BoardSize
  onSelect: (row: number, col: number) => void
  isInPath?: boolean
  pathIndex?: number
}

const tileSizes: Record<BoardSize, string> = {
  4: 'w-[72px] h-[72px] text-2xl md:w-20 md:h-20 md:text-3xl',
  5: 'w-[58px] h-[58px] text-xl md:w-[68px] md:h-[68px] md:text-2xl',
  6: 'w-[48px] h-[48px] text-lg md:w-[56px] md:h-[56px] md:text-xl',
}

export function Tile({ letter, row, col, state, boardSize, onSelect, isInPath, pathIndex }: TileProps) {
  const stateClasses = {
    normal: 'bg-brand-card border-white/10 text-brand-text hover:border-brand-cyan/40 hover:bg-brand-surface',
    selected: 'bg-brand-cyan border-brand-cyan text-black scale-105 shadow-lg shadow-brand-cyan/30',
    path: 'bg-brand-accent border-brand-blue text-brand-blue',
    found: 'bg-green-900/40 border-green-700/30 text-green-400 opacity-60',
    invalid: 'bg-red-900/30 border-red-500/40 text-red-400 animate-shake',
  }

  return (
    <motion.button
      className={clsx(
        'relative flex items-center justify-center rounded-xl border-2 font-display font-bold cursor-pointer select-none transition-all duration-150',
        tileSizes[boardSize],
        stateClasses[state]
      )}
      onClick={() => onSelect(row, col)}
      whileTap={{ scale: 0.92 }}
      animate={state === 'selected' ? { scale: 1.05 } : { scale: 1 }}
      transition={{ type: 'spring', stiffness: 400, damping: 20 }}
    >
      {letter}
      {isInPath && pathIndex !== undefined && (
        <span className="absolute -top-1 -right-1 w-4 h-4 bg-brand-cyan text-black text-[9px] font-bold rounded-full flex items-center justify-center">
          {pathIndex + 1}
        </span>
      )}
    </motion.button>
  )
}
