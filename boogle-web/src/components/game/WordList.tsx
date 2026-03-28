import { motion, AnimatePresence } from 'framer-motion'
import { getWordPoints } from '../../utils/constants'
import type { FoundWord } from '../../types/game'

interface WordListProps {
  words: FoundWord[]
  totalScore: number
}

export function WordList({ words, totalScore }: WordListProps) {
  const sorted = [...words].sort((a, b) => b.points - a.points || b.word.localeCompare(a.word))

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 4 }}>
        <span style={{ fontSize: 12, color: 'var(--c-muted)', fontWeight: 600 }}>
          {words.length} {words.length === 1 ? 'palabra' : 'palabras'}
        </span>
        <span style={{
          fontSize: 13,
          fontWeight: 800,
          color: 'var(--c-cyan)',
          fontFamily: 'Righteous, cursive',
        }}>
          {totalScore} pts
        </span>
      </div>

      <div style={{ overflowY: 'auto', maxHeight: 260, display: 'flex', flexDirection: 'column', gap: 5, paddingRight: 2 }}>
        <AnimatePresence>
          {sorted.map((fw) => (
            <motion.div
              key={fw.word}
              initial={{ opacity: 0, x: -12 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ type: 'spring', stiffness: 300, damping: 25 }}
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                padding: '8px 14px',
                borderRadius: 10,
                background: 'rgba(6,214,160,0.07)',
                border: '1px solid rgba(6,214,160,0.15)',
              }}
            >
              <span style={{
                fontWeight: 700,
                fontSize: 14,
                textTransform: 'uppercase',
                letterSpacing: '1.5px',
                color: 'var(--c-text)',
              }}>
                {fw.word}
              </span>
              <span style={{
                fontSize: 12,
                fontWeight: 800,
                color: 'var(--c-green)',
                background: 'rgba(6,214,160,0.12)',
                padding: '2px 8px',
                borderRadius: 8,
              }}>
                +{getWordPoints(fw.word.length)}
              </span>
            </motion.div>
          ))}
        </AnimatePresence>
      </div>
    </div>
  )
}
