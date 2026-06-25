import type { Translations } from '../types'
import type { ContentLang } from '../locales'
import { es } from './es'
import { en } from './en'
import { fr } from './fr'
import { de } from './de'
import { it } from './it'
import { pt } from './pt'
import { nl } from './nl'
import { id } from './id'
import { tr } from './tr'
import { pl } from './pl'

export const translations: Record<ContentLang, Translations> = {
  es, en, fr, de, it, pt, nl, id, tr, pl,
}
