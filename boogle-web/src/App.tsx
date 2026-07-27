import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { BrowserRouter, Routes, Route } from 'react-router-dom'
import { Toaster } from 'react-hot-toast'
import { Layout } from './components/layout/Layout'
import { LanguageProvider } from './i18n/LanguageContext'
import LocalizedHome from './pages/LocalizedHome'
import RootRedirect from './pages/RootRedirect'
import Privacy from './pages/Privacy'
import Terms from './pages/Terms'
import DeleteAccount from './pages/DeleteAccount'
import Duel from './pages/Duel'
import Join from './pages/Join'
import Friend from './pages/Friend'
import DailyChallenge from './pages/DailyChallenge'
import NotFound from './pages/NotFound'

const queryClient = new QueryClient()

export default function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <LanguageProvider>
      <BrowserRouter>
        <Routes>
          <Route element={<Layout />}>
            {/* La raíz redirige al idioma del visitante (/es, /en-gb, ...). */}
            <Route path="/" element={<RootRedirect />} />
            {/* Home por idioma: /es, /it, /fr, /pt-br, ... (indexado por idioma) */}
            <Route path="/:lang" element={<LocalizedHome />} />
            <Route path="/privacy" element={<Privacy />} />
            <Route path="/terms" element={<Terms />} />
            <Route path="/delete-account" element={<DeleteAccount />} />
            <Route path="/eliminar-cuenta" element={<DeleteAccount />} />
            <Route path="/duel/:id" element={<Duel />} />
            <Route path="/join/:code" element={<Join />} />
            <Route path="/friend/:code" element={<Friend />} />
            {/* Prototipo del reto diario web. Sólo tiene contenido en dev: en
                producción la página avisa de que hace falta el servidor, y el
                tablero con sus soluciones no entra en el bundle. */}
            <Route path="/reto" element={<DailyChallenge />} />
            <Route path="/:lang/reto" element={<DailyChallenge />} />
            <Route path="*" element={<NotFound />} />
          </Route>
        </Routes>
        <Toaster
          position="top-center"
          toastOptions={{
            style: {
              background: '#1a1a2e',
              color: '#e8e8f0',
              border: '1px solid rgba(255,255,255,0.1)',
            },
          }}
        />
      </BrowserRouter>
      </LanguageProvider>
    </QueryClientProvider>
  )
}
