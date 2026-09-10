// Tipos del sistema de internacionalización del web de LETRIXA.
// Un único objeto `Translations` por idioma de contenido; los componentes lo
// consumen con acceso tipado (`t.hero.title`).

export interface LegalSection {
  title: string
  body: string
}

export interface LegalPage {
  title: string
  sections: LegalSection[]
}

/**
 * Textos del reto diario web. Los marcadores se sustituyen en runtime:
 * {w} palabra · {p} puntos · {b} bonus · {s} segundos · {n} encontradas
 * {total} soluciones del tablero · {max} puntuación máxima posible.
 */
export interface DailyStrings {
  nameLabel: string
  nameHint: string
  /** Enlace de la barra superior. */
  navCta: string
  loading: string
  timeLabel: string
  pointsLabel: string
  wordsLabel: string
  tap: string
  drag: string
  sound: string
  muted: string
  themeLight: string
  themeDark: string
  home: string
  hiddenLabel: string
  hiddenBonusNow: string
  hiddenNextIn: string
  hiddenNoMore: string
  submit: string
  clear: string
  finishNow: string
  restart: string
  msgMin3: string
  msgAlready: string
  msgNotInDict: string
  msgHidden: string
  msgSevenNotHidden: string
  msgPlain: string
  helpTap: string
  helpDrag: string
  foundTitle: string
  foundNone: string
  endSummary: string
  endHiddenYes: string
  endHiddenNo: string
  endMissed: string
  endPitch: string
  boardTitle: string
  boardPlayer: string
  boardPoints: string
  boardYou: string
  boardSample: string
}

export interface Translations {
  daily: DailyStrings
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
