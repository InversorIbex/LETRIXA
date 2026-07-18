import { Navigate } from 'react-router-dom'
import { useLanguage } from '../i18n/LanguageContext'

/**
 * La raíz (letrixa.app/) redirige a la home del idioma detectado/guardado
 * (/es, /en-gb, ...). Es el patrón x-default: una entrada neutra que lleva a
 * cada visitante a su idioma, y evita duplicar contenido entre "/" y "/en-gb".
 */
export default function RootRedirect() {
  const { locale } = useLanguage()
  return <Navigate to={`/${locale.code.toLowerCase()}`} replace />
}
