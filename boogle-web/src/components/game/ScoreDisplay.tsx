import { motion, AnimatePresence } from 'framer-motion'
import { useState, useEffect } from 'react'

interface ScoreDisplayProps {
  score: number
  wordsFound: number
}

export function ScoreDisplay({ score, wordsFound }: ScoreDisplayProps) {
  const [lastPoints, setLastPoints] = useState<number | null>(null)
  const [prevScore, setPrevScore] = useState(score)

  useEffect(() => {
    if (score > prevScore) {
      setLastPoints(score - prevScore)
      setTimeout(() => setLastPoints(null), 1200)
    }
    setPrevScore(score)
  }, [score])

  return (
    <div className="relative flex items-center gap-4">
      <div className="flex flex-col">
        <span className="text-brand-muted text-xs">Puntos</span>
        <motion.span
          key={score}
          initial={{ scale: 1.2 }}
          animate={{ scale: 1 }}
          className="font-display text-3xl font-bold text-brand-cyan"
        >
          {score}
        </motion.span>
      </div>
      <div className="flex flex-col">
        <span className="text-brand-muted text-xs">Palabras</span>
        <span className="font-display text-2xl font-bold text-brand-text">{wordsFound}</span>
      </div>
      <AnimatePresence>
        {lastPoints !== null && (
          <motion.div
            key={`pts-${Date.now()}`}
            initial={{ opacity: 1, y: 0 }}
            animate={{ opacity: 0, y: -30 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 1.2 }}
            className="absolute -top-6 left-0 text-brand-cyan font-bold text-lg"
          >
            +{lastPoints}
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  )
}
