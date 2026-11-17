import type { SiteContent } from '../types'

export const nl: SiteContent = {
  promo: {
    badge: 'ADVERTENTIES VERWIJDERD',
    strip: 'Doe vóór 31 december mee en word voor altijd gratis Premium.',
    title: 'Dag, advertenties. En voor altijd gratis Premium.',
    desc: 'LETRIXA toont geen advertenties meer: geen banners, geen reclame tussen potjes. En iedereen die vóór 31 december meedoet — bestaande en nieuwe spelers — is voor altijd gratis Premium, zonder te betalen en zonder account. Wie later komt, moet het kopen.',
    points: ['Privécompetities', 'Kamers voor maximaal 10 spelers', 'Onbeperkt multiplayer', 'Naam zonder achtervoegsel', 'Exclusieve bots', 'Cloudback-up'],
    cta: 'Gratis downloaden op Google Play',
  },
  ui: {
    skipToContent: 'Naar de inhoud',
    menu: 'Menu',
    language: 'Taal',
    navGames: 'Hoofdmenu',
    navHowToPlay: 'Zo speel je',
    downloadTpl: '{app} downloaden',
    playBadgeTop: 'Ontdek het op',
    discoverTpl: 'Ontdek {app}',
    joinWaitlist: 'Op de wachtlijst',
    statusFree: 'Gratis op Google Play',
    statusBeta: 'Gesloten test',
    statusNew: 'Nieuw',
    breadcrumbHome: 'Home',
    onThisPage: 'Op deze pagina',
    faqTitle: 'Veelgestelde vragen',
    relatedTitle: 'Verder ontdekken',
    footerTagline: 'Gratis woordspellen voor Android: vind woorden, daag je vrienden uit en klim op de ranglijst.',
    footerGames: 'Spellen',
    footerGuides: 'Handleidingen',
    footerLegal: 'Juridisch',
    browserDemo: 'Probeer een bord in je browser',
    privacy: 'Privacybeleid',
    terms: 'Voorwaarden',
    deleteAccount: 'Account verwijderen',
    contact: 'Contact',
    legalDesc: {
      privacy: 'Hoe LETRIXA je gegevens verzamelt, gebruikt en beschermt: wat op je telefoon blijft, wat op onze servers staat en je rechten onder de AVG.',
      terms: 'Gebruiksvoorwaarden van LETRIXA: toegestaan gebruik, Premium-aankopen, regels voor multiplayer en beperking van aansprakelijkheid.',
      deleteAccount: 'Zo verwijder je je LETRIXA-account en alle bijbehorende gegevens, in de app of per e-mail, en wat er precies wordt gewist.',
    },
    notFoundTitle: 'Pagina niet gevonden',
    notFoundDesc: 'Deze pagina is ergens op het bord zoekgeraakt. Ga terug naar de homepage of kies je taal.',
    notFoundCta: 'Terug naar home',
  },

  home: {
    title: 'Gratis kruiswoordpuzzels en woordspellen | Wexel & LETRIXA',
    description: 'Gratis woordspellen voor Android: Wexel, kruiswoordpuzzels met een letterwiel en dagelijkse uitdaging; LETRIXA, letterbord in Boggle-stijl met duels; en LexiBlitz.',
    eyebrow: 'Woordspellen · Android',
    h1: 'Gratis kruiswoordpuzzels en woordspellen',
    lead: 'Drie spellen, drie manieren om met woorden te spelen. Wexel is ons kruiswoordpuzzelspel: verbind de letters van een wiel en vul de puzzel in, zonder advertenties en zonder internet. LETRIXA is een letterbord in Boggle-stijl met 1-tegen-1-potjes in realtime. LexiBlitz draait om snelheid: verplichte letters, verboden letters en een klok die niet wacht.',
    wexel: {
      kind: 'Kruiswoordpuzzels',
      tagline: 'Veeg over het wiel. Vul de kruiswoordpuzzel.',
      desc: 'Verbind de letters van een wiel van zes of zeven letters tot woorden en maak kleine kruiswoordpuzzels af. Geen omschrijvingen en geen klok: de hint is het wiel zelf. Gratis, zonder advertenties en zonder internet.',
      points: ['Tot 700 gratis kruiswoordpuzzels', 'Dagelijkse uitdaging: één woord van 7 letters in 5 pogingen', 'The Forge (roguelike), 1-tegen-1-duels met ELO en kamers met vrienden', 'In het Engels, Spaans, Portugees, Frans en Italiaans'],
    },
    letrixa: {
      tagline: 'Vind woorden op het bord. Versla je vrienden.',
      desc: 'Verbind aangrenzende letters tot woorden voordat de tijd om is: alleen, tegen 17 bots of tegen echte spelers, in 12 taalversies.',
      points: ['1-tegen-1-matchmaking in realtime met ELO', 'Privékamers en duels via een link', 'Elke dag een woord van 7 letters'],
    },
    lexiblitz: {
      tagline: 'Maak snel woorden. Win de ronde.',
      desc: 'Elke ronde toont letters die je op volgorde moet gebruiken en letters die verboden zijn. Rijg snelle, geldige woorden aan elkaar en ontketen de Vortex-vermenigvuldiger.',
      points: ['300 campagnelevels', 'Realtime Arena en dagelijkse toernooien', '7 talen, elk met een eigen woordenboek'],
    },
    compareTitle: 'Welk woordspel past bij jou?',
    compareLead: 'Alle drie zijn gratis. Het verschil zit in het tempo en het soort uitdaging.',
    compareRows: [
      { label: 'Zo speel je', letrixa: 'Aangrenzende letters verbinden op een bord van 4×4, 5×5 of 6×6', lexiblitz: 'Woorden typen die voldoen aan de letterregels van de ronde', wexel: 'Je veegt over een letterwiel om een kruiswoordpuzzel in te vullen' },
      { label: 'Tempo', letrixa: '1 tot 2 minuten per bord, of helemaal zonder klok', lexiblitz: 'Rondes van een paar seconden; snelle woorden tellen dubbel', wexel: 'Geen klok: elke puzzel in je eigen tempo' },
      { label: 'Met anderen', letrixa: 'Gerankt 1 tegen 1, kamers met vrienden en duels via een link', lexiblitz: 'Realtime Arena, privékamers en duels om de beurt', wexel: '1-tegen-1-duels met ELO, kamers tot 5 spelers en The Forge live' },
      { label: 'Dagelijkse uitdaging', letrixa: 'Een woord van 7 letters raden in 5 pogingen', lexiblitz: 'Dezelfde puzzel voor iedereen, met reeks', wexel: 'Eén woord van 7 letters in 5 pogingen, met reeks' },
      { label: 'Talen', letrixa: '12 taalversies', lexiblitz: '7 talen', wexel: '5 talen (nog geen Nederlands)' },
    ],
    compareAvailability: 'Beschikbaarheid',
    guidesTitle: 'LETRIXA leren: regels, modi en tips',
    learnTitle: 'Leren spelen: regels, modi en tips',
    learnLead: 'Gidsen voor alle drie de spellen: de kruiswoordpuzzels van Wexel, de puntentabel van LETRIXA en de letterregels van LexiBlitz.',
    wexelGuides: [
      { title: 'Gratis kruiswoordpuzzels met Wexel', desc: 'Hoe je een kruiswoordpuzzel zonder omschrijvingen oplost, alleen met het letterwiel, en wat gouden levels zijn.' },
      { title: 'De dagelijkse uitdaging van Wexel', desc: 'Eén woord van zeven letters, vijf pogingen en elke dag dezelfde puzzel voor iedereen.' },
      { title: 'The Forge, de roguelike-modus', desc: 'Rondes met beperkte zetten, punten per letter en een upgrade om te kiezen tussen de rondes.' },
    ],
    lexiGuides: [
      { title: 'Zo speel je LexiBlitz', desc: 'Blauwe letters op volgorde, rode verboden, de Vortex en de gouden letter.' },
      { title: 'De spelmodi van LexiBlitz', desc: 'Campagne, realtime Arena, toernooien, dagelijkse uitdaging, kamers en krachtkaarten.' },
      { title: 'Veelgestelde vragen over LexiBlitz', desc: 'Prijs, talen, spelen met vrienden en de dagelijkse uitdaging.' },
    ],
    whyTitle: 'Gemaakt voor iedereen die van woorden houdt',
    why: [
      { title: 'Echte woordenboeken in elke taal', desc: 'Elke taal heeft een eigen woordenlijst en letterverdeling, dus je speelt altijd in de taal die je echt spreekt.' },
      { title: 'Gratis en zonder abonnement', desc: 'Alle drie de spellen zijn gratis. Wexel en LETRIXA hebben geen advertenties, en Premium van LETRIXA is een eenmalige aankoop – nooit een maandbedrag.' },
      { title: 'Onafhankelijk en gemaakt in Spanje', desc: 'Wexel, LETRIXA en LexiBlitz worden ontworpen en gebouwd door een onafhankelijke ontwikkelaar uit Ponferrada (Spanje) en regelmatig bijgewerkt.' },
    ],
    faq: [
      { q: 'Wat is Wexel?', a: 'Een kruiswoordpuzzelspel met een letterwiel: je veegt over zes of zeven letters om de woorden te vormen die een kleine kruiswoordpuzzel vullen. Er zijn tot 700 levels, een dagelijkse uitdaging, The Forge en 1-tegen-1-duels, en het werkt offline. Wexel is er in het Engels, Spaans, Portugees, Frans en Italiaans, nog niet in het Nederlands.' },
      { q: 'Zijn Wexel, LETRIXA en LexiBlitz gratis?', a: 'Ja. Wexel is echt gratis: geen advertenties, geen aankopen en geen abonnement. LETRIXA is gratis op Google Play en heeft geen advertenties meer; wie vóór 31 december instapt, krijgt Premium zelfs voor altijd gratis. Ook LexiBlitz is helemaal gratis te spelen.' },
      { q: 'Kan ik spelen op iPhone of op de computer?', a: 'Nog niet. Alle drie de spellen zijn voorlopig Android-apps; een iOS-versie is er niet.' },
      { q: 'Met welk spel begin ik?', a: 'Hou je van kruiswoordpuzzels en speel je graag rustig, begin dan met Wexel. Zoek je graag verborgen woorden in een raster, probeer dan [LETRIXA](page:letrixa). Hou je van snelle reflexen en korte rondes, dan LexiBlitz. Met alle drie kun je je vrienden uitdagen.' },
      { q: 'In welke talen kan ik spelen?', a: 'LETRIXA heeft 12 taalversies: Spaans, Engels (VS en VK), Frans, Duits, Italiaans, Portugees (Brazilië en Portugal), Nederlands, Indonesisch, Turks en Pools. LexiBlitz is er in het Spaans, Engels, Duits, Frans, Italiaans, Portugees en Turks. Wexel is er in het Engels (VS en VK), Spaans, Portugees (Brazilië en Portugal), Frans en Italiaans.' },
    ],
    ctaTitle: 'Kies een spel en begin met spelen',
    ctaDesc: 'Bij geen van de drie moet je je registreren om te spelen. Begin met de kruiswoordpuzzels van Wexel of ontdek LETRIXA en LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA: gratis spel om woorden te maken met letters',
    description: 'Maak woorden met letters op borden van 4×4 tot 6×6, als een woordzoeker tegen de klok. 1 tegen 1 met ELO, kamers met vrienden, 17 bots en het woord van de dag.',
    eyebrow: 'Gratis woordspel voor Android',
    h1: 'LETRIXA: het woordspel in Boggle-stijl dat je met vrienden speelt',
    lead: 'Verbind aangrenzende letters tot woorden voordat de klok afloopt. Train alleen of tegen bots, klim in de ELO-ranglijst met 1-tegen-1-potjes in realtime en houd je reeks vol met elke dag een nieuw woord van 7 letters.',
    stats: [
      { value: '12', label: 'talen' },
      { value: '100', label: 'prestaties' },
      { value: '17', label: 'bots' },
      { value: '11', label: 'ELO-competities' },
    ],
    howTitle: 'Zo speel je LETRIXA',
    howLead: 'De regels passen in drie stappen. De volledige regels, de puntentabel en tips vind je in onze [handleiding voor het Boggle-alternatief](page:howToPlay).',
    howSteps: [
      { title: 'Verbind letters', desc: 'Tik of veeg over letters die elkaar raken: horizontaal, verticaal of diagonaal. Elk vakje gebruik je maar één keer per woord.' },
      { title: 'Maak geldige woorden', desc: 'Woorden hebben minstens drie letters en moeten in het woordenboek staan van de taal waarin je speelt. Geldige woorden lichten groen op.' },
      { title: 'Ga voor lange woorden', desc: 'Een woord van 3 letters levert 1 punt op, een woord van 8 letters 15. Lange woorden lonen, dus let op voorvoegsels en uitgangen.' },
    ],
    modesTitle: 'Zes manieren om te spelen',
    modesLead: 'Alleen, tegen bots, tegen de klok of tegen echte mensen. Jij kiest hoe je de strijd aangaat.',
    modes: [
      { tag: 'Gerankt · ELO', title: '1 tegen 1 in realtime', desc: 'We koppelen je aan een speler van jouw niveau en jullie spelen live, ronde na ronde. Elk potje verandert je ELO.', guide: 'competitive' },
      { tag: 'Tot 4 spelers (10 met Premium)', title: 'Kamers met vrienden', desc: 'Maak een kamer, deel de code of QR-code en speel 1 tot 5 rondes op hetzelfde bord met een live ranglijst.', guide: 'friends' },
      { tag: 'Asynchroon 1 tegen 1', title: 'Duels', desc: 'Daag een vriend uit via een link. Jullie spelen hetzelfde bord wanneer het uitkomt en de hoogste score wint.', guide: 'friends' },
      { tag: '17 tegenstanders', title: 'Botmodus', desc: 'Neem het op tegen 17 bots met een eigen persoonlijkheid, van makkelijk tot expert, en verdien tot drie sterren per bot.', guide: 'offline' },
      { tag: 'Eén woord per dag', title: 'Dagelijkse uitdaging', desc: 'Raad het verborgen woord van 7 letters in vijf pogingen. Iedereen die in jouw taal speelt, krijgt hetzelfde woord.', guide: 'daily' },
      { tag: 'Oefenen', title: 'Solomodus', desc: 'De modi Klassiek, Oneindig en Verkenner op borden van 4×4, 5×5 en 6×6, in je eigen tempo.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Alles rondom het spel',
    features: [
      { title: 'Wereldwijde ranglijst en per taal', desc: 'Klim van Beginner naar Legende via 11 competities. Seizoenen duren drie maanden en de top 3 van elke taal krijgt een badge.' },
      { title: 'Vriendenlijst', desc: 'Voeg vrienden toe via een link, bekijk hun ELO en daag ze uit voor een duel wanneer je wilt.' },
      { title: 'Privécompetities', desc: 'Een Premium-speler maakt de competitie aan en je vrienden doen mee met een code van 6 tekens, ook met de gratis versie.' },
      { title: '100 prestaties en 15 niveaus', desc: 'Ontgrendel prestaties voor woorden, reeksen, duels en bots, en stijg in niveau naarmate je meer woorden vindt.' },
      { title: 'Geen verplichte registratie', desc: 'Begin meteen met spelen. Een account heb je alleen nodig om Premium te kopen en je voortgang te synchroniseren.' },
      { title: 'Tikken of vegen', desc: 'Kies hoe je letters selecteert, met geluidseffecten, trillingen en een hintknop als je vastzit.' },
    ],
    premiumTitle: 'Premium: één keer betalen, geen abonnement',
    premiumDesc: 'LETRIXA is gratis en zonder advertenties. Wil je meer, dan is Premium een eenmalige betaling van € 4,99 die vijf jaar geldig is. Wie vóór 31 december meedoet, krijgt het voor altijd gratis.',
    premiumPoints: ['Onbeperkt multiplayer (gratis: 15 potjes per dag)', 'Kamers voor maximaal 10 spelers', 'Privécompetities aanmaken', 'Exclusieve bots', 'Voortgang opgeslagen in de cloud'],
    languagesTitle: 'Speel in 12 taalversies',
    languagesDesc: 'Elke versie heeft een eigen woordenboek en letterverdeling, zodat de borden in elke taal natuurlijk aanvoelen. Ook de ranglijsten zijn per taal gescheiden.',
    faq: [
      { q: 'Is LETRIXA gratis?', a: 'Ja. LETRIXA download en speel je gratis, zonder advertenties. Premium is een optionele eenmalige betaling die vijf jaar lang extra’s ontgrendelt, maar wie vóór 31 december meedoet, krijgt het voor altijd gratis.' },
      { q: 'Heb ik een account nodig?', a: 'Nee. Je kunt meteen spelen. Een account is alleen nodig om Premium te kopen en je voortgang op meerdere apparaten te bewaren.' },
      { q: 'Werkt LETRIXA zonder internet?', a: 'Oefenen, de botmodus en de dagelijkse uitdaging werken offline. Voor 1 tegen 1, kamers, duels en ranglijsten heb je internet nodig. Lees meer in de handleiding over het [woordspel zonder internet](page:offline).' },
      { q: 'Is er een iPhone-versie?', a: 'Nog niet. LETRIXA is voorlopig alleen beschikbaar voor Android, via Google Play.' },
      { q: 'Hoe worden de punten berekend?', a: 'Elk woord levert punten op volgens de lengte: 3 letters = 1 punt, 4 = 3, 5 = 5, 6 = 7, 7 = 10 en 8 of meer = 15.' },
      { q: 'Is LETRIXA hetzelfde als Boggle?', a: 'Nee. LETRIXA is een eigen spel, geïnspireerd op het klassieke letterraster, met online multiplayer, ELO-ranglijst en woordenboeken in 12 taalversies. Het heeft niets te maken met Boggle of Hasbro.' },
    ],
    ctaTitle: 'Klaar om woorden te vinden?',
    ctaDesc: 'Download LETRIXA gratis voor Android en daag vandaag nog je vrienden uit.',
  },

  guides: {
    howToPlay: {
      title: 'Boggle-alternatief online: regels en tips | LETRIXA',
      description: 'Zo speel je een Boggle-alternatief online: regels, puntentelling, borden van 4×4 tot 6×6 en tips om meer woorden te vinden. Gratis en met vrienden op LETRIXA.',
      crumb: 'Regels en tips',
      card: { title: 'Zo speel je een woordspel in Boggle-stijl', desc: 'Regels, puntentabel, bordformaten en tips om meer woorden te vinden.' },
      eyebrow: 'Regels · punten · tips',
      h1: 'Zo speel je een Boggle-alternatief online',
      lead: 'Heb je ooit de klassieker met letterdobbelstenen gespeeld, dan ken je het idee: zoveel mogelijk woorden vinden in een letterraster voordat de tijd om is. Zo werkt het in LETRIXA, met online tegenstanders en woordenboeken in 12 taalversies, ook in het Nederlands.',
      sections: [
        {
          id: 'wat-is-het',
          h2: 'Wat is een spel in Boggle-stijl?',
          body: [
            'Het is een woordzoeker met een twist: de woorden staan niet in rechte lijnen verstopt. Je bouwt ze zelf door letters te verbinden die elkaar raken op een vierkant bord. Hoe meer woorden je vindt, en hoe langer ze zijn, hoe meer punten je scoort.',
            'LETRIXA brengt dat principe naar je telefoon. Geen dobbelstenen schudden, geen zandloper en geen discussie over de vraag of een woord telt: het spel controleert elk woord meteen in het woordenboek.',
          ],
        },
        {
          id: 'regels',
          h2: 'De regels',
          body: ['Voor elk bord gelden dezelfde eenvoudige regels:'],
          list: [
            'Verbind letters die naast elkaar liggen: horizontaal, verticaal of **diagonaal**.',
            'Gebruik elk vakje **maar één keer** in hetzelfde woord.',
            'Woorden moeten **minstens 3 letters** hebben.',
            'Alleen woorden uit het woordenboek van de gekozen taal tellen.',
            'Tik de letters één voor één aan of veeg er met je vinger overheen, wat jij prettig vindt.',
          ],
        },
        {
          id: 'punten',
          h2: 'Punten: waarom lange woorden tellen',
          body: ['De punten stijgen veel sneller dan de woordlengte, dus één lang woord kan meer waard zijn dan een handvol korte.'],
          table: {
            head: ['Woordlengte', 'Punten'],
            rows: [['3 letters', '1'], ['4 letters', '3'], ['5 letters', '5'], ['6 letters', '7'], ['7 letters', '10'], ['8 letters of meer', '15']],
          },
        },
        {
          id: 'borden',
          h2: 'Bordformaten en oefenmodi',
          body: [
            'In de solomodus kies je een bord van 4×4, 5×5 of 6×6. In de modus Klassiek hangt de tijd af van het formaat: 1 minuut voor 4×4, 1 minuut en 30 seconden voor 5×5 en 2 minuten voor 6×6. Grotere borden verbergen meer en langere woorden.',
          ],
          list: [
            '**Klassiek**: beperkte tijd met bonuswoorden.',
            '**Oneindig**: geen klok, en je wisselt van bord wanneer je wilt.',
            '**Verkenner**: probeer alle mogelijke woorden op het bord te vinden.',
          ],
        },
        {
          id: 'verschillen',
          h2: 'Wat is er anders dan bij het bordspel?',
          body: ['De basis blijft hetzelfde, maar online spelen maakt dingen mogelijk die een kartonnen doos niet kan:'],
          list: [
            '1-tegen-1-potjes in realtime tegen spelers van jouw niveau, met een [ELO-ranglijst](page:competitive).',
            'Privékamers en duels via een link om [met vrienden te spelen](page:friends), waar ze ook zijn.',
            'Een [dagelijkse woorduitdaging](page:daily) met reeks en seizoensranglijst.',
            '17 bots om mee te oefenen, zelfs [zonder internetverbinding](page:offline).',
            'Woordenboeken in 12 taalversies.',
          ],
        },
        {
          id: 'tips',
          h2: 'Tips om meer woorden te vinden',
          list: [
            'Zoek naar veelvoorkomende begin- en eindstukken in het Nederlands — BE-, GE-, VER-, -EN, -ER, -ING, -HEID — en bouw daaromheen.',
            'Vergeet de diagonalen niet: dat zijn de verbindingen die spelers het vaakst missen.',
            'Heb je een kort woord gevonden? Probeer het langer te maken. Een woord van 4 letters kan er een van 6 verbergen.',
            'Klinkers zijn de bruggen van het bord. Zit je vast, begin dan bij een klinker.',
            'Gebruik de hintknop als je niets meer ziet: die toont een woord dat op het bord ligt.',
          ],
        },
      ],
      faq: [
        { q: 'Tellen diagonale woorden?', a: 'Ja. Letters die elkaar met een hoek raken zijn ook buren, dus diagonale verbindingen zijn geldig.' },
        { q: 'Mag ik dezelfde letter twee keer in een woord gebruiken?', a: 'Alleen als die letter in twee verschillende vakjes staat. Hetzelfde vakje kun je niet opnieuw gebruiken in hetzelfde woord.' },
        { q: 'Is het gratis?', a: 'Ja, LETRIXA is gratis voor Android. [Bekijk alles wat LETRIXA biedt](page:letrixa).' },
      ],
      note: 'Boggle is een geregistreerd handelsmerk van Hasbro. LETRIXA is een onafhankelijk spel en is niet verbonden aan of goedgekeurd door Hasbro.',
    },

    friends: {
      title: 'Woordspel met vrienden online spelen | LETRIXA',
      description: 'Een multiplayer woordspel om met vrienden te spelen: privékamers met code of QR, duels via een link, een vriendenlijst en privécompetities. Gratis op Android.',
      crumb: 'Spelen met vrienden',
      card: { title: 'Een woordspel spelen met vrienden', desc: 'Privékamers, duels via een link, een vriendenlijst en privécompetities.' },
      eyebrow: 'Multiplayer · kamers · duels',
      h1: 'Een multiplayer woordspel om met vrienden te spelen',
      lead: 'Of jullie nu op dezelfde bank zitten of in verschillende landen wonen: LETRIXA geeft je drie manieren om te spelen met mensen die je kent: livekamers, duels die ieder speelt wanneer het uitkomt en privécompetities.',
      sections: [
        {
          id: 'kamers',
          h2: 'Livekamers met code of QR-code',
          body: [
            'Maak een kamer, kies het aantal rondes (1 tot 5) en deel de code. Zitten je vrienden naast je, dan scannen ze gewoon de QR-code op je scherm.',
            'Iedereen speelt tegelijk hetzelfde bord en de ranglijst wordt live bijgewerkt. Kamers van gratis spelers bieden plaats aan maximaal 4 mensen; met Premium maximaal 10.',
          ],
        },
        {
          id: 'duels',
          h2: 'Duels: spelen wanneer het jou uitkomt',
          body: [
            'Lukt het niet om tegelijk te spelen? Stuur een duel. Je deelt een link of code, ieder speelt hetzelfde bord wanneer het uitkomt en de hoogste score wint.',
            'Een duel blijft tot een week open, en duels leveren ook seizoenspunten op.',
          ],
        },
        {
          id: 'vriendenlijst',
          h2: 'Je vriendenlijst',
          body: [
            'Nodig vrienden uit via een link: zodra ze die openen en accepteren, staan jullie in elkaars lijst. Daar zie je hun ELO, bekijk je de ranglijst onder vrienden en daag je ze uit voor een duel.',
          ],
        },
        {
          id: 'competities',
          h2: 'Privécompetities voor je groep',
          body: [
            'Voor groepen die vaak spelen is er de privécompetitie: een eigen ranglijst voor 7, 14 of 30 dagen. Een Premium-speler maakt hem aan en deelt een code van 6 tekens; iedereen kan meedoen, ook met de gratis versie.',
          ],
        },
        {
          id: 'beginnen',
          h2: 'Zo begin je met spelen met vrienden',
          ordered: true,
          list: [
            'Installeer LETRIXA op je Android-telefoon. Het is gratis.',
            'Ga naar multiplayer en maak een kamer, of start een duel.',
            'Stuur je vrienden de code, de QR-code of de link.',
            'Speel hetzelfde bord en vergelijk jullie scores.',
          ],
        },
      ],
      faq: [
        { q: 'Hebben mijn vrienden de app nodig?', a: 'Ja, iedereen speelt in de LETRIXA-app voor Android. Opent iemand je uitnodigingslink zonder de app, dan komt hij op Google Play terecht om hem te downloaden.' },
        { q: 'Kunnen we in verschillende talen spelen?', a: 'Elke kamer wordt in een eigen taal gespeeld. Staat je app op een andere taal, dan waarschuwt LETRIXA je voordat je meedoet en gebruikt het potje de taal van de kamer.' },
        { q: 'Is er een limiet aan het aantal potjes?', a: 'Gratis spelers kunnen 15 multiplayerpotjes per dag spelen. Premium haalt die limiet weg. Zin in meer competitie? Probeer de [gerankte 1-tegen-1-potjes](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Competitief woordspel: 1 tegen 1 met ELO | LETRIXA',
      description: 'Gerankte woordpotjes 1 tegen 1 in realtime: matchmaking op ELO, 11 competities van Beginner tot Legende, seizoenen van drie maanden en ranglijsten per taal.',
      crumb: '1 tegen 1 en ELO',
      card: { title: 'Competitieve 1-tegen-1-woordpotjes met ELO', desc: 'Matchmaking, ELO-score, 11 competities en seizoenen.' },
      eyebrow: 'Gerankt · realtime',
      h1: 'Een competitief woordspel: online 1 tegen 1 met ELO',
      lead: 'Zoek je meer dan een potje voor de gezelligheid? In de gerankte modus van LETRIXA speel je tegen echte mensen van jouw niveau, telt elk potje en bepaalt je score in welke competitie je speelt.',
      sections: [
        {
          id: 'matchmaking',
          h2: '1-tegen-1-matchmaking in realtime',
          body: [
            'Kies het speltype en LETRIXA koppelt je aan een speler van vergelijkbaar niveau die hetzelfde zoekt. Jullie spelen live hetzelfde bord, ronde na ronde, met beide scores in beeld, en je kunt je tegenstander een reactie sturen.',
          ],
        },
        {
          id: 'elo',
          h2: 'Zo werkt de ELO-score',
          body: [
            'Iedereen begint met 1000 ELO. Winnen van een sterkere speler levert meer punten op dan winnen van een zwakkere, en verliezen van een lager gerankte tegenstander kost meer. Ook het aantal rondes van het potje bepaalt hoeveel je score verandert.',
            'Alleen multiplayerpotjes veranderen je ELO. Valt je verbinding weg aan het eind van een potje, dan wordt de uitslag vastgelegd zodra je weer online bent.',
          ],
        },
        {
          id: 'competities',
          h2: '11 competities, van Beginner tot Legende',
          body: ['Je ELO plaatst je in een van deze elf competities, van laag naar hoog:'],
          ordered: true,
          list: ['Beginner', 'Leerling', 'Brons', 'Zilver', 'Goud', 'Saffier', 'Robijn', 'Diamant', 'Meester', 'Grootmeester', 'Legende'],
        },
        {
          id: 'seizoenen',
          h2: 'Seizoenen van drie maanden en badges',
          body: [
            'De ranglijsten lopen in seizoenen van drie maanden. Aan het eind van een seizoen krijgen de drie beste spelers van elke taal een exclusieve badge.',
          ],
        },
        {
          id: 'ranglijsten',
          h2: 'Wereldwijde ranglijst en per taal',
          body: [
            'Er is een wereldwijde ranglijst en een per taal, zodat je je meet met mensen die met hetzelfde woordenboek spelen. Ook de [dagelijkse uitdaging](page:daily) heeft een eigen seizoensranglijst.',
          ],
        },
        {
          id: 'bots',
          h2: 'Opwarmen tegen bots',
          body: [
            'Scherp je vaardigheden aan tegen 17 bots met een eigen persoonlijkheid, van makkelijk tot expert, voordat je een gerankt potje speelt. Potjes tegen bots veranderen je ELO niet, maar leveren wel seizoenspunten op, en je kunt ze [zonder internet](page:offline) spelen.',
          ],
        },
      ],
      faq: [
        { q: 'Is gerankt 1 tegen 1 gratis?', a: 'Ja. Gratis spelers kunnen 15 multiplayerpotjes per dag spelen; met Premium is het onbeperkt.' },
        { q: 'Speel ik tegen iemand van mijn niveau?', a: 'De matchmaking geeft voorrang aan spelers met een vergelijkbare ELO die hetzelfde speltype hebben gekozen.' },
        { q: 'Kan ik ook spelen met mensen die ik ken?', a: 'Natuurlijk. Privékamers en duels gaan niet via matchmaking: lees hoe je [met vrienden speelt](page:friends).' },
      ],
    },

    daily: {
      title: 'Woord van de dag met 7 letters, zoals Wordle | LETRIXA',
      description: 'Raad het woord van de dag met 7 letters in vijf pogingen, zoals bij Wordle. Hetzelfde woord voor iedereen in jouw taal, met reeks en seizoensranglijst. Gratis.',
      crumb: 'Dagelijkse uitdaging',
      card: { title: 'De dagelijkse woorduitdaging', desc: 'Eén woord van 7 letters per dag, vijf pogingen en een seizoensranglijst.' },
      eyebrow: 'Eén woord per dag',
      h1: 'Woord van de dag: raad het woord van 7 letters, zoals bij Wordle',
      lead: 'Elke dag verstopt LETRIXA een woord van 7 letters. Je hebt vijf pogingen om het te vinden, en hoe sneller je bent, hoe meer punten je krijgt. Het kost een paar minuten, en iedereen die in jouw taal speelt, krijgt hetzelfde woord.',
      sections: [
        {
          id: 'zo-werkt-het',
          h2: 'Zo werkt de dagelijkse uitdaging',
          body: [
            'Maak een woord van 7 letters en verstuur het. Na elke poging zie je aan de letters of ze op de goede plek staan of wel in het woord zitten maar ergens anders, zodat je met elke poging dichterbij komt. Je hebt vijf pogingen.',
            'Het woord verandert om middernacht en is hetzelfde voor iedereen die in jouw taal speelt, zodat je makkelijk resultaten met vrienden kunt vergelijken.',
          ],
        },
        {
          id: 'punten',
          h2: 'Zo worden de punten berekend',
          body: [
            'Je score hangt af van de poging waarin je het woord raadt, plus een tijdsbonus van maximaal 35 punten die elke minuut met 7 daalt en na vijf minuten verdwenen is. Het maximum is 135 punten.',
          ],
          table: {
            head: ['Geraden bij', 'Basispunten'],
            rows: [['1e poging', '100'], ['2e poging', '80'], ['3e poging', '60'], ['4e poging', '40'], ['5e poging', '20']],
          },
        },
        {
          id: 'reeks',
          h2: 'Reeksen en herinneringen',
          body: [
            'Speel elke dag om je reeks te verlengen. Er zijn prestaties voor reeksen van 3 tot 180 dagen, en je kunt een dagelijkse herinnering instellen zodat je geen woord mist.',
          ],
        },
        {
          id: 'ranglijst',
          h2: 'Een seizoensranglijst voor de uitdaging',
          body: [
            'De punten van de dagelijkse uitdaging tellen het hele seizoen op. Aan het eind krijgen de drie beste spelers van elke taal een badge, dus volhouden telt meer dan één geluksdag. De seizoenen werken net als bij [gerankt 1 tegen 1](page:competitive).',
          ],
        },
        {
          id: 'delen',
          h2: 'Deel je resultaat zonder te spoilen',
          body: [
            'Als je klaar bent, kun je een raster van gekleurde vakjes delen dat laat zien hoeveel pogingen je nodig had, zonder het woord te verklappen.',
          ],
        },
        {
          id: 'woorden',
          h2: 'Zorgvuldig gekozen woorden',
          body: [
            'De dagelijkse woorden komen uit gecontroleerde lijsten per taal, niet uit willekeurige woordenboekitems, dus je krijgt geen obscure afkortingen. Ze volgen een vaste volgorde, zodat er jarenlang geen woord terugkomt.',
          ],
        },
      ],
      faq: [
        { q: 'Hoe laat verandert het woord?', a: 'Om middernacht, volgens de datum op je telefoon.' },
        { q: 'Kan ik de dagelijkse uitdaging offline spelen?', a: 'Ja. De woordenlijsten zitten in de app, dus de uitdaging werkt zonder verbinding. Bekijk wat je nog meer [zonder internet kunt spelen](page:offline).' },
        { q: 'Kan ik de uitdaging van vandaag opnieuw spelen?', a: 'Nee. Elke dagelijkse uitdaging kun je maar één keer spelen, zodat iedereen gelijke kansen heeft.' },
      ],
      note: 'Wordle is een geregistreerd handelsmerk van The New York Times Company. LETRIXA is een onafhankelijk spel en is daar niet aan verbonden.',
    },

    offline: {
      title: 'Woordspel zonder internet: offline spelen | LETRIXA',
      description: 'Een woordspel dat je zonder internet speelt: oefenen op borden van 4×4 tot 6×6, 17 bots van makkelijk tot expert en de dagelijkse uitdaging. Gratis voor Android.',
      crumb: 'Zonder internet spelen',
      card: { title: 'Een woordspel zonder internet spelen', desc: 'Oefenmodi, 17 bots en de dagelijkse uitdaging zonder verbinding.' },
      eyebrow: 'Solo · zonder verbinding',
      h1: 'Een woordspel zonder internet voor als je geen bereik hebt',
      lead: 'In het vliegtuig, in de metro of gewoon om data te sparen: de woordenboeken van LETRIXA zitten in de app, dus je kunt ook zonder internetverbinding woorden blijven vinden.',
      sections: [
        {
          id: 'offline-spelen',
          h2: 'Wat je offline kunt spelen',
          body: ['Alles waar geen andere spelers bij komen kijken, werkt zonder internet:'],
          list: [
            '**Oefenen in je eentje**, in de modus Klassiek, Oneindig of Verkenner.',
            'De **botmodus**, tegen 17 tegenstanders.',
            'De **[dagelijkse uitdaging](page:daily)**, met het woord van 7 letters.',
          ],
        },
        {
          id: 'oefenen',
          h2: 'Oefen in je eigen tempo',
          body: [
            'Kies een bord van 4×4, 5×5 of 6×6 en een modus. Klassiek voegt een klok en bonuswoorden toe; Oneindig heeft geen tijdslimiet en laat je vrij van bord wisselen; Verkenner daagt je uit om alle woorden op het bord te vinden.',
            'Zo leer je het best veelvoorkomende lettercombinaties voordat je tegen mensen speelt. De regels staan in onze [handleiding voor het Boggle-alternatief](page:howToPlay).',
          ],
        },
        {
          id: 'bots',
          h2: '17 bots met een eigen persoonlijkheid',
          body: [
            'De bots hebben vier moeilijkheidsniveaus, van makkelijk tot expert. Versla ze om tot drie sterren per bot te verdienen, in niveau te stijgen en prestaties te ontgrendelen. Sommige bots zijn exclusief voor Premium-spelers.',
          ],
        },
        {
          id: 'online',
          h2: 'Waarvoor je verbinding nodig hebt',
          body: [
            'Alles met andere spelers vraagt om internet: 1 tegen 1 in realtime, kamers, duels, vrienden en ranglijsten. Ben je weer online, dan kun je meteen een [potje met vrienden](page:friends) of een [gerankt 1 tegen 1](page:competitive) starten.',
          ],
        },
        {
          id: 'tips',
          h2: 'Haal het meeste uit offline spelen',
          list: [
            'Gebruik de modus Verkenner om te zien welke woorden je op elk bord hebt gemist.',
            'Train op borden van 6×6 om lange woorden te leren zien, die tot 15 punten opleveren.',
            'Speel opnieuw tegen bots die je met één ster hebt verslagen en ga voor alle drie.',
          ],
        },
      ],
      faq: [
        { q: 'Moet ik nog iets extra downloaden?', a: 'Nee. De woordenboeken zitten al in de app zodra je hem installeert.' },
        { q: 'Wordt mijn voortgang offline opgeslagen?', a: 'Ja. Je statistieken en prestaties worden op je telefoon bewaard. Met Premium worden ze ook in de cloud opgeslagen.' },
        { q: 'Is offline spelen gratis?', a: 'Ja. Oefenen, bots en de dagelijkse uitdaging zijn gratis; alleen sommige exclusieve bots vereisen Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Kruiswoordpuzzels, letterwiel en anagrammen: gratis spellen',
      description: 'Kruiswoordpuzzels met een letterwiel, anagrammen, woordzoekers en het woord van de dag: welk gratis woordspel je kiest op Android, zonder advertenties of internet.',
      crumb: 'Kruiswoordpuzzels en letterwiel',
      card: { title: 'Kruiswoordpuzzels, letterwiel en anagrammen', desc: 'Welk spel je kiest als je houdt van kruiswoordpuzzels, woordzoekers, anagrammen of het woord van de dag.' },
      eyebrow: 'Gratis woordspellen',
      h1: 'Kruiswoordpuzzels, letterwiel en andere gratis woordspellen',
      lead: 'Hou je van kruiswoordpuzzels, woordzoekers of het woord van de dag raden? Hier lees je welk van onze spellen bij wat past. Ze zijn allemaal gratis voor Android, en Wexel en LETRIXA werken zonder internet.',
      sections: [
        {
          id: 'kruiswoordpuzzels',
          h2: 'Gratis kruiswoordpuzzels met een letterwiel',
          body: [
            'In [Wexel](wexel:crosswords) is elk level een kleine kruiswoordpuzzel van vijf tot acht woorden. Er zijn geen omschrijvingen: de hint is een wiel van zes of zeven letters, en alle woorden in de puzzel maak je daarmee. Je veegt van letter naar letter en als het woord in het rooster staat, wordt het ingevuld.',
            'Er zijn **tot 700 kruiswoordpuzzels** (450 in het Engels), zonder klok en zonder advertenties. Wexel is er in het Engels, Spaans, Portugees, Frans en Italiaans – nog niet in het Nederlands.',
          ],
        },
        {
          id: 'letterwiel',
          h2: 'Spellen met een letterwiel: meer dan kruiswoordpuzzels',
          body: [
            'Het wiel kan meer. Wexel heeft ook **het groeiende wiel**, dat begint met vier letters en er telkens één bij krijgt als je alle woorden hebt gevonden, en [The Forge](wexel:forge), een roguelike-wiel waarin je zelf de letters kiest en elk woord punten scoort op zijn letters.',
          ],
        },
        {
          id: 'woordzoeker',
          h2: 'Hou je van woordzoekers? Zoek woorden op een bord',
          body: [
            'In een woordzoeker staan de woorden verstopt in rechte lijnen. In [LETRIXA](page:letrixa) is het bord 4×4 tot 6×6 en maak je woorden door aangrenzende letters in elke richting te verbinden, ook diagonaal en om de hoek – er zijn er altijd meer dan je denkt. Het is een [Boggle-alternatief](page:howToPlay), tegen de klok en tegen andere mensen, gewoon in het Nederlands.',
          ],
        },
        {
          id: 'anagrammen',
          h2: 'Anagrammen: woorden maken met letters',
          body: [
            'Haal je graag alle mogelijke woorden uit een handvol letters, dan passen beide spellen. In LETRIXA zijn lange woorden veel meer waard dan korte, dus het loont om op voorvoegsels en uitgangen te letten. In Wexel verbergt elk wiel meerdere woorden tegelijk.',
          ],
        },
        {
          id: 'woord-van-de-dag',
          h2: 'Het woord van de dag met 7 letters, zoals Wordle',
          body: [
            'Beide hebben een dagelijkse uitdaging met hetzelfde idee: één woord van zeven letters en vijf pogingen, met kleurhints die laten zien welke letters op de juiste plek staan. In [LETRIXA](page:daily) is het hetzelfde woord voor iedereen die in het Nederlands speelt en telt het mee voor een seizoensranglijst; in [Wexel](wexel:daily) zoek je het op een wiel van twaalf letters.',
          ],
        },
        {
          id: 'welk-spel',
          h2: 'Welk spel kies ik?',
          table: {
            head: ['Als je houdt van…', 'Probeer'],
            rows: [
              ['Kruiswoordpuzzels', 'Wexel (in het Engels)'],
              ['Letterwielen en anagrammen', 'Wexel'],
              ['Woordzoekers en woorden zoeken', 'LETRIXA'],
              ['1 tegen 1 in realtime', 'LETRIXA'],
              ['Het woord van de dag in het Nederlands', 'LETRIXA'],
              ['Snelle rondes op reflexen', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'Zijn het kruiswoordpuzzels met omschrijvingen?', a: 'Nee. In Wexel is de enige hint het letterwiel: alle woorden van de puzzel maak je met die letters. Daarom duurt een level maar een paar minuten.' },
        { q: 'Is Wexel er in het Nederlands?', a: 'Nog niet. Wexel is er in het Engels, Spaans, Portugees, Frans en Italiaans. Wil je in het Nederlands spelen, kies dan [LETRIXA](page:letrixa), met een Nederlands woordenboek.' },
        { q: 'Zijn ze gratis en zonder advertenties?', a: 'Ja. Wexel heeft geen advertenties en geen aankopen, en LETRIXA heeft geen advertenties meer. Beide zijn gratis te downloaden op Google Play.' },
        { q: 'Kan ik offline spelen?', a: 'Ja. De kruiswoordpuzzels en de dagelijkse uitdaging van Wexel, en de solomodus, bots en dagelijkse uitdaging van LETRIXA werken zonder verbinding. Lees meer over [spelen zonder internet](page:offline).' },
      ],
      note: 'Boggle is een geregistreerd handelsmerk van Hasbro en Wordle van The New York Times Company. Wexel en LETRIXA zijn onafhankelijke spellen, niet verbonden aan een van beide.',
    },
  },
}
