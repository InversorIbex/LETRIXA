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

export default function Terms() {
  return (
    <article style={{
      maxWidth: 820, margin: '0 auto', padding: '32px 24px 80px', color: 'var(--c-text)',
    }}>
      <header style={{ marginBottom: 32 }}>
        <Link to="/" style={{ color: 'var(--c-muted-2)', fontSize: 14, textDecoration: 'none' }}>
          ← Volver al inicio
        </Link>
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 36, margin: '12px 0 6px' }}>
          Términos y Condiciones
        </h1>
        <div style={{ color: 'var(--c-muted-2)', fontSize: 13 }}>
          Última actualización: 1 de enero de 2026 · Versión 1.0.0
        </div>
      </header>

      <Section
        title="1. Aceptación de los términos"
        body={`Al descargar, instalar o usar LETRIXA, aceptas estos Términos y Condiciones. Si no estás de acuerdo, no uses la aplicación.

Estos términos constituyen un acuerdo legal entre tú (el "Usuario") y LETRIXA (la "Aplicación").`}
      />

      <Section
        title="2. Descripción del servicio"
        body={`LETRIXA es un juego de palabras gratuito (con compras opcionales premium) que ofrece:
- Modo Práctica individual
- Modo Multijugador en tiempo real
- Modo Duelo (reto asíncrono 1v1)
- Modo contra Bots (un jugador, 17 oponentes)
- Reto Diario
- Ranking global y temporadas
- Ligas personalizadas (premium)
- Sistema de logros y estadísticas
- Soporte para 7 idiomas

La aplicación se proporciona "tal cual" y nos reservamos el derecho de modificar, suspender o descontinuar cualquier aspecto del servicio en cualquier momento.`}
      />

      <Section
        title="3. Uso permitido"
        body={`Está permitido:
- Jugar de forma individual o con amigos
- Compartir tus resultados en redes sociales
- Usar la app en múltiples dispositivos
- Participar en el reto diario y ranking global

NO está permitido:
- Usar bots o herramientas automáticas
- Intentar hackear o explotar vulnerabilidades
- Compartir contenido ofensivo
- Suplantar la identidad de otros jugadores
- Vender o transferir tu cuenta o datos`}
      />

      <Section
        title="4. Compras premium"
        body={`LETRIXA ofrece una compra premium a través de Google Play Billing:
- Sin anuncios
- Acceso a la creación de ligas personalizadas
- Otras funciones premium anunciadas en la app

Las compras se procesan por Google Play y se rigen por los términos de Google Play. Las devoluciones siguen la política de Google Play.`}
      />

      <Section
        title="5. Propiedad intelectual"
        body={`Todos los derechos de LETRIXA — diseño, código, logos, gráficos, nombre y mecánicas — son propiedad del desarrollador (Manuel López) y están protegidos por leyes de propiedad intelectual.

Diccionarios de palabras: provienen de fuentes públicas y de código abierto.`}
      />

      <Section
        title="6. Contenido del usuario"
        body={`Resultados compartidos: al compartir tu resultado del Reto Diario conservas todos los derechos sobre tu contenido y nos otorgas permiso para mostrar estadísticas anónimas. Eres responsable del contenido que compartes.

No somos responsables de cómo las redes sociales usen tu contenido compartido.`}
      />

      <Section
        title="7. Modo Multijugador y ligas"
        body={`Sé respetuoso con otros jugadores. No uses nombres ofensivos. Las salas expiran tras 24 horas de inactividad. No garantizamos disponibilidad 100% del servidor.

Conducta prohibida: lenguaje ofensivo, intentos de interrumpir partidas, uso de exploits o hacks. La violación puede resultar en la eliminación de tu acceso al multijugador.`}
      />

      <Section
        title="8. Limitación de responsabilidad"
        body={`LETRIXA se proporciona "TAL CUAL" sin garantías de ningún tipo.

NO somos responsables de pérdida de datos por desinstalación, interrupciones del servicio multijugador, incompatibilidades con dispositivos, pérdida de rachas o estadísticas por errores técnicos, ni daños indirectos o consecuentes.`}
      />

      <Section
        title="9. Privacidad"
        body={`Tu privacidad es importante. Lee nuestra Política de Privacidad para entender qué datos recopilamos, cómo los usamos y tus derechos bajo GDPR. La Política de Privacidad forma parte integral de estos Términos: https://letrixa.vercel.app/privacy`}
      />

      <Section
        title="10. Modificaciones"
        body={`Nos reservamos el derecho de modificar estos Términos en cualquier momento. Te notificaremos de cambios importantes mediante aviso en la app y actualización de la fecha "Última actualización". El uso continuado tras los cambios constituye aceptación de los nuevos términos.`}
      />

      <Section
        title="11. Terminación"
        body={`Puedes dejar de usar LETRIXA en cualquier momento desinstalando la app. Nosotros podemos suspender tu acceso si violas estos términos, o descontinuar el servicio con aviso previo.

Al desinstalar se eliminan todos tus datos locales. Para eliminar también los datos asociados en servidor escribe a letrixagame@gmail.com.`}
      />

      <Section
        title="12. Resolución de disputas"
        body={`Estos términos se rigen por las leyes de España. Cualquier disputa se resolverá en los tribunales de Ponferrada, España. Antes de acudir a tribunales, intentaremos resolver disputas mediante mediación de buena fe.`}
      />

      <Section
        title="13. Separabilidad"
        body={`Si alguna parte de estos Términos se considera inválida o inaplicable, el resto permanece en pleno vigor y efecto.`}
      />

      <Section
        title="14. Contacto"
        body={`Para preguntas sobre estos Términos y Condiciones:

Email: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Desarrollador: Manuel López
Ubicación: Ponferrada, España`}
      />
    </article>
  )
}
