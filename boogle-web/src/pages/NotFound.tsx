import { Link } from 'react-router-dom'
import { Button } from '../components/ui/Button'

export default function NotFound() {
  return (
    <div className="min-h-[60vh] flex flex-col items-center justify-center gap-6 text-center px-4">
      <div className="font-display text-8xl font-bold text-brand-cyan opacity-40">404</div>
      <h1 className="font-display text-2xl font-bold text-brand-text">Página no encontrada</h1>
      <p className="text-brand-muted">La página que buscas no existe o fue movida.</p>
      <Link to="/">
        <Button>Volver al inicio</Button>
      </Link>
    </div>
  )
}
