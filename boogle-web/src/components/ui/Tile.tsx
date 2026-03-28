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

const tileDimensions: Record<BoardSize, { size: string; fontSize: string }> = {
  4: { size: 'clamp(64px, 9vw, 100px)',  fontSize: 'clamp(20px, 2.4vw, 32px)' },
  5: { size: 'clamp(54px, 7.5vw, 84px)', fontSize: 'clamp(17px, 2vw, 26px)'   },
  6: { size: 'clamp(46px, 6.5vw, 72px)', fontSize: 'clamp(14px, 1.7vw, 22px)' },
}

const stateStyles: Record<TileState, React.CSSProperties> = {
  normal: {
    background: 'linear-gradient(145deg, rgba(30,30,65,0.9) 0%, rgba(18,18,45,0.95) 100%)',
    border: '1.5px solid rgba(255,255,255,0.09)',
    color: '#eef0f8',
    boxShadow: '0 2px 8px rgba(0,0,0,0.4), inset 0 1px 0 rgba(255,255,255,0.08)',
  },
  selected: {
    background: 'linear-gradient(145deg, #2ec4b6 0%, #1a9e93 100%)',
    border: '1.5px solid rgba(46,196,182,0.9)',
    color: '#041a18',
    boxShadow:
      '0 0 0 3px rgba(46,196,182,0.25), 0 0 24px rgba(46,196,182,0.5), 0 4px 12px rgba(0,0,0,0.3)',
  },
  path: {
    background: 'linear-gradient(145deg, rgba(99,200,255,0.2) 0%, rgba(15,52,96,0.9) 100%)',
    border: '1.5px solid rgba(99,200,255,0.55)',
    color: '#63c8ff',
    boxShadow: '0 0 12px rgba(99,200,255,0.25), inset 0 1px 0 rgba(99,200,255,0.15)',
  },
  found: {
    background: 'rgba(6,214,160,0.07)',
    border: '1.5px solid rgba(6,214,160,0.18)',
    color: 'rgba(238,240,248,0.3)',
    textDecoration: 'line-through',
  },
  invalid: {
    background: 'rgba(230,57,70,0.18)',
    border: '1.5px solid rgba(230,57,70,0.55)',
    color: '#e63946',
    boxShadow: '0 0 16px rgba(230,57,70,0.3)',
  },
}

export function Tile({ letter, row, col, state, boardSize, onSelect, isInPath, pathIndex }: TileProps) {
  const { size, fontSize } = tileDimensions[boardSize]

  return (
    <motion.button
      style={{
        width: size,
        height: size,
        fontSize,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        borderRadius: 14,
        fontFamily: 'Righteous, cursive',
        fontWeight: 700,
        cursor: 'pointer',
        userSelect: 'none',
        position: 'relative',
        transition: 'background 0.15s, border-color 0.15s, box-shadow 0.15s',
        ...stateStyles[state],
      }}
      onClick={() => onSelect(row, col)}
      whileTap={{ scale: 0.9 }}
      animate={
        state === 'selected'
          ? { scale: 1.08 }
          : state === 'invalid'
            ? { x: [0, -6, 6, -4, 4, 0] }
            : { scale: 1, x: 0 }
      }
      transition={
        state === 'invalid'
          ? { duration: 0.4, ease: 'easeOut' }
          : { type: 'spring', stiffness: 400, damping: 22 }
      }
    >
      {letter}
      {isInPath && pathIndex !== undefined && state !== 'invalid' && (
        <span
          style={{
            position: 'absolute',
            top: -4,
            right: -4,
            width: 16,
            height: 16,
            background: state === 'selected' ? '#041a18' : '#2ec4b6',
            color: state === 'selected' ? '#2ec4b6' : '#000',
            fontSize: 9,
            fontWeight: 800,
            borderRadius: '50%',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          {pathIndex + 1}
        </span>
      )}
    </motion.button>
  )
}
