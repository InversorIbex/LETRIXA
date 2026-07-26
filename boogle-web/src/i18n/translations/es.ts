import type { Translations } from '../types'

export const es: Translations = {
  seo: {
    title: 'LETRIXA — Juego de palabras gratis, online y multijugador',
    description: 'Juega gratis a LETRIXA: une letras para formar palabras, multijugador online con amigos, duelos 1v1, reto diario y ligas. Sin anuncios con premium. 12 idiomas.',
    keywords: 'juego de palabras, juegos de palabras gratis, juegos de palabras online gratis, juego de letras para formar palabras, juego de palabras multijugador, juegos de palabras para adultos, juego de palabras diario, juegos de palabras para móvil gratis, juegos de palabras sin anuncios, juego de palabras en español, sopa de letras, boggle',
  },
  daily: {
    nameLabel: 'Tu nombre',
    nameHint: 'Se guarda sólo en este dispositivo.',
    navCta: 'Juega al reto diario web',
    loading: 'Cargando tablero…',
    timeLabel: 'Tiempo',
    pointsLabel: 'Puntos',
    wordsLabel: 'Palabras',
    tap: 'Tocar',
    drag: 'Arrastrar',
    sound: 'Sonido',
    muted: 'Silencio',
    themeLight: 'Modo claro',
    themeDark: 'Modo oscuro',
    home: '← Inicio',
    hiddenLabel: 'Palabra oculta · 7 letras',
    hiddenBonusNow: 'bonus actual {b}',
    hiddenNextIn: 'Se descubre otra letra en {s}s (el bonus bajará a {b}).',
    hiddenNoMore: 'Ya no quedan letras por descubrir.',
    submit: 'Enviar',
    clear: 'Borrar',
    finishNow: 'Terminar ahora',
    restart: 'Reiniciar (sólo prototipo)',
    msgMin3: 'Mínimo 3 letras.',
    msgAlready: '{w} ya la tenías.',
    msgNotInDict: '{w} no está en el diccionario.',
    msgHidden: '¡La palabra oculta! +{p} y +{b} de bonus.',
    msgSevenNotHidden: '{w}: 7 letras, pero no es la oculta. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Toca letras contiguas y pulsa Enviar (o toca de nuevo la última).',
    helpDrag: 'Arrastra sobre letras contiguas y suelta.',
    foundTitle: 'Encontradas · {n} de {total}',
    foundNone: 'Aún ninguna.',
    endSummary: '{n} de {total} palabras · máximo posible {max}',
    endHiddenYes: 'palabra oculta encontrada',
    endHiddenNo: 'no encontraste {w}',
    endMissed: 'Se te escaparon las mejores',
    endPitch: 'En la app tienes 1 vs 1 en tiempo real, tableros 4×4 a 6×6, racha diaria, ELO y ligas privadas.',
    boardTitle: 'Clasificación de hoy',
    boardPlayer: 'Jugador',
    boardPoints: 'Pts',
    boardYou: 'Tú',
    boardSample: 'Datos de ejemplo: el ranking real necesita servidor.',
  },
  nav: { privacy: 'Privacidad', terms: 'Términos', download: 'Descargar' },
  footer: { privacy: 'Política de privacidad', terms: 'Términos', contact: 'Contacto' },
  hero: {
    badge: 'Disponible en Google Play',
    titleLine1: 'Juego de palabras gratis.',
    titleLine2: 'Juega online con amigos.',
    desc: 'El juego de letras para formar palabras estilo Boggle: une letras en el tablero, juega multijugador online en tiempo real, duelos 1v1, modo contra bots, reto diario y ligas privadas. 12 idiomas, 100 logros y ranking global.',
    ctaSecondary: 'Descubrir más',
    scrollCue: 'Desliza',
  },
  playStore: { label: 'DISPONIBLE EN', googlePlay: 'Google Play' },
  stats: { languages: 'idiomas', achievements: 'logros', levels: 'niveles', words: 'palabras' },
  modes: {
    kicker: 'Modos de juego',
    titleStart: 'Seis formas ',
    titleHighlight: 'de jugar',
    lead: 'Solo, contra bots, contra el reloj o contra tus amigos. Tú eliges cómo competir.',
    list: [
      {
        tag: 'Contra desconocidos · ELO',
        title: '1 vs 1 en tiempo real',
        desc: 'Te emparejamos al instante con un rival de tu nivel y jugáis en directo. Cada partida suma o resta ELO y te sube de nivel.',
        features: ['Emparejamiento por ELO', 'Partida en vivo', 'De Bronce a Leyenda'],
      },
      {
        tag: 'Hasta 8 jugadores',
        title: 'Multijugador',
        desc: 'Crea una sala con código QR. Comparte con tus amigos y compite en 5 rondas con tablero compartido y ranking en vivo.',
        features: ['Salas privadas con QR', '5 rondas sincronizadas', 'Ranking en tiempo real'],
      },
      {
        tag: 'Reto asíncrono 1v1',
        title: 'Duelo',
        desc: 'Desafía a un amigo: comparte un enlace, jugáis el mismo tablero cuando queráis y se comparan las puntuaciones.',
        features: ['Comparte por enlace', 'Mismo tablero', 'Hasta 6 días para responder'],
      },
      {
        tag: '17 rivales · 4 niveles',
        title: 'Modo Bot',
        desc: 'Juega en solitario contra 17 oponentes con personalidad propia, de Fácil a Experto. Sube de nivel (1 a 100) con cada bot ganando puntos.',
        features: ['De Fácil a Experto', 'Progresión por nivel', 'Estrellas y logros'],
      },
      {
        tag: 'Una palabra al día',
        title: 'Reto diario',
        desc: 'Una palabra oculta de 7 letras. 5 intentos para acertarla. Mantén tu racha diaria y comparte tu resultado.',
        features: ['Mismo reto global', 'Racha diaria', 'Compartir resultado'],
      },
      {
        tag: 'Practica solo',
        title: 'Modo solitario',
        desc: 'Tableros de 4×4, 5×5 y 6×6 en modo clásico, infinito o explorador. A tu ritmo, mejora tus stats.',
        features: ['3 modos · 3 tamaños', 'Sin presión de tiempo', 'Pistas y palabras bonus'],
      },
    ],
  },
  showcase: {
    badge: 'Diseñado para móvil',
    titleStart: 'Diseño moderno, ',
    titleHighlight: 'controles intuitivos',
    desc: 'Arrastra para conectar letras o tócalas una a una. Mascota personalizada, efectos de sonido, hápticos, animaciones cuidadas. Una experiencia pulida que respeta tu tiempo.',
    items: [
      'Tiempos de carga ultra rápidos',
      'Sin login obligatorio — empieza al instante',
      'Pago único opcional para premium (no suscripción)',
    ],
  },
  features: {
    kicker: 'Características',
    titleLine1: 'Todo lo que necesitas',
    titleLine2: 'y nada de lo que sobra',
    lead: 'Sin tonterías. Sin trucos. Solo palabras, competición y diversión.',
    list: [
      { title: 'Ranking global', desc: 'Cada partida mueve tu ELO. Sube de nivel, de Bronce a Leyenda, por temporadas.' },
      { title: 'Amigos', desc: 'Añade amigos, mira su ELO y rétales cuando quieras.' },
      { title: 'Ligas privadas', desc: 'Crea tu liga (premium) de 7, 14 o 30 días. Comparte el código con tu grupo.' },
      { title: '12 idiomas', desc: 'Español, inglés (US/UK), francés, alemán, italiano, portugués (BR/PT), neerlandés, indonesio, turco y polaco. Diccionarios reales.' },
      { title: '100 logros · 15 nv.', desc: 'Sistema de progresión que recompensa cada palabra encontrada.' },
      { title: 'Sin login forzado', desc: 'Empieza a jugar al instante. Crea cuenta solo si quieres sincronizar.' },
      { title: 'Pago único premium', desc: 'No es suscripción. Un único pago elimina anuncios y desbloquea las ligas privadas.' },
    ],
  },
  premium: {
    badge: 'Pago único · No es suscripción',
    titleLine1: 'Sin anuncios.',
    titleLine2: 'Crea tus propias ligas.',
    desc: 'Un único pago elimina los anuncios para siempre y desbloquea la creación de ligas privadas de 7, 14 o 30 días para retar a tu grupo de amigos.',
  },
  faq: {
    kicker: 'Preguntas',
    title: 'Preguntas frecuentes',
    lead: 'Si tienes alguna más, escríbenos.',
    items: [
      { q: '¿Es gratis?', a: 'Sí. La app es gratis con anuncios. El plan premium es un único pago (no suscripción) y elimina los anuncios + desbloquea ligas privadas.' },
      { q: '¿Necesito crear cuenta?', a: 'No. Empieza a jugar al instante. Si quieres sincronizar tus stats entre dispositivos o subir al ranking global, puedes registrarte.' },
      { q: '¿En qué idiomas está?', a: 'Español, inglés (US y UK), francés, alemán, italiano, portugués (Brasil y Portugal), neerlandés, indonesio, turco y polaco. Cada idioma tiene su propio diccionario.' },
      { q: '¿Funciona sin internet?', a: 'El modo práctica, el reto diario y el modo contra bots funcionan offline una vez descargado el diccionario. El multijugador en tiempo real y los duelos requieren conexión.' },
      { q: '¿Tendrá versión para iPhone?', a: 'De momento solo Android. iOS está en evaluación para futuras versiones.' },
      { q: '¿Cómo se calcula la puntuación?', a: 'Cada palabra suma puntos según su longitud: 3 letras = 1 pt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 y 8 o más = 15 pts. Cuanto más larga, más puntúa.' },
    ],
  },
  finalCta: {
    titleStart: '¿Listo para ',
    titleHighlight: 'encontrar palabras?',
    desc: 'Descarga LETRIXA gratis en tu Android. Sin login, sin esperas, sin tonterías.',
    releaseNote: 'Ya disponible en Google Play.',
  },
  notFound: {
    title: 'Página no encontrada',
    desc: 'Parece que esta página se perdió en el tablero...',
    button: 'Volver al inicio →',
  },
  duel: {
    title: 'Te han retado en LETRIXA',
    descAndroid: 'Abriendo el reto… Si no tienes LETRIXA instalada, te llevamos a Google Play.',
    descDesktop: 'Abre este reto desde la app LETRIXA en tu móvil Android para jugar el mismo tablero.',
    download: 'Descargar LETRIXA',
    challengeLabel: 'Reto:',
  },
  join: {
    title: 'Te han invitado a una partida de LETRIXA',
    descAndroid: 'Abriendo la partida… Si no tienes LETRIXA instalada, te llevamos a Google Play.',
    descDesktop: 'Únete desde la app LETRIXA en tu móvil Android introduciendo este código.',
    download: 'Descargar LETRIXA',
    codeLabel: 'Código:',
  },
  friend: {
    title: 'Una solicitud de amistad en LETRIXA',
    descAndroid: 'Abriendo LETRIXA… Acepta la solicitud en la app para ser amigos. Si no la tienes instalada, te llevamos a Google Play.',
    descDesktop: 'Alguien quiere ser tu amigo en LETRIXA. Abre este enlace en tu móvil Android con LETRIXA instalada para aceptar.',
    download: 'Descargar LETRIXA',
    codeLabel: 'Código:',
  },
  legal: {
    back: '← Volver al inicio',
    lastUpdated: 'Última actualización: 1 de enero de 2026 · Versión 1.0.0',
    deleteAccount: {
      title: `Eliminar cuenta`,
      sections: [
        { title: `Desde la app (recomendado)`, body: `Abre LETRIXA → Ajustes → Eliminar cuenta y confirma. El borrado es inmediato e irreversible.` },
        { title: `Por correo (si ya desinstalaste la app)`, body: `Escribe a letrixagame@gmail.com desde tu correo, indicando tu nombre de jugador (por ejemplo «MANU-3K7»). Procesaremos la solicitud en un máximo de 30 días.` },
        { title: `Qué se elimina`, body: `- Tu perfil (nombre, avatar, identificador de dispositivo y, si eres premium, tu cuenta de acceso).
- Estadísticas, logros, historial de partidas y ELO.
- Amistades, ligas privadas, duelos y datos de emparejamiento.
- Tu estado premium y los dispositivos asociados.` },
        { title: `Conservación`, body: `El borrado es permanente y no se puede deshacer. Las copias de seguridad que puedan contener estos datos se purgan en un máximo de 90 días. Los registros que la ley nos obligue a conservar (por ejemplo, justificantes de compra) se conservan sólo el tiempo legalmente exigido.` },
      ],
    },
    privacy: {
      title: 'Política de Privacidad',
      sections: [
        {
          title: '1. Información que recopilamos',
          body: `LETRIXA es un juego de palabras que respeta tu privacidad. Recopilamos únicamente la información mínima necesaria para que el juego funcione correctamente.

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
- Información personal identificable adicional`,
        },
        {
          title: '2. Cómo usamos tu información',
          body: `Usamos la información recopilada exclusivamente para:
- Proporcionar funcionalidad del juego (guardar progreso, estadísticas)
- Facilitar partidas multijugador en tiempo real
- Calcular ranking, temporadas y ligas personalizadas
- Validar la suscripción premium contra Google Play Billing
- Mostrar anuncios no personalizados (Google AdMob) a usuarios no premium

NO usamos tu información para:
- Publicidad personalizada sin tu consentimiento explícito
- Venta a terceros
- Perfilado conductual fuera del juego
- Marketing por correo`,
        },
        {
          title: '3. Almacenamiento de datos',
          body: `Almacenamiento local: nombre, avatar, estadísticas, logros y preferencias se almacenan en tu dispositivo. Si desinstalas la app, esos datos se eliminan.

Almacenamiento en servidor (Supabase, EU/US):
- Salas y rondas activas: se eliminan tras 24 horas de inactividad
- Jugadores free: si no juegan durante 100 días seguidos, se eliminan
- Jugadores premium: se conservan mientras la suscripción esté activa
- Puntuaciones diarias/temporadas: agregadas; tu nombre público es visible en el ranking`,
        },
        {
          title: '4. Compartir información',
          body: `NO vendemos ni alquilamos tu información personal a terceros.

El nombre público que elegiste sí es visible para otros jugadores en:
- Salas multijugador donde participes
- Ranking global y por temporada
- Ligas personalizadas en las que estés inscrito

Compartir resultados en redes sociales (botón "Compartir") es voluntario y controlado por ti.`,
        },
        {
          title: '5. Servicios de terceros',
          body: `LETRIXA utiliza los siguientes servicios:

Supabase (backend, autenticación premium, multijugador, ranking):
- https://supabase.com/privacy

Google Sign-In (sólo para vincular cuenta premium):
- https://policies.google.com/privacy

Google Play Billing (compras premium):
- https://policies.google.com/privacy

Google AdMob (anuncios a usuarios no premium; puede usar el identificador de publicidad del dispositivo, AD_ID, y tu dirección IP para la medición y el control de frecuencia de anuncios). Mostramos anuncios personalizados sólo si lo aceptas en el mensaje de consentimiento de Google; en caso contrario, no personalizados:
- https://policies.google.com/privacy

Google Firebase (analítica de uso y reportes de fallos/Crashlytics), sólo si aceptas la analítica en el diálogo de consentimiento; puede procesar un identificador de instalación y tu dirección IP:
- https://firebase.google.com/support/privacy

Puedes restablecer o limitar el identificador de publicidad (AD_ID) en los Ajustes de tu dispositivo Android.

Notificaciones locales: se generan en tu dispositivo, no enviamos datos a servidores externos.`,
        },
        {
          title: '6. Derechos del usuario (GDPR)',
          body: `Si te encuentras en la Unión Europea, tienes los siguientes derechos:
- Acceso: ver tus datos en la sección Perfil
- Rectificación: cambiar tu nombre/avatar en Perfil
- Supresión: borra tu cuenta y TODOS tus datos (perfil, estadísticas, partidas, ELO, amigos, ligas, premium) desde Ajustes → Eliminar cuenta, o en https://www.letrixa.app/eliminar-cuenta si ya desinstalaste la app
- Portabilidad: exportar estadísticas desde Perfil
- Oposición: desactivar notificaciones en Ajustes; retirar el consentimiento de anuncios/analítica en los diálogos de consentimiento

Fuera de la UE tienes derechos equivalentes: California (CCPA/CPRA — no vendemos tus datos por dinero, pero los identificadores publicitarios pueden considerarse "compartir"; puedes rechazarlo en el mensaje de privacidad para EEUU), Turquía (KVKK) e Indonesia (Ley de Protección de Datos Personales N.º 27/2022).

Para ejercer cualquiera de estos derechos: letrixagame@gmail.com`,
        },
        {
          title: '7. Seguridad',
          body: `Tomamos medidas razonables para proteger tu información:
- Conexión HTTPS con todos los servicios
- Datos locales protegidos por el sistema de seguridad de tu dispositivo
- Tokens de sesión rotados regularmente
- Tablas con Row Level Security (RLS) en Supabase`,
        },
        {
          title: '8. Usuarios menores de edad',
          body: `LETRIXA es apropiado para todas las edades. No recopilamos intencionalmente información personal de menores de 13 años (16 en algunos países UE).

Si eres padre/madre/tutor y crees que tu hijo nos ha proporcionado información personal, contáctanos en letrixagame@gmail.com para eliminarla.`,
        },
        {
          title: '9. Cambios a esta política',
          body: `Podemos actualizar esta Política de Privacidad ocasionalmente. Te notificaremos de cambios importantes mediante un aviso en la app y, si afectan a tus derechos, una nueva solicitud de consentimiento.`,
        },
        {
          title: '10. Contacto',
          body: `Si tienes preguntas sobre esta Política de Privacidad o sobre cómo manejamos tus datos:

Email: letrixagame@gmail.com
Web: https://www.letrixa.app/

Desarrollador: Manuel López
Ubicación: Ponferrada, España`,
        },
      ],
    },
    terms: {
      title: 'Términos y Condiciones',
      sections: [
        {
          title: '1. Aceptación de los términos',
          body: `Al descargar, instalar o usar LETRIXA, aceptas estos Términos y Condiciones. Si no estás de acuerdo, no uses la aplicación.

Estos términos constituyen un acuerdo legal entre tú (el "Usuario") y LETRIXA (la "Aplicación").`,
        },
        {
          title: '2. Descripción del servicio',
          body: `LETRIXA es un juego de palabras gratuito (con compras opcionales premium) que ofrece:
- Modo Práctica individual
- Modo Multijugador en tiempo real
- Modo Duelo (reto asíncrono 1v1)
- Modo contra Bots (un jugador, 17 oponentes)
- Reto Diario
- Ranking global y temporadas
- Ligas personalizadas (premium)
- Sistema de logros y estadísticas
- Soporte para 12 idiomas

La aplicación se proporciona "tal cual" y nos reservamos el derecho de modificar, suspender o descontinuar cualquier aspecto del servicio en cualquier momento.`,
        },
        {
          title: '3. Uso permitido',
          body: `Está permitido:
- Jugar de forma individual o con amigos
- Compartir tus resultados en redes sociales
- Usar la app en múltiples dispositivos
- Participar en el reto diario y ranking global

NO está permitido:
- Usar bots o herramientas automáticas
- Intentar hackear o explotar vulnerabilidades
- Compartir contenido ofensivo
- Suplantar la identidad de otros jugadores
- Vender o transferir tu cuenta o datos`,
        },
        {
          title: '4. Compras premium',
          body: `LETRIXA ofrece una compra premium a través de Google Play Billing:
- Sin anuncios
- Acceso a la creación de ligas personalizadas
- Otras funciones premium anunciadas en la app

Las compras se procesan por Google Play y se rigen por los términos de Google Play. Las devoluciones siguen la política de Google Play.`,
        },
        {
          title: '5. Propiedad intelectual',
          body: `Todos los derechos de LETRIXA — diseño, código, logos, gráficos, nombre y mecánicas — son propiedad del desarrollador (Manuel López) y están protegidos por leyes de propiedad intelectual.

Diccionarios de palabras: provienen de fuentes públicas y de código abierto.`,
        },
        {
          title: '6. Contenido del usuario',
          body: `Resultados compartidos: al compartir tu resultado del Reto Diario conservas todos los derechos sobre tu contenido y nos otorgas permiso para mostrar estadísticas anónimas. Eres responsable del contenido que compartes.

No somos responsables de cómo las redes sociales usen tu contenido compartido.`,
        },
        {
          title: '7. Modo Multijugador y ligas',
          body: `Sé respetuoso con otros jugadores. No uses nombres ofensivos. Las salas expiran tras 24 horas de inactividad. No garantizamos disponibilidad 100% del servidor.

Conducta prohibida: lenguaje ofensivo, intentos de interrumpir partidas, uso de exploits o hacks. La violación puede resultar en la eliminación de tu acceso al multijugador.`,
        },
        {
          title: '8. Limitación de responsabilidad',
          body: `LETRIXA se proporciona "TAL CUAL" sin garantías de ningún tipo.

NO somos responsables de pérdida de datos por desinstalación, interrupciones del servicio multijugador, incompatibilidades con dispositivos, pérdida de rachas o estadísticas por errores técnicos, ni daños indirectos o consecuentes.`,
        },
        {
          title: '9. Privacidad',
          body: `Tu privacidad es importante. Lee nuestra Política de Privacidad para entender qué datos recopilamos, cómo los usamos y tus derechos bajo GDPR. La Política de Privacidad forma parte integral de estos Términos: https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Modificaciones',
          body: `Nos reservamos el derecho de modificar estos Términos en cualquier momento. Te notificaremos de cambios importantes mediante aviso en la app y actualización de la fecha "Última actualización". El uso continuado tras los cambios constituye aceptación de los nuevos términos.`,
        },
        {
          title: '11. Terminación',
          body: `Puedes dejar de usar LETRIXA en cualquier momento desinstalando la app. Nosotros podemos suspender tu acceso si violas estos términos, o descontinuar el servicio con aviso previo.

Al desinstalar se eliminan todos tus datos locales. Para eliminar también los datos asociados en servidor escribe a letrixagame@gmail.com.`,
        },
        {
          title: '12. Resolución de disputas',
          body: `Estos términos se rigen por las leyes de España. Cualquier disputa se resolverá en los tribunales de Ponferrada, España. Antes de acudir a tribunales, intentaremos resolver disputas mediante mediación de buena fe.`,
        },
        {
          title: '13. Separabilidad',
          body: `Si alguna parte de estos Términos se considera inválida o inaplicable, el resto permanece en pleno vigor y efecto.`,
        },
        {
          title: '14. Contacto',
          body: `Para preguntas sobre estos Términos y Condiciones:

Email: letrixagame@gmail.com
Web: https://www.letrixa.app/

Desarrollador: Manuel López
Ubicación: Ponferrada, España`,
        },
      ],
    },
  },
}
