// Datos del producto que aparecen en la web. Todo lo que cambie el día de un
// lanzamiento o de una subida de precio se toca aquí, no por las páginas.

export const LETRIXA_PLAY_URL = 'https://play.google.com/store/apps/details?id=com.letrixa.app'

/**
 * LexiBlitz ya está publicado en Google Play (IS_LIVE_ON_PLAY = true en su
 * proyecto). Con `true` la home y la cabecera enlazan a su ficha de Play; con
 * `false` volverían a ofrecer la lista de espera y la etiqueta "Beta", porque
 * una ficha en prueba cerrada no la puede abrir el público.
 * Cámbialo a la vez que su web/src/config.ts.
 */
export const LEXIBLITZ_IS_LIVE = true
export const LEXIBLITZ_PLAY_URL = 'https://play.google.com/store/apps/details?id=com.lexiblitz.app'
/**
 * Web de LexiBlitz (Render). Ya no se sirve bajo letrixa.app/lexiblitz: el
 * proyecto lexi-blitz.vercel.app dejó de responder y la web se mudó aquí.
 * Si le ponen dominio propio, cámbialo aquí y en el redirect de vercel.json.
 */
export const LEXIBLITZ_SITE_URL = 'https://lexiblitz.onrender.com'

/**
 * Wexel (crucigramas con rueda de letras) es el lanzamiento destacado de la
 * home. A diferencia de LexiBlitz no se sirve bajo letrixa.app: tiene su propio
 * dominio y su web (proyecto wexel/web), así que se enlaza fuera (routes.ts,
 * wexelUrl). Si su dominio cambia, cambia en wexel/web/src/site/config.ts y aquí.
 */
export const WEXEL_SITE_URL = 'https://www.wexelwordgame.app'
export const WEXEL_PLAY_URL = 'https://play.google.com/store/apps/details?id=com.wexel.app'

/**
 * Promoción "Publicidad eliminada": LETRIXA quita los anuncios y quien entre
 * antes del 1-ene-2027 (00:00 en España) es Premium gratis PARA SIEMPRE.
 * Misma fecha que la app (lib/services/premium_promo.dart) y las Edge Functions
 * (supabase/functions/_shared/premium.ts).
 *
 * La web es HTML estático: el aviso se decide AL CONSTRUIR. Pasado el 31-dic hay
 * que volver a desplegar para que desaparezca.
 */
export const PREMIUM_PROMO_ENDS_AT = Date.UTC(2026, 11, 31, 23)
export const PREMIUM_PROMO_ACTIVE = Date.now() < PREMIUM_PROMO_ENDS_AT

export const CONTACT_EMAIL = 'letrixagame@gmail.com'
export const SOCIAL = {
  instagram: 'https://www.instagram.com/letrixaapp/',
  tiktok: 'https://www.tiktok.com/@letrixaapp',
}

/** Cifras verificadas en el código de la app (boogle-app). Si cambian allí, cambian aquí. */
export const FACTS = {
  gameLanguages: 12,
  achievements: 100,
  bots: 17,
  leagueTiers: 11,
  startingElo: 1000,
  playerLevels: 15,
  premiumPrice: '4,99 €',
  premiumYears: 5,
  freeMultiplayerPerDay: 15,
}

/** Los 12 idiomas de juego, con su nombre nativo (para las listas visibles). */
export const GAME_LANGUAGES = [
  'Español', 'English (US)', 'English (UK)', 'Français', 'Deutsch', 'Italiano',
  'Português (BR)', 'Português (PT)', 'Nederlands', 'Bahasa Indonesia', 'Türkçe', 'Polski',
]
