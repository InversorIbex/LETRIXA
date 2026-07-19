import { Link } from 'react-router-dom'

// Página pública de solicitud de borrado de cuenta (RGPD art. 17 + requisito
// obligatorio de Google Play: debe existir una URL web accesible para pedir el
// borrado de la cuenta y los datos, además de la ruta in-app). Bilingüe ES/EN.

const sectionStyle: React.CSSProperties = { marginBottom: 28 }
const h2Style: React.CSSProperties = {
  fontFamily: 'Righteous, cursive', fontSize: 22, color: 'var(--c-text)', margin: '0 0 10px',
}
const pStyle: React.CSSProperties = {
  color: 'var(--c-muted)', lineHeight: 1.7, fontSize: 15,
}
const liStyle: React.CSSProperties = { color: 'var(--c-muted)', lineHeight: 1.7, fontSize: 15 }
const mail = 'letrixagame@gmail.com'

export default function DeleteAccount() {
  return (
    <article style={{ maxWidth: 820, margin: '0 auto', padding: '32px 24px 80px', color: 'var(--c-text)' }}>
      <header style={{ marginBottom: 32 }}>
        <Link to="/" style={{ color: 'var(--c-muted-2)', fontSize: 14, textDecoration: 'none' }}>← LETRIXA</Link>
        <h1 style={{ fontFamily: 'Righteous, cursive', fontSize: 36, margin: '12px 0 6px' }}>
          Eliminar cuenta · Delete account
        </h1>
        <div style={{ color: 'var(--c-muted-2)', fontSize: 13 }}>LETRIXA — com.letrixa.app</div>
      </header>

      {/* ---------------- Español ---------------- */}
      <section style={sectionStyle}>
        <h2 style={h2Style}>Español</h2>
        <p style={pStyle}>
          Puedes eliminar tu cuenta de LETRIXA y todos los datos asociados de dos formas:
        </p>
        <p style={{ ...pStyle, marginTop: 14, fontWeight: 700 }}>1. Desde la app (recomendado)</p>
        <p style={pStyle}>
          Abre LETRIXA → <strong>Ajustes</strong> → <strong>Eliminar cuenta</strong> y confirma.
          El borrado es inmediato e irreversible.
        </p>
        <p style={{ ...pStyle, marginTop: 14, fontWeight: 700 }}>2. Por correo (si ya desinstalaste la app)</p>
        <p style={pStyle}>
          Escribe a <a href={`mailto:${mail}?subject=Solicitud%20de%20borrado%20de%20cuenta`} style={{ color: 'var(--c-text)' }}>{mail}</a> desde
          tu correo, indicando tu <strong>nombre de jugador</strong> (por ejemplo «MANU-3K7»). Procesaremos la
          solicitud en un máximo de <strong>30 días</strong>.
        </p>
        <p style={{ ...pStyle, marginTop: 14, fontWeight: 700 }}>Qué se elimina</p>
        <ul>
          <li style={liStyle}>Tu perfil (nombre, avatar, identificador de dispositivo y, si eres premium, tu cuenta de acceso).</li>
          <li style={liStyle}>Estadísticas, logros, historial de partidas y ELO.</li>
          <li style={liStyle}>Amistades, ligas privadas, duelos y datos de emparejamiento.</li>
          <li style={liStyle}>Tu estado premium y los dispositivos asociados.</li>
        </ul>
        <p style={pStyle}>
          El borrado es permanente y no se puede deshacer. Las copias de seguridad que puedan
          contener estos datos se purgan en un plazo máximo de <strong>90 días</strong>. Los registros que la
          ley nos obligue a conservar (por ejemplo, justificantes de compra) se conservan sólo el
          tiempo legalmente exigido.
        </p>
      </section>

      {/* ---------------- English ---------------- */}
      <section style={sectionStyle}>
        <h2 style={h2Style}>English</h2>
        <p style={pStyle}>
          You can delete your LETRIXA account and all associated data in two ways:
        </p>
        <p style={{ ...pStyle, marginTop: 14, fontWeight: 700 }}>1. In the app (recommended)</p>
        <p style={pStyle}>
          Open LETRIXA → <strong>Settings</strong> → <strong>Delete account</strong> and confirm.
          Deletion is immediate and irreversible.
        </p>
        <p style={{ ...pStyle, marginTop: 14, fontWeight: 700 }}>2. By email (if you already uninstalled the app)</p>
        <p style={pStyle}>
          Email <a href={`mailto:${mail}?subject=Account%20deletion%20request`} style={{ color: 'var(--c-text)' }}>{mail}</a> from
          your address, stating your <strong>player name</strong> (e.g. “MANU-3K7”). We will process the
          request within <strong>30 days</strong>.
        </p>
        <p style={{ ...pStyle, marginTop: 14, fontWeight: 700 }}>What gets deleted</p>
        <ul>
          <li style={liStyle}>Your profile (name, avatar, device identifier and, for premium users, your sign-in account).</li>
          <li style={liStyle}>Stats, achievements, match history and ELO.</li>
          <li style={liStyle}>Friends, private leagues, duels and matchmaking data.</li>
          <li style={liStyle}>Your premium status and associated devices.</li>
        </ul>
        <p style={pStyle}>
          Deletion is permanent and cannot be undone. Backups that may contain this data are purged
          within <strong>90 days</strong>. Records we are legally required to keep (e.g. purchase receipts) are
          retained only for the legally required period.
        </p>
      </section>
    </article>
  )
}
