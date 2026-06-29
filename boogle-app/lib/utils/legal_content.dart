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
    ['Última actualización: 1 de enero de 2026', ''],
    ['1. Información que recopilamos', '''LETRIXA es un juego de palabras que respeta tu privacidad. Recopilamos únicamente la información mínima necesaria para que el juego funcione correctamente:

**Información almacenada localmente en tu dispositivo:**
- Nombre de jugador y avatar seleccionado
- Estadísticas de juego (palabras encontradas, puntuaciones, rachas)
- Logros desbloqueados
- Preferencias de idioma, audio y configuración
- Progreso del tutorial
- Resultados del reto diario

**Información procesada temporalmente:**
- Al jugar en modo multijugador, tu ID de sala y tablero de juego se almacenan temporalmente en nuestro servidor (Supabase) para permitir el juego en tiempo real
- Esta información se elimina automáticamente después de 24 horas de inactividad

**NO recopilamos:**
- Dirección de correo electrónico
- Número de teléfono
- Ubicación GPS precisa
- Datos de contactos
- Información personal identificable'''],
    ['2. Cómo usamos tu información', '''Usamos la información recopilada exclusivamente para:

- Proporcionar funcionalidad del juego (guardar progreso, estadísticas)
- Facilitar partidas multijugador en tiempo real
- Recordar tus preferencias de configuración
- Mejorar la experiencia de juego

NO usamos tu información para:
- Publicidad dirigida
- Venta a terceros
- Perfilado de usuario
- Marketing'''],
    ['3. Almacenamiento de datos', '''**Almacenamiento local:**
Todos tus datos personales (nombre, estadísticas, logros, preferencias) se almacenan ÚNICAMENTE en tu dispositivo. Si desinstalas la app, estos datos se eliminan.

**Almacenamiento en servidor (Supabase):**
Solo para partidas multijugador:
- ID de sala temporal
- Tablero de juego actual
- Lista de jugadores en la sala
- Estado de la partida

Estos datos se eliminan automáticamente después de 24 horas de inactividad.'''],
    ['4. Compartir información', '''NO compartimos, vendemos ni alquilamos tu información personal a terceros.

**Excepción:** Al compartir tus resultados del Reto Diario en redes sociales usando el botón "Compartir", compartes únicamente:
- Tu resultado (número de intentos)
- Patrón de colores (🟩🟨🟥)
- Esta acción es VOLUNTARIA y controlada por ti'''],
    ['5. Servicios de terceros', '''LETRIXA utiliza los siguientes servicios de terceros:

**Supabase (Backend para multijugador):**
- Política de privacidad: https://supabase.com/privacy
- Ubicación de servidores: Estados Unidos
- Solo almacena datos temporales de partidas multijugador

**Notificaciones locales:**
- Las notificaciones se generan localmente en tu dispositivo
- No enviamos datos a servidores externos'''],
    ['6. Derechos del usuario (GDPR)', '''Si te encuentras en la Unión Europea, tienes los siguientes derechos:

✅ **Derecho de acceso:** Puedes ver todos tus datos en la sección Perfil
✅ **Derecho de rectificación:** Puedes cambiar tu nombre/avatar en Perfil
✅ **Derecho de supresión:** Desinstalar la app elimina todos tus datos locales
✅ **Derecho de portabilidad:** Puedes exportar tus estadísticas (función disponible en Perfil)
✅ **Derecho de oposición:** Puedes desactivar notificaciones en Ajustes

Para ejercer estos derechos o hacer consultas: letrixagame@gmail.com'''],
    ['7. Seguridad', '''Tomamos medidas razonables para proteger tu información:

- Datos locales protegidos por el sistema de seguridad de tu dispositivo
- Conexión segura (HTTPS) con nuestro servidor
- No almacenamos contraseñas (no hay sistema de login)
- Datos de partidas multijugador cifrados en tránsito'''],
    ['8. Usuarios menores de edad', '''LETRIXA es apropiado para todas las edades. No recopilamos intencionalmente información personal de menores de 13 años.

Si eres padre/madre/tutor y crees que tu hijo nos ha proporcionado información personal, contáctanos en letrixagame@gmail.com para eliminarla.'''],
    ['9. Cambios a esta política', '''Podemos actualizar esta Política de Privacidad ocasionalmente. Te notificaremos de cambios importantes mediante:

- Aviso en la app
- Nueva solicitud de consentimiento si los cambios afectan tus derechos

Versión actual: 1.0.0
Fecha de última actualización: 1 de enero de 2026'''],
    ['10. Contacto', '''Si tienes preguntas sobre esta Política de Privacidad o sobre cómo manejamos tus datos:

📧 Email: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Desarrollador: Manuel López
Ubicación: Ponferrada, España'''],
  ];

  // ===================== PRIVACY — EN =====================
  static const List<List<String>> _privacyEn = [
    ['Last updated: 1 January 2026', ''],
    ['1. Information we collect', '''LETRIXA is a word game that respects your privacy. We collect only the minimum information needed for the game to work properly:

**Information stored locally on your device:**
- Player name and selected avatar
- Game stats (words found, scores, streaks)
- Unlocked achievements
- Language, audio and configuration preferences
- Tutorial progress
- Daily challenge results

**Temporarily processed information:**
- When playing multiplayer, your room ID and game board are stored temporarily on our server (Supabase) to enable real-time play
- This information is deleted automatically after 24 hours of inactivity

**We do NOT collect:**
- Email address
- Phone number
- Precise GPS location
- Contact data
- Personally identifiable information'''],
    ['2. How we use your information', '''We use the information we collect solely to:

- Provide game functionality (save progress, stats)
- Enable real-time multiplayer games
- Remember your configuration preferences
- Improve the gameplay experience

We do NOT use your information for:
- Targeted advertising
- Sale to third parties
- User profiling
- Marketing'''],
    ['3. Data storage', '''**Local storage:**
All your personal data (name, stats, achievements, preferences) is stored ONLY on your device. If you uninstall the app, this data is deleted.

**Server storage (Supabase):**
Only for multiplayer games:
- Temporary room ID
- Current game board
- List of players in the room
- Match status

This data is deleted automatically after 24 hours of inactivity.'''],
    ['4. Sharing information', '''We do NOT share, sell or rent your personal information to third parties.

**Exception:** When you share your Daily Challenge results on social media using the "Share" button, you share only:
- Your result (number of attempts)
- Colour pattern (🟩🟨🟥)
- This action is VOLUNTARY and controlled by you'''],
    ['5. Third-party services', '''LETRIXA uses the following third-party services:

**Supabase (Multiplayer backend):**
- Privacy policy: https://supabase.com/privacy
- Server location: United States
- Only stores temporary multiplayer match data

**Local notifications:**
- Notifications are generated locally on your device
- We do not send data to external servers'''],
    ['6. User rights (GDPR)', '''If you are in the European Union, you have the following rights:

✅ **Right of access:** You can view all your data in the Profile section
✅ **Right to rectification:** You can change your name/avatar in Profile
✅ **Right to erasure:** Uninstalling the app deletes all your local data
✅ **Right to portability:** You can export your stats (available in Profile)
✅ **Right to object:** You can turn off notifications in Settings

To exercise these rights or make enquiries: letrixagame@gmail.com'''],
    ['7. Security', '''We take reasonable measures to protect your information:

- Local data protected by your device's security system
- Secure connection (HTTPS) with our server
- We do not store passwords (there is no login system)
- Multiplayer match data encrypted in transit'''],
    ['8. Underage users', '''LETRIXA is suitable for all ages. We do not knowingly collect personal information from children under 13.

If you are a parent/guardian and believe your child has provided us with personal information, contact us at letrixagame@gmail.com to delete it.'''],
    ['9. Changes to this policy', '''We may update this Privacy Policy occasionally. We will notify you of important changes through:

- A notice in the app
- A new consent request if the changes affect your rights

Current version: 1.0.0
Last updated: 1 January 2026'''],
    ['10. Contact', '''If you have questions about this Privacy Policy or how we handle your data:

📧 Email: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Developer: Manuel López
Location: Ponferrada, Spain'''],
  ];

  // ===================== PRIVACY — FR =====================
  static const List<List<String>> _privacyFr = [
    ['Dernière mise à jour : 1 janvier 2026', ''],
    ['1. Informations que nous collectons', '''LETRIXA est un jeu de mots qui respecte ta vie privée. Nous collectons uniquement le minimum d'informations nécessaire au bon fonctionnement du jeu :

**Informations stockées localement sur ton appareil :**
- Nom de joueur et avatar sélectionné
- Statistiques de jeu (mots trouvés, scores, séries)
- Succès débloqués
- Préférences de langue, audio et configuration
- Progression du tutoriel
- Résultats du défi quotidien

**Informations traitées temporairement :**
- En mode multijoueur, l'ID de ta salle et le plateau de jeu sont stockés temporairement sur notre serveur (Supabase) pour permettre le jeu en temps réel
- Ces informations sont supprimées automatiquement après 24 heures d'inactivité

**Nous ne collectons PAS :**
- Adresse e-mail
- Numéro de téléphone
- Localisation GPS précise
- Données de contacts
- Informations personnelles identifiables'''],
    ['2. Comment nous utilisons tes informations', '''Nous utilisons les informations collectées uniquement pour :

- Fournir les fonctionnalités du jeu (sauvegarder la progression, les statistiques)
- Permettre les parties multijoueur en temps réel
- Mémoriser tes préférences de configuration
- Améliorer l'expérience de jeu

Nous n'utilisons PAS tes informations pour :
- La publicité ciblée
- La vente à des tiers
- Le profilage d'utilisateur
- Le marketing'''],
    ['3. Stockage des données', '''**Stockage local :**
Toutes tes données personnelles (nom, statistiques, succès, préférences) sont stockées UNIQUEMENT sur ton appareil. Si tu désinstalles l'app, ces données sont supprimées.

**Stockage serveur (Supabase) :**
Uniquement pour les parties multijoueur :
- ID de salle temporaire
- Plateau de jeu actuel
- Liste des joueurs dans la salle
- État de la partie

Ces données sont supprimées automatiquement après 24 heures d'inactivité.'''],
    ['4. Partage des informations', '''Nous ne partageons, ne vendons ni ne louons tes informations personnelles à des tiers.

**Exception :** En partageant tes résultats du Défi quotidien sur les réseaux sociaux via le bouton « Partager », tu partages uniquement :
- Ton résultat (nombre d'essais)
- Le motif de couleurs (🟩🟨🟥)
- Cette action est VOLONTAIRE et contrôlée par toi'''],
    ['5. Services tiers', '''LETRIXA utilise les services tiers suivants :

**Supabase (backend multijoueur) :**
- Politique de confidentialité : https://supabase.com/privacy
- Emplacement des serveurs : États-Unis
- Ne stocke que les données temporaires des parties multijoueur

**Notifications locales :**
- Les notifications sont générées localement sur ton appareil
- Nous n'envoyons aucune donnée à des serveurs externes'''],
    ['6. Droits de l\'utilisateur (RGPD)', '''Si tu te trouves dans l'Union européenne, tu disposes des droits suivants :

✅ **Droit d'accès :** tu peux voir toutes tes données dans la section Profil
✅ **Droit de rectification :** tu peux changer ton nom/avatar dans Profil
✅ **Droit à l'effacement :** désinstaller l'app supprime toutes tes données locales
✅ **Droit à la portabilité :** tu peux exporter tes statistiques (disponible dans Profil)
✅ **Droit d'opposition :** tu peux désactiver les notifications dans Réglages

Pour exercer ces droits ou poser une question : letrixagame@gmail.com'''],
    ['7. Sécurité', '''Nous prenons des mesures raisonnables pour protéger tes informations :

- Données locales protégées par le système de sécurité de ton appareil
- Connexion sécurisée (HTTPS) avec notre serveur
- Nous ne stockons pas de mots de passe (il n'y a pas de système de connexion)
- Données des parties multijoueur chiffrées en transit'''],
    ['8. Utilisateurs mineurs', '''LETRIXA convient à tous les âges. Nous ne collectons pas sciemment d'informations personnelles auprès d'enfants de moins de 13 ans.

Si tu es parent/tuteur et penses que ton enfant nous a fourni des informations personnelles, contacte-nous à letrixagame@gmail.com pour les supprimer.'''],
    ['9. Modifications de cette politique', '''Nous pouvons mettre à jour cette Politique de confidentialité de temps à autre. Nous t'informerons des changements importants via :

- Un avis dans l'app
- Une nouvelle demande de consentement si les changements affectent tes droits

Version actuelle : 1.0.0
Date de dernière mise à jour : 1 janvier 2026'''],
    ['10. Contact', '''Si tu as des questions sur cette Politique de confidentialité ou sur la façon dont nous traitons tes données :

📧 E-mail : letrixagame@gmail.com
🌐 Web : https://letrixa.vercel.app/

Développeur : Manuel López
Lieu : Ponferrada, Espagne'''],
  ];

  // ===================== PRIVACY — DE =====================
  static const List<List<String>> _privacyDe = [
    ['Zuletzt aktualisiert: 1. Januar 2026', ''],
    ['1. Informationen, die wir erheben', '''LETRIXA ist ein Wortspiel, das deine Privatsphäre respektiert. Wir erheben nur die für den ordnungsgemäßen Betrieb des Spiels nötigen Mindestinformationen:

**Lokal auf deinem Gerät gespeicherte Informationen:**
- Spielername und gewählter Avatar
- Spielstatistiken (gefundene Wörter, Punkte, Serien)
- Freigeschaltete Erfolge
- Sprach-, Audio- und Konfigurationseinstellungen
- Tutorial-Fortschritt
- Ergebnisse der täglichen Aufgabe

**Vorübergehend verarbeitete Informationen:**
- Beim Mehrspielermodus werden deine Raum-ID und das Spielbrett vorübergehend auf unserem Server (Supabase) gespeichert, um Echtzeitspiele zu ermöglichen
- Diese Informationen werden nach 24 Stunden Inaktivität automatisch gelöscht

**Wir erheben NICHT:**
- E-Mail-Adresse
- Telefonnummer
- Genauen GPS-Standort
- Kontaktdaten
- Personenbezogene identifizierbare Informationen'''],
    ['2. Wie wir deine Informationen verwenden', '''Wir verwenden die erhobenen Informationen ausschließlich, um:

- Spielfunktionen bereitzustellen (Fortschritt, Statistiken speichern)
- Mehrspielerpartien in Echtzeit zu ermöglichen
- deine Konfigurationseinstellungen zu speichern
- das Spielerlebnis zu verbessern

Wir verwenden deine Informationen NICHT für:
- Gezielte Werbung
- Verkauf an Dritte
- Nutzerprofilierung
- Marketing'''],
    ['3. Datenspeicherung', '''**Lokale Speicherung:**
Alle deine persönlichen Daten (Name, Statistiken, Erfolge, Einstellungen) werden NUR auf deinem Gerät gespeichert. Wenn du die App deinstallierst, werden diese Daten gelöscht.

**Serverspeicherung (Supabase):**
Nur für Mehrspielerpartien:
- Temporäre Raum-ID
- Aktuelles Spielbrett
- Liste der Spieler im Raum
- Spielstatus

Diese Daten werden nach 24 Stunden Inaktivität automatisch gelöscht.'''],
    ['4. Weitergabe von Informationen', '''Wir geben deine persönlichen Informationen NICHT an Dritte weiter, verkaufen oder vermieten sie nicht.

**Ausnahme:** Wenn du deine Ergebnisse der täglichen Aufgabe über die Schaltfläche „Teilen" in sozialen Netzwerken teilst, teilst du nur:
- Dein Ergebnis (Anzahl der Versuche)
- Das Farbmuster (🟩🟨🟥)
- Diese Aktion ist FREIWILLIG und von dir gesteuert'''],
    ['5. Dienste von Drittanbietern', '''LETRIXA nutzt die folgenden Drittanbieterdienste:

**Supabase (Mehrspieler-Backend):**
- Datenschutzerklärung: https://supabase.com/privacy
- Serverstandort: Vereinigte Staaten
- Speichert nur temporäre Daten von Mehrspielerpartien

**Lokale Benachrichtigungen:**
- Benachrichtigungen werden lokal auf deinem Gerät erzeugt
- Wir senden keine Daten an externe Server'''],
    ['6. Nutzerrechte (DSGVO)', '''Wenn du dich in der Europäischen Union befindest, hast du die folgenden Rechte:

✅ **Auskunftsrecht:** Du kannst all deine Daten im Bereich Profil sehen
✅ **Recht auf Berichtigung:** Du kannst Name/Avatar im Profil ändern
✅ **Recht auf Löschung:** Das Deinstallieren der App löscht all deine lokalen Daten
✅ **Recht auf Datenübertragbarkeit:** Du kannst deine Statistiken exportieren (im Profil verfügbar)
✅ **Widerspruchsrecht:** Du kannst Benachrichtigungen in den Einstellungen deaktivieren

Um diese Rechte auszuüben oder Anfragen zu stellen: letrixagame@gmail.com'''],
    ['7. Sicherheit', '''Wir treffen angemessene Maßnahmen, um deine Informationen zu schützen:

- Lokale Daten durch das Sicherheitssystem deines Geräts geschützt
- Sichere Verbindung (HTTPS) mit unserem Server
- Wir speichern keine Passwörter (es gibt kein Login-System)
- Daten von Mehrspielerpartien bei der Übertragung verschlüsselt'''],
    ['8. Minderjährige Nutzer', '''LETRIXA ist für alle Altersgruppen geeignet. Wir erheben nicht wissentlich personenbezogene Informationen von Kindern unter 13 Jahren.

Wenn du Elternteil/Erziehungsberechtigter bist und glaubst, dass dein Kind uns personenbezogene Informationen übermittelt hat, kontaktiere uns unter letrixagame@gmail.com, um sie zu löschen.'''],
    ['9. Änderungen dieser Richtlinie', '''Wir können diese Datenschutzerklärung gelegentlich aktualisieren. Über wichtige Änderungen informieren wir dich über:

- Einen Hinweis in der App
- Eine neue Einwilligungsanfrage, wenn die Änderungen deine Rechte betreffen

Aktuelle Version: 1.0.0
Datum der letzten Aktualisierung: 1. Januar 2026'''],
    ['10. Kontakt', '''Wenn du Fragen zu dieser Datenschutzerklärung oder zum Umgang mit deinen Daten hast:

📧 E-Mail: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Entwickler: Manuel López
Standort: Ponferrada, Spanien'''],
  ];

  // ===================== PRIVACY — PT-BR =====================
  static const List<List<String>> _privacyPtBr = [
    ['Última atualização: 1 de janeiro de 2026', ''],
    ['1. Informações que coletamos', '''LETRIXA é um jogo de palavras que respeita sua privacidade. Coletamos apenas as informações mínimas necessárias para que o jogo funcione corretamente:

**Informações armazenadas localmente no seu dispositivo:**
- Nome de jogador e avatar selecionado
- Estatísticas de jogo (palavras encontradas, pontuações, sequências)
- Conquistas desbloqueadas
- Preferências de idioma, áudio e configuração
- Progresso do tutorial
- Resultados do desafio diário

**Informações processadas temporariamente:**
- Ao jogar no modo multijogador, o ID da sua sala e o tabuleiro são armazenados temporariamente no nosso servidor (Supabase) para permitir o jogo em tempo real
- Essas informações são excluídas automaticamente após 24 horas de inatividade

**NÃO coletamos:**
- Endereço de e-mail
- Número de telefone
- Localização GPS precisa
- Dados de contatos
- Informações pessoais identificáveis'''],
    ['2. Como usamos suas informações', '''Usamos as informações coletadas exclusivamente para:

- Fornecer a funcionalidade do jogo (salvar progresso, estatísticas)
- Possibilitar partidas multijogador em tempo real
- Lembrar suas preferências de configuração
- Melhorar a experiência de jogo

NÃO usamos suas informações para:
- Publicidade direcionada
- Venda a terceiros
- Criação de perfil de usuário
- Marketing'''],
    ['3. Armazenamento de dados', '''**Armazenamento local:**
Todos os seus dados pessoais (nome, estatísticas, conquistas, preferências) são armazenados APENAS no seu dispositivo. Se você desinstalar o app, esses dados são excluídos.

**Armazenamento no servidor (Supabase):**
Apenas para partidas multijogador:
- ID de sala temporário
- Tabuleiro de jogo atual
- Lista de jogadores na sala
- Estado da partida

Esses dados são excluídos automaticamente após 24 horas de inatividade.'''],
    ['4. Compartilhamento de informações', '''NÃO compartilhamos, vendemos nem alugamos suas informações pessoais a terceiros.

**Exceção:** Ao compartilhar seus resultados do Desafio Diário nas redes sociais usando o botão "Compartilhar", você compartilha apenas:
- Seu resultado (número de tentativas)
- Padrão de cores (🟩🟨🟥)
- Esta ação é VOLUNTÁRIA e controlada por você'''],
    ['5. Serviços de terceiros', '''LETRIXA utiliza os seguintes serviços de terceiros:

**Supabase (Backend para multijogador):**
- Política de privacidade: https://supabase.com/privacy
- Localização dos servidores: Estados Unidos
- Armazena apenas dados temporários de partidas multijogador

**Notificações locais:**
- As notificações são geradas localmente no seu dispositivo
- Não enviamos dados a servidores externos'''],
    ['6. Direitos do usuário (GDPR)', '''Se você estiver na União Europeia, tem os seguintes direitos:

✅ **Direito de acesso:** Você pode ver todos os seus dados na seção Perfil
✅ **Direito de retificação:** Você pode alterar seu nome/avatar no Perfil
✅ **Direito de exclusão:** Desinstalar o app exclui todos os seus dados locais
✅ **Direito de portabilidade:** Você pode exportar suas estatísticas (disponível no Perfil)
✅ **Direito de oposição:** Você pode desativar as notificações em Configurações

Para exercer esses direitos ou fazer consultas: letrixagame@gmail.com'''],
    ['7. Segurança', '''Tomamos medidas razoáveis para proteger suas informações:

- Dados locais protegidos pelo sistema de segurança do seu dispositivo
- Conexão segura (HTTPS) com nosso servidor
- Não armazenamos senhas (não há sistema de login)
- Dados de partidas multijogador criptografados em trânsito'''],
    ['8. Usuários menores de idade', '''LETRIXA é apropriado para todas as idades. Não coletamos intencionalmente informações pessoais de menores de 13 anos.

Se você é pai/mãe/responsável e acredita que seu filho nos forneceu informações pessoais, entre em contato em letrixagame@gmail.com para excluí-las.'''],
    ['9. Alterações nesta política', '''Podemos atualizar esta Política de Privacidade ocasionalmente. Avisaremos sobre alterações importantes por meio de:

- Aviso no app
- Nova solicitação de consentimento se as alterações afetarem seus direitos

Versão atual: 1.0.0
Data da última atualização: 1 de janeiro de 2026'''],
    ['10. Contato', '''Se você tiver dúvidas sobre esta Política de Privacidade ou sobre como tratamos seus dados:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Desenvolvedor: Manuel López
Localização: Ponferrada, Espanha'''],
  ];

  // ===================== PRIVACY — PT-PT =====================
  static const List<List<String>> _privacyPtPt = [
    ['Última atualização: 1 de janeiro de 2026', ''],
    ['1. Informação que recolhemos', '''LETRIXA é um jogo de palavras que respeita a tua privacidade. Recolhemos apenas a informação mínima necessária para que o jogo funcione corretamente:

**Informação armazenada localmente no teu dispositivo:**
- Nome de jogador e avatar selecionado
- Estatísticas de jogo (palavras encontradas, pontuações, sequências)
- Conquistas desbloqueadas
- Preferências de idioma, áudio e configuração
- Progresso do tutorial
- Resultados do desafio diário

**Informação processada temporariamente:**
- Ao jogar em modo multijogador, o ID da tua sala e o tabuleiro são armazenados temporariamente no nosso servidor (Supabase) para permitir o jogo em tempo real
- Esta informação é eliminada automaticamente após 24 horas de inatividade

**NÃO recolhemos:**
- Endereço de e-mail
- Número de telefone
- Localização GPS precisa
- Dados de contactos
- Informação pessoal identificável'''],
    ['2. Como usamos a tua informação', '''Usamos a informação recolhida exclusivamente para:

- Fornecer a funcionalidade do jogo (guardar progresso, estatísticas)
- Permitir partidas multijogador em tempo real
- Memorizar as tuas preferências de configuração
- Melhorar a experiência de jogo

NÃO usamos a tua informação para:
- Publicidade direcionada
- Venda a terceiros
- Criação de perfil de utilizador
- Marketing'''],
    ['3. Armazenamento de dados', '''**Armazenamento local:**
Todos os teus dados pessoais (nome, estatísticas, conquistas, preferências) são armazenados APENAS no teu dispositivo. Se desinstalares a app, estes dados são eliminados.

**Armazenamento no servidor (Supabase):**
Apenas para partidas multijogador:
- ID de sala temporário
- Tabuleiro de jogo atual
- Lista de jogadores na sala
- Estado da partida

Estes dados são eliminados automaticamente após 24 horas de inatividade.'''],
    ['4. Partilha de informação', '''NÃO partilhamos, vendemos nem alugamos a tua informação pessoal a terceiros.

**Exceção:** Ao partilhar os teus resultados do Desafio Diário nas redes sociais usando o botão "Partilhar", partilhas apenas:
- O teu resultado (número de tentativas)
- Padrão de cores (🟩🟨🟥)
- Esta ação é VOLUNTÁRIA e controlada por ti'''],
    ['5. Serviços de terceiros', '''LETRIXA utiliza os seguintes serviços de terceiros:

**Supabase (Backend para multijogador):**
- Política de privacidade: https://supabase.com/privacy
- Localização dos servidores: Estados Unidos
- Armazena apenas dados temporários de partidas multijogador

**Notificações locais:**
- As notificações são geradas localmente no teu dispositivo
- Não enviamos dados a servidores externos'''],
    ['6. Direitos do utilizador (RGPD)', '''Se te encontras na União Europeia, tens os seguintes direitos:

✅ **Direito de acesso:** Podes ver todos os teus dados na secção Perfil
✅ **Direito de retificação:** Podes alterar o teu nome/avatar no Perfil
✅ **Direito de eliminação:** Desinstalar a app elimina todos os teus dados locais
✅ **Direito de portabilidade:** Podes exportar as tuas estatísticas (disponível no Perfil)
✅ **Direito de oposição:** Podes desativar as notificações nas Definições

Para exercer estes direitos ou fazer consultas: letrixagame@gmail.com'''],
    ['7. Segurança', '''Tomamos medidas razoáveis para proteger a tua informação:

- Dados locais protegidos pelo sistema de segurança do teu dispositivo
- Ligação segura (HTTPS) com o nosso servidor
- Não armazenamos palavras-passe (não há sistema de início de sessão)
- Dados de partidas multijogador cifrados em trânsito'''],
    ['8. Utilizadores menores de idade', '''LETRIXA é apropriado para todas as idades. Não recolhemos intencionalmente informação pessoal de menores de 13 anos.

Se és pai/mãe/tutor e acreditas que o teu filho nos forneceu informação pessoal, contacta-nos em letrixagame@gmail.com para a eliminar.'''],
    ['9. Alterações a esta política', '''Podemos atualizar esta Política de Privacidade ocasionalmente. Iremos notificar-te de alterações importantes através de:

- Aviso na app
- Novo pedido de consentimento se as alterações afetarem os teus direitos

Versão atual: 1.0.0
Data da última atualização: 1 de janeiro de 2026'''],
    ['10. Contacto', '''Se tiveres questões sobre esta Política de Privacidade ou sobre como tratamos os teus dados:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Programador: Manuel López
Localização: Ponferrada, Espanha'''],
  ];

  // ===================== PRIVACY — IT =====================
  static const List<List<String>> _privacyIt = [
    ['Ultimo aggiornamento: 1 gennaio 2026', ''],
    ['1. Informazioni che raccogliamo', '''LETRIXA è un gioco di parole che rispetta la tua privacy. Raccogliamo solo le informazioni minime necessarie al corretto funzionamento del gioco:

**Informazioni memorizzate localmente sul tuo dispositivo:**
- Nome giocatore e avatar selezionato
- Statistiche di gioco (parole trovate, punteggi, serie)
- Obiettivi sbloccati
- Preferenze di lingua, audio e configurazione
- Progresso del tutorial
- Risultati della sfida quotidiana

**Informazioni elaborate temporaneamente:**
- Giocando in multigiocatore, l'ID della tua stanza e la griglia di gioco sono memorizzati temporaneamente sul nostro server (Supabase) per consentire il gioco in tempo reale
- Queste informazioni vengono eliminate automaticamente dopo 24 ore di inattività

**NON raccogliamo:**
- Indirizzo e-mail
- Numero di telefono
- Posizione GPS precisa
- Dati dei contatti
- Informazioni personali identificabili'''],
    ['2. Come usiamo le tue informazioni', '''Usiamo le informazioni raccolte esclusivamente per:

- Fornire le funzionalità di gioco (salvare progressi, statistiche)
- Consentire partite multigiocatore in tempo reale
- Ricordare le tue preferenze di configurazione
- Migliorare l'esperienza di gioco

NON usiamo le tue informazioni per:
- Pubblicità mirata
- Vendita a terzi
- Profilazione dell'utente
- Marketing'''],
    ['3. Archiviazione dei dati', '''**Archiviazione locale:**
Tutti i tuoi dati personali (nome, statistiche, obiettivi, preferenze) sono memorizzati SOLO sul tuo dispositivo. Se disinstalli l'app, questi dati vengono eliminati.

**Archiviazione sul server (Supabase):**
Solo per le partite multigiocatore:
- ID stanza temporaneo
- Griglia di gioco attuale
- Elenco dei giocatori nella stanza
- Stato della partita

Questi dati vengono eliminati automaticamente dopo 24 ore di inattività.'''],
    ['4. Condivisione delle informazioni', '''NON condividiamo, vendiamo né affittiamo le tue informazioni personali a terzi.

**Eccezione:** Condividendo i risultati della Sfida quotidiana sui social tramite il pulsante "Condividi", condividi solo:
- Il tuo risultato (numero di tentativi)
- Lo schema di colori (🟩🟨🟥)
- Questa azione è VOLONTARIA e controllata da te'''],
    ['5. Servizi di terze parti', '''LETRIXA utilizza i seguenti servizi di terze parti:

**Supabase (backend multigiocatore):**
- Informativa sulla privacy: https://supabase.com/privacy
- Posizione dei server: Stati Uniti
- Memorizza solo dati temporanei delle partite multigiocatore

**Notifiche locali:**
- Le notifiche sono generate localmente sul tuo dispositivo
- Non inviamo dati a server esterni'''],
    ['6. Diritti dell\'utente (GDPR)', '''Se ti trovi nell'Unione Europea, hai i seguenti diritti:

✅ **Diritto di accesso:** puoi vedere tutti i tuoi dati nella sezione Profilo
✅ **Diritto di rettifica:** puoi cambiare nome/avatar nel Profilo
✅ **Diritto di cancellazione:** disinstallare l'app elimina tutti i tuoi dati locali
✅ **Diritto alla portabilità:** puoi esportare le tue statistiche (disponibile nel Profilo)
✅ **Diritto di opposizione:** puoi disattivare le notifiche nelle Impostazioni

Per esercitare questi diritti o porre domande: letrixagame@gmail.com'''],
    ['7. Sicurezza', '''Adottiamo misure ragionevoli per proteggere le tue informazioni:

- Dati locali protetti dal sistema di sicurezza del tuo dispositivo
- Connessione sicura (HTTPS) con il nostro server
- Non memorizziamo password (non esiste un sistema di login)
- Dati delle partite multigiocatore cifrati in transito'''],
    ['8. Utenti minorenni', '''LETRIXA è adatto a tutte le età. Non raccogliamo intenzionalmente informazioni personali da minori di 13 anni.

Se sei un genitore/tutore e ritieni che tuo figlio ci abbia fornito informazioni personali, contattaci a letrixagame@gmail.com per eliminarle.'''],
    ['9. Modifiche a questa informativa', '''Possiamo aggiornare questa Informativa sulla privacy di tanto in tanto. Ti informeremo di modifiche importanti tramite:

- Un avviso nell'app
- Una nuova richiesta di consenso se le modifiche riguardano i tuoi diritti

Versione attuale: 1.0.0
Data dell'ultimo aggiornamento: 1 gennaio 2026'''],
    ['10. Contatti', '''Se hai domande su questa Informativa sulla privacy o su come trattiamo i tuoi dati:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Sviluppatore: Manuel López
Località: Ponferrada, Spagna'''],
  ];

  // ===================== PRIVACY — NL =====================
  static const List<List<String>> _privacyNl = [
    ['Laatst bijgewerkt: 1 januari 2026', ''],
    ['1. Informatie die we verzamelen', '''LETRIXA is een woordspel dat je privacy respecteert. We verzamelen alleen de minimale informatie die nodig is om het spel goed te laten werken:

**Lokaal op je apparaat opgeslagen informatie:**
- Spelersnaam en gekozen avatar
- Spelstatistieken (gevonden woorden, scores, reeksen)
- Ontgrendelde prestaties
- Taal-, audio- en configuratievoorkeuren
- Voortgang van de tutorial
- Resultaten van de dagelijkse uitdaging

**Tijdelijk verwerkte informatie:**
- Bij multiplayer worden je kamer-ID en speelbord tijdelijk op onze server (Supabase) opgeslagen om realtime spelen mogelijk te maken
- Deze informatie wordt automatisch verwijderd na 24 uur inactiviteit

**We verzamelen GEEN:**
- E-mailadres
- Telefoonnummer
- Nauwkeurige gps-locatie
- Contactgegevens
- Persoonlijk identificeerbare informatie'''],
    ['2. Hoe we je informatie gebruiken', '''We gebruiken de verzamelde informatie uitsluitend om:

- Spelfunctionaliteit te bieden (voortgang, statistieken opslaan)
- Realtime multiplayer-partijen mogelijk te maken
- Je configuratievoorkeuren te onthouden
- De spelervaring te verbeteren

We gebruiken je informatie NIET voor:
- Gerichte advertenties
- Verkoop aan derden
- Gebruikersprofilering
- Marketing'''],
    ['3. Gegevensopslag', '''**Lokale opslag:**
Al je persoonlijke gegevens (naam, statistieken, prestaties, voorkeuren) worden ALLEEN op je apparaat opgeslagen. Als je de app verwijdert, worden deze gegevens gewist.

**Serveropslag (Supabase):**
Alleen voor multiplayer-partijen:
- Tijdelijke kamer-ID
- Huidig speelbord
- Lijst met spelers in de kamer
- Status van de partij

Deze gegevens worden automatisch verwijderd na 24 uur inactiviteit.'''],
    ['4. Informatie delen', '''We delen, verkopen of verhuren je persoonlijke informatie NIET aan derden.

**Uitzondering:** Als je je resultaten van de Dagelijkse uitdaging op sociale media deelt via de knop "Delen", deel je alleen:
- Je resultaat (aantal pogingen)
- Het kleurenpatroon (🟩🟨🟥)
- Deze actie is VRIJWILLIG en wordt door jou bepaald'''],
    ['5. Diensten van derden', '''LETRIXA gebruikt de volgende diensten van derden:

**Supabase (multiplayer-backend):**
- Privacybeleid: https://supabase.com/privacy
- Serverlocatie: Verenigde Staten
- Slaat alleen tijdelijke gegevens van multiplayer-partijen op

**Lokale meldingen:**
- Meldingen worden lokaal op je apparaat gegenereerd
- We sturen geen gegevens naar externe servers'''],
    ['6. Gebruikersrechten (AVG)', '''Als je je in de Europese Unie bevindt, heb je de volgende rechten:

✅ **Recht op inzage:** je kunt al je gegevens zien in het gedeelte Profiel
✅ **Recht op rectificatie:** je kunt je naam/avatar wijzigen in Profiel
✅ **Recht op wissing:** de app verwijderen wist al je lokale gegevens
✅ **Recht op overdraagbaarheid:** je kunt je statistieken exporteren (beschikbaar in Profiel)
✅ **Recht van bezwaar:** je kunt meldingen uitschakelen in Instellingen

Om deze rechten uit te oefenen of vragen te stellen: letrixagame@gmail.com'''],
    ['7. Beveiliging', '''We nemen redelijke maatregelen om je informatie te beschermen:

- Lokale gegevens beschermd door het beveiligingssysteem van je apparaat
- Beveiligde verbinding (HTTPS) met onze server
- We slaan geen wachtwoorden op (er is geen inlogsysteem)
- Gegevens van multiplayer-partijen versleuteld tijdens verzending'''],
    ['8. Minderjarige gebruikers', '''LETRIXA is geschikt voor alle leeftijden. We verzamelen niet bewust persoonlijke informatie van kinderen onder de 13 jaar.

Als je ouder/voogd bent en denkt dat je kind ons persoonlijke informatie heeft gegeven, neem dan contact op via letrixagame@gmail.com om die te verwijderen.'''],
    ['9. Wijzigingen in dit beleid', '''We kunnen dit Privacybeleid af en toe bijwerken. We stellen je op de hoogte van belangrijke wijzigingen via:

- Een melding in de app
- Een nieuw toestemmingsverzoek als de wijzigingen je rechten beïnvloeden

Huidige versie: 1.0.0
Datum laatste update: 1 januari 2026'''],
    ['10. Contact', '''Als je vragen hebt over dit Privacybeleid of over hoe we met je gegevens omgaan:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Ontwikkelaar: Manuel López
Locatie: Ponferrada, Spanje'''],
  ];

  // ===================== PRIVACY — ID =====================
  static const List<List<String>> _privacyId = [
    ['Terakhir diperbarui: 1 Januari 2026', ''],
    ['1. Informasi yang kami kumpulkan', '''LETRIXA adalah permainan kata yang menghormati privasimu. Kami hanya mengumpulkan informasi minimum yang diperlukan agar permainan berfungsi dengan baik:

**Informasi yang disimpan secara lokal di perangkatmu:**
- Nama pemain dan avatar yang dipilih
- Statistik permainan (kata yang ditemukan, skor, rentetan)
- Pencapaian yang terbuka
- Preferensi bahasa, audio, dan konfigurasi
- Progres tutorial
- Hasil tantangan harian

**Informasi yang diproses sementara:**
- Saat bermain multipemain, ID ruang dan papan permainanmu disimpan sementara di server kami (Supabase) untuk memungkinkan permainan real-time
- Informasi ini dihapus secara otomatis setelah 24 jam tidak aktif

**Kami TIDAK mengumpulkan:**
- Alamat email
- Nomor telepon
- Lokasi GPS yang tepat
- Data kontak
- Informasi pribadi yang dapat diidentifikasi'''],
    ['2. Bagaimana kami menggunakan informasimu', '''Kami menggunakan informasi yang dikumpulkan semata-mata untuk:

- Menyediakan fungsi permainan (menyimpan progres, statistik)
- Memungkinkan permainan multipemain real-time
- Mengingat preferensi konfigurasimu
- Meningkatkan pengalaman bermain

Kami TIDAK menggunakan informasimu untuk:
- Iklan bertarget
- Penjualan ke pihak ketiga
- Pembuatan profil pengguna
- Pemasaran'''],
    ['3. Penyimpanan data', '''**Penyimpanan lokal:**
Semua data pribadimu (nama, statistik, pencapaian, preferensi) disimpan HANYA di perangkatmu. Jika kamu menghapus instalasi aplikasi, data ini akan dihapus.

**Penyimpanan server (Supabase):**
Hanya untuk permainan multipemain:
- ID ruang sementara
- Papan permainan saat ini
- Daftar pemain dalam ruang
- Status pertandingan

Data ini dihapus secara otomatis setelah 24 jam tidak aktif.'''],
    ['4. Berbagi informasi', '''Kami TIDAK membagikan, menjual, atau menyewakan informasi pribadimu kepada pihak ketiga.

**Pengecualian:** Saat membagikan hasil Tantangan Harian di media sosial menggunakan tombol "Bagikan", kamu hanya membagikan:
- Hasilmu (jumlah percobaan)
- Pola warna (🟩🟨🟥)
- Tindakan ini bersifat SUKARELA dan dikendalikan olehmu'''],
    ['5. Layanan pihak ketiga', '''LETRIXA menggunakan layanan pihak ketiga berikut:

**Supabase (Backend multipemain):**
- Kebijakan privasi: https://supabase.com/privacy
- Lokasi server: Amerika Serikat
- Hanya menyimpan data sementara pertandingan multipemain

**Notifikasi lokal:**
- Notifikasi dibuat secara lokal di perangkatmu
- Kami tidak mengirim data ke server eksternal'''],
    ['6. Hak pengguna (GDPR)', '''Jika kamu berada di Uni Eropa, kamu memiliki hak berikut:

✅ **Hak akses:** Kamu dapat melihat semua datamu di bagian Profil
✅ **Hak perbaikan:** Kamu dapat mengubah nama/avatar di Profil
✅ **Hak penghapusan:** Menghapus instalasi aplikasi akan menghapus semua data lokalmu
✅ **Hak portabilitas:** Kamu dapat mengekspor statistikmu (tersedia di Profil)
✅ **Hak keberatan:** Kamu dapat menonaktifkan notifikasi di Pengaturan

Untuk menggunakan hak ini atau mengajukan pertanyaan: letrixagame@gmail.com'''],
    ['7. Keamanan', '''Kami mengambil langkah-langkah yang wajar untuk melindungi informasimu:

- Data lokal dilindungi oleh sistem keamanan perangkatmu
- Koneksi aman (HTTPS) dengan server kami
- Kami tidak menyimpan kata sandi (tidak ada sistem login)
- Data pertandingan multipemain dienkripsi saat transit'''],
    ['8. Pengguna di bawah umur', '''LETRIXA cocok untuk semua usia. Kami tidak dengan sengaja mengumpulkan informasi pribadi dari anak di bawah 13 tahun.

Jika kamu orang tua/wali dan yakin anakmu telah memberi kami informasi pribadi, hubungi kami di letrixagame@gmail.com untuk menghapusnya.'''],
    ['9. Perubahan kebijakan ini', '''Kami dapat memperbarui Kebijakan Privasi ini sewaktu-waktu. Kami akan memberi tahu perubahan penting melalui:

- Pemberitahuan di aplikasi
- Permintaan persetujuan baru jika perubahan memengaruhi hakmu

Versi saat ini: 1.0.0
Tanggal pembaruan terakhir: 1 Januari 2026'''],
    ['10. Kontak', '''Jika kamu memiliki pertanyaan tentang Kebijakan Privasi ini atau cara kami menangani datamu:

📧 Email: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Pengembang: Manuel López
Lokasi: Ponferrada, Spanyol'''],
  ];

  // ===================== PRIVACY — TR =====================
  static const List<List<String>> _privacyTr = [
    ['Son güncelleme: 1 Ocak 2026', ''],
    ['1. Topladığımız bilgiler', '''LETRIXA, gizliliğine saygı duyan bir kelime oyunudur. Oyunun düzgün çalışması için yalnızca gereken asgari bilgiyi toplarız:

**Cihazında yerel olarak saklanan bilgiler:**
- Oyuncu adı ve seçilen avatar
- Oyun istatistikleri (bulunan kelimeler, puanlar, seriler)
- Açılan başarımlar
- Dil, ses ve yapılandırma tercihleri
- Eğitim ilerlemesi
- Günlük görev sonuçları

**Geçici olarak işlenen bilgiler:**
- Çok oyunculu modda oynarken oda kimliğin ve oyun tahtan, gerçek zamanlı oyuna izin vermek için sunucumuzda (Supabase) geçici olarak saklanır
- Bu bilgiler 24 saatlik hareketsizlikten sonra otomatik olarak silinir

**Toplamadıklarımız:**
- E-posta adresi
- Telefon numarası
- Kesin GPS konumu
- Kişi verileri
- Kişisel olarak tanımlanabilir bilgiler'''],
    ['2. Bilgilerini nasıl kullanıyoruz', '''Topladığımız bilgileri yalnızca şunlar için kullanırız:

- Oyun işlevselliğini sağlamak (ilerleme, istatistikleri kaydetmek)
- Gerçek zamanlı çok oyunculu oyunlara olanak tanımak
- Yapılandırma tercihlerini hatırlamak
- Oyun deneyimini iyileştirmek

Bilgilerini şunlar için KULLANMIYORUZ:
- Hedefli reklam
- Üçüncü taraflara satış
- Kullanıcı profilleme
- Pazarlama'''],
    ['3. Veri depolama', '''**Yerel depolama:**
Tüm kişisel verilerin (ad, istatistikler, başarımlar, tercihler) YALNIZCA cihazında saklanır. Uygulamayı kaldırırsan bu veriler silinir.

**Sunucu depolama (Supabase):**
Yalnızca çok oyunculu oyunlar için:
- Geçici oda kimliği
- Mevcut oyun tahtası
- Odadaki oyuncuların listesi
- Maç durumu

Bu veriler 24 saatlik hareketsizlikten sonra otomatik olarak silinir.'''],
    ['4. Bilgi paylaşımı', '''Kişisel bilgilerini üçüncü taraflarla PAYLAŞMAYIZ, satmayız veya kiralamayız.

**İstisna:** Günlük Görev sonuçlarını "Paylaş" düğmesiyle sosyal medyada paylaştığında yalnızca şunları paylaşırsın:
- Sonucun (deneme sayısı)
- Renk deseni (🟩🟨🟥)
- Bu işlem GÖNÜLLÜDÜR ve senin kontrolündedir'''],
    ['5. Üçüncü taraf hizmetleri', '''LETRIXA aşağıdaki üçüncü taraf hizmetlerini kullanır:

**Supabase (çok oyunculu arka uç):**
- Gizlilik politikası: https://supabase.com/privacy
- Sunucu konumu: Amerika Birleşik Devletleri
- Yalnızca çok oyunculu maçların geçici verilerini saklar

**Yerel bildirimler:**
- Bildirimler cihazında yerel olarak oluşturulur
- Dış sunuculara veri göndermiyoruz'''],
    ['6. Kullanıcı hakları (GDPR)', '''Avrupa Birliği'nde bulunuyorsan aşağıdaki haklara sahipsin:

✅ **Erişim hakkı:** Tüm verilerini Profil bölümünde görebilirsin
✅ **Düzeltme hakkı:** Profil'de adını/avatarını değiştirebilirsin
✅ **Silme hakkı:** Uygulamayı kaldırmak tüm yerel verilerini siler
✅ **Taşınabilirlik hakkı:** İstatistiklerini dışa aktarabilirsin (Profil'de mevcut)
✅ **İtiraz hakkı:** Bildirimleri Ayarlar'dan kapatabilirsin

Bu hakları kullanmak veya soru sormak için: letrixagame@gmail.com'''],
    ['7. Güvenlik', '''Bilgilerini korumak için makul önlemler alıyoruz:

- Yerel veriler cihazının güvenlik sistemiyle korunur
- Sunucumuzla güvenli bağlantı (HTTPS)
- Parola saklamıyoruz (giriş sistemi yoktur)
- Çok oyunculu maç verileri aktarım sırasında şifrelenir'''],
    ['8. Reşit olmayan kullanıcılar', '''LETRIXA tüm yaşlara uygundur. 13 yaşın altındaki çocuklardan bilerek kişisel bilgi toplamayız.

Ebeveyn/veliysen ve çocuğunun bize kişisel bilgi verdiğini düşünüyorsan, silmek için letrixagame@gmail.com adresinden bize ulaş.'''],
    ['9. Bu politikadaki değişiklikler', '''Bu Gizlilik Politikasını zaman zaman güncelleyebiliriz. Önemli değişiklikleri şu yollarla bildiririz:

- Uygulama içi bildirim
- Değişiklikler haklarını etkiliyorsa yeni bir onay talebi

Mevcut sürüm: 1.0.0
Son güncelleme tarihi: 1 Ocak 2026'''],
    ['10. İletişim', '''Bu Gizlilik Politikası veya verilerini nasıl işlediğimiz hakkında sorularınız varsa:

📧 E-posta: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

Geliştirici: Manuel López
Konum: Ponferrada, İspanya'''],
  ];

  // ===================== PRIVACY — PL =====================
  static const List<List<String>> _privacyPl = [
    ['Ostatnia aktualizacja: 1 stycznia 2026', ''],
    ['1. Informacje, które zbieramy', '''LETRIXA to gra słowna, która szanuje Twoją prywatność. Zbieramy wyłącznie minimum informacji niezbędnych do prawidłowego działania gry:

**Informacje przechowywane lokalnie na Twoim urządzeniu:**
- Nazwa gracza i wybrany awatar
- Statystyki gry (znalezione słowa, wyniki, serie)
- Odblokowane osiągnięcia
- Preferencje języka, dźwięku i konfiguracji
- Postęp samouczka
- Wyniki codziennego wyzwania

**Informacje przetwarzane tymczasowo:**
- Podczas gry wieloosobowej identyfikator pokoju i plansza są tymczasowo przechowywane na naszym serwerze (Supabase), aby umożliwić grę w czasie rzeczywistym
- Te informacje są automatycznie usuwane po 24 godzinach bezczynności

**NIE zbieramy:**
- Adresu e-mail
- Numeru telefonu
- Dokładnej lokalizacji GPS
- Danych kontaktów
- Informacji umożliwiających identyfikację osoby'''],
    ['2. Jak wykorzystujemy Twoje informacje', '''Zebrane informacje wykorzystujemy wyłącznie do:

- Zapewnienia funkcji gry (zapis postępu, statystyk)
- Umożliwienia rozgrywek wieloosobowych w czasie rzeczywistym
- Zapamiętania Twoich preferencji konfiguracji
- Ulepszania doświadczenia z gry

NIE wykorzystujemy Twoich informacji do:
- Reklamy ukierunkowanej
- Sprzedaży stronom trzecim
- Profilowania użytkownika
- Marketingu'''],
    ['3. Przechowywanie danych', '''**Przechowywanie lokalne:**
Wszystkie Twoje dane osobowe (nazwa, statystyki, osiągnięcia, preferencje) są przechowywane WYŁĄCZNIE na Twoim urządzeniu. Jeśli odinstalujesz aplikację, te dane zostaną usunięte.

**Przechowywanie na serwerze (Supabase):**
Tylko dla rozgrywek wieloosobowych:
- Tymczasowy identyfikator pokoju
- Aktualna plansza gry
- Lista graczy w pokoju
- Stan rozgrywki

Te dane są automatycznie usuwane po 24 godzinach bezczynności.'''],
    ['4. Udostępnianie informacji', '''NIE udostępniamy, nie sprzedajemy ani nie wynajmujemy Twoich danych osobowych stronom trzecim.

**Wyjątek:** Udostępniając wyniki Codziennego wyzwania w mediach społecznościowych za pomocą przycisku „Udostępnij", udostępniasz tylko:
- Swój wynik (liczbę prób)
- Wzór kolorów (🟩🟨🟥)
- To działanie jest DOBROWOLNE i kontrolowane przez Ciebie'''],
    ['5. Usługi stron trzecich', '''LETRIXA korzysta z następujących usług stron trzecich:

**Supabase (zaplecze gry wieloosobowej):**
- Polityka prywatności: https://supabase.com/privacy
- Lokalizacja serwerów: Stany Zjednoczone
- Przechowuje tylko tymczasowe dane rozgrywek wieloosobowych

**Powiadomienia lokalne:**
- Powiadomienia są generowane lokalnie na Twoim urządzeniu
- Nie wysyłamy danych do zewnętrznych serwerów'''],
    ['6. Prawa użytkownika (RODO)', '''Jeśli znajdujesz się w Unii Europejskiej, masz następujące prawa:

✅ **Prawo dostępu:** możesz zobaczyć wszystkie swoje dane w sekcji Profil
✅ **Prawo do sprostowania:** możesz zmienić nazwę/awatar w Profilu
✅ **Prawo do usunięcia:** odinstalowanie aplikacji usuwa wszystkie Twoje dane lokalne
✅ **Prawo do przenoszenia:** możesz wyeksportować swoje statystyki (dostępne w Profilu)
✅ **Prawo do sprzeciwu:** możesz wyłączyć powiadomienia w Ustawieniach

Aby skorzystać z tych praw lub zadać pytanie: letrixagame@gmail.com'''],
    ['7. Bezpieczeństwo', '''Podejmujemy rozsądne środki, aby chronić Twoje informacje:

- Dane lokalne chronione przez system bezpieczeństwa Twojego urządzenia
- Bezpieczne połączenie (HTTPS) z naszym serwerem
- Nie przechowujemy haseł (nie ma systemu logowania)
- Dane rozgrywek wieloosobowych szyfrowane podczas przesyłania'''],
    ['8. Użytkownicy niepełnoletni', '''LETRIXA jest odpowiednia dla wszystkich grup wiekowych. Nie zbieramy świadomie danych osobowych dzieci poniżej 13. roku życia.

Jeśli jesteś rodzicem/opiekunem i sądzisz, że Twoje dziecko przekazało nam dane osobowe, skontaktuj się z nami pod adresem letrixagame@gmail.com, aby je usunąć.'''],
    ['9. Zmiany w tej polityce', '''Od czasu do czasu możemy aktualizować tę Politykę prywatności. O istotnych zmianach powiadomimy Cię poprzez:

- Powiadomienie w aplikacji
- Nową prośbę o zgodę, jeśli zmiany wpływają na Twoje prawa

Aktualna wersja: 1.0.0
Data ostatniej aktualizacji: 1 stycznia 2026'''],
    ['10. Kontakt', '''Jeśli masz pytania dotyczące tej Polityki prywatności lub sposobu, w jaki przetwarzamy Twoje dane:

📧 E-mail: letrixagame@gmail.com
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web : https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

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
🌐 Web: https://letrixa.vercel.app/

Deweloper: Manuel López
Lokalizacja: Ponferrada, Hiszpania
Wersja regulaminu: 1.0.0'''],
  ];
}
