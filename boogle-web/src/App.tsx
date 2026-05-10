import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { BrowserRouter, Routes, Route } from 'react-router-dom'
import { Toaster } from 'react-hot-toast'
import { Layout } from './components/layout/Layout'
import Home from './pages/Home'
import Solo from './pages/Solo'
import Multiplayer from './pages/Multiplayer'
import GameRoom from './pages/GameRoom'
import DailyChallenge from './pages/DailyChallenge'
import Premium from './pages/Premium'
import Achievements from './pages/Achievements'
import Profile from './pages/Profile'
import AuthCallback from './pages/AuthCallback'
import Privacy from './pages/Privacy'
import Terms from './pages/Terms'
import NotFound from './pages/NotFound'

const queryClient = new QueryClient()

export default function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <BrowserRouter>
        <Routes>
          <Route element={<Layout />}>
            <Route path="/" element={<Home />} />
            <Route path="/solo" element={<Solo />} />
            <Route path="/solo/:mode" element={<Solo />} />
            <Route path="/multiplayer" element={<Multiplayer />} />
            <Route path="/join/:code" element={<Multiplayer />} />
            <Route path="/room/:code" element={<GameRoom />} />
            <Route path="/daily" element={<DailyChallenge />} />
            <Route path="/premium" element={<Premium />} />
            <Route path="/achievements" element={<Achievements />} />
            <Route path="/profile" element={<Profile />} />
            <Route path="/auth/callback" element={<AuthCallback />} />
            <Route path="/privacy" element={<Privacy />} />
            <Route path="/terms" element={<Terms />} />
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
    </QueryClientProvider>
  )
}
