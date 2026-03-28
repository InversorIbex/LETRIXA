import { useRef, useCallback } from 'react'
import { Tile } from '../ui/Tile'
import type { BoardSize, TileState } from '../../types/game'
import clsx from 'clsx'

interface BoardProps {
  board: string[][]
  boardSize: BoardSize
  currentPath: [number, number][]
  foundWordPaths?: [number, number][][]
  isInvalidFlash?: boolean
  showFoundHighlight?: boolean
  onSelectTile: (row: number, col: number) => void
  className?: string
}

function getTileState(
  row: number,
  col: number,
  currentPath: [number, number][],
  foundWordPaths: [number, number][][],
  isInvalidFlash: boolean,
  showFoundHighlight: boolean
): { state: TileState; isInPath: boolean; pathIndex: number } {
  const pathIdx = currentPath.findIndex(([r, c]) => r === row && c === col)
  if (pathIdx !== -1) {
    if (isInvalidFlash) {
      return { state: 'invalid', isInPath: true, pathIndex: pathIdx }
    }
    return {
      state: pathIdx === currentPath.length - 1 ? 'selected' : 'path',
      isInPath: true,
      pathIndex: pathIdx,
    }
  }
  const isFound = showFoundHighlight && foundWordPaths.some(path => path.some(([r, c]) => r === row && c === col))
  return { state: isFound ? 'found' : 'normal', isInPath: false, pathIndex: -1 }
}

const gapPx: Record<BoardSize, number> = { 4: 8, 5: 6, 6: 4 }

export function Board({
  board,
  boardSize,
  currentPath,
  foundWordPaths = [],
  isInvalidFlash = false,
  showFoundHighlight = false,
  onSelectTile,
  className,
}: BoardProps) {
  const svgRef = useRef<SVGSVGElement>(null)
  const containerRef = useRef<HTMLDivElement>(null)

  const getTileCenter = useCallback((row: number, col: number): [number, number] => {
    if (!containerRef.current) return [0, 0]
    const container = containerRef.current
    const tiles = container.querySelectorAll('[data-tile]')
    const tile = Array.from(tiles).find(t => {
      const [r, c] = (t.getAttribute('data-tile') ?? '').split(',').map(Number)
      return r === row && c === col
    }) as HTMLElement | undefined
    if (!tile) return [0, 0]
    const containerRect = container.getBoundingClientRect()
    const tileRect = tile.getBoundingClientRect()
    return [
      tileRect.left - containerRect.left + tileRect.width / 2,
      tileRect.top - containerRect.top + tileRect.height / 2,
    ]
  }, [])

  const pathPoints = currentPath
    .map(([r, c]) => getTileCenter(r, c))
    .map(([x, y]) => `${x},${y}`)
    .join(' ')

  return (
    <div ref={containerRef} className={clsx('relative', className)}>
      <svg
        ref={svgRef}
        className="absolute inset-0 pointer-events-none z-10"
        style={{ width: '100%', height: '100%' }}
      >
        {currentPath.length > 1 && !isInvalidFlash && (
          <polyline
            points={pathPoints}
            fill="none"
            stroke="rgba(99,200,255,0.55)"
            strokeWidth="2.5"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
        )}
        {currentPath.length > 1 && isInvalidFlash && (
          <polyline
            points={pathPoints}
            fill="none"
            stroke="rgba(230,57,70,0.55)"
            strokeWidth="2.5"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
        )}
      </svg>
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: `repeat(${boardSize}, 1fr)`,
          gap: `${gapPx[boardSize]}px`,
          padding: '16px',
        }}
      >
        {board.map((row, rowIdx) =>
          row.map((letter, colIdx) => {
            const { state, isInPath, pathIndex } = getTileState(
              rowIdx,
              colIdx,
              currentPath,
              foundWordPaths,
              isInvalidFlash,
              showFoundHighlight
            )
            return (
              <div key={`${rowIdx}-${colIdx}`} data-tile={`${rowIdx},${colIdx}`}>
                <Tile
                  letter={letter}
                  row={rowIdx}
                  col={colIdx}
                  state={state}
                  boardSize={boardSize}
                  onSelect={onSelectTile}
                  isInPath={isInPath}
                  pathIndex={pathIndex}
                />
              </div>
            )
          })
        )}
      </div>
    </div>
  )
}
