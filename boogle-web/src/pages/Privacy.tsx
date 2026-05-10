import { Link } from 'react-router-dom'

const sectionStyle: React.CSSProperties = {
  marginBottom: 28,
}
const h2Style: React.CSSProperties = {
  fontFamily: 'Righteous, cursive',
  fontSize: 22,
  color: 'var(--c-text)',
  margin: '0 0 10px',
}
const pStyle: React.CSSProperties = {
  color: 'var(--c-muted)',
  lineHeight: 1.7,
  fontSize: 15,
  whiteSpace: 'pre-wrap',
}

function Section({ title, body }: { title: string; body: string }) {
  return (
    <section style={sectionStyle}>
      <h2 style={h2Style}>{title}</h2>
      <p style={pStyle}>{body}</p>
    </section>
  )
}

export default function Privacy() {
  return (
    <article style={{
      maxWidth: 820, margin: '0 auto', padding: '32px 24px 80px', color: 'var(--c-text)',
    }}>
      <header style={{ marginBottom: 32 }}>
        <Link to="/" style={{ color: 'var(--c-muted-2)', fontSize: 14, textDecoration: 'none' }}>
          ← Volver al inicio
        </Link>
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 36, margin: '12px 0 6px' }}>
          Política de Privacidad
        </h1>
        <div style={{ color: 'var(--c-muted-2)', fontSize: 13 }}>
          Última actualización: 1 de enero de 2026 · Versión 1.0.0
        </div>
      </header>

      <Section
        title="1. Información que recopilamos"
        body={`LETRIXA es un juego de palabras que respeta tu privacidad. Recopilamos únicamente la información mínima necesaria para que el juego funcione correctamente.

Información almacenada localmente en tu dispositivo:
- Nombre de jugador y avatar seleccionado
- Estadísticas de juego (palabras encontradas, puntuaciones, rachas)
- Logros desbloqueados
- Preferencias de idioma, audio y configuración
- Progreso del tutorial
- Resultados del reto diario

Información procesada temporalmente:
- Al jugar en modo multijugador, tu ID de sala y tablero de juego se almacenan temporalmente en nuestro servidor (Supabase) para permitir el juego en tiempo real
- Esta información se elimina automáticamente después de 24 horas de inactividad

NO recopilamos:
- Dirección de correo electrónico (excepto si vinculas cuenta premium)
- Número de teléfono
- Ubicación GPS precisa
- Datos de contactos
- Información personal identificable adicional`}
      />

      <Section
        title="2. Cómo usamos tu información"
        body={`Usamos la información recopilada exclusivamente para:
- Proporcionar funcionalidad del juego (guardar progreso, estadísticas)
- Facilitar partidas multijugador en tiempo real
- Recordar tus preferencias de configuración
- Mejorar la experiencia de juego
- Mostrar anuncios no personalizados (Google AdMob) a usuarios no premium

NO usamos tu información para:
- Publicidad personalizada o dirigida sin tu consentimiento
- Venta a terceros
- Perfilado de usuario
- Marketing por correo`}
      />

      <Section
        title="3. Almacenamiento de datos"
        body={`Almacenamiento local: todos tus datos personales (nombre, estadísticas, logros, preferencias) se almacenan ÚNICAMENTE en tu dispositivo. Si desinstalas la app, estos datos se eliminan.

Almacenamiento en servidor (Supabase) — solo para multijugador, ranking y ligas:
- ID de sala temporal y tablero de juego
- Lista de jugadores en la sala
- Estado de la partida y puntuaciones
- Pertenencia a ligas personalizadas
Datos sin actividad durante 24 horas (sala) o 100 días (jugadores free) se eliminan automáticamente.`}
      />

      <Section
        title="4. Compartir información"
        body={`NO compartimos, vendemos ni alquilamos tu información personal a terceros.

Excepción voluntaria: al compartir tus resultados del Reto Diario en redes sociales usando el botón "Compartir", compartes únicamente tu resultado (número de intentos) y patrón de colores. Esta acción es voluntaria y controlada por ti.`}
      />

      <Section
        title="5. Servicios de terceros"
        body={`LETRIXA utiliza los siguientes servicios de terceros:

Supabase (backend para multijugador, ranking y ligas):
- Política de privacidad: https://supabase.com/privacy
- Ubicación de servidores: Estados Unidos
- Solo almacena datos relativos al juego

Google AdMob (anuncios para usuarios no premium):
- Política de privacidad: https://policies.google.com/privacy
- Mostramos anuncios no personalizados de forma predeterminada
- Usuarios premium NO ven anuncios

Google Play Billing (compras premium):
- Política de privacidad: https://policies.google.com/privacy

Notificaciones locales: se generan localmente en tu dispositivo, no enviamos datos a servidores externos.`}
      />

      <Section
        title="6. Derechos del usuario (GDPR)"
        body={`Si te encuentras en la Unión Europea, tienes los siguientes derechos:
- Derecho de acceso: puedes ver todos tus datos en la sección Perfil
- Derecho de rectificación: puedes cambiar tu nombre/avatar en Perfil
- Derecho de supresión: desinstalar la app elimina todos tus datos locales; para borrar datos en servidor escribe a letrixagame@gmail.com
- Derecho de portabilidad: puedes exportar tus estadísticas desde Perfil
- Derecho de oposición: puedes desactivar notificaciones en Ajustes

Para ejercer estos derechos o hacer consultas: letrixagame@gmail.com`}
      />

      <Section
        title="7. Seguridad"
        body={`Tomamos medidas razonables para proteger tu información:
- Datos locales protegidos por el sistema de seguridad de tu dispositivo
- Conexión HTTPS con todos los servicios
- No almacenamos contraseñas (login con Google opcional para premium)
- Datos de partidas multijugador cifrados en tránsito`}
      />

      <Section
        title="8. Usuarios menores de edad"
        body={`LETRIXA es apropiado para todas las edades. No recopilamos intencionalmente información personal de menores de 13 años (16 en algunos países UE).

Si eres padre/madre/tutor y crees que tu hijo nos ha proporcionado información personal, contáctanos en letrixagame@gmail.com para eliminarla.`}
      />

      <Section
        title="9. Cambios a esta política"
        body={`Podemos actualizar esta Política de Privacidad ocasionalmente. Te notificaremos de cambios importantes mediante un aviso en la app y, si afectan a tus derechos, una nueva solicitud de consentimiento.`}
      />

      <Section
        title="10. Contacto"
        body={`Si tienes preguntas sobre esta Política de Privacidad o sobre cómo manejamos tus datos:

Email: letrixagame@gmail.com
Web: https://letrixagame.com

Desarrollador: Manuel López
Ubicación: Ponferrada, España`}
      />
    </article>
  )
}
