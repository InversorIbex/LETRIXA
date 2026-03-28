import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.tsx'
import { soundService } from './services/soundService'

// AudioContext requires a user gesture before it can be created
document.addEventListener('click', () => soundService.init(), { once: true })

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <App />
  </StrictMode>,
)
