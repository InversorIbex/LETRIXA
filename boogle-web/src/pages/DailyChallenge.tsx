// Reto diario web: tablero 6×6, 5 minutos, encontrar todas las palabras
// posibles y, en paralelo, una palabra oculta de 7 letras cuyas letras se
// revelan solas con el tiempo (cada revelación baja el bonus).
//
// LÍMITE CONOCIDO: el tablero y sus soluciones se sirven al navegador, así que
// alguien con las herramientas de desarrollo puede leer las respuestas y falsear
// su puntuación. Es una decisión consciente para que el juego funcione sin
// backend; la clasificación es, por tanto, orientativa. Cuando exista el
// servidor (validación por palabra y reloj del lado del servidor) pasará a ser
// fiable. Cada idioma se carga por separado: sólo se descarga el que se juega.
import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { useParams } from 'react-router-dom'
import { useLanguage, useT } from '../i18n/LanguageContext'
import { localeByUrlPath } from '../i18n/locales'
import { pathFor } from '../site/routes'
import type { DailyBoard, BoardLang } from '../data/types'

const TOTAL_SECONDS = 300
const PLAY_URL = 'https://play.google.com/store/apps/details?id=com.letrixa.app'

/**
 * Revelado automático: al llegar a esos segundos TRANSCURRIDOS se descubre una
 * letra y el bonus baja. Sin revelaciones (encontrarla en el primer minuto) son
 * 25 puntos; con las cuatro, 3.
 */
const REVEALS = [
  { at: 60, index: 0, bonus: 18 },
  { at: 120, index: 3, bonus: 12 },
  { at: 180, index: 6, bonus: 7 },
  { at: 240, index: 1, bonus: 3 },
]
const BASE_BONUS = 25

/** Paletas. La oscura sale de index.css; la clara se derivó para el mismo tono. */
const THEMES = {
  dark: {
    pageBg: 'transparent',
    card: 'rgba(20,20,44,0.92)',
    cell: '#232350',
    cellText: '#ffffff',
    border: 'rgba(255,255,255,0.16)',
    text: '#f2f2fb',
    muted: '#b3b3d1',
    cyan: '#3ee0d0',
    lime: '#a3e635',
    purple: '#c4b5fd',
    gold: '#fcd34d',
    red: '#ff6b73',
    onAccent: '#04201d',
  },
  light: {
    pageBg: '#f4f4fb',
    card: '#ffffff',
    cell: '#e8e8f5',
    cellText: '#1a1a33',
    border: 'rgba(20,20,50,0.16)',
    text: '#14142b',
    muted: '#54547a',
    cyan: '#0d8b7f',
    lime: '#4d7c0f',
    purple: '#6d47c4',
    gold: '#9a6b00',
    red: '#c62330',
    onAccent: '#ffffff',
  },
} as const
type Theme = keyof typeof THEMES

function pointsFor(len: number): number {
  if (len === 3) return 1
  if (len === 4) return 3
  if (len === 5) return 5
  if (len === 6) return 7
  if (len === 7) return 10
  return len >= 8 ? 15 : 0
}

// ── Sonido ───────────────────────────────────────────────────────────────────
// Sintetizado con Web Audio: no hace falta descargar ningún fichero y así el
// prototipo no añade peso a la web.
type Sfx = 'ok' | 'no' | 'dup' | 'hidden' | 'reveal' | 'end'

function useSound(enabled: boolean) {
  const ctx = useRef<AudioContext | null>(null)

  return useCallback((kind: Sfx) => {
    if (!enabled) return
    try {
      ctx.current ??= new AudioContext()
      const ac = ctx.current
      if (ac.state === 'suspended') void ac.resume()

      const notes: Record<Sfx, { f: number[]; d: number; type: OscillatorType; gain: number }> = {
        ok:     { f: [660, 880],            d: 0.10, type: 'triangle', gain: 0.16 },
        no:     { f: [150, 110],            d: 0.16, type: 'sawtooth', gain: 0.10 },
        dup:    { f: [420, 420],            d: 0.09, type: 'sine',     gain: 0.11 },
        hidden: { f: [523, 659, 784, 1047], d: 0.42, type: 'triangle', gain: 0.19 },
        reveal: { f: [880, 1175],           d: 0.16, type: 'sine',     gain: 0.12 },
        end:    { f: [660, 494, 330],       d: 0.44, type: 'triangle', gain: 0.16 },
      }
      const n = notes[kind]
      const step = n.d / n.f.length

      n.f.forEach((freq, i) => {
        const osc = ac.createOscillator()
        const g = ac.createGain()
        osc.type = n.type
        osc.frequency.setValueAtTime(freq, ac.currentTime + i * step)
        g.gain.setValueAtTime(0, ac.currentTime + i * step)
        g.gain.linearRampToValueAtTime(n.gain, ac.currentTime + i * step + 0.012)
        g.gain.exponentialRampToValueAtTime(0.0001, ac.currentTime + i * step + step)
        osc.connect(g); g.connect(ac.destination)
        osc.start(ac.currentTime + i * step)
        osc.stop(ac.currentTime + i * step + step)
      })
    } catch { /* sin audio disponible: el juego sigue igual */ }
  }, [enabled])
}

// ── Persistencia ─────────────────────────────────────────────────────────────
// Guardamos `startedAt`, no los segundos restantes: el reloj sigue corriendo
// aunque cierres la pestaña. Es lo coherente con el diseño de producción, donde
// el reloj lo lleva el servidor — si se pudiera pausar, bastaría con salir para
// tener tiempo infinito.
interface Saved {
  startedAt: number
  found: { word: string; pts: number }[]
  score: number
  hiddenFound: boolean
  finished: boolean
}
const todayKey = (lang: string) => `letrixa_reto_${new Date().toISOString().slice(0, 10)}_${lang}`

/**
 * Sin registro no hay identidad de persona, sólo de navegador. Generamos un
 * nombre legible la primera vez (estilo MANU-3K7, como los jugadores free de la
 * app) y lo guardamos en este navegador; el jugador puede cambiarlo. Implica que
 * el mismo humano aparece como dos jugadores distintos en el móvil y en el PC:
 * es el precio de no pedir cuenta.
 */
const NAME_KEY = 'letrixa_reto_name'
function makeName(): string {
  const cons = 'BCDFGKLMNPRSTVZ', vow = 'AEIOU', digits = '0123456789'
  const pick = (s: string) => s[Math.floor(Math.random() * s.length)]
  const word = pick(cons) + pick(vow) + pick(cons) + pick(vow)
  const tag = pick(digits) + pick(cons) + pick(digits)
  return `${word}-${tag}`
}
function initialName(): string {
  try {
    const saved = localStorage.getItem(NAME_KEY)
    if (saved) return saved
    const fresh = makeName()
    localStorage.setItem(NAME_KEY, fresh)
    return fresh
  } catch { return makeName() }
}

function load(key: string): Saved | null {
  try {
    const raw = localStorage.getItem(key)
    return raw ? (JSON.parse(raw) as Saved) : null
  } catch { return null }
}

/** Sustituye {w} {p} {b} {s} {n} {total} {max} en las cadenas traducidas. */
function fmt(tpl: string, vars: Record<string, string | number>): string {
  return tpl.replace(/\{(\w+)\}/g, (_, k) => String(vars[k] ?? `{${k}}`))
}

/**
 * Resuelve el idioma y REMONTA el juego cuando cambia. El remontaje es
 * necesario: reloj, puntuación y palabras se inicializan al montar, así que sin
 * `key` pasar de /es/reto a /pl/reto arrastraría la partida española al tablero
 * polaco. Cada idioma es un reto independiente, con su propio tiempo y su
 * propia clasificación.
 */
export default function DailyChallenge() {
  const { locale, setLocale } = useLanguage()
  const { lang } = useParams()

  // /pl/reto tiene que servir el tablero polaco: el segmento de URL manda sobre
  // el idioma guardado en el contexto, igual que hace LocalizedHome.
  const fromUrl = lang ? localeByUrlPath(lang) : undefined
  useEffect(() => { if (fromUrl) setLocale(fromUrl.code) }, [fromUrl, setLocale])
  const active = fromUrl ?? locale
  // 12 locales pero 10 diccionarios: en-US/en-GB comparten inglés y
  // pt-BR/pt-PT portugués, así que comparten tablero y clasificación.
  const boardLang = active.content as BoardLang

  // La home es HTML estático (una URL por idioma de contenido), no una ruta React.
  return <DailyGame key={boardLang} boardLang={boardLang} homePath={pathFor('home', boardLang)} />
}

function DailyGame({ boardLang, homePath }: { boardLang: BoardLang; homePath: string }) {
  const t = useT()
  const storageKey = todayKey(boardLang)

  const [data, setData] = useState<DailyBoard | null>(null)
  const [name, setName] = useState(initialName)

  const [theme, setTheme] = useState<Theme>(
    () => (localStorage.getItem('letrixa_reto_theme') as Theme) ?? 'dark'
  )
  const [soundOn, setSoundOn] = useState(
    () => localStorage.getItem('letrixa_reto_sound') !== 'off'
  )
  const [tapMode, setTapMode] = useState(
    () => localStorage.getItem('letrixa_reto_input') !== 'drag'
  )
  const play = useSound(soundOn)
  const C = THEMES[theme]

  // Instantánea de la partida guardada, leída una sola vez al montar.
  const [saved] = useState<Saved | null>(() => load(storageKey))
  const [startedAt] = useState(() => saved?.startedAt ?? Date.now())

  const [path, setPath] = useState<[number, number][]>([])
  const [found, setFound] = useState<{ word: string; pts: number }[]>(saved?.found ?? [])
  const [score, setScore] = useState(saved?.score ?? 0)
  const [elapsed, setElapsed] = useState(() => Math.min(Math.floor((Date.now() - startedAt) / 1000), TOTAL_SECONDS))
  const [hiddenFound, setHiddenFound] = useState(saved?.hiddenFound ?? false)
  const [over, setOver] = useState(() => saved?.finished ?? Math.floor((Date.now() - startedAt) / 1000) >= TOTAL_SECONDS)
  const [feedback, setFeedback] = useState<{ text: string; tone: 'ok' | 'no' | 'warn' } | null>(null)

  const dragging = useRef(false)
  const foundSet = useRef(new Set((saved?.found ?? []).map((f) => f.word)))
  const solutions = useRef(new Set<string>())
  const lastReveal = useRef(-1)

  const left = Math.max(0, TOTAL_SECONDS - elapsed)
  const revealCount = REVEALS.filter((r) => elapsed >= r.at).length
  const bonus = revealCount === 0 ? BASE_BONUS : REVEALS[revealCount - 1].bonus

  useEffect(() => { localStorage.setItem('letrixa_reto_theme', theme) }, [theme])
  useEffect(() => { localStorage.setItem('letrixa_reto_sound', soundOn ? 'on' : 'off') }, [soundOn])
  useEffect(() => { localStorage.setItem('letrixa_reto_input', tapMode ? 'tap' : 'drag') }, [tapMode])
  useEffect(() => { try { localStorage.setItem(NAME_KEY, name) } catch { /* cuota */ } }, [name])

  // Sólo se descarga el idioma que se juega (~3-7 kB), no los diez.
  useEffect(() => {
    let alive = true
    const mods = import.meta.glob<{ BOARD: DailyBoard }>('../data/board.*.ts')
    const loader = mods[`../data/board.${boardLang}.ts`]
    if (!loader) return
    loader().then((m) => {
      if (!alive) return
      setData(m.BOARD)
      solutions.current = new Set(m.BOARD.solutions)
    })
    return () => { alive = false }
  }, [boardLang])

  // Reloj: se recalcula desde startedAt, así sobrevive a recargas.
  useEffect(() => {
    if (over || !data) return
    const t = setInterval(() => {
      const e = Math.floor((Date.now() - startedAt) / 1000)
      setElapsed(Math.min(e, TOTAL_SECONDS))
      if (e >= TOTAL_SECONDS) setOver(true)
    }, 500)
    return () => clearInterval(t)
  }, [over, data, startedAt])

  // Aviso sonoro cuando se descubre una letra sola.
  useEffect(() => {
    if (over || hiddenFound || revealCount === 0) return
    if (revealCount > lastReveal.current && lastReveal.current >= 0) play('reveal')
    lastReveal.current = revealCount
  }, [revealCount, over, hiddenFound, play])

  useEffect(() => {
    if (!data) return
    const payload: Saved = { startedAt, found, score, hiddenFound, finished: over }
    try { localStorage.setItem(storageKey, JSON.stringify(payload)) } catch { /* cuota llena */ }
  }, [data, startedAt, found, score, hiddenFound, over, storageKey])

  useEffect(() => { if (over && data) play('end') }, [over, data, play])

  const extend = useCallback((r: number, c: number) => {
    if (over) return
    setPath((prev) => {
      if (prev.some(([pr, pc]) => pr === r && pc === c)) return prev
      const last = prev[prev.length - 1]
      if (last && !(Math.abs(last[0] - r) <= 1 && Math.abs(last[1] - c) <= 1)) return prev
      return [...prev, [r, c]]
    })
  }, [over])

  const submit = useCallback(() => {
    if (!data) return
    const word = path.map(([r, c]) => data.board[r][c]).join('')
    setPath([])
    if (over || word.length === 0) return

    if (word.length < 3) { setFeedback({ text: t.daily.msgMin3, tone: 'no' }); play('no'); return }
    if (foundSet.current.has(word)) { setFeedback({ text: fmt(t.daily.msgAlready, { w: word }), tone: 'warn' }); play('dup'); return }
    if (!solutions.current.has(word)) { setFeedback({ text: fmt(t.daily.msgNotInDict, { w: word }), tone: 'no' }); play('no'); return }

    const pts = pointsFor(word.length)
    foundSet.current.add(word)
    setFound((f) => [{ word, pts }, ...f])

    if (word === data.hidden && !hiddenFound) {
      setHiddenFound(true)
      setScore((s) => s + pts + bonus)
      setFeedback({ text: fmt(t.daily.msgHidden, { p: pts, b: bonus }), tone: 'warn' })
      play('hidden')
    } else {
      setScore((s) => s + pts)
      setFeedback(
        word.length === 7
          ? { text: fmt(t.daily.msgSevenNotHidden, { w: word, p: pts }), tone: 'warn' }
          : { text: fmt(t.daily.msgPlain, { w: word, p: pts }), tone: 'ok' }
      )
      play('ok')
    }
  }, [data, path, over, hiddenFound, bonus, play, t.daily])

  useEffect(() => {
    if (tapMode) return
    const up = () => { if (dragging.current) { dragging.current = false; submit() } }
    window.addEventListener('pointerup', up)
    return () => window.removeEventListener('pointerup', up)
  }, [submit, tapMode])

  useEffect(() => {
    const k = (e: KeyboardEvent) => {
      if (e.key === 'Enter') submit()
      if (e.key === 'Escape') setPath([])
    }
    window.addEventListener('keydown', k)
    return () => window.removeEventListener('keydown', k)
  }, [submit])

  function reset() {
    try { localStorage.removeItem(storageKey) } catch { /* nada */ }
    location.reload()
  }

  // Derivado del estado `found`, no del ref: durante el render no se leen refs.
  const missed = useMemo(() => {
    if (!over || !data) return []
    const mine = new Set(found.map((f) => f.word))
    return data.solutions
      .filter((w) => !mine.has(w) && w.length >= 7)
      .sort((a, b) => b.length - a.length)
      .slice(0, 24)
  }, [over, data, found])

  if (!data) return <div style={{ padding: 60, textAlign: 'center', color: '#9d9dbd' }}>{t.daily.loading}</div>

  const revealed = new Set(REVEALS.slice(0, revealCount).map((r) => r.index))
  const selected = (r: number, c: number) => path.some(([pr, pc]) => pr === r && pc === c)
  const isLast = (r: number, c: number) => {
    const l = path[path.length - 1]
    return !!l && l[0] === r && l[1] === c
  }
  const currentWord = path.map(([r, c]) => data.board[r][c]).join('')

  const chip = (active: boolean) => ({
    background: active ? C.cyan : 'transparent',
    color: active ? C.onAccent : C.muted,
    border: `1px solid ${active ? C.cyan : C.border}`,
    borderRadius: 999, padding: '6px 12px', fontSize: 12, fontWeight: 800,
    cursor: 'pointer', fontFamily: 'inherit',
  })

  return (
    <div style={{
      background: C.pageBg, minHeight: '70vh',
      maxWidth: 980, margin: '0 auto', padding: '20px 14px 70px', color: C.text,
      borderRadius: theme === 'light' ? 18 : 0,
    }}>
      {/* Aviso sólo para desarrollo. En producción no se muestra nada: el
          jugador no necesita saber cómo se sirve el tablero. */}
      {import.meta.env.DEV && (
        <div style={{
          background: theme === 'light' ? '#fff4f4' : 'rgba(230,57,70,0.1)',
          border: `1px solid ${C.red}55`, borderRadius: 10,
          padding: '9px 13px', fontSize: 13, color: C.muted, marginBottom: 16,
        }}>
          <b style={{ color: C.text }}>Sólo en desarrollo:</b> tablero de hoy en {boardLang.toUpperCase()},
          {' '}{data.solutions.length} soluciones cargadas en el navegador.
        </div>
      )}

      {/* Ajustes: entrada, sonido y tema */}
      <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginBottom: 16, alignItems: 'center' }}>
        <button onClick={() => setTapMode(true)} style={chip(tapMode)} aria-pressed={tapMode}>{t.daily.tap}</button>
        <button onClick={() => setTapMode(false)} style={chip(!tapMode)} aria-pressed={!tapMode}>{t.daily.drag}</button>
        <span style={{ width: 1, height: 20, background: C.border }} />
        <button onClick={() => setSoundOn((s) => !s)} style={chip(soundOn)} aria-pressed={soundOn}>
          {soundOn ? t.daily.sound : t.daily.muted}
        </button>
        <button onClick={() => setTheme((t) => (t === 'dark' ? 'light' : 'dark'))} style={chip(false)}>
          {theme === 'dark' ? t.daily.themeLight : t.daily.themeDark}
        </button>
        <span style={{ flex: 1 }} />
        <label style={{ display: 'inline-flex', alignItems: 'center', gap: 6, fontSize: 12, color: C.muted }}>
          {t.daily.nameLabel}
          <input
            value={name}
            onChange={(e) => setName(e.target.value.slice(0, 14).toUpperCase())}
            title={t.daily.nameHint}
            style={{
              width: 104, padding: '5px 9px', borderRadius: 999,
              border: `1px solid ${C.border}`, background: C.card, color: C.text,
              fontSize: 12, fontWeight: 800, fontFamily: 'inherit', letterSpacing: 0.5,
            }}
          />
        </label>
        <a href={homePath} style={{ color: C.cyan, fontSize: 13, fontWeight: 700 }}>
          {t.daily.home}
        </a>
      </div>

      {!over && (
        <>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: 8, marginBottom: 14 }}>
            {([[t.daily.timeLabel, `${Math.floor(left / 60)}:${String(left % 60).padStart(2, '0')}`],
               [t.daily.pointsLabel, String(score)],
               [t.daily.wordsLabel, String(found.length)]] as const).map(([k, v]) => (
              <div key={k} style={{ background: C.card, border: `1px solid ${C.border}`, borderRadius: 14, padding: '9px 10px', textAlign: 'center' }}>
                <div style={{ fontSize: 10, letterSpacing: 1.5, textTransform: 'uppercase', color: C.muted, fontWeight: 800 }}>{k}</div>
                <div style={{
                  fontSize: 'clamp(22px,6vw,28px)', fontWeight: 800, fontVariantNumeric: 'tabular-nums',
                  color: k === t.daily.timeLabel && left <= 30 ? C.red : C.text,
                }}>{v}</div>
              </div>
            ))}
          </div>

          <div style={{
            background: theme === 'light' ? '#fffaeb' : 'rgba(251,191,36,0.10)',
            border: `1px solid ${hiddenFound ? C.gold : C.gold + '66'}`,
            borderRadius: 16, padding: 13, marginBottom: 14,
          }}>
            <div style={{ fontSize: 10, letterSpacing: 1.5, textTransform: 'uppercase', color: C.gold, fontWeight: 800, marginBottom: 7 }}>
              {t.daily.hiddenLabel}{hiddenFound ? '' : ` · ${fmt(t.daily.hiddenBonusNow, { b: bonus })}`}
            </div>
            <div style={{ display: 'flex', gap: 5, flexWrap: 'wrap' }}>
              {data.hidden.split('').map((ch, i) => {
                const show = hiddenFound || revealed.has(i)
                return (
                  <div key={i} style={{
                    width: 34, height: 42, borderRadius: 9,
                    border: `1px solid ${C.gold}${hiddenFound ? '' : '88'}`,
                    background: hiddenFound ? C.gold : (theme === 'light' ? '#fff' : 'rgba(251,191,36,0.08)'),
                    color: hiddenFound ? (theme === 'light' ? '#fff' : '#2a1c00') : C.gold,
                    display: 'grid', placeItems: 'center', fontSize: 20, fontWeight: 800,
                  }}>{show ? ch : '·'}</div>
                )
              })}
            </div>
            {!hiddenFound && (
              <div style={{ fontSize: 12, color: C.muted, marginTop: 8 }}>
                {revealCount < REVEALS.length
                  ? fmt(t.daily.hiddenNextIn, { s: REVEALS[revealCount].at - elapsed, b: REVEALS[revealCount].bonus })
                  : t.daily.hiddenNoMore}
              </div>
            )}
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0,1fr)', gap: 18 }}>
            <div>
              <div
                onPointerDown={(e) => {
                  const el = (e.target as HTMLElement).closest('[data-rc]') as HTMLElement | null
                  if (!el) return
                  const [r, c] = el.dataset.rc!.split(',').map(Number)
                  if (tapMode) { if (isLast(r, c)) submit(); else extend(r, c); return }
                  e.preventDefault()
                  dragging.current = true
                  setPath([])
                  extend(r, c)
                }}
                onPointerMove={(e) => {
                  if (tapMode || !dragging.current) return
                  const el = document.elementFromPoint(e.clientX, e.clientY)?.closest('[data-rc]') as HTMLElement | null
                  if (!el) return
                  const [r, c] = el.dataset.rc!.split(',').map(Number)
                  extend(r, c)
                }}
                style={{
                  display: 'grid', gridTemplateColumns: 'repeat(6,1fr)', gap: 6,
                  touchAction: 'none', userSelect: 'none', maxWidth: 400, margin: '0 auto',
                }}
              >
                {data.board.map((row, r) => row.map((ch, c) => (
                  <div key={`${r},${c}`} data-rc={`${r},${c}`}
                    style={{
                      aspectRatio: '1', borderRadius: 12,
                      border: `2px solid ${isLast(r, c) ? C.lime : selected(r, c) ? C.cyan : C.border}`,
                      background: selected(r, c) ? C.cyan : C.cell,
                      color: selected(r, c) ? C.onAccent : C.cellText,
                      display: 'grid', placeItems: 'center',
                      fontSize: 'clamp(19px,5.6vw,26px)', fontWeight: 800, cursor: 'pointer',
                      transform: selected(r, c) ? 'scale(0.95)' : 'none',
                      transition: 'transform .08s, background .08s',
                    }}>{ch}</div>
                )))}
              </div>

              <div style={{ textAlign: 'center', fontSize: 22, fontWeight: 800, letterSpacing: 4, minHeight: 30, margin: '10px 0 2px' }}>
                {currentWord}
              </div>

              {tapMode && (
                <div style={{ display: 'flex', gap: 8, justifyContent: 'center', marginBottom: 8 }}>
                  <button onClick={submit} disabled={path.length < 3}
                    style={{
                      background: path.length >= 3 ? C.cyan : 'transparent', color: path.length >= 3 ? C.onAccent : C.muted,
                      border: `1px solid ${path.length >= 3 ? C.cyan : C.border}`, borderRadius: 11,
                      padding: '9px 20px', fontWeight: 800, fontSize: 14,
                      cursor: path.length >= 3 ? 'pointer' : 'default', fontFamily: 'inherit',
                    }}>{t.daily.submit}</button>
                  <button onClick={() => setPath([])}
                    style={{ background: 'transparent', color: C.muted, border: `1px solid ${C.border}`, borderRadius: 11, padding: '9px 16px', fontWeight: 800, fontSize: 14, cursor: 'pointer', fontFamily: 'inherit' }}>
                    {t.daily.clear}
                  </button>
                </div>
              )}

              <div style={{
                textAlign: 'center', minHeight: 22, fontSize: 14, fontWeight: 700,
                color: feedback ? { ok: C.lime, no: C.red, warn: C.gold }[feedback.tone] : C.muted,
              }}>
                {feedback ? feedback.text : tapMode ? t.daily.helpTap : t.daily.helpDrag}
              </div>

              <div style={{ textAlign: 'center', marginTop: 14 }}>
                <button onClick={() => setOver(true)}
                  style={{ background: 'transparent', color: C.red, border: `1px solid ${C.red}66`, borderRadius: 11, padding: '9px 18px', fontWeight: 800, fontSize: 13, cursor: 'pointer', fontFamily: 'inherit' }}>
                  {t.daily.finishNow}
                </button>
              </div>
            </div>

            <aside style={{ background: C.card, border: `1px solid ${C.border}`, borderRadius: 16, padding: 13 }}>
              <h2 style={{ fontSize: 10, letterSpacing: 1.5, textTransform: 'uppercase', color: C.muted, margin: '0 0 9px', fontWeight: 800 }}>
                {fmt(t.daily.foundTitle, { n: found.length, total: data.solutions.length })}
              </h2>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6, maxHeight: 220, overflowY: 'auto' }}>
                {found.length === 0 && <span style={{ color: C.muted, fontSize: 13 }}>{t.daily.foundNone}</span>}
                {found.map(({ word, pts }) => (
                  <span key={word} style={{
                    background: theme === 'light' ? '#eef' : 'rgba(255,255,255,0.06)',
                    border: `1px solid ${word === data.hidden ? C.gold : C.border}`,
                    color: word === data.hidden ? C.gold : C.text,
                    borderRadius: 8, padding: '4px 9px', fontSize: 13, fontWeight: 700,
                  }}>{word} <b style={{ color: C.cyan }}>{pts}</b></span>
                ))}
              </div>
            </aside>
          </div>
        </>
      )}

      {over && (
        <div>
          <div style={{
            fontSize: 'clamp(50px,14vw,86px)', fontWeight: 800, lineHeight: 1, textAlign: 'center',
            background: `linear-gradient(135deg, ${C.cyan}, ${C.lime} 60%, ${C.purple})`,
            WebkitBackgroundClip: 'text', backgroundClip: 'text', WebkitTextFillColor: 'transparent',
          }}>{score}</div>
          <p style={{ textAlign: 'center', color: C.muted, margin: '6px 0 22px' }}>
            {fmt(t.daily.endSummary, { n: found.length, total: data.solutions.length, max: data.maxScore })}
            {' · '}
            {hiddenFound ? t.daily.endHiddenYes : fmt(t.daily.endHiddenNo, { w: data.hidden })}
          </p>

          <div style={{ background: C.card, border: `1px solid ${C.border}`, borderRadius: 16, padding: 13, marginBottom: 22 }}>
            <h2 style={{ fontSize: 10, letterSpacing: 1.5, textTransform: 'uppercase', color: C.muted, margin: '0 0 9px', fontWeight: 800 }}>
              {t.daily.endMissed}
            </h2>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6 }}>
              {missed.map((w) => (
                <span key={w} style={{
                  background: theme === 'light' ? '#eef' : 'rgba(255,255,255,0.06)',
                  border: `1px solid ${w === data.hidden ? C.gold : C.border}`,
                  color: w === data.hidden ? C.gold : C.text,
                  borderRadius: 8, padding: '4px 9px', fontSize: 13, fontWeight: 700,
                }}>{w} <b style={{ color: C.cyan }}>{pointsFor(w.length)}</b></span>
              ))}
            </div>
          </div>

          {/* Clasificación del día. En el prototipo son datos de ejemplo (no hay
              servidor); lo que sí es real es tu puntuación, que se inserta y se
              ordena junto a los demás. En producción sale de web_daily_scores,
              filtrada por idioma. */}
          <div style={{ background: C.card, border: `1px solid ${C.border}`, borderRadius: 16, padding: 13, marginBottom: 22 }}>
            <h2 style={{ fontSize: 10, letterSpacing: 1.5, textTransform: 'uppercase', color: C.muted, margin: '0 0 9px', fontWeight: 800 }}>
              {t.daily.boardTitle} · {boardLang.toUpperCase()}
            </h2>
            <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 14 }}>
              <thead>
                <tr>
                  {['#', t.daily.boardPlayer, t.daily.boardPoints].map((h, i) => (
                    <th key={h} style={{
                      textAlign: i === 2 ? 'right' : 'left', padding: '6px 5px',
                      borderBottom: `1px solid ${C.border}`, fontSize: 10,
                      textTransform: 'uppercase', letterSpacing: 1.1, color: C.muted,
                    }}>{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {(() => { const nameRow = name || t.daily.boardYou; return [['LUNA-9F2', 412], ['MANU-3K7', 388], ['RIVA-8QX', 351], ['TITO-2M4', 297], ['NORA-7B1', 244],
                  [name || t.daily.boardYou, score] as [string, number]]
                  .sort((a, b) => (b[1] as number) - (a[1] as number))
                  .map(([name, pv], i) => (
                    <tr key={String(name)} style={{ color: name === (nameRow) ? C.cyan : C.text }}>
                      <td style={{ padding: '6px 5px', borderBottom: `1px solid ${C.border}` }}>{i + 1}</td>
                      <td style={{ padding: '6px 5px', borderBottom: `1px solid ${C.border}`, fontWeight: name === (nameRow) ? 800 : 600 }}>{name}</td>
                      <td style={{ padding: '6px 5px', borderBottom: `1px solid ${C.border}`, textAlign: 'right', fontVariantNumeric: 'tabular-nums', fontWeight: 800 }}>{pv}</td>
                    </tr>
                  )) })()}
              </tbody>
            </table>
            <p style={{ color: C.muted, fontSize: 12, marginTop: 9 }}>{t.daily.boardSample}</p>
          </div>

          <div style={{ textAlign: 'center' }}>
            <p style={{ color: C.muted, maxWidth: 440, margin: '0 auto 16px' }}>
              {t.daily.endPitch}
            </p>
            <a href={PLAY_URL} rel="noopener" style={{
              display: 'inline-block', background: `linear-gradient(135deg, ${C.cyan}, ${C.lime})`,
              color: theme === 'light' ? '#fff' : '#04201d', borderRadius: 13,
              padding: '14px 24px', fontWeight: 800, textDecoration: 'none',
            }}>{t.nav.download}</a>
            <div style={{ marginTop: 16 }}>
              <button onClick={reset} style={{ background: 'transparent', color: C.muted, border: `1px solid ${C.border}`, borderRadius: 11, padding: '9px 18px', fontWeight: 700, fontSize: 13, cursor: 'pointer', fontFamily: 'inherit' }}>
                {t.daily.restart}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
