import { useEffect } from 'react'
import { useLocation } from 'react-router-dom'
import './site.css'
import { resolvePath } from './routes'
import { NotFoundPage, SitePage } from './SitePage'

/** Solo desarrollo: pinta las páginas estáticas dentro de Vite para verlas con recarga en caliente. */
export default function DevSitePreview() {
  const { pathname } = useLocation()
  const match = resolvePath(pathname)

  useEffect(() => {
    document.body.classList.add('site')
    return () => document.body.classList.remove('site')
  }, [])

  return match ? <SitePage page={match.page} lang={match.lang} /> : <NotFoundPage />
}
