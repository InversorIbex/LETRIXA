// Ilustraciones de la web hechas con HTML/CSS/SVG: pesan casi nada, no mueven
// el layout al cargar (no hay imagen que esperar) y no tienen texto que traducir
// salvo letras de tablero neutras.

import { Check, TrendingUp, WifiOff } from 'lucide-react'

export function PlayBadge({ top, href, tone = 'dark' }: { top: string; href: string; tone?: 'dark' | 'light' }) {
  return (
    <a className={`play play--${tone}`} href={href} rel="noopener">
      <svg viewBox="0 0 512 512" width="22" height="22" aria-hidden="true" fill="currentColor">
        <path d="M325.3 234.3 104.6 13l280.8 161.2-60.1 60.1zM47 0C34 6.8 25.3 19.2 25.3 35.3v441.3c0 16.1 8.7 28.5 21.7 35.3l256.6-256L47 0zm425.2 225.6-58.9-34.1-65.7 64.5 65.7 64.5 60.1-34.1c18-14.3 18-46.5-1.2-60.8zM104.6 499l280.8-161.2-60.1-60.1L104.6 499z" />
      </svg>
      <span className="play__txt">
        <span className="play__top">{top}</span>
        <span className="play__name">Google Play</span>
      </span>
    </a>
  )
}

// Tablero 4×4 con el recorrido L-E-T-R-I-X-A: todas las casillas del camino son
// vecinas (en horizontal, vertical o diagonal), igual que en el juego.
const BOARD = ['L', 'E', 'T', 'R', 'S', 'O', 'I', 'X', 'P', 'U', 'N', 'A', 'M', 'D', 'E', 'C']
const PATH: [number, number][] = [[0, 0], [0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]

export function LetrixaBoard({ label }: { label?: string }) {
  const onPath = new Set(PATH.map(([r, c]) => r * 4 + c))
  const points = PATH.map(([r, c]) => `${c * 25 + 12.5},${r * 25 + 12.5}`).join(' ')
  return (
    <div className="board" role={label ? 'img' : undefined} aria-label={label} aria-hidden={label ? undefined : true}>
      <div className="board__grid">
        {BOARD.map((ch, i) => (
          <span key={i} className={`board__tile${onPath.has(i) ? ' is-on' : ''}`} style={{ ['--i' as string]: i }}>
            {ch}
          </span>
        ))}
      </div>
      <svg className="board__path" viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
        <polyline points={points} pathLength={1} />
      </svg>
    </div>
  )
}

/** Muestra de ronda de LexiBlitz: azules obligatorias en orden, rojas prohibidas. */
export function LexiDemo() {
  return (
    <div className="lexi-demo" aria-hidden="true">
      <div className="lexi-demo__row">
        <span className="lx-tile lx-tile--blue">B<sup>1</sup></span>
        <span className="lx-tile lx-tile--blue">R<sup>2</sup></span>
        <span className="lexi-demo__sep" />
        <span className="lx-tile lx-tile--red">Z</span>
        <span className="lx-tile lx-tile--red">J</span>
      </div>
      <div className="lexi-demo__word">
        <span><b>B</b><b>R</b>AVO</span>
        <Check size={18} />
      </div>
      <span className="lexi-demo__vortex">×3</span>
    </div>
  )
}

/** Rejilla de intentos del reto diario (como el resultado que se comparte). */
export function DailyGrid() {
  const rows = [
    'xpxxcxx',
    'cpxcxpx',
    'ccpccxc',
    'ccccccc',
  ]
  return (
    <div className="daily-grid" aria-hidden="true">
      {rows.map((row, r) => (
        <div key={r} className="daily-grid__row" style={{ ['--r' as string]: r }}>
          {[...row].map((s, i) => (
            <span key={i} className={`daily-grid__cell is-${s}`} />
          ))}
        </div>
      ))}
    </div>
  )
}

export function EloCard() {
  return (
    <div className="elo-card" aria-hidden="true">
      <div className="elo-card__vs">
        <span className="avatar avatar--a">A</span>
        <span className="elo-card__x">VS</span>
        <span className="avatar avatar--b">M</span>
      </div>
      <div className="elo-card__score">
        <span>1000</span>
        <TrendingUp size={22} />
        <strong>1248</strong>
      </div>
      <div className="elo-card__bar"><span /></div>
    </div>
  )
}

export function RoomCard() {
  // Patrón pseudo-QR fijo: solo decoración, no codifica nada.
  const cells = '111010110101101101011100111011010011101101011011010111011011101'
  return (
    <div className="room-card" aria-hidden="true">
      <svg className="room-card__qr" viewBox="0 0 9 7">
        {[...cells].slice(0, 63).map((v, i) =>
          v === '1' ? <rect key={i} x={i % 9} y={Math.floor(i / 9)} width="0.92" height="0.92" rx="0.15" /> : null,
        )}
      </svg>
      <div className="room-card__code">K7Q2FD</div>
      <div className="room-card__players">
        <span className="avatar avatar--a">A</span>
        <span className="avatar avatar--b">L</span>
        <span className="avatar avatar--c">S</span>
        <span className="avatar avatar--d">+</span>
      </div>
    </div>
  )
}

export function OfflineVisual() {
  return (
    <div className="offline-visual" aria-hidden="true">
      <img src="/img/letri-thinking-400.webp" alt="" width="400" height="600" loading="lazy" />
      <span className="offline-visual__badge"><WifiOff size={26} /></span>
    </div>
  )
}
