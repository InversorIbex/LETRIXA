// utils/legal_content.dart
//
// Contenido legal largo (Política de Privacidad y Términos y Condiciones)
// traducido a los 12 idiomas de la app. Se selecciona por el idioma de la
// interfaz. Cada sección es [título, cuerpo]; la primera entrada de cada lista
// es la línea de fecha (se renderiza con estilo de fecha).
import '../models/game_room.dart';

class LegalContent {
  static List<List<String>> privacy(GameLanguage lang) =>
      _privacy[lang] ?? _privacy[GameLanguage.enGB]!;

  static List<List<String>> terms(GameLanguage lang) =>
      _terms[lang] ?? _terms[GameLanguage.enGB]!;

  // ───────────────────────── PRIVACY ─────────────────────────
  static final Map<GameLanguage, List<List<String>>> _privacy = {
    GameLanguage.es: _privacyEs,
    GameLanguage.enUS: _privacyEn,
    GameLanguage.enGB: _privacyEn,
    GameLanguage.fr: _privacyFr,
    GameLanguage.de: _privacyDe,
    GameLanguage.ptBR: _privacyPtBr,
    GameLanguage.ptPT: _privacyPtPt,
    GameLanguage.it: _privacyIt,
    GameLanguage.nl: _privacyNl,
    GameLanguage.id: _privacyId,
    GameLanguage.tr: _privacyTr,
    GameLanguage.pl: _privacyPl,
  };

  static final Map<GameLanguage, List<List<String>>> _terms = {
    GameLanguage.es: _termsEs,
    GameLanguage.enUS: _termsEn,
    GameLanguage.enGB: _termsEn,
    GameLanguage.fr: _termsFr,
    GameLanguage.de: _termsDe,
    GameLanguage.ptBR: _termsPtBr,
    GameLanguage.ptPT: _termsPtPt,
    GameLanguage.it: _termsIt,
    GameLanguage.nl: _termsNl,
    GameLanguage.id: _termsId,
    GameLanguage.tr: _termsTr,
    GameLanguage.pl: _termsPl,
  };

  // ===================== PRIVACY — ES =====================
  static const List<List<String>> _privacyEs = [
    ['Última actualización: 19 de julio de 2026', ''],
    ['1. Información que recopilamos', '''LETRIXA recopila únicamente la información necesaria para que el juego funcione:

**Almacenada localmente en tu dispositivo:**
- Nombre de jugador y avatar
- Estadísticas, logros, rachas y progreso del tutorial
- Preferencias de idioma, audio y configuración
- Resultados del reto diario

**Procesada en nuestro servidor (Supabase):**
- ID de jugador y nombre público (necesarios para multijugador y ranking)
- Un identificador de dispositivo (Android ID) para asociar tu progreso en cuentas gratuitas
- Pertenencia a salas, ligas activas, amistades y duelos
- Puntuaciones diarias, por temporada e histórico de partidas (ELO)
- Si vinculas cuenta premium: el correo de tu cuenta de Google (Google Sign-In) y el estado de la compra

**Recopilada por servicios de Google (ver sección 5):**
- Google AdMob: identificador de publicidad (AD_ID) y dirección IP, para mostrar y medir anuncios a usuarios no premium
- Google Firebase: analítica de uso y reportes de fallos, sólo si aceptas la analítica

**NO recopilamos:** número de teléfono, ubicación GPS, ni tu lista de contactos.'''],
    ['2. Cómo usamos tu información', '''Usamos la información para:

- Proporcionar el juego y guardar tu progreso y estadísticas
- Facilitar partidas multijugador, duelos, amigos y ligas
- Calcular ranking, ELO, temporadas y ligas personalizadas
- Validar la compra premium con Google Play Billing
- Mostrar anuncios (Google AdMob) a usuarios no premium
- Medir el uso y la estabilidad de la app (Firebase), si aceptas la analítica

Mostramos anuncios **personalizados** sólo si lo aceptas en el mensaje de consentimiento de Google; en caso contrario, no personalizados. NO vendemos tus datos ni hacemos perfilado fuera del juego.'''],
    ['3. Almacenamiento y conservación', '''**Local:** nombre, avatar, estadísticas, logros y preferencias se guardan en tu dispositivo. Si desinstalas la app, esos datos se eliminan.

**Servidor (Supabase, UE/EEUU):**
- Salas y rondas activas: se eliminan tras 24 h de inactividad
- Jugadores gratuitos: se eliminan tras 100 días seguidos sin jugar
- Jugadores premium: se conservan mientras la cuenta esté activa
- Puedes borrar tu cuenta y TODOS tus datos en cualquier momento (ver sección 6)'''],
    ['4. Compartir información', '''NO vendemos ni alquilamos tu información personal a terceros por dinero.

Tu nombre público es visible para otros jugadores en salas, ranking y ligas donde participes.

Compartimos datos con los proveedores de la sección 5 (Google, Supabase) sólo para prestar el servicio. Compartir resultados en redes sociales con el botón "Compartir" es voluntario y controlado por ti.'''],
    ['5. Servicios de terceros', '''LETRIXA utiliza:

**Supabase** (backend, autenticación premium, multijugador, ranking) — https://supabase.com/privacy

**Google Sign-In** (sólo para vincular cuenta premium) — https://policies.google.com/privacy

**Google Play Billing** (compras premium) — https://policies.google.com/privacy

**Google AdMob** (anuncios a usuarios no premium; puede usar el identificador de publicidad AD_ID y tu IP) — https://policies.google.com/privacy

**Google Firebase** (analítica y reportes de fallos/Crashlytics, sólo con tu consentimiento; puede procesar un identificador de instalación y tu IP) — https://firebase.google.com/support/privacy

Puedes restablecer o limitar el AD_ID en los Ajustes de tu dispositivo Android. Las notificaciones se generan localmente.'''],
    ['6. Tus derechos', '''**En la Unión Europea (RGPD):**
- Acceso: consulta tus datos en Perfil
- Rectificación: cambia tu nombre/avatar en Perfil
- Supresión: borra tu cuenta y TODOS tus datos en Ajustes → Eliminar cuenta, o en https://www.letrixa.app/eliminar-cuenta si ya desinstalaste la app
- Portabilidad: exporta tus estadísticas desde Perfil
- Oposición/retirada: desactiva notificaciones en Ajustes; retira el consentimiento de anuncios/analítica en los diálogos de consentimiento

**Fuera de la UE** tienes derechos equivalentes: California (CCPA/CPRA), Turquía (KVKK) e Indonesia (Ley de Protección de Datos N.º 27/2022).

Para ejercer cualquier derecho: letrixagame@gmail.com'''],
    ['7. Seguridad', '''Tomamos medidas razonables para proteger tu información:

- Conexión HTTPS con todos los servicios
- Datos locales protegidos por el sistema de seguridad de tu dispositivo
- Row Level Security (RLS) en la base de datos
- No almacenamos contraseñas propias (el acceso premium usa Google)'''],
    ['8. Usuarios menores de edad', '''LETRIXA está dirigido a un público general de 13 años o más y no está diseñado para niños. No recopilamos intencionadamente datos de menores de 13 años (16 en algunos países de la UE).

Si eres padre/madre/tutor y crees que tu hijo nos ha proporcionado información personal, contáctanos en letrixagame@gmail.com para eliminarla.'''],
    ['9. Cambios a esta política', '''Podemos actualizar esta Política de Privacidad ocasionalmente. Te notificaremos de cambios importantes mediante:

- Aviso en la app
- Nueva solicitud de consentimiento si los cambios afectan tus derechos

Versión actual: 1.0.0
Fecha de última actualización: 1 de enero de 2026'''],
    ['10. Contacto', '''Si tienes preguntas sobre esta Política de Privacidad o sobre cómo manejamos tus datos:

📧 Email: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Desarrollador: Manuel López
Ubicación: Ponferrada, España'''],
  ];

  // ===================== PRIVACY — EN =====================
  static const List<List<String>> _privacyEn = [
    ['Last updated: 19 July 2026', ''],
    ['1. Information we collect', '''LETRIXA collects only the information needed for the game to work:

**Stored locally on your device:**
- Player name and avatar
- Stats, achievements, streaks and tutorial progress
- Language, audio and configuration preferences
- Daily challenge results

**Processed on our server (Supabase):**
- Player ID and public name (needed for multiplayer and ranking)
- A device identifier (Android ID) to associate your progress on free accounts
- Room membership, active leagues, friendships and duels
- Daily/season scores and match history (ELO)
- If you link a premium account: your Google account email (Google Sign-In) and purchase status

**Collected by Google services (see section 5):**
- Google AdMob: advertising identifier (AD_ID) and IP address, to serve and measure ads for non-premium users
- Google Firebase: usage analytics and crash reports, only if you accept analytics

**We do NOT collect:** phone number, GPS location, or your contact list.'''],
    ['2. How we use your information', '''We use the information to:

- Provide the game and save your progress and stats
- Enable multiplayer games, duels, friends and leagues
- Calculate ranking, ELO, seasons and custom leagues
- Validate the premium purchase with Google Play Billing
- Show ads (Google AdMob) to non-premium users
- Measure app usage and stability (Firebase), if you accept analytics

We show **personalized** ads only if you accept in Google's consent message; otherwise non-personalized. We do NOT sell your data or profile you outside the game.'''],
    ['3. Data storage and retention', '''**Local:** name, avatar, stats, achievements and preferences are stored on your device. If you uninstall the app, that data is deleted.

**Server (Supabase, EU/US):**
- Active rooms and rounds: deleted after 24h of inactivity
- Free players: deleted after 100 consecutive days without playing
- Premium players: retained while the account is active
- You can delete your account and ALL your data at any time (see section 6)'''],
    ['4. Sharing information', '''We do NOT sell or rent your personal information to third parties for money.

Your public name is visible to other players in rooms, ranking and leagues you take part in.

We share data with the providers in section 5 (Google, Supabase) only to run the service. Sharing results on social media with the "Share" button is voluntary and controlled by you.'''],
    ['5. Third-party services', '''LETRIXA uses:

**Supabase** (backend, premium authentication, multiplayer, ranking) — https://supabase.com/privacy

**Google Sign-In** (only to link a premium account) — https://policies.google.com/privacy

**Google Play Billing** (premium purchases) — https://policies.google.com/privacy

**Google AdMob** (ads for non-premium users; may use the AD_ID advertising identifier and your IP) — https://policies.google.com/privacy

**Google Firebase** (analytics and crash reports/Crashlytics, only with your consent; may process an installation identifier and your IP) — https://firebase.google.com/support/privacy

You can reset or limit the AD_ID in your Android device Settings. Notifications are generated locally.'''],
    ['6. Your rights', '''**In the European Union (GDPR):**
- Access: view your data in Profile
- Rectification: change your name/avatar in Profile
- Erasure: delete your account and ALL your data in Settings → Delete account, or at https://www.letrixa.app/delete-account if you already uninstalled the app
- Portability: export your stats from Profile
- Objection/withdrawal: turn off notifications in Settings; withdraw ads/analytics consent in the consent dialogs

**Outside the EU** you have equivalent rights: California (CCPA/CPRA), Turkey (KVKK) and Indonesia (Personal Data Protection Law No. 27/2022).

To exercise any right: letrixagame@gmail.com'''],
    ['7. Security', '''We take reasonable measures to protect your information:

- HTTPS connection with all services
- Local data protected by your device's security system
- Row Level Security (RLS) on the database
- We do not store our own passwords (premium sign-in uses Google)'''],
    ['8. Underage users', '''LETRIXA is aimed at a general audience aged 13 and over and is not designed for children. We do not knowingly collect data from children under 13 (16 in some EU countries).

If you are a parent/guardian and believe your child has provided us with personal information, contact us at letrixagame@gmail.com to delete it.'''],
    ['9. Changes to this policy', '''We may update this Privacy Policy occasionally. We will notify you of important changes through:

- A notice in the app
- A new consent request if the changes affect your rights

Current version: 1.0.0
Last updated: 1 January 2026'''],
    ['10. Contact', '''If you have questions about this Privacy Policy or how we handle your data:

📧 Email: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Developer: Manuel López
Location: Ponferrada, Spain'''],
  ];

  // ===================== PRIVACY — FR =====================
  static const List<List<String>> _privacyFr = [
    ['''Dernière mise à jour : 1 janvier 2026 · Version 1.0.0''', ''],
    ['''1. Informations que nous collectons''', '''LETRIXA est un jeu de mots qui respecte ta vie privée. Nous ne collectons que le minimum d'informations nécessaire au bon fonctionnement du jeu.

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
- Autres informations personnelles identifiables'''],
    ['''2. Comment nous utilisons tes informations''', '''Nous utilisons les informations collectées exclusivement pour :
- Fournir les fonctionnalités du jeu (sauvegarde de la progression, statistiques)
- Permettre les parties multijoueur en temps réel
- Calculer le classement, les saisons et les ligues personnalisées
- Valider l'abonnement premium auprès de Google Play Billing
- Afficher des publicités non personnalisées (Google AdMob) aux utilisateurs non premium

Nous N'utilisons PAS tes informations pour :
- La publicité personnalisée sans ton consentement explicite
- La vente à des tiers
- Le profilage comportemental en dehors du jeu
- Le marketing par e-mail'''],
    ['''3. Stockage des données''', '''Stockage local : nom, avatar, statistiques, succès et préférences sont stockés sur ton appareil. Si tu désinstalles l'app, ces données sont supprimées.

Stockage sur serveur (Supabase, UE/US) :
- Salons et manches actifs : supprimés après 24 heures d'inactivité
- Joueurs gratuits : s'ils ne jouent pas pendant 100 jours consécutifs, ils sont supprimés
- Joueurs premium : conservés tant que l'abonnement est actif
- Scores quotidiens/saisonniers : agrégés ; ton nom public est visible dans le classement'''],
    ['''4. Partage des informations''', '''Nous NE vendons NI ne louons tes informations personnelles à des tiers.

Le nom public que tu as choisi est bien visible par les autres joueurs dans :
- Les salons multijoueur auxquels tu participes
- Le classement mondial et par saison
- Les ligues personnalisées où tu es inscrit

Partager les résultats sur les réseaux sociaux (bouton « Partager ») est volontaire et contrôlé par toi.'''],
    ['''5. Services tiers''', '''LETRIXA utilise les services suivants :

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

Notifications locales : générées sur ton appareil, nous n'envoyons pas de données à des serveurs externes.'''],
    ['''6. Droits de l'utilisateur (RGPD)''', '''Si tu te trouves dans l'Union européenne, tu disposes des droits suivants :
- Accès : consulter tes données dans la section Profil
- Rectification : modifier ton nom/avatar dans Profil
- Suppression : supprime ton compte et TOUTES tes données (profil, statistiques, parties, ELO, amis, ligues, premium) depuis Paramètres → Supprimer le compte, ou sur https://www.letrixa.app/delete-account si tu as déjà désinstallé l'app
- Portabilité : exporter les statistiques depuis Profil
- Opposition : désactiver les notifications dans Réglages ; refuser la publicité personnalisée dans la fenêtre RGPD

Hors UE, tu disposes de droits équivalents : Californie (CCPA/CPRA), Turquie (KVKK) et Indonésie (loi n° 27/2022 sur la protection des données).

Pour exercer ces droits : letrixagame@gmail.com'''],
    ['''7. Sécurité''', '''Nous prenons des mesures raisonnables pour protéger tes informations :
- Connexion HTTPS avec tous les services
- Données locales protégées par le système de sécurité de ton appareil
- Jetons de session renouvelés régulièrement
- Tables avec Row Level Security (RLS) dans Supabase'''],
    ['''8. Utilisateurs mineurs''', '''LETRIXA convient à tous les âges. Nous ne collectons pas sciemment d'informations personnelles de mineurs de moins de 13 ans (16 dans certains pays de l'UE).

Si tu es parent/tuteur et que tu penses que ton enfant nous a fourni des informations personnelles, contacte-nous à letrixagame@gmail.com pour les supprimer.'''],
    ['''9. Modifications de cette politique''', '''Nous pouvons mettre à jour cette politique de confidentialité de temps à autre. Nous t'informerons des changements importants via un avis dans l'app et, s'ils affectent tes droits, une nouvelle demande de consentement.'''],
    ['''10. Contact''', '''Si tu as des questions sur cette politique de confidentialité ou sur la façon dont nous traitons tes données :

E-mail : letrixagame@gmail.com
Web : https://letrixa.vercel.app/

Développeur : Manuel López
Localisation : Ponferrada, Espagne'''],
  ];

  // ===================== PRIVACY — DE =====================
  static const List<List<String>> _privacyDe = [
    ['''Zuletzt aktualisiert: 1. Januar 2026 · Version 1.0.0''', ''],
    ['''1. Informationen, die wir erfassen''', '''LETRIXA ist ein Wortspiel, das deine Privatsphäre respektiert. Wir erfassen nur die für den ordnungsgemäßen Betrieb des Spiels nötigen Mindestinformationen.

Lokal auf deinem Gerät gespeicherte Informationen:
- Spielername und ausgewählter Avatar
- Spielstatistiken (gefundene Wörter, Punktzahlen, Serien)
- Freigeschaltete Erfolge
- Sprach-, Audio- und Konfigurationseinstellungen
- Tutorial-Fortschritt
- Ergebnisse der täglichen Herausforderung

Auf dem Server (Supabase) verarbeitete Informationen:
- Spieler-ID und öffentlicher Name (nötig für Mehrspieler und Rangliste)
- Mitgliedschaft in aktiven Räumen und Ligen
- Tägliche und saisonale Punktzahlen
- Wenn du ein Premium-Konto verknüpfst: mit Google Sign-In verknüpfte E-Mail und Status des Premium-Kaufs

Wir erfassen NICHT:
- Telefonnummer
- GPS-Standort
- Kontaktdaten
- Weitere personenbezogene Daten'''],
    ['''2. Wie wir deine Informationen verwenden''', '''Wir verwenden die erfassten Informationen ausschließlich, um:
- Spielfunktionen bereitzustellen (Fortschritt, Statistiken speichern)
- Echtzeit-Mehrspielerpartien zu ermöglichen
- Rangliste, Saisons und benutzerdefinierte Ligen zu berechnen
- Das Premium-Abo gegen Google Play Billing zu prüfen
- Nicht personalisierte Werbung (Google AdMob) für Nicht-Premium-Nutzer anzuzeigen

Wir verwenden deine Informationen NICHT für:
- Personalisierte Werbung ohne deine ausdrückliche Zustimmung
- Verkauf an Dritte
- Verhaltensprofilierung außerhalb des Spiels
- E-Mail-Marketing'''],
    ['''3. Datenspeicherung''', '''Lokale Speicherung: Name, Avatar, Statistiken, Erfolge und Einstellungen werden auf deinem Gerät gespeichert. Wenn du die App deinstallierst, werden diese Daten gelöscht.

Serverspeicherung (Supabase, EU/US):
- Aktive Räume und Runden: nach 24 Stunden Inaktivität gelöscht
- Free-Spieler: wenn sie 100 Tage in Folge nicht spielen, werden sie gelöscht
- Premium-Spieler: bleiben erhalten, solange das Abo aktiv ist
- Tägliche/saisonale Punktzahlen: aggregiert; dein öffentlicher Name ist in der Rangliste sichtbar'''],
    ['''4. Weitergabe von Informationen''', '''Wir verkaufen oder vermieten deine persönlichen Daten NICHT an Dritte.

Der von dir gewählte öffentliche Name ist für andere Spieler sichtbar in:
- Mehrspielerräumen, an denen du teilnimmst
- Globaler und saisonaler Rangliste
- Benutzerdefinierten Ligen, in denen du eingeschrieben bist

Das Teilen von Ergebnissen in sozialen Netzwerken (Schaltfläche „Teilen") ist freiwillig und von dir kontrolliert.'''],
    ['''5. Drittanbieterdienste''', '''LETRIXA verwendet die folgenden Dienste:

Supabase (Backend, Premium-Authentifizierung, Mehrspieler, Rangliste):
- https://supabase.com/privacy

Google Sign-In (nur zum Verknüpfen eines Premium-Kontos):
- https://policies.google.com/privacy

Google Play Billing (Premium-Käufe):
- https://policies.google.com/privacy

Google AdMob (nicht personalisierte Werbung für Nicht-Premium-Nutzer):
- https://policies.google.com/privacy

Google Firebase (Nutzungsanalyse und Absturzberichte/Crashlytics, nur wenn du der Analyse zustimmst; kann eine Installations-ID und deine IP-Adresse verarbeiten):
- https://firebase.google.com/support/privacy

Du kannst die Werbe-ID (AD_ID) in den Einstellungen deines Android-Geräts zurücksetzen oder einschränken.

Lokale Benachrichtigungen: werden auf deinem Gerät erzeugt, wir senden keine Daten an externe Server.'''],
    ['''6. Nutzerrechte (DSGVO)''', '''Wenn du dich in der Europäischen Union befindest, hast du folgende Rechte:
- Auskunft: deine Daten im Bereich Profil einsehen
- Berichtigung: Name/Avatar im Profil ändern
- Löschung: Lösche dein Konto und ALLE deine Daten (Profil, Statistiken, Spiele, ELO, Freunde, Ligen, Premium) unter Einstellungen → Konto löschen oder unter https://www.letrixa.app/delete-account, falls du die App bereits deinstalliert hast
- Übertragbarkeit: Statistiken aus dem Profil exportieren
- Widerspruch: Benachrichtigungen in den Einstellungen deaktivieren; personalisierte Werbung im DSGVO-Dialog ablehnen

Außerhalb der EU hast du gleichwertige Rechte: Kalifornien (CCPA/CPRA), Türkei (KVKK) und Indonesien (Datenschutzgesetz Nr. 27/2022).

Um diese Rechte auszuüben: letrixagame@gmail.com'''],
    ['''7. Sicherheit''', '''Wir ergreifen angemessene Maßnahmen zum Schutz deiner Informationen:
- HTTPS-Verbindung mit allen Diensten
- Lokale Daten durch das Sicherheitssystem deines Geräts geschützt
- Regelmäßig rotierte Sitzungstoken
- Tabellen mit Row Level Security (RLS) in Supabase'''],
    ['''8. Minderjährige Nutzer''', '''LETRIXA ist für alle Altersgruppen geeignet. Wir erfassen nicht wissentlich personenbezogene Daten von Kindern unter 13 Jahren (16 in einigen EU-Ländern).

Wenn du Elternteil/Erziehungsberechtigter bist und glaubst, dass dein Kind uns personenbezogene Daten übermittelt hat, kontaktiere uns unter letrixagame@gmail.com zur Löschung.'''],
    ['''9. Änderungen dieser Richtlinie''', '''Wir können diese Datenschutzerklärung gelegentlich aktualisieren. Über wichtige Änderungen informieren wir dich per Hinweis in der App und, falls sie deine Rechte betreffen, durch eine erneute Einwilligungsanfrage.'''],
    ['''10. Kontakt''', '''Wenn du Fragen zu dieser Datenschutzerklärung oder zum Umgang mit deinen Daten hast:

E-Mail: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Entwickler: Manuel López
Standort: Ponferrada, Spanien'''],
  ];

  // ===================== PRIVACY — PT-BR =====================
  static const List<List<String>> _privacyPtBr = [
    ['''Última atualização: 1 de janeiro de 2026 · Versão 1.0.0''', ''],
    ['''1. Informações que coletamos''', '''LETRIXA é um jogo de palavras que respeita sua privacidade. Coletamos apenas as informações mínimas necessárias para que o jogo funcione corretamente.

Informações armazenadas localmente no seu dispositivo:
- Nome do jogador e avatar selecionado
- Estatísticas de jogo (palavras encontradas, pontuações, sequências)
- Conquistas desbloqueadas
- Preferências de idioma, áudio e configuração
- Progresso do tutorial
- Resultados do desafio diário

Informações processadas no servidor (Supabase):
- ID do jogador e nome público (necessários para multijogador e ranking)
- Participação em salas e ligas ativas
- Pontuações diárias e por temporada
- Se você vincular conta premium: e-mail associado ao Google Sign-In e status da compra premium

NÃO coletamos:
- Número de telefone
- Localização GPS
- Dados de contatos
- Outras informações pessoais identificáveis'''],
    ['''2. Como usamos suas informações''', '''Usamos as informações coletadas exclusivamente para:
- Fornecer a funcionalidade do jogo (salvar progresso, estatísticas)
- Permitir partidas multijogador em tempo real
- Calcular ranking, temporadas e ligas personalizadas
- Validar a assinatura premium com o Google Play Billing
- Mostrar anúncios não personalizados (Google AdMob) a usuários não premium

NÃO usamos suas informações para:
- Publicidade personalizada sem seu consentimento explícito
- Venda a terceiros
- Perfilamento comportamental fora do jogo
- Marketing por e-mail'''],
    ['''3. Armazenamento de dados''', '''Armazenamento local: nome, avatar, estatísticas, conquistas e preferências ficam no seu dispositivo. Se você desinstalar o app, esses dados são excluídos.

Armazenamento no servidor (Supabase, UE/US):
- Salas e rodadas ativas: excluídas após 24 horas de inatividade
- Jogadores free: se não jogarem por 100 dias seguidos, são excluídos
- Jogadores premium: mantidos enquanto a assinatura estiver ativa
- Pontuações diárias/temporadas: agregadas; seu nome público é visível no ranking'''],
    ['''4. Compartilhamento de informações''', '''NÃO vendemos nem alugamos suas informações pessoais a terceiros.

O nome público que você escolheu é visível para outros jogadores em:
- Salas multijogador das quais você participa
- Ranking global e por temporada
- Ligas personalizadas em que você está inscrito

Compartilhar resultados nas redes sociais (botão "Compartilhar") é voluntário e controlado por você.'''],
    ['''5. Serviços de terceiros''', '''LETRIXA utiliza os seguintes serviços:

Supabase (backend, autenticação premium, multijogador, ranking):
- https://supabase.com/privacy

Google Sign-In (apenas para vincular conta premium):
- https://policies.google.com/privacy

Google Play Billing (compras premium):
- https://policies.google.com/privacy

Google AdMob (anúncios não personalizados para usuários não premium):
- https://policies.google.com/privacy

Google Firebase (análise de uso e relatórios de falhas/Crashlytics, apenas se você aceitar a análise; pode processar um identificador de instalação e seu endereço IP):
- https://firebase.google.com/support/privacy

Você pode redefinir ou limitar o identificador de publicidade (AD_ID) nas Configurações do seu dispositivo Android.

Notificações locais: geradas no seu dispositivo, não enviamos dados a servidores externos.'''],
    ['''6. Direitos do usuário (GDPR)''', '''Se você estiver na União Europeia, tem os seguintes direitos:
- Acesso: ver seus dados na seção Perfil
- Retificação: alterar seu nome/avatar no Perfil
- Exclusão: exclua sua conta e TODOS os seus dados (perfil, estatísticas, partidas, ELO, amigos, ligas, premium) em Configurações → Excluir conta, ou em https://www.letrixa.app/delete-account se você já desinstalou o app
- Portabilidade: exportar estatísticas pelo Perfil
- Oposição: desativar notificações em Configurações; recusar publicidade personalizada na janela GDPR

Fora da UE você tem direitos equivalentes: Califórnia (CCPA/CPRA), Turquia (KVKK) e Indonésia (Lei de Proteção de Dados n.º 27/2022).

Para exercer esses direitos: letrixagame@gmail.com'''],
    ['''7. Segurança''', '''Tomamos medidas razoáveis para proteger suas informações:
- Conexão HTTPS com todos os serviços
- Dados locais protegidos pelo sistema de segurança do seu dispositivo
- Tokens de sessão rotacionados regularmente
- Tabelas com Row Level Security (RLS) no Supabase'''],
    ['''8. Usuários menores de idade''', '''LETRIXA é apropriado para todas as idades. Não coletamos intencionalmente informações pessoais de menores de 13 anos (16 em alguns países da UE).

Se você é pai/mãe/responsável e acredita que seu filho nos forneceu informações pessoais, contate-nos em letrixagame@gmail.com para removê-las.'''],
    ['''9. Alterações nesta política''', '''Podemos atualizar esta Política de Privacidade ocasionalmente. Avisaremos sobre mudanças importantes por meio de um aviso no app e, se afetarem seus direitos, uma nova solicitação de consentimento.'''],
    ['''10. Contato''', '''Se tiver dúvidas sobre esta Política de Privacidade ou sobre como tratamos seus dados:

E-mail: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Desenvolvedor: Manuel López
Local: Ponferrada, Espanha'''],
  ];

  // ===================== PRIVACY — PT-PT =====================
  static const List<List<String>> _privacyPtPt = [
    ['''Última atualização: 1 de janeiro de 2026 · Versão 1.0.0''', ''],
    ['''1. Informações que coletamos''', '''LETRIXA é um jogo de palavras que respeita sua privacidade. Coletamos apenas as informações mínimas necessárias para que o jogo funcione corretamente.

Informações armazenadas localmente no seu dispositivo:
- Nome do jogador e avatar selecionado
- Estatísticas de jogo (palavras encontradas, pontuações, sequências)
- Conquistas desbloqueadas
- Preferências de idioma, áudio e configuração
- Progresso do tutorial
- Resultados do desafio diário

Informações processadas no servidor (Supabase):
- ID do jogador e nome público (necessários para multijogador e ranking)
- Participação em salas e ligas ativas
- Pontuações diárias e por temporada
- Se você vincular conta premium: e-mail associado ao Google Sign-In e status da compra premium

NÃO coletamos:
- Número de telefone
- Localização GPS
- Dados de contatos
- Outras informações pessoais identificáveis'''],
    ['''2. Como usamos suas informações''', '''Usamos as informações coletadas exclusivamente para:
- Fornecer a funcionalidade do jogo (salvar progresso, estatísticas)
- Permitir partidas multijogador em tempo real
- Calcular ranking, temporadas e ligas personalizadas
- Validar a assinatura premium com o Google Play Billing
- Mostrar anúncios não personalizados (Google AdMob) a usuários não premium

NÃO usamos suas informações para:
- Publicidade personalizada sem seu consentimento explícito
- Venda a terceiros
- Perfilamento comportamental fora do jogo
- Marketing por e-mail'''],
    ['''3. Armazenamento de dados''', '''Armazenamento local: nome, avatar, estatísticas, conquistas e preferências ficam no seu dispositivo. Se você desinstalar o app, esses dados são excluídos.

Armazenamento no servidor (Supabase, UE/US):
- Salas e rodadas ativas: excluídas após 24 horas de inatividade
- Jogadores free: se não jogarem por 100 dias seguidos, são excluídos
- Jogadores premium: mantidos enquanto a assinatura estiver ativa
- Pontuações diárias/temporadas: agregadas; seu nome público é visível no ranking'''],
    ['''4. Compartilhamento de informações''', '''NÃO vendemos nem alugamos suas informações pessoais a terceiros.

O nome público que você escolheu é visível para outros jogadores em:
- Salas multijogador das quais você participa
- Ranking global e por temporada
- Ligas personalizadas em que você está inscrito

Compartilhar resultados nas redes sociais (botão "Compartilhar") é voluntário e controlado por você.'''],
    ['''5. Serviços de terceiros''', '''LETRIXA utiliza os seguintes serviços:

Supabase (backend, autenticação premium, multijogador, ranking):
- https://supabase.com/privacy

Google Sign-In (apenas para vincular conta premium):
- https://policies.google.com/privacy

Google Play Billing (compras premium):
- https://policies.google.com/privacy

Google AdMob (anúncios não personalizados para usuários não premium):
- https://policies.google.com/privacy

Google Firebase (análise de uso e relatórios de falhas/Crashlytics, apenas se você aceitar a análise; pode processar um identificador de instalação e seu endereço IP):
- https://firebase.google.com/support/privacy

Você pode redefinir ou limitar o identificador de publicidade (AD_ID) nas Configurações do seu dispositivo Android.

Notificações locais: geradas no seu dispositivo, não enviamos dados a servidores externos.'''],
    ['''6. Direitos do usuário (GDPR)''', '''Se você estiver na União Europeia, tem os seguintes direitos:
- Acesso: ver seus dados na seção Perfil
- Retificação: alterar seu nome/avatar no Perfil
- Exclusão: exclua sua conta e TODOS os seus dados (perfil, estatísticas, partidas, ELO, amigos, ligas, premium) em Configurações → Excluir conta, ou em https://www.letrixa.app/delete-account se você já desinstalou o app
- Portabilidade: exportar estatísticas pelo Perfil
- Oposição: desativar notificações em Configurações; recusar publicidade personalizada na janela GDPR

Fora da UE você tem direitos equivalentes: Califórnia (CCPA/CPRA), Turquia (KVKK) e Indonésia (Lei de Proteção de Dados n.º 27/2022).

Para exercer esses direitos: letrixagame@gmail.com'''],
    ['''7. Segurança''', '''Tomamos medidas razoáveis para proteger suas informações:
- Conexão HTTPS com todos os serviços
- Dados locais protegidos pelo sistema de segurança do seu dispositivo
- Tokens de sessão rotacionados regularmente
- Tabelas com Row Level Security (RLS) no Supabase'''],
    ['''8. Usuários menores de idade''', '''LETRIXA é apropriado para todas as idades. Não coletamos intencionalmente informações pessoais de menores de 13 anos (16 em alguns países da UE).

Se você é pai/mãe/responsável e acredita que seu filho nos forneceu informações pessoais, contate-nos em letrixagame@gmail.com para removê-las.'''],
    ['''9. Alterações nesta política''', '''Podemos atualizar esta Política de Privacidade ocasionalmente. Avisaremos sobre mudanças importantes por meio de um aviso no app e, se afetarem seus direitos, uma nova solicitação de consentimento.'''],
    ['''10. Contato''', '''Se tiver dúvidas sobre esta Política de Privacidade ou sobre como tratamos seus dados:

E-mail: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Desenvolvedor: Manuel López
Local: Ponferrada, Espanha'''],
  ];

  // ===================== PRIVACY — IT =====================
  static const List<List<String>> _privacyIt = [
    ['''Ultimo aggiornamento: 1 gennaio 2026 · Versione 1.0.0''', ''],
    ['''1. Informazioni che raccogliamo''', '''LETRIXA è un gioco di parole che rispetta la tua privacy. Raccogliamo solo le informazioni minime necessarie al corretto funzionamento del gioco.

Informazioni memorizzate localmente sul tuo dispositivo:
- Nome del giocatore e avatar selezionato
- Statistiche di gioco (parole trovate, punteggi, serie)
- Obiettivi sbloccati
- Preferenze di lingua, audio e configurazione
- Progressi del tutorial
- Risultati della sfida quotidiana

Informazioni elaborate sul server (Supabase):
- ID del giocatore e nome pubblico (necessari per multigiocatore e classifica)
- Appartenenza a stanze e leghe attive
- Punteggi giornalieri e per stagione
- Se colleghi un account premium: email associata a Google Sign-In e stato dell'acquisto premium

NON raccogliamo:
- Numero di telefono
- Posizione GPS
- Dati dei contatti
- Altre informazioni personali identificabili'''],
    ['''2. Come usiamo le tue informazioni''', '''Usiamo le informazioni raccolte esclusivamente per:
- Fornire le funzionalità del gioco (salvare progressi, statistiche)
- Consentire partite multigiocatore in tempo reale
- Calcolare classifica, stagioni e leghe personalizzate
- Convalidare l'abbonamento premium tramite Google Play Billing
- Mostrare annunci non personalizzati (Google AdMob) agli utenti non premium

NON usiamo le tue informazioni per:
- Pubblicità personalizzata senza il tuo consenso esplicito
- Vendita a terzi
- Profilazione comportamentale al di fuori del gioco
- Marketing via email'''],
    ['''3. Conservazione dei dati''', '''Archiviazione locale: nome, avatar, statistiche, obiettivi e preferenze sono memorizzati sul tuo dispositivo. Se disinstalli l'app, questi dati vengono eliminati.

Archiviazione sul server (Supabase, UE/US):
- Stanze e round attivi: eliminati dopo 24 ore di inattività
- Giocatori free: se non giocano per 100 giorni consecutivi, vengono eliminati
- Giocatori premium: conservati finché l'abbonamento è attivo
- Punteggi giornalieri/stagionali: aggregati; il tuo nome pubblico è visibile nella classifica'''],
    ['''4. Condivisione delle informazioni''', '''NON vendiamo né affittiamo le tue informazioni personali a terzi.

Il nome pubblico che hai scelto è visibile agli altri giocatori in:
- Stanze multigiocatore a cui partecipi
- Classifica globale e stagionale
- Leghe personalizzate a cui sei iscritto

Condividere i risultati sui social (pulsante "Condividi") è volontario e controllato da te.'''],
    ['''5. Servizi di terze parti''', '''LETRIXA utilizza i seguenti servizi:

Supabase (backend, autenticazione premium, multigiocatore, classifica):
- https://supabase.com/privacy

Google Sign-In (solo per collegare un account premium):
- https://policies.google.com/privacy

Google Play Billing (acquisti premium):
- https://policies.google.com/privacy

Google AdMob (annunci non personalizzati per utenti non premium):
- https://policies.google.com/privacy

Google Firebase (analisi d'uso e report di arresti anomali/Crashlytics, solo se accetti l'analisi; può trattare un identificatore di installazione e il tuo indirizzo IP):
- https://firebase.google.com/support/privacy

Puoi reimpostare o limitare l'identificatore pubblicitario (AD_ID) nelle Impostazioni del tuo dispositivo Android.

Notifiche locali: generate sul tuo dispositivo, non inviamo dati a server esterni.'''],
    ['''6. Diritti dell’utente (GDPR)''', '''Se ti trovi nell'Unione Europea, hai i seguenti diritti:
- Accesso: visualizzare i tuoi dati nella sezione Profilo
- Rettifica: modificare nome/avatar nel Profilo
- Cancellazione: elimina il tuo account e TUTTI i tuoi dati (profilo, statistiche, partite, ELO, amici, leghe, premium) da Impostazioni → Elimina account, o su https://www.letrixa.app/delete-account se hai già disinstallato l'app
- Portabilità: esportare le statistiche dal Profilo
- Opposizione: disattivare le notifiche in Impostazioni; rifiutare la pubblicità personalizzata nella finestra GDPR

Fuori dall'UE hai diritti equivalenti: California (CCPA/CPRA), Turchia (KVKK) e Indonesia (Legge sulla protezione dei dati n. 27/2022).

Per esercitare questi diritti: letrixagame@gmail.com'''],
    ['''7. Sicurezza''', '''Adottiamo misure ragionevoli per proteggere le tue informazioni:
- Connessione HTTPS con tutti i servizi
- Dati locali protetti dal sistema di sicurezza del tuo dispositivo
- Token di sessione ruotati regolarmente
- Tabelle con Row Level Security (RLS) su Supabase'''],
    ['''8. Utenti minorenni''', '''LETRIXA è adatto a tutte le età. Non raccogliamo intenzionalmente informazioni personali da minori di 13 anni (16 in alcuni Paesi UE).

Se sei un genitore/tutore e ritieni che tuo figlio ci abbia fornito informazioni personali, contattaci a letrixagame@gmail.com per eliminarle.'''],
    ['''9. Modifiche a questa informativa''', '''Possiamo aggiornare occasionalmente questa Informativa sulla privacy. Ti informeremo di modifiche importanti tramite un avviso nell'app e, se riguardano i tuoi diritti, una nuova richiesta di consenso.'''],
    ['''10. Contatto''', '''Se hai domande su questa Informativa sulla privacy o su come gestiamo i tuoi dati:

Email: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Sviluppatore: Manuel López
Sede: Ponferrada, Spagna'''],
  ];

  // ===================== PRIVACY — NL =====================
  static const List<List<String>> _privacyNl = [
    ['''Laatst bijgewerkt: 1 januari 2026 · Versie 1.0.0''', ''],
    ['''1. Informatie die we verzamelen''', '''LETRIXA is een woordspel dat je privacy respecteert. We verzamelen alleen de minimale informatie die nodig is om het spel goed te laten werken.

Lokaal op je apparaat opgeslagen informatie:
- Spelersnaam en gekozen avatar
- Spelstatistieken (gevonden woorden, scores, reeksen)
- Ontgrendelde prestaties
- Taal-, audio- en configuratievoorkeuren
- Tutorialvoortgang
- Resultaten van de dagelijkse uitdaging

Op de server (Supabase) verwerkte informatie:
- Speler-ID en openbare naam (nodig voor multiplayer en ranglijst)
- Lidmaatschap van actieve kamers en competities
- Dagelijkse en seizoensscores
- Als je een premiumaccount koppelt: e-mail gekoppeld aan Google Sign-In en status van de premiumaankoop

We verzamelen NIET:
- Telefoonnummer
- GPS-locatie
- Contactgegevens
- Andere persoonlijk identificeerbare informatie'''],
    ['''2. Hoe we je informatie gebruiken''', '''We gebruiken de verzamelde informatie uitsluitend om:
- Spelfunctionaliteit te bieden (voortgang, statistieken opslaan)
- Realtime multiplayer-potjes mogelijk te maken
- Ranglijst, seizoenen en aangepaste competities te berekenen
- Het premiumabonnement te valideren via Google Play Billing
- Niet-gepersonaliseerde advertenties (Google AdMob) aan niet-premiumgebruikers te tonen

We gebruiken je informatie NIET voor:
- Gepersonaliseerde advertenties zonder je uitdrukkelijke toestemming
- Verkoop aan derden
- Gedragsprofilering buiten het spel
- E-mailmarketing'''],
    ['''3. Gegevensopslag''', '''Lokale opslag: naam, avatar, statistieken, prestaties en voorkeuren worden op je apparaat opgeslagen. Als je de app verwijdert, worden die gegevens gewist.

Serveropslag (Supabase, EU/US):
- Actieve kamers en rondes: verwijderd na 24 uur inactiviteit
- Gratis spelers: als ze 100 dagen op rij niet spelen, worden ze verwijderd
- Premiumspelers: bewaard zolang het abonnement actief is
- Dagelijkse/seizoensscores: geaggregeerd; je openbare naam is zichtbaar in de ranglijst'''],
    ['''4. Informatie delen''', '''We verkopen of verhuren je persoonlijke informatie NIET aan derden.

De openbare naam die je hebt gekozen, is wel zichtbaar voor andere spelers in:
- Multiplayer-kamers waaraan je deelneemt
- Wereldwijde en seizoensranglijst
- Aangepaste competities waarin je bent ingeschreven

Resultaten delen op sociale media (knop "Delen") is vrijwillig en door jou bepaald.'''],
    ['''5. Diensten van derden''', '''LETRIXA gebruikt de volgende diensten:

Supabase (backend, premiumauthenticatie, multiplayer, ranglijst):
- https://supabase.com/privacy

Google Sign-In (alleen om een premiumaccount te koppelen):
- https://policies.google.com/privacy

Google Play Billing (premiumaankopen):
- https://policies.google.com/privacy

Google AdMob (niet-gepersonaliseerde advertenties voor niet-premiumgebruikers):
- https://policies.google.com/privacy

Google Firebase (gebruiksanalyse en crashrapporten/Crashlytics, alleen als je analyse accepteert; kan een installatie-identificatie en je IP-adres verwerken):
- https://firebase.google.com/support/privacy

Je kunt de advertentie-identificatie (AD_ID) resetten of beperken in de Instellingen van je Android-apparaat.

Lokale meldingen: gegenereerd op je apparaat, we sturen geen gegevens naar externe servers.'''],
    ['''6. Gebruikersrechten (AVG)''', '''Als je je in de Europese Unie bevindt, heb je de volgende rechten:
- Inzage: je gegevens bekijken in het Profiel
- Rectificatie: je naam/avatar wijzigen in Profiel
- Wissing: verwijder je account en AL je gegevens (profiel, statistieken, wedstrijden, ELO, vrienden, competities, premium) via Instellingen → Account verwijderen, of op https://www.letrixa.app/delete-account als je de app al hebt verwijderd
- Overdraagbaarheid: statistieken exporteren vanuit Profiel
- Bezwaar: meldingen uitschakelen in Instellingen; gepersonaliseerde advertenties weigeren in het AVG-venster

Buiten de EU heb je gelijkwaardige rechten: Californië (CCPA/CPRA), Turkije (KVKK) en Indonesië (Wet Bescherming Persoonsgegevens nr. 27/2022).

Om deze rechten uit te oefenen: letrixagame@gmail.com'''],
    ['''7. Beveiliging''', '''We nemen redelijke maatregelen om je informatie te beschermen:
- HTTPS-verbinding met alle diensten
- Lokale gegevens beschermd door het beveiligingssysteem van je apparaat
- Sessietokens die regelmatig worden gerouleerd
- Tabellen met Row Level Security (RLS) in Supabase'''],
    ['''8. Minderjarige gebruikers''', '''LETRIXA is geschikt voor alle leeftijden. We verzamelen niet bewust persoonlijke informatie van kinderen jonger dan 13 (16 in sommige EU-landen).

Ben je ouder/voogd en denk je dat je kind ons persoonlijke informatie heeft verstrekt, neem dan contact op via letrixagame@gmail.com om die te verwijderen.'''],
    ['''9. Wijzigingen in dit beleid''', '''We kunnen dit privacybeleid af en toe bijwerken. We informeren je over belangrijke wijzigingen via een melding in de app en, als ze je rechten raken, een nieuw verzoek om toestemming.'''],
    ['''10. Contact''', '''Als je vragen hebt over dit privacybeleid of over hoe we je gegevens behandelen:

E-mail: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Ontwikkelaar: Manuel López
Locatie: Ponferrada, Spanje'''],
  ];

  // ===================== PRIVACY — ID =====================
  static const List<List<String>> _privacyId = [
    ['''Terakhir diperbarui: 1 Januari 2026 · Versi 1.0.0''', ''],
    ['''1. Informasi yang kami kumpulkan''', '''LETRIXA adalah game kata yang menghormati privasimu. Kami hanya mengumpulkan informasi minimum yang diperlukan agar game berfungsi dengan baik.

Informasi yang disimpan secara lokal di perangkatmu:
- Nama pemain dan avatar yang dipilih
- Statistik permainan (kata ditemukan, skor, rentetan)
- Pencapaian yang terbuka
- Preferensi bahasa, audio, dan konfigurasi
- Progres tutorial
- Hasil tantangan harian

Informasi yang diproses di server (Supabase):
- ID pemain dan nama publik (diperlukan untuk multipemain dan peringkat)
- Keanggotaan di ruangan dan liga aktif
- Skor harian dan per musim
- Jika kamu menautkan akun premium: email yang terkait dengan Google Sign-In dan status pembelian premium

Kami TIDAK mengumpulkan:
- Nomor telepon
- Lokasi GPS
- Data kontak
- Informasi pengenal pribadi lainnya'''],
    ['''2. Cara kami menggunakan informasimu''', '''Kami menggunakan informasi yang dikumpulkan hanya untuk:
- Menyediakan fungsi game (menyimpan progres, statistik)
- Memungkinkan pertandingan multipemain waktu nyata
- Menghitung peringkat, musim, dan liga khusus
- Memvalidasi langganan premium melalui Google Play Billing
- Menampilkan iklan non-personal (Google AdMob) kepada pengguna non-premium

Kami TIDAK menggunakan informasimu untuk:
- Iklan personal tanpa persetujuan eksplisitmu
- Penjualan ke pihak ketiga
- Pembuatan profil perilaku di luar game
- Pemasaran lewat email'''],
    ['''3. Penyimpanan data''', '''Penyimpanan lokal: nama, avatar, statistik, pencapaian, dan preferensi disimpan di perangkatmu. Jika kamu menghapus aplikasi, data itu dihapus.

Penyimpanan server (Supabase, UE/AS):
- Ruangan dan ronde aktif: dihapus setelah 24 jam tidak aktif
- Pemain gratis: jika tidak bermain selama 100 hari berturut-turut, dihapus
- Pemain premium: disimpan selama langganan aktif
- Skor harian/musim: diagregasi; nama publikmu terlihat di peringkat'''],
    ['''4. Berbagi informasi''', '''Kami TIDAK menjual atau menyewakan informasi pribadimu ke pihak ketiga.

Nama publik yang kamu pilih memang terlihat oleh pemain lain di:
- Ruangan multipemain yang kamu ikuti
- Peringkat global dan per musim
- Liga khusus tempat kamu terdaftar

Membagikan hasil ke media sosial (tombol "Bagikan") bersifat sukarela dan dikendalikan olehmu.'''],
    ['''5. Layanan pihak ketiga''', '''LETRIXA menggunakan layanan berikut:

Supabase (backend, autentikasi premium, multipemain, peringkat):
- https://supabase.com/privacy

Google Sign-In (hanya untuk menautkan akun premium):
- https://policies.google.com/privacy

Google Play Billing (pembelian premium):
- https://policies.google.com/privacy

Google AdMob (iklan non-personal untuk pengguna non-premium):
- https://policies.google.com/privacy

Google Firebase (analitik penggunaan dan laporan kerusakan/Crashlytics, hanya jika kamu menerima analitik; dapat memproses pengenal instalasi dan alamat IP-mu):
- https://firebase.google.com/support/privacy

Kamu dapat mengatur ulang atau membatasi pengenal iklan (AD_ID) di Pengaturan perangkat Android-mu.

Notifikasi lokal: dibuat di perangkatmu, kami tidak mengirim data ke server eksternal.'''],
    ['''6. Hak pengguna (GDPR)''', '''Jika kamu berada di Uni Eropa, kamu memiliki hak berikut:
- Akses: melihat datamu di bagian Profil
- Perbaikan: mengubah nama/avatar di Profil
- Penghapusan: hapus akunmu dan SEMUA datamu (profil, statistik, permainan, ELO, teman, liga, premium) dari Pengaturan → Hapus akun, atau di https://www.letrixa.app/delete-account jika kamu sudah menghapus aplikasi
- Portabilitas: mengekspor statistik dari Profil
- Keberatan: menonaktifkan notifikasi di Pengaturan; menolak iklan personal di dialog GDPR

Di luar UE kamu memiliki hak yang setara: California (CCPA/CPRA), Turki (KVKK), dan Indonesia (UU Pelindungan Data Pribadi No. 27/2022).

Untuk menggunakan hak ini: letrixagame@gmail.com'''],
    ['''7. Keamanan''', '''Kami mengambil langkah wajar untuk melindungi informasimu:
- Koneksi HTTPS dengan semua layanan
- Data lokal dilindungi sistem keamanan perangkatmu
- Token sesi dirotasi secara berkala
- Tabel dengan Row Level Security (RLS) di Supabase'''],
    ['''8. Pengguna di bawah umur''', '''LETRIXA cocok untuk semua usia. Kami tidak sengaja mengumpulkan informasi pribadi dari anak di bawah 13 tahun (16 di beberapa negara UE).

Jika kamu orang tua/wali dan yakin anakmu memberi kami informasi pribadi, hubungi kami di letrixagame@gmail.com untuk menghapusnya.'''],
    ['''9. Perubahan kebijakan ini''', '''Kami dapat memperbarui Kebijakan Privasi ini sesekali. Kami akan memberi tahu perubahan penting melalui pemberitahuan di aplikasi dan, jika memengaruhi hakmu, permintaan persetujuan baru.'''],
    ['''10. Kontak''', '''Jika ada pertanyaan tentang Kebijakan Privasi ini atau cara kami menangani datamu:

Email: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Pengembang: Manuel López
Lokasi: Ponferrada, Spanyol'''],
  ];

  // ===================== PRIVACY — TR =====================
  static const List<List<String>> _privacyTr = [
    ['''Son güncelleme: 1 Ocak 2026 · Sürüm 1.0.0''', ''],
    ['''1. Topladığımız bilgiler''', '''LETRIXA, gizliliğine saygı duyan bir kelime oyunudur. Yalnızca oyunun düzgün çalışması için gereken asgari bilgiyi toplarız.

Cihazında yerel olarak saklanan bilgiler:
- Oyuncu adı ve seçilen avatar
- Oyun istatistikleri (bulunan kelimeler, puanlar, seriler)
- Açılan başarımlar
- Dil, ses ve yapılandırma tercihleri
- Eğitim ilerlemesi
- Günlük meydan okuma sonuçları

Sunucuda (Supabase) işlenen bilgiler:
- Oyuncu kimliği ve genel ad (çok oyunculu ve sıralama için gerekli)
- Aktif odalara ve liglere üyelik
- Günlük ve sezonluk puanlar
- Premium hesap bağlarsan: Google Sign-In ile ilişkili e-posta ve premium satın alma durumu

Şunları toplamıyoruz:
- Telefon numarası
- GPS konumu
- Kişi verileri
- Diğer kişisel tanımlanabilir bilgiler'''],
    ['''2. Bilgilerini nasıl kullanıyoruz''', '''Toplanan bilgileri yalnızca şunlar için kullanırız:
- Oyun işlevselliği sağlamak (ilerleme, istatistik kaydetmek)
- Gerçek zamanlı çok oyunculu maçları mümkün kılmak
- Sıralama, sezon ve özel ligleri hesaplamak
- Premium aboneliği Google Play Billing ile doğrulamak
- Premium olmayan kullanıcılara kişiselleştirilmemiş reklam (Google AdMob) göstermek

Bilgilerini şunlar için KULLANMAYIZ:
- Açık rızan olmadan kişiselleştirilmiş reklam
- Üçüncü taraflara satış
- Oyun dışında davranışsal profilleme
- E-posta pazarlaması'''],
    ['''3. Veri depolama''', '''Yerel depolama: ad, avatar, istatistikler, başarımlar ve tercihler cihazında saklanır. Uygulamayı kaldırırsan bu veriler silinir.

Sunucu depolaması (Supabase, AB/ABD):
- Aktif odalar ve turlar: 24 saat hareketsizlikten sonra silinir
- Ücretsiz oyuncular: 100 gün üst üste oynamazsa silinir
- Premium oyuncular: abonelik aktif oldukça saklanır
- Günlük/sezonluk puanlar: toplulaştırılır; genel adın sıralamada görünür'''],
    ['''4. Bilgi paylaşımı''', '''Kişisel bilgilerini üçüncü taraflara SATMAYIZ veya kiralamayız.

Seçtiğin genel ad, diğer oyunculara şuralarda görünür:
- Katıldığın çok oyunculu odalar
- Küresel ve sezonluk sıralama
- Kayıtlı olduğun özel ligler

Sonuçları sosyal medyada paylaşmak ("Paylaş" düğmesi) gönüllüdür ve senin kontrolündedir.'''],
    ['''5. Üçüncü taraf hizmetleri''', '''LETRIXA aşağıdaki hizmetleri kullanır:

Supabase (arka uç, premium kimlik doğrulama, çok oyunculu, sıralama):
- https://supabase.com/privacy

Google Sign-In (yalnızca premium hesabı bağlamak için):
- https://policies.google.com/privacy

Google Play Billing (premium satın almalar):
- https://policies.google.com/privacy

Google AdMob (premium olmayan kullanıcılara kişiselleştirilmemiş reklamlar):
- https://policies.google.com/privacy

Google Firebase (kullanım analizi ve çökme raporları/Crashlytics, yalnızca analizi kabul edersen; bir kurulum tanımlayıcısını ve IP adresini işleyebilir):
- https://firebase.google.com/support/privacy

Reklam tanımlayıcısını (AD_ID) Android cihazının Ayarlar bölümünden sıfırlayabilir veya sınırlayabilirsin.

Yerel bildirimler: cihazında oluşturulur, harici sunuculara veri göndermeyiz.'''],
    ['''6. Kullanıcı hakları (GDPR)''', '''Avrupa Birliği'nde bulunuyorsan aşağıdaki haklara sahipsin:
- Erişim: verilerini Profil bölümünde görüntüleme
- Düzeltme: Profil'de adını/avatarını değiştirme
- Silme: hesabını ve TÜM verilerini (profil, istatistikler, oyunlar, ELO, arkadaşlar, ligler, premium) Ayarlar → Hesabı sil bölümünden veya uygulamayı zaten kaldırdıysan https://www.letrixa.app/delete-account adresinden sil
- Taşınabilirlik: istatistikleri Profil'den dışa aktarma
- İtiraz: Ayarlar'da bildirimleri kapatma; GDPR penceresinde kişiselleştirilmiş reklamı reddetme

AB dışında da eşdeğer haklara sahipsin: Kaliforniya (CCPA/CPRA), Türkiye (KVKK) ve Endonezya (27/2022 sayılı Kişisel Verilerin Korunması Kanunu).

Bu hakları kullanmak için: letrixagame@gmail.com'''],
    ['''7. Güvenlik''', '''Bilgilerini korumak için makul önlemler alırız:
- Tüm hizmetlerle HTTPS bağlantısı
- Cihazının güvenlik sistemiyle korunan yerel veriler
- Düzenli olarak yenilenen oturum belirteçleri
- Supabase'de Row Level Security (RLS) içeren tablolar'''],
    ['''8. Reşit olmayan kullanıcılar''', '''LETRIXA her yaş için uygundur. 13 yaşından (bazı AB ülkelerinde 16) küçük çocuklardan bilerek kişisel bilgi toplamayız.

Ebeveyn/veli isen ve çocuğunun bize kişisel bilgi verdiğini düşünüyorsan, silmek için letrixagame@gmail.com adresinden bize ulaş.'''],
    ['''9. Bu politikadaki değişiklikler''', '''Bu Gizlilik Politikasını zaman zaman güncelleyebiliriz. Önemli değişiklikleri uygulama içi bildirimle ve haklarını etkiliyorsa yeni bir onay talebiyle sana bildiririz.'''],
    ['''10. İletişim''', '''Bu Gizlilik Politikası veya verilerini nasıl işlediğimiz hakkında sorun varsa:

E-posta: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Geliştirici: Manuel López
Konum: Ponferrada, İspanya'''],
  ];

  // ===================== PRIVACY — PL =====================
  static const List<List<String>> _privacyPl = [
    ['''Ostatnia aktualizacja: 1 stycznia 2026 · Wersja 1.0.0''', ''],
    ['''1. Informacje, które zbieramy''', '''LETRIXA to gra słowna, która szanuje twoją prywatność. Zbieramy tylko minimum informacji niezbędnych do prawidłowego działania gry.

Informacje przechowywane lokalnie na twoim urządzeniu:
- Nazwa gracza i wybrany awatar
- Statystyki gry (znalezione słowa, wyniki, serie)
- Odblokowane osiągnięcia
- Preferencje języka, dźwięku i konfiguracji
- Postęp samouczka
- Wyniki codziennego wyzwania

Informacje przetwarzane na serwerze (Supabase):
- Identyfikator gracza i nazwa publiczna (potrzebne do trybu wieloosobowego i rankingu)
- Przynależność do aktywnych pokoi i lig
- Wyniki dzienne i sezonowe
- Jeśli powiążesz konto premium: e-mail powiązany z Google Sign-In i status zakupu premium

NIE zbieramy:
- Numeru telefonu
- Lokalizacji GPS
- Danych kontaktów
- Innych danych pozwalających na identyfikację'''],
    ['''2. Jak wykorzystujemy twoje informacje''', '''Zebrane informacje wykorzystujemy wyłącznie do:
- Zapewnienia funkcji gry (zapis postępów, statystyk)
- Umożliwienia rozgrywek wieloosobowych w czasie rzeczywistym
- Obliczania rankingu, sezonów i lig niestandardowych
- Weryfikacji subskrypcji premium w Google Play Billing
- Wyświetlania reklam niespersonalizowanych (Google AdMob) użytkownikom bez premium

NIE wykorzystujemy twoich informacji do:
- Reklam spersonalizowanych bez twojej wyraźnej zgody
- Sprzedaży osobom trzecim
- Profilowania behawioralnego poza grą
- Marketingu e-mailowego'''],
    ['''3. Przechowywanie danych''', '''Przechowywanie lokalne: nazwa, awatar, statystyki, osiągnięcia i preferencje są przechowywane na twoim urządzeniu. Po odinstalowaniu aplikacji te dane są usuwane.

Przechowywanie na serwerze (Supabase, UE/USA):
- Aktywne pokoje i rundy: usuwane po 24 godzinach braku aktywności
- Gracze darmowi: jeśli nie grają przez 100 kolejnych dni, są usuwani
- Gracze premium: zachowywani, dopóki subskrypcja jest aktywna
- Wyniki dzienne/sezonowe: zagregowane; twoja nazwa publiczna jest widoczna w rankingu'''],
    ['''4. Udostępnianie informacji''', '''NIE sprzedajemy ani nie wynajmujemy twoich danych osobowych osobom trzecim.

Wybrana przez ciebie nazwa publiczna jest widoczna dla innych graczy w:
- Pokojach wieloosobowych, w których uczestniczysz
- Rankingu globalnym i sezonowym
- Ligach niestandardowych, do których jesteś zapisany

Udostępnianie wyników w mediach społecznościowych (przycisk „Udostępnij") jest dobrowolne i kontrolowane przez ciebie.'''],
    ['''5. Usługi stron trzecich''', '''LETRIXA korzysta z następujących usług:

Supabase (backend, uwierzytelnianie premium, tryb wieloosobowy, ranking):
- https://supabase.com/privacy

Google Sign-In (tylko do powiązania konta premium):
- https://policies.google.com/privacy

Google Play Billing (zakupy premium):
- https://policies.google.com/privacy

Google AdMob (reklamy niespersonalizowane dla użytkowników bez premium):
- https://policies.google.com/privacy

Google Firebase (analiza użytkowania i raporty awarii/Crashlytics, tylko jeśli zaakceptujesz analitykę; może przetwarzać identyfikator instalacji i twój adres IP):
- https://firebase.google.com/support/privacy

Identyfikator reklamowy (AD_ID) możesz zresetować lub ograniczyć w Ustawieniach swojego urządzenia z Androidem.

Powiadomienia lokalne: generowane na twoim urządzeniu, nie wysyłamy danych do serwerów zewnętrznych.'''],
    ['''6. Prawa użytkownika (RODO)''', '''Jeśli znajdujesz się w Unii Europejskiej, przysługują ci następujące prawa:
- Dostęp: wgląd w swoje dane w sekcji Profil
- Sprostowanie: zmiana nazwy/awatara w Profilu
- Usunięcie: usuń swoje konto i WSZYSTKIE dane (profil, statystyki, gry, ELO, znajomi, ligi, premium) w Ustawienia → Usuń konto lub na https://www.letrixa.app/delete-account, jeśli już odinstalowałeś aplikację
- Przenoszenie: eksport statystyk z Profilu
- Sprzeciw: wyłączenie powiadomień w Ustawieniach; odrzucenie reklam spersonalizowanych w oknie RODO

Poza UE masz równoważne prawa: Kalifornia (CCPA/CPRA), Turcja (KVKK) i Indonezja (ustawa o ochronie danych nr 27/2022).

Aby skorzystać z tych praw: letrixagame@gmail.com'''],
    ['''7. Bezpieczeństwo''', '''Podejmujemy rozsądne środki, aby chronić twoje informacje:
- Połączenie HTTPS ze wszystkimi usługami
- Dane lokalne chronione przez system bezpieczeństwa twojego urządzenia
- Regularnie rotowane tokeny sesji
- Tabele z Row Level Security (RLS) w Supabase'''],
    ['''8. Użytkownicy niepełnoletni''', '''LETRIXA jest odpowiednia dla wszystkich grup wiekowych. Nie zbieramy świadomie danych osobowych dzieci poniżej 13 lat (16 w niektórych krajach UE).

Jeśli jesteś rodzicem/opiekunem i uważasz, że twoje dziecko przekazało nam dane osobowe, skontaktuj się z nami pod letrixagame@gmail.com w celu ich usunięcia.'''],
    ['''9. Zmiany w niniejszej polityce''', '''Od czasu do czasu możemy aktualizować niniejszą Politykę prywatności. O istotnych zmianach poinformujemy cię komunikatem w aplikacji, a jeśli wpłyną one na twoje prawa — nową prośbą o zgodę.'''],
    ['''10. Kontakt''', '''Jeśli masz pytania dotyczące niniejszej Polityki prywatności lub sposobu przetwarzania twoich danych:

E-mail: letrixagame@gmail.com
Web: https://letrixa.vercel.app/

Deweloper: Manuel López
Lokalizacja: Ponferrada, Hiszpania'''],
  ];

  // ===================== TERMS — ES =====================
  static const List<List<String>> _termsEs = [
    ['Última actualización: 1 de enero de 2026', ''],
    ['1. Aceptación de los términos', '''Al descargar, instalar o usar LETRIXA, aceptas estos Términos y Condiciones. Si no estás de acuerdo, por favor no uses la aplicación.

Estos términos constituyen un acuerdo legal entre tú (el "Usuario") y LETRIXA (la "Aplicación").'''],
    ['2. Descripción del servicio', '''LETRIXA es un juego de palabras gratuito que ofrece:

- Modo Práctica individual
- Modo Multijugador en tiempo real
- Reto Diario
- Sistema de logros y estadísticas
- Soporte para múltiples idiomas

La aplicación se proporciona "tal cual" y nos reservamos el derecho de modificar, suspender o descontinuar cualquier aspecto del servicio en cualquier momento.'''],
    ['3. Uso permitido', '''**Está permitido:**
✅ Jugar de forma individual o con amigos
✅ Compartir tus resultados en redes sociales
✅ Usar la app en múltiples dispositivos (tus datos son locales)
✅ Participar en el reto diario

**NO está permitido:**
❌ Usar bots o herramientas automáticas
❌ Intentar hackear o explotar vulnerabilidades
❌ Compartir contenido ofensivo usando las funciones de compartir
❌ Suplantar la identidad de otros jugadores
❌ Vender o transferir tu cuenta (no hay cuentas, pero aplica a datos)'''],
    ['4. Propiedad intelectual', '''Todos los derechos de LETRIXA, incluyendo:

- Diseño de la aplicación
- Código fuente
- Logotipos y gráficos
- Nombre "LETRIXA"
- Mecánicas del juego

Son propiedad del desarrollador (Manuel López) y están protegidos por leyes de propiedad intelectual.

**Diccionarios de palabras:**
Los diccionarios utilizados provienen de fuentes públicas y de código abierto.'''],
    ['5. Contenido del usuario', '''**Resultados compartidos:**
Al compartir tus resultados del Reto Diario:
- Conservas todos los derechos sobre tu contenido
- Nos otorgas permiso para mostrar estadísticas anónimas
- Eres responsable del contenido que compartes

No somos responsables de cómo las redes sociales usen tu contenido compartido.'''],
    ['6. Modo Multijugador', '''**Reglas del multijugador:**
- Sé respetuoso con otros jugadores
- No uses nombres ofensivos
- Las salas de juego expiran después de 24 horas de inactividad
- No garantizamos disponibilidad 100% del servidor

**Conducta prohibida:**
- Lenguaje ofensivo en nombres de usuario
- Intentos de interrumpir partidas de otros
- Uso de exploits o hacks'''],
    ['7. Limitación de responsabilidad', '''LETRIXA se proporciona "TAL CUAL" sin garantías de ningún tipo.

**NO somos responsables de:**
- Pérdida de datos debido a desinstalación
- Interrupciones del servicio multijugador
- Incompatibilidades con ciertos dispositivos
- Pérdida de rachas o estadísticas por errores técnicos
- Daños indirectos o consecuentes

**Uso bajo tu propio riesgo:**
Usas la app bajo tu propio riesgo. No garantizamos que esté libre de errores o interrupciones.'''],
    ['8. Privacidad', '''Tu privacidad es importante. Lee nuestra Política de Privacidad completa para entender:
- Qué datos recopilamos
- Cómo los usamos
- Tus derechos bajo GDPR

La Política de Privacidad forma parte integral de estos Términos.'''],
    ['9. Modificaciones', '''Nos reservamos el derecho de modificar estos Términos en cualquier momento.

**Te notificaremos de cambios importantes mediante:**
- Aviso en la app
- Correo electrónico (si proporcionas uno)
- Actualización de la fecha "Última actualización"

El uso continuado de la app después de cambios constituye aceptación de los nuevos términos.'''],
    ['10. Terminación', '''Puedes dejar de usar LETRIXA en cualquier momento desinstalando la app.

Nosotros podemos:
- Suspender tu acceso si violas estos términos
- Descontinuar el servicio con aviso previo
- Eliminar datos de partidas multijugador inactivas (>24h)

**Al desinstalar:**
- Se eliminan todos tus datos locales
- Pierdes acceso a tus estadísticas y logros
- Las salas multijugador que creaste expiran'''],
    ['11. Resolución de disputas', '''**Ley aplicable:**
Estos términos se rigen por las leyes de España.

**Jurisdicción:**
Cualquier disputa se resolverá en los tribunales de Ponferrada, España.

**Mediación:**
Antes de acudir a tribunales, intentaremos resolver disputas mediante mediación de buena fe.'''],
    ['12. Separabilidad', '''Si alguna parte de estos Términos se considera inválida o inaplicable, el resto permanece en pleno vigor y efecto.'''],
    ['13. Contacto', '''Para preguntas sobre estos Términos y Condiciones:

📧 Email: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Desarrollador: Manuel López
Ubicación: Ponferrada, España
Versión de términos: 1.0.0'''],
  ];

  // ===================== TERMS — EN =====================
  static const List<List<String>> _termsEn = [
    ['Last updated: 1 January 2026', ''],
    ['1. Acceptance of the terms', '''By downloading, installing or using LETRIXA, you accept these Terms and Conditions. If you do not agree, please do not use the app.

These terms constitute a legal agreement between you (the "User") and LETRIXA (the "App").'''],
    ['2. Service description', '''LETRIXA is a free word game that offers:

- Solo Practice mode
- Real-time Multiplayer mode
- Daily Challenge
- Achievements and statistics system
- Support for multiple languages

The app is provided "as is" and we reserve the right to modify, suspend or discontinue any aspect of the service at any time.'''],
    ['3. Permitted use', '''**You may:**
✅ Play solo or with friends
✅ Share your results on social media
✅ Use the app on multiple devices (your data is local)
✅ Take part in the daily challenge

**You may NOT:**
❌ Use bots or automated tools
❌ Attempt to hack or exploit vulnerabilities
❌ Share offensive content using the share features
❌ Impersonate other players
❌ Sell or transfer your account (there are no accounts, but this applies to data)'''],
    ['4. Intellectual property', '''All rights to LETRIXA, including:

- App design
- Source code
- Logos and graphics
- The name "LETRIXA"
- Game mechanics

Are owned by the developer (Manuel López) and protected by intellectual property laws.

**Word dictionaries:**
The dictionaries used come from public and open-source sources.'''],
    ['5. User content', '''**Shared results:**
When you share your Daily Challenge results:
- You retain all rights to your content
- You grant us permission to display anonymous statistics
- You are responsible for the content you share

We are not responsible for how social media uses your shared content.'''],
    ['6. Multiplayer mode', '''**Multiplayer rules:**
- Be respectful to other players
- Do not use offensive names
- Game rooms expire after 24 hours of inactivity
- We do not guarantee 100% server availability

**Prohibited conduct:**
- Offensive language in usernames
- Attempts to disrupt other players' games
- Use of exploits or hacks'''],
    ['7. Limitation of liability', '''LETRIXA is provided "AS IS" without warranties of any kind.

**We are NOT responsible for:**
- Data loss due to uninstalling
- Multiplayer service interruptions
- Incompatibilities with certain devices
- Loss of streaks or stats due to technical errors
- Indirect or consequential damages

**Use at your own risk:**
You use the app at your own risk. We do not guarantee it is free of errors or interruptions.'''],
    ['8. Privacy', '''Your privacy matters. Read our full Privacy Policy to understand:
- What data we collect
- How we use it
- Your rights under GDPR

The Privacy Policy forms an integral part of these Terms.'''],
    ['9. Modifications', '''We reserve the right to modify these Terms at any time.

**We will notify you of important changes through:**
- A notice in the app
- Email (if you provide one)
- Updating the "Last updated" date

Continued use of the app after changes constitutes acceptance of the new terms.'''],
    ['10. Termination', '''You can stop using LETRIXA at any time by uninstalling the app.

We may:
- Suspend your access if you violate these terms
- Discontinue the service with prior notice
- Delete data from inactive multiplayer games (>24h)

**When you uninstall:**
- All your local data is deleted
- You lose access to your stats and achievements
- The multiplayer rooms you created expire'''],
    ['11. Dispute resolution', '''**Applicable law:**
These terms are governed by the laws of Spain.

**Jurisdiction:**
Any dispute will be resolved in the courts of Ponferrada, Spain.

**Mediation:**
Before going to court, we will attempt to resolve disputes through good-faith mediation.'''],
    ['12. Severability', '''If any part of these Terms is found to be invalid or unenforceable, the rest remains in full force and effect.'''],
    ['13. Contact', '''For questions about these Terms and Conditions:

📧 Email: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Developer: Manuel López
Location: Ponferrada, Spain
Terms version: 1.0.0'''],
  ];

  // ===================== TERMS — FR =====================
  static const List<List<String>> _termsFr = [
    ['Dernière mise à jour : 1 janvier 2026', ''],
    ['1. Acceptation des conditions', '''En téléchargeant, installant ou utilisant LETRIXA, tu acceptes ces Conditions générales. Si tu n'es pas d'accord, n'utilise pas l'application.

Ces conditions constituent un accord juridique entre toi (l'« Utilisateur ») et LETRIXA (l'« Application »).'''],
    ['2. Description du service', '''LETRIXA est un jeu de mots gratuit qui propose :

- Mode Entraînement solo
- Mode Multijoueur en temps réel
- Défi quotidien
- Système de succès et de statistiques
- Prise en charge de plusieurs langues

L'application est fournie « telle quelle » et nous nous réservons le droit de modifier, suspendre ou interrompre tout aspect du service à tout moment.'''],
    ['3. Utilisation autorisée', '''**Tu peux :**
✅ Jouer en solo ou entre amis
✅ Partager tes résultats sur les réseaux sociaux
✅ Utiliser l'app sur plusieurs appareils (tes données sont locales)
✅ Participer au défi quotidien

**Tu ne peux PAS :**
❌ Utiliser des bots ou des outils automatisés
❌ Tenter de pirater ou d'exploiter des vulnérabilités
❌ Partager du contenu offensant via les fonctions de partage
❌ Usurper l'identité d'autres joueurs
❌ Vendre ou transférer ton compte (il n'y a pas de compte, mais cela s'applique aux données)'''],
    ['4. Propriété intellectuelle', '''Tous les droits de LETRIXA, y compris :

- La conception de l'application
- Le code source
- Les logos et graphismes
- Le nom « LETRIXA »
- Les mécaniques de jeu

Appartiennent au développeur (Manuel López) et sont protégés par les lois sur la propriété intellectuelle.

**Dictionnaires de mots :**
Les dictionnaires utilisés proviennent de sources publiques et open source.'''],
    ['5. Contenu de l\'utilisateur', '''**Résultats partagés :**
En partageant tes résultats du Défi quotidien :
- Tu conserves tous les droits sur ton contenu
- Tu nous autorises à afficher des statistiques anonymes
- Tu es responsable du contenu que tu partages

Nous ne sommes pas responsables de la façon dont les réseaux sociaux utilisent ton contenu partagé.'''],
    ['6. Mode Multijoueur', '''**Règles du multijoueur :**
- Sois respectueux envers les autres joueurs
- N'utilise pas de noms offensants
- Les salles de jeu expirent après 24 heures d'inactivité
- Nous ne garantissons pas une disponibilité du serveur à 100 %

**Conduite interdite :**
- Langage offensant dans les noms d'utilisateur
- Tentatives de perturber les parties des autres
- Utilisation d'exploits ou de hacks'''],
    ['7. Limitation de responsabilité', '''LETRIXA est fourni « TEL QUEL » sans garantie d'aucune sorte.

**Nous ne sommes PAS responsables de :**
- La perte de données due à la désinstallation
- Les interruptions du service multijoueur
- Les incompatibilités avec certains appareils
- La perte de séries ou de statistiques due à des erreurs techniques
- Les dommages indirects ou consécutifs

**Utilisation à tes propres risques :**
Tu utilises l'app à tes propres risques. Nous ne garantissons pas qu'elle soit exempte d'erreurs ou d'interruptions.'''],
    ['8. Confidentialité', '''Ta vie privée est importante. Lis notre Politique de confidentialité complète pour comprendre :
- Quelles données nous collectons
- Comment nous les utilisons
- Tes droits au titre du RGPD

La Politique de confidentialité fait partie intégrante de ces Conditions.'''],
    ['9. Modifications', '''Nous nous réservons le droit de modifier ces Conditions à tout moment.

**Nous t'informerons des changements importants via :**
- Un avis dans l'app
- Un e-mail (si tu en fournis un)
- La mise à jour de la date « Dernière mise à jour »

L'utilisation continue de l'app après des changements vaut acceptation des nouvelles conditions.'''],
    ['10. Résiliation', '''Tu peux cesser d'utiliser LETRIXA à tout moment en désinstallant l'app.

Nous pouvons :
- Suspendre ton accès si tu enfreins ces conditions
- Interrompre le service avec préavis
- Supprimer les données des parties multijoueur inactives (>24 h)

**À la désinstallation :**
- Toutes tes données locales sont supprimées
- Tu perds l'accès à tes statistiques et succès
- Les salles multijoueur que tu as créées expirent'''],
    ['11. Résolution des litiges', '''**Loi applicable :**
Ces conditions sont régies par les lois espagnoles.

**Juridiction :**
Tout litige sera réglé devant les tribunaux de Ponferrada, Espagne.

**Médiation :**
Avant de saisir les tribunaux, nous tenterons de résoudre les litiges par une médiation de bonne foi.'''],
    ['12. Divisibilité', '''Si une partie de ces Conditions est jugée invalide ou inapplicable, le reste demeure pleinement en vigueur.'''],
    ['13. Contact', '''Pour toute question sur ces Conditions générales :

📧 E-mail : letrixagame@gmail.com
🌐 Web : https://letrixa.app/

Développeur : Manuel López
Lieu : Ponferrada, Espagne
Version des conditions : 1.0.0'''],
  ];

  // ===================== TERMS — DE =====================
  static const List<List<String>> _termsDe = [
    ['Zuletzt aktualisiert: 1. Januar 2026', ''],
    ['1. Annahme der Bedingungen', '''Indem du LETRIXA herunterlädst, installierst oder nutzt, akzeptierst du diese Allgemeinen Geschäftsbedingungen. Wenn du nicht einverstanden bist, nutze die App bitte nicht.

Diese Bedingungen stellen eine rechtliche Vereinbarung zwischen dir (dem „Nutzer") und LETRIXA (der „App") dar.'''],
    ['2. Beschreibung des Dienstes', '''LETRIXA ist ein kostenloses Wortspiel mit folgenden Angeboten:

- Einzelspieler-Übungsmodus
- Echtzeit-Mehrspielermodus
- Tägliche Aufgabe
- Erfolgs- und Statistiksystem
- Unterstützung mehrerer Sprachen

Die App wird „wie besehen" bereitgestellt, und wir behalten uns das Recht vor, jeden Aspekt des Dienstes jederzeit zu ändern, auszusetzen oder einzustellen.'''],
    ['3. Zulässige Nutzung', '''**Erlaubt ist:**
✅ Allein oder mit Freunden spielen
✅ Deine Ergebnisse in sozialen Netzwerken teilen
✅ Die App auf mehreren Geräten nutzen (deine Daten sind lokal)
✅ An der täglichen Aufgabe teilnehmen

**NICHT erlaubt ist:**
❌ Bots oder automatisierte Tools zu verwenden
❌ Zu versuchen, zu hacken oder Schwachstellen auszunutzen
❌ Anstößige Inhalte über die Teilen-Funktionen zu verbreiten
❌ Die Identität anderer Spieler vorzutäuschen
❌ Dein Konto zu verkaufen oder zu übertragen (es gibt keine Konten, gilt aber für Daten)'''],
    ['4. Geistiges Eigentum', '''Alle Rechte an LETRIXA, einschließlich:

- App-Design
- Quellcode
- Logos und Grafiken
- Der Name „LETRIXA"
- Spielmechaniken

Gehören dem Entwickler (Manuel López) und sind durch Gesetze zum geistigen Eigentum geschützt.

**Wort-Wörterbücher:**
Die verwendeten Wörterbücher stammen aus öffentlichen und Open-Source-Quellen.'''],
    ['5. Nutzerinhalte', '''**Geteilte Ergebnisse:**
Wenn du deine Ergebnisse der täglichen Aufgabe teilst:
- Behältst du alle Rechte an deinen Inhalten
- Erteilst du uns die Erlaubnis, anonyme Statistiken anzuzeigen
- Bist du für die von dir geteilten Inhalte verantwortlich

Wir sind nicht dafür verantwortlich, wie soziale Netzwerke deine geteilten Inhalte verwenden.'''],
    ['6. Mehrspielermodus', '''**Mehrspielerregeln:**
- Sei respektvoll gegenüber anderen Spielern
- Verwende keine anstößigen Namen
- Spielräume laufen nach 24 Stunden Inaktivität ab
- Wir garantieren keine 100%ige Serververfügbarkeit

**Verbotenes Verhalten:**
- Anstößige Sprache in Benutzernamen
- Versuche, die Spiele anderer zu stören
- Verwendung von Exploits oder Hacks'''],
    ['7. Haftungsbeschränkung', '''LETRIXA wird „WIE BESEHEN" ohne jegliche Gewährleistung bereitgestellt.

**Wir sind NICHT verantwortlich für:**
- Datenverlust durch Deinstallation
- Unterbrechungen des Mehrspielerdienstes
- Inkompatibilitäten mit bestimmten Geräten
- Verlust von Serien oder Statistiken durch technische Fehler
- Indirekte oder Folgeschäden

**Nutzung auf eigenes Risiko:**
Du nutzt die App auf eigenes Risiko. Wir garantieren nicht, dass sie frei von Fehlern oder Unterbrechungen ist.'''],
    ['8. Datenschutz', '''Dein Datenschutz ist uns wichtig. Lies unsere vollständige Datenschutzerklärung, um zu verstehen:
- Welche Daten wir erheben
- Wie wir sie verwenden
- Deine Rechte nach der DSGVO

Die Datenschutzerklärung ist integraler Bestandteil dieser Bedingungen.'''],
    ['9. Änderungen', '''Wir behalten uns das Recht vor, diese Bedingungen jederzeit zu ändern.

**Über wichtige Änderungen informieren wir dich über:**
- Einen Hinweis in der App
- E-Mail (falls du eine angibst)
- Aktualisierung des Datums „Zuletzt aktualisiert"

Die fortgesetzte Nutzung der App nach Änderungen gilt als Annahme der neuen Bedingungen.'''],
    ['10. Kündigung', '''Du kannst die Nutzung von LETRIXA jederzeit beenden, indem du die App deinstallierst.

Wir können:
- Deinen Zugang sperren, wenn du gegen diese Bedingungen verstößt
- Den Dienst mit Vorankündigung einstellen
- Daten inaktiver Mehrspielerpartien löschen (>24 Std.)

**Bei der Deinstallation:**
- Werden all deine lokalen Daten gelöscht
- Verlierst du den Zugriff auf deine Statistiken und Erfolge
- Laufen die von dir erstellten Mehrspielerräume ab'''],
    ['11. Streitbeilegung', '''**Anwendbares Recht:**
Diese Bedingungen unterliegen dem spanischen Recht.

**Gerichtsstand:**
Jeder Streit wird vor den Gerichten von Ponferrada, Spanien, beigelegt.

**Mediation:**
Bevor wir vor Gericht gehen, versuchen wir, Streitigkeiten durch Mediation in gutem Glauben zu lösen.'''],
    ['12. Salvatorische Klausel', '''Sollte ein Teil dieser Bedingungen unwirksam oder undurchsetzbar sein, bleibt der Rest in vollem Umfang gültig und wirksam.'''],
    ['13. Kontakt', '''Bei Fragen zu diesen Allgemeinen Geschäftsbedingungen:

📧 E-Mail: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Entwickler: Manuel López
Standort: Ponferrada, Spanien
Version der Bedingungen: 1.0.0'''],
  ];

  // ===================== TERMS — PT-BR =====================
  static const List<List<String>> _termsPtBr = [
    ['Última atualização: 1 de janeiro de 2026', ''],
    ['1. Aceitação dos termos', '''Ao baixar, instalar ou usar o LETRIXA, você aceita estes Termos e Condições. Se não concordar, por favor não use o aplicativo.

Estes termos constituem um acordo legal entre você (o "Usuário") e o LETRIXA (o "Aplicativo").'''],
    ['2. Descrição do serviço', '''O LETRIXA é um jogo de palavras gratuito que oferece:

- Modo Treino individual
- Modo Multijogador em tempo real
- Desafio Diário
- Sistema de conquistas e estatísticas
- Suporte a vários idiomas

O aplicativo é fornecido "como está" e nos reservamos o direito de modificar, suspender ou descontinuar qualquer aspecto do serviço a qualquer momento.'''],
    ['3. Uso permitido', '''**É permitido:**
✅ Jogar sozinho ou com amigos
✅ Compartilhar seus resultados nas redes sociais
✅ Usar o app em vários dispositivos (seus dados são locais)
✅ Participar do desafio diário

**NÃO é permitido:**
❌ Usar bots ou ferramentas automatizadas
❌ Tentar hackear ou explorar vulnerabilidades
❌ Compartilhar conteúdo ofensivo usando as funções de compartilhamento
❌ Se passar por outros jogadores
❌ Vender ou transferir sua conta (não há contas, mas se aplica aos dados)'''],
    ['4. Propriedade intelectual', '''Todos os direitos do LETRIXA, incluindo:

- Design do aplicativo
- Código-fonte
- Logotipos e gráficos
- O nome "LETRIXA"
- Mecânicas do jogo

São de propriedade do desenvolvedor (Manuel López) e protegidos por leis de propriedade intelectual.

**Dicionários de palavras:**
Os dicionários utilizados vêm de fontes públicas e de código aberto.'''],
    ['5. Conteúdo do usuário', '''**Resultados compartilhados:**
Ao compartilhar seus resultados do Desafio Diário:
- Você mantém todos os direitos sobre seu conteúdo
- Você nos concede permissão para exibir estatísticas anônimas
- Você é responsável pelo conteúdo que compartilha

Não somos responsáveis por como as redes sociais usam seu conteúdo compartilhado.'''],
    ['6. Modo Multijogador', '''**Regras do multijogador:**
- Seja respeitoso com os outros jogadores
- Não use nomes ofensivos
- As salas de jogo expiram após 24 horas de inatividade
- Não garantimos disponibilidade de 100% do servidor

**Conduta proibida:**
- Linguagem ofensiva em nomes de usuário
- Tentativas de atrapalhar as partidas de outros
- Uso de exploits ou hacks'''],
    ['7. Limitação de responsabilidade', '''O LETRIXA é fornecido "COMO ESTÁ", sem garantias de qualquer tipo.

**NÃO somos responsáveis por:**
- Perda de dados devido à desinstalação
- Interrupções do serviço multijogador
- Incompatibilidades com certos dispositivos
- Perda de sequências ou estatísticas por erros técnicos
- Danos indiretos ou consequentes

**Uso por sua conta e risco:**
Você usa o app por sua conta e risco. Não garantimos que ele esteja livre de erros ou interrupções.'''],
    ['8. Privacidade', '''Sua privacidade é importante. Leia nossa Política de Privacidade completa para entender:
- Quais dados coletamos
- Como os usamos
- Seus direitos sob o GDPR

A Política de Privacidade é parte integrante destes Termos.'''],
    ['9. Modificações', '''Reservamo-nos o direito de modificar estes Termos a qualquer momento.

**Avisaremos sobre alterações importantes por meio de:**
- Aviso no app
- E-mail (se você fornecer um)
- Atualização da data "Última atualização"

O uso continuado do app após alterações constitui aceitação dos novos termos.'''],
    ['10. Rescisão', '''Você pode parar de usar o LETRIXA a qualquer momento desinstalando o app.

Podemos:
- Suspender seu acesso se você violar estes termos
- Descontinuar o serviço com aviso prévio
- Excluir dados de partidas multijogador inativas (>24h)

**Ao desinstalar:**
- Todos os seus dados locais são excluídos
- Você perde o acesso às suas estatísticas e conquistas
- As salas multijogador que você criou expiram'''],
    ['11. Resolução de disputas', '''**Lei aplicável:**
Estes termos são regidos pelas leis da Espanha.

**Jurisdição:**
Qualquer disputa será resolvida nos tribunais de Ponferrada, Espanha.

**Mediação:**
Antes de recorrer aos tribunais, tentaremos resolver disputas por meio de mediação de boa-fé.'''],
    ['12. Independência das cláusulas', '''Se qualquer parte destes Termos for considerada inválida ou inaplicável, o restante permanece em pleno vigor e efeito.'''],
    ['13. Contato', '''Para perguntas sobre estes Termos e Condições:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Desenvolvedor: Manuel López
Localização: Ponferrada, Espanha
Versão dos termos: 1.0.0'''],
  ];

  // ===================== TERMS — PT-PT =====================
  static const List<List<String>> _termsPtPt = [
    ['Última atualização: 1 de janeiro de 2026', ''],
    ['1. Aceitação dos termos', '''Ao descarregar, instalar ou usar o LETRIXA, aceitas estes Termos e Condições. Se não concordares, por favor não uses a aplicação.

Estes termos constituem um acordo legal entre ti (o "Utilizador") e o LETRIXA (a "Aplicação").'''],
    ['2. Descrição do serviço', '''O LETRIXA é um jogo de palavras gratuito que oferece:

- Modo Treino individual
- Modo Multijogador em tempo real
- Desafio Diário
- Sistema de conquistas e estatísticas
- Suporte a vários idiomas

A aplicação é fornecida "tal como está" e reservamo-nos o direito de modificar, suspender ou descontinuar qualquer aspeto do serviço a qualquer momento.'''],
    ['3. Uso permitido', '''**É permitido:**
✅ Jogar sozinho ou com amigos
✅ Partilhar os teus resultados nas redes sociais
✅ Usar a app em vários dispositivos (os teus dados são locais)
✅ Participar no desafio diário

**NÃO é permitido:**
❌ Usar bots ou ferramentas automatizadas
❌ Tentar piratear ou explorar vulnerabilidades
❌ Partilhar conteúdo ofensivo usando as funções de partilha
❌ Fazer-te passar por outros jogadores
❌ Vender ou transferir a tua conta (não há contas, mas aplica-se aos dados)'''],
    ['4. Propriedade intelectual', '''Todos os direitos do LETRIXA, incluindo:

- Design da aplicação
- Código-fonte
- Logótipos e gráficos
- O nome "LETRIXA"
- Mecânicas do jogo

São propriedade do programador (Manuel López) e estão protegidos por leis de propriedade intelectual.

**Dicionários de palavras:**
Os dicionários utilizados provêm de fontes públicas e de código aberto.'''],
    ['5. Conteúdo do utilizador', '''**Resultados partilhados:**
Ao partilhar os teus resultados do Desafio Diário:
- Conservas todos os direitos sobre o teu conteúdo
- Concedes-nos permissão para mostrar estatísticas anónimas
- És responsável pelo conteúdo que partilhas

Não somos responsáveis pela forma como as redes sociais usam o teu conteúdo partilhado.'''],
    ['6. Modo Multijogador', '''**Regras do multijogador:**
- Sê respeitoso com os outros jogadores
- Não uses nomes ofensivos
- As salas de jogo expiram após 24 horas de inatividade
- Não garantimos disponibilidade de 100% do servidor

**Conduta proibida:**
- Linguagem ofensiva em nomes de utilizador
- Tentativas de perturbar as partidas de outros
- Uso de exploits ou hacks'''],
    ['7. Limitação de responsabilidade', '''O LETRIXA é fornecido "TAL COMO ESTÁ", sem garantias de qualquer tipo.

**NÃO somos responsáveis por:**
- Perda de dados devido à desinstalação
- Interrupções do serviço multijogador
- Incompatibilidades com certos dispositivos
- Perda de sequências ou estatísticas por erros técnicos
- Danos indiretos ou consequentes

**Uso por tua conta e risco:**
Usas a app por tua conta e risco. Não garantimos que esteja livre de erros ou interrupções.'''],
    ['8. Privacidade', '''A tua privacidade é importante. Lê a nossa Política de Privacidade completa para compreenderes:
- Que dados recolhemos
- Como os usamos
- Os teus direitos ao abrigo do RGPD

A Política de Privacidade é parte integrante destes Termos.'''],
    ['9. Modificações', '''Reservamo-nos o direito de modificar estes Termos a qualquer momento.

**Iremos notificar-te de alterações importantes através de:**
- Aviso na app
- E-mail (se forneceres um)
- Atualização da data "Última atualização"

O uso continuado da app após alterações constitui aceitação dos novos termos.'''],
    ['10. Rescisão', '''Podes deixar de usar o LETRIXA a qualquer momento desinstalando a app.

Podemos:
- Suspender o teu acesso se violares estes termos
- Descontinuar o serviço com aviso prévio
- Eliminar dados de partidas multijogador inativas (>24h)

**Ao desinstalar:**
- Todos os teus dados locais são eliminados
- Perdes o acesso às tuas estatísticas e conquistas
- As salas multijogador que criaste expiram'''],
    ['11. Resolução de litígios', '''**Lei aplicável:**
Estes termos regem-se pelas leis de Espanha.

**Jurisdição:**
Qualquer litígio será resolvido nos tribunais de Ponferrada, Espanha.

**Mediação:**
Antes de recorrer aos tribunais, tentaremos resolver litígios através de mediação de boa-fé.'''],
    ['12. Divisibilidade', '''Se alguma parte destes Termos for considerada inválida ou inaplicável, o restante permanece em pleno vigor e efeito.'''],
    ['13. Contacto', '''Para questões sobre estes Termos e Condições:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Programador: Manuel López
Localização: Ponferrada, Espanha
Versão dos termos: 1.0.0'''],
  ];

  // ===================== TERMS — IT =====================
  static const List<List<String>> _termsIt = [
    ['Ultimo aggiornamento: 1 gennaio 2026', ''],
    ['1. Accettazione dei termini', '''Scaricando, installando o usando LETRIXA, accetti questi Termini e Condizioni. Se non sei d'accordo, ti preghiamo di non usare l'app.

Questi termini costituiscono un accordo legale tra te (l'"Utente") e LETRIXA (l'"App").'''],
    ['2. Descrizione del servizio', '''LETRIXA è un gioco di parole gratuito che offre:

- Modalità Allenamento individuale
- Modalità Multigiocatore in tempo reale
- Sfida quotidiana
- Sistema di obiettivi e statistiche
- Supporto per più lingue

L'app è fornita "così com'è" e ci riserviamo il diritto di modificare, sospendere o interrompere qualsiasi aspetto del servizio in qualsiasi momento.'''],
    ['3. Uso consentito', '''**È consentito:**
✅ Giocare da soli o con amici
✅ Condividere i tuoi risultati sui social
✅ Usare l'app su più dispositivi (i tuoi dati sono locali)
✅ Partecipare alla sfida quotidiana

**NON è consentito:**
❌ Usare bot o strumenti automatizzati
❌ Tentare di hackerare o sfruttare vulnerabilità
❌ Condividere contenuti offensivi tramite le funzioni di condivisione
❌ Spacciarsi per altri giocatori
❌ Vendere o trasferire il tuo account (non ci sono account, ma vale per i dati)'''],
    ['4. Proprietà intellettuale', '''Tutti i diritti di LETRIXA, inclusi:

- Design dell'app
- Codice sorgente
- Loghi e grafiche
- Il nome "LETRIXA"
- Le meccaniche di gioco

Sono di proprietà dello sviluppatore (Manuel López) e protetti dalle leggi sulla proprietà intellettuale.

**Dizionari di parole:**
I dizionari utilizzati provengono da fonti pubbliche e open source.'''],
    ['5. Contenuti dell\'utente', '''**Risultati condivisi:**
Condividendo i risultati della Sfida quotidiana:
- Mantieni tutti i diritti sui tuoi contenuti
- Ci concedi il permesso di mostrare statistiche anonime
- Sei responsabile dei contenuti che condividi

Non siamo responsabili di come i social usano i tuoi contenuti condivisi.'''],
    ['6. Modalità Multigiocatore', '''**Regole del multigiocatore:**
- Sii rispettoso verso gli altri giocatori
- Non usare nomi offensivi
- Le stanze di gioco scadono dopo 24 ore di inattività
- Non garantiamo la disponibilità del server al 100%

**Condotta vietata:**
- Linguaggio offensivo nei nomi utente
- Tentativi di disturbare le partite altrui
- Uso di exploit o hack'''],
    ['7. Limitazione di responsabilità', '''LETRIXA è fornito "COSÌ COM'È" senza garanzie di alcun tipo.

**NON siamo responsabili di:**
- Perdita di dati a causa della disinstallazione
- Interruzioni del servizio multigiocatore
- Incompatibilità con determinati dispositivi
- Perdita di serie o statistiche per errori tecnici
- Danni indiretti o consequenziali

**Uso a tuo rischio:**
Usi l'app a tuo rischio. Non garantiamo che sia priva di errori o interruzioni.'''],
    ['8. Privacy', '''La tua privacy è importante. Leggi la nostra Informativa sulla privacy completa per capire:
- Quali dati raccogliamo
- Come li usiamo
- I tuoi diritti ai sensi del GDPR

L'Informativa sulla privacy è parte integrante di questi Termini.'''],
    ['9. Modifiche', '''Ci riserviamo il diritto di modificare questi Termini in qualsiasi momento.

**Ti informeremo delle modifiche importanti tramite:**
- Un avviso nell'app
- E-mail (se ne fornisci una)
- Aggiornamento della data "Ultimo aggiornamento"

L'uso continuato dell'app dopo le modifiche costituisce accettazione dei nuovi termini.'''],
    ['10. Risoluzione', '''Puoi smettere di usare LETRIXA in qualsiasi momento disinstallando l'app.

Possiamo:
- Sospendere il tuo accesso se violi questi termini
- Interrompere il servizio con preavviso
- Eliminare i dati delle partite multigiocatore inattive (>24h)

**Alla disinstallazione:**
- Tutti i tuoi dati locali vengono eliminati
- Perdi l'accesso a statistiche e obiettivi
- Le stanze multigiocatore che hai creato scadono'''],
    ['11. Risoluzione delle controversie', '''**Legge applicabile:**
Questi termini sono regolati dalle leggi spagnole.

**Foro competente:**
Qualsiasi controversia sarà risolta presso i tribunali di Ponferrada, Spagna.

**Mediazione:**
Prima di ricorrere ai tribunali, cercheremo di risolvere le controversie tramite mediazione in buona fede.'''],
    ['12. Clausola salvatoria', '''Se una parte di questi Termini è ritenuta non valida o inapplicabile, il resto rimane pienamente valido ed efficace.'''],
    ['13. Contatti', '''Per domande su questi Termini e Condizioni:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Sviluppatore: Manuel López
Località: Ponferrada, Spagna
Versione dei termini: 1.0.0'''],
  ];

  // ===================== TERMS — NL =====================
  static const List<List<String>> _termsNl = [
    ['Laatst bijgewerkt: 1 januari 2026', ''],
    ['1. Aanvaarding van de voorwaarden', '''Door LETRIXA te downloaden, installeren of gebruiken, aanvaard je deze Algemene Voorwaarden. Als je niet akkoord gaat, gebruik de app dan niet.

Deze voorwaarden vormen een juridische overeenkomst tussen jou (de "Gebruiker") en LETRIXA (de "App").'''],
    ['2. Beschrijving van de dienst', '''LETRIXA is een gratis woordspel dat het volgende biedt:

- Solo-oefenmodus
- Realtime multiplayer-modus
- Dagelijkse uitdaging
- Systeem voor prestaties en statistieken
- Ondersteuning voor meerdere talen

De app wordt "as is" geleverd en we behouden ons het recht voor om elk aspect van de dienst op elk moment te wijzigen, op te schorten of stop te zetten.'''],
    ['3. Toegestaan gebruik', '''**Toegestaan is:**
✅ Solo of met vrienden spelen
✅ Je resultaten op sociale media delen
✅ De app op meerdere apparaten gebruiken (je gegevens zijn lokaal)
✅ Deelnemen aan de dagelijkse uitdaging

**NIET toegestaan is:**
❌ Bots of geautomatiseerde tools gebruiken
❌ Proberen te hacken of kwetsbaarheden te misbruiken
❌ Aanstootgevende inhoud delen via de deelfuncties
❌ Je voordoen als andere spelers
❌ Je account verkopen of overdragen (er zijn geen accounts, maar dit geldt voor gegevens)'''],
    ['4. Intellectueel eigendom', '''Alle rechten op LETRIXA, waaronder:

- Het ontwerp van de app
- De broncode
- Logo's en afbeeldingen
- De naam "LETRIXA"
- De spelmechanismen

Zijn eigendom van de ontwikkelaar (Manuel López) en beschermd door wetten op intellectueel eigendom.

**Woordenboeken:**
De gebruikte woordenboeken zijn afkomstig uit openbare en opensourcebronnen.'''],
    ['5. Gebruikersinhoud', '''**Gedeelde resultaten:**
Wanneer je je resultaten van de Dagelijkse uitdaging deelt:
- Behoud je alle rechten op je inhoud
- Geef je ons toestemming om anonieme statistieken te tonen
- Ben je verantwoordelijk voor de inhoud die je deelt

Wij zijn niet verantwoordelijk voor hoe sociale media je gedeelde inhoud gebruiken.'''],
    ['6. Multiplayer-modus', '''**Multiplayerregels:**
- Wees respectvol tegenover andere spelers
- Gebruik geen aanstootgevende namen
- Spelkamers verlopen na 24 uur inactiviteit
- We garanderen geen 100% serverbeschikbaarheid

**Verboden gedrag:**
- Aanstootgevende taal in gebruikersnamen
- Pogingen om de spellen van anderen te verstoren
- Gebruik van exploits of hacks'''],
    ['7. Beperking van aansprakelijkheid', '''LETRIXA wordt "AS IS" geleverd zonder enige garantie.

**We zijn NIET verantwoordelijk voor:**
- Gegevensverlies door verwijderen van de app
- Onderbrekingen van de multiplayerdienst
- Incompatibiliteit met bepaalde apparaten
- Verlies van reeksen of statistieken door technische fouten
- Indirecte of gevolgschade

**Gebruik op eigen risico:**
Je gebruikt de app op eigen risico. We garanderen niet dat deze vrij is van fouten of onderbrekingen.'''],
    ['8. Privacy', '''Je privacy is belangrijk. Lees ons volledige Privacybeleid om te begrijpen:
- Welke gegevens we verzamelen
- Hoe we ze gebruiken
- Je rechten onder de AVG

Het Privacybeleid maakt integraal deel uit van deze Voorwaarden.'''],
    ['9. Wijzigingen', '''We behouden ons het recht voor om deze Voorwaarden op elk moment te wijzigen.

**We stellen je op de hoogte van belangrijke wijzigingen via:**
- Een melding in de app
- E-mail (als je er een opgeeft)
- Het bijwerken van de datum "Laatst bijgewerkt"

Voortgezet gebruik van de app na wijzigingen geldt als aanvaarding van de nieuwe voorwaarden.'''],
    ['10. Beëindiging', '''Je kunt op elk moment stoppen met het gebruik van LETRIXA door de app te verwijderen.

Wij kunnen:
- Je toegang opschorten als je deze voorwaarden schendt
- De dienst met voorafgaande kennisgeving stopzetten
- Gegevens van inactieve multiplayer-spellen verwijderen (>24 u)

**Bij verwijderen:**
- Worden al je lokale gegevens gewist
- Verlies je toegang tot je statistieken en prestaties
- Verlopen de multiplayerkamers die je hebt gemaakt'''],
    ['11. Geschillenbeslechting', '''**Toepasselijk recht:**
Deze voorwaarden worden beheerst door het Spaanse recht.

**Bevoegdheid:**
Elk geschil wordt beslecht door de rechtbanken van Ponferrada, Spanje.

**Bemiddeling:**
Voordat we naar de rechter stappen, proberen we geschillen op te lossen via bemiddeling te goeder trouw.'''],
    ['12. Scheidbaarheid', '''Als een deel van deze Voorwaarden ongeldig of niet-afdwingbaar wordt bevonden, blijft de rest volledig van kracht.'''],
    ['13. Contact', '''Voor vragen over deze Algemene Voorwaarden:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Ontwikkelaar: Manuel López
Locatie: Ponferrada, Spanje
Versie van de voorwaarden: 1.0.0'''],
  ];

  // ===================== TERMS — ID =====================
  static const List<List<String>> _termsId = [
    ['Terakhir diperbarui: 1 Januari 2026', ''],
    ['1. Penerimaan ketentuan', '''Dengan mengunduh, memasang, atau menggunakan LETRIXA, kamu menerima Syarat dan Ketentuan ini. Jika tidak setuju, jangan gunakan aplikasi ini.

Ketentuan ini merupakan perjanjian hukum antara kamu ("Pengguna") dan LETRIXA ("Aplikasi").'''],
    ['2. Deskripsi layanan', '''LETRIXA adalah permainan kata gratis yang menawarkan:

- Mode Latihan individu
- Mode Multipemain real-time
- Tantangan Harian
- Sistem pencapaian dan statistik
- Dukungan untuk beberapa bahasa

Aplikasi disediakan "apa adanya" dan kami berhak mengubah, menangguhkan, atau menghentikan aspek apa pun dari layanan kapan saja.'''],
    ['3. Penggunaan yang diizinkan', '''**Diizinkan:**
✅ Bermain sendiri atau dengan teman
✅ Membagikan hasilmu di media sosial
✅ Menggunakan aplikasi di beberapa perangkat (datamu bersifat lokal)
✅ Mengikuti tantangan harian

**TIDAK diizinkan:**
❌ Menggunakan bot atau alat otomatis
❌ Mencoba meretas atau mengeksploitasi kerentanan
❌ Membagikan konten ofensif menggunakan fitur berbagi
❌ Menyamar sebagai pemain lain
❌ Menjual atau mentransfer akunmu (tidak ada akun, tetapi berlaku untuk data)'''],
    ['4. Kekayaan intelektual', '''Semua hak LETRIXA, termasuk:

- Desain aplikasi
- Kode sumber
- Logo dan grafik
- Nama "LETRIXA"
- Mekanika permainan

Adalah milik pengembang (Manuel López) dan dilindungi oleh undang-undang kekayaan intelektual.

**Kamus kata:**
Kamus yang digunakan berasal dari sumber publik dan open source.'''],
    ['5. Konten pengguna', '''**Hasil yang dibagikan:**
Saat membagikan hasil Tantangan Harianmu:
- Kamu tetap memiliki semua hak atas kontenmu
- Kamu memberi kami izin untuk menampilkan statistik anonim
- Kamu bertanggung jawab atas konten yang kamu bagikan

Kami tidak bertanggung jawab atas cara media sosial menggunakan konten yang kamu bagikan.'''],
    ['6. Mode Multipemain', '''**Aturan multipemain:**
- Hormati pemain lain
- Jangan gunakan nama yang ofensif
- Ruang permainan kedaluwarsa setelah 24 jam tidak aktif
- Kami tidak menjamin ketersediaan server 100%

**Perilaku terlarang:**
- Bahasa ofensif dalam nama pengguna
- Upaya mengganggu permainan orang lain
- Penggunaan exploit atau hack'''],
    ['7. Pembatasan tanggung jawab', '''LETRIXA disediakan "APA ADANYA" tanpa jaminan apa pun.

**Kami TIDAK bertanggung jawab atas:**
- Kehilangan data karena penghapusan instalasi
- Gangguan layanan multipemain
- Ketidakcocokan dengan perangkat tertentu
- Hilangnya rentetan atau statistik karena kesalahan teknis
- Kerugian tidak langsung atau konsekuensial

**Penggunaan atas risiko sendiri:**
Kamu menggunakan aplikasi atas risiko sendiri. Kami tidak menjamin aplikasi bebas dari kesalahan atau gangguan.'''],
    ['8. Privasi', '''Privasimu penting. Baca Kebijakan Privasi lengkap kami untuk memahami:
- Data apa yang kami kumpulkan
- Bagaimana kami menggunakannya
- Hakmu berdasarkan GDPR

Kebijakan Privasi merupakan bagian tak terpisahkan dari Ketentuan ini.'''],
    ['9. Perubahan', '''Kami berhak mengubah Ketentuan ini kapan saja.

**Kami akan memberi tahu perubahan penting melalui:**
- Pemberitahuan di aplikasi
- Email (jika kamu memberikannya)
- Pembaruan tanggal "Terakhir diperbarui"

Penggunaan aplikasi yang berkelanjutan setelah perubahan merupakan penerimaan ketentuan baru.'''],
    ['10. Penghentian', '''Kamu dapat berhenti menggunakan LETRIXA kapan saja dengan menghapus instalasi aplikasi.

Kami dapat:
- Menangguhkan aksesmu jika kamu melanggar ketentuan ini
- Menghentikan layanan dengan pemberitahuan sebelumnya
- Menghapus data permainan multipemain yang tidak aktif (>24 jam)

**Saat menghapus instalasi:**
- Semua data lokalmu dihapus
- Kamu kehilangan akses ke statistik dan pencapaianmu
- Ruang multipemain yang kamu buat kedaluwarsa'''],
    ['11. Penyelesaian sengketa', '''**Hukum yang berlaku:**
Ketentuan ini diatur oleh hukum Spanyol.

**Yurisdiksi:**
Setiap sengketa akan diselesaikan di pengadilan Ponferrada, Spanyol.

**Mediasi:**
Sebelum ke pengadilan, kami akan berupaya menyelesaikan sengketa melalui mediasi dengan itikad baik.'''],
    ['12. Keterpisahan', '''Jika ada bagian dari Ketentuan ini yang dianggap tidak sah atau tidak dapat diberlakukan, sisanya tetap berlaku sepenuhnya.'''],
    ['13. Kontak', '''Untuk pertanyaan tentang Syarat dan Ketentuan ini:

📧 Email: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Pengembang: Manuel López
Lokasi: Ponferrada, Spanyol
Versi ketentuan: 1.0.0'''],
  ];

  // ===================== TERMS — TR =====================
  static const List<List<String>> _termsTr = [
    ['Son güncelleme: 1 Ocak 2026', ''],
    ['1. Koşulların kabulü', '''LETRIXA'yı indirerek, kurarak veya kullanarak bu Şartlar ve Koşulları kabul edersin. Kabul etmiyorsan lütfen uygulamayı kullanma.

Bu şartlar, seninle (the "Kullanıcı") LETRIXA (the "Uygulama") arasında yasal bir anlaşma oluşturur.'''],
    ['2. Hizmet açıklaması', '''LETRIXA, aşağıdakileri sunan ücretsiz bir kelime oyunudur:

- Bireysel Alıştırma modu
- Gerçek zamanlı Çok Oyunculu mod
- Günlük Görev
- Başarım ve istatistik sistemi
- Birden çok dil desteği

Uygulama "olduğu gibi" sağlanır ve hizmetin herhangi bir yönünü dilediğimiz zaman değiştirme, askıya alma veya durdurma hakkını saklı tutarız.'''],
    ['3. İzin verilen kullanım', '''**İzin verilenler:**
✅ Tek başına veya arkadaşlarla oynamak
✅ Sonuçlarını sosyal medyada paylaşmak
✅ Uygulamayı birden çok cihazda kullanmak (verilerin yereldir)
✅ Günlük göreve katılmak

**İzin verilmeyenler:**
❌ Bot veya otomatik araçlar kullanmak
❌ Hacklemeye veya güvenlik açıklarını istismar etmeye çalışmak
❌ Paylaşım işlevlerini kullanarak saldırgan içerik paylaşmak
❌ Başka oyuncuların kimliğine bürünmek
❌ Hesabını satmak veya devretmek (hesap yoktur ama veriler için geçerlidir)'''],
    ['4. Fikri mülkiyet', '''LETRIXA'nın tüm hakları, şunlar dahil:

- Uygulama tasarımı
- Kaynak kodu
- Logolar ve grafikler
- "LETRIXA" adı
- Oyun mekanikleri

Geliştiriciye (Manuel López) aittir ve fikri mülkiyet yasalarıyla korunur.

**Kelime sözlükleri:**
Kullanılan sözlükler kamuya açık ve açık kaynak kaynaklardan gelir.'''],
    ['5. Kullanıcı içeriği', '''**Paylaşılan sonuçlar:**
Günlük Görev sonuçlarını paylaştığında:
- İçeriğinin tüm haklarını korursun
- Anonim istatistikleri göstermemiz için bize izin verirsin
- Paylaştığın içerikten sen sorumlusun

Sosyal medyanın paylaştığın içeriği nasıl kullandığından sorumlu değiliz.'''],
    ['6. Çok Oyunculu mod', '''**Çok oyunculu kuralları:**
- Diğer oyunculara saygılı ol
- Saldırgan adlar kullanma
- Oyun odaları 24 saatlik hareketsizlikten sonra sona erer
- Sunucunun %100 kullanılabilirliğini garanti etmeyiz

**Yasak davranışlar:**
- Kullanıcı adlarında saldırgan dil
- Başkalarının oyunlarını bozmaya çalışmak
- Exploit veya hack kullanımı'''],
    ['7. Sorumluluğun sınırlandırılması', '''LETRIXA, hiçbir türden garanti olmaksızın "OLDUĞU GİBİ" sağlanır.

**Şunlardan sorumlu DEĞİLİZ:**
- Kaldırma nedeniyle veri kaybı
- Çok oyunculu hizmet kesintileri
- Belirli cihazlarla uyumsuzluklar
- Teknik hatalar nedeniyle seri veya istatistik kaybı
- Dolaylı veya sonuçsal zararlar

**Kendi sorumluluğunda kullanım:**
Uygulamayı kendi sorumluluğunda kullanırsın. Hatasız veya kesintisiz olduğunu garanti etmeyiz.'''],
    ['8. Gizlilik', '''Gizliliğin önemlidir. Şunları anlamak için tam Gizlilik Politikamızı oku:
- Hangi verileri topladığımızı
- Bunları nasıl kullandığımızı
- GDPR kapsamındaki haklarını

Gizlilik Politikası bu Şartların ayrılmaz bir parçasıdır.'''],
    ['9. Değişiklikler', '''Bu Şartları dilediğimiz zaman değiştirme hakkını saklı tutarız.

**Önemli değişiklikleri şu yollarla bildiririz:**
- Uygulama içi bildirim
- E-posta (bir tane sağlarsan)
- "Son güncelleme" tarihinin güncellenmesi

Değişikliklerden sonra uygulamanın kullanılmaya devam edilmesi yeni şartların kabulü anlamına gelir.'''],
    ['10. Fesih', '''LETRIXA'yı uygulamayı kaldırarak dilediğin zaman kullanmayı bırakabilirsin.

Biz:
- Bu şartları ihlal edersen erişimini askıya alabiliriz
- Hizmeti önceden bildirimle durdurabiliriz
- Etkin olmayan çok oyunculu oyunların verilerini silebiliriz (>24 saat)

**Uygulamayı kaldırdığında:**
- Tüm yerel verilerin silinir
- İstatistiklerine ve başarımlarına erişimi kaybedersin
- Oluşturduğun çok oyunculu odalar sona erer'''],
    ['11. Uyuşmazlık çözümü', '''**Uygulanacak hukuk:**
Bu şartlar İspanya yasalarına tabidir.

**Yetki:**
Her türlü uyuşmazlık Ponferrada, İspanya mahkemelerinde çözülecektir.

**Arabuluculuk:**
Mahkemeye gitmeden önce uyuşmazlıkları iyi niyetli arabuluculukla çözmeye çalışırız.'''],
    ['12. Bölünebilirlik', '''Bu Şartların herhangi bir bölümü geçersiz veya uygulanamaz bulunursa, geri kalanı tam olarak yürürlükte kalır.'''],
    ['13. İletişim', '''Bu Şartlar ve Koşullar hakkında sorular için:

📧 E-posta: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Geliştirici: Manuel López
Konum: Ponferrada, İspanya
Şartlar sürümü: 1.0.0'''],
  ];

  // ===================== TERMS — PL =====================
  static const List<List<String>> _termsPl = [
    ['Ostatnia aktualizacja: 1 stycznia 2026', ''],
    ['1. Akceptacja warunków', '''Pobierając, instalując lub używając LETRIXA, akceptujesz niniejszy Regulamin. Jeśli się nie zgadzasz, nie korzystaj z aplikacji.

Niniejszy regulamin stanowi umowę prawną między Tobą („Użytkownikiem") a LETRIXA („Aplikacją").'''],
    ['2. Opis usługi', '''LETRIXA to darmowa gra słowna, która oferuje:

- Tryb Treningu solo
- Tryb Wieloosobowy w czasie rzeczywistym
- Codzienne wyzwanie
- System osiągnięć i statystyk
- Obsługę wielu języków

Aplikacja jest dostarczana „tak jak jest", a my zastrzegamy sobie prawo do modyfikowania, zawieszania lub zaprzestania dowolnego aspektu usługi w dowolnym momencie.'''],
    ['3. Dozwolone użycie', '''**Dozwolone jest:**
✅ Granie solo lub ze znajomymi
✅ Udostępnianie wyników w mediach społecznościowych
✅ Korzystanie z aplikacji na wielu urządzeniach (Twoje dane są lokalne)
✅ Udział w codziennym wyzwaniu

**NIE jest dozwolone:**
❌ Używanie botów lub narzędzi automatycznych
❌ Próby włamania lub wykorzystania luk w zabezpieczeniach
❌ Udostępnianie obraźliwych treści za pomocą funkcji udostępniania
❌ Podszywanie się pod innych graczy
❌ Sprzedaż lub przekazywanie konta (nie ma kont, ale dotyczy to danych)'''],
    ['4. Własność intelektualna', '''Wszystkie prawa do LETRIXA, w tym:

- Projekt aplikacji
- Kod źródłowy
- Logotypy i grafika
- Nazwa „LETRIXA"
- Mechanika gry

Należą do dewelopera (Manuel López) i są chronione prawem własności intelektualnej.

**Słowniki wyrazów:**
Używane słowniki pochodzą ze źródeł publicznych i open source.'''],
    ['5. Treści użytkownika', '''**Udostępniane wyniki:**
Udostępniając wyniki Codziennego wyzwania:
- Zachowujesz wszelkie prawa do swoich treści
- Udzielasz nam zgody na wyświetlanie anonimowych statystyk
- Odpowiadasz za udostępniane treści

Nie odpowiadamy za to, jak media społecznościowe wykorzystują Twoje udostępnione treści.'''],
    ['6. Tryb Wieloosobowy', '''**Zasady gry wieloosobowej:**
- Szanuj innych graczy
- Nie używaj obraźliwych nazw
- Pokoje gry wygasają po 24 godzinach bezczynności
- Nie gwarantujemy 100% dostępności serwera

**Zabronione zachowania:**
- Obraźliwy język w nazwach użytkowników
- Próby zakłócania gier innych
- Używanie exploitów lub hacków'''],
    ['7. Ograniczenie odpowiedzialności', '''LETRIXA jest dostarczana „TAK JAK JEST", bez jakichkolwiek gwarancji.

**NIE ponosimy odpowiedzialności za:**
- Utratę danych z powodu odinstalowania
- Przerwy w usłudze wieloosobowej
- Niezgodności z niektórymi urządzeniami
- Utratę serii lub statystyk z powodu błędów technicznych
- Szkody pośrednie lub wtórne

**Korzystanie na własne ryzyko:**
Korzystasz z aplikacji na własne ryzyko. Nie gwarantujemy, że jest wolna od błędów lub przerw.'''],
    ['8. Prywatność', '''Twoja prywatność jest ważna. Przeczytaj naszą pełną Politykę prywatności, aby zrozumieć:
- Jakie dane zbieramy
- Jak ich używamy
- Twoje prawa wynikające z RODO

Polityka prywatności stanowi integralną część niniejszego Regulaminu.'''],
    ['9. Zmiany', '''Zastrzegamy sobie prawo do zmiany niniejszego Regulaminu w dowolnym momencie.

**O istotnych zmianach powiadomimy Cię poprzez:**
- Powiadomienie w aplikacji
- E-mail (jeśli go podasz)
- Aktualizację daty „Ostatnia aktualizacja"

Dalsze korzystanie z aplikacji po zmianach oznacza akceptację nowych warunków.'''],
    ['10. Rozwiązanie', '''Możesz przestać korzystać z LETRIXA w dowolnym momencie, odinstalowując aplikację.

Możemy:
- Zawiesić Twój dostęp, jeśli naruszysz niniejszy regulamin
- Zaprzestać świadczenia usługi z wcześniejszym powiadomieniem
- Usunąć dane nieaktywnych gier wieloosobowych (>24 h)

**Po odinstalowaniu:**
- Wszystkie Twoje dane lokalne zostają usunięte
- Tracisz dostęp do swoich statystyk i osiągnięć
- Pokoje wieloosobowe, które utworzyłeś, wygasają'''],
    ['11. Rozwiązywanie sporów', '''**Prawo właściwe:**
Niniejszy regulamin podlega prawu hiszpańskiemu.

**Jurysdykcja:**
Wszelkie spory będą rozstrzygane przez sądy w Ponferrada, Hiszpania.

**Mediacja:**
Przed skierowaniem sprawy do sądu spróbujemy rozwiązać spory w drodze mediacji w dobrej wierze.'''],
    ['12. Rozdzielność', '''Jeśli jakakolwiek część niniejszego Regulaminu zostanie uznana za nieważną lub niewykonalną, pozostała część pozostaje w pełni obowiązująca.'''],
    ['13. Kontakt', '''W przypadku pytań dotyczących niniejszego Regulaminu:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.app/

Deweloper: Manuel López
Lokalizacja: Ponferrada, Hiszpania
Wersja regulaminu: 1.0.0'''],
  ];
}
