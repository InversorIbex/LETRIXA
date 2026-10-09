import { Ban, Crown, Gift } from 'lucide-react'
import { useSite } from '../useSite'
import { LETRIXA_PLAY_URL, PREMIUM_PROMO_ACTIVE } from '../config'

/**
 * Franja fija sobre la cabecera, en TODAS las páginas mientras dure la promo:
 * "PUBLICIDAD ELIMINADA · Hasta el 31 de diciembre todos son Premium gratis".
 */
export function PromoStrip() {
  const { c } = useSite()
  if (!PREMIUM_PROMO_ACTIVE) return null
  return (
    <a className="promo-strip" href={LETRIXA_PLAY_URL} rel="noopener">
      <span className="promo-strip__badge"><Ban size={15} aria-hidden="true" /> {c.promo.badge}</span>
      <span className="promo-strip__text">{c.promo.strip}</span>
    </a>
  )
}

/** Bloque grande de anuncio (home y ficha de LETRIXA). */
export function PromoSpotlight() {
  const { c } = useSite()
  if (!PREMIUM_PROMO_ACTIVE) return null
  const p = c.promo
  return (
    <section className="section promo-sec" aria-labelledby="promo-title">
      <div className="wrap">
        <div className="promo">
          <div className="promo__emblem" aria-hidden="true">
            <span className="promo__crown"><Crown size={44} /></span>
          </div>
          <div className="promo__body">
            <p className="promo__badge">{p.badge}</p>
            <h2 id="promo-title">{p.title}</h2>
            <p className="promo__desc">{p.desc}</p>
            <ul className="promo__points">
              {p.points.map((pt) => <li key={pt}><Gift size={16} aria-hidden="true" /> {pt}</li>)}
            </ul>
            <a className="btn promo__cta" href={LETRIXA_PLAY_URL} rel="noopener">{p.cta}</a>
          </div>
        </div>
      </div>
    </section>
  )
}
