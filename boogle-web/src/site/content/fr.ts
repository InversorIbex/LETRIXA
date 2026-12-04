import type { SiteContent } from '../types'

export const fr: SiteContent = {
  promo: {
    badge: 'PUBLICITÉ SUPPRIMÉE',
    strip: 'Rejoins-nous avant le 31 décembre et sois Premium gratuitement à vie.',
    title: 'Adieu la pub. Et Premium gratuit à vie.',
    desc: 'LETRIXA n’affiche plus aucune publicité : ni bannières ni pubs entre les parties. Et tous ceux qui nous rejoignent avant le 31 décembre — anciens comme nouveaux joueurs — sont Premium gratuitement à vie, sans payer et sans inscription. Ceux qui arriveront après devront l’acheter.',
    points: ['Ligues privées', 'Salons jusqu’à 10 joueurs', 'Multijoueur illimité', 'Nom sans suffixe', 'Bots exclusifs', 'Sauvegarde dans le cloud'],
    cta: 'Télécharger gratuitement sur Google Play',
  },
  ui: {
    skipToContent: 'Aller au contenu',
    menu: 'Menu',
    language: 'Langue',
    navGames: 'Menu principal',
    navHowToPlay: 'Comment jouer',
    downloadTpl: 'Télécharger {app}',
    playBadgeTop: 'Disponible sur',
    discoverTpl: 'Découvrir {app}',
    joinWaitlist: 'Rejoindre la liste d’attente',
    statusFree: 'Gratuit sur Google Play',
    statusBeta: 'En test fermé',
    statusNew: 'Nouveau',
    breadcrumbHome: 'Accueil',
    onThisPage: 'Sur cette page',
    faqTitle: 'Questions fréquentes',
    relatedTitle: 'Continuer la lecture',
    footerTagline: 'Des jeux de mots gratuits sur Android : trouve des mots, défie tes amis et grimpe au classement.',
    footerGames: 'Jeux',
    footerGuides: 'Guides',
    footerLegal: 'Mentions légales',
    browserDemo: 'Essayer une grille dans le navigateur',
    privacy: 'Politique de confidentialité',
    terms: 'Conditions',
    deleteAccount: 'Supprimer le compte',
    contact: 'Contact',
    legalDesc: {
      privacy: 'Comment LETRIXA collecte, utilise et protège tes données : ce qui reste sur ton téléphone, ce qui est stocké sur nos serveurs et tes droits selon le RGPD.',
      terms: 'Conditions d’utilisation de LETRIXA : usage autorisé, achats Premium, règles du multijoueur et limitation de responsabilité.',
      deleteAccount: 'Comment supprimer ton compte LETRIXA et toutes ses données, depuis l’appli ou par e-mail, et ce qui est effacé exactement.',
    },
    notFoundTitle: 'Page introuvable',
    notFoundDesc: 'Cette page s’est perdue quelque part sur la grille. Reviens à l’accueil ou choisis ta langue.',
    notFoundCta: 'Retour à l’accueil',
  },

  home: {
    title: 'Mots croisés et jeux de mots gratuits | Wexel et LETRIXA',
    description: 'Jeux de mots gratuits pour Android : Wexel, des mots croisés avec une roue de lettres et un défi du jour ; LETRIXA, grille type Boggle avec duels classés ; et LexiBlitz.',
    eyebrow: 'Jeux de mots · Android',
    h1: 'Mots croisés et jeux de mots gratuits',
    lead: 'Trois jeux, trois façons de jouer avec les mots. Wexel est notre jeu de mots croisés : relie les lettres d’une roue pour remplir la grille, sans publicité et sans internet. LETRIXA est une grille de lettres type Boggle avec des parties 1 contre 1 en temps réel. LexiBlitz, c’est la vitesse pure : lettres obligatoires, lettres interdites et un chrono qui ne pardonne pas.',
    wexel: {
      kind: 'Mots croisés',
      tagline: 'Glisse le doigt sur la roue. Remplis la grille.',
      desc: 'Relie les lettres d’une roue de six ou sept pour former des mots et compléter de petites grilles de mots croisés. Ni définitions ni chrono : l’indice, c’est la roue. Gratuit, sans publicité et sans internet.',
      points: ['450 grilles de mots croisés gratuites en 45 mondes', 'Défi du jour : un mot de 7 lettres en 5 essais', 'La Forge roguelike, duels 1 contre 1 classés et salons entre amis', 'Sans publicité, sans achats et sans compte'],
    },
    letrixa: {
      tagline: 'Trouve des mots sur la grille. Bats tes amis.',
      desc: 'Relie des lettres voisines pour former des mots avant la fin du temps : en solo, contre 17 bots ou contre de vrais joueurs, dans 12 versions linguistiques.',
      points: ['Matchmaking 1 contre 1 en temps réel avec ELO', 'Salons privés et duels par lien', 'Un mot de 7 lettres à trouver chaque jour'],
    },
    lexiblitz: {
      tagline: 'Forme des mots vite. Gagne la manche.',
      desc: 'Chaque manche révèle des lettres à utiliser dans l’ordre et des lettres interdites. Enchaîne des mots valides et rapides pour déclencher le multiplicateur Vortex.',
      points: ['300 niveaux de campagne', 'Arène en temps réel et tournois quotidiens', '7 langues, chacune avec son dictionnaire'],
    },
    compareTitle: 'Quel jeu de mots est fait pour toi ?',
    compareLead: 'Les trois sont gratuits. Ce qui change, c’est le rythme et le type de défi.',
    compareRows: [
      { label: 'Principe', letrixa: 'Relier des lettres voisines sur une grille 4×4, 5×5 ou 6×6', lexiblitz: 'Écrire des mots qui respectent les règles de lettres de chaque manche', wexel: 'Tu glisses le doigt sur une roue de lettres pour remplir une grille de mots croisés' },
      { label: 'Rythme', letrixa: '1 à 2 minutes par grille, ou sans chrono', lexiblitz: 'Des manches de quelques secondes ; les mots rapides comptent double', wexel: 'Pas de chrono : chaque grille à ton rythme' },
      { label: 'Avec d’autres joueurs', letrixa: '1 contre 1 classé, salons entre amis et duels par lien', lexiblitz: 'Arène en temps réel, salons privés et duels au tour par tour', wexel: 'Duels 1 contre 1 classés (ELO), salons jusqu’à 5 et la Forge en direct' },
      { label: 'Défi quotidien', letrixa: 'Trouver un mot de 7 lettres en 5 essais', lexiblitz: 'Le même puzzle pour tout le monde, avec série', wexel: 'Un mot de 7 lettres en 5 essais, avec série' },
      { label: 'Langues', letrixa: '12 versions linguistiques', lexiblitz: '7 langues', wexel: '5 langues' },
    ],
    compareAvailability: 'Disponibilité',
    guidesTitle: 'Apprendre LETRIXA : règles, modes et astuces',
    learnTitle: 'Apprendre à jouer : règles, modes et astuces',
    learnLead: 'Des guides pour les trois jeux : les mots croisés de Wexel, le barème de LETRIXA et les règles de lettres de LexiBlitz.',
    wexelGuides: [
      { title: 'Mots croisés gratuits avec Wexel', desc: 'Comment résoudre une grille sans définitions, avec la seule roue de lettres, et ce que sont les niveaux dorés.' },
      { title: 'Le défi du jour de Wexel', desc: 'Un mot de sept lettres, cinq essais, et le même pour tout le monde chaque jour.' },
      { title: 'La Forge, le mode roguelike', desc: 'Des manches aux coups comptés, des points par lettre et une amélioration à choisir entre chaque manche.' },
    ],
    lexiGuides: [
      { title: 'Comment jouer à LexiBlitz', desc: 'Lettres bleues dans l’ordre, lettres rouges interdites, le Vortex et la lettre dorée.' },
      { title: 'Les modes de jeu de LexiBlitz', desc: 'Campagne, Arène en temps réel, tournois, défi quotidien, salons et cartes de pouvoir.' },
      { title: 'FAQ de LexiBlitz', desc: 'Prix, langues, jouer entre amis et défi quotidien.' },
    ],
    whyTitle: 'Pensés pour ceux qui aiment les mots',
    why: [
      { title: 'De vrais dictionnaires dans chaque langue', desc: 'Chaque langue a sa propre liste de mots et sa répartition des lettres : tu joues toujours dans la langue que tu parles vraiment.' },
      { title: 'Gratuits et sans abonnement', desc: 'Les trois jeux sont gratuits. Wexel et LETRIXA n’ont pas de publicité, et le Premium de LETRIXA est un achat unique, jamais un abonnement mensuel.' },
      { title: 'Indépendants et faits en Espagne', desc: 'Wexel, LETRIXA et LexiBlitz sont conçus et développés par un développeur indépendant de Ponferrada (Espagne) et mis à jour régulièrement.' },
    ],
    faq: [
      { q: 'Qu’est-ce que Wexel ?', a: 'Un jeu de mots croisés avec une roue de lettres : tu glisses le doigt sur six ou sept lettres pour former les mots qui remplissent une petite grille. Il propose 450 niveaux en français, un défi du jour, la Forge et des duels 1 contre 1, et il se joue hors ligne.' },
      { q: 'Wexel, LETRIXA et LexiBlitz sont-ils gratuits ?', a: 'Oui. Wexel est vraiment gratuit : ni publicité, ni achats, ni abonnement. LETRIXA est gratuit sur Google Play et n’a plus de publicité ; en plus, tous ceux qui s’inscrivent avant le 31 décembre ont le Premium gratuit pour toujours. LexiBlitz se joue aussi entièrement gratuitement.' },
      { q: 'Peut-on jouer sur iPhone ou sur ordinateur ?', a: 'Pas encore. Pour l’instant, les trois jeux sont des applis Android et il n’existe pas de version iOS.' },
      { q: 'Par quel jeu commencer ?', a: 'Si tu aimes les mots croisés et jouer tranquillement, commence par Wexel. Si tu aimes chercher des mots cachés dans une grille, essaie [LETRIXA](page:letrixa). Si tu préfères les réflexes et les manches courtes, LexiBlitz. Avec les trois, tu peux défier tes amis.' },
      { q: 'Dans quelles langues peut-on jouer ?', a: 'Wexel est disponible en français, anglais (États-Unis et Royaume-Uni), espagnol, portugais (Brésil et Portugal) et italien. LETRIXA propose 12 versions linguistiques : espagnol, anglais (États-Unis et Royaume-Uni), français, allemand, italien, portugais (Brésil et Portugal), néerlandais, indonésien, turc et polonais. LexiBlitz existe en espagnol, anglais, allemand, français, italien, portugais et turc.' },
    ],
    ctaTitle: 'Choisis un jeu et commence à jouer',
    ctaDesc: 'Aucun ne t’oblige à créer un compte pour jouer. Commence par les mots croisés de Wexel, ou découvre LETRIXA et LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA : jeu pour former des mots avec des lettres, gratuit',
    description: 'Forme des mots avec des lettres sur des grilles de 4×4 à 6×6, comme des mots mêlés contre la montre. Duels 1 contre 1 avec ELO, salons entre amis, 17 bots et mot du jour.',
    eyebrow: 'Jeu de mots gratuit sur Android',
    h1: 'LETRIXA : le jeu de mots type Boggle auquel on joue entre amis',
    lead: 'Relie des lettres voisines pour former des mots avant la fin du chrono. Entraîne-toi en solo ou contre des bots, grimpe au classement ELO en duel 1 contre 1 en temps réel et entretiens ta série avec un nouveau mot de 7 lettres chaque jour.',
    stats: [
      { value: '12', label: 'langues' },
      { value: '100', label: 'succès' },
      { value: '17', label: 'bots' },
      { value: '11', label: 'ligues ELO' },
    ],
    howTitle: 'Comment jouer à LETRIXA',
    howLead: 'Les règles tiennent en trois étapes. Tu trouveras les règles complètes, le barème et des astuces dans notre [guide du jeu type Boggle](page:howToPlay).',
    howSteps: [
      { title: 'Relie des lettres', desc: 'Touche ou fais glisser ton doigt sur des lettres qui se touchent : à l’horizontale, à la verticale ou en diagonale. Chaque case ne sert qu’une fois par mot.' },
      { title: 'Forme des mots valides', desc: 'Un mot compte au moins trois lettres et doit figurer dans le dictionnaire de la langue choisie. Les mots valides s’allument en vert.' },
      { title: 'Vise les mots longs', desc: 'Un mot de 3 lettres vaut 1 point ; un mot de 8 lettres en vaut 15. Les mots longs rapportent gros : repère les préfixes et les terminaisons.' },
    ],
    modesTitle: 'Six façons de jouer',
    modesLead: 'En solo, contre des bots, contre la montre ou contre de vraies personnes. À toi de choisir.',
    modes: [
      { tag: 'Classé · ELO', title: '1 contre 1 en temps réel', desc: 'On t’associe à un joueur de ton niveau et vous jouez en direct, manche après manche. Chaque partie fait bouger ton ELO.', guide: 'competitive' },
      { tag: 'Jusqu’à 4 joueurs (10 avec Premium)', title: 'Salons entre amis', desc: 'Crée un salon, partage le code ou le QR et jouez de 1 à 5 manches sur la même grille avec un classement en direct.', guide: 'friends' },
      { tag: '1 contre 1 asynchrone', title: 'Duels', desc: 'Défie un ami avec un lien. Vous jouez la même grille quand vous voulez, et le meilleur score l’emporte.', guide: 'friends' },
      { tag: '17 adversaires', title: 'Mode bots', desc: 'Affronte 17 bots à la personnalité bien à eux, de facile à expert, et décroche jusqu’à trois étoiles contre chacun.', guide: 'offline' },
      { tag: 'Un mot par jour', title: 'Défi quotidien', desc: 'Trouve le mot caché de 7 lettres en cinq essais. C’est le même mot pour tous les joueurs de ta langue.', guide: 'daily' },
      { tag: 'Entraînement', title: 'Mode solo', desc: 'Modes Classique, Infini et Explorateur sur des grilles 4×4, 5×5 et 6×6, à ton rythme.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Tout ce qui entoure le jeu',
    features: [
      { title: 'Classement mondial et par langue', desc: 'Grimpe d’Initié à Légende à travers 11 ligues. Les saisons durent trois mois et le top 3 de chaque langue gagne un badge.' },
      { title: 'Liste d’amis', desc: 'Ajoute des amis avec un lien, consulte leur ELO et défie-les en duel quand tu veux.' },
      { title: 'Ligues privées', desc: 'Un joueur Premium crée la ligue et tes amis la rejoignent avec un code de 6 caractères, même en version gratuite.' },
      { title: '100 succès et 15 niveaux', desc: 'Débloque des succès pour les mots, les séries, les duels et les bots, et monte de niveau en trouvant toujours plus de mots.' },
      { title: 'Pas d’inscription obligatoire', desc: 'Commence à jouer tout de suite. Un compte n’est nécessaire que pour acheter Premium et synchroniser ta progression.' },
      { title: 'Toucher ou glisser', desc: 'Choisis ta façon de sélectionner les lettres, avec effets sonores, vibrations et un bouton d’indice quand tu bloques.' },
    ],
    premiumTitle: 'Premium : un seul paiement, sans abonnement',
    premiumDesc: 'LETRIXA est gratuit et sans publicité. Pour aller plus loin, Premium est un paiement unique de 4,99 € valable cinq ans. Ceux qui le rejoignent avant le 31 décembre l’ont gratuitement à vie.',
    premiumPoints: ['Multijoueur illimité (gratuit : 15 parties par jour)', 'Salons jusqu’à 10 joueurs', 'Création de ligues privées', 'Bots exclusifs', 'Progression sauvegardée dans le cloud'],
    languagesTitle: 'Joue dans 12 versions linguistiques',
    languagesDesc: 'Chaque version a son propre dictionnaire et sa distribution de lettres : les grilles sont naturelles dans chaque langue. Les classements sont eux aussi séparés par langue.',
    faq: [
      { q: 'LETRIXA est-il gratuit ?', a: 'Oui. LETRIXA se télécharge et se joue gratuitement, sans publicité. Premium est un paiement unique facultatif qui débloque des bonus pendant cinq ans, mais ceux qui le rejoignent avant le 31 décembre l’ont gratuitement à vie.' },
      { q: 'Faut-il créer un compte ?', a: 'Non. Tu peux jouer immédiatement. Un compte n’est utile que pour acheter Premium et garder ta progression d’un appareil à l’autre.' },
      { q: 'LETRIXA fonctionne-t-il sans internet ?', a: 'L’entraînement, le mode bots et le défi quotidien se jouent hors connexion. Le 1 contre 1, les salons, les duels et les classements nécessitent internet. Plus de détails dans notre guide du [jeu de mots sans internet](page:offline).' },
      { q: 'Existe-t-il une version iPhone ?', a: 'Pas encore. Pour l’instant, LETRIXA est disponible uniquement sur Android, via Google Play.' },
      { q: 'Comment les points sont-ils calculés ?', a: 'Chaque mot rapporte des points selon sa longueur : 3 lettres = 1 point, 4 = 3, 5 = 5, 6 = 7, 7 = 10 et 8 ou plus = 15.' },
      { q: 'LETRIXA, c’est la même chose que Boggle ?', a: 'Non. LETRIXA est un jeu original inspiré du format classique de la grille de lettres, avec multijoueur en ligne, classement ELO et dictionnaires dans 12 versions linguistiques. Il n’est pas lié à Boggle ni à Hasbro.' },
    ],
    ctaTitle: 'Prêt à trouver des mots ?',
    ctaDesc: 'Télécharge LETRIXA gratuitement sur Android et défie tes amis dès aujourd’hui.',
  },

  guides: {
    howToPlay: {
      title: 'Jeu type Boggle en ligne : règles et astuces | LETRIXA',
      description: 'Comment jouer à un jeu type Boggle en ligne : règles, points, grilles de 4×4 à 6×6 et astuces pour trouver plus de mots. Gratuit et entre amis avec LETRIXA.',
      crumb: 'Règles et astuces',
      card: { title: 'Comment jouer à un jeu type Boggle', desc: 'Règles, barème des points, tailles de grille et astuces pour trouver plus de mots.' },
      eyebrow: 'Règles · points · astuces',
      h1: 'Comment jouer à un jeu type Boggle en ligne',
      lead: 'Si tu as déjà joué au classique des dés à lettres, tu connais le principe : trouver un maximum de mots dans une grille de lettres avant la fin du temps. Voici comment ça marche dans LETRIXA, avec des adversaires en ligne et des dictionnaires dans 12 versions linguistiques.',
      sections: [
        {
          id: 'principe',
          h2: 'Qu’est-ce qu’un jeu type Boggle ?',
          body: [
            'C’est un mots mêlés avec une astuce : les mots ne sont pas cachés en ligne droite. C’est toi qui les construis en reliant des lettres qui se touchent sur une grille carrée. Plus tu trouves de mots, et plus ils sont longs, plus tu marques de points.',
            'LETRIXA transpose ce format sur ton téléphone. Pas de dés à secouer, pas de sablier, pas de débat pour savoir si un mot compte : le jeu vérifie chaque mot dans le dictionnaire instantanément.',
          ],
        },
        {
          id: 'regles',
          h2: 'Les règles',
          body: ['Toutes les grilles suivent les mêmes règles simples :'],
          list: [
            'Relie des lettres voisines : à l’horizontale, à la verticale ou en **diagonale**.',
            'Chaque case ne s’utilise **qu’une seule fois** dans un même mot.',
            'Les mots doivent compter **au moins 3 lettres**.',
            'Seuls les mots du dictionnaire de la langue choisie sont acceptés.',
            'Touche les lettres une à une ou fais glisser ton doigt dessus, comme tu préfères.',
          ],
        },
        {
          id: 'points',
          h2: 'Le barème : pourquoi les mots longs comptent',
          body: ['Les points augmentent bien plus vite que la longueur : un seul mot long peut valoir plus que plusieurs mots courts.'],
          table: {
            head: ['Longueur du mot', 'Points'],
            rows: [['3 lettres', '1'], ['4 lettres', '3'], ['5 lettres', '5'], ['6 lettres', '7'], ['7 lettres', '10'], ['8 lettres ou plus', '15']],
          },
        },
        {
          id: 'grilles',
          h2: 'Tailles de grille et modes d’entraînement',
          body: [
            'En solo, tu choisis une grille 4×4, 5×5 ou 6×6. En mode Classique, le temps dépend de la taille : 1 minute en 4×4, 1 minute 30 en 5×5 et 2 minutes en 6×6. Les grandes grilles cachent plus de mots, et des mots plus longs.',
          ],
          list: [
            '**Classique** : temps limité et mots bonus.',
            '**Infini** : sans chrono, et tu changes de grille quand tu veux.',
            '**Explorateur** : essaie de trouver tous les mots possibles de la grille.',
          ],
        },
        {
          id: 'differences',
          h2: 'Qu’est-ce qui change par rapport au jeu de société ?',
          body: ['Le principe reste le même, mais jouer en ligne permet ce qu’une boîte en carton ne peut pas faire :'],
          list: [
            'Des duels 1 contre 1 en temps réel contre des joueurs de ton niveau, avec un [classement ELO](page:competitive).',
            'Des salons privés et des duels par lien pour [jouer entre amis](page:friends), où qu’ils soient.',
            'Un [défi du mot du jour](page:daily) avec série et classement de saison.',
            '17 bots pour t’entraîner, même [sans connexion internet](page:offline).',
            'Des dictionnaires dans 12 versions linguistiques.',
          ],
        },
        {
          id: 'astuces',
          h2: 'Astuces pour trouver plus de mots',
          list: [
            'Repère les débuts et fins de mots fréquents en français — RE-, DÉ-, -ER, -AGE, -MENT, -TION — et construis autour.',
            'N’oublie pas les diagonales : ce sont les liaisons qui échappent le plus souvent.',
            'Quand tu trouves un mot court, essaie de l’allonger. Un mot de 4 lettres peut en cacher un de 6.',
            'Les voyelles sont les ponts de la grille : si tu bloques, pars d’elles.',
            'Utilise le bouton d’indice quand tu ne vois plus rien : il te montre un mot présent sur la grille.',
          ],
        },
      ],
      faq: [
        { q: 'Les mots en diagonale comptent-ils ?', a: 'Oui. Les lettres qui se touchent par un coin sont aussi voisines, donc les liaisons en diagonale sont valides.' },
        { q: 'Peut-on utiliser deux fois la même lettre dans un mot ?', a: 'Seulement si cette lettre apparaît dans deux cases différentes. Une même case ne peut pas resservir dans le même mot.' },
        { q: 'Est-ce gratuit ?', a: 'Oui, LETRIXA est gratuit sur Android. [Découvre tout ce que propose LETRIXA](page:letrixa).' },
      ],
      note: 'Boggle est une marque déposée de Hasbro. LETRIXA est un jeu indépendant, sans lien avec Hasbro et non approuvé par Hasbro.',
    },

    friends: {
      title: 'Jeu de mots entre amis en ligne et multijoueur | LETRIXA',
      description: 'Un jeu de mots multijoueur pour jouer entre amis : salons privés avec code ou QR, duels par lien, liste d’amis et ligues privées. Gratuit sur Android.',
      crumb: 'Jouer entre amis',
      card: { title: 'Jouer à un jeu de mots entre amis', desc: 'Salons privés, duels par lien, liste d’amis et ligues privées.' },
      eyebrow: 'Multijoueur · salons · duels',
      h1: 'Un jeu de mots multijoueur pour jouer entre amis',
      lead: 'Que vous soyez sur le même canapé ou dans des pays différents, LETRIXA propose trois façons de jouer avec les gens que tu connais : des salons en direct, des duels que chacun joue quand il peut et des ligues privées.',
      sections: [
        {
          id: 'salons',
          h2: 'Des salons en direct avec code ou QR',
          body: [
            'Crée un salon, choisis le nombre de manches (de 1 à 5) et partage le code. Si tes amis sont à côté de toi, il leur suffit de scanner le QR affiché sur ton écran.',
            'Tout le monde joue la même grille en même temps et le classement se met à jour en direct. Les salons créés par un joueur gratuit accueillent jusqu’à 4 personnes ; avec Premium, jusqu’à 10.',
          ],
        },
        {
          id: 'duels',
          h2: 'Les duels : jouez quand ça vous arrange',
          body: [
            'Impossible de jouer au même moment ? Envoie un duel. Tu partages un lien ou un code, chacun joue la même grille quand il peut et le meilleur score gagne.',
            'Un duel reste ouvert jusqu’à une semaine, et les duels rapportent aussi des points de saison.',
          ],
        },
        {
          id: 'amis',
          h2: 'Ta liste d’amis',
          body: [
            'Invite tes amis avec un lien : dès qu’ils l’ouvrent et acceptent, vous apparaissez dans la liste de l’autre. De là, tu vois leur ELO, tu consultes le classement entre amis et tu les défies en duel.',
          ],
        },
        {
          id: 'ligues',
          h2: 'Des ligues privées pour ton groupe',
          body: [
            'Pour les groupes qui jouent souvent, une ligue privée ajoute un classement rien qu’à vous pendant 7, 14 ou 30 jours. Un joueur Premium la crée et partage un code de 6 caractères ; tout le monde peut la rejoindre, même en version gratuite.',
          ],
        },
        {
          id: 'commencer',
          h2: 'Comment commencer à jouer entre amis',
          ordered: true,
          list: [
            'Installe LETRIXA sur ton téléphone Android. C’est gratuit.',
            'Va dans le multijoueur et crée un salon, ou lance un duel.',
            'Envoie le code, le QR ou le lien à tes amis.',
            'Jouez la même grille et comparez vos scores.',
          ],
        },
      ],
      faq: [
        { q: 'Mes amis ont-ils besoin de l’appli ?', a: 'Oui, tout le monde joue dans l’appli LETRIXA pour Android. Si un ami ouvre ton lien d’invitation sans l’avoir installée, il est redirigé vers Google Play pour la télécharger.' },
        { q: 'Peut-on jouer dans des langues différentes ?', a: 'Chaque salon se joue dans sa propre langue. Si ton appli est réglée sur une autre, LETRIXA te prévient avant d’entrer et la partie utilise la langue du salon.' },
        { q: 'Le nombre de parties est-il limité ?', a: 'Les joueurs gratuits peuvent faire 15 parties multijoueur par jour. Premium supprime la limite. Envie de plus de compétition ? Essaie les [duels 1 contre 1 classés](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Jeu de mots compétitif : duels 1 contre 1 avec ELO | LETRIXA',
      description: 'Des parties de mots en 1 contre 1 et en temps réel : matchmaking par ELO, 11 ligues d’Initié à Légende, saisons de trois mois et classement par langue.',
      crumb: '1 contre 1 et ELO',
      card: { title: 'Duels de mots 1 contre 1 classés avec ELO', desc: 'Matchmaking, cote ELO, 11 ligues et saisons.' },
      eyebrow: 'Classé · temps réel',
      h1: 'Un jeu de mots compétitif : le 1 contre 1 en ligne avec ELO',
      lead: 'Envie de plus que des parties décontractées ? Dans le mode classé de LETRIXA, tu affrontes de vraies personnes de ton niveau, chaque partie compte et ta cote décide de la ligue dans laquelle tu joues.',
      sections: [
        {
          id: 'matchmaking',
          h2: 'Matchmaking 1 contre 1 en temps réel',
          body: [
            'Choisis le format de la partie et LETRIXA t’associe à un joueur de niveau proche qui cherche la même chose. Vous jouez la même grille en direct, manche après manche, avec les deux scores à l’écran, et tu peux envoyer une réaction à ton adversaire.',
          ],
        },
        {
          id: 'elo',
          h2: 'Comment fonctionne la cote ELO',
          body: [
            'Tout le monde commence à 1000 ELO. Battre un joueur plus fort rapporte plus de points que battre un joueur plus faible, et perdre contre un adversaire moins bien classé coûte plus cher. Le nombre de manches de la partie influe aussi sur l’évolution de ta cote.',
            'Seules les parties multijoueur modifient ton ELO. Si tu perds la connexion à la fin d’une partie, le résultat est enregistré dès que tu te reconnectes.',
          ],
        },
        {
          id: 'ligues',
          h2: '11 ligues, d’Initié à Légende',
          body: ['Ton ELO te place dans l’une de ces onze ligues, de la plus basse à la plus haute :'],
          ordered: true,
          list: ['Initié', 'Apprenti', 'Bronze', 'Argent', 'Or', 'Saphir', 'Rubis', 'Diamant', 'Maître', 'Grand Maître', 'Légende'],
        },
        {
          id: 'saisons',
          h2: 'Des saisons de trois mois et des badges',
          body: [
            'Les classements fonctionnent par saisons de trois mois. À la fin d’une saison, les trois meilleurs joueurs de chaque langue gagnent un badge exclusif.',
          ],
        },
        {
          id: 'classements',
          h2: 'Classement mondial et par langue',
          body: [
            'Il existe un classement mondial et un classement par langue : tu te mesures à des joueurs qui utilisent le même dictionnaire que toi. Le [défi quotidien](page:daily) a lui aussi son classement de saison.',
          ],
        },
        {
          id: 'bots',
          h2: 'Échauffe-toi contre les bots',
          body: [
            'Avant une partie classée, affûte tes réflexes contre 17 bots à la personnalité propre, de facile à expert. Les parties contre les bots ne modifient pas ton ELO, mais elles rapportent des points de saison, et tu peux y jouer [sans internet](page:offline).',
          ],
        },
      ],
      faq: [
        { q: 'Le 1 contre 1 est-il gratuit ?', a: 'Oui. Les joueurs gratuits peuvent faire 15 parties multijoueur par jour ; avec Premium, c’est illimité.' },
        { q: 'Vais-je affronter quelqu’un de mon niveau ?', a: 'Le matchmaking donne la priorité aux joueurs d’ELO proche qui ont choisi le même format.' },
        { q: 'Puis-je aussi jouer avec des gens que je connais ?', a: 'Bien sûr. Les salons privés et les duels ne passent pas par le matchmaking : découvre comment [jouer entre amis](page:friends).' },
      ],
    },

    daily: {
      title: 'Mot du jour en 7 lettres, un défi façon Wordle | LETRIXA',
      description: 'Devine le mot du jour de 7 lettres en cinq essais, façon Wordle. Le même pour tous dans ta langue, avec série quotidienne et classement de saison. Gratuit.',
      crumb: 'Défi quotidien',
      card: { title: 'Le défi du mot du jour', desc: 'Un mot de 7 lettres par jour, cinq essais et un classement de saison.' },
      eyebrow: 'Un mot par jour',
      h1: 'Mot du jour : devine le mot de 7 lettres, façon Wordle',
      lead: 'Chaque jour, LETRIXA cache un mot de 7 lettres. Tu as cinq essais pour le trouver, et plus tu es rapide, plus tu gagnes de points. Ça prend quelques minutes, et c’est le même mot pour tous les joueurs de ta langue.',
      sections: [
        {
          id: 'fonctionnement',
          h2: 'Comment fonctionne le défi quotidien',
          body: [
            'Forme un mot de 7 lettres et valide-le. Après chaque essai, les lettres t’indiquent si elles sont bien placées ou présentes dans le mot mais ailleurs : chaque tentative te rapproche de la solution. Tu as cinq essais.',
            'Le mot change à minuit et il est identique pour tous ceux qui jouent dans ta langue, ce qui permet de comparer facilement tes résultats avec tes amis.',
          ],
        },
        {
          id: 'points',
          h2: 'Comment les points sont calculés',
          body: [
            'Ton score dépend de l’essai auquel tu trouves le mot, plus un bonus de temps de 35 points maximum qui baisse de 7 chaque minute et disparaît au bout de cinq minutes. Le maximum est de 135 points.',
          ],
          table: {
            head: ['Trouvé au…', 'Points de base'],
            rows: [['1er essai', '100'], ['2e essai', '80'], ['3e essai', '60'], ['4e essai', '40'], ['5e essai', '20']],
          },
        },
        {
          id: 'serie',
          h2: 'Séries et rappels',
          body: [
            'Joue chaque jour pour allonger ta série. Des succès récompensent les séries de 3 à 180 jours, et tu peux programmer un rappel quotidien pour ne jamais rater un mot.',
          ],
        },
        {
          id: 'classement',
          h2: 'Un classement de saison pour le défi',
          body: [
            'Les points du défi quotidien s’additionnent tout au long de la saison. À la fin, les trois meilleurs joueurs de chaque langue reçoivent un badge : la régularité compte plus qu’un jour de chance. Les saisons fonctionnent comme dans le [1 contre 1 classé](page:competitive).',
          ],
        },
        {
          id: 'partager',
          h2: 'Partage ton résultat sans rien dévoiler',
          body: [
            'À la fin, tu peux partager une grille de carrés de couleur qui montre combien d’essais il t’a fallu, sans révéler le mot.',
          ],
        },
        {
          id: 'mots',
          h2: 'Des mots choisis avec soin',
          body: [
            'Les mots du défi viennent de listes vérifiées pour chaque langue, pas d’entrées tirées au hasard dans le dictionnaire : pas d’abréviations obscures. Ils suivent un ordre fixe, si bien qu’aucun mot ne revient avant des années.',
          ],
        },
      ],
      faq: [
        { q: 'À quelle heure le mot change-t-il ?', a: 'À minuit, selon la date de ton téléphone.' },
        { q: 'Peut-on jouer au défi quotidien sans internet ?', a: 'Oui. Les listes de mots sont intégrées à l’appli, donc le défi fonctionne hors connexion. Découvre à quoi d’autre tu peux [jouer sans internet](page:offline).' },
        { q: 'Peut-on rejouer le défi du jour ?', a: 'Non. Chaque défi quotidien ne se joue qu’une fois, pour que tout le monde soit à égalité.' },
      ],
      note: 'Wordle est une marque déposée de The New York Times Company. LETRIXA est un jeu indépendant, sans lien avec elle et non approuvé par elle.',
    },

    offline: {
      title: 'Jeu de mots sans internet : joue hors connexion | LETRIXA',
      description: 'Un jeu de mots pour jouer sans internet : entraînement sur grilles de 4×4 à 6×6, 17 bots de facile à expert et défi quotidien. Gratuit sur Android.',
      crumb: 'Jouer sans internet',
      card: { title: 'Jouer à un jeu de mots sans internet', desc: 'Modes d’entraînement, 17 bots et défi quotidien hors connexion.' },
      eyebrow: 'Solo · hors connexion',
      h1: 'Un jeu de mots sans internet pour quand il n’y a pas de réseau',
      lead: 'En avion, dans le métro ou simplement pour économiser tes données : les dictionnaires de LETRIXA sont intégrés à l’appli, tu peux donc continuer à trouver des mots sans connexion internet.',
      sections: [
        {
          id: 'hors-connexion',
          h2: 'Ce que tu peux jouer hors connexion',
          body: ['Tout ce qui ne fait pas intervenir d’autres joueurs fonctionne sans internet :'],
          list: [
            'L’**entraînement en solo**, en mode Classique, Infini ou Explorateur.',
            'Le **mode bots**, contre 17 adversaires.',
            'Le **[défi quotidien](page:daily)**, avec son mot de 7 lettres.',
          ],
        },
        {
          id: 'entrainement',
          h2: 'Entraîne-toi à ton rythme',
          body: [
            'Choisis une grille 4×4, 5×5 ou 6×6 et un mode. Classique ajoute un chrono et des mots bonus ; Infini n’a pas de limite de temps et te laisse changer de grille librement ; Explorateur te met au défi de trouver tous les mots de la grille.',
            'C’est le meilleur moyen d’apprendre les combinaisons de lettres fréquentes avant d’affronter de vrais joueurs. Les règles sont détaillées dans notre [guide du jeu type Boggle](page:howToPlay).',
          ],
        },
        {
          id: 'bots',
          h2: '17 bots à la personnalité propre',
          body: [
            'Les bots couvrent quatre niveaux de difficulté, de facile à expert. Bats-les pour décrocher jusqu’à trois étoiles contre chacun, monter de niveau et débloquer des succès. Certains bots sont réservés aux joueurs Premium.',
          ],
        },
        {
          id: 'en-ligne',
          h2: 'Ce qui nécessite une connexion',
          body: [
            'Tout ce qui implique d’autres joueurs demande internet : le 1 contre 1 en temps réel, les salons, les duels, les amis et les classements. Une fois reconnecté, tu peux enchaîner avec une [partie entre amis](page:friends) ou un [1 contre 1 classé](page:competitive).',
          ],
        },
        {
          id: 'conseils',
          h2: 'Tirer le meilleur du jeu hors connexion',
          list: [
            'Utilise le mode Explorateur pour voir les mots qui t’ont échappé sur chaque grille.',
            'Entraîne-toi sur des grilles 6×6 pour repérer les mots longs, qui valent jusqu’à 15 points.',
            'Retourne affronter les bots battus avec une seule étoile et vise les trois.',
          ],
        },
      ],
      faq: [
        { q: 'Faut-il télécharger quelque chose en plus ?', a: 'Non. Les dictionnaires sont inclus dans l’appli dès l’installation.' },
        { q: 'Ma progression est-elle sauvegardée hors connexion ?', a: 'Oui. Tes statistiques et tes succès sont enregistrés sur ton téléphone. Avec Premium, ils sont aussi sauvegardés dans le cloud.' },
        { q: 'Le jeu hors connexion est-il gratuit ?', a: 'Oui. L’entraînement, les bots et le défi quotidien sont gratuits ; seuls certains bots exclusifs demandent Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Mots croisés gratuits, roue de lettres, anagrammes | Wexel',
      description: 'Mots croisés avec une roue de lettres, anagrammes, mots mêlés et mot du jour : quel jeu de mots gratuit choisir sur Android, sans publicité et sans internet.',
      crumb: 'Mots croisés et roue de lettres',
      card: { title: 'Mots croisés, roue de lettres et anagrammes', desc: 'Quel jeu choisir si tu aimes les mots croisés, les mots mêlés, les anagrammes ou le mot du jour.' },
      eyebrow: 'Jeux de mots gratuits',
      h1: 'Mots croisés, roue de lettres et autres jeux de mots gratuits',
      lead: 'Si tu aimes les mots croisés, les mots mêlés ou deviner le mot du jour, voici quel jeu correspond à chaque envie. Tous sont gratuits sur Android, et Wexel et LETRIXA se jouent sans internet.',
      sections: [
        {
          id: 'mots-croises',
          h2: 'Des mots croisés gratuits avec une roue de lettres',
          body: [
            'Dans [Wexel](wexel:crosswords), chaque niveau est une petite grille de cinq à huit mots qui se croisent. Pas de définitions : l’indice, c’est une roue de six ou sept lettres, et tous les mots de la grille se forment avec elles. Glisse le doigt de lettre en lettre et, si le mot est dans la grille, il se remplit.',
            'Il y a **450 grilles** en français réparties dans 45 mondes, sans chrono et sans publicité. Un niveau sur dix est doré, et les mots que la grille ne demande pas comptent en bonus.',
          ],
        },
        {
          id: 'roue-de-lettres',
          h2: 'Les jeux de roue de lettres : plus que des mots croisés',
          body: [
            'La [roue de lettres](wexel:wheel) ne s’arrête pas là. Wexel propose aussi **la roue qui grandit**, qui commence avec quatre lettres et en gagne une chaque fois que tu trouves tous ses mots, et [la Forge](wexel:forge), une roue roguelike où tu choisis les lettres à ajouter et où chaque mot rapporte des points selon ses lettres.',
            'Et pour te mesurer aux autres, les duels de Wexel mettent deux joueurs sur la même grille : chaque mot appartient à celui qui le forme en premier.',
          ],
        },
        {
          id: 'mots-meles',
          h2: 'Si tu aimes les mots mêlés : cherche des mots dans une grille',
          body: [
            'Dans des mots mêlés, les mots se cachent en ligne droite. Dans [LETRIXA](page:letrixa), la grille va de 4×4 à 6×6 et les mots se forment en reliant des lettres voisines dans toutes les directions, diagonales et virages compris : il y en a toujours plus qu’on ne croit. C’est un [jeu type Boggle](page:howToPlay), contre la montre et contre d’autres joueurs.',
          ],
        },
        {
          id: 'anagrammes',
          h2: 'Anagrammes : former des mots avec des lettres',
          body: [
            'Si tu aimes tirer tous les mots possibles d’une poignée de lettres, les deux jeux sont faits pour toi. Dans Wexel, chaque roue cache plusieurs mots à la fois : TROUVER donne RUE, VERT ou ROUTE. Dans LETRIXA, les mots longs valent bien plus que les courts, alors cherche les préfixes et les terminaisons.',
            'Et si tu sèches sur quelques lettres, l’outil de Wexel pour [trouver des mots avec des lettres](wexel:finder) te donne tous ceux qu’elles forment, de 3 à 7 lettres, jokers compris.',
          ],
        },
        {
          id: 'mot-du-jour',
          h2: 'Le mot du jour en 7 lettres, façon Wordle',
          body: [
            'Les deux ont un défi quotidien sur la même idée : un mot de sept lettres et cinq essais, avec des indices de couleur qui te disent quelles lettres sont bien placées. Dans [LETRIXA](page:daily), c’est le même mot pour tous les joueurs de ta langue et il compte pour un classement de saison ; dans [Wexel](wexel:daily), tu le cherches sur une roue de douze lettres.',
            'Tu ne l’as pas trouvé ? Chaque matin, Wexel publie la réponse du défi d’hier dans son [mot du jour](wexel:blog), avec sa définition et des phrases d’exemple.',
          ],
        },
        {
          id: 'lequel-choisir',
          h2: 'Quel jeu choisir ?',
          table: {
            head: ['Si tu aimes…', 'Essaie'],
            rows: [
              ['Les mots croisés', 'Wexel'],
              ['Les roues de lettres et les anagrammes', 'Wexel'],
              ['Les mots mêlés et chercher des mots', 'LETRIXA'],
              ['Les duels 1 contre 1 en temps réel', 'LETRIXA'],
              ['Le mot du jour', 'Wexel et LETRIXA'],
              ['Les parties rapides, au réflexe', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'Ce sont des mots croisés avec définitions ?', a: 'Non. Dans Wexel, le seul indice est la roue de lettres : tous les mots de la grille se forment avec elles. C’est pour ça qu’un niveau se joue en deux minutes et qu’il n’y a pas besoin de connaître des synonymes obscurs.' },
        { q: 'Sont-ils gratuits et sans publicité ?', a: 'Oui. Wexel n’a ni publicité ni achats, et LETRIXA n’a plus de publicité. Les deux se téléchargent gratuitement sur Google Play.' },
        { q: 'Peut-on jouer sans internet ?', a: 'Oui. Les mots croisés et le défi du jour de Wexel, ainsi que le mode solo, les bots et le défi du jour de LETRIXA, fonctionnent hors ligne. Découvre ce que tu peux [jouer sans internet](page:offline).' },
        { q: 'Dans quelles langues sont-ils disponibles ?', a: 'Wexel existe en français, anglais, espagnol, portugais et italien. LETRIXA propose 12 versions linguistiques, dont l’allemand, le néerlandais, l’indonésien, le turc et le polonais.' },
      ],
      note: 'Boggle est une marque déposée de Hasbro et Wordle, de The New York Times Company. Wexel et LETRIXA sont des jeux indépendants, sans lien avec elles.',
    },
  },
}
