import type { Lang } from '../routes'
import type { SiteContent } from '../types'
import { en } from './en'
import { es } from './es'
import { fr } from './fr'
import { de } from './de'
import { it } from './it'
import { pt } from './pt'
import { nl } from './nl'
import { id } from './id'
import { tr } from './tr'
import { pl } from './pl'

export const content: Record<Lang, SiteContent> = { en, es, fr, de, it, pt, nl, id, tr, pl }
