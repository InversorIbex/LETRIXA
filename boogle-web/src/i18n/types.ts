// Tipos del sistema de internacionalización del web de LETRIXA.
// Un único objeto `Translations` por idioma de contenido; los componentes lo
// consumen con acceso tipado (`t.hero.title`).

export interface ModeItem {
  tag: string
  title: string
  desc: string
  features: [string, string, string]
}

export interface FeatureItem {
  title: string
  desc: string
}

export interface FaqItemT {
  q: string
  a: string
}

export interface LegalSection {
  title: string
  body: string
}

export interface LegalPage {
  title: string
  sections: LegalSection[]
}

export interface SeoMeta {
  /** <title> y og:title de la home (≈60 caracteres). */
  title: string
  /** meta description / og:description de la home (≈155 caracteres). */
  description: string
  /** Palabras clave para posicionar "juego de palabras" en cada idioma. */
  keywords: string
}

export interface Translations {
  seo: SeoMeta
  nav: {
    privacy: string
    terms: string
    download: string
  }
  footer: {
    privacy: string
    terms: string
    contact: string
  }
  hero: {
    badge: string
    titleLine1: string
    titleLine2: string
    desc: string
    ctaSecondary: string
    scrollCue: string
  }
  playStore: {
    label: string // p.ej. "DESCARGA EN"
    googlePlay: string
  }
  stats: {
    languages: string
    achievements: string
    levels: string
    words: string
  }
  modes: {
    kicker: string
    titleStart: string
    titleHighlight: string
    lead: string
    list: ModeItem[] // 5
  }
  showcase: {
    badge: string
    titleStart: string
    titleHighlight: string
    desc: string
    items: [string, string, string]
  }
  features: {
    kicker: string
    titleLine1: string
    titleLine2: string
    lead: string
    list: FeatureItem[] // 6
  }
  premium: {
    badge: string
    titleLine1: string
    titleLine2: string
    desc: string
  }
  faq: {
    kicker: string
    title: string
    lead: string
    items: FaqItemT[] // 6
  }
  finalCta: {
    titleStart: string
    titleHighlight: string
    desc: string
    releaseNote: string // {email} se reemplaza por el enlace
  }
  notFound: {
    title: string
    desc: string
    button: string
  }
  duel: {
    title: string
    descAndroid: string
    descDesktop: string
    download: string
    challengeLabel: string // "Reto:"
  }
  join: {
    title: string
    descAndroid: string
    descDesktop: string
    download: string
    codeLabel: string // "Código:"
  }
  friend: {
    title: string
    descAndroid: string
    descDesktop: string
    download: string
    codeLabel: string
  }
  legal: {
    back: string
    lastUpdated: string // "Última actualización: 1 de enero de 2026 · Versión 1.0.0"
    privacy: LegalPage
    terms: LegalPage
    deleteAccount: LegalPage
  }
}
