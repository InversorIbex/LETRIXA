import { lazy, Suspense } from 'react'
import { BrowserRouter, Routes, Route } from 'react-router-dom'
import { Layout } from './components/layout/Layout'
import { LanguageProvider } from './i18n/LanguageContext'
import Duel from './pages/Duel'
import Join from './pages/Join'
import Friend from './pages/Friend'
import DailyChallenge from './pages/DailyChallenge'
import NotFound from './pages/NotFound'

// La SPA solo sirve lo que depende del navegador: las páginas puente de los
// enlaces que comparte la app (/duel, /join, /friend) y el tablero web (/reto).
// Home, LETRIXA, guías y legales son HTML estático generado en el build
// (src/entry-server.tsx) y en producción ni siquiera cargan este bundle.
//
// En desarrollo, cualquier otra ruta pinta esas mismas páginas estáticas para
// poder trabajarlas con recarga en caliente.
const DevSitePreview = import.meta.env.DEV ? lazy(() => import('./site/DevSitePreview')) : null

export default function App() {
  return (
    <LanguageProvider>
      <BrowserRouter>
        <Routes>
          <Route element={<Layout />}>
            <Route path="/duel/:id" element={<Duel />} />
            <Route path="/join/:code" element={<Join />} />
            <Route path="/friend/:code" element={<Friend />} />
            <Route path="/reto" element={<DailyChallenge />} />
            <Route path="/:lang/reto" element={<DailyChallenge />} />
            {!DevSitePreview && <Route path="*" element={<NotFound />} />}
          </Route>
          {DevSitePreview && (
            <Route path="*" element={<Suspense fallback={null}><DevSitePreview /></Suspense>} />
          )}
        </Routes>
      </BrowserRouter>
    </LanguageProvider>
  )
}
