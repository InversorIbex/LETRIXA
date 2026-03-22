import { motion, AnimatePresence } from 'framer-motion'
import type { FoundWord } from '../../types/game'

interface WordListProps {
  words: FoundWord[]
  totalScore: number
}

export function WordList({ words, totalScore }: WordListProps) {
  const sorted = [...words].sort((a, b) => b.points - a.points || b.word.localeCompare(a.word))

  return (
    <div className="flex flex-col gap-2">
      <div className="flex justify-between items-center mb-1">
        <span className="text-brand-muted text-sm">{words.length} palabras</span>
        <span className="text-brand-cyan font-bold">{totalScore} pts</span>
      </div>
      <div className="overflow-y-auto max-h-64 flex flex-col gap-1 pr-1">
        <AnimatePresence>
          {sorted.map((fw) => (
            <motion.div
              key={fw.word}
              initial={{ opacity: 0, x: -10 }}
              animate={{ opacity: 1, x: 0 }}
              className="flex justify-between items-center bg-brand-surface rounded-lg px-3 py-1.5"
            >
              <span className="font-semibold text-sm text-brand-text">{fw.word}</span>
              <span className="text-brand-cyan text-xs font-bold">+{fw.points}</span>
            </motion.div>
          ))}
        </AnimatePresence>
      </div>
    </div>
  )
}
