import { ChevronDown } from 'lucide-react'
import { RichText } from '../context'
import type { Faq } from '../types'

/**
 * Preguntas frecuentes con <details>: se abren sin JavaScript y la respuesta
 * está en el HTML servido (Google la lee aunque esté plegada). Es el mismo texto
 * que va al FAQPage del JSON-LD.
 */
export function FaqList({ items }: { items: Faq[] }) {
  return (
    <div className="faq">
      {items.map((f) => (
        <details key={f.q} className="faq__item">
          <summary>
            <h3>{f.q}</h3>
            <ChevronDown size={20} aria-hidden="true" />
          </summary>
          <p><RichText text={f.a} /></p>
        </details>
      ))}
    </div>
  )
}
