import type { SiteContent } from '../types'

export const es: SiteContent = {
  promo: {
    badge: 'PUBLICIDAD ELIMINADA',
    strip: 'Entra antes del 31 de diciembre y serás Premium gratis para siempre.',
    title: 'Adiós a los anuncios. Y Premium gratis para siempre.',
    desc: 'LETRIXA ya no tiene publicidad: ni banners ni anuncios entre partidas. Y todos los que entren antes del 31 de diciembre —los que ya estaban y los que lleguen nuevos— son usuarios Premium gratis para siempre, sin pagar y sin registrarse. Quien llegue después tendrá que comprarlo.',
    points: ['Ligas privadas', 'Salas de hasta 10 jugadores', 'Partidas multijugador ilimitadas', 'Nombre sin sufijo', 'Bots exclusivos', 'Copia en la nube'],
    cta: 'Descargar gratis en Google Play',
  },
  ui: {
    skipToContent: 'Saltar al contenido',
    menu: 'Menú',
    language: 'Idioma',
    navGames: 'Menú principal',
    navHowToPlay: 'Cómo se juega',
    downloadTpl: 'Descargar {app}',
    playBadgeTop: 'Disponible en',
    discoverTpl: 'Descubrir {app}',
    joinWaitlist: 'Unirme a la lista de espera',
    statusFree: 'Gratis en Google Play',
    statusBeta: 'En pruebas cerradas',
    statusNew: 'Nuevo',
    breadcrumbHome: 'Inicio',
    onThisPage: 'En esta página',
    faqTitle: 'Preguntas frecuentes',
    relatedTitle: 'Sigue explorando',
    footerTagline: 'Juegos de palabras gratis para Android: encuentra palabras, reta a tus amigos y sube en el ranking.',
    footerGames: 'Juegos',
    footerGuides: 'Guías',
    footerLegal: 'Legal',
    browserDemo: 'Prueba un tablero en el navegador',
    privacy: 'Política de privacidad',
    terms: 'Términos',
    deleteAccount: 'Eliminar cuenta',
    contact: 'Contacto',
    legalDesc: {
      privacy: 'Cómo recopila, usa y protege LETRIXA tus datos: qué se queda en tu teléfono, qué se guarda en nuestros servidores y tus derechos según el RGPD.',
      terms: 'Términos y condiciones de uso de LETRIXA: uso permitido, compras Premium, normas del multijugador y limitación de responsabilidad.',
      deleteAccount: 'Cómo eliminar tu cuenta de LETRIXA y todos sus datos, desde la app o por correo, y qué se borra exactamente.',
    },
    notFoundTitle: 'Página no encontrada',
    notFoundDesc: 'Esta página se ha perdido en algún lugar del tablero. Vuelve al inicio o elige tu idioma.',
    notFoundCta: 'Volver al inicio',
  },

  home: {
    title: 'Crucigramas y juegos de palabras gratis | Wexel y LETRIXA',
    description: 'Juegos de palabras gratis para Android: Wexel, crucigramas con rueda de letras y reto diario; LETRIXA, tablero tipo Boggle con duelos y ELO; y LexiBlitz.',
    eyebrow: 'Juegos de palabras · Android',
    h1: 'Crucigramas y juegos de palabras gratis',
    lead: 'Tres juegos y tres formas de jugar con las palabras. Wexel es nuestro juego de crucigramas: une las letras de una rueda para rellenar el crucigrama, sin anuncios y sin internet. LETRIXA es un tablero de letras tipo Boggle con partidas 1 contra 1 en tiempo real. LexiBlitz es pura velocidad: letras obligatorias, letras prohibidas y un reloj que no perdona.',
    wexel: {
      kind: 'Crucigramas',
      tagline: 'Arrastra el dedo por la rueda. Rellena el crucigrama.',
      desc: 'Une las letras de una rueda de seis o siete para formar palabras y completar pequeños crucigramas. Sin definiciones ni cronómetro: la pista es la propia rueda. Gratis, sin anuncios y sin necesidad de internet.',
      points: ['700 crucigramas gratis en 70 mundos', 'Reto diario: una palabra de 7 letras en 5 intentos', 'La Forja roguelike, duelos 1 contra 1 con ELO y salas con amigos', 'Sin anuncios, sin compras y sin cuenta'],
    },
    letrixa: {
      tagline: 'Encuentra palabras en el tablero. Vence a tus amigos.',
      desc: 'Une letras vecinas para formar palabras antes de que acabe el tiempo: en solitario, contra 17 bots o contra jugadores reales, en 12 versiones de idioma.',
      points: ['Emparejamiento 1 contra 1 en tiempo real con ELO', 'Salas privadas y duelos por enlace', 'Una palabra de 7 letras cada día'],
    },
    lexiblitz: {
      tagline: 'Forma palabras rápido. Gana la ronda.',
      desc: 'Cada ronda revela letras que debes usar en orden y letras que no puedes usar. Encadena palabras válidas y rápidas para desatar el multiplicador Vórtice.',
      points: ['300 niveles de campaña', 'Arena en tiempo real y torneos diarios', '7 idiomas, cada uno con su diccionario'],
    },
    compareTitle: '¿Qué juego de palabras es para ti?',
    compareLead: 'Los tres son gratis. Lo que cambia es el ritmo y el tipo de reto.',
    compareRows: [
      { label: 'Cómo se juega', letrixa: 'Unes letras contiguas en un tablero de 4×4, 5×5 o 6×6', lexiblitz: 'Escribes palabras que cumplan las reglas de letras de cada ronda', wexel: 'Arrastras el dedo por una rueda de letras para rellenar un crucigrama' },
      { label: 'Ritmo', letrixa: 'De 1 a 2 minutos por tablero, o sin reloj', lexiblitz: 'Rondas de pocos segundos; las palabras rápidas puntúan doble', wexel: 'Sin cronómetro: cada crucigrama, a tu ritmo' },
      { label: 'Con otras personas', letrixa: '1 contra 1 con ELO, salas con amigos y duelos por enlace', lexiblitz: 'Arena en tiempo real, salas privadas y duelos por turnos', wexel: 'Duelos 1 contra 1 con ELO, salas de hasta 5 y La Forja en directo' },
      { label: 'Reto diario', letrixa: 'Adivina una palabra de 7 letras en 5 intentos', lexiblitz: 'El mismo puzle para todo el mundo, con racha', wexel: 'Una palabra de 7 letras en 5 intentos, con racha' },
      { label: 'Idiomas', letrixa: '12 versiones de idioma', lexiblitz: '7 idiomas', wexel: '5 idiomas' },
    ],
    compareAvailability: 'Disponibilidad',
    guidesTitle: 'Aprende a jugar a LETRIXA: reglas, modos y trucos',
    learnTitle: 'Aprende a jugar: reglas, modos y trucos',
    learnLead: 'Guías de los tres juegos: los crucigramas de Wexel, la tabla de puntos de LETRIXA y las reglas de letras de LexiBlitz.',
    wexelGuides: [
      { title: 'Crucigramas gratis con Wexel', desc: 'Cómo se resuelve un crucigrama sin definiciones, solo con la rueda de letras, y qué son los niveles dorados.' },
      { title: 'El reto diario de Wexel', desc: 'Una palabra de siete letras, cinco intentos y la misma para todo el mundo cada día.' },
      { title: 'La Forja, el modo roguelike', desc: 'Rondas con jugadas contadas, puntos por letra y una mejora a elegir entre ronda y ronda.' },
    ],
    lexiGuides: [
      { title: 'Cómo se juega a LexiBlitz', desc: 'Letras azules en orden, rojas prohibidas, el Vórtice y la letra dorada.' },
      { title: 'Modos de juego de LexiBlitz', desc: 'Campaña, Arena en tiempo real, torneos, reto diario, salas y cartas de poder.' },
      { title: 'Preguntas frecuentes de LexiBlitz', desc: 'Precio, idiomas, jugar con amigos y el reto diario.' },
    ],
    whyTitle: 'Hechos para quien disfruta de las palabras',
    why: [
      { title: 'Diccionarios reales en cada idioma', desc: 'Cada idioma tiene su propia lista de palabras y su distribución de letras, así que siempre juegas en el idioma que hablas de verdad.' },
      { title: 'Gratis y sin suscripciones', desc: 'Los tres juegos son gratuitos. Wexel y LETRIXA no tienen publicidad, y el Premium de LETRIXA es un pago único, nunca una cuota mensual.' },
      { title: 'Independientes y hechos en España', desc: 'Wexel, LETRIXA y LexiBlitz los diseña y desarrolla un desarrollador independiente de Ponferrada (España) y se actualizan con frecuencia.' },
    ],
    faq: [
      { q: '¿Qué es Wexel?', a: 'Un juego de crucigramas con rueda de letras: arrastras el dedo por seis o siete letras para formar las palabras que rellenan un pequeño crucigrama. Tiene 700 niveles en español, un reto diario, La Forja y duelos 1 contra 1, y se juega sin conexión.' },
      { q: '¿Wexel, LETRIXA y LexiBlitz son gratis?', a: 'Sí. Wexel es gratis de verdad: sin anuncios, sin compras y sin suscripciones. LETRIXA es gratis en Google Play y ya no tiene anuncios; además, quien entre antes del 31 de diciembre es Premium gratis para siempre. LexiBlitz también se juega entero gratis.' },
      { q: '¿Se puede jugar en iPhone o en PC?', a: 'Todavía no. Por ahora los tres juegos son apps para Android y no hay versión para iOS.' },
      { q: '¿Con qué juego empiezo?', a: 'Si te gustan los crucigramas y jugar con calma, empieza por Wexel. Si te gusta buscar palabras escondidas en un tablero, prueba [LETRIXA](page:letrixa). Si prefieres reflejos y rondas cortas, LexiBlitz. Con los tres puedes retar a tus amigos.' },
      { q: '¿En qué idiomas se puede jugar?', a: 'Wexel se juega en español, inglés (EE. UU. y Reino Unido), portugués (Brasil y Portugal), francés e italiano. LETRIXA tiene 12 versiones de idioma: español, inglés (EE. UU. y Reino Unido), francés, alemán, italiano, portugués (Brasil y Portugal), neerlandés, indonesio, turco y polaco. LexiBlitz está en español, inglés, alemán, francés, italiano, portugués y turco.' },
    ],
    ctaTitle: 'Elige un juego y empieza a jugar',
    ctaDesc: 'Ninguno te obliga a registrarte para jugar. Empieza por los crucigramas de Wexel o descubre LETRIXA y LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA: juego de formar palabras con letras, gratis y online',
    description: 'Forma palabras uniendo letras en tableros de 4×4 a 6×6, como una sopa de letras contra el reloj. 1 contra 1 con ELO, salas con amigos, 17 bots y palabra del día.',
    eyebrow: 'Juego de palabras gratis para Android',
    h1: 'LETRIXA: el juego de formar palabras con letras para jugar con amigos',
    lead: 'Une letras vecinas para formar palabras antes de que se acabe el tiempo. Entrena en solitario o contra bots, sube tu ELO en partidas 1 contra 1 en tiempo real y mantén la racha con una palabra nueva de 7 letras cada día.',
    stats: [
      { value: '12', label: 'idiomas' },
      { value: '100', label: 'logros' },
      { value: '17', label: 'bots' },
      { value: '11', label: 'ligas ELO' },
    ],
    howTitle: 'Cómo se juega a LETRIXA',
    howLead: 'Las reglas caben en tres pasos. Tienes las reglas completas, la tabla de puntos y trucos en nuestra [guía del juego tipo Boggle](page:howToPlay).',
    howSteps: [
      { title: 'Une letras', desc: 'Toca o arrastra sobre letras que se tocan entre sí: en horizontal, en vertical o en diagonal. Cada casilla solo se usa una vez por palabra.' },
      { title: 'Forma palabras válidas', desc: 'Las palabras necesitan al menos tres letras y deben estar en el diccionario del idioma en el que juegas. Las válidas se iluminan en verde.' },
      { title: 'Busca palabras largas', desc: 'Una palabra de 3 letras vale 1 punto; una de 8 vale 15. Las largas compensan, así que fíjate en prefijos y terminaciones.' },
    ],
    modesTitle: 'Seis formas de jugar',
    modesLead: 'En solitario, contra bots, contra el reloj o contra personas reales. Tú eliges cómo competir.',
    modes: [
      { tag: 'Clasificatoria · ELO', title: '1 contra 1 en tiempo real', desc: 'Te emparejamos con alguien de tu nivel y se enfrentan en vivo, ronda a ronda. Cada partida mueve tu ELO.', guide: 'competitive' },
      { tag: 'Hasta 4 jugadores (10 con Premium)', title: 'Salas con amigos', desc: 'Crea una sala, comparte el código o el QR y juega con tus amigos de 1 a 5 rondas en el mismo tablero, con marcador en vivo.', guide: 'friends' },
      { tag: '1 contra 1 asíncrono', title: 'Duelos', desc: 'Reta a un amigo con un enlace. Los dos juegan el mismo tablero cuando pueden y gana la puntuación más alta.', guide: 'friends' },
      { tag: '17 rivales', title: 'Modo bot', desc: 'Enfréntate a 17 bots con personalidad propia, de fácil a experto, y consigue hasta tres estrellas contra cada uno.', guide: 'offline' },
      { tag: 'Una palabra al día', title: 'Reto diario', desc: 'Adivina la palabra oculta de 7 letras en cinco intentos. Es la misma para todos los que juegan en tu idioma.', guide: 'daily' },
      { tag: 'Práctica', title: 'Modo solitario', desc: 'Modos Clásico, Infinito y Explorador en tableros de 4×4, 5×5 y 6×6, a tu ritmo.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Todo lo que rodea al juego',
    features: [
      { title: 'Ranking global y por idioma', desc: 'Sube de Iniciado a Leyenda a lo largo de 11 ligas. Las temporadas duran tres meses y el TOP 3 de cada idioma gana una insignia.' },
      { title: 'Lista de amigos', desc: 'Añade amigos con un enlace, mira su ELO y rétalos a un duelo cuando quieras.' },
      { title: 'Ligas privadas', desc: 'Un jugador Premium crea la liga y tus amigos se unen con un código de 6 caracteres, aunque usen la versión gratuita.' },
      { title: '100 logros y 15 niveles', desc: 'Desbloquea logros por palabras, rachas, duelos y bots, y sube de nivel a medida que encuentras más palabras.' },
      { title: 'Sin registro obligatorio', desc: 'Empieza a jugar al instante. Solo necesitas cuenta para comprar Premium y sincronizar tu progreso.' },
      { title: 'Toca o arrastra', desc: 'Elige cómo prefieres seleccionar las letras, con efectos de sonido, vibración y un botón de pista cuando te atascas.' },
    ],
    premiumTitle: 'Premium: un solo pago, sin suscripción',
    premiumDesc: 'LETRIXA es gratis y sin anuncios. Si quieres más, Premium es un pago único que dura cinco años: 4,99 € en la zona euro, y en Google Play verás el precio en la moneda de tu país. Quien entre antes del 31 de diciembre lo tiene gratis para siempre.',
    premiumPoints: ['Multijugador ilimitado (gratis: 15 partidas al día)', 'Salas de hasta 10 jugadores', 'Crear ligas privadas', 'Bots exclusivos', 'Progreso guardado en la nube'],
    languagesTitle: 'Juega en 12 versiones de idioma',
    languagesDesc: 'Cada versión tiene su propio diccionario y su distribución de letras, así que los tableros resultan naturales en cada idioma. Los rankings también van separados por idioma.',
    faq: [
      { q: '¿LETRIXA es gratis?', a: 'Sí. LETRIXA se descarga y se juega gratis, y no tiene publicidad. Premium es un pago único opcional que desbloquea extras durante cinco años, pero quien entre antes del 31 de diciembre lo tiene gratis para siempre.' },
      { q: '¿Necesito crear una cuenta?', a: 'No. Puedes empezar a jugar al instante. Solo hace falta cuenta para comprar Premium y conservar tu progreso entre dispositivos.' },
      { q: '¿Funciona sin internet?', a: 'La práctica, el modo bot y el reto diario se juegan sin conexión. El 1 contra 1, las salas, los duelos y los rankings necesitan internet. Más detalles en la guía del [juego de palabras sin internet](page:offline).' },
      { q: '¿Hay versión para iPhone?', a: 'Todavía no. Por ahora LETRIXA solo está disponible para Android, en Google Play.' },
      { q: '¿Cómo se calcula la puntuación?', a: 'Cada palabra puntúa según su longitud: 3 letras = 1 punto, 4 = 3, 5 = 5, 6 = 7, 7 = 10 y 8 o más = 15.' },
      { q: '¿LETRIXA es lo mismo que Boggle?', a: 'No. LETRIXA es un juego original inspirado en el formato clásico de tablero de letras, con multijugador online, ranking ELO y diccionarios en 12 versiones de idioma. No tiene relación con Boggle ni con Hasbro.' },
    ],
    ctaTitle: '¿Listo para encontrar palabras?',
    ctaDesc: 'Descarga LETRIXA gratis en Android y reta hoy mismo a tus amigos.',
  },

  guides: {
    howToPlay: {
      title: 'Juego tipo Boggle online: reglas y trucos | LETRIXA',
      description: 'Cómo se juega a un juego tipo Boggle online: reglas, puntuación, tableros de 4×4 a 6×6 y trucos para encontrar más palabras. Gratis y con amigos en LETRIXA.',
      crumb: 'Reglas y trucos',
      card: { title: 'Cómo se juega a un juego tipo Boggle', desc: 'Reglas, tabla de puntos, tamaños de tablero y trucos para encontrar más palabras.' },
      eyebrow: 'Reglas · puntuación · trucos',
      h1: 'Cómo jugar a un juego tipo Boggle online',
      lead: 'Si alguna vez has jugado al clásico de los dados con letras, ya conoces la idea: encontrar todas las palabras que puedas en una cuadrícula de letras antes de que se acabe el tiempo. Así funciona en LETRIXA, con rivales online y diccionarios en 12 versiones de idioma.',
      sections: [
        {
          id: 'que-es',
          h2: '¿Qué es un juego tipo Boggle?',
          body: [
            'Es una sopa de letras con truco: las palabras no están escondidas en línea recta. Las construyes tú uniendo letras que se tocan en un tablero cuadrado. Cuantas más palabras encuentres, y cuanto más largas sean, más puntos sumas.',
            'LETRIXA lleva ese formato a tu teléfono. No hay dados que agitar, ni reloj de arena, ni discusiones sobre si una palabra vale: el juego comprueba cada palabra en el diccionario al instante.',
          ],
        },
        {
          id: 'reglas',
          h2: 'Las reglas',
          body: ['Todos los tableros siguen las mismas reglas sencillas:'],
          list: [
            'Une letras que estén juntas: en horizontal, en vertical o en **diagonal**.',
            'Usa cada casilla **una sola vez** en la misma palabra.',
            'Las palabras deben tener **al menos 3 letras**.',
            'Solo cuentan las palabras del diccionario del idioma en el que juegas.',
            'Toca las letras una a una o arrastra el dedo sobre ellas, como prefieras.',
          ],
        },
        {
          id: 'puntuacion',
          h2: 'Puntuación: por qué importan las palabras largas',
          body: ['Los puntos crecen mucho más deprisa que la longitud, así que una sola palabra larga puede valer más que varias cortas.'],
          table: {
            head: ['Longitud de la palabra', 'Puntos'],
            rows: [['3 letras', '1'], ['4 letras', '3'], ['5 letras', '5'], ['6 letras', '7'], ['7 letras', '10'], ['8 letras o más', '15']],
          },
        },
        {
          id: 'tableros',
          h2: 'Tamaños de tablero y modos de práctica',
          body: [
            'En la práctica en solitario eliges un tablero de 4×4, 5×5 o 6×6. En el modo Clásico el tiempo depende del tamaño: 1 minuto en 4×4, 1 minuto y medio en 5×5 y 2 minutos en 6×6. Los tableros grandes esconden más palabras, y más largas.',
          ],
          list: [
            '**Clásico**: tiempo limitado y palabras bonus.',
            '**Infinito**: sin reloj, y puedes cambiar de tablero cuando quieras.',
            '**Explorador**: intenta encontrar todas las palabras posibles del tablero.',
          ],
        },
        {
          id: 'diferencias',
          h2: '¿Qué cambia respecto al juego de mesa?',
          body: ['La esencia es la misma, pero jugar online permite cosas que una caja de cartón no puede:'],
          list: [
            'Partidas 1 contra 1 en tiempo real contra gente de tu nivel, con [ranking ELO](page:competitive).',
            'Salas privadas y duelos por enlace para [jugar con amigos](page:friends) estén donde estén.',
            'Un [reto diario de palabras](page:daily) con racha y ranking de temporada.',
            '17 bots para practicar, incluso [sin conexión a internet](page:offline).',
            'Diccionarios en 12 versiones de idioma.',
          ],
        },
        {
          id: 'trucos',
          h2: 'Trucos para encontrar más palabras',
          list: [
            'Busca terminaciones y prefijos frecuentes en español —-AR, -ER, -IR, -ADO, -ERO, DES-, RE-— y construye a partir de ellos.',
            'No te olvides de las diagonales: son las uniones que más se escapan.',
            'Cuando encuentres una palabra corta, intenta alargarla. Una de 4 letras puede esconder otra de 6.',
            'Las vocales son los puentes del tablero: si te atascas, empieza por ellas.',
            'Usa el botón de pista cuando no veas nada: te muestra una palabra que está en el tablero.',
          ],
        },
      ],
      faq: [
        { q: '¿Valen las palabras en diagonal?', a: 'Sí. Las letras que se tocan por las esquinas también son vecinas, así que las uniones en diagonal son válidas.' },
        { q: '¿Puedo usar la misma letra dos veces en una palabra?', a: 'Solo si esa letra aparece en dos casillas distintas. Una misma casilla no se puede repetir dentro de la misma palabra.' },
        { q: '¿Es gratis?', a: 'Sí, LETRIXA es gratis para Android. [Descubre todo lo que incluye LETRIXA](page:letrixa).' },
      ],
      note: 'Boggle es una marca registrada de Hasbro. LETRIXA es un juego independiente y no está afiliado ni respaldado por Hasbro.',
    },

    friends: {
      title: 'Juego de palabras para jugar con amigos online | LETRIXA',
      description: 'Juego de palabras multijugador para jugar con amigos: salas privadas con código o QR, duelos por enlace, lista de amigos y ligas privadas. Gratis en Android.',
      crumb: 'Jugar con amigos',
      card: { title: 'Jugar a un juego de palabras con amigos', desc: 'Salas privadas, duelos por enlace, lista de amigos y ligas privadas.' },
      eyebrow: 'Multijugador · salas · duelos',
      h1: 'Un juego de palabras multijugador para jugar con amigos',
      lead: 'No importa si están en el mismo sofá o en países distintos: LETRIXA te da tres formas de jugar con la gente que conoces: salas en vivo, duelos que cada uno juega cuando puede y ligas privadas.',
      sections: [
        {
          id: 'salas',
          h2: 'Salas en vivo con código o QR',
          body: [
            'Crea una sala, elige el número de rondas (de 1 a 5) y comparte el código. Si tus amigos están a tu lado, les basta con escanear el QR de tu pantalla.',
            'Todos juegan el mismo tablero a la vez y la clasificación se actualiza en tiempo real. Las salas que crea un jugador gratuito admiten hasta 4 personas; con Premium, hasta 10.',
          ],
        },
        {
          id: 'duelos',
          h2: 'Duelos: juega cuando te venga bien',
          body: [
            '¿No pueden jugar al mismo tiempo? Envía un duelo. Compartes un enlace o un código, cada uno juega el mismo tablero cuando puede y gana la puntuación más alta.',
            'Un duelo sigue abierto hasta una semana, y los duelos también suman puntos de temporada.',
          ],
        },
        {
          id: 'lista-de-amigos',
          h2: 'Tu lista de amigos',
          body: [
            'Invita a tus amigos con un enlace: cuando lo abren y aceptan, cada uno aparece en la lista del otro. Desde ahí puedes ver su ELO, consultar la clasificación entre amigos y retarlos a un duelo.',
          ],
        },
        {
          id: 'ligas',
          h2: 'Ligas privadas para tu grupo',
          body: [
            'Para los grupos que juegan a menudo, una liga privada añade una clasificación propia durante 7, 14 o 30 días. La crea un jugador Premium y comparte un código de 6 caracteres; puede unirse cualquiera, también con la versión gratuita.',
          ],
        },
        {
          id: 'empezar',
          h2: 'Cómo empezar a jugar con amigos',
          ordered: true,
          list: [
            'Instala LETRIXA en tu teléfono Android. Es gratis.',
            'Entra en el multijugador y crea una sala, o lanza un duelo.',
            'Envía a tus amigos el código, el QR o el enlace.',
            'Jueguen el mismo tablero y comparen sus puntuaciones.',
          ],
        },
      ],
      faq: [
        { q: '¿Mis amigos necesitan la app?', a: 'Sí, todos juegan en la app de LETRIXA para Android. Si alguien abre tu enlace de invitación sin tenerla instalada, lo llevamos a Google Play para descargarla.' },
        { q: '¿Podemos jugar en idiomas distintos?', a: 'Cada sala se juega en su propio idioma. Si tienes la app en otro, LETRIXA te avisa antes de entrar y la partida usa el idioma de la sala.' },
        { q: '¿Hay límite de partidas?', a: 'Los jugadores gratuitos pueden jugar 15 partidas multijugador al día. Premium elimina el límite. ¿Quieres más competición? Prueba las [partidas 1 contra 1 con ELO](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Juego de palabras competitivo: 1 contra 1 con ELO | LETRIXA',
      description: 'Partidas de palabras 1 contra 1 en tiempo real: emparejamiento por ELO, 11 ligas de Iniciado a Leyenda, temporadas de tres meses y ranking por idioma.',
      crumb: '1 contra 1 y ELO',
      card: { title: 'Partidas 1 contra 1 competitivas con ELO', desc: 'Emparejamiento, puntuación ELO, 11 ligas y temporadas.' },
      eyebrow: 'Clasificatoria · tiempo real',
      h1: 'Un juego de palabras competitivo: 1 contra 1 online con ELO',
      lead: '¿Buscas algo más que partidas casuales? En el modo clasificatorio de LETRIXA te enfrentas a personas reales de tu nivel, cada partida cuenta y tu puntuación decide la liga en la que juegas.',
      sections: [
        {
          id: 'emparejamiento',
          h2: 'Emparejamiento 1 contra 1 en tiempo real',
          body: [
            'Elige el formato de partida y LETRIXA te empareja con alguien de nivel parecido que busca lo mismo. Juegan el mismo tablero en vivo, ronda a ronda, con las dos puntuaciones en pantalla, y puedes mandarle una reacción a tu rival.',
          ],
        },
        {
          id: 'elo',
          h2: 'Cómo funciona el ELO',
          body: [
            'Todo el mundo empieza con 1000 de ELO. Ganar a alguien más fuerte te da más puntos que ganar a alguien más débil, y perder contra un rival de menor puntuación cuesta más. El número de rondas de la partida también influye en cuánto se mueve tu ELO.',
            'Solo las partidas multijugador cambian tu ELO. Si pierdes la conexión al terminar una partida, el resultado se registra cuando vuelves a conectarte.',
          ],
        },
        {
          id: 'ligas',
          h2: '11 ligas, de Iniciado a Leyenda',
          body: ['Tu ELO te coloca en una de estas once ligas, de menor a mayor:'],
          ordered: true,
          list: ['Iniciado', 'Aprendiz', 'Bronce', 'Plata', 'Oro', 'Zafiro', 'Rubí', 'Diamante', 'Maestro', 'Gran Maestro', 'Leyenda'],
        },
        {
          id: 'temporadas',
          h2: 'Temporadas de tres meses e insignias',
          body: [
            'Los rankings funcionan por temporadas de tres meses. Al cerrarse una temporada, los tres mejores de cada idioma ganan una insignia exclusiva.',
          ],
        },
        {
          id: 'rankings',
          h2: 'Ranking global y por idioma',
          body: [
            'Hay un ranking global y otro por idioma, así que te comparas con gente que juega con tu mismo diccionario. El [reto diario](page:daily) también tiene su propio ranking de temporada.',
          ],
        },
        {
          id: 'bots',
          h2: 'Calienta contra los bots',
          body: [
            'Antes de una partida clasificatoria, afina contra 17 bots con personalidad propia, de fácil a experto. Las partidas contra bots no cambian tu ELO, pero sí suman puntos de temporada, y puedes jugarlas [sin internet](page:offline).',
          ],
        },
      ],
      faq: [
        { q: '¿El 1 contra 1 es gratis?', a: 'Sí. Los jugadores gratuitos pueden jugar 15 partidas multijugador al día; con Premium son ilimitadas.' },
        { q: '¿Me tocará alguien de mi nivel?', a: 'El emparejamiento da prioridad a jugadores con un ELO parecido que han elegido el mismo formato.' },
        { q: '¿Puedo jugar también con gente que conozco?', a: 'Claro. Las salas privadas y los duelos no pasan por el emparejamiento: mira cómo [jugar con amigos](page:friends).' },
      ],
    },

    daily: {
      title: 'Palabra del día de 7 letras, un reto tipo Wordle | LETRIXA',
      description: 'Adivina la palabra del día de 7 letras en cinco intentos, al estilo Wordle. La misma para todos en tu idioma, con racha diaria y ranking de temporada. Gratis.',
      crumb: 'Reto diario',
      card: { title: 'El reto diario de palabras', desc: 'Una palabra de 7 letras al día, cinco intentos y ranking de temporada.' },
      eyebrow: 'Una palabra al día',
      h1: 'Palabra del día: adivina la palabra de 7 letras, estilo Wordle',
      lead: 'Cada día LETRIXA esconde una palabra de 7 letras. Tienes cinco intentos para encontrarla y, cuanto antes lo consigas, más puntos ganas. Te lleva unos minutos y es la misma palabra para todos los que juegan en tu idioma.',
      sections: [
        {
          id: 'como-funciona',
          h2: 'Cómo funciona el reto diario',
          body: [
            'Forma una palabra de 7 letras y envíala. Después de cada intento, las letras te indican si están en su sitio o si están en la palabra pero en otra posición, así que cada intento te acerca más. Tienes cinco.',
            'La palabra cambia a medianoche y es la misma para todos los que juegan en tu idioma, así que es fácil comparar resultados con tus amigos.',
          ],
        },
        {
          id: 'puntos',
          h2: 'Cómo se calculan los puntos',
          body: [
            'Tu puntuación depende del intento en el que aciertas, más un bonus de tiempo de hasta 35 puntos que baja 7 cada minuto y desaparece a los cinco minutos. El máximo son 135 puntos.',
          ],
          table: {
            head: ['Acierto en el…', 'Puntos base'],
            rows: [['1.er intento', '100'], ['2.º intento', '80'], ['3.er intento', '60'], ['4.º intento', '40'], ['5.º intento', '20']],
          },
        },
        {
          id: 'racha',
          h2: 'Rachas y recordatorios',
          body: [
            'Juega cada día para alargar tu racha. Hay logros para rachas de 3 a 180 días, y puedes programar un recordatorio diario para no perderte ninguna palabra.',
          ],
        },
        {
          id: 'ranking',
          h2: 'Un ranking de temporada para el reto',
          body: [
            'Los puntos del reto diario se suman durante toda la temporada. Cuando termina, los tres mejores de cada idioma reciben una insignia, así que la constancia importa más que un día de suerte. Las temporadas funcionan igual que en el [1 contra 1 con ELO](page:competitive).',
          ],
        },
        {
          id: 'compartir',
          h2: 'Comparte tu resultado sin revelar la palabra',
          body: [
            'Al terminar puedes compartir una cuadrícula de cuadrados de colores que muestra cuántos intentos necesitaste, sin que nadie vea cuál era la palabra.',
          ],
        },
        {
          id: 'palabras',
          h2: 'Palabras elegidas con cuidado',
          body: [
            'Las palabras del reto salen de listas revisadas para cada idioma, no de entradas al azar del diccionario, así que no te tocarán abreviaturas raras. Siguen un orden fijo, de modo que ninguna se repite en años.',
          ],
        },
      ],
      faq: [
        { q: '¿A qué hora cambia la palabra?', a: 'A medianoche, según la fecha de tu teléfono.' },
        { q: '¿Puedo jugar el reto diario sin internet?', a: 'Sí. Las listas de palabras van dentro de la app, así que el reto funciona sin conexión. Mira qué más puedes [jugar sin internet](page:offline).' },
        { q: '¿Puedo repetir el reto del día?', a: 'No. Cada reto diario solo se juega una vez, para que todo el mundo compita en igualdad de condiciones.' },
      ],
      note: 'Wordle es una marca registrada de The New York Times Company. LETRIXA es un juego independiente y no está afiliado ni respaldado por ella.',
    },

    offline: {
      title: 'Juego de palabras sin internet: juega sin conexión | LETRIXA',
      description: 'Juego de palabras para jugar sin internet: práctica en tableros de 4×4 a 6×6, 17 bots de fácil a experto y el reto diario. Gratis para Android.',
      crumb: 'Jugar sin internet',
      card: { title: 'Jugar a un juego de palabras sin internet', desc: 'Modos de práctica, 17 bots y el reto diario sin conexión.' },
      eyebrow: 'En solitario · sin conexión',
      h1: 'Un juego de palabras sin internet para cuando no hay señal',
      lead: 'En un avión, en el metro o simplemente para ahorrar datos: los diccionarios de LETRIXA van dentro de la app, así que puedes seguir encontrando palabras sin conexión a internet.',
      sections: [
        {
          id: 'que-funciona',
          h2: 'Qué puedes jugar sin conexión',
          body: ['Todo lo que no implica a otros jugadores funciona sin internet:'],
          list: [
            'La **práctica en solitario**, en modo Clásico, Infinito o Explorador.',
            'El **modo bot**, contra 17 rivales.',
            'El **[reto diario](page:daily)**, con su palabra de 7 letras.',
          ],
        },
        {
          id: 'practica',
          h2: 'Practica a tu ritmo',
          body: [
            'Elige un tablero de 4×4, 5×5 o 6×6 y un modo. Clásico añade reloj y palabras bonus; Infinito no tiene tiempo y te deja cambiar de tablero libremente; Explorador te reta a encontrar todas las palabras del tablero.',
            'Es la mejor forma de aprender combinaciones de letras frecuentes antes de jugar contra personas. Tienes las reglas en la [guía del juego tipo Boggle](page:howToPlay).',
          ],
        },
        {
          id: 'bots',
          h2: '17 bots con personalidad propia',
          body: [
            'Los bots abarcan cuatro niveles de dificultad, de fácil a experto. Gánales para conseguir hasta tres estrellas contra cada uno, subir de nivel y desbloquear logros. Algunos bots son exclusivos para jugadores Premium.',
          ],
        },
        {
          id: 'con-conexion',
          h2: 'Qué necesita conexión',
          body: [
            'Todo lo que implica a otros jugadores necesita internet: el 1 contra 1 en tiempo real, las salas, los duelos, los amigos y los rankings. Cuando vuelvas a tener conexión, puedes lanzarte a una [partida con amigos](page:friends) o a un [1 contra 1 clasificatorio](page:competitive).',
          ],
        },
        {
          id: 'consejos',
          h2: 'Cómo sacar partido al juego sin conexión',
          list: [
            'Usa el modo Explorador para ver qué palabras se te escaparon en cada tablero.',
            'Entrena en tableros de 6×6 para ver palabras largas, que valen hasta 15 puntos.',
            'Vuelve a los bots a los que ganaste con una estrella e intenta conseguir las tres.',
          ],
        },
      ],
      faq: [
        { q: '¿Tengo que descargar algo más?', a: 'No. Los diccionarios vienen incluidos en la app al instalarla.' },
        { q: '¿Se guarda mi progreso si juego sin conexión?', a: 'Sí. Tus estadísticas y logros se guardan en tu teléfono. Con Premium, además, se guardan en la nube.' },
        { q: '¿Jugar sin internet es gratis?', a: 'Sí. La práctica, los bots y el reto diario son gratis; solo algunos bots exclusivos requieren Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Crucigramas gratis, rueda de letras y anagramas | Wexel',
      description: 'Crucigramas con rueda de letras, anagramas, sopa de letras y palabra del día: qué juego de palabras gratis elegir para Android, sin anuncios y sin internet.',
      crumb: 'Crucigramas y rueda de letras',
      card: { title: 'Crucigramas, rueda de letras y anagramas', desc: 'Qué juego elegir si te gustan los crucigramas, la sopa de letras, los anagramas o la palabra del día.' },
      eyebrow: 'Juegos de palabras gratis',
      h1: 'Crucigramas, rueda de letras y otros juegos de palabras gratis',
      lead: 'Si te gustan los crucigramas, las sopas de letras o adivinar la palabra del día, aquí tienes qué juego encaja con cada cosa. Todos son gratis para Android, y Wexel y LETRIXA se juegan sin internet.',
      sections: [
        {
          id: 'crucigramas',
          h2: 'Crucigramas gratis con rueda de letras',
          body: [
            'En [Wexel](wexel:crosswords) cada nivel es un crucigrama pequeño, de cinco a ocho palabras que se cruzan. No hay definiciones: la pista es una rueda de seis o siete letras, y todas las palabras del crucigrama se forman con ellas. Arrastras el dedo de letra en letra y, si la palabra está en la rejilla, se rellena.',
            'Hay **700 crucigramas** en español repartidos en 70 mundos, sin cronómetro y sin anuncios. Cada diez niveles hay uno dorado, y las palabras que el crucigrama no pide cuentan como extra.',
          ],
        },
        {
          id: 'rueda-de-letras',
          h2: 'Juegos de rueda de letras: más que crucigramas',
          body: [
            'La [rueda de letras](wexel:wheel) da para más. En Wexel también está **la rueda que crece**, que empieza con cuatro letras y gana una cada vez que encuentras todas sus palabras, y [La Forja](wexel:forge), una rueda roguelike en la que eliges qué letras meter y cada palabra puntúa por sus letras.',
            'Y si quieres competir, los duelos de Wexel ponen a dos jugadores sobre el mismo crucigrama: cada palabra es de quien la forma primero.',
          ],
        },
        {
          id: 'sopa-de-letras',
          h2: 'Si te gusta la sopa de letras: busca palabras en un tablero',
          body: [
            'En una sopa de letras las palabras están escondidas en línea recta. En [LETRIXA](page:letrixa) el tablero es de 4×4 a 6×6 y las palabras se forman uniendo letras vecinas en cualquier dirección, también en diagonal y doblando esquinas, así que siempre hay más de las que parece. Es el estilo de un [juego tipo Boggle](page:howToPlay), contra el reloj y contra otras personas.',
          ],
        },
        {
          id: 'anagramas',
          h2: 'Anagramas: formar palabras con letras',
          body: [
            'Si lo tuyo es sacar todas las palabras posibles de un puñado de letras, los dos juegos te sirven. En Wexel cada rueda esconde varias palabras a la vez: de ESCOLAR salen SOL, COLA o CLASE. En LETRIXA las palabras largas valen mucho más que las cortas, así que compensa buscar prefijos y terminaciones.',
            'Y si te atascas con unas letras concretas, el [buscador de palabras con estas letras](wexel:finder) de Wexel te dice todas las que se forman con ellas, de 3 a 7 letras, también con comodines.',
          ],
        },
        {
          id: 'palabra-del-dia',
          h2: 'La palabra del día de 7 letras, estilo Wordle',
          body: [
            'Los dos tienen un reto diario con la misma idea: una palabra de siete letras y cinco intentos, con pistas de color que te dicen qué letras están en su sitio. En [LETRIXA](page:daily) es la misma palabra para todos los que juegan en tu idioma y suma a un ranking de temporada; en [Wexel](wexel:daily) la buscas en una rueda de doce letras.',
            '¿Te quedaste sin acertarla? Cada mañana Wexel publica la solución del reto de ayer en su [palabra del día](wexel:blog), con su significado y frases de ejemplo.',
          ],
        },
        {
          id: 'cual-elegir',
          h2: '¿Qué juego elijo?',
          table: {
            head: ['Si te gusta…', 'Prueba'],
            rows: [
              ['Los crucigramas', 'Wexel'],
              ['Las ruedas de letras y los anagramas', 'Wexel'],
              ['La sopa de letras y buscar palabras', 'LETRIXA'],
              ['Competir 1 contra 1 en tiempo real', 'LETRIXA'],
              ['La palabra del día', 'Wexel y LETRIXA'],
              ['Jugar rápido, a base de reflejos', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: '¿Son crucigramas con definiciones?', a: 'No. En Wexel la única pista es la rueda de letras: todas las palabras del crucigrama se forman con ellas. Por eso cada nivel se juega en un par de minutos y no hace falta saberse sinónimos raros.' },
        { q: '¿Son gratis y sin anuncios?', a: 'Sí. Wexel no tiene anuncios ni compras, y LETRIXA ya no tiene publicidad. Los dos se descargan gratis en Google Play.' },
        { q: '¿Se puede jugar sin internet?', a: 'Sí. Los crucigramas y el reto diario de Wexel, y el modo solitario, los bots y el reto diario de LETRIXA funcionan sin conexión. Mira qué más puedes [jugar sin internet](page:offline).' },
        { q: '¿En qué idiomas están?', a: 'Wexel está en español, inglés, portugués, francés e italiano. LETRIXA tiene 12 versiones de idioma, entre ellas alemán, neerlandés, indonesio, turco y polaco.' },
      ],
      note: 'Boggle es una marca registrada de Hasbro y Wordle, de The New York Times Company. Wexel y LETRIXA son juegos independientes, sin relación con ellas.',
    },
  },
}
