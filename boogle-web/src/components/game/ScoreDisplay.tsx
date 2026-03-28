import { motion, AnimatePresence } from 'framer-motion'
import { useState, useEffect } from 'react'

interface ScoreDisplayProps {
  score: number
  wordsFound: number
}

export function ScoreDisplay({ score, wordsFound }: ScoreDisplayProps) {
  const [floatKey, setFloatKey] = useState(0)
  const [lastPoints, setLastPoints] = useState<number | null>(null)
  const [prevScore, setPrevScore] = useState(score)

  useEffect(() => {
    if (score > prevScore) {
      setLastPoints(score - prevScore)
      setFloatKey(k => k + 1)
      setTimeout(() => setLastPoints(null), 1200)
    }
    setPrevScore(score)
  }, [score])

  return (
    <div style={{ position: 'relative', display: 'flex', alignItems: 'center', gap: 20 }}>
      <div style={{ display: 'flex', flexDirection: 'column' }}>
        <span style={{ fontSize: 11, color: 'var(--c-muted)', fontWeight: 600, letterSpacing: '1px', textTransform: 'uppercase' }}>
          Puntos
        </span>
        <motion.span
          key={score}
          initial={{ scale: 1.25 }}
          animate={{ scale: 1 }}
          transition={{ type: 'spring', stiffness: 300, damping: 20 }}
          style={{
            fontFamily: 'Righteous, cursive',
            fontSize: 36,
            fontWeight: 700,
            background: 'linear-gradient(135deg, var(--c-cyan) 0%, var(--c-blue) 100%)',
            WebkitBackgroundClip: 'text',
            WebkitTextFillColor: 'transparent',
            backgroundClip: 'text',
            lineHeight: 1,
          }}
        >
          {score}
        </motion.span>
      </div>

      <div style={{ display: 'flex', flexDirection: 'column' }}>
        <span style={{ fontSize: 11, color: 'var(--c-muted)', fontWeight: 600, letterSpacing: '1px', textTransform: 'uppercase' }}>
          Palabras
        </span>
        <span style={{
          fontFamily: 'Righteous, cursive',
          fontSize: 28,
          fontWeight: 700,
          color: 'var(--c-text)',
          lineHeight: 1,
        }}>
          {wordsFound}
        </span>
      </div>

      <AnimatePresence>
        {lastPoints !== null && (
          <motion.div
            key={floatKey}
            initial={{ opacity: 1, y: 0, scale: 1 }}
            animate={{ opacity: 0, y: -48, scale: 1.2 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 1.1, ease: 'easeOut' }}
            style={{
              position: 'absolute',
              top: -8,
              left: 0,
              fontFamily: 'Righteous, cursive',
              fontSize: 22,
              fontWeight: 700,
              color: 'var(--c-cyan)',
              pointerEvents: 'none',
              textShadow: '0 0 12px rgba(46,196,182,0.6)',
            }}
          >
            +{lastPoints}
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  )
}
