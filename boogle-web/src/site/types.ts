// Forma del contenido de marketing por idioma (src/site/content/<idioma>.ts).
//
// Los textos admiten dos marcas mínimas, que resuelve <RichText>:
//   **negrita**             → <strong>
//   [texto](page:friends)   → enlace interno a esa página EN EL MISMO IDIOMA
//   [texto](wexel:daily)    → enlace a la web de Wexel (home o una de WEXEL_PAGES en routes.ts)
// Así el enlazado interno lo decide quien escribe el texto, con un ancla natural,
// y la URL localizada la pone el código (routes.ts).

import type { GuideId } from './routes'

export interface Faq {
  q: string
  a: string
}

export interface TitledText {
  title: string
  desc: string
}

export interface Seo {
  /** <title>: único por página, idealmente ≤ 60 caracteres. */
  title: string
  /** meta description: única por página, ≈ 140-160 caracteres. */
  description: string
}

export interface GuideSection {
  /** Ancla del índice ("#reglas"). */
  id: string
  h2: string
  body?: string[]
  list?: string[]
  ordered?: boolean
  table?: { head: [string, string]; rows: [string, string][] }
}

export interface Guide extends Seo {
  /** Nombre corto para la miga de pan y el pie. */
  crumb: string
  /** Tarjeta que enlaza a la guía desde otras páginas (el título es el ancla). */
  card: TitledText
  eyebrow: string
  h1: string
  lead: string
  sections: GuideSection[]
  faq: Faq[]
  /** Nota al pie opcional (p. ej. la de marca registrada de Boggle). */
  note?: string
}

export interface PortalCopy {
  tagline: string
  desc: string
  points: [string, string, string]
}

/** Promoción "Publicidad eliminada + Premium gratis hasta el 31-dic" (config.ts). */
export interface PromoCopy {
  /** Rótulo gritón: "PUBLICIDAD ELIMINADA". */
  badge: string
  /** Frase de la franja superior, junto al rótulo. */
  strip: string
  title: string
  desc: string
  points: string[]
  cta: string
}

export interface SiteContent {
  promo: PromoCopy
  ui: {
    skipToContent: string
    menu: string
    language: string
    navGames: string
    navHowToPlay: string
    /** "Descargar {app}": botones de descarga de la cabecera. */
    downloadTpl: string
    playBadgeTop: string
    discoverTpl: string
    joinWaitlist: string
    statusFree: string
    statusBeta: string
    /** Chip "Nuevo" de Wexel, el lanzamiento destacado de la home. */
    statusNew: string
    breadcrumbHome: string
    onThisPage: string
    faqTitle: string
    relatedTitle: string
    footerTagline: string
    footerGames: string
    footerGuides: string
    footerLegal: string
    browserDemo: string
    privacy: string
    terms: string
    deleteAccount: string
    contact: string
    legalDesc: { privacy: string; terms: string; deleteAccount: string }
    notFoundTitle: string
    notFoundDesc: string
    notFoundCta: string
  }
  home: Seo & {
    eyebrow: string
    h1: string
    lead: string
    /** Wexel va destacado: tarjeta ancha encima de las otras dos. */
    wexel: Omit<PortalCopy, 'points'> & {
      /** Lo que es, junto al nombre: "Crucigramas". */
      kind: string
      points: string[]
    }
    letrixa: PortalCopy
    lexiblitz: PortalCopy
    compareTitle: string
    compareLead: string
    compareRows: { label: string; letrixa: string; lexiblitz: string; wexel: string }[]
    /** Etiqueta de la última fila; sus celdas salen de LEXIBLITZ_IS_LIVE (config.ts). */
    compareAvailability: string
    /** Título de la sección de guías en la ficha de LETRIXA. */
    guidesTitle: string
    /** Sección "Aprende a jugar" de la home: guías de Wexel (en su web), de LETRIXA y secciones de la web de LexiBlitz. */
    learnTitle: string
    learnLead: string
    /** Tarjetas a tres guías de la web de Wexel: crucigramas, reto diario y La Forja (WEXEL_GUIDES en routes.ts). */
    wexelGuides: [TitledText, TitledText, TitledText]
    lexiGuides: [TitledText, TitledText, TitledText]
    whyTitle: string
    why: [TitledText, TitledText, TitledText]
    faq: Faq[]
    ctaTitle: string
    ctaDesc: string
  }
  letrixa: Seo & {
    eyebrow: string
    h1: string
    lead: string
    stats: { value: string; label: string }[]
    howTitle: string
    howLead: string
    howSteps: [TitledText, TitledText, TitledText]
    modesTitle: string
    modesLead: string
    modes: (TitledText & { tag: string; guide: GuideId })[]
    featuresTitle: string
    features: TitledText[]
    premiumTitle: string
    premiumDesc: string
    premiumPoints: string[]
    languagesTitle: string
    languagesDesc: string
    faq: Faq[]
    ctaTitle: string
    ctaDesc: string
  }
  guides: Record<GuideId, Guide>
}
