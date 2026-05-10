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

Información procesada en servidor (Supabase):
- ID de jugador y nombre público (necesarios para multijugador y ranking)
- Pertenencia a salas y ligas activas
- Puntuaciones diarias y por temporada
- Si vinculas cuenta premium: email asociado a Google Sign-In y estado de la compra premium

NO recopilamos:
- Número de teléfono
- Ubicación GPS
- Datos de contactos
- Información personal identificable adicional`}
      />

      <Section
        title="2. Cómo usamos tu información"
        body={`Usamos la información recopilada exclusivamente para:
- Proporcionar funcionalidad del juego (guardar progreso, estadísticas)
- Facilitar partidas multijugador en tiempo real
- Calcular ranking, temporadas y ligas personalizadas
- Validar la suscripción premium contra Google Play Billing
- Mostrar anuncios no personalizados (Google AdMob) a usuarios no premium

NO usamos tu información para:
- Publicidad personalizada sin tu consentimiento explícito
- Venta a terceros
- Perfilado conductual fuera del juego
- Marketing por correo`}
      />

      <Section
        title="3. Almacenamiento de datos"
        body={`Almacenamiento local: nombre, avatar, estadísticas, logros y preferencias se almacenan en tu dispositivo. Si desinstalas la app, esos datos se eliminan.

Almacenamiento en servidor (Supabase, EU/US):
- Salas y rondas activas: se eliminan tras 24 horas de inactividad
- Jugadores free: si no juegan durante 100 días seguidos, se eliminan
- Jugadores premium: se conservan mientras la suscripción esté activa
- Puntuaciones diarias/temporadas: agregadas; tu nombre público es visible en el ranking`}
      />

      <Section
        title="4. Compartir información"
        body={`NO vendemos ni alquilamos tu información personal a terceros.

El nombre público que elegiste sí es visible para otros jugadores en:
- Salas multijugador donde participes
- Ranking global y por temporada
- Ligas personalizadas en las que estés inscrito

Compartir resultados en redes sociales (botón "Compartir") es voluntario y controlado por ti.`}
      />

      <Section
        title="5. Servicios de terceros"
        body={`LETRIXA utiliza los siguientes servicios:

Supabase (backend, autenticación premium, multijugador, ranking):
- https://supabase.com/privacy

Google Sign-In (sólo para vincular cuenta premium):
- https://policies.google.com/privacy

Google Play Billing (compras premium):
- https://policies.google.com/privacy

Google AdMob (anuncios no personalizados a usuarios no premium):
- https://policies.google.com/privacy

Notificaciones locales: se generan en tu dispositivo, no enviamos datos a servidores externos.`}
      />

      <Section
        title="6. Derechos del usuario (GDPR)"
        body={`Si te encuentras en la Unión Europea, tienes los siguientes derechos:
- Acceso: ver tus datos en la sección Perfil
- Rectificación: cambiar tu nombre/avatar en Perfil
- Supresión: desinstalar la app borra los datos locales; para borrar datos en servidor escribe a letrixagame@gmail.com
- Portabilidad: exportar estadísticas desde Perfil
- Oposición: desactivar notificaciones en Ajustes; rechazar publicidad personalizada en el diálogo GDPR

Para ejercer estos derechos: letrixagame@gmail.com`}
      />

      <Section
        title="7. Seguridad"
        body={`Tomamos medidas razonables para proteger tu información:
- Conexión HTTPS con todos los servicios
- Datos locales protegidos por el sistema de seguridad de tu dispositivo
- Tokens de sesión rotados regularmente
- Tablas con Row Level Security (RLS) en Supabase`}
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
Web: https://letrixa.vercel.app/

Desarrollador: Manuel López
Ubicación: Ponferrada, España`}
      />
    </article>
  )
}
