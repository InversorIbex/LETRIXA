import Link from 'next/link'
import Image from 'next/image'
import { Trophy, Users, Download, Play } from 'lucide-react'

export default function Home() {
  return (
    <div className="min-h-screen bg-gradient-to-br from-primary via-secondary to-accent">
      {/* Hero Section */}
      <section className="container mx-auto px-4 py-20 text-center">
        {/* Logo LETRIXA */}
        <div className="flex justify-center mb-8">
          <Image 
            src="/letrixa_logo.png" 
            alt="LETRIXA" 
            width={600} 
            height={300}
            className="max-w-full h-auto"
            priority
          />
        </div>
        <p className="text-xl text-white/80 max-w-2xl mx-auto mb-12">
          El juego multijugador de palabras más divertido. 
          Encuentra palabras en tableros de letras y compite con tus amigos.
        </p>
        <div className="flex flex-col sm:flex-row gap-4 justify-center">
          <Link
            href="#download"
            className="bg-white text-primary px-8 py-4 rounded-lg font-bold text-lg hover:bg-gray-100 transition"
          >
            <Download className="inline mr-2" />
            Descargar App
          </Link>
          <Link
            href="/rankings"
            className="bg-white/20 text-white px-8 py-4 rounded-lg font-bold text-lg hover:bg-white/30 transition backdrop-blur"
          >
            <Trophy className="inline mr-2" />
            Ver Rankings
          </Link>
        </div>
      </section>

      {/* Features */}
      <section className="container mx-auto px-4 py-20">
        <div className="grid md:grid-cols-3 gap-8">
          <div className="bg-white/10 backdrop-blur rounded-xl p-8 text-center">
            <Users className="w-16 h-16 mx-auto mb-4 text-white" />
            <h3 className="text-2xl font-bold text-white mb-4">Multijugador</h3>
            <p className="text-white/80">
              Juega con hasta 8 amigos en tiempo real. Crea salas y únete con un código QR.
            </p>
          </div>
          <div className="bg-white/10 backdrop-blur rounded-xl p-8 text-center">
            <Play className="w-16 h-16 mx-auto mb-4 text-white" />
            <h3 className="text-2xl font-bold text-white mb-4">5 Rondas</h3>
            <p className="text-white/80">
              Cada partida tiene 5 rondas emocionantes. Tableros de 4x4, 5x5 o 6x6.
            </p>
          </div>
          <div className="bg-white/10 backdrop-blur rounded-xl p-8 text-center">
            <Trophy className="w-16 h-16 mx-auto mb-4 text-white" />
            <h3 className="text-2xl font-bold text-white mb-4">Rankings</h3>
            <p className="text-white/80">
              Compite en rankings globales y semanales. Gana puntos y sube de nivel.
            </p>
          </div>
        </div>
      </section>

      {/* How to Play */}
      <section id="how-to-play" className="container mx-auto px-4 py-20">
        <h2 className="text-4xl font-bold text-white text-center mb-12">
          ¿Cómo Jugar?
        </h2>
        <div className="max-w-4xl mx-auto space-y-6 text-white/90">
          <div className="bg-white/10 backdrop-blur rounded-lg p-6">
            <h3 className="text-2xl font-bold mb-3">1. Elige tu nombre y avatar</h3>
            <p>Personaliza tu perfil con un nombre y un emoji divertido. No necesitas registrarte para jugar rápido.</p>
          </div>
          <div className="bg-white/10 backdrop-blur rounded-lg p-6">
            <h3 className="text-2xl font-bold mb-3">2. Crea o únete a una partida</h3>
            <p>El anfitrión crea una sala y genera un código QR. Los demás escanean el código para unirse.</p>
          </div>
          <div className="bg-white/10 backdrop-blur rounded-lg p-6">
            <h3 className="text-2xl font-bold mb-3">3. Encuentra palabras</h3>
            <p>Desliza sobre las letras contiguas para formar palabras válidas en español. Mientras más larga, más puntos.</p>
          </div>
          <div className="bg-white/10 backdrop-blur rounded-lg p-6">
            <h3 className="text-2xl font-bold mb-3">4. Sistema de puntuación</h3>
            <ul className="list-disc list-inside mt-2 space-y-1">
              <li>3 letras: No puntúa</li>
              <li>4 letras: +1 punto</li>
              <li>5 letras: +2 puntos</li>
              <li>6 letras: +4 puntos</li>
              <li>7+ letras: +6 puntos</li>
            </ul>
          </div>
          <div className="bg-white/10 backdrop-blur rounded-lg p-6">
            <h3 className="text-2xl font-bold mb-3">5. Gana la partida</h3>
            <p>Después de 5 rondas, el jugador con más puntos gana. ¡Compite por el mejor puntaje!</p>
          </div>
        </div>
      </section>

      {/* Download Section */}
      <section id="download" className="container mx-auto px-4 py-20 text-center">
        <h2 className="text-4xl font-bold text-white mb-8">Descarga la App</h2>
        <p className="text-xl text-white/80 mb-12 max-w-2xl mx-auto">
          Disponible para Android e iOS. Juega en cualquier momento, en cualquier lugar.
        </p>
        <div className="flex flex-col sm:flex-row gap-4 justify-center">
          <a
            href="#"
            className="bg-white text-primary px-8 py-4 rounded-lg font-bold text-lg hover:bg-gray-100 transition"
          >
            <Download className="inline mr-2" />
            Android
          </a>
          <a
            href="#"
            className="bg-white text-primary px-8 py-4 rounded-lg font-bold text-lg hover:bg-gray-100 transition"
          >
            <Download className="inline mr-2" />
            iOS
          </a>
        </div>
      </section>

      {/* Footer */}
      <footer className="container mx-auto px-4 py-12 text-center text-white/60">
        <p>&copy; 2024 LETRIXA. Todos los derechos reservados.</p>
      </footer>
    </div>
  )
}

