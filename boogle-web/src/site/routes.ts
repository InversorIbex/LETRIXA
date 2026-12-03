// Mapa de URLs del sitio estático. Es la ÚNICA fuente de rutas: la usan el
// build (páginas, sitemap, hreflang), la cabecera, el pie y los enlaces internos.
//
// Idiomas de CONTENIDO, no de juego: la app tiene 12 (en-US/en-GB y pt-BR/pt-PT
// aparte, porque sus diccionarios difieren), pero la web tenía las variantes
// regionales con el mismo texto palabra por palabra, y Google trata eso como
// duplicado. Diez URLs con contenido distinto valen más que doce con dos pares
// clonados. Las antiguas /en-us, /en-gb, /pt-br y /pt-pt redirigen (vercel.json).
//
// El inglés vive en la raíz (/, /letrixa, ...) y hace de x-default; el resto
// lleva prefijo (/es, /es/letrixa, ...).

import { LEXIBLITZ_SITE_URL, WEXEL_SITE_URL } from './config'

export const SITE_URL = 'https://www.letrixa.app'

export const LANGS = ['en', 'es', 'fr', 'de', 'it', 'pt', 'nl', 'id', 'tr', 'pl'] as const
export type Lang = (typeof LANGS)[number]
export const DEFAULT_LANG: Lang = 'en'

export const LANG_META: Record<Lang, { name: string; htmlLang: string; ogLocale: string }> = {
  en: { name: 'English', htmlLang: 'en', ogLocale: 'en_US' },
  es: { name: 'Español', htmlLang: 'es', ogLocale: 'es_ES' },
  fr: { name: 'Français', htmlLang: 'fr', ogLocale: 'fr_FR' },
  de: { name: 'Deutsch', htmlLang: 'de', ogLocale: 'de_DE' },
  it: { name: 'Italiano', htmlLang: 'it', ogLocale: 'it_IT' },
  pt: { name: 'Português', htmlLang: 'pt', ogLocale: 'pt_BR' },
  nl: { name: 'Nederlands', htmlLang: 'nl', ogLocale: 'nl_NL' },
  id: { name: 'Bahasa Indonesia', htmlLang: 'id', ogLocale: 'id_ID' },
  tr: { name: 'Türkçe', htmlLang: 'tr', ogLocale: 'tr_TR' },
  pl: { name: 'Polski', htmlLang: 'pl', ogLocale: 'pl_PL' },
}

export const GUIDE_IDS = ['howToPlay', 'friends', 'competitive', 'daily', 'offline', 'wordPuzzles'] as const
export type GuideId = (typeof GUIDE_IDS)[number]

/**
 * Guías de LETRIXA propiamente dichas. 'wordPuzzles' es otra cosa: una página
 * para quien busca crucigramas, rueda de letras, sopa de letras o anagramas, que
 * le dice qué juego de los nuestros encaja (sobre todo Wexel). Vive aquí porque
 * letrixa.app es el dominio con autoridad, pero no sale en "Aprende LETRIXA".
 */
export const LETRIXA_GUIDE_IDS: GuideId[] = GUIDE_IDS.filter((g) => g !== 'wordPuzzles')

export const LEGAL_IDS = ['privacy', 'terms', 'deleteAccount'] as const
export type LegalId = (typeof LEGAL_IDS)[number]

export type PageId = 'home' | 'letrixa' | GuideId | LegalId

/**
 * Slugs de las guías, en el idioma de cada página: la URL también se lee en el
 * resultado de Google, y "juego-de-palabras-con-amigos" dice más a quien busca
 * en español que "word-game-with-friends".
 */
const GUIDE_SLUGS: Record<GuideId, Record<Lang, string>> = {
  howToPlay: {
    en: 'boggle-style-word-game',
    es: 'juego-tipo-boggle',
    fr: 'jeu-type-boggle',
    de: 'boggle-alternative',
    it: 'gioco-tipo-boggle',
    pt: 'jogo-tipo-boggle',
    nl: 'boggle-alternatief',
    id: 'game-mirip-boggle',
    tr: 'boggle-benzeri-kelime-oyunu',
    pl: 'gra-typu-boggle',
  },
  friends: {
    en: 'word-game-with-friends',
    es: 'juego-de-palabras-con-amigos',
    fr: 'jeu-de-mots-entre-amis',
    de: 'wortspiel-mit-freunden',
    it: 'gioco-di-parole-con-amici',
    pt: 'jogo-de-palavras-com-amigos',
    nl: 'woordspel-met-vrienden',
    id: 'permainan-kata-dengan-teman',
    tr: 'arkadaslarla-kelime-oyunu',
    pl: 'gra-slowna-ze-znajomymi',
  },
  competitive: {
    en: 'competitive-word-game',
    es: 'juego-de-palabras-competitivo',
    fr: 'jeu-de-mots-competitif',
    de: 'wortspiel-1-gegen-1',
    it: 'gioco-di-parole-competitivo',
    pt: 'jogo-de-palavras-competitivo',
    nl: 'competitief-woordspel',
    id: 'permainan-kata-kompetitif',
    tr: 'rekabetci-kelime-oyunu',
    pl: 'gra-slowna-1-na-1',
  },
  daily: {
    en: 'daily-word-challenge',
    es: 'reto-diario-de-palabras',
    fr: 'defi-mot-du-jour',
    de: 'taegliches-wortraetsel',
    it: 'sfida-parola-del-giorno',
    pt: 'desafio-diario-de-palavras',
    nl: 'dagelijkse-woorduitdaging',
    id: 'tantangan-kata-harian',
    tr: 'gunluk-kelime-bulmacasi',
    pl: 'codzienne-wyzwanie-slowne',
  },
  wordPuzzles: {
    en: 'crossword-and-word-wheel-games',
    es: 'crucigramas-y-rueda-de-letras',
    fr: 'mots-croises-et-roue-de-lettres',
    de: 'kreuzwortraetsel-und-buchstabenrad',
    it: 'cruciverba-e-ruota-di-lettere',
    pt: 'palavras-cruzadas-e-roda-de-letras',
    nl: 'kruiswoordpuzzels-en-letterwiel',
    id: 'teka-teki-silang-dan-roda-huruf',
    tr: 'bulmaca-ve-harf-carki-oyunlari',
    pl: 'krzyzowki-i-kolo-liter',
  },
  offline: {
    en: 'offline-word-game',
    es: 'juego-de-palabras-sin-internet',
    fr: 'jeu-de-mots-sans-internet',
    de: 'wortspiel-ohne-internet',
    it: 'gioco-di-parole-senza-internet',
    pt: 'jogo-de-palavras-sem-internet',
    nl: 'woordspel-zonder-internet',
    id: 'game-kata-offline',
    tr: 'internetsiz-kelime-oyunu',
    pl: 'gra-slowna-bez-internetu',
  },
}

/** Las legales conservan el slug inglés en todos los idiomas: /privacy es la URL declarada en Play Console. */
const FIXED_SLUGS: Record<'letrixa' | LegalId, string> = {
  letrixa: 'letrixa',
  privacy: 'privacy',
  terms: 'terms',
  deleteAccount: 'delete-account',
}

function slugOf(page: Exclude<PageId, 'home'>, lang: Lang): string {
  return page in GUIDE_SLUGS ? GUIDE_SLUGS[page as GuideId][lang] : FIXED_SLUGS[page as 'letrixa' | LegalId]
}

/** Ruta pública: ('home','en') → '/', ('home','es') → '/es', ('friends','es') → '/es/juego-de-palabras-con-amigos'. */
export function pathFor(page: PageId, lang: Lang): string {
  const prefix = lang === DEFAULT_LANG ? '' : `/${lang}`
  if (page === 'home') return prefix || '/'
  return `${prefix}/${slugOf(page, lang)}`
}

/** URL absoluta (canónica). */
export function urlFor(page: PageId, lang: Lang): string {
  return `${SITE_URL}${pathFor(page, lang)}`
}

/** Todas las páginas indexables del sitio, en el orden en que se generan. */
export const ALL_PAGES: PageId[] = ['home', 'letrixa', ...GUIDE_IDS, ...LEGAL_IDS]

/** Resuelve una ruta a su página (lo usa la vista previa de desarrollo). */
export function resolvePath(pathname: string): { page: PageId; lang: Lang } | null {
  const clean = pathname.replace(/\/+$/, '') || '/'
  for (const lang of LANGS) {
    for (const page of ALL_PAGES) {
      if (pathFor(page, lang) === clean) return { page, lang }
    }
  }
  return null
}

// ── LexiBlitz ────────────────────────────────────────────────────────────────
// Otro proyecto, con su propia web (config.ts, LEXIBLITZ_SITE_URL). Antes se
// servía bajo letrixa.app/lexiblitz por un rewrite de Vercel; ahora se enlaza
// fuera, y /lexiblitz/* redirige allí (vercel.json) para no perder los enlaces
// viejos. Solo tiene siete idiomas; para el resto se enlaza su versión inglesa.
const LEXIBLITZ_LOCALES: Partial<Record<Lang, string>> = {
  en: 'en', es: 'es', fr: 'fr', de: 'de', it: 'it', pt: 'pt', tr: 'tr',
}

/** URL absoluta de la web de LexiBlitz en el idioma más cercano. */
export function lexiblitzUrl(lang: Lang): string {
  return `${LEXIBLITZ_SITE_URL}/${LEXIBLITZ_LOCALES[lang] ?? 'en'}`
}

// ── Wexel ────────────────────────────────────────────────────────────────────
// Su web vive en su propio dominio (config.ts) con cinco idiomas: el español en
// la raíz y el resto con prefijo. Para los idiomas que Wexel no tiene se enlaza
// su versión inglesa, que es la que esa persona jugaría.
export type WexelLang = 'es' | 'en' | 'pt' | 'fr' | 'it'
const WEXEL_LOCALES: Partial<Record<Lang, WexelLang>> = { es: 'es', en: 'en', pt: 'pt', fr: 'fr', it: 'it' }

/** ¿Tiene Wexel este idioma? Solo en esos se le da el enlazado fuerte (pie, guías, tarjetas extra). */
export function wexelLangOf(lang: Lang): WexelLang | undefined {
  return WEXEL_LOCALES[lang]
}

/**
 * Páginas de la web de Wexel a las que enlazamos (wexel/web/src/site/routes.ts,
 * SLUGS). Si allí cambia un slug, cambia aquí: el build no lo comprueba.
 */
export const WEXEL_PAGES = ['crosswords', 'wheel', 'finder', 'blog', 'daily', 'wordgames', 'forge', 'friends', 'offline'] as const
export type WexelPage = (typeof WEXEL_PAGES)[number]
/** Las tres que la home presenta en tarjeta con texto propio (c.home.wexelGuides). */
export const WEXEL_GUIDES = ['crosswords', 'daily', 'forge'] as const satisfies readonly WexelPage[]
export type WexelGuide = (typeof WEXEL_GUIDES)[number]
const WEXEL_SLUGS: Record<WexelPage, Record<WexelLang, string>> = {
  crosswords: { es: 'crucigramas-gratis', en: 'free-crossword-puzzles', pt: 'palavras-cruzadas-gratis', fr: 'mots-croises-gratuits', it: 'cruciverba-gratis' },
  wheel: { es: 'juego-de-rueda-de-letras', en: 'word-wheel-game', pt: 'jogo-de-roda-de-letras', fr: 'jeu-de-roue-de-lettres', it: 'gioco-della-ruota-di-lettere' },
  finder: { es: 'palabras-con-letras', en: 'word-unscrambler', pt: 'palavras-com-letras', fr: 'trouver-des-mots-avec-des-lettres', it: 'trova-parole-con-lettere' },
  blog: { es: 'palabra-del-dia', en: 'word-of-the-day', pt: 'palavra-do-dia', fr: 'mot-du-jour', it: 'parola-del-giorno' },
  daily: { es: 'reto-diario-de-palabras', en: 'daily-word-challenge', pt: 'desafio-diario-de-palavras', fr: 'defi-de-mots-du-jour', it: 'sfida-di-parole-del-giorno' },
  wordgames: { es: 'juegos-de-palabras', en: 'word-games', pt: 'jogos-de-palavras', fr: 'jeux-de-mots', it: 'giochi-di-parole' },
  forge: { es: 'juego-de-palabras-roguelike', en: 'roguelike-word-game', pt: 'jogo-de-palavras-roguelike', fr: 'jeu-de-mots-roguelike', it: 'gioco-di-parole-roguelike' },
  friends: { es: 'juego-de-palabras-con-amigos', en: 'word-game-with-friends', pt: 'jogo-de-palavras-com-amigos', fr: 'jeu-de-mots-entre-amis', it: 'gioco-di-parole-con-gli-amici' },
  offline: { es: 'juego-de-palabras-sin-internet', en: 'offline-word-game', pt: 'jogo-de-palavras-sem-internet', fr: 'jeu-de-mots-sans-internet', it: 'gioco-di-parole-senza-internet' },
}

export const isWexelPage = (p: string): p is WexelPage => (WEXEL_PAGES as readonly string[]).includes(p)

/** URL absoluta de la web de Wexel (portada o una de sus páginas) en el idioma más cercano. */
export function wexelUrl(lang: Lang, page?: WexelPage): string {
  const wl = WEXEL_LOCALES[lang] ?? 'en'
  const prefix = wl === 'es' ? '' : `/${wl}`
  if (!page) return `${WEXEL_SITE_URL}${prefix || '/'}`
  return `${WEXEL_SITE_URL}${prefix}/${WEXEL_SLUGS[page][wl]}`
}
