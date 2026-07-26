import type { Translations } from '../types'

export const de: Translations = {
  seo: {
    title: 'LETRIXA — Wortspiele kostenlos, ohne Werbung und online',
    description: 'Wortspiele kostenlos auf Deutsch: Buchstaben verbinden und Wörter finden, Online-Mehrspieler mit Freunden, 1vs1-Duelle, tägliche Aufgabe und Ligen. Premium ohne Werbung.',
    keywords: 'Wortspiele kostenlos, Wortspiele kostenlos ohne Werbung, Wortspiele für Erwachsene kostenlos, Wortspiel, Wörter suchen Spiel kostenlos, Wortspiele kostenlos deutsch, Wortspiele kostenlos offline, Buchstabenspiel, Mehrspieler Wortspiel, Wortspiele kostenlos herunterladen, Boggle',
  },
  daily: {
    nameLabel: 'Dein Name',
    nameHint: 'Nur auf diesem Gerät gespeichert.',
    navCta: 'Spiel die tägliche Web-Challenge',
    loading: 'Spielfeld wird geladen…',
    timeLabel: 'Zeit',
    pointsLabel: 'Punkte',
    wordsLabel: 'Wörter',
    tap: 'Tippen',
    drag: 'Ziehen',
    sound: 'Ton',
    muted: 'Stumm',
    themeLight: 'Heller Modus',
    themeDark: 'Dunkler Modus',
    home: '← Start',
    hiddenLabel: 'Verstecktes Wort · 7 Buchstaben',
    hiddenBonusNow: 'aktueller Bonus {b}',
    hiddenNextIn: 'Nächster Buchstabe in {s}s (Bonus sinkt auf {b}).',
    hiddenNoMore: 'Keine Buchstaben mehr aufzudecken.',
    submit: 'Absenden',
    clear: 'Löschen',
    finishNow: 'Jetzt beenden',
    restart: 'Zurücksetzen (nur Prototyp)',
    msgMin3: 'Mindestens 3 Buchstaben.',
    msgAlready: '{w} hattest du schon.',
    msgNotInDict: '{w} steht nicht im Wörterbuch.',
    msgHidden: 'Das versteckte Wort! +{p} und +{b} Bonus.',
    msgSevenNotHidden: '{w}: 7 Buchstaben, aber nicht das versteckte. +{p}',
    msgPlain: '{w} +{p}',
    helpTap: 'Tippe benachbarte Buchstaben und dann Absenden (oder den letzten erneut).',
    helpDrag: 'Ziehe über benachbarte Buchstaben und lass los.',
    foundTitle: 'Gefunden · {n} von {total}',
    foundNone: 'Noch keine.',
    endSummary: '{n} von {total} Wörtern · maximal möglich {max}',
    endHiddenYes: 'verstecktes Wort gefunden',
    endHiddenNo: 'du hast {w} nicht gefunden',
    endMissed: 'Die besten, die du verpasst hast',
    endPitch: 'In der App: 1vs1 in Echtzeit, Spielfelder 4×4 bis 6×6, tägliche Serie, ELO und private Ligen.',
    boardTitle: 'Rangliste von heute',
    boardPlayer: 'Spieler',
    boardPoints: 'Pkt',
    boardYou: 'Du',
    boardSample: 'Beispieldaten: die echte Rangliste braucht einen Server.',
  },
  nav: { privacy: 'Datenschutz', terms: 'AGB', download: 'Herunterladen' },
  footer: { privacy: 'Datenschutzerklärung', terms: 'AGB', contact: 'Kontakt' },
  hero: {
    badge: 'Verfügbar bei Google Play',
    titleLine1: 'Wortspiele kostenlos.',
    titleLine2: 'Spiel gegen Freunde.',
    desc: 'Das Buchstabenspiel im Boggle-Stil, bei dem du Buchstaben verbindest und Wörter findest: Echtzeit-Mehrspieler online, 1vs1-Duelle, Bot-Modus, tägliche Herausforderung und private Ligen. 12 Sprachen, 100 Erfolge, globale Rangliste.',
    ctaSecondary: 'Mehr entdecken',
    scrollCue: 'Scrollen',
  },
  playStore: { label: 'JETZT BEI', googlePlay: 'Google Play' },
  stats: { languages: 'Sprachen', achievements: 'Erfolge', levels: 'Stufen', words: 'Wörter' },
  modes: {
    kicker: 'Spielmodi',
    titleStart: 'Sechs Arten ',
    titleHighlight: 'zu spielen',
    lead: 'Allein, gegen Bots, gegen die Uhr oder gegen deine Freunde. Du entscheidest, wie du antrittst.',
    list: [
      {
        tag: 'Gegen Fremde · ELO',
        title: '1 gegen 1 in Echtzeit',
        desc: 'Wir matchen dich sofort mit einem Gegner auf deinem Niveau – live. Jede Partie hebt oder senkt dein ELO und deinen Rang.',
        features: ['ELO-Matchmaking', 'Live-Partie', 'Von Bronze bis Legende'],
      },
      {
        tag: 'Bis zu 8 Spieler',
        title: 'Mehrspieler',
        desc: 'Erstelle einen Raum mit QR-Code. Teile ihn mit deinen Freunden und tritt in 5 Runden mit geteiltem Spielfeld und Live-Rangliste an.',
        features: ['Private Räume mit QR', '5 synchrone Runden', 'Rangliste in Echtzeit'],
      },
      {
        tag: 'Asynchrones 1v1',
        title: 'Duell',
        desc: 'Fordere einen Freund heraus: Teile einen Link, spielt dasselbe Spielfeld, wann ihr wollt, und die Punkte werden verglichen.',
        features: ['Per Link teilen', 'Gleiches Spielfeld', 'Bis zu 6 Tage zum Antworten'],
      },
      {
        tag: '17 Gegner · 4 Stufen',
        title: 'Bot-Modus',
        desc: 'Spiele allein gegen 17 Gegner mit eigener Persönlichkeit, von Leicht bis Experte. Steige im Level auf (1 bis 100), indem du gegen jeden Bot Punkte sammelst.',
        features: ['Von Leicht bis Experte', 'Level-Progression', 'Sterne und Erfolge'],
      },
      {
        tag: 'Ein Wort pro Tag',
        title: 'Tägliche Herausforderung',
        desc: 'Ein verstecktes 7-Buchstaben-Wort. 5 Versuche, es zu erraten. Halte deine tägliche Serie und teile dein Ergebnis.',
        features: ['Gleiche globale Aufgabe', 'Tägliche Serie', 'Ergebnis teilen'],
      },
      {
        tag: 'Allein üben',
        title: 'Solo-Modus',
        desc: '4×4-, 5×5- und 6×6-Spielfelder im klassischen, Endlos- oder Erkunder-Modus. In deinem Tempo, verbessere deine Statistiken.',
        features: ['3 Modi · 3 Größen', 'Kein Zeitdruck', 'Tipps und Bonuswörter'],
      },
    ],
  },
  showcase: {
    badge: 'Für Mobilgeräte gemacht',
    titleStart: 'Modernes Design, ',
    titleHighlight: 'intuitive Steuerung',
    desc: 'Ziehe, um Buchstaben zu verbinden, oder tippe sie einzeln an. Eigenes Maskottchen, Soundeffekte, Haptik, gepflegte Animationen. Ein ausgefeiltes Erlebnis, das deine Zeit respektiert.',
    items: [
      'Ultraschnelle Ladezeiten',
      'Kein Pflicht-Login — sofort loslegen',
      'Optionale Einmalzahlung für Premium (kein Abo)',
    ],
  },
  features: {
    kicker: 'Funktionen',
    titleLine1: 'Alles, was du brauchst',
    titleLine2: 'und nichts Überflüssiges',
    lead: 'Kein Schnickschnack. Keine Tricks. Nur Wörter, Wettbewerb und Spaß.',
    list: [
      { title: 'Globale Rangliste', desc: 'Jede Partie bewegt dein ELO. Steige auf, von Bronze bis Legende, Season für Season.' },
      { title: 'Freunde', desc: 'Füge Freunde hinzu, sieh ihr ELO und fordere sie jederzeit heraus.' },
      { title: 'Private Ligen', desc: 'Erstelle deine Liga (Premium) für 7, 14 oder 30 Tage. Teile den Code mit deiner Gruppe.' },
      { title: '12 Sprachen', desc: 'Spanisch, Englisch (US/UK), Französisch, Deutsch, Italienisch, Portugiesisch (BR/PT), Niederländisch, Indonesisch, Türkisch und Polnisch. Echte Wörterbücher.' },
      { title: '100 Erfolge · 15 St.', desc: 'Ein Fortschrittssystem, das jedes gefundene Wort belohnt.' },
      { title: 'Kein Zwangs-Login', desc: 'Spiele sofort los. Erstelle nur ein Konto, wenn du synchronisieren willst.' },
      { title: 'Premium per Einmalzahlung', desc: 'Kein Abo. Eine einzige Zahlung entfernt Werbung und schaltet private Ligen frei.' },
    ],
  },
  premium: {
    badge: 'Einmalzahlung · Kein Abo',
    titleLine1: 'Keine Werbung.',
    titleLine2: 'Erstelle eigene Ligen.',
    desc: 'Eine einzige Zahlung entfernt die Werbung für immer und schaltet die Erstellung privater Ligen für 7, 14 oder 30 Tage frei, um deine Freundesgruppe herauszufordern.',
  },
  faq: {
    kicker: 'Fragen',
    title: 'Häufige Fragen',
    lead: 'Wenn du weitere hast, schreib uns.',
    items: [
      { q: 'Ist es kostenlos?', a: 'Ja. Die App ist kostenlos mit Werbung. Der Premium-Plan ist eine Einmalzahlung (kein Abo) und entfernt Werbung + schaltet private Ligen frei.' },
      { q: 'Brauche ich ein Konto?', a: 'Nein. Spiele sofort los. Wenn du deine Statistiken geräteübergreifend synchronisieren oder in der globalen Rangliste aufsteigen willst, kannst du dich registrieren.' },
      { q: 'In welchen Sprachen ist es?', a: 'Spanisch, Englisch (US und UK), Französisch, Deutsch, Italienisch, Portugiesisch (Brasilien und Portugal), Niederländisch, Indonesisch, Türkisch und Polnisch. Jede Sprache hat ihr eigenes Wörterbuch.' },
      { q: 'Funktioniert es offline?', a: 'Der Übungsmodus, die tägliche Herausforderung und der Bot-Modus funktionieren offline, sobald das Wörterbuch heruntergeladen ist. Echtzeit-Mehrspieler und Duelle benötigen eine Verbindung.' },
      { q: 'Wird es eine iPhone-Version geben?', a: 'Vorerst nur Android. iOS wird für zukünftige Versionen geprüft.' },
      { q: 'Wie wird die Punktzahl berechnet?', a: 'Jedes Wort gibt Punkte je nach Länge: 3 Buchstaben = 1 Pkt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 und 8 oder mehr = 15 Pkt. Je länger das Wort, desto mehr Punkte.' },
    ],
  },
  finalCta: {
    titleStart: 'Bereit, ',
    titleHighlight: 'Wörter zu finden?',
    desc: 'Lade LETRIXA kostenlos auf dein Android. Kein Login, kein Warten, kein Schnickschnack.',
    releaseNote: 'Ab sofort bei Google Play verfügbar.',
  },
  notFound: {
    title: 'Seite nicht gefunden',
    desc: 'Sieht so aus, als hätte sich diese Seite auf dem Spielfeld verlaufen...',
    button: 'Zurück zur Startseite →',
  },
  duel: {
    title: 'Du wurdest bei LETRIXA herausgefordert',
    descAndroid: 'Herausforderung wird geöffnet… Wenn LETRIXA nicht installiert ist, leiten wir dich zu Google Play.',
    descDesktop: 'Öffne diese Herausforderung in der LETRIXA-App auf deinem Android-Handy, um dasselbe Spielfeld zu spielen.',
    download: 'LETRIXA herunterladen',
    challengeLabel: 'Herausforderung:',
  },
  join: {
    title: 'Du wurdest zu einem LETRIXA-Spiel eingeladen',
    descAndroid: 'Spiel wird geöffnet… Wenn LETRIXA nicht installiert ist, bringen wir dich zu Google Play.',
    descDesktop: 'Tritt über die LETRIXA-App auf deinem Android-Handy bei, indem du diesen Code eingibst.',
    download: 'LETRIXA herunterladen',
    codeLabel: 'Code:',
  },
  friend: {
    title: 'Eine Freundschaftsanfrage bei LETRIXA',
    descAndroid: 'LETRIXA wird geöffnet… Nimm die Anfrage in der App an, um Freunde zu werden. Ohne installierte App geht es zu Google Play.',
    descDesktop: 'Jemand möchte dein Freund bei LETRIXA sein. Öffne diesen Link auf deinem Android-Handy mit installierter LETRIXA, um anzunehmen.',
    download: 'LETRIXA herunterladen',
    codeLabel: 'Code:',
  },
  legal: {
    back: '← Zurück zur Startseite',
    lastUpdated: 'Zuletzt aktualisiert: 1. Januar 2026 · Version 1.0.0',
    deleteAccount: {
      title: `Konto löschen`,
      sections: [
        { title: `In der App (empfohlen)`, body: `Öffne LETRIXA → Einstellungen → Konto löschen und bestätige. Die Löschung erfolgt sofort und ist unwiderruflich.` },
        { title: `Per E-Mail (falls du die App bereits deinstalliert hast)`, body: `Schreibe von deiner Adresse an letrixagame@gmail.com und gib deinen Spielernamen an (z. B. „MANU-3K7"). Wir bearbeiten die Anfrage innerhalb von 30 Tagen.` },
        { title: `Was gelöscht wird`, body: `- Dein Profil (Name, Avatar, Gerätekennung und, bei Premium, dein Anmeldekonto).
- Statistiken, Erfolge, Spielverlauf und ELO.
- Freundschaften, private Ligen, Duelle und Matchmaking-Daten.
- Dein Premium-Status und die zugehörigen Geräte.` },
        { title: `Aufbewahrung`, body: `Die Löschung ist dauerhaft und kann nicht rückgängig gemacht werden. Backups, die diese Daten enthalten könnten, werden innerhalb von 90 Tagen bereinigt. Gesetzlich vorgeschriebene Aufzeichnungen (z. B. Kaufbelege) werden nur für den gesetzlich erforderlichen Zeitraum aufbewahrt.` },
      ],
    },
    privacy: {
      title: 'Datenschutzerklärung',
      sections: [
        {
          title: '1. Informationen, die wir erfassen',
          body: `LETRIXA ist ein Wortspiel, das deine Privatsphäre respektiert. Wir erfassen nur die für den ordnungsgemäßen Betrieb des Spiels nötigen Mindestinformationen.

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
- Weitere personenbezogene Daten`,
        },
        {
          title: '2. Wie wir deine Informationen verwenden',
          body: `Wir verwenden die erfassten Informationen ausschließlich, um:
- Spielfunktionen bereitzustellen (Fortschritt, Statistiken speichern)
- Echtzeit-Mehrspielerpartien zu ermöglichen
- Rangliste, Saisons und benutzerdefinierte Ligen zu berechnen
- Das Premium-Abo gegen Google Play Billing zu prüfen
- Nicht personalisierte Werbung (Google AdMob) für Nicht-Premium-Nutzer anzuzeigen

Wir verwenden deine Informationen NICHT für:
- Personalisierte Werbung ohne deine ausdrückliche Zustimmung
- Verkauf an Dritte
- Verhaltensprofilierung außerhalb des Spiels
- E-Mail-Marketing`,
        },
        {
          title: '3. Datenspeicherung',
          body: `Lokale Speicherung: Name, Avatar, Statistiken, Erfolge und Einstellungen werden auf deinem Gerät gespeichert. Wenn du die App deinstallierst, werden diese Daten gelöscht.

Serverspeicherung (Supabase, EU/US):
- Aktive Räume und Runden: nach 24 Stunden Inaktivität gelöscht
- Free-Spieler: wenn sie 100 Tage in Folge nicht spielen, werden sie gelöscht
- Premium-Spieler: bleiben erhalten, solange das Abo aktiv ist
- Tägliche/saisonale Punktzahlen: aggregiert; dein öffentlicher Name ist in der Rangliste sichtbar`,
        },
        {
          title: '4. Weitergabe von Informationen',
          body: `Wir verkaufen oder vermieten deine persönlichen Daten NICHT an Dritte.

Der von dir gewählte öffentliche Name ist für andere Spieler sichtbar in:
- Mehrspielerräumen, an denen du teilnimmst
- Globaler und saisonaler Rangliste
- Benutzerdefinierten Ligen, in denen du eingeschrieben bist

Das Teilen von Ergebnissen in sozialen Netzwerken (Schaltfläche „Teilen") ist freiwillig und von dir kontrolliert.`,
        },
        {
          title: '5. Drittanbieterdienste',
          body: `LETRIXA verwendet die folgenden Dienste:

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

Lokale Benachrichtigungen: werden auf deinem Gerät erzeugt, wir senden keine Daten an externe Server.`,
        },
        {
          title: '6. Nutzerrechte (DSGVO)',
          body: `Wenn du dich in der Europäischen Union befindest, hast du folgende Rechte:
- Auskunft: deine Daten im Bereich Profil einsehen
- Berichtigung: Name/Avatar im Profil ändern
- Löschung: Lösche dein Konto und ALLE deine Daten (Profil, Statistiken, Spiele, ELO, Freunde, Ligen, Premium) unter Einstellungen → Konto löschen oder unter https://www.letrixa.app/delete-account, falls du die App bereits deinstalliert hast
- Übertragbarkeit: Statistiken aus dem Profil exportieren
- Widerspruch: Benachrichtigungen in den Einstellungen deaktivieren; personalisierte Werbung im DSGVO-Dialog ablehnen

Außerhalb der EU hast du gleichwertige Rechte: Kalifornien (CCPA/CPRA), Türkei (KVKK) und Indonesien (Datenschutzgesetz Nr. 27/2022).

Um diese Rechte auszuüben: letrixagame@gmail.com`,
        },
        {
          title: '7. Sicherheit',
          body: `Wir ergreifen angemessene Maßnahmen zum Schutz deiner Informationen:
- HTTPS-Verbindung mit allen Diensten
- Lokale Daten durch das Sicherheitssystem deines Geräts geschützt
- Regelmäßig rotierte Sitzungstoken
- Tabellen mit Row Level Security (RLS) in Supabase`,
        },
        {
          title: '8. Minderjährige Nutzer',
          body: `LETRIXA ist für alle Altersgruppen geeignet. Wir erfassen nicht wissentlich personenbezogene Daten von Kindern unter 13 Jahren (16 in einigen EU-Ländern).

Wenn du Elternteil/Erziehungsberechtigter bist und glaubst, dass dein Kind uns personenbezogene Daten übermittelt hat, kontaktiere uns unter letrixagame@gmail.com zur Löschung.`,
        },
        {
          title: '9. Änderungen dieser Richtlinie',
          body: `Wir können diese Datenschutzerklärung gelegentlich aktualisieren. Über wichtige Änderungen informieren wir dich per Hinweis in der App und, falls sie deine Rechte betreffen, durch eine erneute Einwilligungsanfrage.`,
        },
        {
          title: '10. Kontakt',
          body: `Wenn du Fragen zu dieser Datenschutzerklärung oder zum Umgang mit deinen Daten hast:

E-Mail: letrixagame@gmail.com
Web: https://www.letrixa.app/

Entwickler: Manuel López
Standort: Ponferrada, Spanien`,
        },
      ],
    },
    terms: {
      title: 'Allgemeine Geschäftsbedingungen',
      sections: [
        {
          title: '1. Annahme der Bedingungen',
          body: `Indem du LETRIXA herunterlädst, installierst oder nutzt, akzeptierst du diese Allgemeinen Geschäftsbedingungen. Wenn du nicht einverstanden bist, nutze die Anwendung nicht.

Diese Bedingungen stellen eine rechtliche Vereinbarung zwischen dir (dem „Nutzer") und LETRIXA (der „Anwendung") dar.`,
        },
        {
          title: '2. Beschreibung des Dienstes',
          body: `LETRIXA ist ein kostenloses Wortspiel (mit optionalen Premium-Käufen), das Folgendes bietet:
- Solo-Übungsmodus
- Echtzeit-Mehrspielermodus
- Duell-Modus (asynchrones 1v1)
- Bot-Modus (Einzelspieler, 17 Gegner)
- Tägliche Herausforderung
- Globale Rangliste und Saisons
- Benutzerdefinierte Ligen (Premium)
- Erfolgs- und Statistiksystem
- Unterstützung für 12 Sprachen

Die Anwendung wird „wie besehen" bereitgestellt und wir behalten uns das Recht vor, jeden Aspekt des Dienstes jederzeit zu ändern, auszusetzen oder einzustellen.`,
        },
        {
          title: '3. Erlaubte Nutzung',
          body: `Erlaubt ist:
- Allein oder mit Freunden zu spielen
- Deine Ergebnisse in sozialen Netzwerken zu teilen
- Die App auf mehreren Geräten zu nutzen
- An der täglichen Herausforderung und der globalen Rangliste teilzunehmen

NICHT erlaubt ist:
- Bots oder automatisierte Tools zu nutzen
- Zu versuchen, zu hacken oder Schwachstellen auszunutzen
- Anstößige Inhalte zu teilen
- Die Identität anderer Spieler vorzutäuschen
- Dein Konto oder deine Daten zu verkaufen oder zu übertragen`,
        },
        {
          title: '4. Premium-Käufe',
          body: `LETRIXA bietet einen Premium-Kauf über Google Play Billing:
- Keine Werbung
- Zugang zum Erstellen benutzerdefinierter Ligen
- Weitere in der App angekündigte Premium-Funktionen

Käufe werden von Google Play abgewickelt und unterliegen den Bedingungen von Google Play. Rückerstattungen folgen der Richtlinie von Google Play.`,
        },
        {
          title: '5. Geistiges Eigentum',
          body: `Alle Rechte an LETRIXA — Design, Code, Logos, Grafiken, Name und Mechaniken — gehören dem Entwickler (Manuel López) und sind durch Gesetze zum geistigen Eigentum geschützt.

Wortwörterbücher: stammen aus öffentlichen und Open-Source-Quellen.`,
        },
        {
          title: '6. Nutzerinhalte',
          body: `Geteilte Ergebnisse: Wenn du dein Ergebnis der täglichen Herausforderung teilst, behältst du alle Rechte an deinem Inhalt und gewährst uns die Erlaubnis, anonyme Statistiken anzuzeigen. Du bist für die von dir geteilten Inhalte verantwortlich.

Wir sind nicht dafür verantwortlich, wie soziale Netzwerke deinen geteilten Inhalt verwenden.`,
        },
        {
          title: '7. Mehrspielermodus und Ligen',
          body: `Sei respektvoll gegenüber anderen Spielern. Verwende keine anstößigen Namen. Räume verfallen nach 24 Stunden Inaktivität. Wir garantieren keine 100%ige Serververfügbarkeit.

Verbotenes Verhalten: anstößige Sprache, Versuche, Partien zu stören, Verwendung von Exploits oder Hacks. Ein Verstoß kann zur Entfernung deines Zugangs zum Mehrspielermodus führen.`,
        },
        {
          title: '8. Haftungsbeschränkung',
          body: `LETRIXA wird „WIE BESEHEN" ohne jegliche Gewährleistung bereitgestellt.

Wir sind NICHT verantwortlich für Datenverlust durch Deinstallation, Unterbrechungen des Mehrspielerdienstes, Geräteinkompatibilitäten, Verlust von Serien oder Statistiken durch technische Fehler oder indirekte bzw. Folgeschäden.`,
        },
        {
          title: '9. Datenschutz',
          body: `Deine Privatsphäre ist wichtig. Lies unsere Datenschutzerklärung, um zu verstehen, welche Daten wir erfassen, wie wir sie verwenden und welche Rechte du nach der DSGVO hast. Die Datenschutzerklärung ist integraler Bestandteil dieser Bedingungen: https://www.letrixa.app/privacy`,
        },
        {
          title: '10. Änderungen',
          body: `Wir behalten uns das Recht vor, diese Bedingungen jederzeit zu ändern. Über wichtige Änderungen informieren wir dich per Hinweis in der App und durch Aktualisierung des Datums „Zuletzt aktualisiert". Die fortgesetzte Nutzung nach den Änderungen gilt als Annahme der neuen Bedingungen.`,
        },
        {
          title: '11. Beendigung',
          body: `Du kannst die Nutzung von LETRIXA jederzeit beenden, indem du die App deinstallierst. Wir können deinen Zugang sperren, wenn du gegen diese Bedingungen verstößt, oder den Dienst mit vorheriger Ankündigung einstellen.

Die Deinstallation löscht alle deine lokalen Daten. Um auch die zugehörigen Serverdaten zu löschen, schreibe an letrixagame@gmail.com.`,
        },
        {
          title: '12. Streitbeilegung',
          body: `Diese Bedingungen unterliegen dem Recht Spaniens. Streitigkeiten werden vor den Gerichten von Ponferrada, Spanien, beigelegt. Vor einem Gerichtsverfahren versuchen wir, Streitigkeiten durch eine Mediation in gutem Glauben zu lösen.`,
        },
        {
          title: '13. Salvatorische Klausel',
          body: `Sollte ein Teil dieser Bedingungen als ungültig oder undurchsetzbar gelten, bleibt der Rest in vollem Umfang in Kraft.`,
        },
        {
          title: '14. Kontakt',
          body: `Bei Fragen zu diesen Allgemeinen Geschäftsbedingungen:

E-Mail: letrixagame@gmail.com
Web: https://www.letrixa.app/

Entwickler: Manuel López
Standort: Ponferrada, Spanien`,
        },
      ],
    },
  },
}
