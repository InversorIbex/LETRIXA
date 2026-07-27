import type { Translations } from '../types'

export const fr: Translations = {
  seo: {
    title: 'LETRIXA — Jeux de mots gratuits en ligne, sans publicité',
    description: 'Jeux de mots gratuits en français : relie les lettres pour former des mots, multijoueur en ligne entre amis, duels 1v1, défi quotidien et ligues. Sans pub en premium.',
    keywords: 'jeux de mots gratuits, jeu de mots gratuit, jeux de mots gratuits en ligne, jeux de mots gratuits sans publicité, jeu de lettres gratuit, jeux de mots en français, jeux de mots gratuits à télécharger, jeu de mots multijoueur, mots mêlés, boggle',
  },
  daily: {
    nameLabel: 'Ton nom',
    nameHint: 'Enregistré uniquement sur cet appareil.',
    navCta: 'Joue au défi quotidien web',
    loading: 'Chargement du plateau…',
    timeLabel: 'Temps',
    pointsLabel: 'Points',
    wordsLabel: 'Mots',
    tap: 'Toucher',
    drag: 'Glisser',
    sound: 'Son',
    muted: 'Muet',
    themeLight: 'Mode clair',
    themeDark: 'Mode sombre',
    home: '← Accueil',
    hiddenLabel: 'Mot caché · 7 lettres',
    hiddenBonusNow: 'bonus actuel {b}',
    hiddenNextIn: 'Une autre lettre dans {s}s (le bonus tombera à {b}).',
    hiddenNoMore: 'Plus aucune lettre à dévoiler.',
    submit: 'Valider',
    clear: 'Effacer',
    finishNow: 'Terminer maintenant',
    restart: 'Réinitialiser (prototype)',
    msgMin3: '3 lettres minimum.',
    msgAlready: 'Tu avais déjà {w}.',
    msgNotInDict: '{w} n\'est pas dans le dictionnaire.',
    msgHidden: 'Le mot caché ! +{p} et +{b} de bonus.',
    msgSevenNotHidden: '{w} : 7 lettres, mais ce n’est pas le mot caché. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Touche des lettres contiguës puis Valider (ou retouche la dernière).',
    helpDrag: 'Glisse sur des lettres contiguës et relâche.',
    foundTitle: 'Trouvés · {n} sur {total}',
    foundNone: 'Aucun pour l’instant.',
    endSummary: '{n} mots sur {total} · maximum possible {max}',
    endHiddenYes: 'mot caché trouvé',
    endHiddenNo: 'tu n’as pas trouvé {w}',
    endMissed: 'Les meilleurs que tu as manqués',
    endPitch: 'Dans l’app : 1v1 en temps réel, plateaux 4×4 à 6×6, série quotidienne, ELO et ligues privées.',
    boardTitle: 'Classement du jour',
    boardPlayer: 'Joueur',
    boardPoints: 'Pts',
    boardYou: 'Toi',
    boardSample: 'Données d’exemple : le vrai classement nécessite un serveur.',
  },
  nav: { privacy: 'Confidentialité', terms: 'Conditions', download: 'Télécharger' },
  footer: { privacy: 'Politique de confidentialité', terms: 'Conditions', contact: 'Contact' },
  hero: {
    badge: 'Disponible sur Google Play',
    titleLine1: 'Jeux de mots gratuits.',
    titleLine2: 'Joue avec tes amis.',
    desc: 'Le jeu de lettres façon Boggle où tu relies les lettres pour former des mots : multijoueur en ligne en temps réel, duels 1v1, mode contre des bots, défi quotidien et ligues privées. 12 langues, 100 succès, classement mondial.',
    ctaSecondary: 'En savoir plus',
    scrollCue: 'Faites défiler',
  },
  playStore: { label: 'DISPONIBLE SUR', googlePlay: 'Google Play' },
  stats: { languages: 'langues', achievements: 'succès', levels: 'niveaux', words: 'mots' },
  modes: {
    kicker: 'Modes de jeu',
    titleStart: 'Six façons ',
    titleHighlight: 'de jouer',
    lead: 'En solo, contre des bots, contre la montre ou contre tes amis. À toi de choisir comment rivaliser.',
    list: [
      {
        tag: 'Contre des inconnus · ELO',
        title: '1 vs 1 en temps réel',
        desc: 'On te met tout de suite face à un adversaire de ton niveau, en direct. Chaque partie fait monter ou baisser ton ELO et ton rang.',
        features: ['Matchmaking par ELO', 'Partie en direct', 'Du Bronze à la Légende'],
      },
      {
        tag: "Jusqu'à 8 joueurs",
        title: 'Multijoueur',
        desc: 'Crée un salon avec un code QR. Partage-le avec tes amis et affronte-les en 5 manches avec un plateau partagé et un classement en direct.',
        features: ['Salons privés avec QR', '5 manches synchronisées', 'Classement en temps réel'],
      },
      {
        tag: 'Défi asynchrone 1v1',
        title: 'Duel',
        desc: 'Défie un ami : partage un lien, jouez le même plateau quand vous voulez et les scores sont comparés.',
        features: ['Partage par lien', 'Même plateau', "Jusqu'à 6 jours pour répondre"],
      },
      {
        tag: '17 rivaux · 4 niveaux',
        title: 'Mode Bot',
        desc: 'Joue en solo contre 17 adversaires à la personnalité propre, de Facile à Expert. Monte de niveau (1 à 100) en gagnant des points contre chaque bot.',
        features: ['De Facile à Expert', 'Progression par niveau', 'Étoiles et succès'],
      },
      {
        tag: 'Un mot par jour',
        title: 'Défi quotidien',
        desc: 'Un mot caché de 7 lettres. 5 essais pour le trouver. Garde ta série quotidienne et partage ton résultat.',
        features: ['Même défi mondial', 'Série quotidienne', 'Partager le résultat'],
      },
      {
        tag: 'Entraîne-toi en solo',
        title: 'Mode solo',
        desc: 'Plateaux de 4×4, 5×5 et 6×6 en mode classique, infini ou explorateur. À ton rythme, améliore tes stats.',
        features: ['3 modes · 3 tailles', 'Sans pression du temps', 'Indices et mots bonus'],
      },
    ],
  },
  showcase: {
    badge: 'Conçu pour le mobile',
    titleStart: 'Design moderne, ',
    titleHighlight: 'commandes intuitives',
    desc: 'Glisse pour relier les lettres ou tape-les une à une. Mascotte personnalisée, effets sonores, retours haptiques, animations soignées. Une expérience peaufinée qui respecte ton temps.',
    items: [
      'Temps de chargement ultra rapides',
      'Sans connexion obligatoire — commence aussitôt',
      'Paiement unique premium optionnel (pas un abonnement)',
    ],
  },
  features: {
    kicker: 'Fonctionnalités',
    titleLine1: "Tout ce qu'il te faut",
    titleLine2: 'et rien de superflu',
    lead: 'Sans chichi. Sans triche. Juste des mots, de la compétition et du plaisir.',
    list: [
      { title: 'Classement mondial', desc: 'Chaque partie fait bouger ton ELO. Grimpe les rangs, du Bronze à la Légende, au fil des saisons.' },
      { title: 'Amis', desc: 'Ajoute des amis, vois leur ELO et défie-les quand tu veux.' },
      { title: 'Ligues privées', desc: 'Crée ta ligue (premium) de 7, 14 ou 30 jours. Partage le code avec ton groupe.' },
      { title: '12 langues', desc: 'Espagnol, anglais (US/UK), français, allemand, italien, portugais (BR/PT), néerlandais, indonésien, turc et polonais. Vrais dictionnaires.' },
      { title: '100 succès · 15 niv.', desc: 'Un système de progression qui récompense chaque mot trouvé.' },
      { title: 'Pas de connexion forcée', desc: "Commence à jouer aussitôt. Crée un compte seulement si tu veux synchroniser." },
      { title: 'Premium en paiement unique', desc: "Pas un abonnement. Un seul paiement supprime les pubs et débloque les ligues privées." },
    ],
  },
  premium: {
    badge: 'Paiement unique · Pas un abonnement',
    titleLine1: 'Sans publicité.',
    titleLine2: 'Crée tes propres ligues.',
    desc: 'Un seul paiement supprime les publicités pour toujours et débloque la création de ligues privées de 7, 14 ou 30 jours pour défier ton groupe d’amis.',
  },
  faq: {
    kicker: 'Questions',
    title: 'Questions fréquentes',
    lead: "Si tu en as d'autres, écris-nous.",
    items: [
      { q: 'Est-ce gratuit ?', a: "Oui. L'app est gratuite avec des publicités. Le plan premium est un paiement unique (pas un abonnement) et supprime les pubs + débloque les ligues privées." },
      { q: "Faut-il créer un compte ?", a: "Non. Commence à jouer aussitôt. Si tu veux synchroniser tes stats entre appareils ou grimper au classement mondial, tu peux t'inscrire." },
      { q: 'En quelles langues est-il ?', a: 'Espagnol, anglais (US et UK), français, allemand, italien, portugais (Brésil et Portugal), néerlandais, indonésien, turc et polonais. Chaque langue a son propre dictionnaire.' },
      { q: 'Fonctionne-t-il hors ligne ?', a: 'Le mode entraînement, le défi quotidien et le mode contre les bots fonctionnent hors ligne une fois le dictionnaire téléchargé. Le multijoueur en temps réel et les duels nécessitent une connexion.' },
      { q: 'Y aura-t-il une version iPhone ?', a: "Pour l'instant Android uniquement. iOS est à l'étude pour de futures versions." },
      { q: 'Comment le score est-il calculé ?', a: 'Chaque mot rapporte des points selon sa longueur : 3 lettres = 1 pt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 et 8 ou plus = 15 pts. Plus le mot est long, plus il rapporte.' },
    ],
  },
  finalCta: {
    titleStart: 'Prêt à ',
    titleHighlight: 'trouver des mots ?',
    desc: "Télécharge LETRIXA gratuitement sur ton Android. Sans connexion, sans attente, sans chichi.",
    releaseNote: 'Disponible dès maintenant sur Google Play.',
  },
  notFound: {
    title: 'Page introuvable',
    desc: "On dirait que cette page s'est perdue sur le plateau...",
    button: "Retour à l'accueil →",
  },
  duel: {
    title: 'On te défie sur LETRIXA',
    descAndroid: "Ouverture du défi… Si LETRIXA n'est pas installée, on t'emmène sur Google Play.",
    descDesktop: 'Ouvre ce défi depuis l’app LETRIXA sur ton téléphone Android pour jouer le même plateau.',
    download: 'Télécharger LETRIXA',
    challengeLabel: 'Défi :',
  },
  join: {
    title: 'On t’invite à une partie LETRIXA',
    descAndroid: "Ouverture de la partie… Si LETRIXA n'est pas installée, on t'emmène sur Google Play.",
    descDesktop: 'Rejoins la partie depuis l’app LETRIXA sur ton téléphone Android en saisissant ce code.',
    download: 'Télécharger LETRIXA',
    codeLabel: 'Code :',
  },
  friend: {
    title: 'Une demande d’ami sur LETRIXA',
    descAndroid: 'Ouverture de LETRIXA… Accepte la demande dans l’app pour devenir amis. Si tu ne l’as pas, on t’emmène sur Google Play.',
    descDesktop: 'Quelqu’un veut être ton ami sur LETRIXA. Ouvre ce lien sur ton téléphone Android avec LETRIXA installée pour accepter.',
    download: 'Télécharger LETRIXA',
    codeLabel: 'Code :',
  },
  legal: {
    back: "← Retour à l'accueil",
    lastUpdated: 'Dernière mise à jour : 1 janvier 2026 · Version 1.0.0',
    deleteAccount: {
      title: `Supprimer le compte`,
      sections: [
        { title: `Depuis l'app (recommandé)`, body: `Ouvre LETRIXA → Paramètres → Supprimer le compte et confirme. La suppression est immédiate et irréversible.` },
        { title: `Par e-mail (si tu as déjà désinstallé l'app)`, body: `Écris à letrixagame@gmail.com depuis ton adresse, en indiquant ton nom de joueur (par ex. « MANU-3K7 »). Nous traiterons la demande sous 30 jours.` },
        { title: `Ce qui est supprimé`, body: `- Ton profil (nom, avatar, identifiant d'appareil et, pour les comptes premium, ton compte de connexion).
- Statistiques, succès, historique des parties et ELO.
- Amis, ligues privées, duels et données de matchmaking.
- Ton statut premium et les appareils associés.` },
        { title: `Conservation`, body: `La suppression est définitive et irréversible. Les sauvegardes pouvant contenir ces données sont purgées sous 90 jours. Les enregistrements que la loi nous oblige à conserver (par ex. les justificatifs d'achat) ne sont conservés que pendant la durée légalement requise.` },
      ],
    },
    privacy: {
      title: 'Politique de confidentialité',
      sections: [
        {
          title: '1. Informations que nous collectons',
          body: `LETRIXA est un jeu de mots qui respecte ta vie privée. Nous ne collectons que le minimum d'informations nécessaire au bon fonctionnement du jeu.

Informations stockées localement sur ton appareil :
- Nom de joueur et avatar sélectionné
- Statistiques de jeu (mots trouvés, scores, séries)
- Succès débloqués
- Préférences de langue, d'audio et de configuration
- Progression du tutoriel
- Résultats du défi quotidien

Informations traitées sur le serveur (Supabase) :
- ID de joueur et nom public (nécessaires pour le multijoueur et le classement)
- Appartenance aux salons et ligues actifs
- Scores quotidiens et par saison
- Si tu lies un compte premium : e-mail associé à Google Sign-In et statut de l'achat premium

Nous NE collectons PAS :
- Numéro de téléphone
- Localisation GPS
- Données de contacts
- Autres informations personnelles identifiables`,
        },
        {
          title: '2. Comment nous utilisons tes informations',
          body: `Nous utilisons les informations collectées exclusivement pour :
- Fournir les fonctionnalités du jeu (sauvegarde de la progression, statistiques)
- Permettre les parties multijoueur en temps réel
- Calculer le classement, les saisons et les ligues personnalisées
- Valider l'abonnement premium auprès de Google Play Billing
- Afficher des publicités non personnalisées (Google AdMob) aux utilisateurs non premium

Nous N'utilisons PAS tes informations pour :
- La publicité personnalisée sans ton consentement explicite
- La vente à des tiers
- Le profilage comportemental en dehors du jeu
- Le marketing par e-mail`,
        },
        {
          title: '3. Stockage des données',
          body: `Stockage local : nom, avatar, statistiques, succès et préférences sont stockés sur ton appareil. Si tu désinstalles l'app, ces données sont supprimées.

Stockage sur serveur (Supabase, UE/US) :
- Salons et manches actifs : supprimés après 24 heures d'inactivité
- Joueurs gratuits : s'ils ne jouent pas pendant 100 jours consécutifs, ils sont supprimés
- Joueurs premium : conservés tant que l'abonnement est actif
- Scores quotidiens/saisonniers : agrégés ; ton nom public est visible dans le classement`,
        },
        {
          title: '4. Partage des informations',
          body: `Nous NE vendons NI ne louons tes informations personnelles à des tiers.

Le nom public que tu as choisi est bien visible par les autres joueurs dans :
- Les salons multijoueur auxquels tu participes
- Le classement mondial et par saison
- Les ligues personnalisées où tu es inscrit

Partager les résultats sur les réseaux sociaux (bouton « Partager ») est volontaire et contrôlé par toi.`,
        },
        {
          title: '5. Services tiers',
          body: `LETRIXA utilise les services suivants :

Supabase (backend, authentification premium, multijoueur, classement) :
- https://supabase.com/privacy

Google Sign-In (uniquement pour lier un compte premium) :
- https://policies.google.com/privacy

Google Play Billing (achats premium) :
- https://policies.google.com/privacy

Google AdMob (publicités non personnalisées pour les utilisateurs non premium) :
- https://policies.google.com/privacy

Google Firebase (analyse d'utilisation et rapports de plantage/Crashlytics, uniquement si tu acceptes l'analyse ; peut traiter un identifiant d'installation et ton adresse IP) :
- https://firebase.google.com/support/privacy

Tu peux réinitialiser ou limiter l'identifiant publicitaire (AD_ID) dans les Paramètres de ton appareil Android.

Notifications locales : générées sur ton appareil, nous n'envoyons pas de données à des serveurs externes.`,
        },
        {
          title: "6. Droits de l'utilisateur (RGPD)",
          body: `Si tu te trouves dans l'Union européenne, tu disposes des droits suivants :
- Accès : consulter tes données dans la section Profil
- Rectification : modifier ton nom/avatar dans Profil
- Suppression : supprime ton compte et TOUTES tes données (profil, statistiques, parties, ELO, amis, ligues, premium) depuis Paramètres → Supprimer le compte, ou sur https://www.letrixa.app/delete-account si tu as déjà désinstallé l'app
- Portabilité : exporter les statistiques depuis Profil
- Opposition : désactiver les notifications dans Réglages ; refuser la publicité personnalisée dans la fenêtre RGPD

Hors UE, tu disposes de droits équivalents : Californie (CCPA/CPRA), Turquie (KVKK) et Indonésie (loi n° 27/2022 sur la protection des données).

Pour exercer ces droits : letrixagame@gmail.com`,
        },
        {
          title: '7. Sécurité',
          body: `Nous prenons des mesures raisonnables pour protéger tes informations :
- Connexion HTTPS avec tous les services
- Données locales protégées par le système de sécurité de ton appareil
- Jetons de session renouvelés régulièrement
- Tables avec Row Level Security (RLS) dans Supabase`,
        },
        {
          title: '8. Utilisateurs mineurs',
          body: `LETRIXA convient à tous les âges. Nous ne collectons pas sciemment d'informations personnelles de mineurs de moins de 13 ans (16 dans certains pays de l'UE).

Si tu es parent/tuteur et que tu penses que ton enfant nous a fourni des informations personnelles, contacte-nous à letrixagame@gmail.com pour les supprimer.`,
        },
        {
          title: '9. Modifications de cette politique',
          body: `Nous pouvons mettre à jour cette politique de confidentialité de temps à autre. Nous t'informerons des changements importants via un avis dans l'app et, s'ils affectent tes droits, une nouvelle demande de consentement.`,
        },
        {
          title: '10. Contact',
          body: `Si tu as des questions sur cette politique de confidentialité ou sur la façon dont nous traitons tes données :

E-mail : letrixagame@gmail.com
Web : https://www.letrixa.app/

Développeur : Manuel López
Localisation : Ponferrada, Espagne`,
        },
      ],
    },
    terms: {
      title: 'Conditions générales',
      sections: [
        {
          title: '1. Acceptation des conditions',
          body: `En téléchargeant, installant ou utilisant LETRIXA, tu acceptes ces conditions générales. Si tu n'es pas d'accord, n'utilise pas l'application.

Ces conditions constituent un accord légal entre toi (l'« Utilisateur ») et LETRIXA (l'« Application »).`,
        },
        {
          title: '2. Description du service',
          body: `LETRIXA est un jeu de mots gratuit (avec des achats premium optionnels) qui propose :
- Mode Entraînement solo
- Mode Multijoueur en temps réel
- Mode Duel (défi asynchrone 1v1)
- Mode contre des Bots (un joueur, 17 adversaires)
- Défi quotidien
- Classement mondial et saisons
- Ligues personnalisées (premium)
- Système de succès et de statistiques
- Prise en charge de 12 langues

L'application est fournie « en l'état » et nous nous réservons le droit de modifier, suspendre ou interrompre tout aspect du service à tout moment.`,
        },
        {
          title: '3. Utilisation autorisée',
          body: `Il est permis de :
- Jouer en solo ou avec des amis
- Partager tes résultats sur les réseaux sociaux
- Utiliser l'app sur plusieurs appareils
- Participer au défi quotidien et au classement mondial

Il N'est PAS permis de :
- Utiliser des bots ou des outils automatisés
- Tenter de pirater ou d'exploiter des vulnérabilités
- Partager du contenu offensant
- Usurper l'identité d'autres joueurs
- Vendre ou transférer ton compte ou tes données`,
        },
        {
          title: '4. Achats premium',
          body: `LETRIXA propose un achat premium via Google Play Billing :
- Sans publicité
- Accès à la création de ligues personnalisées
- Autres fonctions premium annoncées dans l'app

Les achats sont traités par Google Play et régis par les conditions de Google Play. Les remboursements suivent la politique de Google Play.`,
        },
        {
          title: '5. Propriété intellectuelle',
          body: `Tous les droits de LETRIXA — design, code, logos, graphismes, nom et mécaniques — appartiennent au développeur (Manuel López) et sont protégés par les lois sur la propriété intellectuelle.

Dictionnaires de mots : issus de sources publiques et open source.`,
        },
        {
          title: '6. Contenu de l’utilisateur',
          body: `Résultats partagés : en partageant ton résultat du Défi quotidien, tu conserves tous les droits sur ton contenu et nous accordes la permission d'afficher des statistiques anonymes. Tu es responsable du contenu que tu partages.

Nous ne sommes pas responsables de la façon dont les réseaux sociaux utilisent ton contenu partagé.`,
        },
        {
          title: '7. Mode multijoueur et ligues',
          body: `Sois respectueux envers les autres joueurs. N'utilise pas de noms offensants. Les salons expirent après 24 heures d'inactivité. Nous ne garantissons pas une disponibilité du serveur à 100 %.

Conduite interdite : langage offensant, tentatives de perturber les parties, utilisation d'exploits ou de hacks. Une violation peut entraîner la suppression de ton accès au multijoueur.`,
        },
        {
          title: '8. Limitation de responsabilité',
          body: `LETRIXA est fournie « EN L'ÉTAT » sans garantie d'aucune sorte.

Nous NE sommes PAS responsables de la perte de données due à la désinstallation, des interruptions du service multijoueur, des incompatibilités avec les appareils, de la perte de séries ou de statistiques due à des erreurs techniques, ni des dommages indirects ou consécutifs.`,
        },
        {
          title: '9. Confidentialité',
          body: `Ta vie privée est importante. Lis notre politique de confidentialité pour comprendre quelles données nous collectons, comment nous les utilisons et tes droits au titre du RGPD. La politique de confidentialité fait partie intégrante de ces conditions : https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Modifications',
          body: `Nous nous réservons le droit de modifier ces conditions à tout moment. Nous t'informerons des changements importants via un avis dans l'app et la mise à jour de la date « Dernière mise à jour ». L'utilisation continue après les changements vaut acceptation des nouvelles conditions.`,
        },
        {
          title: '11. Résiliation',
          body: `Tu peux cesser d'utiliser LETRIXA à tout moment en désinstallant l'app. Nous pouvons suspendre ton accès si tu enfreins ces conditions, ou interrompre le service avec un préavis.

La désinstallation efface toutes tes données locales. Pour supprimer aussi les données associées sur le serveur, écris à letrixagame@gmail.com.`,
        },
        {
          title: '12. Règlement des litiges',
          body: `Ces conditions sont régies par les lois espagnoles. Tout litige sera résolu devant les tribunaux de Ponferrada, Espagne. Avant d'aller en justice, nous tenterons de résoudre les litiges par une médiation de bonne foi.`,
        },
        {
          title: '13. Divisibilité',
          body: `Si une partie de ces conditions est jugée invalide ou inapplicable, le reste demeure pleinement en vigueur.`,
        },
        {
          title: '14. Contact',
          body: `Pour toute question sur ces conditions générales :

E-mail : letrixagame@gmail.com
Web : https://www.letrixa.app/

Développeur : Manuel López
Localisation : Ponferrada, Espagne`,
        },
      ],
    },
  },
}
