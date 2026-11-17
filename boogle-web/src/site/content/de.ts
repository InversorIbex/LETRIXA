import type { SiteContent } from '../types'

export const de: SiteContent = {
  promo: {
    badge: 'WERBUNG ENTFERNT',
    strip: 'Mach vor dem 31. Dezember mit und sei für immer gratis Premium.',
    title: 'Tschüss, Werbung. Und Premium für immer gratis.',
    desc: 'LETRIXA zeigt keine Werbung mehr: keine Banner, keine Anzeigen zwischen den Partien. Und alle, die vor dem 31. Dezember dabei sind – bestehende und neue Spieler –, sind für immer kostenlos Premium, ohne Zahlung und ohne Anmeldung. Wer später kommt, muss es kaufen.',
    points: ['Private Ligen', 'Räume für bis zu 10 Spieler', 'Unbegrenzt Mehrspieler', 'Name ohne Suffix', 'Exklusive Bots', 'Cloud-Backup'],
    cta: 'Kostenlos bei Google Play laden',
  },
  ui: {
    skipToContent: 'Zum Inhalt springen',
    menu: 'Menü',
    language: 'Sprache',
    navGames: 'Hauptmenü',
    navHowToPlay: 'So wird gespielt',
    downloadTpl: '{app} herunterladen',
    playBadgeTop: 'Jetzt bei',
    discoverTpl: '{app} entdecken',
    joinWaitlist: 'Auf die Warteliste',
    statusFree: 'Kostenlos bei Google Play',
    statusBeta: 'Geschlossener Test',
    statusNew: 'Neu',
    breadcrumbHome: 'Startseite',
    onThisPage: 'Auf dieser Seite',
    faqTitle: 'Häufige Fragen',
    relatedTitle: 'Weiterlesen',
    footerTagline: 'Kostenlose Wortspiele für Android: Wörter finden, Freunde herausfordern und in der Rangliste aufsteigen.',
    footerGames: 'Spiele',
    footerGuides: 'Ratgeber',
    footerLegal: 'Rechtliches',
    browserDemo: 'Ein Brett im Browser ausprobieren',
    privacy: 'Datenschutzerklärung',
    terms: 'Nutzungsbedingungen',
    deleteAccount: 'Konto löschen',
    contact: 'Kontakt',
    legalDesc: {
      privacy: 'Wie LETRIXA deine Daten erhebt, nutzt und schützt: was auf deinem Handy bleibt, was auf unseren Servern liegt und deine Rechte nach der DSGVO.',
      terms: 'Nutzungsbedingungen von LETRIXA: erlaubte Nutzung, Premium-Käufe, Regeln für den Mehrspielermodus und Haftungsbeschränkung.',
      deleteAccount: 'So löschst du dein LETRIXA-Konto und alle zugehörigen Daten, in der App oder per E-Mail, und was dabei genau gelöscht wird.',
    },
    notFoundTitle: 'Seite nicht gefunden',
    notFoundDesc: 'Diese Seite hat sich irgendwo auf dem Spielbrett verirrt. Geh zurück zur Startseite oder wähle deine Sprache.',
    notFoundCta: 'Zur Startseite',
  },

  home: {
    title: 'Kostenlose Kreuzworträtsel & Wortspiele | Wexel & LETRIXA',
    description: 'Kostenlose Wortspiele für Android: Wexel, Kreuzworträtsel mit Buchstabenrad und Tagesrätsel; LETRIXA, Buchstabenbrett im Boggle-Stil mit Duellen; und LexiBlitz.',
    eyebrow: 'Wortspiele · Android',
    h1: 'Kostenlose Kreuzworträtsel und Wortspiele',
    lead: 'Drei Spiele, drei Arten, mit Wörtern zu spielen. Wexel ist unser Kreuzworträtsel-Spiel: Verbinde die Buchstaben eines Rads und fülle das Rätsel aus – ohne Werbung und ohne Internet. LETRIXA ist ein Buchstabenbrett im Boggle-Stil mit 1-gegen-1-Partien in Echtzeit. LexiBlitz ist pures Tempo: Pflichtbuchstaben, verbotene Buchstaben und eine Uhr, die nicht wartet.',
    wexel: {
      kind: 'Kreuzworträtsel',
      tagline: 'Wisch über das Rad. Füll das Kreuzworträtsel.',
      desc: 'Verbinde die Buchstaben eines Rads mit sechs oder sieben Buchstaben zu Wörtern und löse kleine Kreuzworträtsel. Keine Fragen, keine Uhr: Der Hinweis ist das Rad selbst. Kostenlos, ohne Werbung und ohne Internet.',
      points: ['Bis zu 700 kostenlose Kreuzworträtsel', 'Tagesrätsel: ein Wort mit 7 Buchstaben in 5 Versuchen', 'The Forge (Roguelike), 1-gegen-1-Duelle mit ELO und Räume mit Freunden', 'Auf Englisch, Spanisch, Portugiesisch, Französisch und Italienisch'],
    },
    letrixa: {
      tagline: 'Finde Wörter auf dem Brett. Schlag deine Freunde.',
      desc: 'Verbinde benachbarte Buchstaben zu Wörtern, bevor die Zeit abläuft – allein, gegen 17 Bots oder gegen echte Spieler, in 12 Sprachversionen.',
      points: ['1-gegen-1-Matchmaking in Echtzeit mit ELO', 'Private Räume und Duelle per Link', 'Jeden Tag ein Wort mit 7 Buchstaben'],
    },
    lexiblitz: {
      tagline: 'Bilde schnell Wörter. Gewinne die Runde.',
      desc: 'Jede Runde zeigt Buchstaben, die du der Reihe nach verwenden musst, und Buchstaben, die tabu sind. Reihe schnelle, gültige Wörter aneinander und entfessle den Vortex-Multiplikator.',
      points: ['300 Kampagnenlevel', 'Echtzeit-Arena und tägliche Turniere', '7 Sprachen, jede mit eigenem Wörterbuch'],
    },
    compareTitle: 'Welches Wortspiel passt zu dir?',
    compareLead: 'Alle drei sind kostenlos. Der Unterschied liegt im Tempo und in der Art der Herausforderung.',
    compareRows: [
      { label: 'Spielprinzip', letrixa: 'Benachbarte Buchstaben auf einem 4×4-, 5×5- oder 6×6-Brett verbinden', lexiblitz: 'Wörter tippen, die die Buchstabenregeln der Runde erfüllen', wexel: 'Du wischst über ein Buchstabenrad und füllst ein Kreuzworträtsel' },
      { label: 'Tempo', letrixa: '1 bis 2 Minuten pro Brett oder ganz ohne Uhr', lexiblitz: 'Runden von wenigen Sekunden; schnelle Wörter zählen doppelt', wexel: 'Keine Uhr: jedes Rätsel in deinem Tempo' },
      { label: 'Mit anderen', letrixa: 'Gewertetes 1 gegen 1, Räume mit Freunden und Duelle per Link', lexiblitz: 'Echtzeit-Arena, private Räume und rundenbasierte Duelle', wexel: '1-gegen-1-Duelle mit ELO, Räume für bis zu 5 und The Forge live' },
      { label: 'Tägliche Herausforderung', letrixa: 'Ein Wort mit 7 Buchstaben in 5 Versuchen finden', lexiblitz: 'Dasselbe Rätsel für alle, mit Serie', wexel: 'Ein Wort mit 7 Buchstaben in 5 Versuchen, mit Serie' },
      { label: 'Sprachen', letrixa: '12 Sprachversionen', lexiblitz: '7 Sprachen', wexel: '5 Sprachen (kein Deutsch)' },
    ],
    compareAvailability: 'Verfügbarkeit',
    guidesTitle: 'LETRIXA lernen: Regeln, Modi und Tipps',
    learnTitle: 'Spielen lernen: Regeln, Modi und Tipps',
    learnLead: 'Anleitungen für alle drei Spiele: die Kreuzworträtsel von Wexel, die Punktetabelle von LETRIXA und die Buchstabenregeln von LexiBlitz.',
    wexelGuides: [
      { title: 'Kostenlose Kreuzworträtsel mit Wexel', desc: 'Wie man ein Kreuzworträtsel ohne Fragen löst, nur mit dem Buchstabenrad, und was goldene Level sind.' },
      { title: 'Das Tagesrätsel von Wexel', desc: 'Ein Wort mit sieben Buchstaben, fünf Versuche und jeden Tag dasselbe Rätsel für alle.' },
      { title: 'The Forge, der Roguelike-Modus', desc: 'Runden mit begrenzten Zügen, Punkte pro Buchstabe und eine Verbesserung nach jeder Runde.' },
    ],
    lexiGuides: [
      { title: 'So spielst du LexiBlitz', desc: 'Blaue Buchstaben der Reihe nach, rote verboten, der Vortex und der goldene Buchstabe.' },
      { title: 'Die Spielmodi von LexiBlitz', desc: 'Kampagne, Echtzeit-Arena, Turniere, tägliche Herausforderung, Räume und Powerkarten.' },
      { title: 'LexiBlitz: häufige Fragen', desc: 'Preis, Sprachen, mit Freunden spielen und die tägliche Herausforderung.' },
    ],
    whyTitle: 'Gemacht für alle, die Wörter lieben',
    why: [
      { title: 'Echte Wörterbücher in jeder Sprache', desc: 'Jede Sprache hat ihre eigene Wortliste und Buchstabenverteilung – du spielst also immer in der Sprache, die du wirklich sprichst.' },
      { title: 'Kostenlos und ohne Abo', desc: 'Alle drei Spiele sind kostenlos. Wexel und LETRIXA haben keine Werbung, und Premium bei LETRIXA ist ein Einmalkauf – nie eine Monatsgebühr.' },
      { title: 'Unabhängig und aus Spanien', desc: 'Wexel, LETRIXA und LexiBlitz werden von einem unabhängigen Entwickler aus Ponferrada (Spanien) entworfen und entwickelt und regelmäßig aktualisiert.' },
    ],
    faq: [
      { q: 'Was ist Wexel?', a: 'Ein Kreuzworträtsel-Spiel mit Buchstabenrad: Du wischst über sechs oder sieben Buchstaben und bildest die Wörter, die ein kleines Kreuzworträtsel füllen. Es gibt bis zu 700 Level, ein Tagesrätsel, The Forge und 1-gegen-1-Duelle, und es funktioniert offline. Wexel gibt es auf Englisch, Spanisch, Portugiesisch, Französisch und Italienisch, noch nicht auf Deutsch.' },
      { q: 'Sind Wexel, LETRIXA und LexiBlitz kostenlos?', a: 'Ja. Wexel ist wirklich kostenlos: keine Werbung, keine Käufe, kein Abo. LETRIXA ist kostenlos bei Google Play und hat keine Werbung mehr; wer vor dem 31. Dezember einsteigt, bekommt Premium sogar für immer gratis. Auch LexiBlitz ist komplett kostenlos spielbar.' },
      { q: 'Kann ich auf dem iPhone oder am PC spielen?', a: 'Noch nicht. Alle drei Spiele sind vorerst Android-Apps, eine iOS-Version gibt es nicht.' },
      { q: 'Mit welchem Spiel soll ich anfangen?', a: 'Wenn du Kreuzworträtsel magst und es ruhig angehen willst, fang mit Wexel an. Wenn du gern versteckte Wörter in einem Raster suchst, probier [LETRIXA](page:letrixa). Wenn dir schnelle Reflexe und kurze Runden liegen, LexiBlitz. Mit allen dreien kannst du Freunde herausfordern.' },
      { q: 'In welchen Sprachen kann ich spielen?', a: 'LETRIXA hat 12 Sprachversionen: Spanisch, Englisch (USA und UK), Französisch, Deutsch, Italienisch, Portugiesisch (Brasilien und Portugal), Niederländisch, Indonesisch, Türkisch und Polnisch. LexiBlitz gibt es auf Spanisch, Englisch, Deutsch, Französisch, Italienisch, Portugiesisch und Türkisch. Wexel gibt es auf Englisch (USA und UK), Spanisch, Portugiesisch (Brasilien und Portugal), Französisch und Italienisch.' },
    ],
    ctaTitle: 'Such dir ein Spiel aus und leg los',
    ctaDesc: 'Bei keinem musst du dich zum Spielen registrieren. Starte mit den Kreuzworträtseln von Wexel oder entdecke LETRIXA und LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA: Wörter aus Buchstaben bilden – gratis Wortspiel',
    description: 'Bilde Wörter aus Buchstaben auf Brettern von 4×4 bis 6×6 – wie ein Buchstabensalat gegen die Uhr. 1 gegen 1 mit ELO, Räume mit Freunden, 17 Bots und Wort des Tages.',
    eyebrow: 'Kostenloses Wortspiel für Android',
    h1: 'LETRIXA: das Wortspiel im Boggle-Stil für dich und deine Freunde',
    lead: 'Verbinde benachbarte Buchstaben zu Wörtern, bevor die Uhr abläuft. Trainiere allein oder gegen Bots, steig in 1-gegen-1-Partien in Echtzeit in der ELO-Wertung auf und halte deine Serie mit einem neuen Wort aus 7 Buchstaben pro Tag.',
    stats: [
      { value: '12', label: 'Sprachen' },
      { value: '100', label: 'Erfolge' },
      { value: '17', label: 'Bots' },
      { value: '11', label: 'ELO-Ligen' },
    ],
    howTitle: 'So spielst du LETRIXA',
    howLead: 'Die Regeln passen in drei Schritte. Alle Regeln, die Punktetabelle und Tipps findest du in unserem [Ratgeber zur Boggle-Alternative](page:howToPlay).',
    howSteps: [
      { title: 'Buchstaben verbinden', desc: 'Tippe oder wische über Buchstaben, die sich berühren – waagerecht, senkrecht oder diagonal. Jedes Feld darf pro Wort nur einmal verwendet werden.' },
      { title: 'Gültige Wörter bilden', desc: 'Ein Wort braucht mindestens drei Buchstaben und muss im Wörterbuch der gewählten Sprache stehen. Gültige Wörter leuchten grün auf.' },
      { title: 'Auf lange Wörter setzen', desc: 'Ein Wort mit 3 Buchstaben bringt 1 Punkt, eines mit 8 Buchstaben 15. Lange Wörter lohnen sich – achte auf Vorsilben und Endungen.' },
    ],
    modesTitle: 'Sechs Arten zu spielen',
    modesLead: 'Allein, gegen Bots, gegen die Uhr oder gegen echte Menschen. Du entscheidest, wie du dich misst.',
    modes: [
      { tag: 'Gewertet · ELO', title: '1 gegen 1 in Echtzeit', desc: 'Wir finden einen Gegner auf deinem Niveau und ihr spielt live, Runde für Runde. Jede Partie verändert deine ELO-Wertung.', guide: 'competitive' },
      { tag: 'Bis zu 4 Spieler (10 mit Premium)', title: 'Räume mit Freunden', desc: 'Erstelle einen Raum, teile Code oder QR-Code und spielt 1 bis 5 Runden auf demselben Brett mit Live-Rangliste.', guide: 'friends' },
      { tag: 'Asynchrones 1 gegen 1', title: 'Duelle', desc: 'Fordere einen Freund per Link heraus. Ihr spielt dasselbe Brett, wann ihr wollt, und die höhere Punktzahl gewinnt.', guide: 'friends' },
      { tag: '17 Gegner', title: 'Bot-Modus', desc: 'Tritt gegen 17 Bots mit eigener Persönlichkeit an, von leicht bis Experte, und hol dir bis zu drei Sterne pro Bot.', guide: 'offline' },
      { tag: 'Ein Wort pro Tag', title: 'Tägliche Herausforderung', desc: 'Finde das versteckte Wort mit 7 Buchstaben in fünf Versuchen. Alle, die in deiner Sprache spielen, haben dasselbe Wort.', guide: 'daily' },
      { tag: 'Training', title: 'Einzelspieler', desc: 'Die Modi Klassisch, Unendlich und Erforscher auf 4×4-, 5×5- und 6×6-Brettern, in deinem eigenen Tempo.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Alles rund ums Spiel',
    features: [
      { title: 'Globale Rangliste und Rangliste pro Sprache', desc: 'Steig in 11 Ligen vom Anfänger zur Legende auf. Saisons dauern drei Monate, die Top 3 jeder Sprache erhalten ein Abzeichen.' },
      { title: 'Freundesliste', desc: 'Füge Freunde per Link hinzu, sieh dir ihre ELO an und fordere sie jederzeit zum Duell heraus.' },
      { title: 'Private Ligen', desc: 'Ein Premium-Spieler erstellt die Liga, deine Freunde treten mit einem 6-stelligen Code bei – auch mit der Gratisversion.' },
      { title: '100 Erfolge und 15 Level', desc: 'Schalte Erfolge für Wörter, Serien, Duelle und Bots frei und steig mit jedem gefundenen Wort im Level auf.' },
      { title: 'Keine Registrierungspflicht', desc: 'Leg sofort los. Ein Konto brauchst du nur, um Premium zu kaufen und deinen Fortschritt zu synchronisieren.' },
      { title: 'Tippen oder wischen', desc: 'Wähle, wie du Buchstaben auswählst – mit Soundeffekten, Vibration und einem Tipp-Button, wenn du nicht weiterkommst.' },
    ],
    premiumTitle: 'Premium: einmal zahlen, kein Abo',
    premiumDesc: 'LETRIXA ist kostenlos und werbefrei. Wer mehr will, zahlt für Premium einmalig 4,99 € – gültig für fünf Jahre. Wer vor dem 31. Dezember dabei ist, bekommt es für immer gratis.',
    premiumPoints: ['Unbegrenzt Mehrspieler (gratis: 15 Partien pro Tag)', 'Räume für bis zu 10 Spieler', 'Private Ligen erstellen', 'Exklusive Bots', 'Fortschritt in der Cloud gespeichert'],
    languagesTitle: 'Spiele in 12 Sprachversionen',
    languagesDesc: 'Jede Version hat ihr eigenes Wörterbuch und ihre eigene Buchstabenverteilung, damit sich die Bretter in jeder Sprache natürlich anfühlen. Auch die Ranglisten sind nach Sprachen getrennt.',
    faq: [
      { q: 'Ist LETRIXA kostenlos?', a: 'Ja. LETRIXA lässt sich kostenlos herunterladen und spielen, ohne Werbung. Premium ist ein optionaler Einmalkauf, der fünf Jahre lang Extras freischaltet – wer vor dem 31. Dezember dabei ist, bekommt es für immer gratis.' },
      { q: 'Brauche ich ein Konto?', a: 'Nein. Du kannst sofort spielen. Ein Konto brauchst du nur für Premium und um deinen Fortschritt auf mehreren Geräten zu behalten.' },
      { q: 'Funktioniert LETRIXA ohne Internet?', a: 'Training, Bot-Modus und die tägliche Herausforderung funktionieren offline. Für 1 gegen 1, Räume, Duelle und Ranglisten brauchst du Internet. Mehr dazu im Ratgeber zum [Wortspiel ohne Internet](page:offline).' },
      { q: 'Gibt es eine iPhone-Version?', a: 'Noch nicht. LETRIXA gibt es vorerst nur für Android, über Google Play.' },
      { q: 'Wie werden die Punkte berechnet?', a: 'Jedes Wort bringt Punkte nach seiner Länge: 3 Buchstaben = 1 Punkt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 und 8 oder mehr = 15.' },
      { q: 'Ist LETRIXA dasselbe wie Boggle?', a: 'Nein. LETRIXA ist ein eigenständiges Spiel, inspiriert vom klassischen Buchstabenraster, mit Online-Mehrspielermodus, ELO-Rangliste und Wörterbüchern in 12 Sprachversionen. Es steht in keiner Verbindung zu Boggle oder Hasbro.' },
    ],
    ctaTitle: 'Bereit, Wörter zu finden?',
    ctaDesc: 'Lade LETRIXA kostenlos für Android herunter und fordere noch heute deine Freunde heraus.',
  },

  guides: {
    howToPlay: {
      title: 'Boggle-Alternative online: Regeln und Tipps | LETRIXA',
      description: 'Die Boggle-Alternative online auf Deutsch: Regeln, Punktetabelle, Bretter von 4×4 bis 6×6 und Tipps, um mehr Wörter zu finden. Kostenlos mit LETRIXA.',
      crumb: 'Regeln und Tipps',
      card: { title: 'So spielst du die Boggle-Alternative', desc: 'Regeln, Punktetabelle, Brettgrößen und Tipps für mehr Wörter.' },
      eyebrow: 'Regeln · Punkte · Tipps',
      h1: 'Boggle-Alternative online: so wird gespielt',
      lead: 'Wenn du den Klassiker mit den Buchstabenwürfeln kennst, kennst du auch die Idee: in einem Buchstabenraster so viele Wörter wie möglich finden, bevor die Zeit abläuft. So funktioniert es bei LETRIXA – mit Online-Gegnern und Wörterbüchern in 12 Sprachversionen, natürlich auch auf Deutsch.',
      sections: [
        {
          id: 'prinzip',
          h2: 'Was ist ein Spiel im Boggle-Stil?',
          body: [
            'Es ist ein Suchsel mit Kniff: Die Wörter stehen nicht in geraden Linien. Du baust sie selbst, indem du Buchstaben verbindest, die sich auf einem quadratischen Brett berühren. Je mehr Wörter du findest – und je länger sie sind –, desto mehr Punkte bekommst du.',
            'LETRIXA bringt dieses Prinzip aufs Handy. Keine Würfel zum Schütteln, keine Sanduhr und keine Diskussion darüber, ob ein Wort zählt: Das Spiel prüft jedes Wort sofort im Wörterbuch.',
          ],
        },
        {
          id: 'regeln',
          h2: 'Die Regeln',
          body: ['Für jedes Brett gelten dieselben einfachen Regeln:'],
          list: [
            'Verbinde benachbarte Buchstaben: waagerecht, senkrecht oder **diagonal**.',
            'Jedes Feld darf im selben Wort **nur einmal** vorkommen.',
            'Wörter müssen **mindestens 3 Buchstaben** haben.',
            'Es zählen nur Wörter aus dem Wörterbuch der gewählten Sprache.',
            'Tippe die Buchstaben einzeln an oder wische mit dem Finger darüber – ganz wie du magst.',
          ],
        },
        {
          id: 'punkte',
          h2: 'Punkte: warum lange Wörter zählen',
          body: ['Die Punkte steigen viel schneller als die Wortlänge. Ein einziges langes Wort kann mehr wert sein als mehrere kurze.'],
          table: {
            head: ['Wortlänge', 'Punkte'],
            rows: [['3 Buchstaben', '1'], ['4 Buchstaben', '3'], ['5 Buchstaben', '5'], ['6 Buchstaben', '7'], ['7 Buchstaben', '10'], ['8 Buchstaben oder mehr', '15']],
          },
        },
        {
          id: 'bretter',
          h2: 'Brettgrößen und Trainingsmodi',
          body: [
            'Im Einzelspieler wählst du ein 4×4-, 5×5- oder 6×6-Brett. Im Modus Klassisch hängt die Zeit von der Größe ab: 1 Minute bei 4×4, 1 Minute 30 Sekunden bei 5×5 und 2 Minuten bei 6×6. Größere Bretter verstecken mehr und längere Wörter.',
          ],
          list: [
            '**Klassisch**: Zeitlimit mit Bonuswörtern.',
            '**Unendlich**: keine Uhr, und du kannst das Brett jederzeit wechseln.',
            '**Erforscher**: Versuche, alle möglichen Wörter des Bretts zu finden.',
          ],
        },
        {
          id: 'unterschiede',
          h2: 'Was ist anders als beim Brettspiel?',
          body: ['Das Grundprinzip bleibt, aber online geht mehr, als eine Pappschachtel kann:'],
          list: [
            '1-gegen-1-Partien in Echtzeit gegen Spieler auf deinem Niveau, mit [ELO-Wertung](page:competitive).',
            'Private Räume und Duelle per Link, um [mit Freunden zu spielen](page:friends), egal wo sie sind.',
            'Ein [tägliches Worträtsel](page:daily) mit Serie und Saison-Rangliste.',
            '17 Bots zum Üben, sogar [ohne Internetverbindung](page:offline).',
            'Wörterbücher in 12 Sprachversionen.',
          ],
        },
        {
          id: 'tipps',
          h2: 'Tipps, um mehr Wörter zu finden',
          list: [
            'Achte auf häufige Vorsilben und Endungen im Deutschen – VER-, BE-, GE-, -EN, -ER, -UNG – und baue darum herum.',
            'Vergiss die Diagonalen nicht: Das sind die Verbindungen, die man am häufigsten übersieht.',
            'Hast du ein kurzes Wort gefunden, versuch es zu verlängern. In einem Wort mit 4 Buchstaben kann eines mit 6 stecken.',
            'Vokale sind die Brücken des Bretts. Wenn du feststeckst, fang bei ihnen an.',
            'Nutze den Tipp-Button, wenn du nichts mehr siehst: Er zeigt dir ein Wort, das auf dem Brett liegt.',
          ],
        },
      ],
      faq: [
        { q: 'Zählen diagonale Wörter?', a: 'Ja. Buchstaben, die sich an den Ecken berühren, sind ebenfalls Nachbarn – diagonale Verbindungen sind also gültig.' },
        { q: 'Darf ich denselben Buchstaben zweimal in einem Wort verwenden?', a: 'Nur, wenn der Buchstabe auf zwei verschiedenen Feldern liegt. Ein Feld kann im selben Wort nicht erneut verwendet werden.' },
        { q: 'Ist das Spiel kostenlos?', a: 'Ja, LETRIXA ist für Android kostenlos. [Hier siehst du alles, was LETRIXA bietet](page:letrixa).' },
      ],
      note: 'Boggle ist eine eingetragene Marke von Hasbro. LETRIXA ist ein unabhängiges Spiel und steht in keiner Verbindung zu Hasbro.',
    },

    friends: {
      title: 'Wortspiel mit Freunden online spielen | LETRIXA',
      description: 'Ein Multiplayer-Wortspiel für dich und deine Freunde: private Räume mit Code oder QR, Duelle per Link, Freundesliste und private Ligen. Gratis für Android.',
      crumb: 'Mit Freunden spielen',
      card: { title: 'Ein Wortspiel mit Freunden spielen', desc: 'Private Räume, Duelle per Link, Freundesliste und private Ligen.' },
      eyebrow: 'Mehrspieler · Räume · Duelle',
      h1: 'Ein Multiplayer-Wortspiel, das du mit Freunden spielst',
      lead: 'Ob ihr auf demselben Sofa sitzt oder in verschiedenen Ländern lebt: LETRIXA bietet dir drei Wege, mit Leuten zu spielen, die du kennst – Live-Räume, Duelle, die jeder spielt, wann er kann, und private Ligen.',
      sections: [
        {
          id: 'raeume',
          h2: 'Live-Räume mit Code oder QR-Code',
          body: [
            'Erstelle einen Raum, wähle die Anzahl der Runden (1 bis 5) und teile den Code. Sitzen deine Freunde neben dir, scannen sie einfach den QR-Code auf deinem Bildschirm.',
            'Alle spielen gleichzeitig dasselbe Brett, und die Rangliste aktualisiert sich live. Räume von Gratisspielern fassen bis zu 4 Personen, mit Premium bis zu 10.',
          ],
        },
        {
          id: 'duelle',
          h2: 'Duelle: spielen, wann es passt',
          body: [
            'Ihr findet keinen gemeinsamen Zeitpunkt? Schick ein Duell. Du teilst einen Link oder Code, jeder spielt dasselbe Brett, wann er kann, und die höhere Punktzahl gewinnt.',
            'Ein Duell bleibt bis zu eine Woche offen, und Duelle bringen auch Saisonpunkte.',
          ],
        },
        {
          id: 'freundesliste',
          h2: 'Deine Freundesliste',
          body: [
            'Lade Freunde per Link ein: Sobald sie ihn öffnen und annehmen, steht ihr gegenseitig in eurer Liste. Von dort siehst du ihre ELO, die Rangliste unter Freunden und kannst sie zum Duell herausfordern.',
          ],
        },
        {
          id: 'ligen',
          h2: 'Private Ligen für deine Gruppe',
          body: [
            'Für Gruppen, die regelmäßig spielen, gibt es private Ligen mit eigener Rangliste für 7, 14 oder 30 Tage. Ein Premium-Spieler erstellt sie und teilt einen 6-stelligen Code; beitreten kann jeder, auch mit der Gratisversion.',
          ],
        },
        {
          id: 'loslegen',
          h2: 'So spielst du mit Freunden',
          ordered: true,
          list: [
            'Installiere LETRIXA auf deinem Android-Handy. Es ist kostenlos.',
            'Öffne den Mehrspielermodus und erstelle einen Raum oder starte ein Duell.',
            'Schick deinen Freunden den Code, den QR-Code oder den Link.',
            'Spielt dasselbe Brett und vergleicht eure Punkte.',
          ],
        },
      ],
      faq: [
        { q: 'Brauchen meine Freunde die App?', a: 'Ja, alle spielen in der LETRIXA-App für Android. Öffnet jemand deinen Einladungslink ohne installierte App, landet er bei Google Play, um sie herunterzuladen.' },
        { q: 'Können wir in verschiedenen Sprachen spielen?', a: 'Jeder Raum wird in seiner eigenen Sprache gespielt. Ist deine App auf eine andere Sprache eingestellt, weist LETRIXA dich vor dem Beitritt darauf hin, und die Partie läuft in der Sprache des Raums.' },
        { q: 'Gibt es ein Limit für Partien?', a: 'Gratisspieler können 15 Mehrspielerpartien pro Tag spielen. Mit Premium entfällt das Limit. Lust auf mehr Wettkampf? Probier das [gewertete 1 gegen 1](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Wortspiel 1 gegen 1 online mit ELO-Rangliste | LETRIXA',
      description: 'Gewertete Wortduelle 1 gegen 1 in Echtzeit: Matchmaking nach ELO, 11 Ligen vom Anfänger zur Legende, dreimonatige Saisons und Ranglisten pro Sprache.',
      crumb: '1 gegen 1 und ELO',
      card: { title: 'Gewertete 1-gegen-1-Wortduelle mit ELO', desc: 'Matchmaking, ELO-Wertung, 11 Ligen und Saisons.' },
      eyebrow: 'Gewertet · Echtzeit',
      h1: 'Das Wortspiel für Ehrgeizige: 1 gegen 1 online mit ELO',
      lead: 'Du willst mehr als lockere Partien? Im gewerteten Modus von LETRIXA triffst du auf echte Menschen deines Niveaus, jede Partie zählt, und deine Wertung entscheidet, in welcher Liga du spielst.',
      sections: [
        {
          id: 'matchmaking',
          h2: '1-gegen-1-Matchmaking in Echtzeit',
          body: [
            'Wähle das Partieformat, und LETRIXA sucht dir einen Gegner mit ähnlichem Niveau, der dasselbe sucht. Ihr spielt live dasselbe Brett, Runde für Runde, mit beiden Punktständen auf dem Bildschirm – und du kannst deinem Gegner eine Reaktion schicken.',
          ],
        },
        {
          id: 'elo',
          h2: 'So funktioniert die ELO-Wertung',
          body: [
            'Alle starten mit 1000 ELO. Ein Sieg gegen einen stärkeren Spieler bringt mehr Punkte als gegen einen schwächeren, und eine Niederlage gegen einen niedriger eingestuften Gegner kostet mehr. Auch die Rundenzahl der Partie beeinflusst, wie stark sich deine Wertung verändert.',
            'Nur Mehrspielerpartien verändern deine ELO. Brichst die Verbindung am Ende einer Partie ab, wird das Ergebnis gespeichert, sobald du wieder online bist.',
          ],
        },
        {
          id: 'ligen',
          h2: '11 Ligen, vom Anfänger zur Legende',
          body: ['Deine ELO bestimmt, in welcher der elf Ligen du spielst – von unten nach oben:'],
          ordered: true,
          list: ['Anfänger', 'Lehrling', 'Bronze', 'Silber', 'Gold', 'Saphir', 'Rubin', 'Diamant', 'Meister', 'Großmeister', 'Legende'],
        },
        {
          id: 'saisons',
          h2: 'Dreimonatige Saisons und Abzeichen',
          body: [
            'Die Ranglisten laufen in Saisons von drei Monaten. Zum Saisonende erhalten die drei Besten jeder Sprache ein exklusives Abzeichen.',
          ],
        },
        {
          id: 'ranglisten',
          h2: 'Globale Rangliste und Rangliste pro Sprache',
          body: [
            'Es gibt eine globale Rangliste und eine pro Sprache. So misst du dich mit Leuten, die mit demselben Wörterbuch spielen. Auch das [tägliche Worträtsel](page:daily) hat seine eigene Saison-Rangliste.',
          ],
        },
        {
          id: 'bots',
          h2: 'Aufwärmen gegen Bots',
          body: [
            'Vor einer gewerteten Partie kannst du gegen 17 Bots mit eigener Persönlichkeit trainieren, von leicht bis Experte. Bot-Partien verändern deine ELO nicht, bringen aber Saisonpunkte – und du kannst sie [ohne Internet](page:offline) spielen.',
          ],
        },
      ],
      faq: [
        { q: 'Ist das 1 gegen 1 kostenlos?', a: 'Ja. Gratisspieler können 15 Mehrspielerpartien pro Tag spielen, mit Premium unbegrenzt.' },
        { q: 'Spiele ich gegen jemanden auf meinem Niveau?', a: 'Das Matchmaking bevorzugt Spieler mit ähnlicher ELO, die dasselbe Format gewählt haben.' },
        { q: 'Kann ich auch mit Leuten spielen, die ich kenne?', a: 'Klar. Private Räume und Duelle laufen ohne Matchmaking: So kannst du [mit Freunden spielen](page:friends).' },
      ],
    },

    daily: {
      title: 'Wort des Tages mit 7 Buchstaben – wie Wordle | LETRIXA',
      description: 'Errate das Wort des Tages mit 7 Buchstaben in fünf Versuchen, wie bei Wordle. Dasselbe Wort für alle in deiner Sprache, mit Serie und Saisonrangliste. Gratis.',
      crumb: 'Tägliches Worträtsel',
      card: { title: 'Das tägliche Worträtsel', desc: 'Ein Wort mit 7 Buchstaben pro Tag, fünf Versuche und eine Saison-Rangliste.' },
      eyebrow: 'Ein Wort pro Tag',
      h1: 'Wort des Tages: Errate das Wort mit 7 Buchstaben, wie bei Wordle',
      lead: 'Jeden Tag versteckt LETRIXA ein Wort mit 7 Buchstaben. Du hast fünf Versuche, und je schneller du es findest, desto mehr Punkte bekommst du. Das dauert nur ein paar Minuten, und alle, die in deiner Sprache spielen, haben dasselbe Wort.',
      sections: [
        {
          id: 'ablauf',
          h2: 'So funktioniert die tägliche Herausforderung',
          body: [
            'Bilde ein Wort mit 7 Buchstaben und bestätige es. Nach jedem Versuch zeigen dir die Buchstaben, ob sie an der richtigen Stelle stehen oder zwar im Wort vorkommen, aber woanders – so kommst du mit jedem Versuch näher. Du hast fünf Versuche.',
            'Das Wort wechselt um Mitternacht und ist für alle in deiner Sprache gleich. So kannst du deine Ergebnisse leicht mit Freunden vergleichen.',
          ],
        },
        {
          id: 'punkte',
          h2: 'So werden die Punkte berechnet',
          body: [
            'Deine Punktzahl hängt davon ab, im wievielten Versuch du das Wort findest, plus ein Zeitbonus von bis zu 35 Punkten, der jede Minute um 7 sinkt und nach fünf Minuten weg ist. Maximal sind 135 Punkte möglich.',
          ],
          table: {
            head: ['Gelöst im …', 'Grundpunkte'],
            rows: [['1. Versuch', '100'], ['2. Versuch', '80'], ['3. Versuch', '60'], ['4. Versuch', '40'], ['5. Versuch', '20']],
          },
        },
        {
          id: 'serie',
          h2: 'Serien und Erinnerungen',
          body: [
            'Spiel jeden Tag, um deine Serie zu verlängern. Es gibt Erfolge für Serien von 3 bis 180 Tagen, und du kannst eine tägliche Erinnerung einstellen, damit du kein Wort verpasst.',
          ],
        },
        {
          id: 'rangliste',
          h2: 'Eine Saison-Rangliste für das Rätsel',
          body: [
            'Die Punkte der täglichen Herausforderung werden über die ganze Saison addiert. Am Ende erhalten die drei Besten jeder Sprache ein Abzeichen – Beständigkeit zählt also mehr als ein Glückstag. Die Saisons funktionieren wie beim [gewerteten 1 gegen 1](page:competitive).',
          ],
        },
        {
          id: 'teilen',
          h2: 'Ergebnis teilen, ohne zu spoilern',
          body: [
            'Wenn du fertig bist, kannst du ein Raster aus farbigen Quadraten teilen, das zeigt, wie viele Versuche du gebraucht hast – ohne das Wort zu verraten.',
          ],
        },
        {
          id: 'woerter',
          h2: 'Sorgfältig ausgewählte Wörter',
          body: [
            'Die Tageswörter stammen aus geprüften Listen für jede Sprache, nicht aus zufälligen Wörterbucheinträgen – obskure Abkürzungen bleiben dir erspart. Sie folgen einer festen Reihenfolge, sodass sich jahrelang kein Wort wiederholt.',
          ],
        },
      ],
      faq: [
        { q: 'Wann wechselt das Wort?', a: 'Um Mitternacht, nach dem Datum auf deinem Handy.' },
        { q: 'Kann ich das tägliche Worträtsel offline spielen?', a: 'Ja. Die Wortlisten sind in der App enthalten, deshalb funktioniert die Herausforderung ohne Verbindung. Sieh dir an, was du sonst noch [ohne Internet spielen](page:offline) kannst.' },
        { q: 'Kann ich das Rätsel des Tages wiederholen?', a: 'Nein. Jede tägliche Herausforderung kann nur einmal gespielt werden, damit alle die gleichen Chancen haben.' },
      ],
      note: 'Wordle ist eine eingetragene Marke der The New York Times Company. LETRIXA ist ein unabhängiges Spiel und steht in keiner Verbindung zu ihr.',
    },

    offline: {
      title: 'Wortspiel ohne Internet: offline spielen | LETRIXA',
      description: 'Ein Wortspiel ohne Internet: Training auf Brettern von 4×4 bis 6×6, 17 Bots von leicht bis Experte und die tägliche Herausforderung. Kostenlos für Android.',
      crumb: 'Ohne Internet spielen',
      card: { title: 'Ein Wortspiel ohne Internet spielen', desc: 'Trainingsmodi, 17 Bots und die tägliche Herausforderung offline.' },
      eyebrow: 'Allein · ohne Verbindung',
      h1: 'Ein Wortspiel ohne Internet für Momente ohne Empfang',
      lead: 'Im Flugzeug, in der U-Bahn oder einfach, um Datenvolumen zu sparen: Die Wörterbücher von LETRIXA sind in der App enthalten. So kannst du auch ohne Internetverbindung weiter Wörter finden.',
      sections: [
        {
          id: 'offline-spielen',
          h2: 'Was du offline spielen kannst',
          body: ['Alles, woran keine anderen Spieler beteiligt sind, funktioniert ohne Internet:'],
          list: [
            'Das **Training im Einzelspieler**, in den Modi Klassisch, Unendlich oder Erforscher.',
            'Der **Bot-Modus** gegen 17 Gegner.',
            'Die **[tägliche Herausforderung](page:daily)** mit ihrem Wort aus 7 Buchstaben.',
          ],
        },
        {
          id: 'training',
          h2: 'Trainiere in deinem Tempo',
          body: [
            'Wähle ein 4×4-, 5×5- oder 6×6-Brett und einen Modus. Klassisch bringt eine Uhr und Bonuswörter; Unendlich hat kein Zeitlimit und lässt dich das Brett frei wechseln; Erforscher fordert dich heraus, alle Wörter des Bretts zu finden.',
            'So lernst du häufige Buchstabenkombinationen am besten, bevor du gegen Menschen spielst. Die Regeln erklärt unser [Ratgeber zur Boggle-Alternative](page:howToPlay).',
          ],
        },
        {
          id: 'bots',
          h2: '17 Bots mit eigener Persönlichkeit',
          body: [
            'Die Bots decken vier Schwierigkeitsstufen ab, von leicht bis Experte. Besiege sie, um bis zu drei Sterne pro Bot zu holen, im Level aufzusteigen und Erfolge freizuschalten. Einige Bots sind Premium-Spielern vorbehalten.',
          ],
        },
        {
          id: 'online',
          h2: 'Was eine Verbindung braucht',
          body: [
            'Alles mit anderen Spielern braucht Internet: 1 gegen 1 in Echtzeit, Räume, Duelle, Freunde und Ranglisten. Sobald du wieder online bist, kannst du direkt eine [Partie mit Freunden](page:friends) oder ein [gewertetes 1 gegen 1](page:competitive) starten.',
          ],
        },
        {
          id: 'tipps',
          h2: 'Das Beste aus dem Offline-Spiel herausholen',
          list: [
            'Nutze den Modus Erforscher, um zu sehen, welche Wörter dir auf jedem Brett entgangen sind.',
            'Trainiere auf 6×6-Brettern, um lange Wörter zu entdecken – sie bringen bis zu 15 Punkte.',
            'Tritt noch einmal gegen Bots an, die du nur mit einem Stern besiegt hast, und hol dir alle drei.',
          ],
        },
      ],
      faq: [
        { q: 'Muss ich zusätzlich etwas herunterladen?', a: 'Nein. Die Wörterbücher sind bei der Installation bereits in der App enthalten.' },
        { q: 'Wird mein Fortschritt offline gespeichert?', a: 'Ja. Deine Statistiken und Erfolge werden auf deinem Handy gespeichert. Mit Premium werden sie zusätzlich in der Cloud gesichert.' },
        { q: 'Ist das Offline-Spielen kostenlos?', a: 'Ja. Training, Bots und die tägliche Herausforderung sind kostenlos; nur einige exklusive Bots erfordern Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Kreuzworträtsel, Buchstabenrad und Anagramme: gratis Spiele',
      description: 'Kreuzworträtsel mit Buchstabenrad, Anagramme, Buchstabensalat und Wort des Tages: welches kostenlose Wortspiel für Android passt – ohne Werbung und Internet.',
      crumb: 'Kreuzworträtsel und Buchstabenrad',
      card: { title: 'Kreuzworträtsel, Buchstabenrad und Anagramme', desc: 'Welches Spiel passt, wenn du Kreuzworträtsel, Buchstabensalat, Anagramme oder das Wort des Tages magst.' },
      eyebrow: 'Kostenlose Wortspiele',
      h1: 'Kreuzworträtsel, Buchstabenrad und andere kostenlose Wortspiele',
      lead: 'Du magst Kreuzworträtsel, Buchstabensalat oder das Wort des Tages? Hier steht, welches unserer Spiele wozu passt. Alle sind kostenlos für Android, und Wexel und LETRIXA laufen ohne Internet.',
      sections: [
        {
          id: 'kreuzwortraetsel',
          h2: 'Kostenlose Kreuzworträtsel mit Buchstabenrad',
          body: [
            'In [Wexel](wexel:crosswords) ist jedes Level ein kleines Kreuzworträtsel aus fünf bis acht Wörtern. Es gibt keine Fragen: Der Hinweis ist ein Rad mit sechs oder sieben Buchstaben, und alle Wörter des Rätsels werden daraus gebildet. Du wischst von Buchstabe zu Buchstabe, und steht das Wort im Gitter, wird es eingetragen.',
            'Es gibt **bis zu 700 Kreuzworträtsel** (450 auf Englisch), ohne Uhr und ohne Werbung. Wexel gibt es auf Englisch, Spanisch, Portugiesisch, Französisch und Italienisch – noch nicht auf Deutsch.',
          ],
        },
        {
          id: 'buchstabenrad',
          h2: 'Spiele mit Buchstabenrad: mehr als Kreuzworträtsel',
          body: [
            'Das Rad kann noch mehr. Wexel hat auch **das wachsende Rad**, das mit vier Buchstaben beginnt und jedes Mal einen dazubekommt, wenn du alle Wörter gefunden hast, und [The Forge](wexel:forge), ein Roguelike-Rad, bei dem du die Buchstaben selbst auswählst und jedes Wort nach seinen Buchstaben punktet.',
          ],
        },
        {
          id: 'buchstabensalat',
          h2: 'Wenn du Buchstabensalat magst: Wörter auf einem Brett suchen',
          body: [
            'Beim Buchstabensalat verstecken sich die Wörter in geraden Linien. In [LETRIXA](page:letrixa) ist das Brett 4×4 bis 6×6 groß, und Wörter entstehen, indem du benachbarte Buchstaben in jede Richtung verbindest, auch diagonal und um die Ecke – es gibt immer mehr, als man denkt. Es ist eine [Boggle-Alternative](page:howToPlay), gegen die Uhr und gegen andere Menschen, und zwar auf Deutsch.',
          ],
        },
        {
          id: 'anagramme',
          h2: 'Anagramme: Wörter aus Buchstaben bilden',
          body: [
            'Wenn du gern alle möglichen Wörter aus ein paar Buchstaben herausholst, passen beide Spiele. In LETRIXA zählen lange Wörter viel mehr als kurze, also lohnt es sich, nach Vorsilben und Endungen zu suchen. In Wexel versteckt jedes Rad mehrere Wörter auf einmal.',
          ],
        },
        {
          id: 'wort-des-tages',
          h2: 'Das Wort des Tages mit 7 Buchstaben, wie bei Wordle',
          body: [
            'Beide haben ein Tagesrätsel nach derselben Idee: ein Wort mit sieben Buchstaben und fünf Versuche, mit Farbhinweisen, welche Buchstaben richtig stehen. In [LETRIXA](page:daily) ist es für alle, die auf Deutsch spielen, dasselbe Wort und zählt für eine Saisonrangliste; in [Wexel](wexel:daily) suchst du es auf einem Rad mit zwölf Buchstaben.',
          ],
        },
        {
          id: 'welches-spiel',
          h2: 'Welches Spiel passt zu mir?',
          table: {
            head: ['Wenn du magst …', 'Probier'],
            rows: [
              ['Kreuzworträtsel', 'Wexel (auf Englisch)'],
              ['Buchstabenräder und Anagramme', 'Wexel'],
              ['Buchstabensalat und Wörter suchen', 'LETRIXA'],
              ['1 gegen 1 in Echtzeit', 'LETRIXA'],
              ['Das Wort des Tages auf Deutsch', 'LETRIXA'],
              ['Schnelle Runden mit Reflexen', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'Sind das Kreuzworträtsel mit Fragen?', a: 'Nein. In Wexel ist der einzige Hinweis das Buchstabenrad: Alle Wörter des Rätsels werden aus seinen Buchstaben gebildet. Deshalb dauert ein Level nur ein paar Minuten.' },
        { q: 'Gibt es Wexel auf Deutsch?', a: 'Noch nicht. Wexel gibt es auf Englisch, Spanisch, Portugiesisch, Französisch und Italienisch. Wenn du auf Deutsch spielen willst, ist [LETRIXA](page:letrixa) mit deutschem Wörterbuch die richtige Wahl.' },
        { q: 'Sind die Spiele kostenlos und werbefrei?', a: 'Ja. Wexel hat weder Werbung noch Käufe, und LETRIXA hat keine Werbung mehr. Beide gibt es kostenlos bei Google Play.' },
        { q: 'Kann ich offline spielen?', a: 'Ja. Die Kreuzworträtsel und das Tagesrätsel von Wexel sowie Solomodus, Bots und Tagesrätsel von LETRIXA funktionieren ohne Verbindung. Mehr dazu: [Wortspiel ohne Internet](page:offline).' },
      ],
      note: 'Boggle ist eine eingetragene Marke von Hasbro, Wordle eine der The New York Times Company. Wexel und LETRIXA sind unabhängige Spiele ohne Verbindung zu beiden.',
    },
  },
}
