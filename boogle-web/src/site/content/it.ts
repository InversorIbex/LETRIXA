import type { SiteContent } from '../types'

export const it: SiteContent = {
  promo: {
    badge: 'PUBBLICITÀ ELIMINATA',
    strip: 'Entra prima del 31 dicembre e sarai Premium gratis per sempre.',
    title: 'Addio pubblicità. E Premium gratis per sempre.',
    desc: 'LETRIXA non mostra più pubblicità: niente banner né annunci tra una partita e l’altra. E chi entra prima del 31 dicembre — vecchi e nuovi giocatori — è utente Premium gratis per sempre, senza pagare e senza registrarsi. Chi arriverà dopo dovrà acquistarlo.',
    points: ['Leghe private', 'Stanze fino a 10 giocatori', 'Multiplayer illimitato', 'Nome senza suffisso', 'Bot esclusivi', 'Backup nel cloud'],
    cta: 'Scarica gratis su Google Play',
  },
  ui: {
    skipToContent: 'Vai al contenuto',
    menu: 'Menu',
    language: 'Lingua',
    navGames: 'Menu principale',
    navHowToPlay: 'Come si gioca',
    downloadTpl: 'Scarica {app}',
    playBadgeTop: 'Disponibile su',
    discoverTpl: 'Scopri {app}',
    joinWaitlist: 'Iscriviti alla lista d’attesa',
    statusFree: 'Gratis su Google Play',
    statusBeta: 'In test chiuso',
    statusNew: 'Novità',
    breadcrumbHome: 'Home',
    onThisPage: 'In questa pagina',
    faqTitle: 'Domande frequenti',
    relatedTitle: 'Continua a scoprire',
    footerTagline: 'Giochi di parole gratis per Android: trova parole, sfida i tuoi amici e scala la classifica.',
    footerGames: 'Giochi',
    footerGuides: 'Guide',
    footerLegal: 'Note legali',
    browserDemo: 'Prova un tabellone nel browser',
    privacy: 'Informativa sulla privacy',
    terms: 'Termini',
    deleteAccount: 'Elimina account',
    contact: 'Contatti',
    legalDesc: {
      privacy: 'Come LETRIXA raccoglie, usa e protegge i tuoi dati: cosa resta sul tuo telefono, cosa salviamo sui nostri server e i tuoi diritti secondo il GDPR.',
      terms: 'Termini e condizioni d’uso di LETRIXA: uso consentito, acquisti Premium, regole del multiplayer e limitazione di responsabilità.',
      deleteAccount: 'Come eliminare il tuo account LETRIXA e tutti i dati collegati, dall’app o via e-mail, e cosa viene cancellato esattamente.',
    },
    notFoundTitle: 'Pagina non trovata',
    notFoundDesc: 'Questa pagina si è persa da qualche parte sul tabellone. Torna alla home o scegli la tua lingua.',
    notFoundCta: 'Torna alla home',
  },

  home: {
    title: 'Cruciverba e giochi di parole gratis | Wexel e LETRIXA',
    description: 'Giochi di parole gratis per Android: Wexel, cruciverba con la ruota di lettere e sfida del giorno; LETRIXA, griglia stile Boggle con duelli ELO; e LexiBlitz.',
    eyebrow: 'Giochi di parole · Android',
    h1: 'Cruciverba e giochi di parole gratis',
    lead: 'Tre giochi e tre modi di giocare con le parole. Wexel è il nostro gioco di cruciverba: unisci le lettere di una ruota per riempire lo schema, senza pubblicità e senza internet. LETRIXA è una griglia di lettere stile Boggle con partite 1 contro 1 in tempo reale. LexiBlitz è pura velocità: lettere obbligatorie, lettere vietate e un orologio che non perdona.',
    wexel: {
      kind: 'Cruciverba',
      tagline: 'Scorri il dito sulla ruota. Riempi il cruciverba.',
      desc: 'Unisci le lettere di una ruota di sei o sette per formare parole e completare piccoli cruciverba. Niente definizioni né cronometro: l’indizio è la ruota stessa. Gratis, senza pubblicità e senza internet.',
      points: ['450 cruciverba gratis in 45 mondi', 'Sfida del giorno: una parola di 7 lettere in 5 tentativi', 'La Forgia roguelike, duelli 1 contro 1 con ELO e stanze con gli amici', 'Niente pubblicità, acquisti o account'],
    },
    letrixa: {
      tagline: 'Trova parole sul tabellone. Batti i tuoi amici.',
      desc: 'Collega lettere vicine per formare parole prima che scada il tempo: da solo, contro 17 bot o contro giocatori reali, in 12 versioni linguistiche.',
      points: ['Matchmaking 1 contro 1 in tempo reale con ELO', 'Stanze private e duelli tramite link', 'Una parola di 7 lettere ogni giorno'],
    },
    lexiblitz: {
      tagline: 'Forma parole in fretta. Vinci il round.',
      desc: 'Ogni round svela lettere da usare in ordine e lettere che non puoi usare. Concatena parole valide e veloci per scatenare il moltiplicatore Vortice.',
      points: ['300 livelli di campagna', 'Arena in tempo reale e tornei giornalieri', '7 lingue, ognuna con il suo dizionario'],
    },
    compareTitle: 'Quale gioco di parole fa per te?',
    compareLead: 'Sono gratis tutti e tre. Cambiano il ritmo e il tipo di sfida.',
    compareRows: [
      { label: 'Come si gioca', letrixa: 'Colleghi lettere vicine su un tabellone 4×4, 5×5 o 6×6', lexiblitz: 'Scrivi parole che rispettano le regole di lettere di ogni round', wexel: 'Scorri il dito su una ruota di lettere per riempire un cruciverba' },
      { label: 'Ritmo', letrixa: 'Da 1 a 2 minuti per tabellone, oppure senza tempo', lexiblitz: 'Round di pochi secondi; le parole veloci valgono doppio', wexel: 'Niente cronometro: ogni cruciverba con calma' },
      { label: 'Con altre persone', letrixa: '1 contro 1 classificato, stanze con amici e duelli via link', lexiblitz: 'Arena in tempo reale, stanze private e duelli a turni', wexel: 'Duelli 1 contro 1 con ELO, stanze fino a 5 e la Forgia dal vivo' },
      { label: 'Sfida quotidiana', letrixa: 'Indovina una parola di 7 lettere in 5 tentativi', lexiblitz: 'Lo stesso rompicapo per tutti, con serie', wexel: 'Una parola di 7 lettere in 5 tentativi, con serie' },
      { label: 'Lingue', letrixa: '12 versioni linguistiche', lexiblitz: '7 lingue', wexel: '5 lingue' },
    ],
    compareAvailability: 'Disponibilità',
    guidesTitle: 'Impara LETRIXA: regole, modalità e trucchi',
    learnTitle: 'Impara a giocare: regole, modalità e trucchi',
    learnLead: 'Guide per tutti e tre i giochi: i cruciverba di Wexel, la tabella dei punti di LETRIXA e le regole delle lettere di LexiBlitz.',
    wexelGuides: [
      { title: 'Cruciverba gratis con Wexel', desc: 'Come si risolve un cruciverba senza definizioni, solo con la ruota di lettere, e cosa sono i livelli dorati.' },
      { title: 'La sfida del giorno di Wexel', desc: 'Una parola di sette lettere, cinque tentativi e la stessa per tutti ogni giorno.' },
      { title: 'La Forgia, la modalità roguelike', desc: 'Round con mosse contate, punti per lettera e un potenziamento da scegliere tra un round e l’altro.' },
    ],
    lexiGuides: [
      { title: 'Come si gioca a LexiBlitz', desc: 'Lettere blu in ordine, rosse vietate, il Vortice e la lettera dorata.' },
      { title: 'Le modalità di LexiBlitz', desc: 'Campagna, Arena in tempo reale, tornei, sfida quotidiana, stanze e carte potere.' },
      { title: 'Domande frequenti su LexiBlitz', desc: 'Prezzo, lingue, giocare con gli amici e sfida quotidiana.' },
    ],
    whyTitle: 'Pensati per chi ama le parole',
    why: [
      { title: 'Dizionari veri in ogni lingua', desc: 'Ogni lingua ha il suo elenco di parole e la sua distribuzione delle lettere, così giochi sempre nella lingua che parli davvero.' },
      { title: 'Gratis e senza abbonamenti', desc: 'Tutti e tre i giochi sono gratuiti. Wexel e LETRIXA non hanno pubblicità, e il Premium di LETRIXA è un pagamento unico, mai un canone mensile.' },
      { title: 'Indipendenti e fatti in Spagna', desc: 'Wexel, LETRIXA e LexiBlitz sono ideati e sviluppati da uno sviluppatore indipendente di Ponferrada (Spagna) e vengono aggiornati spesso.' },
    ],
    faq: [
      { q: 'Che cos’è Wexel?', a: 'Un gioco di cruciverba con la ruota di lettere: scorri il dito su sei o sette lettere per formare le parole che riempiono un piccolo schema. Ha 450 livelli in italiano, una sfida del giorno, la Forgia e duelli 1 contro 1, e si gioca anche offline.' },
      { q: 'Wexel, LETRIXA e LexiBlitz sono gratis?', a: 'Sì. Wexel è gratis per davvero: niente pubblicità, acquisti o abbonamenti. LETRIXA è gratis su Google Play e non ha più pubblicità; in più, chi entra prima del 31 dicembre ha il Premium gratis per sempre. Anche LexiBlitz si gioca tutto gratis.' },
      { q: 'Si può giocare su iPhone o su PC?', a: 'Non ancora. Per ora tutti e tre i giochi sono app per Android e non esiste una versione iOS.' },
      { q: 'Da quale gioco comincio?', a: 'Se ti piacciono i cruciverba e giocare con calma, comincia da Wexel. Se ti piace cercare parole nascoste in una griglia, prova [LETRIXA](page:letrixa). Se preferisci riflessi e round brevi, LexiBlitz. Con tutti e tre puoi sfidare i tuoi amici.' },
      { q: 'In quali lingue si può giocare?', a: 'Wexel è disponibile in italiano, inglese (USA e Regno Unito), spagnolo, portoghese (Brasile e Portogallo) e francese. LETRIXA ha 12 versioni linguistiche: spagnolo, inglese (USA e Regno Unito), francese, tedesco, italiano, portoghese (Brasile e Portogallo), olandese, indonesiano, turco e polacco. LexiBlitz è disponibile in spagnolo, inglese, tedesco, francese, italiano, portoghese e turco.' },
    ],
    ctaTitle: 'Scegli un gioco e inizia a giocare',
    ctaDesc: 'Nessuno ti obbliga a registrarti per giocare. Inizia dai cruciverba di Wexel, oppure scopri LETRIXA e LexiBlitz.',
  },

  letrixa: {
    title: 'LETRIXA: gioco per formare parole con le lettere, gratis',
    description: 'Forma parole con le lettere su tabelloni da 4×4 a 6×6, come un crucipuzzle contro il tempo. Sfide 1 contro 1 con ELO, stanze con amici, 17 bot e parola del giorno.',
    eyebrow: 'Gioco di parole gratis per Android',
    h1: 'LETRIXA: il gioco di parole stile Boggle da giocare con gli amici',
    lead: 'Collega lettere vicine per formare parole prima che scada il tempo. Allenati da solo o contro i bot, scala la classifica ELO nelle partite 1 contro 1 in tempo reale e mantieni la serie con una nuova parola di 7 lettere ogni giorno.',
    stats: [
      { value: '12', label: 'lingue' },
      { value: '100', label: 'obiettivi' },
      { value: '17', label: 'bot' },
      { value: '11', label: 'leghe ELO' },
    ],
    howTitle: 'Come si gioca a LETRIXA',
    howLead: 'Le regole stanno in tre passi. Regole complete, tabella dei punti e trucchi sono nella nostra [guida al gioco tipo Boggle](page:howToPlay).',
    howSteps: [
      { title: 'Collega le lettere', desc: 'Tocca o trascina il dito su lettere che si toccano: in orizzontale, in verticale o in diagonale. Ogni casella si usa una sola volta per parola.' },
      { title: 'Forma parole valide', desc: 'Le parole devono avere almeno tre lettere ed essere nel dizionario della lingua in cui giochi. Quelle valide si illuminano di verde.' },
      { title: 'Punta sulle parole lunghe', desc: 'Una parola di 3 lettere vale 1 punto; una di 8 ne vale 15. Le parole lunghe rendono molto: cerca prefissi e desinenze.' },
    ],
    modesTitle: 'Sei modi di giocare',
    modesLead: 'Da solo, contro i bot, contro il tempo o contro persone vere. Scegli tu come competere.',
    modes: [
      { tag: 'Classificata · ELO', title: '1 contro 1 in tempo reale', desc: 'Ti abbiniamo a un giocatore del tuo livello e giocate dal vivo, round dopo round. Ogni partita sposta il tuo ELO.', guide: 'competitive' },
      { tag: 'Fino a 4 giocatori (10 con Premium)', title: 'Stanze con gli amici', desc: 'Crea una stanza, condividi il codice o il QR e giocate da 1 a 5 round sullo stesso tabellone con classifica dal vivo.', guide: 'friends' },
      { tag: '1 contro 1 asincrono', title: 'Duelli', desc: 'Sfida un amico con un link. Giocate lo stesso tabellone quando potete e vince il punteggio più alto.', guide: 'friends' },
      { tag: '17 avversari', title: 'Modalità bot', desc: 'Affronta 17 bot con una personalità tutta loro, da facile a esperto, e conquista fino a tre stelle contro ciascuno.', guide: 'offline' },
      { tag: 'Una parola al giorno', title: 'Sfida quotidiana', desc: 'Indovina la parola nascosta di 7 lettere in cinque tentativi. È la stessa per tutti quelli che giocano nella tua lingua.', guide: 'daily' },
      { tag: 'Allenamento', title: 'Modalità singola', desc: 'Modalità Classica, Infinita ed Esploratore su tabelloni 4×4, 5×5 e 6×6, al tuo ritmo.', guide: 'howToPlay' },
    ],
    featuresTitle: 'Tutto quello che c’è intorno al gioco',
    features: [
      { title: 'Classifica globale e per lingua', desc: 'Sali da Iniziato a Leggenda attraverso 11 leghe. Le stagioni durano tre mesi e i primi 3 di ogni lingua ricevono un distintivo.' },
      { title: 'Lista amici', desc: 'Aggiungi amici con un link, guarda il loro ELO e sfidali a duello quando vuoi.' },
      { title: 'Leghe private', desc: 'Un giocatore Premium crea la lega e i tuoi amici entrano con un codice di 6 caratteri, anche con la versione gratuita.' },
      { title: '100 obiettivi e 15 livelli', desc: 'Sblocca obiettivi per parole, serie, duelli e bot, e sali di livello man mano che trovi più parole.' },
      { title: 'Nessuna registrazione obbligatoria', desc: 'Inizia a giocare subito. L’account serve solo per acquistare Premium e sincronizzare i progressi.' },
      { title: 'Tocca o trascina', desc: 'Scegli come selezionare le lettere, con effetti sonori, vibrazione e un pulsante suggerimento quando ti blocchi.' },
    ],
    premiumTitle: 'Premium: un solo pagamento, niente abbonamento',
    premiumDesc: 'LETRIXA è gratis e senza pubblicità. Se vuoi di più, Premium è un pagamento unico di 4,99 € valido cinque anni. Chi entra prima del 31 dicembre lo ha gratis per sempre.',
    premiumPoints: ['Multiplayer illimitato (gratis: 15 partite al giorno)', 'Stanze fino a 10 giocatori', 'Crea leghe private', 'Bot esclusivi', 'Progressi salvati nel cloud'],
    languagesTitle: 'Gioca in 12 versioni linguistiche',
    languagesDesc: 'Ogni versione ha il suo dizionario e la sua distribuzione di lettere, così i tabelloni risultano naturali in ogni lingua. Anche le classifiche sono separate per lingua.',
    faq: [
      { q: 'LETRIXA è gratis?', a: 'Sì. LETRIXA si scarica e si gioca gratis, senza pubblicità. Premium è un pagamento unico facoltativo che sblocca extra per cinque anni, ma chi entra prima del 31 dicembre lo ha gratis per sempre.' },
      { q: 'Devo creare un account?', a: 'No. Puoi iniziare a giocare subito. L’account serve solo per acquistare Premium e conservare i progressi su più dispositivi.' },
      { q: 'LETRIXA funziona senza internet?', a: 'L’allenamento, la modalità bot e la sfida quotidiana si giocano offline. L’1 contro 1, le stanze, i duelli e le classifiche richiedono internet. Trovi di più nella guida al [gioco di parole senza internet](page:offline).' },
      { q: 'Esiste una versione per iPhone?', a: 'Non ancora. Per ora LETRIXA è disponibile solo per Android, su Google Play.' },
      { q: 'Come si calcola il punteggio?', a: 'Ogni parola vale in base alla lunghezza: 3 lettere = 1 punto, 4 = 3, 5 = 5, 6 = 7, 7 = 10 e 8 o più = 15.' },
      { q: 'LETRIXA è la stessa cosa di Boggle?', a: 'No. LETRIXA è un gioco originale ispirato al formato classico della griglia di lettere, con multiplayer online, classifica ELO e dizionari in 12 versioni linguistiche. Non ha alcun legame con Boggle né con Hasbro.' },
    ],
    ctaTitle: 'Pronto a trovare parole?',
    ctaDesc: 'Scarica LETRIXA gratis su Android e sfida i tuoi amici oggi stesso.',
  },

  guides: {
    howToPlay: {
      title: 'Gioco tipo Boggle online: regole e trucchi | LETRIXA',
      description: 'Come si gioca a un gioco tipo Boggle online: regole, punteggi, tabelloni da 4×4 a 6×6 e trucchi per trovare più parole. Gratis e con gli amici su LETRIXA.',
      crumb: 'Regole e trucchi',
      card: { title: 'Come si gioca a un gioco tipo Boggle', desc: 'Regole, tabella dei punti, dimensioni del tabellone e trucchi per trovare più parole.' },
      eyebrow: 'Regole · punti · trucchi',
      h1: 'Come giocare a un gioco tipo Boggle online',
      lead: 'Se hai mai giocato al classico dei dadi con le lettere, conosci già l’idea: trovare più parole possibili in una griglia di lettere prima che scada il tempo. Ecco come funziona su LETRIXA, con avversari online e dizionari in 12 versioni linguistiche, italiano compreso.',
      sections: [
        {
          id: 'cos-e',
          h2: 'Che cos’è un gioco tipo Boggle?',
          body: [
            'È un cruciverba al contrario, o meglio un crucipuzzle con un trucco: le parole non sono nascoste in linea retta. Le costruisci tu collegando lettere che si toccano su un tabellone quadrato. Più parole trovi, e più sono lunghe, più punti fai.',
            'LETRIXA porta questo formato sul telefono. Niente dadi da agitare, niente clessidra e niente discussioni sul fatto che una parola valga o no: il gioco controlla ogni parola nel dizionario all’istante.',
          ],
        },
        {
          id: 'regole',
          h2: 'Le regole',
          body: ['Tutti i tabelloni seguono le stesse regole semplici:'],
          list: [
            'Collega lettere vicine: in orizzontale, in verticale o in **diagonale**.',
            'Usa ogni casella **una sola volta** nella stessa parola.',
            'Le parole devono avere **almeno 3 lettere**.',
            'Valgono solo le parole del dizionario della lingua in cui giochi.',
            'Tocca le lettere una a una o trascina il dito sopra, come preferisci.',
          ],
        },
        {
          id: 'punteggio',
          h2: 'Il punteggio: perché le parole lunghe contano',
          body: ['I punti crescono molto più in fretta della lunghezza, quindi una sola parola lunga può valere più di tante parole corte.'],
          table: {
            head: ['Lunghezza della parola', 'Punti'],
            rows: [['3 lettere', '1'], ['4 lettere', '3'], ['5 lettere', '5'], ['6 lettere', '7'], ['7 lettere', '10'], ['8 lettere o più', '15']],
          },
        },
        {
          id: 'tabelloni',
          h2: 'Dimensioni del tabellone e modalità di allenamento',
          body: [
            'In modalità singola scegli un tabellone 4×4, 5×5 o 6×6. Nella modalità Classica il tempo dipende dalla dimensione: 1 minuto per il 4×4, 1 minuto e 30 secondi per il 5×5 e 2 minuti per il 6×6. I tabelloni più grandi nascondono più parole, e più lunghe.',
          ],
          list: [
            '**Classica**: tempo limitato e parole bonus.',
            '**Infinita**: senza tempo, e cambi tabellone quando vuoi.',
            '**Esploratore**: prova a trovare tutte le parole possibili del tabellone.',
          ],
        },
        {
          id: 'differenze',
          h2: 'Cosa cambia rispetto al gioco da tavolo?',
          body: ['L’essenza è la stessa, ma giocare online permette cose che una scatola di cartone non può fare:'],
          list: [
            'Partite 1 contro 1 in tempo reale contro giocatori del tuo livello, con [classifica ELO](page:competitive).',
            'Stanze private e duelli via link per [giocare con gli amici](page:friends), ovunque siano.',
            'Una [sfida della parola del giorno](page:daily) con serie e classifica stagionale.',
            '17 bot per allenarti, anche [senza connessione a internet](page:offline).',
            'Dizionari in 12 versioni linguistiche.',
          ],
        },
        {
          id: 'trucchi',
          h2: 'Trucchi per trovare più parole',
          list: [
            'Cerca desinenze e prefissi comuni in italiano — -ARE, -ERE, -IRE, -ATO, -MENTE, RI-, S- — e costruisci intorno a loro.',
            'Non dimenticare le diagonali: sono i collegamenti che sfuggono più spesso.',
            'Quando trovi una parola corta, prova ad allungarla. Una parola di 4 lettere può nasconderne una di 6.',
            'Le vocali sono i ponti del tabellone: se ti blocchi, parti da loro.',
            'Usa il pulsante suggerimento quando non vedi più niente: ti mostra una parola presente sul tabellone.',
          ],
        },
      ],
      faq: [
        { q: 'Le parole in diagonale valgono?', a: 'Sì. Anche le lettere che si toccano per un angolo sono vicine, quindi i collegamenti in diagonale sono validi.' },
        { q: 'Posso usare due volte la stessa lettera in una parola?', a: 'Solo se quella lettera compare in due caselle diverse. La stessa casella non si può riutilizzare nella stessa parola.' },
        { q: 'È gratis?', a: 'Sì, LETRIXA è gratis per Android. [Scopri tutto quello che offre LETRIXA](page:letrixa).' },
      ],
      note: 'Boggle è un marchio registrato di Hasbro. LETRIXA è un gioco indipendente e non è affiliato né approvato da Hasbro.',
    },

    friends: {
      title: 'Gioco di parole con amici online e multiplayer | LETRIXA',
      description: 'Un gioco di parole multiplayer da fare con gli amici: stanze private con codice o QR, duelli via link, lista amici e leghe private. Gratis su Android.',
      crumb: 'Giocare con gli amici',
      card: { title: 'Giocare a un gioco di parole con gli amici', desc: 'Stanze private, duelli via link, lista amici e leghe private.' },
      eyebrow: 'Multiplayer · stanze · duelli',
      h1: 'Un gioco di parole multiplayer da giocare con gli amici',
      lead: 'Che siate sullo stesso divano o in paesi diversi, LETRIXA ti offre tre modi per giocare con chi conosci: stanze dal vivo, duelli che ognuno gioca quando può e leghe private.',
      sections: [
        {
          id: 'stanze',
          h2: 'Stanze dal vivo con codice o QR',
          body: [
            'Crea una stanza, scegli il numero di round (da 1 a 5) e condividi il codice. Se i tuoi amici sono accanto a te, basta che inquadrino il QR sul tuo schermo.',
            'Tutti giocano lo stesso tabellone nello stesso momento e la classifica si aggiorna in tempo reale. Le stanze create da un giocatore gratuito ospitano fino a 4 persone; con Premium, fino a 10.',
          ],
        },
        {
          id: 'duelli',
          h2: 'Duelli: gioca quando ti fa comodo',
          body: [
            'Non riuscite a giocare insieme? Manda un duello. Condividi un link o un codice, ognuno gioca lo stesso tabellone quando può e vince il punteggio più alto.',
            'Un duello resta aperto fino a una settimana e anche i duelli fanno guadagnare punti stagione.',
          ],
        },
        {
          id: 'lista-amici',
          h2: 'La tua lista amici',
          body: [
            'Invita gli amici con un link: quando lo aprono e accettano, comparite l’uno nella lista dell’altro. Da lì vedi il loro ELO, consulti la classifica tra amici e li sfidi a duello.',
          ],
        },
        {
          id: 'leghe',
          h2: 'Leghe private per il tuo gruppo',
          body: [
            'Per i gruppi che giocano spesso, una lega privata aggiunge una classifica tutta vostra per 7, 14 o 30 giorni. La crea un giocatore Premium e condivide un codice di 6 caratteri; chiunque può entrare, anche con la versione gratuita.',
          ],
        },
        {
          id: 'iniziare',
          h2: 'Come iniziare a giocare con gli amici',
          ordered: true,
          list: [
            'Installa LETRIXA sul tuo telefono Android. È gratis.',
            'Vai nel multiplayer e crea una stanza, oppure lancia un duello.',
            'Manda ai tuoi amici il codice, il QR o il link.',
            'Giocate lo stesso tabellone e confrontate i punteggi.',
          ],
        },
      ],
      faq: [
        { q: 'I miei amici hanno bisogno dell’app?', a: 'Sì, tutti giocano nell’app LETRIXA per Android. Se qualcuno apre il tuo link d’invito senza averla installata, viene portato su Google Play per scaricarla.' },
        { q: 'Possiamo giocare in lingue diverse?', a: 'Ogni stanza si gioca nella sua lingua. Se la tua app è impostata su un’altra, LETRIXA ti avvisa prima di entrare e la partita usa la lingua della stanza.' },
        { q: 'C’è un limite di partite?', a: 'I giocatori gratuiti possono fare 15 partite multiplayer al giorno. Premium elimina il limite. Vuoi più competizione? Prova le [partite 1 contro 1 con ELO](page:competitive).' },
      ],
    },

    competitive: {
      title: 'Gioco di parole competitivo: 1 contro 1 con ELO | LETRIXA',
      description: 'Partite di parole 1 contro 1 in tempo reale: matchmaking per ELO, 11 leghe da Iniziato a Leggenda, stagioni di tre mesi e classifiche per lingua.',
      crumb: '1 contro 1 ed ELO',
      card: { title: 'Partite 1 contro 1 competitive con ELO', desc: 'Matchmaking, punteggio ELO, 11 leghe e stagioni.' },
      eyebrow: 'Classificata · tempo reale',
      h1: 'Un gioco di parole competitivo: 1 contro 1 online con ELO',
      lead: 'Cerchi qualcosa di più delle partite casual? Nella modalità classificata di LETRIXA affronti persone vere del tuo livello, ogni partita conta e il tuo punteggio decide la lega in cui giochi.',
      sections: [
        {
          id: 'matchmaking',
          h2: 'Matchmaking 1 contro 1 in tempo reale',
          body: [
            'Scegli il formato della partita e LETRIXA ti abbina a un giocatore di livello simile che cerca la stessa cosa. Giocate lo stesso tabellone dal vivo, round dopo round, con entrambi i punteggi sullo schermo, e puoi mandare una reazione al tuo avversario.',
          ],
        },
        {
          id: 'elo',
          h2: 'Come funziona l’ELO',
          body: [
            'Tutti partono da 1000 ELO. Battere un giocatore più forte dà più punti che battere uno più debole, e perdere contro un avversario con meno punti costa di più. Anche il numero di round della partita influisce su quanto si muove il tuo ELO.',
            'Solo le partite multiplayer cambiano il tuo ELO. Se perdi la connessione alla fine di una partita, il risultato viene registrato quando ti ricolleghi.',
          ],
        },
        {
          id: 'leghe',
          h2: '11 leghe, da Iniziato a Leggenda',
          body: ['Il tuo ELO ti colloca in una di queste undici leghe, dalla più bassa alla più alta:'],
          ordered: true,
          list: ['Iniziato', 'Apprendista', 'Bronzo', 'Argento', 'Oro', 'Zaffiro', 'Rubino', 'Diamante', 'Maestro', 'Gran Maestro', 'Leggenda'],
        },
        {
          id: 'stagioni',
          h2: 'Stagioni di tre mesi e distintivi',
          body: [
            'Le classifiche funzionano a stagioni di tre mesi. Alla chiusura di una stagione, i primi tre di ogni lingua ricevono un distintivo esclusivo.',
          ],
        },
        {
          id: 'classifiche',
          h2: 'Classifica globale e per lingua',
          body: [
            'C’è una classifica globale e una per ogni lingua, così ti confronti con chi gioca con il tuo stesso dizionario. Anche la [sfida quotidiana](page:daily) ha la sua classifica stagionale.',
          ],
        },
        {
          id: 'bot',
          h2: 'Scaldati contro i bot',
          body: [
            'Prima di una partita classificata, allenati contro 17 bot con una personalità tutta loro, da facile a esperto. Le partite contro i bot non cambiano il tuo ELO, ma fanno guadagnare punti stagione e puoi giocarle [senza internet](page:offline).',
          ],
        },
      ],
      faq: [
        { q: 'L’1 contro 1 è gratis?', a: 'Sì. I giocatori gratuiti possono fare 15 partite multiplayer al giorno; con Premium sono illimitate.' },
        { q: 'Mi capiterà qualcuno del mio livello?', a: 'Il matchmaking dà la priorità a giocatori con un ELO simile che hanno scelto lo stesso formato.' },
        { q: 'Posso giocare anche con persone che conosco?', a: 'Certo. Stanze private e duelli non passano dal matchmaking: scopri come [giocare con gli amici](page:friends).' },
      ],
    },

    daily: {
      title: 'Parola del giorno di 7 lettere, stile Wordle | LETRIXA',
      description: 'Indovina la parola del giorno di 7 lettere in cinque tentativi, in stile Wordle. La stessa per tutti nella tua lingua, con serie e classifica stagionale. Gratis.',
      crumb: 'Sfida quotidiana',
      card: { title: 'La sfida della parola del giorno', desc: 'Una parola di 7 lettere al giorno, cinque tentativi e una classifica stagionale.' },
      eyebrow: 'Una parola al giorno',
      h1: 'Parola del giorno: indovina la parola di 7 lettere, stile Wordle',
      lead: 'Ogni giorno LETRIXA nasconde una parola di 7 lettere. Hai cinque tentativi per trovarla e, più sei veloce, più punti guadagni. Bastano pochi minuti ed è la stessa parola per tutti quelli che giocano nella tua lingua.',
      sections: [
        {
          id: 'come-funziona',
          h2: 'Come funziona la sfida quotidiana',
          body: [
            'Forma una parola di 7 lettere e inviala. Dopo ogni tentativo le lettere ti dicono se sono al posto giusto o se sono nella parola ma in un’altra posizione, così ogni tentativo ti avvicina alla soluzione. Hai cinque tentativi.',
            'La parola cambia a mezzanotte ed è la stessa per chi gioca nella tua lingua, quindi è facile confrontare i risultati con gli amici.',
          ],
        },
        {
          id: 'punti',
          h2: 'Come si calcolano i punti',
          body: [
            'Il punteggio dipende dal tentativo in cui indovini, più un bonus tempo fino a 35 punti che scende di 7 ogni minuto e sparisce dopo cinque minuti. Il massimo è 135 punti.',
          ],
          table: {
            head: ['Indovinata al…', 'Punti base'],
            rows: [['1° tentativo', '100'], ['2° tentativo', '80'], ['3° tentativo', '60'], ['4° tentativo', '40'], ['5° tentativo', '20']],
          },
        },
        {
          id: 'serie',
          h2: 'Serie e promemoria',
          body: [
            'Gioca ogni giorno per allungare la serie. Ci sono obiettivi per serie da 3 a 180 giorni e puoi impostare un promemoria quotidiano per non perdere nessuna parola.',
          ],
        },
        {
          id: 'classifica',
          h2: 'Una classifica stagionale per la sfida',
          body: [
            'I punti della sfida quotidiana si sommano per tutta la stagione. Alla fine, i primi tre di ogni lingua ricevono un distintivo: la costanza conta più di un giorno fortunato. Le stagioni funzionano come nell’[1 contro 1 classificato](page:competitive).',
          ],
        },
        {
          id: 'condividi',
          h2: 'Condividi il risultato senza spoiler',
          body: [
            'Alla fine puoi condividere una griglia di quadrati colorati che mostra quanti tentativi ti sono serviti, senza svelare la parola.',
          ],
        },
        {
          id: 'parole',
          h2: 'Parole scelte con cura',
          body: [
            'Le parole della sfida provengono da liste curate per ogni lingua, non da voci casuali del dizionario, quindi niente abbreviazioni strane. Seguono un ordine fisso, così nessuna parola si ripete per anni.',
          ],
        },
      ],
      faq: [
        { q: 'A che ora cambia la parola?', a: 'A mezzanotte, secondo la data del tuo telefono.' },
        { q: 'Posso giocare la sfida quotidiana senza internet?', a: 'Sì. Le liste di parole sono dentro l’app, quindi la sfida funziona anche offline. Scopri cos’altro puoi [giocare senza internet](page:offline).' },
        { q: 'Posso rigiocare la sfida del giorno?', a: 'No. Ogni sfida quotidiana si gioca una sola volta, così tutti competono alla pari.' },
      ],
      note: 'Wordle è un marchio registrato di The New York Times Company. LETRIXA è un gioco indipendente e non è affiliato né approvato da essa.',
    },

    offline: {
      title: 'Gioco di parole senza internet: gioca offline | LETRIXA',
      description: 'Un gioco di parole da fare senza internet: allenamento su tabelloni da 4×4 a 6×6, 17 bot da facile a esperto e la sfida quotidiana. Gratis per Android.',
      crumb: 'Giocare senza internet',
      card: { title: 'Giocare a un gioco di parole senza internet', desc: 'Modalità di allenamento, 17 bot e sfida quotidiana offline.' },
      eyebrow: 'Da solo · senza connessione',
      h1: 'Un gioco di parole senza internet per quando manca il segnale',
      lead: 'In aereo, in metropolitana o semplicemente per risparmiare dati: i dizionari di LETRIXA sono dentro l’app, quindi puoi continuare a trovare parole senza connessione a internet.',
      sections: [
        {
          id: 'offline',
          h2: 'Cosa puoi giocare offline',
          body: ['Tutto quello che non coinvolge altri giocatori funziona senza internet:'],
          list: [
            'L’**allenamento in singolo**, in modalità Classica, Infinita o Esploratore.',
            'La **modalità bot**, contro 17 avversari.',
            'La **[sfida quotidiana](page:daily)**, con la sua parola di 7 lettere.',
          ],
        },
        {
          id: 'allenamento',
          h2: 'Allenati al tuo ritmo',
          body: [
            'Scegli un tabellone 4×4, 5×5 o 6×6 e una modalità. Classica aggiunge il tempo e le parole bonus; Infinita non ha limiti di tempo e ti lascia cambiare tabellone liberamente; Esploratore ti sfida a trovare tutte le parole del tabellone.',
            'È il modo migliore per imparare le combinazioni di lettere più comuni prima di giocare contro persone vere. Le regole sono spiegate nella [guida al gioco tipo Boggle](page:howToPlay).',
          ],
        },
        {
          id: 'bot',
          h2: '17 bot con una personalità tutta loro',
          body: [
            'I bot coprono quattro livelli di difficoltà, da facile a esperto. Battili per conquistare fino a tre stelle contro ciascuno, salire di livello e sbloccare obiettivi. Alcuni bot sono riservati ai giocatori Premium.',
          ],
        },
        {
          id: 'online',
          h2: 'Cosa richiede la connessione',
          body: [
            'Tutto ciò che coinvolge altri giocatori richiede internet: l’1 contro 1 in tempo reale, le stanze, i duelli, gli amici e le classifiche. Appena torni online puoi lanciarti in una [partita con gli amici](page:friends) o in un [1 contro 1 classificato](page:competitive).',
          ],
        },
        {
          id: 'consigli',
          h2: 'Come sfruttare al meglio il gioco offline',
          list: [
            'Usa la modalità Esploratore per vedere quali parole ti sono sfuggite su ogni tabellone.',
            'Allenati sui tabelloni 6×6 per scovare parole lunghe, che valgono fino a 15 punti.',
            'Torna dai bot che hai battuto con una sola stella e punta a conquistarle tutte e tre.',
          ],
        },
      ],
      faq: [
        { q: 'Devo scaricare qualcosa in più?', a: 'No. I dizionari sono inclusi nell’app al momento dell’installazione.' },
        { q: 'I miei progressi vengono salvati offline?', a: 'Sì. Statistiche e obiettivi vengono salvati sul tuo telefono. Con Premium vengono salvati anche nel cloud.' },
        { q: 'Giocare offline è gratis?', a: 'Sì. Allenamento, bot e sfida quotidiana sono gratis; solo alcuni bot esclusivi richiedono Premium.' },
      ],
    },

    wordPuzzles: {
      title: 'Cruciverba gratis, ruota di lettere e anagrammi | Wexel',
      description: 'Cruciverba con la ruota di lettere, anagrammi, crucipuzzle e parola del giorno: quale gioco di parole gratis scegliere su Android, senza pubblicità né internet.',
      crumb: 'Cruciverba e ruota di lettere',
      card: { title: 'Cruciverba, ruota di lettere e anagrammi', desc: 'Quale gioco scegliere se ti piacciono i cruciverba, i crucipuzzle, gli anagrammi o la parola del giorno.' },
      eyebrow: 'Giochi di parole gratis',
      h1: 'Cruciverba, ruota di lettere e altri giochi di parole gratis',
      lead: 'Se ti piacciono i cruciverba, i crucipuzzle o indovinare la parola del giorno, ecco quale gioco fa per te. Sono tutti gratis su Android, e Wexel e LETRIXA si giocano senza internet.',
      sections: [
        {
          id: 'cruciverba',
          h2: 'Cruciverba gratis con la ruota di lettere',
          body: [
            'In [Wexel](wexel:crosswords) ogni livello è un piccolo cruciverba di cinque-otto parole incrociate. Niente definizioni: l’indizio è una ruota di sei o sette lettere, e tutte le parole dello schema si formano con quelle. Scorri il dito da una lettera all’altra e, se la parola è nello schema, si riempie.',
            'Ci sono **450 cruciverba** in italiano divisi in 45 mondi, senza cronometro e senza pubblicità. Ogni dieci livelli ce n’è uno dorato, e le parole che lo schema non chiede valgono come extra.',
          ],
        },
        {
          id: 'ruota-di-lettere',
          h2: 'Giochi con la ruota di lettere: non solo cruciverba',
          body: [
            'La [ruota di lettere](wexel:wheel) non finisce qui. In Wexel c’è anche **la ruota che cresce**, che parte da quattro lettere e ne guadagna una ogni volta che trovi tutte le sue parole, e [la Forgia](wexel:forge), una ruota roguelike in cui scegli quali lettere aggiungere e ogni parola fa punti in base alle sue lettere.',
            'E per sfidare qualcuno, i duelli di Wexel mettono due giocatori sullo stesso cruciverba: ogni parola è di chi la forma per primo.',
          ],
        },
        {
          id: 'crucipuzzle',
          h2: 'Se ti piace il crucipuzzle: cerca parole su un tabellone',
          body: [
            'Nel crucipuzzle le parole sono nascoste in linea retta. In [LETRIXA](page:letrixa) il tabellone va da 4×4 a 6×6 e le parole si formano collegando lettere vicine in qualsiasi direzione, anche in diagonale e girando gli angoli, quindi ce ne sono sempre più di quante sembri. È un [gioco tipo Boggle](page:howToPlay), contro il tempo e contro altre persone.',
          ],
        },
        {
          id: 'anagrammi',
          h2: 'Anagrammi: formare parole con le lettere',
          body: [
            'Se ti piace tirare fuori tutte le parole possibili da una manciata di lettere, vanno bene tutti e due. In Wexel ogni ruota nasconde più parole insieme: da FORTUNA escono ORA, UNO o AUTO. In LETRIXA le parole lunghe valgono molto più delle corte, quindi conviene cercare prefissi e desinenze.',
            'E se ti blocchi su qualche lettera, lo strumento di Wexel per [trovare parole con queste lettere](wexel:finder) ti dà tutte quelle che si formano, da 3 a 7 lettere, anche con i jolly.',
          ],
        },
        {
          id: 'parola-del-giorno',
          h2: 'La parola del giorno di 7 lettere, stile Wordle',
          body: [
            'Tutti e due hanno una sfida quotidiana con la stessa idea: una parola di sette lettere e cinque tentativi, con indizi colorati che ti dicono quali lettere sono al posto giusto. In [LETRIXA](page:daily) è la stessa parola per tutti quelli che giocano nella tua lingua e conta per una classifica stagionale; in [Wexel](wexel:daily) la cerchi su una ruota di dodici lettere.',
            'Non l’hai indovinata? Ogni mattina Wexel pubblica la soluzione della sfida di ieri nella sua [parola del giorno](wexel:blog), con il significato e frasi d’esempio.',
          ],
        },
        {
          id: 'quale-scegliere',
          h2: 'Quale gioco scelgo?',
          table: {
            head: ['Se ti piace…', 'Prova'],
            rows: [
              ['I cruciverba', 'Wexel'],
              ['Le ruote di lettere e gli anagrammi', 'Wexel'],
              ['Il crucipuzzle e cercare parole', 'LETRIXA'],
              ['Sfidare qualcuno 1 contro 1 in tempo reale', 'LETRIXA'],
              ['La parola del giorno', 'Wexel e LETRIXA'],
              ['Partite veloci, di riflessi', 'LexiBlitz'],
            ],
          },
        },
      ],
      faq: [
        { q: 'Sono cruciverba con le definizioni?', a: 'No. In Wexel l’unico indizio è la ruota di lettere: tutte le parole dello schema si formano con quelle. Per questo un livello si gioca in un paio di minuti e non servono sinonimi strani.' },
        { q: 'Sono gratis e senza pubblicità?', a: 'Sì. Wexel non ha pubblicità né acquisti, e LETRIXA non ha più pubblicità. Si scaricano entrambi gratis da Google Play.' },
        { q: 'Si può giocare senza internet?', a: 'Sì. I cruciverba e la sfida del giorno di Wexel, e la modalità solitario, i bot e la sfida del giorno di LETRIXA funzionano offline. Scopri cos’altro puoi [giocare senza internet](page:offline).' },
        { q: 'In quali lingue sono disponibili?', a: 'Wexel è in italiano, inglese, spagnolo, portoghese e francese. LETRIXA ha 12 versioni linguistiche, tra cui tedesco, olandese, indonesiano, turco e polacco.' },
      ],
      note: 'Boggle è un marchio registrato di Hasbro e Wordle di The New York Times Company. Wexel e LETRIXA sono giochi indipendenti, senza legami con nessuna delle due.',
    },
  },
}
